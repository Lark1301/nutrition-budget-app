// fix26.23 row9 P1-A05/M01: strict-bound float/rounding full branches.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';

void main() {
  final day = DateTime(2027, 1, 4);
  NutrientResult sodiumOf(double v) => BudgetEngine.evaluateDay(
    defaultDailyLevelDefinitions,
    [IntakeRecord(date: day, amounts: {'sodium': v})],
    day,
  ).expand((l) => l.nutrients).firstWhere((n) => n.nutrientId == 'sodium');

  test('1999.6 under / 2000 exact over strict / 2000.4 over', () {
    expect(sodiumOf(1999.6).status, isNot(BudgetStatus.over));
    expect(sodiumOf(2000.0).status, BudgetStatus.over);
    expect(sodiumOf(2000.4).status, BudgetStatus.over);
    // Multi-entry sum landing on the line: 4 x 499.9 = 1999.6 under,
    // 4 x 500.1 = 2000.4 over.
    for (final (each, over) in [(499.9, false), (500.1, true)]) {
      final r = BudgetEngine.evaluateDay(defaultDailyLevelDefinitions, [
        for (var i = 0; i < 4; i++)
          IntakeRecord(date: day, amounts: {'sodium': each}),
      ], day);
      final s = r
          .expand((l) => l.nutrients)
          .firstWhere((n) => n.nutrientId == 'sodium');
      expect(s.status == BudgetStatus.over, over, reason: '$each x4');
    }
  });

  test('percent display never rounds across the strict line', () {
    expect(budgetPercentText(1999.6 / 2000), '99.98%');
    // 1999.98mg is under the strict bound: must not read 100.00%.
    expect(budgetPercentText(1999.98 / 2000), isNot('100.00%'));
    expect(budgetPercentText(1999.98 / 2000), '99.99%');
    // 2000.08mg is over: must not read 100.00% either.
    expect(budgetPercentText(2000.08 / 2000), '100.01%');
    expect(budgetPercentText(2000.4 / 2000), '100.02%');
  });

  test('amount display never rounds across an integer line', () {
    BudgetHeadline h(double v) => budgetHeadlineZh(
      sodiumOf(v),
      weekly: false,
      percentLabelBase: budgetPercentLabel(const Locale('zh'), sodiumOf(v)),
    );
    expect(h(1999.6).amountText, contains('1999.6mg'));
    // 1999.96 under strict bound must not display as 2000.0mg.
    expect(h(1999.96).amountText, isNot(contains('2000.0mg')));
    expect(h(1999.96).amountText, contains('1999.96mg'));
    expect(h(2000.4).amountText, contains('2000.4mg'));
  });
}
