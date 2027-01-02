import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';

/// Per-dose (per tablet/capsule/serving) supplement basis, fix14
/// (stage-12 report P0-01).
///
/// Storage convention (unchanged, so old records and backups stay
/// readable): nutrient values live in the per-100 fields scaled x100,
/// i.e. 1 entry unit = 1 tablet and `amount / 100 * per100` is the
/// per-tablet amount. What fix14 adds is that the dose basis itself
/// is carried in the meal's unit fields — mealUnit/servingUnit hold
/// the dose unit （粒/片/份）, servingQuantity is 1 and servingSize
/// reads `1粒` — instead of being dropped to `g`, which made the
/// detail screen default to 100 g (a 100x dose candidate).
///
/// Legacy records written before this (servingSize `1片`,
/// servingUnit `g`, servingQuantity possibly null) are recognised
/// by [perDoseUnitOf] and repaired by [normalizePerDoseMeal] at
/// display/import time; their stored values already follow the
/// x100 convention, so no rescaling is needed or done.
const Set<String> perDoseUnits = {'粒', '片', '份', '胶囊', 'tablet', 'capsule'};

final RegExp _legacyServingSize = RegExp(r'^\s*1\s*(粒|片|份|胶囊)\s*$');

/// The dose unit named by a label dose label （每粒/每片/每份/每胶囊/
/// 每单位， or a raw por comprimido / por cápsula / por unidad
/// phrase), defaulting to 粒 for an unrecognised label. Specific
/// units win over the generic unidad/unit, which stores as 粒.
String doseUnitFromLabel(String? doseLabel) {
  final label = (doseLabel ?? '').trim().toLowerCase();
  if (RegExp(r'胶囊|膠囊|cápsula|capsula|capsule|softgel').hasMatch(label)) {
    return '胶囊';
  }
  if (RegExp(r'comprimido|tablet|片').hasMatch(label)) return '片';
  if (RegExp(r'份|porción|porcion|serving').hasMatch(label)) return '份';
  return '粒';
}

/// The dose unit of [meal] when it is a per-dose entry, else null.
String? perDoseUnitOf(MealEntity meal) {
  for (final unit in [meal.servingUnit, meal.mealUnit]) {
    final u = unit?.trim();
    if (u != null && perDoseUnits.contains(u)) return u;
  }
  final size = meal.servingSize;
  if (size != null) {
    final match = _legacyServingSize.firstMatch(size);
    if (match != null) return match.group(1);
  }
  return null;
}

bool isPerDoseMeal(MealEntity meal) => perDoseUnitOf(meal) != null;

/// [meal] with its dose basis made explicit in the unit fields.
/// Non-per-dose meals are returned unchanged.
MealEntity normalizePerDoseMeal(MealEntity meal) {
  final unit = perDoseUnitOf(meal);
  if (unit == null) return meal;
  if (meal.mealUnit == unit &&
      meal.servingUnit == unit &&
      meal.servingQuantity == 1 &&
      meal.servingSize == '1$unit' &&
      meal.mealQuantity == '1') {
    return meal;
  }
  return MealEntity(
    code: meal.code,
    name: meal.name,
    brands: meal.brands,
    thumbnailImageUrl: meal.thumbnailImageUrl,
    mainImageUrl: meal.mainImageUrl,
    url: meal.url,
    mealQuantity: '1',
    mealUnit: unit,
    servingQuantity: 1,
    servingUnit: unit,
    servingSize: '1$unit',
    nutriments: meal.nutriments,
    source: meal.source,
    backendSource: meal.backendSource,
    machineTranslatedName: meal.machineTranslatedName,
    servingSizeIsLocalized: meal.servingSizeIsLocalized,
    portions: meal.portions,
    portionsUnavailable: meal.portionsUnavailable,
    localImagePath: meal.localImagePath,
    detailed: meal.detailed,
  );
}

/// Nutrient amount for [doses] tablets from a stored per-100 field
/// (per-dose value x100): 1 dose = the label value, 2 = double,
/// 0.5 = half. Null stays unknown, explicit 0 stays 0.
double? perDoseNutrientAmount(double? per100, double doses) =>
    per100 == null ? null : per100 / 100 * doses;
