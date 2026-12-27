import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/presentation/widgets/undo_snackbar.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_glass_bar.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/settings_colors.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/settings_rows.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  group('BUILD-17 P1 settings full-page tints + current values', () {
    test('every row tint clears 3:1 in light and dark', () {
      expect(SettingsRowTints.all.length, 37);
      for (final entry in SettingsRowTints.all.entries) {
        for (final dark in [false, true]) {
          final tint = entry.value(dark);
          expect(
            _contrast(tint.icon, tint.background),
            greaterThanOrEqualTo(3.0),
            reason: '${entry.key} dark=$dark',
          );
        }
      }
    });

    test('source scan: every settings tile has a tint and a '
        'subtitle/current value', () {
      final source = File(
        'lib/features/settings/settings_screen.dart',
      ).readAsStringSync();
      final children = source.substring(
        source.indexOf('final children = <Widget>['),
        source.indexOf('AppBannerVersion'),
      );
      final tileStarts = RegExp(
        r'^\s+(SettingsTile|_SettingsSwitchTile)\($',
        multiLine: true,
      ).allMatches(children).toList();
      expect(tileStarts.length, SettingsRowTints.all.length);
      for (var i = 0; i < tileStarts.length; i++) {
        final end = i + 1 < tileStarts.length
            ? tileStarts[i + 1].start
            : children.length;
        final tile = children.substring(tileStarts[i].start, end);
        expect(tile, contains('tint: SettingsRowTints.'), reason: 'tile $i');
        expect(
          tile.contains('subtitle:') || tile.contains('value:'),
          isTrue,
          reason: 'tile $i has no current-value presentation',
        );
      }
      // The Appearance row that started audit item 10.
      expect(children, contains('switch (state.appTheme)'));
    });

    testWidgets('SettingsTile renders tint chip colours', (tester) async {
      final tint = SettingsRowTints.theme(true);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SettingsTile(
              palette: AppPalette.dark,
              icon: Icons.brightness_medium_rounded,
              tint: tint,
              title: '外观',
              subtitle: '深色',
              onTap: () {},
            ),
          ),
        ),
      );
      final chip = tester.widget<SettingsIconChip>(
        find.byType(SettingsIconChip),
      );
      expect(chip.color, tint.icon);
      expect(chip.backgroundColor, tint.background);
      expect(find.text('深色'), findsOneWidget);
    });
  });

  group('BUILD-17 P1 undo unified 5s', () {
    test('duration is 5s and bar does not persist', () {
      expect(undoSnackBarDuration, const Duration(seconds: 5));
      final bar = buildUndoSnackBar(message: '已添加', onUndo: () {});
      expect(bar.duration, const Duration(seconds: 5));
      expect(bar.persist, isFalse);
      expect(bar.action, isNotNull);
    });

    testWidgets('showUndoableSnackBar: undo runs once, then confirms', (
      tester,
    ) async {
      var undos = 0;
      late ScaffoldMessengerState messenger;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                messenger = ScaffoldMessenger.of(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      showUndoableSnackBar(
        messenger,
        message: '已添加 1 条',
        undoneMessage: '已撤销添加 1 条',
        onUndo: () async => undos++,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('已添加 1 条'), findsOneWidget);
      // 17批修复: the undo label follows the UI locale; this
      // MaterialApp has no zh locale, so it reads Undo, not 撤销.
      expect(find.text('Undo'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(undos, 1);
      expect(find.text('已撤销添加 1 条'), findsOneWidget);
    });

    testWidgets('undo bar auto-dismisses after 5s', (tester) async {
      late ScaffoldMessengerState messenger;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                messenger = ScaffoldMessenger.of(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      showUndoableSnackBar(
        messenger,
        message: '已移动',
        undoneMessage: '已撤销移动',
        onUndo: () async {},
      );
      await tester.pump();
      expect(find.text('已移动'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('已移动'), findsNothing);
    });

    test('source scan: add/copy/move paths use the undo bar, no plain '
        'added/copy snackbars remain', () {
      const files = [
        'lib/features/add_meal/presentation/add_meal_screen.dart',
        'lib/features/add_meal/presentation/screens/bulk_add_screen.dart',
        'lib/features/meal_detail/presentation/widgets/meal_detail_bottom_sheet.dart',
        'lib/features/add_meal/presentation/widgets/quick_add_bottom_sheet.dart',
        'lib/features/insights/insights_screen.dart',
        'lib/features/diary/presentation/widgets/day_info_widget.dart',
        'lib/features/diary/diary_page.dart',
        'lib/features/home/presentation/widgets/intake_vertical_list.dart',
      ];
      for (final path in files) {
        final source = File(path).readAsStringSync();
        expect(source, contains('showUndoableSnackBar'), reason: path);
        expect(
          source,
          isNot(contains('SnackBar(content: Text(S.of(context).infoAdded')),
          reason: path,
        );
        expect(
          source,
          isNot(contains('SnackBar(content: Text(S.of(context).logTrayAdded')),
          reason: path,
        );
      }
    });
  });

  group('BUILD-17 P1 estimate hatch never fills the track', () {
    test('estimate-only at/over bound stops short of full width', () {
      for (final estimate in [1.0, 1.5, 3.0]) {
        final seg = glassBarSegmentWidths(
          measuredFraction: 0,
          estimateFraction: estimate,
          width: 200,
        );
        expect(seg.measured, 0);
        expect(seg.estimate, lessThan(200));
        expect(seg.estimate, lessThanOrEqualTo(200 - 10));
      }
    });

    test('estimate proportion below the cap is unchanged', () {
      final seg = glassBarSegmentWidths(
        measuredFraction: 0.2,
        estimateFraction: 0.3,
        width: 200,
      );
      expect(seg.measured, closeTo(40, 0.001));
      expect(seg.estimate, closeTo(60, 0.001));
    });

    test('measured may fill; hatch adds nothing past full measured', () {
      final seg = glassBarSegmentWidths(
        measuredFraction: 1.2,
        estimateFraction: 0.5,
        width: 200,
      );
      expect(seg.measured, 200);
      expect(seg.estimate, 0);
    });

    test('measured + estimate reaching bound keeps track visible', () {
      final seg = glassBarSegmentWidths(
        measuredFraction: 0.6,
        estimateFraction: 0.6,
        width: 200,
      );
      expect(seg.measured + seg.estimate, lessThan(200));
    });

    testWidgets('bar renders hatch segment narrower than the track', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              child: NutrientGlassBar(
                nutrientId: 'sodium',
                measuredFraction: 0,
                estimateFraction: 2,
              ),
            ),
          ),
        ),
      );
      final paint = tester.widget<CustomPaint>(
        find.descendant(
          of: find.byType(NutrientGlassBar),
          matching: find.byType(CustomPaint),
        ),
      );
      expect(paint.size.width, lessThan(200));
      expect(paint.size.width, greaterThan(150));
    });
  });
}
