// fix23: weight lock, diff precision, caffeine same-meal,
// zinc phytate tiers, detection-limit interval.
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/fix23_rules.dart';
import 'package:opennutritracker/core/utils/numeric_input_guard.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';

MealEntity _meal(String name, MealNutrimentsEntity n) => MealEntity(
  code: null,
  name: name,
  brands: null,
  url: null,
  mealQuantity: '100',
  mealUnit: 'g',
  servingQuantity: null,
  servingUnit: null,
  servingSize: null,
  source: MealSourceEntity.custom,
  nutriments: n,
);

IntakeEntity _intake(
  MealEntity m, {
  IntakeTypeEntity type = IntakeTypeEntity.breakfast,
}) => IntakeEntity(
  id: 'x-${m.name}-${type.name}',
  unit: 'g',
  amount: 100,
  type: type,
  meal: m,
  dateTime: DateTime(2026, 12, 28, 8),
);

void main() {
  test('BUILD stamp fix23', () {
    expect(AppConst.buildTag, '20261227-17.fix25');
  });

  test('weight lock: latest on/before day, future ignored', () {
    final entries = [
      (date: DateTime(2026, 12, 20), kg: 80.0),
      (date: DateTime(2026, 12, 25), kg: 79.0),
      (date: DateTime(2026, 12, 29), kg: 78.0),
    ];
    final locked = weightForDay(entries, DateTime(2026, 12, 28));
    expect(locked?.$1, 79.0);
    expect(locked?.$2, DateTime(2026, 12, 25));
    expect(weightForDay(entries, DateTime(2026, 12, 19)), isNull);
  });

  test('diff follows raw display precision', () {
    expect(diffDisplayText(3301.4, 2720.4), '581');
    expect(diffDisplayText(10.25, 3.15, decimals: 1), '7.2'); // 10.3-3.1 display
  });

  test('caffeine same-meal cumulative warns, other meal does not', () {
    MealNutrimentsEntity caff(double mg) => MealNutrimentsEntity(
      energyKcal100: 0,
      carbohydrates100: null,
      fat100: null,
      proteins100: null,
      sugars100: null,
      saturatedFat100: null,
      fiber100: null,
      extraNutrients100: {'caffeine': mg},
    );
    final candidate = _meal('cand', caff(120));
    bool warns(IntakeTypeEntity existingType) => ulWarningsForCandidates(
      todayIntakes: [
        _intake(_meal('old', caff(120)), type: existingType),
      ],
      candidates: [
        (meal: candidate, grams: 100.0, isSupplement: false),
      ],
      day: DateTime(2026, 12, 28),
    ).any((w) => w.state == UlWarningState.caffeineSingleDose);
    // Candidate type defaults snack in warning layer; existing
    // snack 120 + candidate 120 = 240 > 200 same-meal.
    expect(warns(IntakeTypeEntity.snack), isTrue);
    expect(warns(IntakeTypeEntity.breakfast), isFalse);
  });

  test('zinc phytate tiers + unknown lowest + UL independent', () {
    expect(zincPhytateTier(female: false, phytateMgPerDay: 900).priMg, 14.0);
    expect(zincPhytateTier(female: false, phytateMgPerDay: 300).priMg, 9.4);
    expect(zincPhytateTier(female: true, phytateMgPerDay: 2000).priMg, 12.7);
    final unknown = zincPhytateTier(female: false);
    expect(unknown.unknown, isTrue);
    expect(unknown.priMg, 9.4);
    final defs = budgetDefinitionsFor(
      weekly: true,
      phytateMgPerDay: 900,
    );
    final zinc = defs
        .expand((l) => l.nutrients)
        .firstWhere(
          (n) => n.nutrientId == 'zinc' && n.lower != null,
        );
    expect(zinc.lower!.amount, closeTo(14.0 * 7, 0.001));
    expect(zinc.upper!.amount, 175);
    expect(zinc.note, contains('900mg档'));
    final defsUnknown = budgetDefinitionsFor(weekly: true);
    final zincUnknown = defsUnknown
        .expand((l) => l.nutrients)
        .firstWhere((n) => n.nutrientId == 'zinc' && n.lower != null);
    expect(zincUnknown.note, contains('可能低估'));
  });

  test('phytate catalog field exists', () {
    expect(
      nutrientFieldCatalog.any((d) => d.id == 'phytate' && d.unit == 'mg'),
      isTrue,
    );
  });

  test('detection limit interval parse + guard + storage', () {
    expect(detectionLimitUpper('<5'), 5);
    expect(detectionLimitUpper('≤0,5'), 0.5);
    expect(detectionLimitUpper('5'), isNull);
    expect(isInvalidNumericInput('<5'), isFalse);
    expect(isInvalidNumericInput('<x'), isTrue);
    final entity = nutrimentsFromNutrientValues(
      {'sodium': 5},
      lodIds: {'sodium'},
    );
    expect(entity.sodium100, 5);
    expect(entity.extraNutrients100?['lod:sodium'], 5);
    expect(lodRangeText(2000, 5, 'mg'), contains('1995–≤2000mg'));
  });

  test('import result counts: re-import 0 added, duplicates explicit', () {
    final first = importResultCounts(['a'], ['a', 'b', 'c']);
    expect(first.added, 2);
    expect(first.duplicates, 1);
    final again = importResultCounts(['a', 'b', 'c'], ['a', 'b', 'c']);
    expect(again.added, 0);
    expect(again.duplicates, 3);
    expect(importResultLabelZh(0, 3), contains('记录条数不增'));
    expect(importResultLabelZh(2, 1), '新增 2 条，跳过重复 1 条');
  });

  test('Astra LOD judgement lower definite upper exclude', () {
    expect(
      lodJudgement(lower: 1999, upper: 2000, upperOpen: true, threshold: 2000, strict: true),
      LodJudgement.excluded,
    );
    expect(
      lodJudgement(lower: 1999, upper: 2000, upperOpen: false, threshold: 2000, strict: true),
      LodJudgement.possibleConflict,
    );
    expect(
      lodJudgement(lower: 2000, upper: 2005, upperOpen: true, threshold: 2000, strict: true),
      LodJudgement.definiteConflict,
    );
    expect(
      lodJudgement(lower: 90.5, upper: 91.5, upperOpen: true, threshold: 91, strict: false),
      LodJudgement.possibleConflict,
    );
  });

  test('Astra folate 5-MTHF tiers and UL occupancy', () {
    expect(folateAstra(natural: 160, folicAcid: 100, fortified5Mthf: 0, supplement5Mthf: 0).dfe, 330);
    expect(folateAstra(natural: 0, folicAcid: 0, fortified5Mthf: 0, supplement5Mthf: 400).dfe, 800);
    final mixed = folateAstra(natural: 0, folicAcid: 100, fortified5Mthf: 100, supplement5Mthf: 300);
    expect(mixed.dfe, 850);
    expect(mixed.ulOccupancy, 500);
  });

  test('Astra DHA screening ratio strict 0.3', () {
    expect(dhaScreenedMg(dhaMg: 1100, epaMg: 220), 1100);
    expect(dhaScreenedMg(dhaMg: 1100, epaMg: 330), 0);
    expect(dhaScreenedMg(dhaMg: 1100), isNull);
    expect(betaCaroteneRe(3300), 550);
  });

  test('Astra phosphorus/copper T1 ADI per-kg rows live', () {
    final daily = budgetDefinitionsFor(weekly: false);
    final rows = daily.expand((l) => l.nutrients).toList();
    final p = rows.firstWhere((n) => n.ruleId == 'phosphates-adi');
    expect(p.deferred, isFalse);
    expect(p.upper!.amount, 40);
    final cu = rows.firstWhere((n) => n.ruleId == 'copper-adi');
    expect(cu.upper!.amount, 0.07);
  });
}
