import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/budget_level_panel.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_glass_bar.dart';

// fix26.68 (GY 2027-01-01 UI recommendation package): normal rows
// fraction + percent only, no chip; short chip only for unknown /
// estimate / strict bound / personal target / possible over;
// blue bar body, orange-red over-limit tail, numbers sync.
void main() {
  double contrast(Color a, Color b) {
    double lum(Color c) {
      double f(double v) => v <= 0.03928
          ? v / 12.92
          : math.pow((v + 0.055) / 1.055, 2.4) as double;
      return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
    }

    final la = lum(a);
    final lb = lum(b);
    return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
  }

  test('tail width: excess share, min/cap, state gated', () {
    double tail(double frac, NutrientAlarmState state) =>
        glassBarTailWidth(measuredFraction: frac, width: 200, state: state);
    expect(tail(1.0, NutrientAlarmState.alarm), 0);
    expect(tail(0.9, NutrientAlarmState.alarm), 0);
    expect(tail(1.1, NutrientAlarmState.alarm), closeTo(200 / 11, 0.01));
    expect(tail(2.0, NutrientAlarmState.softCap), closeTo(100, 0.01));
    // Huge excess capped at 60% so the blue body stays visible.
    expect(tail(10.0, NutrientAlarmState.alarm), closeTo(120, 0.01));
    // Tiny excess still visible.
    expect(tail(1.001, NutrientAlarmState.alarm), 6);
    // Estimate-over / warning / ok never paint a tail.
    expect(tail(1.5, NutrientAlarmState.estimateOver), 0);
    expect(tail(1.5, NutrientAlarmState.warning), 0);
    expect(tail(1.5, NutrientAlarmState.ok), 0);
  });

  test('blue body contrast; tail colours by state', () {
    expect(
      contrast(nutrientBarBodyColor(Brightness.light), const Color(0xFFE9EDEA)),
      greaterThanOrEqualTo(3),
    );
    expect(
      contrast(nutrientBarBodyColor(Brightness.dark), const Color(0xFF2A3138)),
      greaterThanOrEqualTo(3),
    );
    expect(
      nutrientBarTailColor(NutrientAlarmState.alarm, Brightness.light),
      NutrientStateColors.alarmLight,
    );
    expect(
      nutrientBarTailColor(NutrientAlarmState.softCap, Brightness.light),
      NutrientStateColors.softCapLight,
    );
    expect(
      nutrientBarTailColor(NutrientAlarmState.estimateOver, Brightness.light),
      isNull,
    );
  });

  testWidgets('over-limit sodium: fraction+percent, strict chip, '
      'no over/pure-cap chip, red tail present', (tester) async {
    final intake = IntakeEntity(
      id: '1',
      unit: 'g',
      amount: 200,
      type: IntakeTypeEntity.breakfast,
      dateTime: DateTime(2026, 12, 19, 8),
      meal: MealEntity(
        code: 'x',
        name: 'test',
        url: null,
        mealQuantity: null,
        mealUnit: 'g',
        servingQuantity: null,
        servingUnit: null,
        servingSize: null,
        source: MealSourceEntity.off,
        nutriments: const MealNutrimentsEntity(
          energyKcal100: 200,
          carbohydrates100: 20,
          fat100: 10,
          proteins100: 5,
          sugars100: 2,
          saturatedFat100: 3,
          fiber100: 2,
          sodium100: 1500,
          cholesterol100: 50,
          salt100: 3.75,
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        supportedLocales: const [Locale('zh'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        home: Scaffold(
          body: SingleChildScrollView(
            child: BudgetLevelPanel(
              intakes: [intake],
              selectedDay: DateTime(2026, 12, 19),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Fraction + percent at the bar's right end (3000/2000mg).
    expect(find.textContaining('3000mg'), findsWidgets);
    expect(find.textContaining('150%'), findsWidgets);
    // Strict bound is one of the five chip kinds.
    expect(find.textContaining('严格界'), findsWidgets);
    // Normal judgement chips are gone from the default layer.
    expect(find.text('超上限'), findsNothing);
    expect(find.textContaining('纯上限'), findsNothing);
    expect(find.text('近线'), findsNothing);
    // Red tail segment painted (gradient carries the alarm colour).
    final tail = find.byWidgetPredicate((w) {
      if (w is! Container) return false;
      final d = w.decoration;
      if (d is! BoxDecoration) return false;
      final g = d.gradient;
      return g is LinearGradient &&
          g.colors.contains(NutrientStateColors.alarmLight);
    });
    expect(tail, findsWidgets);
    // Blue body painted too.
    final body = find.byWidgetPredicate((w) {
      if (w is! Container) return false;
      final d = w.decoration;
      if (d is! BoxDecoration) return false;
      final g = d.gradient;
      return g is LinearGradient &&
          g.colors.contains(NutrientStateColors.barBodyLight);
    });
    expect(body, findsWidgets);
    await tester.pump(const Duration(seconds: 10));
  });
}
