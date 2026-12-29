// fix26.24 row10 P1-A08/A12/M06 free sugars full branches.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';

IntakeEntity _intake(String name,
        {double amount = 100, double? sugars100, Map<String, double>? extra}) =>
    IntakeEntity(
      id: 'x$name',
      unit: 'g',
      amount: amount,
      type: IntakeTypeEntity.breakfast,
      dateTime: DateTime(2027, 1, 5, 12),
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
          saturatedFat100: 0.5,
          fiber100: 1,
          sugars100: sugars100,
          extraNutrients100: extra,
        ),
      ),
    );

void main() {
  final day = DateTime(2027, 1, 5);
  NutrientResult sugarOf(double v, {int missing = 0}) {
    final r = BudgetEngine.evaluateDay(defaultDailyLevelDefinitions, [
      IntakeRecord(
          date: day,
          amounts: {'addedSugars': v},
          unknownNutrientIds: missing > 0 ? {'addedSugars'} : const {}),
    ], day)
        .expand((l) => l.nutrients)
        .firstWhere((n) => n.nutrientId == 'addedSugars');
    return r;
  }

  test('equality 50/50 strict: 恰达 in all locales, never above/over', () {
    final r = sugarOf(50);
    expect(r.upperBudget, closeTo(50, 1e-9));
    expect(r.status, BudgetStatus.over); // strict <10% failed at equality
    expect(budgetStatusLabel(const Locale('zh'), r), contains('恰达'));
    expect(
        budgetStatusLabel(const Locale.fromSubtags(
            languageCode: 'zh', scriptCode: 'Hant'), r),
        contains('恰達'));
    expect(budgetStatusLabel(const Locale('es'), r), contains('Justo'));
    expect(budgetStatusLabel(const Locale('en'), r), contains('Exactly'));
    for (final loc in [
      const Locale('zh'),
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      const Locale('es'),
      const Locale('en'),
    ]) {
      final t = budgetStatusLabel(loc, r);
      expect(t, isNot(contains('高于')));
      expect(t, isNot(contains('高於')));
      expect(t, isNot(contains('超参考')));
      expect(t, isNot(contains('Over')));
      expect(t, isNot(contains('Sobre')));
    }
    // Above stays above; below stays under.
    expect(budgetStatusLabel(const Locale('en'), sugarOf(50.4)),
        contains('Over'));
    expect(sugarOf(49.6).status, isNot(BudgetStatus.over));
  });

  test('lower bound: juice/honey/syrup full, added full, no double count',
      () {
    final bound = freeSugarsLowerBoundFromIntakes([
      _intake('橙汁', amount: 250, sugars100: 10), // 25
      _intake('蜂蜜', amount: 20, sugars100: 80), // 16
      _intake('枫糖浆', amount: 30, sugars100: 60), // 18
      _intake('饼干', sugars100: 20, extra: const {'addedSugars': 12}),
      _intake('果汁饮料', sugars100: 10, extra: const {'addedSugars': 4}),
    ]);
    expect(bound.knownGrams, closeTo(25 + 16 + 18 + 12 + 10, 1e-9));
    expect(bound.unknownRecords, 0);
  });

  test('added sugars not estimated into floor; ratio estimate separate', () {
    // Soda total sugars 10g, no added reported: floor 0 + unknown,
    // ratio estimate exists only in estimate layer.
    final soda = _intake('可乐汽水', sugars100: 10);
    final bound = freeSugarsLowerBoundFromIntakes([soda]);
    expect(bound.knownGrams, 0);
    expect(bound.unknownRecords, 1);
    final record = budgetRecordFromIntake(soda);
    expect(record.amounts.containsKey('addedSugars'), isFalse);
    final estimates = budgetEstimatesFromIntakes([soda]);
    expect(estimates['addedSugars']!.total, greaterThan(0));
  });

  test('row status text keeps verdict beside lower-bound note', () {
    final r = sugarOf(50, missing: 1);
    final t = budgetRowStatusText(const Locale('zh'), r,
        unknownRecords: 1);
    expect(t, contains('恰达'));
    expect(t, contains('已知下界'));
    expect(t, isNot(contains('高于')));
  });
}
