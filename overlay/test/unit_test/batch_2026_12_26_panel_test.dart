import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/daily_nutrient_panel.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_contribution_sheet.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_glass_bar.dart';
import 'package:opennutritracker/features/trends/presentation/trends_calc.dart';

NutrientResult _r({
  String id = 'sodium',
  double total = 0,
  double? lower,
  double? upper = 2000,
  BudgetStatus status = BudgetStatus.ok,
  BudgetStrength? upperStrength = BudgetStrength.official,
  UpperLimitKind kind = UpperLimitKind.bounded,
}) => NutrientResult(
  nutrientId: id,
  total: total,
  lowerBudget: lower,
  upperBudget: upper,
  lowerStrength: null,
  upperStrength: upperStrength,
  scope: SourceScope.allSources,
  pureUpperLimit: upper != null && lower == null,
  upperLimitKind: kind,
  referencePointBudget: null,
  status: status,
  missingRecords: 0,
  note: null,
);

double _contrast(Color a, Color b) {
  double lum(Color c) {
    double f(double v) => v <= 0.03928
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
  }

  final la = lum(a);
  final lb = lum(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

IntakeEntity _intake(
  String name,
  MealNutrimentsEntity n, {
  double amount = 100,
}) => IntakeEntity(
  id: 't-$name',
  unit: 'g',
  amount: amount,
  type: IntakeTypeEntity.breakfast,
  dateTime: DateTime(2026, 12, 26, 8),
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
    nutriments: n,
  ),
);

void main() {
  group('state enum split (scheme A)', () {
    test('measured true over = alarm, number red light and dark', () {
      final r = _r(total: 2600, status: BudgetStatus.over);
      expect(nutrientAlarmState(r), NutrientAlarmState.alarm);
      expect(
        nutrientStateNumberColor(NutrientAlarmState.alarm, Brightness.light),
        NutrientStateColors.alarmLight,
      );
      expect(
        nutrientStateNumberColor(NutrientAlarmState.alarm, Brightness.dark),
        const Color(0xFFE86A5E),
      );
    });

    test('estimate-only over = deep orange, never red, not alarm', () {
      final r = _r(total: 1500, status: BudgetStatus.ok);
      final state = nutrientAlarmState(r, combinedTotal: 2400);
      expect(state, NutrientAlarmState.estimateOver);
      final color = nutrientStateNumberColor(state, Brightness.light);
      expect(color, NutrientStateColors.softCapLight);
      expect(color, isNot(NutrientStateColors.alarmLight));
    });

    test('80% of upper = warning orange; protein soft cap deep orange', () {
      expect(
        nutrientAlarmState(_r(total: 1600, status: BudgetStatus.warning)),
        NutrientAlarmState.warning,
      );
      expect(
        nutrientAlarmState(
          _r(
            id: 'protein',
            total: 200,
            upper: 116,
            status: BudgetStatus.over,
            upperStrength: BudgetStrength.softLimit,
          ),
        ),
        NutrientAlarmState.softCap,
      );
    });

    test('alcohol measured present alarms; estimate alone does not', () {
      final withAlcohol = _r(
        id: 'alcohol',
        total: 5,
        upper: null,
        status: BudgetStatus.lowerIsBetter,
        kind: UpperLimitKind.lowerIsBetter,
      );
      expect(nutrientAlarmState(withAlcohol), NutrientAlarmState.alarm);
      final estimateOnly = _r(
        id: 'alcohol',
        total: 0,
        upper: null,
        status: BudgetStatus.lowerIsBetter,
        kind: UpperLimitKind.lowerIsBetter,
      );
      expect(
        nutrientAlarmState(estimateOnly, combinedTotal: 5),
        NutrientAlarmState.ok,
      );
    });

    test('customReminder is reserved with a number colour, unused', () {
      expect(
        NutrientAlarmState.values,
        contains(NutrientAlarmState.customReminder),
      );
      expect(
        nutrientStateNumberColor(
          NutrientAlarmState.customReminder,
          Brightness.light,
        ),
        isNotNull,
      );
    });
  });

  group('alarm promotion survives identity colours', () {
    test('over-limit row not hidden even when user hid it', () {
      final results = [
        _r(id: 'sodium'),
        _r(id: 'calcium', total: 3000, status: BudgetStatus.over),
        _r(id: 'iron'),
      ];
      final visible = dailyPanelVisibleResults(results, const {}, const {
        NutrientPanelKeys.calcium: false,
      });
      expect(visible.map((e) => e.nutrientId), contains('calcium'));
      expect(visible.map((e) => e.nutrientId), isNot(contains('iron')));
    });

    test('alcohol promoted; estimate-over not promoted', () {
      final results = [
        _r(
          id: 'alcohol',
          total: 5,
          upper: null,
          status: BudgetStatus.lowerIsBetter,
          kind: UpperLimitKind.lowerIsBetter,
        ),
        _r(id: 'calcium', total: 900),
      ];
      final visible = dailyPanelVisibleResults(results, const {
        'calcium': BudgetEstimate(2000, 1),
      }, const {});
      expect(visible.map((e) => e.nutrientId), contains('alcohol'));
      expect(visible.map((e) => e.nutrientId), isNot(contains('calcium')));
    });
  });

  group('parent/child dedupe (GY 2026-12-26 fibre duplicate)', () {
    test('child suppressed only when its main row is rendered', () {
      expect(
        panelChildRowSuppressed('fibre', {'fibre', 'carbohydrates'}),
        isTrue,
      );
      expect(panelChildRowSuppressed('fibre', {'carbohydrates'}), isFalse);
      expect(
        panelChildRowSuppressed('alphaLinolenicAcid', {
          'omega3EpaDha',
          'alphaLinolenicAcid',
        }),
        isTrue,
      );
      expect(panelParentChildIds['carbohydrates'], ['fibre']);
      expect(panelParentChildIds['omega3EpaDha'], ['alphaLinolenicAcid']);
    });

    test('fibre main row keeps budget judgement and default visibility', () {
      // Keeping the main row (not the carbs child) is what preserves
      // the 25g budget bar/percent and alarm promotion path.
      expect(dailyPanelDefaultVisibleIds, contains('fibre'));
      final visible = dailyPanelVisibleResults(
        [
          _r(id: 'fibre', total: 14.6, lower: 25, upper: null),
          _r(id: 'carbohydrates', total: 76, upper: 300),
        ],
        const {},
        const {},
      );
      expect(visible.map((e) => e.nutrientId), contains('fibre'));
      expect(
        visible.map((e) => e.nutrientId),
        isNot(contains('carbohydrates')),
      );
    });

    testWidgets('expanded panel shows fibre and soluble rows once', (
      tester,
    ) async {
      final intakes = [
        _intake(
          '面包',
          const MealNutrimentsEntity(
            energyKcal100: 260,
            carbohydrates100: 50,
            fat100: 3,
            proteins100: 8,
            sugars100: 3,
            saturatedFat100: 0.5,
            fiber100: 3,
            sodium100: 400,
          ),
        ),
      ];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: DailyNutrientPanel(
                intakes: intakes,
                selectedDay: DateTime(2026, 12, 26),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.ensureVisible(find.textContaining('显示更多'));
      await tester.pump();
      await tester.tap(find.textContaining('显示更多'));
      await tester.pump();
      // Carbs main row is now rendered, but fibre must not repeat
      // as its child; soluble/insoluble live under fibre only.
      expect(find.text('碳水'), findsOneWidget);
      expect(find.text('膳食纤维'), findsOneWidget);
      expect(find.text('可溶性纤维'), findsOneWidget);
      expect(find.text('不可溶性纤维'), findsOneWidget);
      // ALA has its own main row once expanded: no Omega3 child copy
      // (Omega3 EPA+DHA itself is a weekly-window row, absent here).
      expect(find.text('ALA（α-亚麻酸）'), findsNothing);
    });
  });

  group('identity colours', () {
    test('six defaults keep >=3:1 vs light track, brightened in dark', () {
      const lightTrack = Color(0xFFE9EDEA);
      const darkTrack = Color(0xFF2A3138);
      for (final id in dailyPanelDefaultVisibleIds) {
        expect(
          _contrast(nutrientIdentityColor(id, Brightness.light), lightTrack),
          greaterThanOrEqualTo(3),
          reason: '$id light identity vs track',
        );
        expect(
          _contrast(nutrientIdentityColor(id, Brightness.dark), darkTrack),
          greaterThanOrEqualTo(3),
          reason: '$id dark identity vs track',
        );
      }
    });

    test('every mapped identity keeps >=3:1 vs light track', () {
      const lightTrack = Color(0xFFE9EDEA);
      for (final entry in nutrientIdentityColorsLight.entries) {
        expect(
          _contrast(entry.value, lightTrack),
          greaterThanOrEqualTo(3),
          reason: entry.key,
        );
      }
    });
  });

  group('contribution ranking + child rows', () {
    test('ranking sorts by amount and labels estimates', () {
      const measured = BudgetEstimate(300, 2, [
        BudgetEstimateDetail(
          foodName: '面包',
          amountLabel: '100g',
          sourceLabel: '标签实测',
          basisLabel: '',
          value: 100,
        ),
        BudgetEstimateDetail(
          foodName: '火腿',
          amountLabel: '50g',
          sourceLabel: '标签实测',
          basisLabel: '',
          value: 200,
        ),
      ]);
      const estimate = BudgetEstimate(150, 1, [
        BudgetEstimateDetail(
          foodName: '汤',
          amountLabel: '300ml',
          sourceLabel: '类别比例',
          basisLabel: '',
          value: 150,
        ),
      ]);
      final rows = nutrientContributionRanking(measured, estimate);
      expect(rows.map((r) => r.foodName), ['火腿', '汤', '面包']);
      expect(rows[1].estimated, isTrue);
      expect(rows[0].estimated, isFalse);
    });

    test('extra split sum reports missing instead of zero', () {
      final none = extraNutrientTotalFromIntakes(const [], const [
        'solubleFibre',
      ]);
      expect(none.any, isFalse);
      final intake = _intake(
        '燕麦片',
        const MealNutrimentsEntity(
          energyKcal100: 380,
          carbohydrates100: 60,
          fat100: 7,
          proteins100: 13,
          sugars100: null,
          saturatedFat100: null,
          fiber100: 10,
          extraNutrients100: {'solubleFibre': 4, 'epa': 20},
        ),
        amount: 50,
      );
      final soluble = extraNutrientTotalFromIntakes(
        [intake],
        const ['solubleFibre', 'solubleFiber'],
      );
      expect(soluble.any, isTrue);
      expect(soluble.total, 2);
    });
  });

  group('report daily average excludes empty days', () {
    test('denominator counts recorded days only', () {
      final result = recordedDailyAverage(const [
        (value: 2000.0, recorded: true),
        (value: 0.0, recorded: false),
        (value: 1000.0, recorded: true),
        (value: 0.0, recorded: false),
      ]);
      expect(result.denominator, 2);
      expect(result.average, 1500);
      expect(recordedDailyAverage(const []).denominator, 0);
    });
  });

  group('search six-word regression', () {
    test('鸡蛋/牛奶/燕麦/avena/leche/huevo crudo', () {
      expect(searchLocalFoodLibrary('鸡蛋').first.name, contains('鸡蛋'));
      expect(searchLocalFoodLibrary('牛奶').first.name, contains('牛奶'));
      expect(searchLocalFoodLibrary('燕麦').first.name, '燕麦片');
      expect(searchLocalFoodLibrary('avena').first.name, '燕麦片');
      expect(searchLocalFoodLibrary('leche').first.name, '全脂牛奶');
      expect(searchLocalFoodLibrary('huevo crudo').first.name, contains('鸡蛋'));
    });
  });

  testWidgets('panel: glass bars, fibre child rows, tap bar ranking', (
    tester,
  ) async {
    final intakes = [
      _intake(
        '咸火腿',
        const MealNutrimentsEntity(
          energyKcal100: 250,
          carbohydrates100: 2,
          fat100: 15,
          proteins100: 20,
          sugars100: 1,
          saturatedFat100: 5,
          fiber100: 0,
          sodium100: 3000,
        ),
      ),
      _intake(
        '面包',
        const MealNutrimentsEntity(
          energyKcal100: 260,
          carbohydrates100: 50,
          fat100: 3,
          proteins100: 8,
          sugars100: 3,
          saturatedFat100: 0.5,
          fiber100: 3,
          sodium100: 400,
        ),
      ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: DailyNutrientPanel(
              intakes: intakes,
              selectedDay: DateTime(2026, 12, 26),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(NutrientGlassBar), findsWidgets);
    // GY 2026-12-26: no per-row estimate label (legend explains the
    // hatch); sodium fraction and percent share one line.
    expect(find.textContaining('（含估算）'), findsNothing);
    final sodiumAmount = find.text('3400 / 2000mg');
    final sodiumPercent = find.text('170%');
    expect(sodiumAmount, findsOneWidget);
    expect(sodiumPercent, findsOneWidget);
    expect(
      tester.getCenter(sodiumAmount).dy,
      closeTo(tester.getCenter(sodiumPercent).dy, 1),
    );
    // Fibre is a default row; its soluble/insoluble children show
    // values only and honestly report missing split data.
    expect(find.text('可溶性纤维'), findsOneWidget);
    expect(find.text('不可溶性纤维'), findsOneWidget);
    expect(find.text('无拆分数据'), findsWidgets);
    // Tap the sodium bar: contribution ranking, ham first.
    final sodiumBar = find.byWidgetPredicate(
      (w) => w is NutrientGlassBar && w.nutrientId == 'sodium',
    );
    expect(sodiumBar, findsOneWidget);
    await tester.tap(sodiumBar);
    await tester.pumpAndSettle();
    expect(find.textContaining('当日食物贡献'), findsOneWidget);
    expect(find.text('咸火腿'), findsOneWidget);
    expect(find.text('面包'), findsOneWidget);
  });

  group('GY 2026-12-26 panel feedback', () {
    testWidgets('amount fraction and percent share one line, percent '
        'bold state colour, fraction muted', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: NutrientAmountLine(
              amountText: '2379 / 2000mg',
              percentValue: '119%',
              state: NutrientAlarmState.alarm,
            ),
          ),
        ),
      );
      final amount = find.text('2379 / 2000mg');
      final percent = find.text('119%');
      expect(amount, findsOneWidget);
      expect(percent, findsOneWidget);
      expect(
        tester.getCenter(amount).dy,
        closeTo(tester.getCenter(percent).dy, 1),
      );
      final rich = tester.widget<Text>(percent);
      final spans = (rich.textSpan! as TextSpan).children!;
      final percentSpan = spans.last as TextSpan;
      expect(percentSpan.style!.color, NutrientStateColors.alarmLight);
      expect(percentSpan.style!.fontWeight, FontWeight.w700);
      final amountText = tester.widget<Text>(amount);
      // GY 2026-12-26: nothing truncates — no line cap, no ellipsis.
      expect(amountText.maxLines, isNull);
      expect(amountText.overflow, isNot(TextOverflow.ellipsis));
      expect(amountText.style!.color, isNot(NutrientStateColors.alarmLight));
      // GY 2026-12-26: fraction + percentage right-aligned.
      expect(amountText.textAlign, TextAlign.right);
      expect(rich.textAlign, TextAlign.right);
      // BUILD-12 batch C: 8dp right inset so the percent can
      // never clip against the card edge.
      expect(
        tester.getTopRight(percent).dx,
        closeTo(
          tester.view.physicalSize.width / tester.view.devicePixelRatio - 8,
          1,
        ),
      );
    });

    testWidgets('long fraction wraps in full, never ellipsises', (
      tester,
    ) async {
      // Synthetic long fraction (wrap behaviour only; the real
      // above-bar label no longer carries TDEE wording, GY 2026-12-26).
      const longAmount = '0.0g / 参考上限 43.5g（<10%能量，非硬上限），到线即止不用凑足';
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 320,
              child: NutrientAmountLine(
                amountText: longAmount,
                percentLabel: '占参考上限',
                percentValue: '15%',
                state: NutrientAlarmState.ok,
              ),
            ),
          ),
        ),
      );
      final amount = tester.widget<Text>(find.text(longAmount));
      expect(amount.maxLines, isNull);
      expect(amount.overflow, isNot(TextOverflow.ellipsis));
      expect(find.textContaining('15%'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('glass bar frame stays neutral (no state border/tick)', (
      tester,
    ) async {
      late ThemeData theme;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                theme = Theme.of(context);
                return const NutrientGlassBar(
                  nutrientId: 'sodium',
                  measuredFraction: 1,
                );
              },
            ),
          ),
        ),
      );
      final containers = tester.widgetList<Container>(
        find.descendant(
          of: find.byType(NutrientGlassBar),
          matching: find.byType(Container),
        ),
      );
      final framed = containers.where(
        (c) =>
            c.decoration is BoxDecoration &&
            (c.decoration! as BoxDecoration).border != null,
      );
      expect(framed, hasLength(1));
      final border =
          (framed.single.decoration! as BoxDecoration).border! as Border;
      expect(border.top.color, theme.colorScheme.outlineVariant);
      expect(border.top.width, 0.5);
      // No container in the bar uses the alarm red.
      for (final c in containers) {
        final d = c.decoration;
        if (d is BoxDecoration) {
          expect(d.color, isNot(NutrientStateColors.alarmLight));
        }
        expect(c.color, isNot(NutrientStateColors.alarmLight));
      }
    });
  });
}
