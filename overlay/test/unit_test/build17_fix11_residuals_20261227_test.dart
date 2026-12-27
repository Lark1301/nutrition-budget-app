import 'dart:ui' show Locale;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/daily_kcal_overview.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/meal_energy_ring.dart';

/// 17残项 fix11: demo preview labelling, sodium warning
/// thresholds 1996/2000/2200, macro-ring 0 misread, sodium
/// bound equality wording.
MealEntity _meal({double? sodium100}) => MealEntity(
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
  ),
);

void main() {
  test('demo tray preview labels sample, not real day total', () {
    final text = mealDetailTrayBreakdownText(
      locale: const Locale('zh'),
      loggedKcal: 2720,
      trayKcal: 0,
      trayCount: 0,
      currentKcal: 150,
      demoMode: true,
    );
    expect(text, contains('示例已记 2720'));
    expect(text, contains('示例合计 2870'));
    expect(text, contains('不计入真实合计'));
    expect(text, isNot(contains('加入后全天合计')));
  });

  test('sodium 1800 + bread 49/50/100g warns near/crosses/crosses', () {
    UlWarning warn(double grams) => ulWarningsForCandidate(
      todayIntakes: [
        IntakeEntity(
          id: 'recorded',
          unit: 'g',
          amount: 100,
          type: IntakeTypeEntity.lunch,
          meal: _meal(sodium100: 1800),
          dateTime: DateTime(2026, 12, 27, 12),
        ),
      ],
      candidate: _meal(sodium100: 400),
      candidateGrams: grams,
      candidateIsSupplement: false,
      day: DateTime(2026, 12, 27, 12),
      targetIsToday: true,
    ).firstWhere((w) => w.nutrientId == 'sodium');
    expect(warn(49).state, UlWarningState.near); // 1996
    expect(warn(50).state, UlWarningState.crosses); // 2000 strict
    expect(warn(100).state, UlWarningState.crosses); // 2200
  });

  test('sodium bound label carries strict comparator on salt twin', () {
    final r = NutrientResult(
      nutrientId: 'sodium',
      total: 800,
      lowerBudget: null,
      upperBudget: 2000,
      lowerStrength: null,
      upperStrength: BudgetStrength.official,
      scope: SourceScope.allSources,
      pureUpperLimit: true,
      upperLimitKind: UpperLimitKind.bounded,
      referencePointBudget: null,
      status: BudgetStatus.incompleteData,
      missingRecords: 0,
      note: null,
      upperComparator: BudgetComparator.lt,
    );
    expect(budgetBoundLabelZh(r), '上限 <2000mg（<盐5.0g）（严格小于）');
    expect(budgetAmountLabelZh(r), '800mg（≈盐2.0g）');
  });

  testWidgets('macro ring: tiny share is <1%, unknown energy not 0', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MealEnergyRing(
            totalKcal: 0,
            energyKnown: false,
            proteinG: 50,
            carbsG: 50,
            fiberG: 0.1,
            fatG: 10,
            alcoholG: null,
            proteinLabel: '蛋白',
            carbsLabel: '碳水',
            fiberLabel: '纤维',
            fatLabel: '脂肪',
            alcoholLabel: '酒精',
          ),
        ),
      ),
    );
    expect(find.textContaining('<1%'), findsOneWidget);
    expect(find.textContaining('· 0%'), findsNothing);
    expect(find.text('0'), findsNothing);
  });
}
