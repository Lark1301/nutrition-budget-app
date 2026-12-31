// fix26.61 row24 residual returned by supervision: weekly nitrite
// row showed no deep-orange when the measured peak stayed under
// the daily reference but measured+estimate crossed it
// (3.5mg x 7 days + estimated 3mg on one day -> peak 6.5 > 4.9).
// Root cause: the Límites panel only watched the SELECTED day's
// TrackedDay row, so an intake imported/added on another day of
// the displayed week never reloaded the weekly computation; the
// estimate appeared only after a later selected-day change.
// Also: the weekly secondary wording called the combined PEAK a
// daily average for daily-rule rows.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';

IntakeEntity _intake(
  String id,
  DateTime day,
  double nitrite, {
  bool estimated = false,
}) => IntakeEntity(
  id: id,
  unit: 'g',
  amount: 100,
  type: IntakeTypeEntity.breakfast,
  dateTime: day,
  meal: MealEntity(
    code: null,
    name: id,
    url: null,
    mealQuantity: '100',
    mealUnit: 'g',
    servingQuantity: 100,
    servingUnit: 'g',
    servingSize: '',
    nutriments: MealNutrimentsEntity(
      energyKcal100: 100,
      carbohydrates100: 10,
      fat100: 5,
      proteins100: 8,
      sugars100: null,
      saturatedFat100: null,
      fiber100: null,
      extraNutrients100: {'nitrite': nitrite},
      estimatedNutrientIds: estimated ? ['nitrite'] : null,
    ),
    source: MealSourceEntity.custom,
  ),
);

void main() {
  test('BUILD four places fix26.61', () {
    expect(AppConst.buildTag, '20261227-17.fix26.61');
    for (final path in [
      'web/index.html',
      'web/nb_service_worker.js',
      'lib/core/utils/app_const.dart',
      'lib/features/diary/presentation/widgets/panel_compute_cache.dart',
    ]) {
      expect(
        File(path).readAsStringSync(),
        contains('20261227-17.fix26.61'),
        reason: path,
      );
    }
  });

  test('weekly nitrite estimate-over peak is deep orange, not red', () {
    // Supervision construction verbatim: measured 3.5mg on each of
    // 2026-12-25..31, plus declared-estimate 3mg on 12-30.
    // Measured peak 3.5 < 4.9 reference; combined peak 6.5 > 4.9.
    final intakes = [
      for (var d = 25; d <= 31; d++)
        _intake('r24-n$d', DateTime(2026, 12, d, 8), 3.5),
      _intake('r24-est', DateTime(2026, 12, 30, 12), 3, estimated: true),
    ];
    final levels = BudgetEngine.evaluateRolling7Days(
      defaultWeeklyLevelDefinitions,
      budgetRecordsFromIntakes(intakes),
      DateTime(2026, 12, 31),
      bodyWeightKg: 70,
    );
    final r = levels
        .expand((l) => l.nutrients)
        .firstWhere((n) => n.nutrientId == 'nitrite');
    expect(
      r.status,
      isNot(BudgetStatus.over),
      reason: 'judgement stays measured-only',
    );
    expect(r.highestDayTotal, closeTo(3.5, 1e-9));
    final est = budgetEstimatesFromIntakes(intakes)['nitrite'];
    expect(est?.total, closeTo(3, 1e-9));
    final h = budgetHeadlineZh(
      r,
      weekly: true,
      percentLabelBase: '占上限',
      estimate: est,
    );
    // Same combined-for-alarm caliber the panels use.
    final combined = (h.measuredFraction + h.estimateFraction) * r.upperBudget!;
    expect(combined, closeTo(6.5, 1e-9));
    expect(
      nutrientAlarmState(r, combinedTotal: combined),
      NutrientAlarmState.estimateOver,
    );
    // Wording: combined figure is a PEAK for daily-rule rows,
    // never a daily average, and the crossing is said on the row.
    expect(h.amountText, contains('含估算最高日约6.5mg'));
    expect(h.amountText, contains('含估算可能超过上限'));
    expect(h.amountText, isNot(contains('含估算日均约6.5mg')));
    // Main percent stays measured peak caliber (3.5/4.9 = 71%).
    expect(h.percentValue, contains('71'));
  });

  test('Límites panel reloads on any intake/tracked-day change', () {
    // The weekly window spans 7 days; watching only the selected
    // day's TrackedDay row left other-day intakes (the estimate
    // above) invisible until an unrelated reload.
    final src = File(
      'lib/features/diary/presentation/widgets/budget_level_panel.dart',
    ).readAsStringSync();
    expect(src, contains('intakeBox.watch()'));
    expect(src, contains('trackedBox.watch()'));
    expect(src, isNot(contains('.watch(key: key)')));
  });
}
