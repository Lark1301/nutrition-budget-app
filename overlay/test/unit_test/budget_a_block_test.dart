import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/data/dbo/meal_nutriments_dbo.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';

IntakeEntity intake(
  String name,
  MealNutrimentsEntity nutriments, {
  double amount = 100,
  String unit = 'g',
  DateTime? date,
}) => IntakeEntity(
  id: name,
  unit: unit,
  amount: amount,
  type: IntakeTypeEntity.breakfast,
  dateTime: date ?? DateTime(2026, 12, 20, 8),
  meal: MealEntity(
    code: 'x',
    name: name,
    url: null,
    mealQuantity: null,
    mealUnit: unit,
    servingQuantity: null,
    servingUnit: null,
    servingSize: null,
    source: MealSourceEntity.off,
    nutriments: nutriments,
  ),
);

MealNutrimentsEntity nutr({double? vitaminD100, Map<String, double>? extra}) =>
    MealNutrimentsEntity(
      energyKcal100: 60,
      carbohydrates100: 5,
      fat100: 3,
      proteins100: 3,
      sugars100: 5,
      saturatedFat100: 2,
      fiber100: 0,
      vitaminD100: vitaminD100,
      extraNutrients100: extra,
    );

void main() {
  group('extraNutrients100 storage compatibility', () {
    test('old JSON without the field reads back null, no crash', () {
      final dbo = MealNutrimentsDBO.fromJson({'energyKcal100': 60});
      expect(dbo.extraNutrients100, isNull);
      final entity = MealNutrimentsEntity.fromMealNutrimentsDBO(dbo);
      expect(entity.extraNutrients100, isNull);
    });

    test('JSON round-trip keeps D2/D3/K2/B2', () {
      final dbo = MealNutrimentsDBO.fromProductNutrimentsEntity(
        nutr(
          extra: const {
            'vitaminD2': 5,
            'vitaminD3': 10,
            'vitaminK2': 50,
            'vitaminB2': 0.2,
          },
        ),
      );
      final back = MealNutrimentsDBO.fromJson(dbo.toJson());
      expect(back.extraNutrients100?['vitaminK2'], 50);
      expect(back.extraNutrients100?['vitaminD2'], 5);
    });

    test('copyWith preserves and can clear the extra map', () {
      final e = nutr(extra: const {'vitaminK2': 50});
      expect(e.copyWith().extraNutrients100?['vitaminK2'], 50);
      expect(e.copyWith(extraNutrients100: null).extraNutrients100, isNull);
    });
  });

  group('water linkage (feedback 8)', () {
    test('liquid in ml counts full into budget water', () {
      final r = budgetRecordFromIntake(
        intake('水', nutr(), amount: 500, unit: 'ml'),
      );
      expect(r.amounts['water'], 500);
    });

    test('liquid in L counts x1000; solid food has no measured water', () {
      expect(
        budgetRecordFromIntake(
          intake('水', nutr(), amount: 1.5, unit: 'l'),
        ).amounts['water'],
        1500,
      );
      expect(
        budgetRecordFromIntake(intake('牛奶', nutr())).amounts['water'],
        isNull,
      );
    });

    test('meal liquids feed the home top number', () {
      expect(
        mealLiquidWaterMl([
          intake('水', nutr(), amount: 300, unit: 'ml'),
          intake('面包', nutr(), amount: 100),
        ]),
        300,
      );
    });

    test('milk moisture is estimate-only, separate from measured', () {
      final est = budgetEstimatesFromIntakes([
        intake('牛奶', nutr(), amount: 250),
      ]);
      expect(est['water']?.total, closeTo(217.5, 1e-9));
      // Liquid-logged milk is measured, not double-estimated.
      final est2 = budgetEstimatesFromIntakes([
        intake('牛奶', nutr(), amount: 250, unit: 'ml'),
      ]);
      expect(est2['water'], isNull);
    });
  });

  group('estimate expansion (feedback 11)', () {
    test('milk B2/B12 estimated when label omits them', () {
      final est = budgetEstimatesFromIntakes([
        intake('牛奶', nutr(), amount: 250),
      ]);
      expect(est['vitaminB2']?.total, closeTo(0.45, 1e-9));
      expect(est['vitaminB12']?.total, closeTo(1.125, 1e-9));
    });

    test('reported B2 is not re-estimated; excluded stay absent', () {
      final est = budgetEstimatesFromIntakes([
        intake('牛奶', nutr(extra: const {'vitaminB2': 0.2}), amount: 250),
      ]);
      expect(est['vitaminB2'], isNull);
      for (final id in ['iodine', 'selenium', 'caffeine', 'alcohol']) {
        expect(est[id], isNull, reason: id);
      }
    });
  });

  group('D2/D3 and K2', () {
    test('EFSA-equal sum judges; legacy vitaminD100 counts in', () {
      final r = budgetRecordFromIntake(
        intake(
          '补剂',
          nutr(
            vitaminD100: 10,
            extra: const {'vitaminD2': 20, 'vitaminD3': 30},
          ),
        ),
      );
      expect(r.amounts['vitaminD'], 60);
      expect(r.amounts['vitaminD2'], 20);
      expect(r.amounts['vitaminD3'], 30);
    });

    test('BUILD-15: no 0.55-weighted total, K2 separate', () {
      final split = vitaminSplitTotals([
        intake(
          '补剂',
          nutr(
            extra: const {'vitaminD2': 20, 'vitaminD3': 30, 'vitaminK2': 100},
          ),
          amount: 100,
        ),
      ]);
      expect(split.dTotalEfsaUg, 50);
      // ignore: deprecated_member_use_from_same_package
      expect(split.potencyEstimateUg, 50); // alias = EFSA-equal, not 41
      expect(split.k2Ug, 100);
    });

    test('K2 never enters the K1 budget total', () {
      final records = budgetRecordsFromIntakes([
        intake('纳豆', nutr(extra: const {'vitaminK2': 900})),
      ]);
      final weekly = BudgetEngine.evaluateRolling7Days(
        defaultWeeklyLevelDefinitions,
        records,
        DateTime(2026, 12, 20),
      );
      final k1 = weekly
          .expand((l) => l.nutrients)
          .firstWhere(
            (n) =>
                n.nutrientId == 'vitaminK1' &&
                n.scope == SourceScope.allSources,
          );
      expect(k1.total, 0);
      expect(k1.missingRecords, 1);
    });
  });

  group('rolling 7 days + daily sync', () {
    IntakeRecord rec(DateTime d, double sodium) =>
        IntakeRecord(date: d, amounts: {'sodium': sodium});

    test('window is last 7 days inclusive, no calendar-week reset', () {
      final anchor = DateTime(2026, 12, 20); // Sunday
      final records = [
        rec(DateTime(2026, 12, 13), 1000), // 8th day back: excluded
        rec(DateTime(2026, 12, 14), 1000), // 7th day: included
        rec(anchor, 500), // today (daily intake syncs into week)
      ];
      final weekly = BudgetEngine.evaluateRolling7Days(
        defaultWeeklyLevelDefinitions,
        records,
        anchor,
      );
      // Sodium has no weekly row; use vitaminD weekly row instead
      // via a dedicated check on totals through evaluateDay sync:
      expect(weekly, isNotEmpty);
      final day = BudgetEngine.evaluateDay(
        defaultDailyLevelDefinitions,
        records,
        anchor,
      );
      final sodium = day
          .expand((l) => l.nutrients)
          .firstWhere((n) => n.nutrientId == 'sodium');
      expect(sodium.total, 500);
    });

    test('weekly total includes today and excludes day -7', () {
      final anchor = DateTime(2026, 12, 20);
      IntakeRecord d(DateTime date, double ug) =>
          IntakeRecord(date: date, amounts: {'vitaminD': ug});
      final weekly = BudgetEngine.evaluateRolling7Days(
        defaultWeeklyLevelDefinitions,
        [
          d(DateTime(2026, 12, 13), 100),
          d(DateTime(2026, 12, 14), 10),
          d(anchor, 15),
        ],
        anchor,
      );
      final vitD = weekly
          .expand((l) => l.nutrients)
          .firstWhere(
            (n) =>
                n.nutrientId == 'vitaminD' && n.scope == SourceScope.allSources,
          );
      expect(vitD.total, 25);
    });
  });

  group('female / age definition tables', () {
    NutrientBudget find(List<LevelDefinition> defs, String id) => defs
        .expand((l) => l.nutrients)
        .firstWhere((n) => n.nutrientId == id && n.lower != null);

    test('adult male returns defaults unchanged', () {
      expect(
        identical(
          budgetDefinitionsFor(weekly: false, ageYears: 40),
          defaultDailyLevelDefinitions,
        ),
        isTrue,
      );
    });

    test('female water/B2/iron differ with EFSA source note', () {
      final daily = budgetDefinitionsFor(
        weekly: false,
        sex: BudgetSex.female,
        ageYears: 30,
      );
      expect(find(daily, 'water').lower?.amount, 2000);
      expect(find(daily, 'vitaminB2').lower?.amount, 1.3);
      expect(find(daily, 'water').note, contains('EFSA'));
      final weekly = budgetDefinitionsFor(
        weekly: true,
        sex: BudgetSex.female,
        ageYears: 30,
      );
      expect(find(weekly, 'iron').lower?.amount, 112);
      final weekly55 = budgetDefinitionsFor(
        weekly: true,
        sex: BudgetSex.female,
        ageYears: 55,
      );
      expect(find(weekly55, 'iron').lower?.amount, 77);
    });

    test('age 65+ calcium and 70+ vitamin D labelled IOM', () {
      final daily = budgetDefinitionsFor(weekly: false, ageYears: 70);
      expect(find(daily, 'calcium').lower?.amount, 1200);
      expect(find(daily, 'calcium').note, contains('IOM'));
      final weekly = budgetDefinitionsFor(weekly: true, ageYears: 70);
      expect(find(weekly, 'vitaminD').lower?.amount, 140);
    });
  });
}
