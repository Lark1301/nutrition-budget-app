// 卡顿治理 (audit 2026-12-26 §6, panel part): cache-key coverage,
// memo behaviour, parallel 7-day fetch assembly, BUILD-tag sync,
// and numbers-follow-records widget checks for the two diary
// panels. Written without a local Flutter SDK; run with
// `flutter test test/unit_test/panel_compute_cache_20261226_test.dart`.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/budget_level_panel.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/daily_nutrient_panel.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/panel_compute_cache.dart';

IntakeEntity _intake({
  String id = 'a',
  String name = 'test food',
  double amount = 100,
  String unit = 'g',
  IntakeTypeEntity type = IntakeTypeEntity.breakfast,
  DateTime? dateTime,
  double? sodium100 = 1000,
  Map<String, double>? extra,
  List<String>? estimated,
}) => IntakeEntity(
  id: id,
  unit: unit,
  amount: amount,
  type: type,
  dateTime: dateTime ?? DateTime(2026, 12, 26, 8),
  meal: MealEntity(
    code: null,
    name: name,
    url: null,
    mealQuantity: null,
    mealUnit: 'g',
    servingQuantity: null,
    servingUnit: null,
    servingSize: null,
    source: MealSourceEntity.custom,
    nutriments: MealNutrimentsEntity(
      energyKcal100: 200,
      carbohydrates100: 20,
      fat100: 10,
      proteins100: 5,
      sugars100: 2,
      saturatedFat100: 3,
      fiber100: 2,
      sodium100: sodium100,
      extraNutrients100: extra,
      estimatedNutrientIds: estimated,
    ),
  ),
);

void main() {
  group('intakeListFingerprint covers every computation input', () {
    final base = intakeListFingerprint([_intake()]);

    test('identical content in a new list fingerprints equal', () {
      expect(intakeListFingerprint([_intake()]), base);
      expect(intakeListFingerprint(const []), isNot(base));
    });

    test('amount / unit / type / date changes all miss', () {
      expect(intakeListFingerprint([_intake(amount: 200)]), isNot(base));
      expect(intakeListFingerprint([_intake(unit: 'ml')]), isNot(base));
      expect(
        intakeListFingerprint([_intake(type: IntakeTypeEntity.lunch)]),
        isNot(base),
      );
      expect(
        intakeListFingerprint([_intake(dateTime: DateTime(2026, 12, 25, 8))]),
        isNot(base),
      );
    });

    test('meal name change misses (estimate matching is by name)', () {
      expect(intakeListFingerprint([_intake(name: '牛奶')]), isNot(base));
    });

    test('nutriment / extra / estimated-id changes all miss', () {
      expect(intakeListFingerprint([_intake(sodium100: 500)]), isNot(base));
      expect(intakeListFingerprint([_intake(sodium100: null)]), isNot(base));
      expect(
        intakeListFingerprint([
          _intake(extra: const {'vitaminK2': 10}),
        ]),
        isNot(base),
      );
      expect(
        intakeListFingerprint([
          _intake(estimated: const ['sodium']),
        ]),
        isNot(base),
      );
    });

    test('record order matters (detail lists render in order)', () {
      final a = _intake(id: 'a');
      final b = _intake(id: 'b', name: 'other');
      expect(
        intakeListFingerprint([a, b]),
        isNot(intakeListFingerprint([b, a])),
      );
    });
  });

  group('panelComputeKey', () {
    String key({
      bool weekly = false,
      DateTime? anchor,
      Map<String, Object?> inputs = const {'weightKg': 70.0},
    }) => panelComputeKey(
      panel: 'dailyNutrientPanel',
      weekly: weekly,
      anchor: anchor ?? DateTime(2026, 12, 26, 8),
      records: intakeListFingerprint([_intake()]),
      inputs: inputs,
    );

    test('contains the build tag (basis change invalidates)', () {
      expect(key(), contains(panelComputeBuildTag));
    });

    test('anchor time-of-day does not miss, anchor date does', () {
      expect(key(anchor: DateTime(2026, 12, 26, 23, 59)), key());
      expect(key(anchor: DateTime(2026, 12, 25, 8)), isNot(key()));
    });

    test('window and weight changes miss', () {
      expect(key(weekly: true), isNot(key()));
      expect(key(inputs: const {'weightKg': 71.0}), isNot(key()));
      expect(key(inputs: const {'weightKg': null}), isNot(key()));
    });

    test('build tag stays in sync with web/index.html BUILD', () {
      final html = File('web/index.html').readAsStringSync();
      final match = RegExp(r"var BUILD = '([^']+)'").firstMatch(html);
      expect(match, isNotNull, reason: 'BUILD stamp not found');
      expect(panelComputeBuildTag, match!.group(1));
    });
  });

  group('PanelComputeMemo', () {
    test('same key computes once, new key recomputes', () {
      final memo = PanelComputeMemo<int>();
      var runs = 0;
      int compute() => ++runs;
      expect(memo.get('k1', compute), 1);
      expect(memo.get('k1', compute), 1);
      expect(memo.computeCount, 1);
      expect(memo.get('k2', compute), 2);
      expect(memo.computeCount, 2);
    });

    test('day and week entries coexist (toggle hits both ways)', () {
      final memo = PanelComputeMemo<String>(capacity: 4);
      memo.get('day', () => 'd');
      memo.get('week', () => 'w');
      expect(memo.get('day', () => 'x'), 'd');
      expect(memo.get('week', () => 'x'), 'w');
      expect(memo.computeCount, 2);
    });

    test('LRU evicts beyond capacity', () {
      final memo = PanelComputeMemo<int>(capacity: 2);
      memo.get('a', () => 1);
      memo.get('b', () => 2);
      memo.get('a', () => 99); // touch a, b becomes eldest
      memo.get('c', () => 3); // evicts b
      expect(memo.get('a', () => 99), 1);
      expect(memo.get('b', () => 22), 22);
    });
  });

  group('fetchPanelWeek (7 days x 5 meals, parallel)', () {
    test('all 35 queries start before any completes; assembly '
        'order is day-major, meal order as passed', () async {
      var started = 0;
      final completers = <String, Completer<List<String>>>{};
      Future<List<String>> Function(DateTime) fetcher(String meal) {
        return (day) {
          started++;
          final label = '${day.day}-$meal';
          final completer = Completer<List<String>>();
          completers[label] = completer;
          return completer.future;
        };
      }

      final future = fetchPanelWeek<String>(
        anchor: DateTime(2026, 12, 26),
        fetchers: [
          fetcher('breakfast'),
          fetcher('lunch'),
          fetcher('dinner'),
          fetcher('snack'),
          fetcher('supplement'),
        ],
      );
      // Let the synchronous launches settle: every query must
      // already be in flight (the old serial loop would have
      // started exactly one).
      await Future<void>.delayed(Duration.zero);
      expect(started, 35);

      // Complete in reverse order; result must still be the old
      // serial order: anchor day first (26..20), meals in order.
      for (final entry in completers.entries.toList().reversed) {
        entry.value.complete([entry.key]);
      }
      final result = await future;
      expect(result, [
        for (var day = 26; day >= 20; day--)
          for (final meal in [
            'breakfast',
            'lunch',
            'dinner',
            'snack',
            'supplement',
          ])
            '$day-$meal',
      ]);
    });

    test('one failing query fails the whole load (old fallback)', () async {
      final future = fetchPanelWeek<String>(
        anchor: DateTime(2026, 12, 26),
        fetchers: [
          (day) async => ['ok-${day.day}'],
          (day) async => throw StateError('db gone'),
        ],
      );
      await expectLater(future, throwsStateError);
    });

    test('quick-water fingerprint follows amount and date', () {
      IntakeRecord record(double ml, int day) =>
          IntakeRecord(date: DateTime(2026, 12, day), amounts: {'water': ml});
      final base = intakeRecordListFingerprint([record(300, 26)]);
      expect(intakeRecordListFingerprint([record(300, 26)]), base);
      expect(intakeRecordListFingerprint([record(500, 26)]), isNot(base));
      expect(intakeRecordListFingerprint([record(300, 25)]), isNot(base));
    });
  });

  group('panels: numbers follow records, rebuilds reuse cache', () {
    Widget wrap(Widget child) => MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

    testWidgets('daily panel sodium updates when amount changes', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          DailyNutrientPanel(
            intakes: [_intake(amount: 100)],
            selectedDay: DateTime(2026, 12, 26),
          ),
        ),
      );
      await tester.pump();
      // 100 g x 1000 mg/100 g = 1000 mg, sodium is a default row.
      expect(find.textContaining('1000 /'), findsOneWidget);

      await tester.pumpWidget(
        wrap(
          DailyNutrientPanel(
            intakes: [_intake(amount: 200)],
            selectedDay: DateTime(2026, 12, 26),
          ),
        ),
      );
      await tester.pump();
      expect(find.textContaining('2000 /'), findsOneWidget);
      expect(find.textContaining('1000 /'), findsNothing);
    });

    testWidgets('budget panel renders, details load lazily on '
        'expand, amount change updates numbers', (tester) async {
      await tester.pumpWidget(
        wrap(
          BudgetLevelPanel(
            intakes: [_intake(amount: 100)],
            selectedDay: DateTime(2026, 12, 26),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Intake · 7 Priority Tiers'), findsOneWidget);
      expect(find.textContaining('钠（各来源合计）'), findsOneWidget);
      // Collapsed: measured detail lines are not built yet.
      expect(find.textContaining('条标签实测'), findsNothing);

      // Expand the first rows; measured details appear.
      for (final tile
          in find.byIcon(Icons.info_outline_rounded).evaluate().take(12).toList()) {
        await tester.ensureVisible(find.byWidget(tile.widget));
        await tester.tap(find.byWidget(tile.widget), warnIfMissed: false);
        await tester.pump();
      }
      expect(find.textContaining('条标签实测'), findsWidgets);

      await tester.pumpWidget(
        wrap(
          BudgetLevelPanel(
            intakes: [_intake(amount: 200)],
            selectedDay: DateTime(2026, 12, 26),
          ),
        ),
      );
      await tester.pump();
      // Sodium total doubled: 2000 mg now present in the panel.
      expect(find.textContaining('2000'), findsWidgets);
    });
  });
}
