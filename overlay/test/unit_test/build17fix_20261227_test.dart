import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/meal_detail_nutriments_table.dart';
import 'package:opennutritracker/generated/l10n.dart';

NutrientResult _n(List<LevelResult> levels, String id, {SourceScope? scope}) =>
    levels
        .expand((l) => l.nutrients)
        .firstWhere(
          (n) => n.nutrientId == id && (scope == null || n.scope == scope),
        );

BudgetHeadline _headline(
  NutrientResult r, {
  bool weekly = false,
  BudgetEstimate? estimate,
}) => budgetHeadlineZh(
  r,
  weekly: weekly,
  estimate: estimate,
  percentLabelBase: budgetPercentLabel(const Locale('zh'), r),
);

BudgetEstimate _estimate(double total, DateTime day) =>
    BudgetEstimate(total, 1, [
      BudgetEstimateDetail(
        foodName: '估算样本',
        amountLabel: '100g',
        sourceLabel: '类别典型值',
        basisLabel: '固定输入',
        value: total,
        day: day,
      ),
    ]);

IntakeEntity _intake({
  required String name,
  required DateTime day,
  double amount = 100,
  double? sugars100,
  Map<String, double>? extra,
}) => IntakeEntity(
  id: '$name${day.day}$amount',
  unit: 'g',
  amount: amount,
  type: IntakeTypeEntity.breakfast,
  dateTime: day,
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
      proteins100: 1,
      saturatedFat100: 0,
      fiber100: 0,
      sugars100: sugars100,
      extraNutrients100: extra,
    ),
  ),
);

void main() {
  final day = DateTime(2026, 12, 27);
  const contaminants = [
    'methylmercury',
    'cadmium',
    'inorganicArsenic',
    'lead',
    'acrylamide',
    'polycyclicAromaticHydrocarbons',
    'nitrite',
    'sulfite',
  ];

  group('blank week four states (Astra E-5/E-7/A10)', () {
    test('no records: every weekly row 暂无法评估, no percent/bar/quota', () {
      final r = BudgetEngine.evaluateRolling7Days(
        defaultWeeklyLevelDefinitions,
        const [],
        day,
        bodyWeightKg: 70,
      );
      for (final row in r.expand((l) => l.nutrients)) {
        expect(
          row.dataState,
          BudgetDataState.noRecords,
          reason: row.nutrientId,
        );
        expect(row.status, BudgetStatus.noRecords, reason: row.nutrientId);
        final h = _headline(row, weekly: true);
        expect(h.amountText, '近7天无记录，暂无法评估', reason: row.nutrientId);
        expect(h.percentValue, isNull, reason: row.nutrientId);
        expect(h.showBar, isFalse, reason: row.nutrientId);
        expect(h.amountText, isNot(contains('0.0')), reason: row.nutrientId);
        expect(h.amountText, isNot(contains('上限')), reason: row.nutrientId);
      }
      for (final id in contaminants) {
        expect(_n(r, id).isUnknown, isFalse, reason: id);
      }
    });

    test('records but component unknown: 未知, never 0%', () {
      final r = BudgetEngine.evaluateRolling7Days(
        defaultWeeklyLevelDefinitions,
        [
          IntakeRecord(date: day, amounts: {'energy': 500}),
        ],
        day,
        bodyWeightKg: 70,
      );
      for (final id in contaminants) {
        final row = _n(r, id);
        expect(row.dataState, BudgetDataState.unknown, reason: id);
        final h = _headline(row, weekly: true);
        expect(h.amountText, contains('未知'), reason: id);
        expect(h.percentValue, isNull, reason: id);
        expect(h.showBar, isFalse, reason: id);
      }
      final copper = _n(r, 'copper', scope: SourceScope.allSources);
      expect(_headline(copper, weekly: true).amountText, contains('未知'));
      expect(
        _headline(copper, weekly: true).amountText,
        isNot(contains('0.0')),
      );
    });

    test('explicit zero shows 0 with coverage; not-applicable distinct', () {
      final r = BudgetEngine.evaluateRolling7Days(
        defaultWeeklyLevelDefinitions,
        [
          IntakeRecord(date: day, amounts: {'methylmercury': 0}),
        ],
        day,
        bodyWeightKg: 70,
      );
      final hg = _n(r, 'methylmercury');
      expect(hg.dataState, BudgetDataState.explicitZero);
      final h = _headline(hg, weekly: true);
      expect(h.amountText, contains('0.0µg'));
      expect(h.amountText, contains('覆盖（有有效值）1/7天'));
      expect(h.percentValue, '0%');
      expect(h.percentLabel, contains('已知至少'));

      final daily = BudgetEngine.evaluateDay(defaultDailyLevelDefinitions, [
        IntakeRecord(date: day, amounts: {'energy': 500}),
      ], day);
      final suppVitC = _n(daily, 'vitaminC', scope: SourceScope.supplementOnly);
      expect(suppVitC.dataState, BudgetDataState.notApplicable);
      expect(suppVitC.status, BudgetStatus.notApplicable);
      final na = _headline(suppVitC);
      expect(na.amountText, contains('不适用'));
      expect(na.percentValue, isNull);
      expect(na.showBar, isFalse);
    });

    test('partial known already over: prompt retained', () {
      final r = BudgetEngine.evaluateRolling7Days(
        defaultWeeklyLevelDefinitions,
        [
          IntakeRecord(date: day, amounts: {'methylmercury': 200}),
          IntakeRecord(
            date: day.subtract(const Duration(days: 1)),
            amounts: {'energy': 500},
          ),
        ],
        day,
        bodyWeightKg: 70,
      );
      final hg = _n(r, 'methylmercury');
      expect(hg.status, BudgetStatus.over);
      expect(hg.dataState, BudgetDataState.partialKnown);
      final h = _headline(hg, weekly: true);
      expect(h.amountText, contains('已知至少 200µg'));
      expect(h.percentLabel, contains('至少'));
      expect(h.percentValue, isNotNull);
    });
  });

  group('M16 nitrite daily rule + sulfite no quota', () {
    test('one rule: 0.07mg/kg/day both tables, 70kg -> 4.9mg/day', () {
      final daily = BudgetEngine.evaluateDay(
        defaultDailyLevelDefinitions,
        [
          IntakeRecord(date: day, amounts: {'nitrite': 5}),
        ],
        day,
        bodyWeightKg: 70,
      );
      final d = _n(daily, 'nitrite');
      expect(d.upperRawAmount, nitriteAdiMgPerKgDay);
      expect(d.upperBudget, closeTo(4.9, 1e-9));
      expect(budgetBoundLabelZh(d), contains('4.9mg'));
      expect(budgetBoundLabelZh(d), contains('0.07mg/kg体重/日'));
      expect(_headline(d).amountText, contains('高于当日参考'));

      final weeklyDefs = defaultWeeklyLevelDefinitions
          .expand((l) => l.nutrients)
          .firstWhere((n) => n.nutrientId == 'nitrite');
      expect(weeklyDefs.upper!.amount, nitriteAdiMgPerKgDay);
      expect(weeklyDefs.dailyRuleInWeekly, isTrue);
    });

    test('70kg one day 5mg rest explicit 0: weekly keeps daily prompt', () {
      final records = [
        for (var i = 0; i < 7; i++)
          IntakeRecord(
            date: day.subtract(Duration(days: i)),
            amounts: {'nitrite': i == 0 ? 5.0 : 0.0},
          ),
      ];
      final r = BudgetEngine.evaluateRolling7Days(
        defaultWeeklyLevelDefinitions,
        records,
        day,
        bodyWeightKg: 70,
      );
      final nitrite = _n(r, 'nitrite');
      expect(nitrite.upperBudget, closeTo(4.9, 1e-9));
      expect(nitrite.status, BudgetStatus.over);
      expect(nitrite.dailyAverage, closeTo(5 / 7, 1e-9));
      final h = _headline(nitrite, weekly: true);
      expect(h.amountText, contains('日均 0.7mg'));
      expect(h.amountText, contains('最高日'));
      expect(h.amountText, contains('5.0mg'));
      expect(h.amountText, contains('上限 4.9mg（0.07mg/kg体重/日）'));
      expect(h.amountText, contains('最高日高于当日参考'));
      expect(h.amountText, isNot(contains('0.49')));
      expect(h.amountText, isNot(contains('34.3')));
      expect(h.percentLabel, '最高日占当日参考');
      expect(h.percentValue, '102%');
    });

    test('sulfite: no numeric quota, no percent, no bar, source kept', () {
      final r = BudgetEngine.evaluateRolling7Days(
        defaultWeeklyLevelDefinitions,
        [
          IntakeRecord(date: day, amounts: {'sulfite': 12}),
        ],
        day,
        bodyWeightKg: 70,
      );
      final sulfite = _n(r, 'sulfite');
      expect(sulfite.upperBudget, isNull);
      expect(sulfite.lowerBudget, isNull);
      expect(budgetWeeklyBoundLabelZh(sulfite), '');
      final h = _headline(sulfite, weekly: true);
      expect(h.amountText, contains('12.0mg'));
      expect(h.amountText, contains('无数值额度'));
      expect(h.amountText, isNot(contains('60.9')));
      expect(h.percentValue, isNull);
      expect(h.showBar, isFalse);
      expect(sulfite.note, contains('撤回临时组ADI'));
      expect(sulfite.note, contains('来源'));
    });
  });

  group('N04 dual caliber + total water', () {
    test('N04 fixed input: known 50 (2/7), combined 60 (3/7), then +40', () {
      const defs = [
        LevelDefinition(
          level: 1,
          window: BudgetWindow.weekly,
          name: 'test',
          nutrients: [
            NutrientBudget(nutrientId: 'calcium', lower: BudgetBound(7000)),
          ],
        ),
      ];
      List<IntakeRecord> records({bool extraDay = false}) => [
        IntakeRecord(
          date: day.subtract(const Duration(days: 6)),
          amounts: {'calcium': 0},
        ),
        IntakeRecord(
          date: day.subtract(const Duration(days: 5)),
          amounts: {'calcium': 100},
        ),
        if (extraDay)
          IntakeRecord(
            date: day.subtract(const Duration(days: 3)),
            amounts: {'calcium': 40},
          ),
      ];
      final estimate = _estimate(80, day.subtract(const Duration(days: 4)));
      var row = _n(
        BudgetEngine.evaluateRolling7Days(defs, records(), day),
        'calcium',
      );
      var h = _headline(row, weekly: true, estimate: estimate);
      expect(h.amountText, contains('已知日均 50.0mg'));
      expect(h.amountText, contains('覆盖（有有效值）2/7天'));
      expect(h.amountText, contains('含估算日均约60.0mg'));
      expect(h.amountText, contains('覆盖（有有效值或估算）3/7天'));
      expect(h.percentValue, '5%');
      expect(h.amountText, contains('达推荐量6%'));

      row = _n(
        BudgetEngine.evaluateRolling7Days(defs, records(extraDay: true), day),
        'calcium',
      );
      h = _headline(row, weekly: true, estimate: estimate);
      expect(h.amountText, contains('已知日均 46.7mg'));
      expect(h.amountText, contains('覆盖（有有效值）3/7天'));
      expect(h.amountText, contains('含估算日均约55.0mg'));
      expect(h.amountText, contains('覆盖（有有效值或估算）4/7天'));
    });

    test('water: known 0.90L 36% main, incl estimate 1.50L 60% secondary', () {
      final r = BudgetEngine.evaluateRolling7Days(
        defaultWeeklyLevelDefinitions,
        [
          IntakeRecord(date: day, amounts: {'water': 900}),
        ],
        day,
        bodyWeightKg: 70,
      );
      final water = _n(r, 'water');
      final h = _headline(water, weekly: true, estimate: _estimate(596, day));
      expect(h.amountText, contains('已知日均 0.90L'));
      expect(h.amountText, contains('最高日'));
      expect(h.amountText, contains('覆盖（有有效值）1/7天'));
      expect(h.percentLabel, '已知达推荐量');
      expect(h.percentValue, '36%');
      expect(h.amountText, contains('含估算日均约1.50L'));
      expect(h.amountText, contains('达推荐量60%'));
      expect(h.measuredFraction, closeTo(0.36, 1e-9));
    });
  });

  group('M01/M05/M06 + three-state unknown', () {
    test('M01 1999.6/2000/2000.1 strict, display not rounded over line', () {
      for (final (v, over) in [
        (1999.6, false),
        (2000.0, true),
        (2000.1, true),
      ]) {
        final r = BudgetEngine.evaluateDay(defaultDailyLevelDefinitions, [
          IntakeRecord(date: day, amounts: {'sodium': v}),
        ], day);
        final sodium = _n(r, 'sodium');
        expect(sodium.status == BudgetStatus.over, over, reason: '$v');
        if (v == 1999.6) {
          final h = _headline(sodium);
          expect(h.amountText, contains('1999.6mg'));
          expect(h.percentValue, '99.98%');
        }
      }
    });

    test('M05 known 1850 + estimate 250 + unknown; known 2050 over', () {
      var r = BudgetEngine.evaluateDay(defaultDailyLevelDefinitions, [
        IntakeRecord(date: day, amounts: {'sodium': 1850}),
        IntakeRecord(date: day, amounts: {'energy': 100}),
      ], day);
      var sodium = _n(r, 'sodium');
      expect(sodium.status, BudgetStatus.incompleteData);
      var h = _headline(sodium, estimate: _estimate(250, day));
      expect(h.amountText, contains('已知至少 1850mg'));
      expect(h.amountText, contains('另有1项未报此项'));
      expect(h.amountText, contains('含估算约2100mg'));
      expect(h.percentLabel, contains('至少'));
      expect(h.amountText, contains('占上限105%'));

      r = BudgetEngine.evaluateDay(defaultDailyLevelDefinitions, [
        IntakeRecord(date: day, amounts: {'sodium': 2050}),
        IntakeRecord(date: day, amounts: {'energy': 100}),
      ], day);
      sodium = _n(r, 'sodium');
      expect(sodium.status, BudgetStatus.over);
      h = _headline(sodium, estimate: _estimate(250, day));
      expect(h.amountText, contains('已知至少 2050mg'));
    });

    test('M06 juice20 + sucrose30 + unknown total sugar8, plan2000', () {
      final intakes = [
        _intake(name: '橙汁', day: day, amount: 200, sugars100: 10),
        _intake(
          name: '蔗糖食品',
          day: day,
          sugars100: 30,
          extra: const {'addedSugars': 30},
        ),
        _intake(name: '组成未知食品', day: day, sugars100: 8),
      ];
      final r = BudgetEngine.evaluateDay(
        budgetDefinitionsFor(weekly: false, planKcal: 2000),
        budgetRecordsFromIntakes(intakes),
        day,
        referenceEnergyKcal: 2000,
        referenceEnergyIsPersonal: true,
      );
      final sugar = _n(r, 'addedSugars');
      // Unknown 8g total sugar is NOT added whole; floor is exactly
      // the strict boundary 50g, which is already over (<10%).
      expect(sugar.total, 50);
      expect(sugar.upperBudget, 50);
      expect(sugar.missingRecords, 1);
      expect(sugar.status, BudgetStatus.over);
      final h = _headline(sugar);
      expect(h.amountText, contains('至少 50.0g'));
      expect(h.amountText, contains('另有1项组成未知'));
      expect(h.percentLabel, '至少占参考上限');
      expect(h.percentValue, '100%');
    });

    test('free-sugar floor always numeric; weekly saturated three states', () {
      final daily = BudgetEngine.evaluateDay(defaultDailyLevelDefinitions, [
        IntakeRecord(date: day, amounts: {'energy': 500}),
      ], day);
      final sugar = _n(daily, 'addedSugars');
      final h = _headline(sugar);
      expect(h.amountText, contains('至少 0.0g'));
      expect(h.percentValue, isNull);

      // Partial known saturated: known average + percent, not 未知.
      final weekly = BudgetEngine.evaluateRolling7Days(
        defaultWeeklyLevelDefinitions,
        [
          IntakeRecord(date: day, amounts: {'saturatedFat': 16}),
          IntakeRecord(
            date: day.subtract(const Duration(days: 1)),
            amounts: {'energy': 500},
          ),
        ],
        day,
      );
      final sat = _n(weekly, 'saturatedFat');
      expect(sat.dataState, BudgetDataState.partialKnown);
      final sh = _headline(sat, weekly: true);
      expect(sh.amountText, contains('日均 16.0g'));
      expect(sh.amountText, isNot(contains('未知')));
      expect(sh.percentValue, '72%');

      // All unknown saturated: 未知, no percent.
      final unknownWeekly = BudgetEngine.evaluateRolling7Days(
        defaultWeeklyLevelDefinitions,
        [
          IntakeRecord(date: day, amounts: {'energy': 500}),
        ],
        day,
      );
      final unknownSat = _n(unknownWeekly, 'saturatedFat');
      expect(_headline(unknownSat, weekly: true).amountText, contains('未知'));
      expect(_headline(unknownSat, weekly: true).percentValue, isNull);
    });

    test('copper unknown + estimate labelled, never 0.0', () {
      final weekly = BudgetEngine.evaluateRolling7Days(
        defaultWeeklyLevelDefinitions,
        [
          IntakeRecord(date: day, amounts: {'energy': 500}),
        ],
        day,
      );
      final copper = _n(weekly, 'copper', scope: SourceScope.allSources);
      final h = _headline(copper, weekly: true, estimate: _estimate(1.3, day));
      expect(h.amountText, contains('未知'));
      expect(h.amountText, contains('含估算'));
      expect(h.amountText, contains('1.3mg'));
      expect(h.amountText, isNot(contains('0.0mg')));
      expect(h.percentLabel, contains('含估算'));
    });

    test('saturated <=10% equality not over; label uses ≤', () {
      final bound = 2000 * 0.10 / 9;
      for (final (v, over) in [(bound, false), (bound + 0.01, true)]) {
        final r = BudgetEngine.evaluateDay(defaultDailyLevelDefinitions, [
          IntakeRecord(date: day, amounts: {'saturatedFat': v}),
        ], day);
        final sat = _n(r, 'saturatedFat');
        expect(sat.status == BudgetStatus.over, over, reason: '$v');
        expect(budgetBoundLabelZh(sat), contains('≤10%能量'));
        expect(budgetBoundLabelZh(sat), isNot(contains('<10%能量')));
      }
    });

    test('energy plan line 还差581 unified display rounding', () {
      expect(energyPlanLineZh(2720, 3301), contains('还差 581 kcal'));
      expect(energyPlanLineZh(2720.4, 3300.6), contains('还差 约581 kcal'));
      final r = BudgetEngine.evaluateDay(
        budgetDefinitionsFor(weekly: false, planKcal: 3301),
        [
          IntakeRecord(date: day, amounts: {'energy': 2720}),
        ],
        day,
        referenceEnergyKcal: 3301,
        referenceEnergyIsPersonal: true,
      );
      final h = _headline(_n(r, 'energy'));
      expect(h.amountText, contains('还差 581 kcal'));
      expect(h.percentLabel, '占计划');
      expect(h.percentValue, '82%');

      final weekly = BudgetEngine.evaluateRolling7Days(
        budgetDefinitionsFor(weekly: true, planKcal: 3301),
        [
          IntakeRecord(date: day, amounts: {'energy': 2720}),
        ],
        day,
        referenceEnergyKcal: 3301,
        referenceEnergyIsPersonal: true,
      );
      final wh = _headline(_n(weekly, 'energy'), weekly: true);
      expect(wh.amountText, contains('日均已记 2720'));
      expect(wh.amountText, contains('计划 3301'));
      expect(wh.amountText, contains('还差 581 kcal'));
      expect(wh.amountText, contains('覆盖（有有效值）1/7天'));
      expect(wh.percentValue, '82%');
    });
  });

  testWidgets('added-sugars detail denominator from day plan', (tester) async {
    const meal = MealEntity(
      code: null,
      name: '甜食',
      brands: null,
      url: null,
      mealQuantity: '100',
      mealUnit: 'g',
      servingQuantity: null,
      servingUnit: null,
      servingSize: null,
      source: MealSourceEntity.custom,
      nutriments: MealNutrimentsEntity(
        energyKcal100: 400,
        carbohydrates100: 60,
        fat100: 10,
        proteins100: 5,
        saturatedFat100: 2,
        fiber100: 1,
        sugars100: 40,
        extraNutrients100: {'addedSugars': 12},
      ),
    );
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('zh'),
        supportedLocales: [Locale('zh'), Locale('en')],
        localizationsDelegates: [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        home: Scaffold(
          body: SingleChildScrollView(
            child: MealDetailNutrimentsTable(
              product: meal,
              usesImperialUnits: false,
              planKcal: 3301,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('参考上限<82.5 g/天'), findsOneWidget);
    expect(find.textContaining('按当日计划3301 kcal'), findsOneWidget);
  });
}
