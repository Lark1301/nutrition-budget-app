import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';

// fix26.71: weekly sodium percent keeps 有效日均 at full
// coverage and the highest day rides the right-end numbers,
// so today 2584.8 above weekly average 2175.7 reads correctly.
void main() {
  NutrientResult sodium({required int validDays}) => NutrientResult(
    nutrientId: 'sodium',
    total: 2175.7 * validDays,
    lowerBudget: null,
    upperBudget: 14000,
    lowerStrength: null,
    upperStrength: BudgetStrength.official,
    upperComparator: BudgetComparator.lt,
    scope: SourceScope.allSources,
    pureUpperLimit: true,
    upperLimitKind: UpperLimitKind.bounded,
    referencePointBudget: null,
    status: BudgetStatus.over,
    missingRecords: 0,
    note: null,
    windowDays: 7,
    validDays: validDays,
    recordedDays: validDays,
    knownRecordCount: validDays,
    inScopeRecordCount: validDays,
    windowRecordCount: validDays,
    perDayTotals: const {},
    highestDayTotal: 2584.8,
    highestDay: DateTime(2027, 1, 1),
  );

  BudgetHeadline h(NutrientResult r) => budgetHeadlineZh(
    r,
    weekly: true,
    percentLabelBase: budgetPercentLabel(const Locale('zh'), r),
  );

  test('full coverage keeps average qualifier + highest day', () {
    final full = h(sodium(validDays: 7));
    expect(full.percentLabel, startsWith('有效日均·'));
    expect(full.highestDayText, '最高日 1月1日 2584.8mg');
    expect(full.fractionText, contains('2175.7mg / 2000mg'));
    final partial = h(sodium(validDays: 3));
    expect(partial.percentLabel, startsWith('有效日均·'));
    // Daily rows carry no highest-day line.
    final daily = budgetHeadlineZh(
      sodium(validDays: 7),
      weekly: false,
      percentLabelBase: '占上限',
    );
    expect(daily.highestDayText, isNull);
  });

  test('composite label localises without Chinese leak', () {
    final label = budgetHeadlineZh(
      sodium(validDays: 7),
      weekly: true,
      percentLabelBase: 'of limit',
    ).percentLabel;
    for (final locale in [const Locale('en'), const Locale('es')]) {
      final text = budgetPercentLabelText(locale, label);
      expect(RegExp(r'[\u4e00-\u9fff]').hasMatch(text), isFalse, reason: text);
    }
    expect(
      budgetHeadlineText(const Locale('en'), '最高日 1月1日 2584.8mg'),
      contains('2584.8mg'),
    );
    expect(
      RegExp(
        r'[\u4e00-\u9fff]',
      ).hasMatch(budgetHeadlineText(const Locale('en'), '最高日 1月1日 2584.8mg')),
      isFalse,
    );
  });
}
