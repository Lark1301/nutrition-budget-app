// fix26.13 row4 P0-regression-04 methylmercury H0-H7.
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/fix23_rules.dart';

NutrientResult hg(double? weight, {bool estimated = false, double second = 8}) {
  final r = BudgetEngine.evaluateRolling7Days(
    defaultWeeklyLevelDefinitions,
    [
      IntakeRecord(
        date: DateTime(2026, 12, 14),
        amounts: {'methylmercury': 85},
      ),
      IntakeRecord(
        date: DateTime(2026, 12, 20),
        amounts: {'methylmercury': second},
        estimatedAmounts: estimated ? {'methylmercury': second} : const {},
      ),
    ],
    DateTime(2026, 12, 20),
    bodyWeightKg: weight,
  );
  return r.expand((l) => l.nutrients).firstWhere(
        (n) => n.nutrientId == 'methylmercury',
      );
}

void main() {
  test('BUILD stamp fix26.13', () {
    expect(AppConst.buildTag, '20261227-17.fix26.13');
  });
  test('H0/H6 no weight: known+est split, no ref, incomplete', () {
    final h0 = hg(null);
    expect(h0.total, 93);
    expect(h0.upperBudget, isNull);
    expect(h0.status, BudgetStatus.incompleteData);
    expect(h0.validDays, 2);
    final h6 = hg(null, estimated: true);
    expect(h6.total, 93);
    expect(h6.estimatedTotal, 8);
    expect(h6.upperBudget, isNull);
    expect(h6.status, BudgetStatus.incompleteData);
  });
  test('H1 over, H2 equal not over, H3 estimated split', () {
    expect(hg(70).status, BudgetStatus.over);
    expect(hg(70).upperBudget, 91);
    expect(hg(70, second: 6).status, isNot(BudgetStatus.over));
    final h3 = hg(70, estimated: true);
    expect(h3.estimatedTotal, 8);
    expect(h3.status, isNot(BudgetStatus.over));
  });
  test('H7 future-only log: no current-profile backfill', () {
    final r = resolveLockedWeight(
      entries: [(date: DateTime(2026, 12, 28), kg: 70)],
      day: DateTime(2026, 12, 20),
      profileKg: 70,
    );
    expect(r.$1, isNull);
    expect(r.$2, contains('待核'));
  });
  test('no logs: valid profile fallback labelled; 0 profile null', () {
    final ok = resolveLockedWeight(
      entries: const [],
      day: DateTime(2026, 12, 20),
      profileKg: 70,
    );
    expect(ok.$1, 70);
    expect(ok.$2, contains('资料'));
    final none = resolveLockedWeight(
      entries: const [],
      day: DateTime(2026, 12, 20),
      profileKg: 0,
    );
    expect(none.$1, isNull);
    expect(none.$2, contains('待核'));
  });
  test('historical lock: later update does not rewrite', () {
    final r = resolveLockedWeight(
      entries: [
        (date: DateTime(2026, 12, 20), kg: 70),
        (date: DateTime(2026, 12, 28), kg: 80),
      ],
      day: DateTime(2026, 12, 22),
      profileKg: 80,
    );
    expect(r.$1, 70);
    expect(r.$2, contains('2026-12-20'));
  });
}
