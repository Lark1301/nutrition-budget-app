import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/app_theme_entity.dart';
import 'package:opennutritracker/core/domain/entity/config_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_intake_usecase.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/ul_warning_lines.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// B group (2026-12-27): P0-02 detail cumulative-sodium
/// classification (crosses before near, order-independent, async
/// race), P1-08 missing split estimate/true-unknown + estimate-
/// inclusive may-exceed state, P1-05 equality wording.
/// Fixed inputs: recorded sodium 1800mg, bread 4mg/g
/// (400mg/100g) against the strict <2000mg line.

MealEntity _meal({
  double? sodium100,
  double? sugars100,
  Map<String, double>? extra,
  List<String>? estimatedIds,
  String name = 'test',
}) => MealEntity(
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
    sugars100: sugars100 ?? 1,
    saturatedFat100: 0.5,
    fiber100: 1,
    sodium100: sodium100,
    extraNutrients100: extra,
    estimatedNutrientIds: estimatedIds,
  ),
);

IntakeEntity _intake(MealEntity meal, double grams, {DateTime? at}) =>
    IntakeEntity(
      id: 'x$grams${meal.name}${at?.day}',
      unit: 'g',
      amount: grams,
      type: IntakeTypeEntity.lunch,
      meal: meal,
      dateTime: at ?? DateTime(2026, 12, 25, 12),
    );

UlWarning _sodiumWarning({
  required double recordedMg,
  required double breadGrams,
}) {
  final warnings = ulWarningsForCandidate(
    todayIntakes: [_intake(_meal(sodium100: recordedMg), 100)],
    candidate: _meal(sodium100: 400, name: '面包'),
    candidateGrams: breadGrams,
    candidateIsSupplement: false,
    day: DateTime(2026, 12, 25, 12),
    targetIsToday: true,
  );
  return warnings.firstWhere((w) => w.nutrientId == 'sodium');
}

NutrientResult _result({
  double total = 1800,
  int missing = 2,
  BudgetStatus status = BudgetStatus.incompleteData,
  BudgetComparator comparator = BudgetComparator.lt,
}) => NutrientResult(
  nutrientId: 'sodium',
  total: total,
  lowerBudget: null,
  upperBudget: 2000,
  lowerStrength: null,
  upperStrength: BudgetStrength.official,
  scope: SourceScope.allSources,
  pureUpperLimit: true,
  upperLimitKind: UpperLimitKind.bounded,
  referencePointBudget: null,
  status: status,
  missingRecords: missing,
  note: null,
  upperComparator: comparator,
);

class _FakeConfigUsecase extends Fake implements GetConfigUsecase {
  @override
  Future<ConfigEntity> getConfig() async =>
      const ConfigEntity(true, true, false, AppThemeEntity.system);
}

class _FakeIntakeUsecase extends Fake implements GetIntakeUsecase {
  final breakfastQueue = <Completer<List<IntakeEntity>>>[];

  @override
  Future<List<IntakeEntity>> getBreakfastIntakeByDay(
    DateTime day, {
    int dayStartOffsetHours = 0,
    int dayStartOffsetMinutes = 0,
  }) {
    final completer = Completer<List<IntakeEntity>>();
    breakfastQueue.add(completer);
    return completer.future;
  }

  Future<List<IntakeEntity>> _empty(DateTime day) async => const [];

  @override
  Future<List<IntakeEntity>> getLunchIntakeByDay(
    DateTime day, {
    int dayStartOffsetHours = 0,
    int dayStartOffsetMinutes = 0,
  }) => _empty(day);

  @override
  Future<List<IntakeEntity>> getDinnerIntakeByDay(
    DateTime day, {
    int dayStartOffsetHours = 0,
    int dayStartOffsetMinutes = 0,
  }) => _empty(day);

  @override
  Future<List<IntakeEntity>> getSnackIntakeByDay(
    DateTime day, {
    int dayStartOffsetHours = 0,
    int dayStartOffsetMinutes = 0,
  }) => _empty(day);

  @override
  Future<List<IntakeEntity>> getSupplementIntakeByDay(
    DateTime day, {
    int dayStartOffsetHours = 0,
    int dayStartOffsetMinutes = 0,
  }) => _empty(day);
}

void main() {
  group('P0-02 crosses before near (1800 + bread 4mg/g)', () {
    test('49g -> 1996 near, not crosses', () {
      final w = _sodiumWarning(recordedMg: 1800, breadGrams: 49);
      expect(w.state, UlWarningState.near);
      expect(w.todayTotal + w.candidateAmount, closeTo(1996, 1e-9));
    });

    test('50g -> exactly 2000 crosses the strict line', () {
      final w = _sodiumWarning(recordedMg: 1800, breadGrams: 50);
      expect(w.state, UlWarningState.crosses);
      expect(w.todayTotal + w.candidateAmount, closeTo(2000, 1e-9));
      expect(w.strictBound, isTrue);
    });

    test('100g -> 2200 crosses, not near', () {
      final w = _sodiumWarning(recordedMg: 1800, breadGrams: 100);
      expect(w.state, UlWarningState.crosses);
      expect(w.todayTotal + w.candidateAmount, closeTo(2200, 1e-9));
    });

    test('1850 + 250mg candidate -> crosses', () {
      final w = _sodiumWarning(recordedMg: 1850, breadGrams: 62.5);
      expect(w.candidateAmount, closeTo(250, 1e-9));
      expect(w.state, UlWarningState.crosses);
    });

    test('severity rank: over > crosses > near', () {
      expect(
        ulWarningSeverity(UlWarningState.over),
        greaterThan(ulWarningSeverity(UlWarningState.crosses)),
      );
      expect(
        ulWarningSeverity(UlWarningState.crosses),
        greaterThan(ulWarningSeverity(UlWarningState.near)),
      );
    });

    test('order independent: intake/candidate order does not matter', () {
      final day = DateTime(2026, 12, 25, 12);
      UlWarning run(List<IntakeEntity> intakes, List<UlCandidate> candidates) =>
          ulWarningsForCandidates(
            todayIntakes: intakes,
            candidates: candidates,
            day: day,
            targetIsToday: true,
          ).firstWhere((w) => w.nutrientId == 'sodium');

      final a = _intake(_meal(sodium100: 900, name: 'a'), 100);
      final b = _intake(_meal(sodium100: 900, name: 'b'), 100);
      final bread25 = (
        meal: _meal(sodium100: 400, name: '面包'),
        grams: 25.0,
        isSupplement: false,
      );
      final plain = (
        meal: _meal(sodium100: 0, name: 'plain'),
        grams: 100.0,
        isSupplement: false,
      );
      final first = run([a, b], [bread25, bread25, plain]);
      final second = run([b, a], [plain, bread25, bread25]);
      expect(first.state, UlWarningState.crosses); // 1800 + 200 = 2000
      expect(second.state, first.state);
      expect(second.todayTotal, closeTo(first.todayTotal, 1e-9));
      expect(second.candidateAmount, closeTo(first.candidateAmount, 1e-9));
      expect(
        second.text(const Locale('zh'), isSupplement: false),
        first.text(const Locale('zh'), isSupplement: false),
      );
    });
  });

  group('P1-05 equality wording', () {
    test('exactly 2000 strict: 恰达不满足严格上限, never 高于', () {
      final w = _sodiumWarning(recordedMg: 1800, breadGrams: 50);
      final zh = w.text(const Locale('zh'), isSupplement: false);
      expect(zh, contains('恰达当日参考 2000 mg'));
      expect(zh, contains('不满足严格上限'));
      expect(zh, isNot(contains('高于')));
      final en = w.text(const Locale('en'), isSupplement: false);
      expect(en, contains('exactly at the 2000 mg reference'));
      expect(en, contains('does not satisfy the strict limit'));
      expect(en, isNot(contains('above')));
      final es = w.text(const Locale('es'), isSupplement: false);
      expect(es, contains('justo en la referencia de 2000 mg'));
      expect(es, isNot(contains('sobre la referencia')));
    });

    test('2200 still says 高于', () {
      final w = _sodiumWarning(recordedMg: 1800, breadGrams: 100);
      expect(
        w.text(const Locale('zh'), isSupplement: false),
        contains('高于当日参考 2000 mg'),
      );
    });

    test('<= bound at equality: 恰达未高于, not 高于参考', () {
      const w = UlWarning(
        nutrientId: 'saturatedFat',
        state: UlWarningState.near,
        candidateEstimated: false,
        todayTotal: 20,
        upperDaily: 22.2,
        candidateAmount: 2.2,
      );
      final zh = w.text(const Locale('zh'), isSupplement: false);
      expect(zh, contains('恰达当日参考'));
      expect(zh, isNot(contains('，高于当日参考')));
    });
  });

  group('P1-08 missing split estimate vs true unknown', () {
    test('declared estimate + unknown + measured split apart', () {
      final intakes = [
        _intake(_meal(sodium100: 1000, name: 'measured'), 100),
        _intake(
          _meal(sodium100: 500, name: 'declared', estimatedIds: ['sodium']),
          100,
        ),
        _intake(_meal(name: '神秘食物xyz'), 100),
      ];
      final split = budgetMissingSplitFromIntakes(
        intakes,
        'sodium',
        SourceScope.allSources,
      );
      expect(split.estimatedRecords, 1);
      expect(split.unknownRecords, 1);
      expect(split.unknownDetails.single, contains('神秘食物xyz'));
      // Legacy details = truly-unknown half only.
      expect(
        budgetMissingDetailsFromIntakes(
          intakes,
          'sodium',
          SourceScope.allSources,
        ),
        split.unknownDetails,
      );
    });

    test('auto estimate (milk category B1) is estimate-covered', () {
      final intakes = [
        _intake(_meal(name: '牛奶'), 100),
        _intake(_meal(name: '神秘食物xyz'), 100),
        _intake(_meal(name: 'measured', extra: {'vitaminB1': 0.5}), 100),
      ];
      final split = budgetMissingSplitFromIntakes(
        intakes,
        'vitaminB1',
        SourceScope.allSources,
      );
      expect(split.estimatedRecords, 1);
      expect(split.unknownRecords, 1);
    });

    test('free-sugar floor with unknown remainder is true unknown', () {
      final split = budgetMissingSplitFromIntakes(
        [_intake(_meal(name: '普通食物xyz', sugars100: 10), 100)],
        'addedSugars',
        SourceScope.allSources,
      );
      expect(split.unknownRecords, 1);
      expect(split.estimatedRecords, 0);
    });

    test('never-estimated nutrient stays unknown; biotin neither', () {
      final intakes = [_intake(_meal(name: '神秘食物xyz'), 100)];
      expect(
        budgetMissingSplitFromIntakes(
          intakes,
          'selenium',
          SourceScope.allSources,
        ).unknownRecords,
        1,
      );
      final biotin = budgetMissingSplitFromIntakes(
        intakes,
        'biotin',
        SourceScope.allSources,
      );
      expect(biotin.estimatedRecords, 0);
      expect(biotin.unknownRecords, 0);
    });

    test('headline shows split counts, not one lumped missing', () {
      final headline = budgetHeadlineZh(
        _result(),
        weekly: false,
        estimate: const BudgetEstimate(100, 1),
        percentLabelBase: '占上限',
        missingSplit: const BudgetMissingSplit(
          estimatedRecords: 1,
          unknownRecords: 1,
        ),
      );
      expect(headline.amountText, contains('1项估算覆盖'));
      expect(headline.amountText, contains('1项真未知'));
      expect(headline.amountText, isNot(contains('2项未报此项')));
    });
  });

  group('P1-08 estimate-inclusive may-exceed state', () {
    test('crossing classification incl. strict equality', () {
      expect(
        budgetEstimateCrossing(
          measuredTotal: 1800,
          combinedTotal: 2200,
          upper: 2000,
          comparator: BudgetComparator.lt,
        ),
        BudgetEstimateCrossing.mayExceed,
      );
      expect(
        budgetEstimateCrossing(
          measuredTotal: 1800,
          combinedTotal: 2000,
          upper: 2000,
          comparator: BudgetComparator.lt,
        ),
        BudgetEstimateCrossing.mayReachStrictLine,
      );
      // <= bound: equality is within, not a crossing.
      expect(
        budgetEstimateCrossing(
          measuredTotal: 1800,
          combinedTotal: 2000,
          upper: 2000,
        ),
        BudgetEstimateCrossing.none,
      );
      // Measured already over: definite, not "may".
      expect(
        budgetEstimateCrossing(
          measuredTotal: 2000,
          combinedTotal: 2200,
          upper: 2000,
          comparator: BudgetComparator.lt,
        ),
        BudgetEstimateCrossing.none,
      );
      expect(
        budgetEstimateCrossingLabelZh(BudgetEstimateCrossing.mayExceed),
        contains('含估算可能超过上限'),
      );
    });

    test('headline secondary says 含估算可能超过上限', () {
      final headline = budgetHeadlineZh(
        _result(),
        weekly: false,
        estimate: const BudgetEstimate(400, 1),
        percentLabelBase: '占上限',
        missingSplit: const BudgetMissingSplit(estimatedRecords: 1),
      );
      expect(headline.amountText, contains('含估算约2200mg'));
      expect(headline.amountText, contains('含估算可能超过上限'));
    });

    test('alarm state: strict equality combined is estimateOver', () {
      expect(
        nutrientAlarmState(_result(), combinedTotal: 2000),
        NutrientAlarmState.estimateOver,
      );
      expect(
        nutrientAlarmState(_result(), combinedTotal: 2200),
        NutrientAlarmState.estimateOver,
      );
      expect(
        nutrientAlarmState(
          _result(comparator: BudgetComparator.lte),
          combinedTotal: 2000,
        ),
        isNot(NutrientAlarmState.estimateOver),
      );
    });
  });

  group('P0-02 async race in UlWarningLines', () {
    tearDown(() async => locator.reset());

    testWidgets('stale A load cannot resurrect after A->B->A; '
        'previous day never renders while reloading', (tester) async {
      // UlWarningLines also reads the soft-reference preference;
      // without a mock SharedPreferences hangs to its timeout.
      SharedPreferences.setMockInitialValues({});
      final fakeIntake = _FakeIntakeUsecase();
      locator.registerSingleton<GetIntakeUsecase>(fakeIntake);
      locator.registerSingleton<GetConfigUsecase>(_FakeConfigUsecase());
      final dayA = DateTime(2026, 12, 25, 12);
      final dayB = DateTime(2026, 12, 26, 12);
      Widget app(DateTime day) => MaterialApp(
        locale: const Locale('zh'),
        home: Scaffold(
          body: UlWarningLines(
            day: day,
            candidates: [
              (
                meal: _meal(sodium100: 400, name: '面包'),
                grams: 100.0,
                isSupplement: false,
              ),
            ],
            isSupplement: false,
          ),
        ),
      );

      // A (load 1 pending) -> B (load 2) -> A (load 3).
      await tester.pumpWidget(app(dayA));
      await tester.pumpWidget(app(dayB));
      await tester.pumpWidget(app(dayA));
      expect(fakeIntake.breakfastQueue, hasLength(3));

      // Freshest A load resolves first: 1800 + 400 = 2200 crosses.
      fakeIntake.breakfastQueue[2].complete([
        _intake(_meal(sodium100: 1800), 100, at: dayA),
      ]);
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('2200'), findsOneWidget);

      // Stale loads resolve afterwards with empty days: the
      // generation guard must keep the fresh warning.
      fakeIntake.breakfastQueue[0].complete(const []);
      fakeIntake.breakfastQueue[1].complete(const []);
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('2200'), findsOneWidget);

      // Switch to B: while B loads, A's warning must not render
      // against B's candidate.
      await tester.pumpWidget(app(dayB));
      await tester.pump();
      expect(find.textContaining('2200'), findsNothing);
      fakeIntake.breakfastQueue[3].complete(const []);
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('2200'), findsNothing);
    });
  });
}
