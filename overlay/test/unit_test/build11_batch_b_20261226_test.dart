import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/presentation/main_tab_request.dart';
import 'package:opennutritracker/core/presentation/widgets/undo_snackbar.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/features/budget_levels/budget_day_sync.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/day_swipe_logic.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/panel_compute_cache.dart';
import 'package:opennutritracker/generated/l10n_en.dart';
import 'package:opennutritracker/generated/l10n_zh.dart';

/// BUILD 20261226-11 batch B locks: undo-bar timing/placement,
/// day-flip swipe thresholds, budget-page date sync precedence,
/// BUILD stamp consistency, app title, add-flow tab request.
void main() {
  group('undo snackbar', () {
    test('duration inside 4-6s and margin clears the 78dp bottom bar', () {
      expect(undoSnackBarDuration.inSeconds, inInclusiveRange(4, 6));
      final bar = buildUndoSnackBar(message: '已删除 x', onUndo: () {});
      expect(bar.duration, undoSnackBarDuration);
      expect(bar.behavior, SnackBarBehavior.floating);
      expect((bar.margin! as EdgeInsets).bottom, greaterThan(78 + 28));
    });

    testWidgets('auto-dismisses after its duration', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showUndoSnackBar(
                  ScaffoldMessenger.of(context),
                  message: '已删除 条目',
                  onUndo: () {},
                ),
                child: const Text('go'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('已删除 条目'), findsOneWidget);
      expect(find.text('撤销'), findsOneWidget);
      // Still up just before the deadline, gone after it (+exit anim).
      await tester.pump(undoSnackBarDuration - const Duration(seconds: 1));
      expect(find.text('已删除 条目'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('已删除 条目'), findsNothing);
    });
  });

  group('day swipe logic', () {
    int flip({
      double dx = -100,
      double dy = 0,
      double v = -800,
      bool entry = false,
      bool dragging = false,
    }) => daySwipeDelta(
      dx: dx,
      dy: dy,
      velocityX: v,
      startedOnEntry: entry,
      draggingIntake: dragging,
    );

    test('clear horizontal swipe flips, direction by displacement', () {
      expect(flip(), 1);
      expect(flip(dx: 100, v: 800), -1);
      expect(flip(v: 0), 1, reason: 'slow deliberate drag still flips');
    });

    test('fast short flick on/near entries no longer flips', () {
      expect(flip(dx: -30, v: -3000), 0, reason: 'below displacement');
      expect(flip(entry: true), 0, reason: 'started on an entry row');
      expect(flip(dragging: true), 0, reason: 'entry drag in progress');
    });

    test('vertical-dominant or fling-back cancels', () {
      expect(flip(dx: -80, dy: 60), 0);
      expect(flip(dx: -100, v: 900), 0, reason: 'velocity opposes dx');
    });
  });

  group('budget page date sync', () {
    test('follows diary selected day over today', () {
      expect(
        resolveBudgetPageDay(
          diarySelectedDay: DateTime(2026, 12, 25, 15),
          today: DateTime(2026, 12, 26),
        ),
        DateTime(2026, 12, 25),
      );
    });

    test('falls back to logical today before diary loads', () {
      expect(
        resolveBudgetPageDay(
          diarySelectedDay: null,
          today: DateTime(2026, 12, 26, 2),
        ),
        DateTime(2026, 12, 26),
      );
    });

    test('panel cache key contains the anchor date', () {
      String key(DateTime d) => panelComputeKey(
        panel: 'budgetLevelPanel',
        weekly: false,
        anchor: d,
        records: (1, 2),
      );
      expect(key(DateTime(2026, 12, 25)), contains('2026-12-25'));
      expect(key(DateTime(2026, 12, 25)), isNot(key(DateTime(2026, 12, 26))));
    });
  });

  test('BUILD stamp consistent across app const, panel tag, web index', () {
    expect(AppConst.buildTag, '20261226-11');
    expect(panelComputeBuildTag, AppConst.buildTag);
    final index = File('web/index.html').readAsStringSync();
    expect(index, contains("var BUILD = '${AppConst.buildTag}'"));
  });

  test('app title is NutriTier in en/zh', () {
    expect(SEn().appTitle, 'NutriTier');
    expect(SZh().appTitle, 'NutriTier');
  });

  test('add-flow tab request targets the diary tab', () {
    MainTabRequest.request.value = null;
    MainTabRequest.requestDiaryTab();
    expect(MainTabRequest.request.value, MainTabRequest.diaryTabIndex);
    MainTabRequest.request.value = null;
  });
}
