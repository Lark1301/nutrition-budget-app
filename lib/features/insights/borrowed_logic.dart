import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/day_boundary_calc.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';

/// Borrowed-features logic (GY 2026-12-21, competitor review):
/// frequent foods, trend aggregation, CSV export, portion
/// references, food-library correction reports. Pure functions,
/// unit-tested. Estimate!= measured rules are preserved: trends
/// and CSV carry measured and estimate columns separately.

/// One frequent food: the most recent intake of it (amount/unit/
/// estimate marks preserved for one-tap re-log) + how often logged.
class FrequentFood {
  final IntakeEntity latest;
  final int count;
  const FrequentFood(this.latest, this.count);
}

/// Rank foods by log count (then recency), deduped by code/name.
List<FrequentFood> frequentFoods(List<IntakeEntity> intakes, {int limit = 10}) {
  final byKey = <String, List<IntakeEntity>>{};
  for (final i in intakes) {
    final key = (i.meal.code?.trim().isNotEmpty ?? false)
        ? 'code:${i.meal.code}'
        : 'name:${(i.meal.name ?? '').trim().toLowerCase()}';
    (byKey[key] ??= []).add(i);
  }
  final result = [
    for (final list in byKey.values)
      FrequentFood(
        (list..sort((a, b) => b.dateTime.compareTo(a.dateTime))).first,
        list.length,
      ),
  ];
  result.sort((a, b) {
    final byCount = b.count.compareTo(a.count);
    return byCount != 0
        ? byCount
        : b.latest.dateTime.compareTo(a.latest.dateTime);
  });
  return result.take(limit).toList();
}

/// Daily measured totals for [nutrientId] over the last [days]
/// ending at [anchor] (inclusive), oldest first. Missing days are
/// null (no record), never silently 0.
List<double?> dailyTrend(
  List<IntakeEntity> intakes,
  String nutrientId, {
  required int days,
  required DateTime anchor,
  int dayStartOffsetMinutes = 0,
}) {
  // Logical days, same boundary as diary/trends (fix26.37 row19):
  // a 02:00 entry under a 04:00 day start belongs to the prior day,
  // not the calendar day this used to bucket by.
  final anchorDay = DayBoundaryCalc.logicalDayOfMinutes(
    anchor,
    dayStartOffsetMinutes,
  );
  return [
    for (var back = days - 1; back >= 0; back--)
      () {
        final day = anchorDay.subtract(Duration(days: back));
        final dayIntakes = intakes.where((i) {
          return DayBoundaryCalc.logicalDayOfMinutes(
                i.dateTime,
                dayStartOffsetMinutes,
              ) ==
              day;
        }).toList();
        if (dayIntakes.isEmpty) return null;
        var total = 0.0;
        var any = false;
        for (final i in dayIntakes) {
          final v = budgetRecordFromIntake(i).amounts[nutrientId];
          if (v != null) {
            total += v;
            any = true;
          }
        }
        return any ? total : null;
      }(),
  ];
}

/// Display value/unit for an insights trend series (fix26.41
/// row22): energy follows the kJ display preference, every other
/// nutrient stays in its canonical unit, and the unit is always
/// shown — the series used to print bare canonical kcal numbers
/// with no unit at all, in kJ mode too.
double trendDisplayValue(
  double canonical,
  String nutrientId, {
  required bool useKj,
}) => nutrientId == 'energy' && useKj ? canonical * 4.184 : canonical;

String trendDisplayUnit(String nutrientId, {required bool useKj}) =>
    nutrientId == 'energy'
    ? (useKj ? 'kJ' : 'kcal')
    : (NutrientUnits.canonical[nutrientId] ?? '');

String _csvCell(Object? v) {
  final s = '${v ?? ''}';
  return (s.contains(',') || s.contains('"') || s.contains('\n'))
      ? '"${s.replaceAll('"', '""')}"'
      : s;
}

/// CSV of all records: one row per intake, measured nutrient
/// amounts in canonical units, estimate-marked nutrient ids in
/// their own column (never merged into measured columns).
String intakesToCsv(List<IntakeEntity> intakes) {
  const nutrientIds = [
    'energy',
    'protein',
    'fat',
    'saturatedFat',
    'carbohydrates',
    'fibre',
    'sodium',
    'potassium',
    'calcium',
    'magnesium',
    'iron',
    'zinc',
    'phosphorus',
    'vitaminC',
    'vitaminD',
    'vitaminB6',
    'vitaminB12',
    'cholesterol',
    'water',
  ];
  final rows = <String>[
    [
      'date',
      'time',
      'meal_type',
      'food',
      'brand',
      'amount',
      'unit',
      'source',
      // fix26.41 (row22): energy values are canonical kcal in
      // every display mode; the header says so instead of a bare
      // 'energy' a kJ reader could take for kJ.
      for (final id in nutrientIds) id == 'energy' ? 'energy_kcal' : id,
      // fix26.21: salt/sodium traceability in the copyable CSV —
      // both printed originals per 100 plus the chosen basis, so
      // the readable channel carries what the zip CSV carries.
      'salt_per_100g',
      'sodium_per_100g',
      'salt_sodium_basis',
      // fix26.22 (row8): added-sugar traceability in the readable
      // download/copy CSV, mirroring the zip CSV — label original
      // per 100 plus the portion amount the budget row counted
      // (free-sugars floor; may exceed the label portion for
      // juice/honey/syrup, both columns present so the two are
      // never conflated). Estimate amounts ride separately in
      // estimated_amounts (id=value;...), never in the measured
      // nutrient columns above.
      'added_sugars_per_100g',
      'added_sugars',
      'estimated_amounts',
      'estimated_nutrients',
    ].map(_csvCell).join(','),
  ];
  final sorted = [...intakes]..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  for (final i in sorted) {
    final amounts = budgetRecordFromIntake(i).amounts;
    final d = i.dateTime;
    String two(int v) => v.toString().padLeft(2, '0');
    rows.add(
      [
        '${d.year}-${two(d.month)}-${two(d.day)}',
        '${two(d.hour)}:${two(d.minute)}',
        i.type.name,
        i.meal.name ?? '',
        i.meal.brands ?? '',
        i.amount,
        i.unit.split('#').first.trim(),
        intakeSourceOf(i).name,
        for (final id in nutrientIds) amounts[id]?.toStringAsFixed(2) ?? '',
        i.meal.nutriments.salt100?.toStringAsFixed(2) ?? '',
        i.meal.nutriments.sodium100?.toStringAsFixed(2) ?? '',
        i.meal.nutriments.saltSodiumBasis ?? '',
        i.meal.nutriments.extraNutrients100?['addedSugars']?.toStringAsFixed(
              2,
            ) ??
            '',
        amounts['addedSugars']?.toStringAsFixed(2) ?? '',
        // Same estimate engine as the panel, per record: declared
        // + auto estimates, split from measured by construction.
        (budgetEstimatesFromIntakes([i]).entries.toList()
              ..sort((a, b) => a.key.compareTo(b.key)))
            .map(
              (e) =>
                  '${e.key == 'energy' ? 'energy_kcal' : e.key}=${e.value.total.toStringAsFixed(2)}',
            )
            .join(';'),
        (i.meal.nutriments.estimatedNutrientIds ?? const []).join(';'),
      ].map(_csvCell).join(','),
    );
  }
  return rows.join('\n');
}

/// Portion reference (no scale at hand): hand/bowl/plate anchors.
/// Using one marks the amount as an estimate (see
/// [mealWithAllNutrientsEstimated]).
class PortionReference {
  final String label;
  final double amount;
  final String unit; // g or ml
  const PortionReference(this.label, this.amount, this.unit);
}

const List<PortionReference> portionReferences = [
  PortionReference('一拳米饭≈200g', 200, 'g'),
  PortionReference('一碗米饭≈150g', 150, 'g'),
  PortionReference('一掌心肉≈100g', 100, 'g'),
  PortionReference('一指厚肉≈50g', 50, 'g'),
  PortionReference('一盘蔬菜≈200g', 200, 'g'),
  PortionReference('一拇指油脂≈10g', 10, 'g'),
  PortionReference('一杯牛奶≈250ml', 250, 'ml'),
  PortionReference('一碗汤≈300ml', 300, 'ml'),
];

/// Budget nutrient ids that can carry an estimate mark.
const List<String> estimableNutrientIds = [
  'energy',
  'protein',
  'fat',
  'saturatedFat',
  'transFat',
  'cholesterol',
  'carbohydrates',
  'fibre',
  'sodium',
  'salt',
  'potassium',
  'magnesium',
  'calcium',
  'iron',
  'zinc',
  'phosphorus',
  'vitaminC',
  'vitaminD',
  'vitaminD2',
  'vitaminD3',
  'vitaminB6',
  'vitaminB12',
  'niacinNE',
  'vitaminA',
  'vitaminB1',
  'vitaminB2',
  'vitaminE',
  'vitaminK1',
  'vitaminK2',
  'pantothenicAcid',
  'biotin',
  'choline',
  'water',
  'addedSugars',
  'omega3EpaDha',
];

/// Copy of [meal] with every nutrient marked estimated — used when
/// the amount itself is a portion-reference estimate, so the whole
/// entry counts as estimate, never measured.
MealEntity mealWithAllNutrientsEstimated(MealEntity meal) {
  return MealEntity(
    code: meal.code,
    name: meal.name,
    brands: meal.brands,
    thumbnailImageUrl: meal.thumbnailImageUrl,
    mainImageUrl: meal.mainImageUrl,
    url: meal.url,
    mealQuantity: meal.mealQuantity,
    mealUnit: meal.mealUnit,
    servingQuantity: meal.servingQuantity,
    servingUnit: meal.servingUnit,
    servingSize: meal.servingSize,
    nutriments: meal.nutriments.copyWith(
      estimatedNutrientIds: estimableNutrientIds,
    ),
    source: meal.source,
  );
}

/// Copyable food-library correction report (no backend): the user
/// pastes it into the group / GitHub issue; corrections land in the
/// library data with source, per the documented workflow.
String correctionReportText({
  required String foodName,
  required String nutrient,
  required String currentValue,
  required String suggestedValue,
  required String source,
}) {
  return '\n'
      '食物：$foodName\n'
      '营养素：$nutrient\n'
      '当前值：$currentValue\n'
      '建议值：$suggestedValue\n'
      '依据来源：$source\n'
      '说明：请核对后修正食物库，并标注来源；修正前该值仍按估算显示。';
}

/// Scope label sanity for tests: supplement rows never foodOnly etc.
/// (kept tiny; the real audit lives in budget_engine definitions)
bool scopeMatchesLevelName(String levelName, SourceScope scope) {
  if (levelName.startsWith('非补剂')) {
    return scope == SourceScope.foodOnly || scope == SourceScope.allSources;
  }
  if (levelName.startsWith('补剂')) {
    return scope != SourceScope.foodOnly;
  }
  return true;
}
