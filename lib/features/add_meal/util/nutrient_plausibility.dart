import 'dart:ui' show Locale;

import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart'
    show budgetNutrientName, isTraditionalChinese;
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

/// Red-flag message for one impossible value. [locale] defaults to
/// Simplified Chinese so existing locale-less callers/tests keep
/// their wording; locale-aware callers pass the UI locale.
String impossiblePer100Message(
  String label,
  double value,
  String unit, {
  Locale? locale,
}) {
  final loc = locale ?? const Locale('zh');
  final shown = value.toStringAsFixed(value % 1 == 0 ? 0 : 1);
  return uiText(
    loc,
    zh: '⚠ $label $shown$unit/100g 超过100g，不可能值，数据异常，请核对来源',
    hant: '⚠ $label $shown$unit/100g 超過100g，不可能值，資料異常，請核對來源',
    es: '⚠ $label $shown$unit/100g supera 100 g: valor imposible, dato erróneo; revisa la fuente',
    en: '⚠ $label $shown$unit/100g exceeds 100 g — impossible value; check the source',
  );
}

/// All impossible values on a meal's nutriments, as red-flag messages.
List<String> impossiblePer100Violations(
  MealNutrimentsEntity n, {
  Locale? locale,
}) {
  final loc = locale ?? const Locale('zh');
  String label(String zh, String hant, String es, String en) =>
      uiText(loc, zh: zh, hant: hant, es: es, en: en);
  final out = <String>[];
  void check(String label, double? value, String unit) {
    if (isImpossiblePer100(value, unit)) {
      out.add(impossiblePer100Message(label, value!, unit, locale: loc));
    }
  }

  check(label('能量', '能量', 'energía', 'energy'), n.energyKcal100, 'kcal');
  check(
    label('碳水化合物', '碳水化合物', 'carbohidratos', 'carbohydrates'),
    n.carbohydrates100,
    'g',
  );
  check(label('脂肪', '脂肪', 'grasa', 'fat'), n.fat100, 'g');
  check(label('蛋白质', '蛋白質', 'proteína', 'protein'), n.proteins100, 'g');
  check(label('糖', '糖', 'azúcar', 'sugar'), n.sugars100, 'g');
  check(
    label('饱和脂肪', '飽和脂肪', 'grasa saturada', 'saturated fat'),
    n.saturatedFat100,
    'g',
  );
  check(label('膳食纤维', '膳食纖維', 'fibra', 'fibre'), n.fiber100, 'g');
  check(
    label('单不饱和脂肪', '單不飽和脂肪', 'grasa monoinsaturada', 'monounsaturated fat'),
    n.monounsaturatedFat100,
    'g',
  );
  check(
    label('多不饱和脂肪', '多不飽和脂肪', 'grasa poliinsaturada', 'polyunsaturated fat'),
    n.polyunsaturatedFat100,
    'g',
  );
  check(label('反式脂肪', '反式脂肪', 'grasa trans', 'trans fat'), n.transFat100, 'g');
  check(label('盐', '鹽', 'sal', 'salt'), n.salt100, 'g');
  check(
    label('胆固醇', '膽固醇', 'colesterol', 'cholesterol'),
    n.cholesterol100,
    'mg',
  );
  check(label('钠', '鈉', 'sodio', 'sodium'), n.sodium100, 'mg');
  check(label('钾', '鉀', 'potasio', 'potassium'), n.potassium100, 'mg');
  check(label('镁', '鎂', 'magnesio', 'magnesium'), n.magnesium100, 'mg');
  check(label('钙', '鈣', 'calcio', 'calcium'), n.calcium100, 'mg');
  check(label('铁', '鐵', 'hierro', 'iron'), n.iron100, 'mg');
  check(label('锌', '鋅', 'zinc', 'zinc'), n.zinc100, 'mg');
  check(label('磷', '磷', 'fósforo', 'phosphorus'), n.phosphorus100, 'mg');
  check(label('维生素A', '維生素A', 'vitamina A', 'vitamin A'), n.vitaminA100, 'µg');
  check(label('维生素C', '維生素C', 'vitamina C', 'vitamin C'), n.vitaminC100, 'mg');
  check(label('维生素D', '維生素D', 'vitamina D', 'vitamin D'), n.vitaminD100, 'µg');
  check(
    label('维生素B6', '維生素B6', 'vitamina B6', 'vitamin B6'),
    n.vitaminB6100,
    'mg',
  );
  check(
    label('维生素B12', '維生素B12', 'vitamina B12', 'vitamin B12'),
    n.vitaminB12100,
    'µg',
  );
  check(label('烟酸', '菸酸', 'niacina', 'niacin'), n.niacin100, 'mg');
  check(
    label('干残渣', '乾殘渣', 'residuo seco', 'dry residue'),
    n.dryResidue100,
    'mg',
  );
  check(
    label('碳酸氢根', '碳酸氫根', 'bicarbonato', 'bicarbonate'),
    n.bicarbonate100,
    'mg',
  );
  check(label('氯化物', '氯化物', 'cloruro', 'chloride'), n.chloride100, 'mg');
  final extra = n.extraNutrients100;
  if (extra != null) {
    for (final e in extra.entries) {
      final unit = NutrientUnits.canonical[e.key];
      if (unit == null) continue;
      final def = nutrientFieldCatalog.where((d) => d.id == e.key);
      // fix26.48 (row27): four-language nutrient name first;
      // catalog labelZh is Simplified-only, so Traditional
      // must not read it (missing name -> id, never Simplified).
      final named = budgetNutrientName(loc, e.key);
      final extraLabel = named != e.key
          ? named
          : (def.isEmpty ||
                    loc.languageCode != 'zh' ||
                    isTraditionalChinese(loc)
                ? e.key
                : def.first.labelZh);
      check(extraLabel, e.value, unit);
    }
  }
  return out;
}
