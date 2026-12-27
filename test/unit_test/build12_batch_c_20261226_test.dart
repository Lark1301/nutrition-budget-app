import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/presentation/main_screen.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/styles/app_theme.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/budget_level_panel.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_glass_bar.dart';
import 'package:opennutritracker/generated/l10n.dart';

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

double _hueDegrees(Color c) => HSVColor.fromColor(c).hue;

void main() {
  group('BUILD-12 C energy identity colour', () {
    test('terracotta, hue far from fibre green, >=3:1 on both tracks', () {
      const lightTrack = Color(0xFFE9EDEA);
      const darkTrack = Color(0xFF2A3138);
      final energy = nutrientIdentityColorsLight['energy']!;
      final fibre = nutrientIdentityColorsLight['fibre']!;
      expect(energy, const Color(0xFFBD6B42));
      expect(fibre, const Color(0xFF3F8B5A));
      // Script-computed: 3.32:1 light, 3.35:1 dark (single hex).
      expect(_contrast(energy, lightTrack), greaterThanOrEqualTo(3));
      expect(_contrast(energy, darkTrack), greaterThanOrEqualTo(3));
      expect(_contrast(energy, lightTrack), closeTo(3.32, 0.05));
      expect(_contrast(energy, darkTrack), closeTo(3.35, 0.05));
      final hueDiff = (_hueDegrees(energy) - _hueDegrees(fibre)).abs();
      expect(math.min(hueDiff, 360 - hueDiff), greaterThan(90));
      // Dark-mode white-mix stays readable on the dark track too.
      expect(
        _contrast(nutrientIdentityColor('energy', Brightness.dark), darkTrack),
        greaterThanOrEqualTo(3),
      );
    });
  });

  group('BUILD-12 C right-edge estimate label', () {
    testWidgets('percent never reaches the card edge; amount wraps', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 320,
              child: NutrientAmountLine(
                amountText: '39.5g（实测0.0g+估算39.5g） / 参考上限 43.5g',
                percentLabel: '占参考上限',
                percentValue: '91%',
                state: NutrientAlarmState.estimateOver,
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final percent = find.textContaining('91%');
      expect(percent, findsOneWidget);
      // 8dp right inset: the percent's right edge stops at 312.
      expect(tester.getTopRight(percent).dx, closeTo(312, 1));
      final amount = tester.widget<Text>(
        find.text('39.5g（实测0.0g+估算39.5g） / 参考上限 43.5g'),
      );
      expect(amount.maxLines, isNull);
      expect(amount.overflow, isNot(TextOverflow.ellipsis));
    });

    testWidgets('large text scale: no overflow, percent inside', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: const SizedBox(
                width: 320,
                child: NutrientAmountLine(
                  amountText: '2379 kcal（实测1200+估算1179） / 2000 kcal',
                  percentLabel: '占上限',
                  percentValue: '119%',
                  state: NutrientAlarmState.alarm,
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getTopRight(find.textContaining('119%')).dx,
        lessThanOrEqualTo(312),
      );
    });
  });

  group('BUILD-12 C pollutant names + CJK font fallback', () {
    test('weekly pollutant names complete, no replacement chars', () {
      const expected = {
        'methylmercury': '甲基汞',
        'cadmium': '镉',
        'inorganicArsenic': '无机砷',
        'lead': '铅',
        'acrylamide': '丙烯酰胺',
        'polycyclicAromaticHydrocarbons': '多环芳烃',
        'nitrite': '亚硝酸盐',
        'sulfite': '亚硫酸盐',
      };
      for (final e in expected.entries) {
        expect(budgetNutrientNamesZh[e.key], e.value, reason: e.key);
        expect(e.value.contains('\uFFFD'), isFalse, reason: e.key);
      }
    });

    test('every text style carries the CJK fallback chain', () {
      final theme = appTextTheme(AppPalette.light);
      final styles = [
        theme.displayLarge,
        theme.headlineMedium,
        theme.titleMedium,
        theme.bodyMedium,
        theme.bodySmall,
        theme.labelSmall,
      ];
      for (final s in styles) {
        expect(s!.fontFamily, 'Nunito');
        expect(s.fontFamilyFallback, appFontFamilyFallback);
        expect(s.fontFamilyFallback, contains('PingFang SC'));
        expect(s.fontFamilyFallback, contains('Noto Sans CJK SC'));
      }
    });
  });

  group('BUILD-12 C language branches', () {
    test('budget tab label: 简/繁/es/en', () {
      expect(budgetTabLabel(const Locale('zh')), '守线');
      expect(budgetTabLabel(const Locale('zh', 'CN')), '守线');
      expect(
        budgetTabLabel(
          const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
        ),
        '守線',
      );
      expect(budgetTabLabel(const Locale('zh', 'TW')), '守線');
      expect(budgetTabLabel(const Locale('zh', 'HK')), '守線');
      expect(budgetTabLabel(const Locale('es')), 'Límites');
      expect(budgetTabLabel(const Locale('en')), 'Limits');
      expect(budgetTabLabel(const Locale('de')), 'Limits');
    });

    test('panel title: en Intake · 7 Priority Tiers, es, zh', () {
      expect(budgetPanelTitle(const Locale('en')), 'Intake · 7 Priority Tiers');
      expect(
        budgetPanelTitle(const Locale('es')),
        'Ingesta · 7 niveles de prioridad',
      );
      expect(budgetPanelTitle(const Locale('zh')), '累计摄入 · 七级把关');
    });

    test('appTitle NutriTier and no old product name in es/zh/en', () async {
      for (final code in [
        'en',
        'es',
        'zh',
        'de',
        'tr',
        'cs',
        'it',
        'uk',
        'pl',
        'sk',
        'hu',
        'ru',
      ]) {
        final s = await S.delegate.load(Locale(code));
        expect(s.appTitle, 'NutriTier', reason: code);
        expect(
          s.appDescription.contains('OpenNutriTracker'),
          isFalse,
          reason: code,
        );
        expect(s.notificationsDailyReminderTitle, 'NutriTier', reason: code);
      }
      final es = await S.delegate.load(const Locale('es'));
      expect(es.settingsSupportLabel, 'Apoyar NutriTier');
      expect(
        es.settingsSupportSubtitle,
        'Propina, traducir, programar, valorar',
      );
      expect(es.supportRateSubtitle, contains('NutriTier'));
      final zh = await S.delegate.load(const Locale('zh'));
      expect(zh.settingsSupportLabel, '支持 NutriTier');
      expect(zh.settingsSupportSubtitle, '打赏、翻译、写代码、评分');
    });
  });
}
