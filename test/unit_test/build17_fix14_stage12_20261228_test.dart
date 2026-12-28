import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/data/data_source/custom_meal_data_source.dart';
import 'package:opennutritracker/core/data/repository/config_repository.dart';
import 'package:opennutritracker/core/data/repository/favourite_meal_repository.dart';
import 'package:opennutritracker/core/data/repository/intake_repository.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/log_tray.dart';
import 'package:opennutritracker/features/add_meal/util/per_dose.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/daily_nutrient_panel.dart';
import 'package:opennutritracker/features/edit_meal/presentation/bloc/edit_meal_bloc.dart';
import 'package:opennutritracker/features/settings/domain/custom_food_text_import.dart';
import 'package:opennutritracker/features/settings/domain/full_backup.dart';

class _Fake
    implements
        GetConfigUsecase,
        CustomMealDataSource,
        ConfigRepository,
        FavouriteMealRepository,
        IntakeRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

MealEntity _meal({
  double? sodium100,
  double? caffeine100,
  double? vitaminB6100,
  String? mealUnit = 'g',
  String? servingUnit,
  double? servingQuantity,
  String? servingSize,
  Map<String, double>? extra,
}) => MealEntity(
  code: null,
  name: 'test',
  brands: null,
  url: null,
  mealQuantity: '100',
  mealUnit: mealUnit,
  servingQuantity: servingQuantity,
  servingUnit: servingUnit,
  servingSize: servingSize,
  source: MealSourceEntity.custom,
  nutriments: MealNutrimentsEntity(
    energyKcal100: null,
    carbohydrates100: null,
    fat100: null,
    proteins100: null,
    sugars100: null,
    saturatedFat100: null,
    fiber100: null,
    sodium100: sodium100,
    vitaminB6100: vitaminB6100,
    extraNutrients100: {
      if (caffeine100 != null) 'caffeine': caffeine100,
      ...?extra,
    },
  ),
);

IntakeEntity _intake(MealEntity meal, DateTime at, {double amount = 100}) =>
    IntakeEntity(
      id: 'x${at.day}-${meal.hashCode}-$amount',
      unit: 'g',
      amount: amount,
      type: IntakeTypeEntity.lunch,
      meal: meal,
      dateTime: at,
    );

void main() {
  final day = DateTime(2026, 12, 26, 12);

  group('P0-01 per-dose supplement', () {
    test('legacy 1片/g record normalises to 1 dose, values untouched', () {
      final legacy = _meal(
        vitaminB6100: 500,
        mealUnit: 'g',
        servingUnit: 'g',
        servingQuantity: null,
        servingSize: '1片',
      );
      final n = normalizePerDoseMeal(legacy);
      expect(n.mealUnit, '片');
      expect(n.servingUnit, '片');
      expect(n.servingQuantity, 1);
      expect(n.mealQuantity, '1');
      expect(n.nutriments.vitaminB6100, 500);
      // 1 dose = 5mg, 2 = 10mg, 0.5 = 2.5mg (label: 2 capsules = 10mg)
      expect(perDoseNutrientAmount(500, 1), 5);
      expect(perDoseNutrientAmount(500, 2), 10);
      expect(perDoseNutrientAmount(500, 0.5), 2.5);
      expect(perDoseNutrientAmount(null, 1), isNull);
      expect(perDoseNutrientAmount(0, 1), 0);
    });

    test('dose label units and default quantity is 1 serving', () {
      expect(doseUnitFromLabel('每粒'), '粒');
      expect(doseUnitFromLabel('每片'), '片');
      expect(doseUnitFromLabel('每份'), '份');
      final meal = normalizePerDoseMeal(
        _meal(mealUnit: '粒', servingUnit: '粒', servingQuantity: 1),
      );
      final (qty, unit) = defaultQuantityUnit(
        meal,
        usesImperialUnits: false,
        defaultToRawFoodUnits: true,
      );
      expect(qty, 1);
      expect(unit, 'serving');
      expect(quantityUnitOptions(meal), ['serving']);
    });

    test('edit createNewMealEntity preserves dose basis', () async {
      final fake = _Fake();
      final bloc = EditMealBloc(fake, fake, fake, fake, fake);
      final old = normalizePerDoseMeal(
        _meal(
          vitaminB6100: 500,
          mealUnit: '粒',
          servingUnit: '粒',
          servingQuantity: 1,
          servingSize: '1粒',
        ),
      );
      // Form shows per-dose B6 5mg, base quantity 1.
      final edited = bloc.createNewMealEntity(
        old,
        'B6',
        '',
        '',
        '',
        '1',
        'g',
        '',
        '',
        '',
        '',
        nutrientTexts: const {'vitaminB6': '5'},
      );
      expect(edited.mealUnit, '粒');
      expect(edited.servingUnit, '粒');
      expect(edited.servingQuantity, 1);
      expect(edited.servingSize, '1粒');
      expect(edited.nutriments.vitaminB6100, 500);
      await bloc.close();
    });
  });

  group('P0-02 over-line three-state + caffeine', () {
    List<UlWarning> warn(MealEntity candidate) => ulWarningsForCandidate(
      todayIntakes: [_intake(_meal(sodium100: 2100), day)],
      candidate: candidate,
      candidateGrams: 100,
      candidateIsSupplement: false,
      day: day,
      targetIsToday: false,
    );

    test('explicit zero candidate: risk stays, adds none', () {
      final w = warn(
        _meal(sodium100: 0),
      ).firstWhere((w) => w.nutrientId == 'sodium');
      expect(w.state, UlWarningState.overZeroCandidate);
      final text = w.text(const Locale('zh'), isSupplement: false);
      expect(text, contains('已过量'));
      expect(text, contains('明确含 0'));
      expect(text, contains('不增加此风险'));
    });

    test('unknown candidate: cannot judge, not safe', () {
      final w = warn(_meal()).firstWhere((w) => w.nutrientId == 'sodium');
      expect(w.state, UlWarningState.overUnknownCandidate);
      final text = w.text(const Locale('zh'), isSupplement: false);
      expect(text, contains('含量未知'));
      expect(text, contains('不能判断'));
      expect(text, contains('不等于安全'));
    });

    test('positive candidate: still over with increment', () {
      final w = warn(
        _meal(sodium100: 30),
      ).firstWhere((w) => w.nutrientId == 'sodium');
      expect(w.state, UlWarningState.over);
      expect(w.text(const Locale('zh'), isSupplement: false), contains('2130'));
    });

    test('caffeine single dose 230mg warns under day line', () {
      final w = ulWarningsForCandidate(
        todayIntakes: const [],
        candidate: _meal(caffeine100: 230),
        candidateGrams: 100,
        candidateIsSupplement: false,
        day: day,
        targetIsToday: false,
      ).firstWhere((w) => w.nutrientId == 'caffeine');
      expect(w.state, UlWarningState.caffeineSingleDose);
      expect(
        w.text(const Locale('zh'), isSupplement: false),
        contains('单次参考 200'),
      );
    });
  });

  test('decimal comma salt 1,25g = 1.25g / sodium 500mg', () {
    final parsed = parseCustomFoodText(
      'QA12 salt comma: 100 kcal | protein 10g | carbs 10g | fat 2g | salt 1,25g',
    );
    expect(parsed.meals, hasLength(1));
    expect(parsed.meals.single.nutriments.salt100, 1.25);
    expect(parsed.meals.single.nutriments.sodium100, 500);
  });

  test('backup missing trackedDays recomputes day summary', () {
    final intakes = [
      _intake(
        MealEntity(
          code: null,
          name: 'a',
          brands: null,
          url: null,
          mealQuantity: '100',
          mealUnit: 'g',
          servingQuantity: null,
          servingUnit: null,
          servingSize: null,
          source: MealSourceEntity.custom,
          nutriments: const MealNutrimentsEntity(
            energyKcal100: 100,
            carbohydrates100: 10,
            fat100: 2,
            proteins100: 5,
            sugars100: 1,
            saturatedFat100: 0.5,
            fiber100: 1,
            sodium100: 1800,
          ),
        ),
        DateTime(2026, 12, 15, 12),
      ),
    ];
    final rows = recomputeMissingTrackedDays(
      allIntakes: intakes,
      existingDays: const [],
      daysToRecompute: {DateTime(2026, 12, 15)},
      fallbackCalorieGoal: 2447,
    );
    expect(rows, hasLength(1));
    expect(rows.single.caloriesTracked, 100);
    expect(rows.single.calorieGoal, 2447);
    expect(rows.single.carbsTracked, 10);
  });

  test('iron/manganese range label marks safe level', () {
    NutrientResult r(String id, double lower, double upper) => NutrientResult(
      nutrientId: id,
      total: 41,
      lowerBudget: lower,
      upperBudget: upper,
      lowerStrength: BudgetStrength.official,
      upperStrength: BudgetStrength.safeLevel,
      scope: SourceScope.allSources,
      pureUpperLimit: false,
      upperLimitKind: UpperLimitKind.bounded,
      referencePointBudget: null,
      status: BudgetStatus.over,
      missingRecords: 0,
      note: null,
    );
    expect(budgetBoundLabelZh(r('iron', 11, 40)), contains('安全水平'));
    expect(budgetBoundLabelZh(r('iron', 11, 40)), contains('非UL'));
    expect(budgetBoundLabelZh(r('manganese', 3, 8)), contains('安全水平'));
  });

  test('summary budgets keep niacin scope, merge vitamin C all-source', () {
    final defs = budgetDefinitionsFor(weekly: false, sex: BudgetSex.male);
    final budgets = summaryBudgetsForPanel(defs);
    final nicotinic = budgets.firstWhere(
      (b) => b.nutrientId == 'nicotinicAcid',
    );
    expect(nicotinic.scope, SourceScope.supplementAndFortified);
    final vitC = budgets.firstWhere((b) => b.nutrientId == 'vitaminC');
    expect(vitC.scope, SourceScope.allSources);
    expect(vitC.lower?.amount, 110);
    expect(vitC.upper?.amount, 2000);
    expect(vitC.upper?.strength, BudgetStrength.softLimit);
  });

  test('vitamin C T6 definition is all-source', () {
    final defs = budgetDefinitionsFor(weekly: false, sex: BudgetSex.male);
    final vitCUpper = defs
        .expand((l) => l.nutrients)
        .where(
          (b) =>
              b.nutrientId == 'vitaminC' &&
              b.upper?.strength == BudgetStrength.softLimit,
        )
        .single;
    expect(vitCUpper.scope, SourceScope.allSources);
  });

  test('K2 unknown when no record carries it, explicit 0 known', () {
    final unknown = vitaminSplitTotals([
      _intake(_meal(extra: {'vitaminD3': 1500}), day, amount: 1),
    ]);
    expect(unknown.k2Known, isFalse);
    expect(unknown.k2Ug, 0);
    final explicitZero = vitaminSplitTotals([
      _intake(_meal(extra: {'vitaminK2': 0}), day, amount: 1),
    ]);
    expect(explicitZero.k2Known, isTrue);
    expect(explicitZero.k2Ug, 0);
  });

  test('deferred notes: zinc phytate, beta-carotene, 5-MTHF', () {
    final daily = budgetDefinitionsFor(weekly: false, sex: BudgetSex.male);
    final weekly = budgetDefinitionsFor(weekly: true, sex: BudgetSex.male);
    final notes = [
      for (final l in [...daily, ...weekly])
        for (final b in l.nutrients) b.note ?? '',
    ].join('\n');
    expect(notes, contains('植酸未知')); // fix23 four tiers landed
    expect(notes, contains('β-胡萝卜素专属字段按6:1计入T4总活性')); // fix24 landed
    expect(notes, contains('T4 DFE=N+1.7F+1.7G+kS')); // fix24 landed
  });
}
