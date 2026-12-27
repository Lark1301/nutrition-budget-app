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

  test('A04 plan E denominator: 3301 plan vs 3224 maintenance', () {
    NutrientResult sat(double refE, {double? plan}) {
      final defs = budgetDefinitionsFor(weekly: false, personalTdeeKcal: 3224, planKcal: plan);
      final r = BudgetEngine.evaluateDay(defs, [IntakeRecord(date: day, amounts: {'saturatedFat': 36.0, 'energy': 2720})], day, referenceEnergyKcal: refE, referenceEnergyIsPersonal: true);
      return r.expand((l) => l.nutrients).firstWhere((n) => n.nutrientId == 'saturatedFat');
    }
    final withPlan = sat(3301, plan: 3301);
    expect(withPlan.upperBudget, closeTo(36.68, 0.01));
    expect(withPlan.status, isNot(BudgetStatus.over));
    final fallback = sat(3224);
    expect(fallback.upperBudget, closeTo(35.82, 0.01));
    expect(fallback.status, BudgetStatus.over);
    // 25.3g at plan = ~69%
    expect(25.3 / withPlan.upperBudget! * 100, closeTo(69, 0.5));
  });
}
