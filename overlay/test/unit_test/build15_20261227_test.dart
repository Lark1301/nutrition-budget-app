import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';

NutrientResult _n(List<LevelResult> ls, String id, {String? rule}) => ls
    .expand((l) => l.nutrients)
    .firstWhere(
      (n) => n.nutrientId == id && (rule == null || n.ruleKey.startsWith(rule)),
    );

void main() {
  final day = DateTime(2026, 12, 27);
  IntakeRecord rec(
    Map<String, double> a, {
    IntakeSource s = IntakeSource.food,
    Map<String, double> est = const {},
  }) => IntakeRecord(date: day, amounts: a, source: s, estimatedAmounts: est);

  test('M01 sodium strict <2000 compare before rounding', () {
    for (final (v, over) in [(1999.6, false), (2000.0, true), (2000.1, true)]) {
      final r = BudgetEngine.evaluateDay(defaultDailyLevelDefinitions, [
        rec({'sodium': v}),
      ], day);
      expect(_n(r, 'sodium').status == BudgetStatus.over, over, reason: '$v');
    }
  });

  test('A14/Mg multi-rule: T4 total vs T2 restricted', () {
    var r = BudgetEngine.evaluateDay(defaultDailyLevelDefinitions, [
      rec({'magnesium': 320}),
      rec({'magnesium': 200}, s: IntakeSource.supplement),
    ], day);
    // adequacy row is foodOnly in legacy scope; restricted row supp+fortified
    final restricted = r
        .expand((l) => l.nutrients)
        .where((n) => n.nutrientId == 'magnesium' && n.upperBudget == 250)
        .first;
    expect(restricted.total, 200);
    expect(restricted.status, isNot(BudgetStatus.over));
    r = BudgetEngine.evaluateDay(defaultDailyLevelDefinitions, [
      rec({'magnesium': 320}),
      rec({'magnesium': 200}, s: IntakeSource.supplement),
      rec({'magnesium': 60}, s: IntakeSource.fortifiedFood),
    ], day);
    final r2 = r
        .expand((l) => l.nutrients)
        .where((n) => n.nutrientId == 'magnesium' && n.upperBudget == 250)
        .first;
    expect(r2.total, 260);
    expect(r2.status, BudgetStatus.over);
  });

  test('M05 known/estimate/missing three columns', () {
    // Known 1850 is the measured column; estimate 250 is a
    // separate layer (adapter/headline), unknown stays unknown.
    // Judgement reads known only: not over until known passes.
    var r = BudgetEngine.evaluateDay(defaultDailyLevelDefinitions, [
      rec({'sodium': 1850}),
      rec({}),
    ], day);
    var s = _n(r, 'sodium');
    expect(s.total, 1850);
    expect(s.missingRecords, 1);
    expect(s.hasUnknown, isTrue);
    expect(s.status, BudgetStatus.incompleteData);
    r = BudgetEngine.evaluateDay(defaultDailyLevelDefinitions, [
      rec({'sodium': 2050}),
      rec({}),
    ], day);
    s = _n(r, 'sodium');
    expect(s.status, BudgetStatus.over);
  });

  test('A04 same denominator E: saturated cap scales with plan E', () {
    final r = BudgetEngine.evaluateDay(
      defaultDailyLevelDefinitions,
      [
        rec({'saturatedFat': 25.3}),
      ],
      day,
      referenceEnergyKcal: 3301,
      referenceEnergyIsPersonal: true,
    );
    expect(_n(r, 'saturatedFat').upperBudget, closeTo(36.7, 0.1));
    expect(_n(r, 'saturatedFat').status, isNot(BudgetStatus.over));
  });

  test('T order: energy T7, EPA+DHA weekly T4, deferred labelled', () {
    final daily = BudgetEngine.evaluateDay(
      defaultDailyLevelDefinitions,
      const [],
      day,
    );
    final energyLevel = daily.firstWhere(
      (l) => l.nutrients.any((n) => n.nutrientId == 'energy'),
    );
    expect(energyLevel.definition.level, 7);
    expect(_n(daily, 'phosphorus', rule: 'phosphates-adi').deferred, isTrue);
    expect(_n(daily, 'phosphorus', rule: 'phosphorus-ai').lowerBudget, 550);
    final weekly = BudgetEngine.evaluateRolling7Days(
      defaultWeeklyLevelDefinitions,
      const [],
      day,
    );
    final epaLevel = weekly.firstWhere(
      (l) => l.nutrients.any((n) => n.nutrientId == 'omega3EpaDha'),
    );
    expect(epaLevel.definition.level, 4);
  });

  test('M13 zinc UL boundary 25 at-line, 25.1 over (weekly)', () {
    for (final (v, over) in [(25.0, false), (25.1, true)]) {
      final r = BudgetEngine.evaluateRolling7Days(
        defaultWeeklyLevelDefinitions,
        [
          rec({'zinc': v * 7}),
        ],
        day,
      );
      // weekly zinc bound is week total; status over only past it
      expect(_n(r, 'zinc').status == BudgetStatus.over, over, reason: '$v');
    }
  });
}
