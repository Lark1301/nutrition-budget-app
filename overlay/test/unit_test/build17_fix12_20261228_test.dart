import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';

MealEntity _meal({double? sodium100, double? mercury100, bool estimated = false}) =>
    MealEntity(
      code: null,
      name: 'test',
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
        sugars100: 1,
        saturatedFat100: 0.5,
        fiber100: 1,
        sodium100: sodium100,
        extraNutrients100: mercury100 == null
            ? null
            : {'methylmercury': mercury100},
        estimatedNutrientIds: estimated ? ['methylmercury'] : null,
      ),
    );

IntakeEntity _intake(MealEntity meal, DateTime at) => IntakeEntity(
  id: 'x${at.day}${meal.nutriments.sodium100}',
  unit: 'g',
  amount: 100,
  type: IntakeTypeEntity.lunch,
  meal: meal,
  dateTime: at,
);

void main() {
  final day = DateTime(2026, 12, 26, 12);

  test('sodium 2200 wording says 将超上限', () {
    final w = ulWarningsForCandidate(
      todayIntakes: [_intake(_meal(sodium100: 1800), day)],
      candidate: _meal(sodium100: 400),
      candidateGrams: 100,
      candidateIsSupplement: false,
      day: day,
      targetIsToday: false,
    ).firstWhere((w) => w.nutrientId == 'sodium');
    expect(w.state, UlWarningState.crosses);
    expect(w.text(const Locale('zh'), isSupplement: false), contains('将超上限'));
    expect(w.text(const Locale('zh'), isSupplement: false), contains('2200'));
  });

  test('A19 selected-day window: prior 85 + candidate 8 warns', () {
    final w = ulWarningsForCandidate(
      todayIntakes: const [],
      priorWeekIntakes: [_intake(_meal(mercury100: 85), DateTime(2026, 12, 25, 12))],
      candidate: _meal(mercury100: 8),
      candidateGrams: 100,
      candidateIsSupplement: false,
      day: day,
      targetIsToday: false,
      bodyWeightKg: 70,
    ).firstWhere((w) => w.nutrientId == 'methylmercury');
    expect(w.state, UlWarningState.crosses);
    expect(w.text(const Locale('zh'), isSupplement: false), contains('将超周上限'));
  });

  test('estimated mercury candidate: 可能超, not definite', () {
    final w = ulWarningsForCandidate(
      todayIntakes: const [],
      priorWeekIntakes: [_intake(_meal(mercury100: 85), DateTime(2026, 12, 25, 12))],
      candidate: _meal(mercury100: 8, estimated: true),
      candidateGrams: 100,
      candidateIsSupplement: false,
      day: day,
      targetIsToday: false,
      bodyWeightKg: 70,
    ).firstWhere((w) => w.nutrientId == 'methylmercury');
    expect(w.estimateInvolved, isTrue);
    expect(w.text(const Locale('zh'), isSupplement: false), contains('可能超上限'));
  });

  test('weekly headline percent is measured only, estimate separate', () {
    final r = NutrientResult(
      nutrientId: 'methylmercury',
      total: 85,
      lowerBudget: null,
      upperBudget: 91,
      lowerStrength: null,
      upperStrength: BudgetStrength.official,
      scope: SourceScope.allSources,
      pureUpperLimit: true,
      upperLimitKind: UpperLimitKind.bounded,
      referencePointBudget: null,
      status: BudgetStatus.incompleteData,
      missingRecords: 0,
      note: null,
      weeklyCumulative: true,
      validDays: 1,
      windowDays: 7,
    );
    final h = budgetHeadlineZh(
      r,
      weekly: true,
      estimate: const BudgetEstimate(100, 1),
      percentLabelBase: '占周参考',
    );
    // 85/91 = 93%, never (85+100)/91 = 203%.
    expect(h.percentValue, contains('93'));
    expect(h.amountText, contains('估算另计'));
    expect(h.amountText, contains('不计入实测总计与百分比'));
    expect(h.amountText, contains('可能超过上限'));
  });
}
