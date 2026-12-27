import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/presentation/main_tab_request.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/daily_nutrient_panel.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/quick_water_records.dart';
import 'package:opennutritracker/features/settings/domain/nutrient_goal_rules.dart';

/// BUILD-17 P1 C group (2026-12-27): P1-03 fibre 30 vs 25 /
/// calcium 1000 vs 950 unified effective reference, P1-06
/// cross-page caliber (quick water into the diary panel, row-set
/// missing labels), P1-07 soft-reference switch default off with
/// institution labelling (vitamin C / choline / phosphorus not
/// always judged), P1-09 Quick Add returns to the selected
/// day's diary, not today. No BUILD change, no push.

NutrientResult _find(
  List<LevelResult> levels,
  String id, {
  SourceScope? scope,
  bool? soft,
}) {
  for (final level in levels) {
    for (final r in level.nutrients) {
      if (r.nutrientId != id) continue;
      if (scope != null && r.scope != scope) continue;
      if (soft != null && r.softReference != soft) continue;
      return r;
    }
  }
  throw StateError('row not found: $id scope=$scope soft=$soft');
}

void main() {
  final day = DateTime(2026, 12, 25);

  group('P1-03 纤维25/钙950统一生效参考', () {
    test('面板与设置默认同为 EFSA 25g / 950mg, 65+ 钙 1200', () {
      expect(DailyNutrientPanel.defaultFibreRefG, 25);
      expect(DailyNutrientPanel.defaultCalciumRefMg, 950);
      expect(projectFibreRefG, 25);
      expect(projectCalciumRefMg(null), 950);
      expect(projectCalciumRefMg(64), 950);
      expect(projectCalciumRefMg(65), 1200);
      expect(projectReferenceFor('fibre', 2000), 25);
      expect(projectReferenceFor('calcium', 2000), 950);
      expect(projectReferenceFor('calcium', 2000, ageYears: 70), 1200);
    });

    test('规则文案标生效参考与个人目标只作参考 (四语)', () {
      final fibre = goalRowRuleText(const Locale('zh'), 'fibre', 2000)!;
      expect(fibre, contains('EFSA成人AI 25'));
      expect(fibre, contains('30/38'));
      expect(fibre, contains('不双判定'));
      final calcium = goalRowRuleText(const Locale('zh'), 'calcium', 2000)!;
      expect(calcium, contains('EFSA成人PRI 950'));
      expect(calcium, contains('1000'));
      final calcium65 = goalRowRuleText(
        const Locale('zh'),
        'calcium',
        2000,
        ageYears: 70,
      )!;
      expect(calcium65, contains('IOM老年人RDA 1200'));
      expect(
        goalRowRuleText(const Locale('en'), 'fibre', 2000),
        contains('EFSA adult AI 25'),
      );
      expect(
        goalRowRuleText(const Locale('es'), 'calcium', 2000),
        contains('PRI EFSA'),
      );
    });

    test('行界标签: 纤维 EFSA AI 生效参考, 钙区间标下限来源', () {
      final results = BudgetEngine.evaluateDay(
        budgetDefinitionsFor(weekly: false),
        [
          IntakeRecord(date: day, amounts: const {'fibre': 20, 'calcium': 800}),
        ],
        day,
      );
      final fibre = _find(results, 'fibre');
      expect(fibre.lowerBudget, 25);
      expect(budgetBoundLabelZh(fibre), contains('EFSA成人AI，生效参考'));
      expect(budgetBoundLabelZh(fibre), contains('30g/38g'));
      final calcium = _find(results, 'calcium', scope: SourceScope.allSources);
      expect(calcium.lowerBudget, 950);
      expect(budgetBoundLabelZh(calcium), contains('EFSA成人PRI（生效参考）'));
      expect(budgetBoundLabelZh(calcium), contains('1000mg只作参考'));
      expect(calcium.note, contains('生效参考EFSA成人PRI 950'));
    });

    test('65+ 钙下限 1200 且标签改 IOM 老年人 RDA', () {
      final results = BudgetEngine.evaluateDay(
        budgetDefinitionsFor(weekly: false, ageYears: 70),
        [
          IntakeRecord(date: day, amounts: const {'calcium': 800}),
        ],
        day,
      );
      final calcium = _find(results, 'calcium', scope: SourceScope.allSources);
      expect(calcium.lowerBudget, 1200);
      expect(budgetBoundLabelZh(calcium), contains('IOM老年人RDA'));
    });
  });

  group('P1-07 软参考开关默认关, 开启标机构', () {
    List<IntakeRecord> records() => [
      IntakeRecord(
        date: day,
        source: IntakeSource.supplement,
        amounts: const {'vitaminC': 3000, 'choline': 4000},
      ),
    ];

    test('默认关: 维C/胆碱超软参考也不判定 (状态/颜色/文案)', () {
      final results = BudgetEngine.evaluateDay(
        budgetDefinitionsFor(weekly: false),
        records(),
        day,
      );
      for (final id in ['vitaminC', 'choline']) {
        final r = _find(results, id, soft: true);
        expect(r.softReferenceOn, isFalse, reason: id);
        expect(r.status, isNot(BudgetStatus.over), reason: id);
        expect(r.status, isNot(BudgetStatus.warning), reason: id);
        expect(nutrientAlarmState(r), NutrientAlarmState.ok, reason: id);
        expect(budgetStatusLabelZh(r), '软参考（未开启判定）', reason: id);
        expect(
          budgetStatusLabel(const Locale('en'), r),
          contains('judgement off'),
          reason: id,
        );
        // Institution/population/period + switch state on the bound.
        expect(budgetBoundLabelZh(r), contains('IOM 19+岁'), reason: id);
        expect(budgetBoundLabelZh(r), contains('默认关，未开启不判定'), reason: id);
      }
      expect(
        budgetBoundLabelZh(_find(results, 'vitaminC', soft: true)),
        contains('2000mg/日（全来源；本行只计补剂端）'),
      );
      expect(
        budgetBoundLabelZh(_find(results, 'choline', soft: true)),
        contains('3500mg/日（全来源）'),
      );
    });

    test('开启: 按软上限判定, 标签标机构与已开启', () {
      final results = BudgetEngine.evaluateDay(
        budgetDefinitionsFor(weekly: false),
        records(),
        day,
        softReferenceEnabled: true,
      );
      for (final id in ['vitaminC', 'choline']) {
        final r = _find(results, id, soft: true);
        expect(r.softReferenceOn, isTrue, reason: id);
        expect(r.status, BudgetStatus.over, reason: id);
        expect(nutrientAlarmState(r), NutrientAlarmState.softCap, reason: id);
        expect(budgetStatusLabelZh(r), '超参考值', reason: id);
        expect(budgetBoundLabelZh(r), contains('已开启判定'), reason: id);
        expect(budgetBoundLabelZh(r), contains('非EFSA硬上限'), reason: id);
      }
    });

    test('磷周表软参考: 关不判定, 开判定且周界标签同口径', () {
      final weekRecords = [
        for (var i = 0; i < 7; i++)
          IntakeRecord(
            date: day.subtract(Duration(days: i)),
            amounts: const {'phosphorus': 5000},
          ),
      ];
      final off = BudgetEngine.evaluateRolling7Days(
        budgetDefinitionsFor(weekly: true),
        weekRecords,
        day,
      );
      final pOff = _find(off, 'phosphorus', soft: true);
      expect(pOff.status, isNot(BudgetStatus.over));
      expect(budgetWeeklyBoundLabelZh(pOff), contains('IOM 19+岁'));
      expect(budgetWeeklyBoundLabelZh(pOff), contains('默认关'));
      final on = BudgetEngine.evaluateRolling7Days(
        budgetDefinitionsFor(weekly: true),
        weekRecords,
        day,
        softReferenceEnabled: true,
      );
      final pOn = _find(on, 'phosphorus', soft: true);
      expect(pOn.status, BudgetStatus.over);
      expect(budgetWeeklyBoundLabelZh(pOn), contains('4000mg'));
      expect(budgetWeeklyBoundLabelZh(pOn), contains('已开启判定'));
    });

    test('蛋白质 EFSA 软上限不受开关影响, 恒判定', () {
      final results = BudgetEngine.evaluateDay(
        budgetDefinitionsFor(weekly: false),
        [
          IntakeRecord(date: day, amounts: const {'protein': 200}),
        ],
        day,
        bodyWeightKg: 70,
      );
      final protein = _find(results, 'protein');
      expect(protein.softReference, isFalse);
      expect(protein.status, BudgetStatus.over);
      expect(nutrientAlarmState(protein), NutrientAlarmState.softCap);
    });

    test('添加时警告: 关不警告维C软参考, 开警告并标软参考', () {
      final meal = MealEntity(
        code: null,
        name: '维C片',
        brands: null,
        url: null,
        mealQuantity: '100',
        mealUnit: 'g',
        servingQuantity: null,
        servingUnit: null,
        servingSize: null,
        source: MealSourceEntity.custom,
        nutriments: const MealNutrimentsEntity(
          energyKcal100: 0,
          carbohydrates100: 0,
          fat100: 0,
          proteins100: 0,
          sugars100: 0,
          saturatedFat100: 0,
          fiber100: 0,
          vitaminC100: 3000,
        ),
      );
      final off = ulWarningsForCandidate(
        todayIntakes: const [],
        candidate: meal,
        candidateGrams: 100,
        candidateIsSupplement: true,
        day: day,
        targetIsToday: false,
      );
      expect(off.where((w) => w.nutrientId == 'vitaminC'), isEmpty);
      final on = ulWarningsForCandidate(
        todayIntakes: const [],
        candidate: meal,
        candidateGrams: 100,
        candidateIsSupplement: true,
        day: day,
        targetIsToday: false,
        softReferenceEnabled: true,
      );
      final warning = on.firstWhere((w) => w.nutrientId == 'vitaminC');
      expect(warning.softReference, isTrue);
      expect(
        warning.text(const Locale('zh'), isSupplement: true),
        contains('软参考：IOM 19+岁'),
      );
    });

    test('开关存储默认关 + 设置页开关接线 (源码)', () {
      final toggle = File(
        'lib/features/settings/domain/soft_reference_toggle.dart',
      ).readAsStringSync();
      expect(toggle, contains('soft_reference_judgement_v1'));
      expect(toggle, contains('?? false'));
      final screen = File(
        'lib/features/settings/presentation/widgets/'
        'nutrient_visibility_screen.dart',
      ).readAsStringSync();
      expect(screen, contains('soft-reference-judgement-switch'));
      expect(screen, contains('loadSoftReferenceJudgement'));
      expect(screen, contains('saveSoftReferenceJudgement'));
    });
  });

  group('P1-06 跨页口径: 快捷饮水进日记一致 + 行集缺项标注', () {
    test('快捷饮水记录进水行总量 (与守线同一 records 口径)', () {
      final quick = quickWaterRecordsFromEntries([
        (dateTime: DateTime(2026, 12, 25, 9), amountMl: 500),
        (dateTime: DateTime(2026, 12, 25, 15), amountMl: 350),
      ]);
      expect(quick.length, 2);
      final results = BudgetEngine.evaluateDay(
        budgetDefinitionsFor(weekly: false),
        [
          IntakeRecord(date: day, amounts: const {'water': 200}),
          ...quick,
        ],
        day,
      );
      expect(_find(results, 'water').total, 1050);
    });

    test('行集缺项: 差集去重保序, 文案点名缺行与去向', () {
      expect(
        rowSetMissingIds(['sodium', 'fibre'], ['fibre', 'calcium', 'calcium']),
        ['calcium'],
      );
      final dailyIds = [
        for (final l in defaultDailyLevelDefinitions)
          for (final nb in l.nutrients) nb.nutrientId,
      ];
      final weeklyIds = [
        for (final l in defaultWeeklyLevelDefinitions)
          for (final nb in l.nutrients) nb.nutrientId,
      ];
      // 日表缺周表行 (如钙在日表、甲基汞只在周表) 必须被点名。
      final missingInDaily = rowSetMissingIds(dailyIds, weeklyIds);
      expect(missingInDaily, contains('methylmercury'));
      final missingInWeekly = rowSetMissingIds(weeklyIds, dailyIds);
      expect(missingInWeekly, contains('calcium'));
      final text = panelRowSetMissingText(
        const Locale('zh'),
        weekly: false,
        missingIds: missingInDaily,
      );
      expect(text, contains('本日表未含'));
      expect(text, contains('见周表'));
      expect(text, contains('甲基汞'));
      expect(
        panelRowSetMissingText(
          const Locale('zh'),
          weekly: true,
          missingIds: const [],
        ),
        isEmpty,
      );
      final folded = panelFoldedRowsText(const Locale('zh'), [
        'calcium',
        'iron',
      ]);
      expect(folded, contains('未展开 2 项'));
      expect(folded, contains('钙'));
    });

    test('两面板同源饮水 loader + 缺项标注 + 写水刷新 (源码)', () {
      final daily = File(
        'lib/features/diary/presentation/widgets/daily_nutrient_panel.dart',
      ).readAsStringSync();
      expect(daily, contains('loadQuickWaterRecords'));
      expect(daily, contains('...quickWaterRecords'));
      expect(daily, contains('daily-panel-rowset-missing'));
      expect(daily, contains('daily-panel-folded-rows'));
      expect(daily, contains('softReferenceEnabled'));
      final budget = File(
        'lib/features/diary/presentation/widgets/budget_level_panel.dart',
      ).readAsStringSync();
      expect(budget, contains('loadQuickWaterRecords'));
      expect(budget, contains('budget-panel-rowset-missing'));
      expect(budget, contains('softReferenceEnabled'));
      final home = File(
        'lib/features/home/presentation/bloc/home_bloc.dart',
      ).readAsStringSync();
      // add + undo both refresh diary/trends after writing water.
      expect('reloadDiaryAndTrends();'.allMatches(home).length, 2);
    });
  });

  group('P1-09 Quick add 返回所选日期日记', () {
    test('picked date 解析: 今日不钉住, 过去日钉住', () {
      final today = DateTime(2026, 12, 27, 9);
      expect(resolveDiaryPickedDate(DateTime(2026, 12, 27, 23), today), isNull);
      expect(
        resolveDiaryPickedDate(DateTime(2026, 12, 25, 12), today),
        DateTime(2026, 12, 25),
      );
    });

    test('请求带日期且消费后清空 (不残留旧日期)', () {
      MainTabRequest.requestDiaryTab(day: DateTime(2026, 12, 25, 12));
      expect(MainTabRequest.request.value, MainTabRequest.diaryTabIndex);
      expect(MainTabRequest.consumeDiaryDay(), DateTime(2026, 12, 25));
      expect(MainTabRequest.consumeDiaryDay(), isNull);
      MainTabRequest.request.value = null;
    });

    test('QuickAdd 保存 popUntil 既有主路由并请求所选日 (源码)', () {
      final sheet = File(
        'lib/features/add_meal/presentation/widgets/'
        'quick_add_bottom_sheet.dart',
      ).readAsStringSync();
      expect(sheet, contains('requestDiaryTab(day: widget.day)'));
      expect(sheet, contains('LoadCalendarDayEvent(widget.day)'));
      expect(sheet, contains('popUntil(namedRouteOrFirst'));
      expect(sheet, isNot(contains('.pushNamedAndRemoveUntil(')));
      final diary = File(
        'lib/features/diary/diary_page.dart',
      ).readAsStringSync();
      expect(diary, contains('_onDiaryDayRequest'));
      expect(diary, contains('resolveDiaryPickedDate'));
    });
  });
}
