import 'dart:ui' show Locale;


import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/data/dbo/tracked_day_dbo.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/sodium_dual_goal.dart';
import 'package:opennutritracker/core/utils/demo/demo_registry.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_groups_form.dart';
import 'package:opennutritracker/features/budget_levels/budget_summary_cards.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/daily_kcal_overview.dart';

/// fix16 (self-check rollback): (1) 守线 personal-sodium dual line
/// uses the same show condition as the diary panel, and a user
/// goal set during the demo survives demo clearing; (2) energy
/// summary lines follow the kJ setting, switching back is exact.
void main() {
  const zh = Locale('zh');

  group('sodium dual line condition (diary = 守线)', () {
    bool show({
      String id = 'sodium',
      bool weekly = false,
      BudgetDataState state = BudgetDataState.known,
    }) => shouldShowSodiumDualLine(
      nutrientId: id,
      weekly: weekly,
      dataState: state,
    );

    test('daily known/partial/explicit-zero sodium shows', () {
      expect(show(), isTrue);
      expect(show(state: BudgetDataState.partialKnown), isTrue);
      expect(show(state: BudgetDataState.explicitZero), isTrue);
    });

    test('weekly, unknown, no-record, n/a, other nutrient hide', () {
      expect(show(weekly: true), isFalse);
      expect(show(state: BudgetDataState.unknown), isFalse);
      expect(show(state: BudgetDataState.noRecords), isFalse);
      expect(show(state: BudgetDataState.notApplicable), isFalse);
      expect(show(id: 'potassium'), isFalse);
    });

    test('history day without own goal: no line, today never fills it', () {
      // Panels read the selected day row only; a null stored goal
      // (history day) yields no dual text even though today is 1900.
      expect(sodiumDualGoalText(zh, totalMg: 1950, personalMg: null), isNull);
      expect(
        sodiumDualGoalText(zh, totalMg: 1950, personalMg: 1900),
        contains('超个人目标 50mg'),
      );
    });
  });

  group('demo clearing keeps user nutrient goals', () {
    TrackedDayDBO row({double? sodiumGoal, double? fibreGoal}) => TrackedDayDBO(
      day: DateTime(2026, 12, 28),
      calorieGoal: 2000,
      caloriesTracked: 0,
      sodiumGoal: sodiumGoal,
      fibreGoal: fibreGoal,
    );

    test('seeded row (all goals null) is pure sample', () {
      expect(trackedDayHasUserNutrientGoals(row()), isFalse);
    });

    test('personal sodium 1900 set during demo is user data', () {
      expect(trackedDayHasUserNutrientGoals(row(sodiumGoal: 1900)), isTrue);
      expect(trackedDayHasUserNutrientGoals(row(fibreGoal: 25)), isTrue);
    });
  });

  group('kJ energy summary lines', () {
    test('plan line converts, diff from shown values, back exact', () {
      expect(energyPlanLineZh(300, 2848), '已记 300 · 计划 2848 · 还差 2548 kcal');
      // 300*4.184=1255.2, 2848*4.184=11916.032, diff 11916-1255.
      expect(
        energyPlanLineZh(300, 2848, useKj: true),
        '已记 1255 · 计划 11916 · 还差 约10661 kJ',
      );
      expect(energyPlanLineZh(300, 2848, useKj: true), isNot(contains('kcal')));
      // Switching back: original figures, no drift.
      expect(energyPlanLineZh(300, 2848), '已记 300 · 计划 2848 · 还差 2548 kcal');
    });

    test('over-plan line in kJ', () {
      final t = energyPlanLineZh(3000, 2848, useKj: true);
      expect(t, contains('超出'));
      expect(t, endsWith('kJ'));
    });

    test('weekly energy headline highest day in kJ', () {
      final r = NutrientResult(
        nutrientId: 'energy',
        total: 2100,
        lowerBudget: 2848 * 7,
        upperBudget: 2848 * 7,
        lowerStrength: null,
        upperStrength: null,
        scope: SourceScope.allSources,
        pureUpperLimit: false,
        upperLimitKind: UpperLimitKind.bounded,
        referencePointBudget: null,
        status: BudgetStatus.ok,
        missingRecords: 0,
        note: null,
        weeklyCumulative: false,
        validDays: 7,
        windowDays: 7,
        highestDayTotal: 500,
        highestDay: DateTime(2026, 12, 27),
      );
      final h = budgetHeadlineZh(
        r,
        weekly: true,
        percentLabelBase: '占计划',
        useKj: true,
      );
      expect(h.amountText, contains('kJ'));
      expect(h.amountText, isNot(contains('kcal')));
      expect(h.amountText, contains('2092')); // 500 kcal highest day
    });

    test('basis label and summary/tray lines in kJ', () {
      final basis = personalEnergyBasisLabelZh(
        null,
        planKcal: 2848,
        planFromSelectedDay: true,
        useKj: true,
      );
      expect(basis, contains('11916 kJ'));
      expect(basis, isNot(contains('kcal')));

      final summary = weeklyEnergySummaryText(
        zh,
        const WeeklyEnergySummary(
          totalKcal: 2100,
          dailyAverageKcal: 300,
          highestDay: null,
          highestDayKcal: 0,
          coveredDays: 0,
        ),
        useKj: true,
      );
      expect(summary, contains('0/7'));

      final tray = mealDetailTrayBreakdownText(
        locale: zh,
        loggedKcal: 300,
        trayKcal: 100,
        trayCount: 1,
        currentKcal: 50,
        useKj: true,
      );
      expect(tray, endsWith('kJ'));
      expect(tray, isNot(contains('kcal')));
      expect(tray, contains('1883')); // 450 kcal projected
    });
  });

  group('vitamin D IU entry (40 IU = 1 µg, storage µg)', () {
    test('10000 IU = 250 µg, 400 IU = 10 µg for D/D2/D3', () {
      for (final id in ['vitaminD', 'vitaminD2', 'vitaminD3']) {
        expect(nutrientEntryToCanonical(id, 10000, 'IU', 'µg'), 250);
        expect(nutrientEntryToCanonical(id, 400, 'IU', 'µg'), 10);
        expect(selectableUnitsForNutrient(id, 'µg'), containsAll(['µg', 'IU']));
      }
    });

    test('quick-add form path: D3 10000 IU reads back 250 µg stored', () {
      final controllers = createNutrientControllers(null);
      addTearDown(() => disposeNutrientControllers(controllers));
      controllers['vitaminD3']!.text = '10000';
      nutrientEntryUnits['vitaminD3'] = 'IU';
      final values = readNutrientControllers(controllers);
      expect(values['vitaminD3'], 250);
      // Parent total derives from the split, counted once.
      expect(values['vitaminD'], isNull);
    });

    test('vitamin A preformed IU; E IU form-dependent (fix22), carotenoids no IU', () {
      expect(
        nutrientEntryToCanonical('vitaminAPreformed', 5000, 'IU', 'µg RE'),
        1500,
      );
      expect(selectableUnitsForNutrient('vitaminAPreformed', 'µg RE'), [
        'µg RE',
        'IU',
      ]);
      expect(selectableUnitsForNutrient('vitaminE', 'mg'), ['g', 'mg', 'µg', 'IU']);
      expect(selectableUnitsForNutrient('carotenoids', 'µg'), [
        'g',
        'mg',
        'µg',
      ]);
    });
  });

  test('BUILD stamp is fix18 (includes fix17+fix16)', () {
    expect(AppConst.buildTag, '20261227-17.fix22');
  });
}
