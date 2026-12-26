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
}
