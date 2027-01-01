import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/budget_level_panel.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/daily_nutrient_panel.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';

void main() {
  testWidgets('budget panel renders daily levels with framework labels', (
    tester,
  ) async {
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
    await tester.pump();
    expect(find.text('累计摄入 · 七级把关'), findsOneWidget);
    expect(find.textContaining('钠（各来源合计）'), findsOneWidget);
    // Row details default collapsed (GY 2026-12-22): expand first rows.
    for (final tile
        in find
            .byIcon(Icons.info_outline_rounded)
            .evaluate()
            .take(12)
            .toList()) {
      await tester.ensureVisible(find.byWidget(tile.widget));
      await tester.tap(find.byWidget(tile.widget), warnIfMissed: false);
      await tester.pump();
    }
    // fix26.68: normal judgement chips removed (fraction+percent
    // + tail/number colour carry it); strict-bound chip remains.
    expect(find.textContaining('严格界'), findsWidgets);
    expect(find.textContaining('150%'), findsWidgets);
    expect(find.textContaining('纯上限，到线即止，不用凑足'), findsWidgets);
    // Full-day basis: saturated-fat reference cap and total-fat range
    // are distinct labels at 2000 kcal reference, not shrunk by the
    // 400 kcal recorded so far; sodium shows salt conversion, energy
    // shows kcal/kJ.
    expect(find.textContaining('参考上限 22.2g'), findsOneWidget);
    expect(find.textContaining('区间 44.4g–77.8g'), findsOneWidget);
    expect(find.textContaining('≈盐'), findsWidgets);
    expect(find.textContaining('kcal'), findsWidgets);
    expect(find.textContaining('kJ'), findsWidgets);
    expect(find.textContaining('卡路里'), findsNothing);
    expect(find.textContaining('千卡'), findsNothing);
    // Weekly toggle switches to the weekly table.
    await tester.scrollUntilVisible(find.text('每周'), -200);
    await tester.tap(find.text('每周'));
    await tester.pump();
    await tester.scrollUntilVisible(find.text('计算说明'), -200);
    await tester.tap(
      find.ancestor(
        of: find.text('计算说明'),
        matching: find.byType(ExpansionTile),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('滚动7天：日界限项按有效日均'), findsOneWidget);
  });

  testWidgets('budget panel renders on an empty day', (tester) async {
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
              intakes: const [],
              selectedDay: DateTime(2026, 12, 20),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('累计摄入 · 七级把关'), findsOneWidget);
    // 17fix: empty day hides quota/percent, says 暂无法评估
    // (bounds basis stays in 计算说明 below).
    expect(find.textContaining('当日无记录，暂无法评估'), findsWidgets);
    expect(find.textContaining('参考上限 22.2g'), findsNothing);
    // GY 2026-12-26 (audit-20261226-6 §八): TDEE-conversion wording
    // deleted above the bars (collapsed 明细说明/计算说明 not shown).
    expect(find.textContaining('kcal换算'), findsNothing);
    expect(find.textContaining('TDEE'), findsNothing);
    // 明细说明/计算说明保留: expanding 计算说明 still shows the
    // full conversion basis, fallback labelled as fallback.
    await tester.ensureVisible(find.text('计算说明'));
    await tester.tap(find.text('计算说明'));
    await tester.pumpAndSettle();
    expect(find.textContaining('按全天参考2000 kcal换算'), findsOneWidget);
    expect(find.textContaining('回退值，非个人目标'), findsOneWidget);
  });

  testWidgets('milk+water: drinking volume vs total water distinguished', (
    tester,
  ) async {
    IntakeEntity liquid(String id, String name, double ml) => IntakeEntity(
      id: id,
      unit: 'ml',
      amount: ml,
      type: IntakeTypeEntity.breakfast,
      dateTime: DateTime(2026, 12, 20, 8),
      meal: MealEntity(
        code: id,
        name: name,
        url: null,
        mealQuantity: null,
        mealUnit: 'ml',
        servingQuantity: null,
        servingUnit: null,
        servingSize: null,
        source: MealSourceEntity.off,
        nutriments: const MealNutrimentsEntity(
          energyKcal100: 60,
          carbohydrates100: 5,
          fat100: 3,
          proteins100: 3,
          sugars100: 5,
          saturatedFat100: 2,
          fiber100: 0,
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
              intakes: [liquid('m', '牛奶', 500), liquid('w', '水', 350)],
              selectedDay: DateTime(2026, 12, 20),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    for (final tile
        in find
            .byIcon(Icons.info_outline_rounded)
            .evaluate()
            .take(40)
            .toList()) {
      await tester.ensureVisible(find.byWidget(tile.widget));
      await tester.tap(find.byWidget(tile.widget), warnIfMissed: false);
      await tester.pump();
    }
    await tester.ensureVisible(find.text('计算说明'));
    await tester.tap(find.text('计算说明'));
    await tester.pumpAndSettle();
    // 500x0.87+350 = 785ml total water; drinking volume 850ml.
    expect(find.textContaining('饮水/液体量 0.85L'), findsOneWidget);
    expect(find.textContaining('计入总水 0.79L'), findsOneWidget);
    expect(find.textContaining('牛奶87%'), findsWidgets);
    // No profile in widget test: 2000 kcal fallback is labelled.
    expect(find.textContaining('资料缺失回退'), findsWidgets);
    expect(find.textContaining('回退值，非个人目标'), findsOneWidget);
  });

  testWidgets('D2/D3 split, K2 no-reference row, large-text switch', (
    tester,
  ) async {
    final intake = IntakeEntity(
      id: '2',
      unit: 'g',
      amount: 100,
      type: IntakeTypeEntity.supplement,
      dateTime: DateTime(2026, 12, 20, 8),
      meal: MealEntity(
        code: 'y',
        name: 'D3+K2',
        url: null,
        mealQuantity: null,
        mealUnit: 'g',
        servingQuantity: null,
        servingUnit: null,
        servingSize: null,
        source: MealSourceEntity.off,
        nutriments: const MealNutrimentsEntity(
          energyKcal100: 0,
          carbohydrates100: 0,
          fat100: 0,
          proteins100: 0,
          sugars100: 0,
          saturatedFat100: 0,
          fiber100: 0,
          extraNutrients100: {
            'vitaminD2': 20,
            'vitaminD3': 50,
            'vitaminK2': 100,
          },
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
              selectedDay: DateTime(2026, 12, 20),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.textContaining('EFSA等值合计 70.0µg'), findsOneWidget);
    expect(find.textContaining('效力估算 61.0µg'), findsOneWidget);
    expect(find.textContaining('不影响判定'), findsOneWidget);
    expect(find.textContaining('维生素K2 100.0µg · 无官方参考值'), findsOneWidget);
    expect(find.byTooltip('大字（仅放大本面板）'), findsOneWidget); // fix26.73 Aa+tooltip
    expect(find.byType(Switch), findsOneWidget);
  });

  // GY 2026-12-26 21:40 (BUILD 20261226-11): daily table shows
  // the 1级 placeholder row and all 1-7 headings; macro colours
  // are the five-colour set finalised 21:52, panel identity
  // colours for the five macros read the same definition.
  testWidgets('daily panel shows 1-7 headings incl 1级 placeholder', (
    tester,
  ) async {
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
              intakes: const [],
              selectedDay: DateTime(2026, 12, 26),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    for (var level = 1; level <= 7; level++) {
      expect(
        find.textContaining('$level级 ·'),
        findsOneWidget,
        reason: 'level $level heading',
      );
    }
    expect(find.text('1级 · 无上限但伴污染物'), findsOneWidget);
    expect(find.textContaining('污染物按周表累计'), findsOneWidget);
    expect(find.textContaining('7级 · 补剂，无上限，不易超'), findsOneWidget);
  });

  test('macro colours are the GY five-colour set, identity same source', () {
    const five = <String, Color>{
      'protein': Color(0xFF1F8FCE),
      'carbohydrates': Color(0xFFAA6B14),
      'fat': Color(0xFFF24157),
      'alcohol': Color(0xFFA648F1),
      'fibre': Color(0xFF3F8B5A),
    };
    for (final b in Brightness.values) {
      // One hex per nutrient, same on light and dark.
      expect(MacroColors.protein(b), five['protein']);
      expect(MacroColors.carbs(b), five['carbohydrates']);
      expect(MacroColors.fat(b), five['fat']);
      expect(MacroColors.alcohol(b), five['alcohol']);
      expect(MacroColors.fibre(b), five['fibre']);
      // Panel identity fills for the five macros are the same
      // definition, not a pastel copy.
      for (final e in five.entries) {
        expect(nutrientIdentityColor(e.key, b), e.value, reason: e.key);
      }
    }
    // Non-macro identity family unchanged.
    expect(
      nutrientIdentityColor('sodium', Brightness.light),
      const Color(0xFF2F7FB8),
    );
    expect(
      nutrientIdentityColor('addedSugars', Brightness.light),
      const Color(0xFFA67C00),
    );
    expect(
      nutrientIdentityColor('saturatedFat', Brightness.light),
      const Color(0xFFB84A6E),
    );
    // Dual-track contrast: each of the five keeps >= 3:1 against
    // both the light track #E9EDEA and the dark track #2A3138.
    double contrast(Color a, Color b) {
      final la = a.computeLuminance();
      final lb = b.computeLuminance();
      return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
    }

    const lightTrack = Color(0xFFE9EDEA);
    const darkTrack = Color(0xFF2A3138);
    for (final e in five.entries) {
      expect(
        contrast(e.value, lightTrack),
        greaterThanOrEqualTo(3),
        reason: '${e.key} vs light track',
      );
      expect(
        contrast(e.value, darkTrack),
        greaterThanOrEqualTo(3),
        reason: '${e.key} vs dark track',
      );
    }
  });

  test('daily panel default-visible set is the GY six', () {
    // 钠/添加糖/饱和脂肪/总能量/蛋白质/膳食纤维 — carbohydrates
    // and total fat are NOT defaults (they sit behind 显示更多
    // unless alarm-promoted or user-enabled).
    expect(dailyPanelDefaultVisibleIds, [
      'sodium',
      'addedSugars',
      'saturatedFat',
      'energy',
      'protein',
      'fibre',
    ]);
  });

  // GY 2026-12-26 bug: estimate-only 添加糖 showed measured 0.0g
  // beside a combined 79%. Amount and percent must share the
  // combined source, with the split spelled out. The source
  // label is also the contribution entry: tap expands the ranking
  // in place, tap again collapses it.
  testWidgets('estimate-only added sugar: amount matches percent, '
      'source label toggles contribution', (tester) async {
    final intake = IntakeEntity(
      id: 'cola',
      unit: 'g',
      amount: 100,
      type: IntakeTypeEntity.breakfast,
      dateTime: DateTime(2026, 12, 26, 8),
      meal: const MealEntity(
        code: 'cola',
        name: '可乐',
        url: null,
        mealQuantity: null,
        mealUnit: 'g',
        servingQuantity: null,
        servingUnit: null,
        servingSize: null,
        source: MealSourceEntity.off,
        nutriments: MealNutrimentsEntity(
          energyKcal100: 42,
          carbohydrates100: 10.6,
          fat100: 0,
          proteins100: 0,
          // Total sugars only: added sugars are estimated (cola
          // ratio 0.95, so 41.6g total -> 39.5g estimated),
          // measured added sugar stays 0.
          sugars100: 41.6,
          saturatedFat100: 0,
          fiber100: 0,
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
              selectedDay: DateTime(2026, 12, 26),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    // BUILD-17 single caliber + 17-fix: headline is the known
    // free-sugar floor, always numeric (至少0.0g, 1 unknown),
    // estimate listed separately — never summed into the floor.
    expect(find.textContaining('至少 0.0g'), findsWidgets);
    expect(find.textContaining('估算另计'), findsWidgets);
    expect(find.textContaining('39.5g（实测0.0g+估算39.5g）'), findsNothing);
    // Contribution entry: source label + ›, tap area is the name
    // and amount lines; same area collapses again.
    final entry = find.textContaining('游离糖（已知下界）（各来源合计）');
    expect(entry, findsOneWidget);
    await tester.ensureVisible(entry);
    await tester.tap(entry);
    await tester.pump();
    expect(find.textContaining('食物贡献（各来源合计'), findsOneWidget);
    expect(find.textContaining('可乐'), findsWidgets);
    expect(find.textContaining('：39.5g · 100%（估算）'), findsOneWidget);
    final expanded = find.textContaining('游离糖（已知下界）（各来源合计）');
    expect(expanded, findsOneWidget);
    await tester.tap(expanded);
    await tester.pump();
    expect(find.textContaining('食物贡献（各来源合计'), findsNothing);
  });
}
