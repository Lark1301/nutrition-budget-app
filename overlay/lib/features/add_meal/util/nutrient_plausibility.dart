import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';

/// Impossible per-100 g/ml values (GY, 2026-12-22): a single nutrient
/// cannot exceed 100 g in 100 g of food. Applies to every food and
/// every nutrient, whatever the source (barcode database, scan,
/// manual entry). Values are only flagged in red — never silently
/// corrected or dropped.
bool isImpossiblePer100(double? value, String unit) {
  if (value == null) return false;
  final limit = switch (unit) {
    'g' => 100.0,
    'mg' || 'mg NE' => 100000.0,
    'µg' || 'µg RE' || 'µg DFE' => 100000000.0,
    'kcal' => 1000.0, // pure fat is ~900 kcal/100 g
    'mL' => 100.0,
    _ => null,
  };
  return limit != null && value > limit;
}

String impossiblePer100Message(String labelZh, double value, String unit) =>
    '⚠ $labelZh ${value.toStringAsFixed(value % 1 == 0 ? 0 : 1)}$unit/100g '
    '超过100g，不可能值，数据异常，请核对来源';

/// All impossible values on a meal's nutriments, as red-flag messages.
List<String> impossiblePer100Violations(MealNutrimentsEntity n) {
  final out = <String>[];
  void check(String label, double? value, String unit) {
    if (isImpossiblePer100(value, unit)) {
      out.add(impossiblePer100Message(label, value!, unit));
    }
  }

  check('能量', n.energyKcal100, 'kcal');
  check('碳水化合物', n.carbohydrates100, 'g');
  check('脂肪', n.fat100, 'g');
  check('蛋白质', n.proteins100, 'g');
  check('糖', n.sugars100, 'g');
  check('饱和脂肪', n.saturatedFat100, 'g');
  check('膳食纤维', n.fiber100, 'g');
  check('单不饱和脂肪', n.monounsaturatedFat100, 'g');
  check('多不饱和脂肪', n.polyunsaturatedFat100, 'g');
  check('反式脂肪', n.transFat100, 'g');
  check('盐', n.salt100, 'g');
  check('胆固醇', n.cholesterol100, 'mg');
  check('钠', n.sodium100, 'mg');
  check('钾', n.potassium100, 'mg');
  check('镁', n.magnesium100, 'mg');
  check('钙', n.calcium100, 'mg');
  check('铁', n.iron100, 'mg');
  check('锌', n.zinc100, 'mg');
  check('磷', n.phosphorus100, 'mg');
  check('维生素A', n.vitaminA100, 'µg');
  check('维生素C', n.vitaminC100, 'mg');
  check('维生素D', n.vitaminD100, 'µg');
  check('维生素B6', n.vitaminB6100, 'mg');
  check('维生素B12', n.vitaminB12100, 'µg');
  check('烟酸', n.niacin100, 'mg');
  check('干残渣', n.dryResidue100, 'mg');
  check('碳酸氢根', n.bicarbonate100, 'mg');
  check('氯化物', n.chloride100, 'mg');
  final extra = n.extraNutrients100;
  if (extra != null) {
    for (final e in extra.entries) {
      final unit = NutrientUnits.canonical[e.key];
      if (unit == null) continue;
      final def = nutrientFieldCatalog.where((d) => d.id == e.key);
      check(def.isEmpty ? e.key : def.first.labelZh, e.value, unit);
    }
  }
  return out;
}
