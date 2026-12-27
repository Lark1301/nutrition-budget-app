import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';

IntakeEntity _intake({
  String name = 'test food',
  double amount = 100,
  IntakeTypeEntity type = IntakeTypeEntity.breakfast,
  double? magnesium100,
  double? niacin100,
  double? sugars100,
  double? vitaminD100,
  Map<String, double>? extra,
  List<String>? estimatedIds,
}) => IntakeEntity(
  id: 'x$name$amount${type.name}',
  unit: 'g',
  amount: amount,
  type: type,
  dateTime: DateTime(2026, 12, 27, 12),
  meal: MealEntity(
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
    nutriments: MealNutrimentsEntity(
      energyKcal100: 100,
      carbohydrates100: 10,
      fat100: 1,
      proteins100: 5,
      sugars100: sugars100,
      saturatedFat100: 0.5,
      fiber100: 1,
      magnesium100: magnesium100,
      niacin100: niacin100,
      vitaminD100: vitaminD100,
      extraNutrients100: extra,
      estimatedNutrientIds: estimatedIds,
    ),
  ),
);

NutrientResult _nutrient(
  List<LevelResult> levels,
  String id,
  SourceScope scope,
) => levels
    .expand((l) => l.nutrients)
    .firstWhere((n) => n.nutrientId == id && n.scope == scope);

void main() {
  group('BUILD-15 magnesium fortified scope (A14)', () {
    // A14: 320mg natural food + 200mg supplement + 60mg fortified
    // food. The 250mg cap counts supplement+fortified only = 260mg
    // (over); the natural 320mg must not enter the cap, and the
    // fortified 60mg must not escape it.
    final intakes = [
      _intake(name: '天然食物', magnesium100: 320),
      _intake(name: '镁片', type: IntakeTypeEntity.supplement, magnesium100: 200),
      _intake(name: '【强化】谷物', magnesium100: 60),
    ];

    test('sources resolve food / supplement / fortifiedFood', () {
      expect(intakeSourceOf(intakes[0]), IntakeSource.food);
      expect(intakeSourceOf(intakes[1]), IntakeSource.supplement);
      expect(intakeSourceOf(intakes[2]), IntakeSource.fortifiedFood);
      // Plain 强化 without the bracket marker is fortified too.
      expect(
        intakeSourceOf(_intake(name: '钙强化牛奶')),
        IntakeSource.fortifiedFood,
      );
      expect(
        intakeSourceOf(_intake(name: 'fortified cereal')),
        IntakeSource.fortifiedFood,
      );
    });

    test('cap total is 260mg (200+60), natural 320 excluded, over', () {
      final levels = BudgetEngine.evaluateDay(
        defaultDailyLevelDefinitions,
        budgetRecordsFromIntakes(intakes),
        DateTime(2026, 12, 27),
        bodyWeightKg: 70,
      );
      final cap = _nutrient(
        levels,
        'magnesium',
        SourceScope.supplementAndFortified,
      );
      expect(cap.total, closeTo(260, 1e-9));
      expect(cap.upperBudget, closeTo(250, 1e-9));
      expect(cap.status, BudgetStatus.over);
      // Food-side floor row counts natural + fortified (380mg),
      // not the supplement.
      final floor = _nutrient(levels, 'magnesium', SourceScope.foodOnly);
      expect(floor.total, closeTo(380, 1e-9));
    });

    test('measured detail for the cap scope also sums to 260', () {
      final detail = budgetMeasuredDetailsFromIntakes(
        intakes,
        'magnesium',
        SourceScope.supplementAndFortified,
      );
      expect(detail.total, closeTo(260, 1e-9));
      expect(detail.records, 2);
    });
  });

  group('BUILD-15 niacin NE never conservatively nicotinic acid', () {
    test('supplement NE-only 16mg: 待核, no cap warning', () {
      final a = niacinFormAssessmentFromIntakes([
        _intake(
          name: '复合维生素',
          type: IntakeTypeEntity.supplement,
          niacin100: 16,
        ),
      ]);
      expect(a.unspecifiedNeMg, closeTo(16, 1e-9));
      expect(a.nicotinicAcidMg, 0);
      expect(a.hasCapWarning, isFalse);
      expect(a.needsFormCheck, isTrue);
      expect(a.labelZh, contains('待核'));
      expect(a.labelZh, contains('不按烟酸保守计'));
      // Adapter record itself never synthesises nicotinicAcid.
      final record = budgetRecordFromIntake(
        _intake(
          name: '复合维生素',
          type: IntakeTypeEntity.supplement,
          niacin100: 16,
        ),
      );
      expect(record.amounts.containsKey('nicotinicAcid'), isFalse);
      expect(record.amounts['niacinNE'], 16);
    });

    test('even huge unspecified NE only 待核, never warns', () {
      final a = niacinFormAssessmentFromIntakes([
        _intake(
          name: '复合维生素',
          type: IntakeTypeEntity.supplement,
          niacin100: 1000,
        ),
      ]);
      expect(a.hasCapWarning, isFalse);
      expect(a.needsFormCheck, isTrue);
    });

    test('explicit nicotinic acid warns only strictly over 10mg', () {
      final at = niacinFormAssessmentFromIntakes([
        _intake(
          name: '烟酸片',
          type: IntakeTypeEntity.supplement,
          niacin100: 10,
          extra: const {'nicotinicAcid': 10},
        ),
      ]);
      expect(at.nicotinicAcidOverCap, isFalse);
      expect(at.needsFormCheck, isFalse);
      final over = niacinFormAssessmentFromIntakes([
        _intake(
          name: '烟酸片',
          type: IntakeTypeEntity.supplement,
          niacin100: 16,
          extra: const {'nicotinicAcid': 16},
        ),
      ]);
      expect(over.nicotinicAcidOverCap, isTrue);
      expect(over.hasCapWarning, isTrue);
      expect(over.labelZh, contains('明确烟酸'));
    });

    test('explicit nicotinamide warns only strictly over 900mg', () {
      final ok = niacinFormAssessmentFromIntakes([
        _intake(
          name: '烟酰胺片',
          type: IntakeTypeEntity.supplement,
          niacin100: 500,
          extra: const {'nicotinamide': 500},
        ),
      ]);
      expect(ok.hasCapWarning, isFalse);
      expect(ok.needsFormCheck, isFalse);
      final over = niacinFormAssessmentFromIntakes([
        _intake(
          name: '烟酰胺片',
          type: IntakeTypeEntity.supplement,
          niacin100: 950,
          extra: const {'nicotinamide': 950},
        ),
      ]);
      expect(over.nicotinamideOverCap, isTrue);
      expect(over.labelZh, contains('明确烟酰胺'));
    });

    test('partial split: remainder is 待核, explicit part judged', () {
      final a = niacinFormAssessmentFromIntakes([
        _intake(
          name: '复合维生素',
          type: IntakeTypeEntity.supplement,
          niacin100: 16,
          extra: const {'nicotinamide': 10},
        ),
      ]);
      expect(a.nicotinamideMg, closeTo(10, 1e-9));
      expect(a.unspecifiedNeMg, closeTo(6, 1e-9));
      expect(a.hasCapWarning, isFalse);
    });

    test('ordinary food NE is out of scope entirely', () {
      final a = niacinFormAssessmentFromIntakes([
        _intake(name: '鸡胸肉', niacin100: 30),
      ]);
      expect(a.unspecifiedNeMg, 0);
      expect(a.needsFormCheck, isFalse);
      expect(a.hasCapWarning, isFalse);
    });

    test('fortified NE-only also 待核; estimated NE flagged', () {
      final a = niacinFormAssessmentFromIntakes([
        _intake(
          name: '【强化】谷物',
          niacin100: 16,
          estimatedIds: const ['niacinNE'],
        ),
      ]);
      expect(a.unspecifiedNeMg, closeTo(16, 1e-9));
      expect(a.estimateInvolved, isTrue);
      expect(a.hasCapWarning, isFalse);
    });
  });

  group('BUILD-15 vitamin D: no 0.55-weighted total', () {
    test('split total is EFSA-equal; legacy alias equals it', () {
      final split = vitaminSplitTotals([
        _intake(
          name: '补剂',
          type: IntakeTypeEntity.supplement,
          extra: const {'vitaminD2': 20, 'vitaminD3': 30, 'vitaminK2': 100},
        ),
      ]);
      expect(split.dTotalEfsaUg, 50);
      // ignore: deprecated_member_use_from_same_package
      expect(split.potencyEstimateUg, 50); // not 20*0.55+30 = 41
      expect(split.k2Ug, 100);
    });

    test('0.55 survives only in the explanation note', () {
      expect(vitaminD2PotencyNoteZh, contains('0.55'));
      expect(vitaminD2PotencyNoteZh, contains('仅作说明'));
      expect(vitaminD2PotencyNoteZh, contains('不做0.55折算'));
    });

    test('judgement sum stays D2+D3+unspecified at face value', () {
      final record = budgetRecordFromIntake(
        _intake(
          name: '补剂',
          type: IntakeTypeEntity.supplement,
          vitaminD100: 10,
          extra: const {'vitaminD2': 20, 'vitaminD3': 30},
        ),
      );
      expect(record.amounts['vitaminD'], 60);
    });
  });

  group('BUILD-15 estimate marks are never reset by the adapter', () {
    test('marked values route to estimates, marks left untouched', () {
      final marks = <String>['magnesium', 'niacinNE'];
      final intake = _intake(
        name: '【强化】谷物',
        magnesium100: 60,
        niacin100: 16,
        estimatedIds: marks,
      );
      final record = budgetRecordFromIntake(intake);
      // Estimated values never enter measured judgement...
      expect(record.amounts.containsKey('magnesium'), isFalse);
      expect(record.amounts.containsKey('niacinNE'), isFalse);
      // ...they surface as declared estimates in the cap scope...
      final estimates = budgetEstimatesFromIntakes([
        intake,
      ], scope: SourceScope.supplementAndFortified);
      expect(estimates['magnesium']!.total, closeTo(60, 1e-9));
      expect(estimates['niacinNE']!.total, closeTo(16, 1e-9));
      // ...and the stored marks are exactly as supplied (the
      // adapter is pure: no reset, no mutation of the list).
      expect(intake.meal.nutriments.estimatedNutrientIds, marks);
      expect(marks, ['magnesium', 'niacinNE']);
    });
  });

  group('BUILD-15 free-sugars known lower bound', () {
    test('juice/honey/syrup total sugars count in full', () {
      final bound = freeSugarsLowerBoundFromIntakes([
        _intake(name: '橙汁', amount: 250, sugars100: 10), // 25g
        _intake(name: '蜂蜜', amount: 20, sugars100: 80), // 16g
        _intake(name: '枫糖浆', amount: 30, sugars100: 60), // 18g
      ]);
      expect(bound.knownGrams, closeTo(59, 1e-9));
      expect(bound.unknownRecords, 0);
      expect(bound.knownRecords, 3);
      expect(bound.labelZh, contains('游离糖至少 59g'));
    });

    test('reported added sugars count; unknown items counted', () {
      final bound = freeSugarsLowerBoundFromIntakes([
        _intake(name: '橙汁', amount: 250, sugars100: 10), // known 25
        _intake(
          name: '饼干',
          sugars100: 20,
          extra: const {'addedSugars': 12},
        ), // known 12
        _intake(name: '牛奶', amount: 250, sugars100: 5), // unknown
        _intake(name: '米饭'), // no sugar data: unknown
        _intake(name: '鸡蛋', sugars100: 0), // known zero
      ]);
      expect(bound.knownGrams, closeTo(37, 1e-9));
      expect(bound.unknownRecords, 2);
      expect(bound.labelZh, contains('至少 37g'));
      expect(bound.labelZh, contains('另有2项未知'));
    });

    test('added + total on a juice record never double-counts', () {
      final bound = freeSugarsLowerBoundFromIntakes([
        _intake(name: '果汁饮料', sugars100: 10, extra: const {'addedSugars': 4}),
      ]);
      expect(bound.knownGrams, closeTo(10, 1e-9)); // max, not 14
      expect(bound.unknownRecords, 0);
    });

    test('estimated sugars cannot raise the known floor', () {
      final bound = freeSugarsLowerBoundFromIntakes([
        _intake(
          name: '橙汁',
          amount: 250,
          sugars100: 10,
          estimatedIds: const ['sugars'],
        ),
        _intake(
          name: '饼干',
          extra: const {'addedSugars': 12},
          estimatedIds: const ['addedSugars'],
        ),
      ]);
      expect(bound.knownGrams, 0);
      expect(bound.unknownRecords, 2);
    });

    test('explicit category, added only: floor rises, rest unknown', () {
      final bound = freeSugarsLowerBoundFromIntakes([
        _intake(name: '蜂蜜柚子茶', extra: const {'addedSugars': 8}),
      ]);
      expect(bound.knownGrams, closeTo(8, 1e-9));
      expect(bound.unknownRecords, 1);
    });
  });
}
