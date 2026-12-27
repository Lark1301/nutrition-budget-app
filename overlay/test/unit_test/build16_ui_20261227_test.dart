import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart'
    show freeSugarsLowerBoundFromIntakes;
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/budget_levels/budget_summary_cards.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/daily_kcal_overview.dart';
import 'package:opennutritracker/features/profile/profile_colors.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/settings_colors.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/settings_rows.dart';
import 'package:opennutritracker/generated/l10n.dart';

IntakeEntity _intake({
  required String name,
  required DateTime day,
  double amount = 100,
  double energyKcal100 = 100,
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
      energyKcal100: energyKcal100,
      carbohydrates100: 10,
      fat100: 1,
      proteins100: 5,
      sugars100: sugars100,
      saturatedFat100: 0.5,
      fiber100: 1,
      extraNutrients100: extra,
    ),
  ),
);

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

Widget _app(Widget child, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      locale: const Locale('zh'),
      supportedLocales: const [Locale('zh'), Locale('en'), Locale('es')],
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      theme: ThemeData(brightness: brightness),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  group('BUILD-16 settings five row tints', () {
    final rows = <String, ProfileRowTint Function(bool)>{
      'foodUnits': SettingsRowTints.foodUnits,
      'heightUnits': SettingsRowTints.heightUnits,
      'bodyWeightUnit': SettingsRowTints.bodyWeightUnit,
      'energyUnit': SettingsRowTints.energyUnit,
      'defaultRawFoodUnits': SettingsRowTints.defaultRawFoodUnits,
    };

    test('every pair clears 3:1 in both themes, hues distinct', () {
      for (final entry in rows.entries) {
        for (final dark in [false, true]) {
          final tint = entry.value(dark);
          expect(
            _contrast(tint.icon, tint.background),
            greaterThanOrEqualTo(3.0),
            reason: '${entry.key} dark=$dark',
          );
        }
      }
      final hues = [
        for (final f in rows.values) HSLColor.fromColor(f(false).icon).hue,
      ];
      for (var i = 0; i < hues.length; i++) {
        for (var j = i + 1; j < hues.length; j++) {
          final diff = (hues[i] - hues[j]).abs();
          expect(math.min(diff, 360 - diff), greaterThan(12));
        }
      }
    });

    test('height/weight match the profile page pairs', () {
      for (final dark in [false, true]) {
        expect(
          SettingsRowTints.heightUnits(dark).icon,
          ProfileRowTints.height(dark).icon,
        );
        expect(
          SettingsRowTints.bodyWeightUnit(dark).background,
          ProfileRowTints.weight(dark).background,
        );
      }
    });

    testWidgets('SettingsTile renders the tint chip background', (
      tester,
    ) async {
      final tint = SettingsRowTints.energyUnit(false);
      await tester.pumpWidget(
        _app(
          SettingsTile(
            palette: AppPalette.light,
            icon: Icons.local_fire_department_rounded,
            iconColor: tint.icon,
            iconBackgroundColor: tint.background,
            title: '能量单位',
            onTap: () {},
          ),
        ),
      );
      final chip = tester.widget<SettingsIconChip>(
        find.byType(SettingsIconChip),
      );
      expect(chip.color, tint.icon);
      expect(chip.backgroundColor, tint.background);
    });
  });

  group('BUILD-16 Luces credit', () {
    test('about dialog carries Luces; no Muse word left in lib', () {
      final settings = File(
        'lib/features/settings/settings_screen.dart',
      ).readAsStringSync();
      expect(settings, contains("Text('Luces')"));
      final word = RegExp(r'\bMuse\b');
      final offenders = <String>[];
      for (final entity in Directory('lib').listSync(recursive: true)) {
        if (entity is! File) continue;
        if (!entity.path.endsWith('.dart') && !entity.path.endsWith('.arb')) {
          continue;
        }
        if (word.hasMatch(entity.readAsStringSync())) {
          offenders.add(entity.path);
        }
      }
      expect(offenders, isEmpty);
    });
  });

  group('BUILD-16 free-sugars lower bound card', () {
    test('text: confirmed floor plus unknown count, no double count', () {
      // Juice 200g at 10g sugars/100g = 20g free; its reported
      // added 4g/100g is a subset (max, not 20+8). Cake reports
      // added 12g. Rice has no sugar data -> unknown.
      final bound = freeSugarsLowerBoundFromIntakes([
        _intake(
          name: '橙汁',
          day: DateTime(2026, 12, 27, 8),
          amount: 200,
          sugars100: 10,
          extra: const {'addedSugars': 4},
        ),
        _intake(
          name: '蛋糕',
          day: DateTime(2026, 12, 27, 9),
          sugars100: 20,
          extra: const {'addedSugars': 12},
        ),
        _intake(name: '米饭', day: DateTime(2026, 12, 27, 12)),
      ]);
      expect(bound.knownGrams, 32);
      expect(bound.unknownRecords, 1);
      expect(
        freeSugarsLowerBoundText(const Locale('zh'), bound),
        '本日已确认游离糖至少 32g，另有1项未知（实际可能更高）',
      );
    });

    testWidgets('card shows the floor line under the panel slot', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          BudgetSummaryCards(
            dayIntakes: [
              _intake(
                name: '蜂蜜',
                day: DateTime(2026, 12, 27, 8),
                amount: 50,
                sugars100: 80,
              ),
            ],
            weekIntakes: null,
            anchor: DateTime(2026, 12, 27),
          ),
        ),
      );
      // BUILD-17: free sugars live only in the T3 row; the
      // duplicate lower-bound card is gone.
      expect(find.text('T3 游离糖下界'), findsNothing);
      // Week card hidden while week data is absent.
      expect(find.textContaining('日均'), findsNothing);
    });
  });

  group('BUILD-16 weekly 日均/最高日/覆盖', () {
    test('summary over rolling 7 days, outside window excluded', () {
      final anchor = DateTime(2026, 12, 27);
      final summary = weeklyEnergySummaryFromIntakes([
        _intake(name: 'a', day: DateTime(2026, 12, 21, 9), amount: 700),
        _intake(name: 'b', day: DateTime(2026, 12, 25, 9), amount: 2100),
        _intake(name: 'c', day: DateTime(2026, 12, 27, 9), amount: 1400),
        // 8 days before the anchor: outside the rolling window.
        _intake(name: 'old', day: DateTime(2026, 12, 20, 9), amount: 9999),
      ], anchor);
      expect(summary.totalKcal, 4200);
      expect(summary.dailyAverageKcal, 1400); // BUILD-17 valid-day average
      expect(summary.highestDay, DateTime(2026, 12, 25));
      expect(summary.highestDayKcal, 2100);
      expect(summary.coveredDays, 3);
      expect(
        weeklyEnergySummaryText(const Locale('zh'), summary),
        '有记录日均 1400 kcal · 最高日 12月25日 2100 kcal · 覆盖 3/7 天（完整周均值待定）',
      );
    });

    test('empty week says no records, coverage 0/7', () {
      final summary = weeklyEnergySummaryFromIntakes(
        const [],
        DateTime(2026, 12, 27),
      );
      expect(summary.coveredDays, 0);
      expect(
        weeklyEnergySummaryText(const Locale('zh'), summary),
        '近7天无记录 · 覆盖 0/7 天',
      );
    });
  });

  group('BUILD-16 whole-meal trial with tray', () {
    test('breakdown text sums logged + queued + this', () {
      expect(
        mealDetailTrayBreakdownText(
          locale: const Locale('zh'),
          loggedKcal: 800,
          trayKcal: 300,
          trayCount: 2,
          currentKcal: 150,
        ),
        '全天已记 800 + 本餐待加 450（待记 300（2项）+ 本次 150） → 加入后全天合计 1250 kcal',
      );
    });

    testWidgets('header projected total includes the tray', (tester) async {
      await tester.pumpWidget(
        _app(
          const DailyKcalOverview(
            dayKcalConsumed: 800,
            dayKcalGoal: 2000,
            currentSelectionKcal: 150,
            trayKcal: 300,
            trayCount: 2,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(
          '全天已记 800 + 本餐待加 450（待记 300（2项）+ 本次 150） → 加入后全天合计 1250 kcal',
        ),
        findsOneWidget,
      );
      // Day-total tail is the projected 1250, not 950.
      expect(find.textContaining('1250'), findsWidgets);
      expect(find.textContaining('950'), findsNothing);
    });

    testWidgets('no tray keeps the old selection line', (tester) async {
      await tester.pumpWidget(
        _app(
          const DailyKcalOverview(
            dayKcalConsumed: 800,
            dayKcalGoal: 2000,
            currentSelectionKcal: 150,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('待记'), findsNothing);
      expect(find.textContaining('950'), findsWidgets);
    });
  });
}
