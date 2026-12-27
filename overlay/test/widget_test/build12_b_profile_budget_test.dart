import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/user_bmi_entity.dart';
import 'package:opennutritracker/features/budget_levels/budget_levels_page.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/budget_level_panel.dart';
import 'package:opennutritracker/features/profile/profile_colors.dart';

double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  group('profile colours finalised table (build12)', () {
    test('BMI value text >= 4.5:1 on its circle fill, both modes', () {
      for (final dark in [false, true]) {
        for (final status in UserNutritionalStatus.values) {
          final band = bmiBandColors(status, dark);
          expect(
            contrast(band.value, band.fill),
            greaterThanOrEqualTo(4.5),
            reason: '$status dark=$dark',
          );
          // Border is a graphic: >= 3:1 against fill and canvas.
          expect(contrast(band.border, band.fill), greaterThanOrEqualTo(3));
          expect(
            contrast(band.border, ProfileColors.canvas(dark)),
            greaterThanOrEqualTo(3),
          );
        }
      }
    });

    test('row icons >= 3:1 on chip background, both modes', () {
      for (final dark in [false, true]) {
        final tints = [
          ProfileRowTints.activity(dark),
          ProfileRowTints.goal(dark),
          ProfileRowTints.weeklyRate(dark),
          ProfileRowTints.weight(dark),
          ProfileRowTints.targetWeight(dark),
          ProfileRowTints.neutral(dark),
        ];
        for (final tint in tints) {
          expect(contrast(tint.icon, tint.background), greaterThanOrEqualTo(3));
        }
      }
    });

    test('text, nav and add-button pairs meet their floors', () {
      for (final dark in [false, true]) {
        expect(
          contrast(ProfileColors.title(dark), ProfileColors.card(dark)),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(ProfileColors.subtitle(dark), ProfileColors.card(dark)),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(ProfileColors.navSelected(dark), ProfileColors.card(dark)),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(
            ProfileColors.addSymbol(dark),
            ProfileColors.addBackground(dark),
          ),
          greaterThanOrEqualTo(3),
        );
      }
      // Exact table hexes for the Sky add button.
      expect(ProfileColors.addBackground(false), const Color(0xFF1573E0));
      expect(ProfileColors.addSymbol(false), const Color(0xFFFFFFFF));
      expect(ProfileColors.addBackground(true), const Color(0xFF5AA5F5));
      expect(ProfileColors.addSymbol(true), const Color(0xFF0B1D33));
    });
  });

  testWidgets('budget how-to guide: collapsed by default, expands', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('zh'),
        supportedLocales: [Locale('zh'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(body: SingleChildScrollView(child: BudgetHowToGuide())),
      ),
    );
    expect(find.textContaining('怎么用这张表'), findsOneWidget);
    expect(find.textContaining('逐级否决'), findsNothing);
    await tester.tap(find.textContaining('怎么用这张表'));
    await tester.pumpAndSettle();
    expect(find.textContaining('逐级否决'), findsOneWidget);
    expect(find.textContaining('第1级看污染物'), findsOneWidget);
    // Finalised wording (GY 2026-12-27), verbatim.
    expect(find.text('未超线：会让这项摄入明显增加的食物，先避开。'), findsOneWidget);
    expect(find.text('已超线：本日／本周内，含这项的食物都避开。'), findsOneWidget);
    expect(find.text('边界：缺数据标「含量未知」，不给全绿承诺；未超但近线、一份就会超的也避开。'), findsOneWidget);
    expect(find.textContaining('最后才补能量缺口'), findsOneWidget);
  });

  testWidgets('每日/每周 capsule: selected content clears centre divider', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        supportedLocales: const [Locale('zh'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
          body: SingleChildScrollView(
            child: BudgetLevelPanel(
              intakes: const [],
              selectedDay: DateTime(2026, 12, 26),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    double gap() {
      final daily = tester.getRect(find.text('每日'));
      final weekly = tester.getRect(find.text('每周'));
      return weekly.left - daily.right;
    }

    // 每日 selected: check + 每日 must not hug the centre divider.
    final dailySelectedGap = gap();
    expect(dailySelectedGap, greaterThanOrEqualTo(24));

    await tester.tap(find.text('每周'));
    await tester.pump();
    // 每周 selected: same clearance floor on the other side. (The two
    // gaps differ by the check icon's width — it sits inside the
    // selected segment — so symmetry is the shared floor, not equal
    // gaps.)
    final weeklySelectedGap = gap();
    expect(weeklySelectedGap, greaterThanOrEqualTo(24));
    expect(dailySelectedGap, greaterThanOrEqualTo(24));
  });
}
