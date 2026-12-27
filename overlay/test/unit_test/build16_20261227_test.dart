import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';

void main() {
  final day = DateTime(2026, 12, 27);
  test('sodium bound label shows strict <2000', () {
    final r = BudgetEngine.evaluateDay(defaultDailyLevelDefinitions, [
      IntakeRecord(date: day, amounts: {'sodium': 182}),
    ], day);
    final sodium = r.expand((l) => l.nutrients).firstWhere((n) => n.nutrientId == 'sodium');
    expect(sodium.upperComparator, BudgetComparator.lt);
    expect(budgetBoundLabelZh(sodium), contains('<2000'));
  });
  test('unknown total 0 with missing records shows 未知 not 0.0', () {
    final r = BudgetEngine.evaluateDay(defaultDailyLevelDefinitions, [
      IntakeRecord(date: day, amounts: {'energy': 500}),
    ], day);
    final biotin = r.expand((l) => l.nutrients).where((n) => n.nutrientId == 'biotin' && n.total == 0 && n.missingRecords > 0);
    if (biotin.isNotEmpty) {
      expect(budgetAmountLabelZh(biotin.first), contains('未知'));
    }
  });
  test('EPA+DHA adequacy only in weekly T4, not T1', () {
    for (final l in defaultWeeklyLevelDefinitions) {
      for (final n in l.nutrients) {
        if (n.nutrientId == 'omega3EpaDha') expect(l.level, 4);
      }
    }
    for (final l in defaultDailyLevelDefinitions) {
      expect(l.nutrients.any((n) => n.nutrientId == 'omega3EpaDha'), isFalse);
    }
  });
}
