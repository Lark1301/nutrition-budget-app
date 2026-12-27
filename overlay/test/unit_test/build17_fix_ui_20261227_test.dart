import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/presentation/widgets/undo_snackbar.dart';
import 'package:opennutritracker/core/styles/accent_colors.dart';
import 'package:opennutritracker/core/utils/demo/demo_content.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/daily_kcal_overview.dart';
import 'package:opennutritracker/features/settings/domain/nutrient_goal_rules.dart';
import 'package:opennutritracker/features/trends/presentation/trends_calc.dart';

/// BUILD-17 fix batch, UI/interaction half (Orion 12 items +
/// Astra D-11/D-12/E-9/G-3/G-5/H-1 + audit item 5). The engine /
/// panel half is covered by build17fix_20261227_test.dart.
void main() {
  group('default-goal conflict: settings read the effective rule', () {
    test('3301 kcal plan -> saturated 36.7 g, free sugars 82.5 g', () {
      expect(projectSaturatedFatRefG(3301), closeTo(36.7, 0.05));
      expect(projectFreeSugarsRefG(3301), closeTo(82.5, 0.05));
      expect(projectReferenceFor('sodium', 3301), 2000);
      expect(projectReferenceFor('saturatedFat', 3301), closeTo(36.7, 0.05));
      expect(projectReferenceFor('sugars', 3301), closeTo(82.5, 0.05));
    });

    test('no plan falls back to labelled 2000 kcal reference', () {
      expect(hasRealPlan(null), isFalse);
      expect(hasRealPlan(0), isFalse);
      expect(projectSaturatedFatRefG(null), closeTo(22.2, 0.05));
      expect(projectFreeSugarsRefG(null), 50);
      final text = goalRowRuleText(const Locale('zh'), 'saturatedFat', null)!;
      expect(text, contains('2000 kcal 参考'));
    });

    test('rule wording: strict vs at-most, sugar definition spelled out', () {
      final sodium = goalRowRuleText(const Locale('zh'), 'sodium', 3301)!;
      expect(sodium, contains('严格小于 2000'));
      final sat = goalRowRuleText(const Locale('zh'), 'saturatedFat', 3301)!;
      expect(sat, contains('≤'));
      expect(sat, contains('36.7'));
      final sugars = goalRowRuleText(const Locale('zh'), 'sugars', 3301)!;
      expect(sugars, contains('严格小于'));
      expect(sugars, contains('82.5'));
      expect(sugars, contains('添加糖及蜂蜜、糖浆、果汁中的糖'));
      expect(sugars, contains('不含完整水果和奶中的天然糖'));
      final sugarsEn = goalRowRuleText(const Locale('en'), 'sugars', 3301)!;
      expect(sugarsEn, contains('not the natural sugars in whole fruit'));
    });

    test('personal vs project-reference status is labelled', () {
      expect(
        goalRowStatusText(const Locale('zh'), isPersonal: true),
        contains('个人目标'),
      );
      expect(
        goalRowStatusText(const Locale('zh'), isPersonal: false),
        contains('项目参考 · 未自定义'),
      );
      expect(
        goalRowStatusText(const Locale('en'), isPersonal: false),
        contains('not customised'),
      );
    });

    test('editing one row never overwrites the others', () {
      final stored = <String, double?>{
        'sodium': 1800,
        'saturatedFat': null,
        'sugars': 60,
      };
      final merged = mergeGoalEdits(stored, {'saturatedFat': 30});
      expect(merged['sodium'], 1800);
      expect(merged['saturatedFat'], 30);
      expect(merged['sugars'], 60);
      // Explicit null = clear back to project reference (reset).
      final cleared = mergeGoalEdits(merged, {
        'sodium': null,
        'saturatedFat': null,
        'sugars': null,
      });
      expect(cleared.values.every((v) => v == null), isTrue);
      // No edits = stored snapshot unchanged (cancel path).
      expect(mergeGoalEdits(stored, const {}), stored);
    });
  });

  group('ui_text four-language picker + target day', () {
    test('unknown locale gets English, never Chinese', () {
      expect(
        uiText(const Locale('de'), zh: '撤销', es: 'Deshacer', en: 'Undo'),
        'Undo',
      );
      expect(
        uiText(
          const Locale('zh', 'TW'),
          zh: '撤销',
          hant: '撤銷',
          es: 'x',
          en: 'y',
        ),
        '撤銷',
      );
    });

    test('target day label names today / backfill date', () {
      final now = DateTime(2026, 12, 27);
      expect(
        uiTargetDayLabel(const Locale('zh'), day: now, now: now),
        '今日（12月27日）',
      );
      expect(
        uiTargetDayLabel(
          const Locale('zh'),
          day: DateTime(2026, 12, 7),
          now: now,
        ),
        '补记12月7日',
      );
      expect(
        uiTargetDayLabel(
          const Locale('en'),
          day: DateTime(2026, 12, 7),
          now: now,
        ),
        'backfill 7/12',
      );
    });
  });

  group('undo bar: localised label, failure is visible + retryable', () {
    test('label per locale', () {
      expect(undoActionLabel(const Locale('zh')), '撤销');
      expect(undoActionLabel(const Locale('en')), 'Undo');
      expect(undoActionLabel(const Locale('es')), 'Deshacer');
    });

    testWidgets('a throwing undo shows the failure bar and can retry', (
      tester,
    ) async {
      var attempts = 0;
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
        message: 'Deleted X',
        undoneMessage: 'Restored X',
        onUndo: () async {
          attempts++;
          if (attempts == 1) throw StateError('boom');
        },
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Undo'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
      // Failure is stated, not silently dismissed, action offered again.
      expect(find.textContaining('Undo failed'), findsOneWidget);
      expect(find.text('Restored X'), findsNothing);
      // Let the replacement bar finish entering (it ignores
      // pointers mid-animation).
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.tap(find.text('Undo'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
      expect(attempts, 2);
      expect(find.text('Restored X'), findsOneWidget);
    });
  });

  group('streak: unfinished today does not zero a live run', () {
    test('today not on track -> current counts to yesterday', () {
      final today = DateTime(2026, 12, 27);
      final onTrack = {
        DateTime(2026, 12, 24),
        DateTime(2026, 12, 25),
        DateTime(2026, 12, 26),
      };
      final stats = streakStats(onTrack, DateTime(2026, 12, 21), today);
      expect(stats.current, 3);
      expect(stats.longest, 3);
    });

    test('missing yesterday still breaks the run', () {
      final today = DateTime(2026, 12, 27);
      final onTrack = {DateTime(2026, 12, 24), DateTime(2026, 12, 25)};
      final stats = streakStats(onTrack, DateTime(2026, 12, 21), today);
      expect(stats.current, 0);
      expect(stats.longest, 2);
    });
  });

  group('UL warning whole-day wording (Astra D-12)', () {
    UlWarning warning(UlWarningState state) => UlWarning(
      nutrientId: 'saturatedFat',
      state: state,
      candidateEstimated: false,
      todayTotal: 36.2,
      upperDaily: 36.7,
      candidateAmount: 1.5,
    );

    test('crosses states day total vs reference, no fragment', () {
      final text = warning(
        UlWarningState.crosses,
      ).text(const Locale('zh'), isSupplement: false);
      expect(text, contains('加入这份后，全天饱和脂肪约 37.7 g'));
      expect(text, contains('高于当日参考 36.7 g'));
      expect(text, isNot(contains('请注意')));
    });

    test('over / near keep distinct heads with numbers', () {
      expect(
        warning(
          UlWarningState.over,
        ).text(const Locale('zh'), isSupplement: false),
        contains('已过量'),
      );
      expect(
        warning(
          UlWarningState.near,
        ).text(const Locale('zh'), isSupplement: false),
        contains('已接近上限'),
      );
      expect(
        warning(
          UlWarningState.crosses,
        ).text(const Locale('en'), isSupplement: false),
        contains('37.7'),
      );
    });
  });

  group('2974 path: projected figure is the day, meal listed apart', () {
    test('2720 logged + 104 salmon + 150 oats = 2974 day total', () {
      final text = mealDetailTrayBreakdownText(
        locale: const Locale('zh'),
        loggedKcal: 2720,
        trayKcal: 104,
        trayCount: 1,
        currentKcal: 150,
      );
      expect(text, contains('全天已记 2720'));
      expect(text, contains('本餐待加 254'));
      expect(text, contains('加入后全天合计 2974 kcal'));
      expect(text, isNot(contains('整餐后')));
    });
  });

  group('accent label (audit item 5)', () {
    test('every preset has four names; custom colour shows hex', () {
      expect(accentPresetNames.length, accentPresetColors.length);
      for (final names in accentPresetNames) {
        expect(names.$1, isNotEmpty);
        expect(names.$4, isNotEmpty);
      }
      expect(
        accentPresetName(accentPresetColors[1], const Locale('zh')),
        contains('Sky'),
      );
      expect(
        accentPresetName(const Color(0xFF123456), const Locale('en')),
        isNull,
      );
      expect(accentHex(0xFF123456), '#123456');
    });
  });

  group('demo Salmon fibre (Astra H-1)', () {
    test('no invented nutrient defaults in the demo builder', () {
      final source = File(
        'lib/core/utils/demo/demo_content.dart',
      ).readAsStringSync();
      expect(source, isNot(contains('fiber100 ?? 2.0')));
      expect(source, isNot(contains('carbs100 * 0.3')));
      expect(source, isNot(contains('fat100 * 0.35')));
    });

    test('salmon/chicken/olive oil fibre and sugars are explicit 0', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final foods = await buildDemoFoods();
      expect(foods.salmon.nutriments.fiber100, 0);
      expect(foods.salmon.nutriments.sugars100, 0);
      expect(foods.chickenBreast.nutriments.fiber100, 0);
      expect(foods.oliveOil.nutriments.fiber100, 0);
      expect(foods.greekYogurt.nutriments.fiber100, 0);
    });
  });

  group('settings 37 rows (Astra G-3)', () {
    test('37 unique settings-* identifiers in source', () {
      final source = File(
        'lib/features/settings/settings_screen.dart',
      ).readAsStringSync();
      final ids = RegExp(
        r"identifier: '(settings-[^']+)'",
      ).allMatches(source).map((m) => m.group(1)!).toList();
      expect(ids.length, 37);
      expect(ids.toSet().length, 37);
    });
  });

  group('source scans: scanner placeholder, duplicate day, chip base', () {
    String read(String path) => File(path).readAsStringSync();

    test('scanner never renders a blank box while starting', () {
      final source = read('lib/features/scanner/scanner_screen.dart');
      expect(source, contains('placeholderBuilder'));
      expect(source, contains('Opening camera'));
    });

    test('duplicate dialog names the selected day and meal', () {
      final source = read(
        'lib/features/meal_detail/presentation/widgets/'
        'meal_detail_bottom_sheet.dart',
      );
      expect(source, contains('已有这项食物，仍要添加吗'));
      expect(source, isNot(contains('今天已添加到此餐次')));
    });

    test('macro chip % base is stated', () {
      final source = read(
        'lib/features/meal_detail/presentation/widgets/meal_energy_ring.dart',
      );
      expect(source, contains('占宏量供能比'));
      expect(source, contains('share of macro energy'));
    });

    test('intake card menu Delete/Edit localised', () {
      final source = read('lib/core/presentation/widgets/intake_card.dart');
      expect(source, contains('Delete'));
      expect(source, contains('Edit food'));
    });
  });
}
