import 'dart:ui' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';
import 'package:opennutritracker/features/budget_levels/budget_summary_cards.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/panel_compute_cache.dart';

IntakeEntity _intake({
  required String name,
  required DateTime day,
  double amount = 100,
  double energyKcal100 = 100,
  double? sugars100,
  double? saturatedFat100,
  Map<String, double>? extra,
}) => IntakeEntity(
  id: '$name${day.day}$amount',
  unit: 'g',
  amount: amount,
  type: IntakeTypeEntity.breakfast,
  dateTime: day,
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
      energyKcal100: energyKcal100,
      carbohydrates100: 10,
      fat100: 13,
      proteins100: 5,
      sugars100: sugars100,
      saturatedFat100: saturatedFat100,
      fiber100: 1,
      sodium100: 0,
      extraNutrients100: extra,
    ),
  ),
);

NutrientResult _n(List<LevelResult> levels, String id, {SourceScope? scope}) =>
    levels
        .expand((l) => l.nutrients)
        .firstWhere(
          (n) => n.nutrientId == id && (scope == null || n.scope == scope),
        );

void main() {
  final day = DateTime(2026, 12, 27);

  group('BUILD-17 daily grouping', () {
    test('seven tiers once each; T5 structure, T6 supplements, T7 energy', () {
      expect(defaultDailyLevelDefinitions.map((l) => l.level), [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
      ]);
      List<String> ids(int level) => [
        for (final l in defaultDailyLevelDefinitions)
          if (l.level == level)
            for (final n in l.nutrients) n.nutrientId,
      ];
      expect(ids(5), ['carbohydrates', 'fat', 'fibre', 'water']);
      expect(ids(7), ['energy']);
      expect(ids(6), containsAll(['calcium', 'vitaminC', 'vitaminB1']));
      expect(ids(4), isNot(contains('carbohydrates')));
      expect(ids(4), isNot(contains('water')));
      // B6 exactly once, in T2 all-source.
      final b6 = [
        for (final l in defaultDailyLevelDefinitions)
          for (final n in l.nutrients)
            if (n.nutrientId == 'vitaminB6') (l.level, n.scope),
      ];
      expect(b6, [(2, SourceScope.allSources)]);
    });

    test('supplementalDha renamed + deferred in T2; P/Cu T1 deferred', () {
      final dhaLevel = defaultDailyLevelDefinitions.firstWhere(
        (l) => l.nutrients.any((n) => n.nutrientId == 'supplementalDha'),
      );
      expect(dhaLevel.level, 2);
      expect(
        budgetNutrientName(const Locale('zh'), 'supplementalDha'),
        contains('补充DHA（尚未评估）'),
      );
      expect(
        budgetNutrientName(const Locale('en'), 'supplementalDha'),
        contains('not yet evaluated'),
      );
      final r = BudgetEngine.evaluateDay(defaultDailyLevelDefinitions, [
        IntakeRecord(date: day, amounts: {'phosphorus': 800, 'copper': 2}),
      ], day);
      for (final id in ['phosphorus', 'copper']) {
        final row = r
            .expand((l) => l.nutrients)
            .firstWhere((n) => n.nutrientId == id && n.deferred);
        expect(budgetStatusLabelZh(row), '尚未评估', reason: id);
      }
    });

    test('nitrite daily caliber: ADI 0.07mg/kg/day in T1', () {
      final r = BudgetEngine.evaluateDay(
        defaultDailyLevelDefinitions,
        [
          IntakeRecord(date: day, amounts: {'nitrite': 5.0}),
        ],
        day,
        bodyWeightKg: 70,
      );
      final nitrite = _n(r, 'nitrite');
      expect(nitrite.upperBudget, closeTo(4.9, 0.001));
      expect(nitrite.status, BudgetStatus.over);
      final level = r.firstWhere(
        (l) => l.nutrients.any((n) => n.nutrientId == 'nitrite'),
      );
      expect(level.definition.level, 1);
    });
  });

  group('BUILD-17 weekly T3/T5/T7 + coverage', () {
    test('weekly tiers all have rows; T3/T5 daily-derived bounds', () {
      expect(defaultWeeklyLevelDefinitions.map((l) => l.level), [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
      ]);
      for (final l in defaultWeeklyLevelDefinitions) {
        expect(l.nutrients, isNotEmpty, reason: 'T${l.level}');
      }
      final r = BudgetEngine.evaluateRolling7Days(
        defaultWeeklyLevelDefinitions,
        const [],
        day,
        bodyWeightKg: 70,
      );
      expect(_n(r, 'sodium').upperBudget, 14000);
      expect(_n(r, 'sodium').upperComparator, BudgetComparator.lt);
      expect(_n(r, 'fibre').lowerBudget, 175);
      expect(_n(r, 'water').lowerBudget, 17500);
      expect(_n(r, 'methylmercury').weeklyCumulative, isTrue);
      expect(_n(r, 'cadmium').weeklyCumulative, isTrue);
      expect(_n(r, 'nitrite').weeklyCumulative, isFalse);
    });

    test('vitamin D/A weekly = valid-day average + highest + coverage', () {
      final records = [
        IntakeRecord(
          date: DateTime(2026, 12, 26),
          amounts: {'vitaminD': 100, 'vitaminAPreformed': 3000},
        ),
        IntakeRecord(
          date: day,
          amounts: {'vitaminD': 20, 'vitaminAPreformed': 750},
        ),
      ];
      final r = BudgetEngine.evaluateRolling7Days(
        defaultWeeklyLevelDefinitions,
        records,
        day,
        bodyWeightKg: 70,
      );
      final d = _n(r, 'vitaminD', scope: SourceScope.allSources);
      expect(d.validDays, 2);
      expect(d.dailyAverage, 60);
      expect(d.highestDayTotal, 100);
      expect(budgetWeeklyAmountLabelZh(d), contains('日均 60.0µg'));
      expect(budgetWeeklyAmountLabelZh(d), contains('最高日 12月26日'));
      expect(budgetWeeklyAmountLabelZh(d), contains('覆盖（有有效值）2/7天'));
      expect(budgetWeeklyBoundLabelZh(d), contains('100µg'));
      expect(budgetWeeklyBoundLabelZh(d), contains('/天'));
      expect(budgetWeeklyBoundLabelZh(d), isNot(contains('700')));
      final a = _n(r, 'vitaminAPreformed', scope: SourceScope.allSources);
      expect(a.dailyAverage, 1875);
      expect(budgetWeeklyBoundLabelZh(a), isNot(contains('21000')));
      expect(budgetWeeklyBoundLabelZh(a), contains('3000'));
    });

    test('unknown weekly contaminant: 未知, never 0%', () {
      final r = BudgetEngine.evaluateRolling7Days(
        defaultWeeklyLevelDefinitions,
        [
          IntakeRecord(date: day, amounts: {'energy': 500}),
        ],
        day,
        bodyWeightKg: 70,
      );
      final hg = _n(r, 'methylmercury');
      expect(hg.isUnknown, isTrue);
      expect(budgetWeeklyAmountLabelZh(hg), contains('未知'));
      expect(budgetWeeklyAmountLabelZh(hg), isNot(contains('0.0')));
    });

    test('weekly energy summary: recorded-day average, not /7', () {
      final summary = weeklyEnergySummaryFromIntakes([
        _intake(name: 'a', day: DateTime(2026, 12, 7, 9), amount: 2692),
      ], DateTime(2026, 12, 7));
      expect(summary.dailyAverageKcal, 2692);
      expect(summary.coveredDays, 1);
      final text = weeklyEnergySummaryText(const Locale('zh'), summary);
      expect(text, contains('有记录日均 2692 kcal'));
      expect(text, contains('覆盖 1/7 天（完整周均值待定）'));
      expect(text, isNot(contains('385')));
    });
  });

  group('BUILD-17 A04 plan same source', () {
    test('plan 3301: T7, saturated denominator, weekly energy agree', () {
      final defs = budgetDefinitionsFor(
        weekly: false,
        personalTdeeKcal: 3224,
        planKcal: 3301,
      );
      final r = BudgetEngine.evaluateDay(
        defs,
        [
          IntakeRecord(
            date: day,
            amounts: {'energy': 2720, 'saturatedFat': 25.3},
          ),
        ],
        day,
        referenceEnergyKcal: 3301,
        referenceEnergyIsPersonal: true,
      );
      expect(_n(r, 'energy').lowerBudget, 3301);
      expect(_n(r, 'energy').upperBudget, 3301);
      expect(_n(r, 'saturatedFat').upperBudget, closeTo(36.68, 0.01));
      final weeklyDefs = budgetDefinitionsFor(
        weekly: true,
        personalTdeeKcal: 3224,
        planKcal: 3301,
      );
      final w = BudgetEngine.evaluateRolling7Days(
        weeklyDefs,
        [
          IntakeRecord(date: day, amounts: {'energy': 2720}),
        ],
        day,
        referenceEnergyKcal: 3301,
        referenceEnergyIsPersonal: true,
      );
      expect(_n(w, 'energy').upperBudget, 3301 * 7);
      expect(budgetWeeklyBoundLabelZh(_n(w, 'energy')), contains('3301'));
    });

    test('calculation note syncs to plan, maintenance not denominator', () {
      final e = estimatePersonalEnergy(
        sex: BudgetSex.male,
        ageYears: 40,
        weightKg: 80,
        heightCm: 180,
        activity: BudgetActivityLevel.active,
      );
      final label = personalEnergyBasisLabelZh(
        e,
        planKcal: 3301,
        planFromSelectedDay: true,
      );
      expect(label, contains('所选日计划3301 kcal'));
      expect(label, contains('不作分母'));
      expect(label, isNot(contains('按此TDEE换算')));
    });

    test('cache key contains plan', () {
      String key(double? plan) => panelComputeKey(
        panel: 'budgetLevelPanel',
        weekly: false,
        anchor: day,
        records: (1, 2),
        inputs: {'planKcal': plan},
      );
      expect(key(3301), isNot(key(2848)));
      expect(key(null), isNot(key(3301)));
    });
  });

  group('BUILD-17 diary sodium + free sugars single caliber', () {
    test('sodium unknown not 0.0, bound strict <2000, at-line over', () {
      final r = BudgetEngine.evaluateDay(defaultDailyLevelDefinitions, [
        IntakeRecord(date: day, amounts: {'energy': 500}),
      ], day);
      final sodium = _n(r, 'sodium');
      expect(sodium.isUnknown, isTrue);
      expect(budgetAmountLabelZh(sodium), contains('未知'));
      expect(budgetAmountLabelZh(sodium), isNot(contains('0.0')));
      expect(budgetBoundLabelZh(sodium), contains('<2000'));
      final atLine = BudgetEngine.evaluateDay(defaultDailyLevelDefinitions, [
        IntakeRecord(date: day, amounts: {'sodium': 2000}),
      ], day);
      expect(_n(atLine, 'sodium').status, BudgetStatus.over);
    });

    test('free-sugar floor is the row total; unknown counted once', () {
      final intakes = [
        _intake(
          name: '橙汁',
          day: day,
          amount: 200,
          sugars100: 10,
          extra: const {'addedSugars': 4},
        ),
        _intake(
          name: '蛋糕',
          day: day,
          sugars100: 20,
          extra: const {'addedSugars': 12},
        ),
        _intake(name: '米饭', day: day),
      ];
      final r = BudgetEngine.evaluateDay(
        budgetDefinitionsFor(weekly: false, planKcal: 3301),
        budgetRecordsFromIntakes(intakes),
        day,
        referenceEnergyKcal: 3301,
        referenceEnergyIsPersonal: true,
      );
      final sugar = _n(r, 'addedSugars');
      expect(sugar.total, 32);
      expect(sugar.missingRecords, 1);
      expect(budgetAmountLabelZh(sugar), contains('至少 32.0g'));
      expect(budgetAmountLabelZh(sugar), contains('另有1项组成未知'));
      expect(
        budgetNutrientName(const Locale('zh'), 'addedSugars'),
        '游离糖（已知下界）',
      );
      // Estimate layer must not re-estimate the juice floor.
      final estimates = budgetEstimatesFromIntakes(intakes);
      expect(estimates['addedSugars']?.total ?? 0, 0);
    });
  });

  group('BUILD-17 salmon saturated-fat warning', () {
    List<IntakeEntity> dayIntakes(double saturated) => [
      _intake(
        name: '全天已记',
        day: day,
        energyKcal100: 2720,
        saturatedFat100: saturated,
        sugars100: 0,
      ),
    ];
    MealEntity salmon() => _intake(
      name: 'Salmon fillet',
      day: day,
      energyKcal100: 208,
      saturatedFat100: 2,
      sugars100: 0,
    ).meal;

    test('1g and 50g salmon on 25.3g day, plan 3301: no warning', () {
      for (final grams in [1.0, 50.0]) {
        final warnings = ulWarningsForCandidate(
          todayIntakes: dayIntakes(25.3),
          candidate: salmon(),
          candidateGrams: grams,
          candidateIsSupplement: false,
          day: day,
          planKcal: 3301,
          personalTdeeKcal: 3224,
        );
        expect(
          warnings.where((w) => w.nutrientId == 'saturatedFat'),
          isEmpty,
          reason: '${grams}g',
        );
      }
    });

    test('root cause: 2000kcal fallback denominator did warn', () {
      final warnings = ulWarningsForCandidate(
        todayIntakes: dayIntakes(25.3),
        candidate: salmon(),
        candidateGrams: 1,
        candidateIsSupplement: false,
        day: day,
      );
      final sat = warnings.firstWhere((w) => w.nutrientId == 'saturatedFat');
      expect(sat.state, UlWarningState.over);
      expect(sat.upperDaily, closeTo(22.22, 0.01));
    });

    test('positive crossing: 30g day + 400g salmon crosses plan cap', () {
      final warnings = ulWarningsForCandidate(
        todayIntakes: dayIntakes(30),
        candidate: salmon(),
        candidateGrams: 400,
        candidateIsSupplement: false,
        day: day,
        planKcal: 3301,
        personalTdeeKcal: 3224,
      );
      final sat = warnings.firstWhere((w) => w.nutrientId == 'saturatedFat');
      expect(sat.state, UlWarningState.crosses);
      expect(sat.upperDaily, closeTo(36.68, 0.01));
    });
  });
}
