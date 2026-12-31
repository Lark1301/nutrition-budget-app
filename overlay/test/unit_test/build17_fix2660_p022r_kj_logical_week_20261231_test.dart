// fix26.60 row22 residuals returned by supervision:
// 1. Candidate (meal-detail) header did not follow kJ: day-total
//    projected/goal and the current-selection line stayed raw kcal.
// 2. Diary weekly panels bucketed by calendar day: week fetch used
//    offset 0 and the engine window/per-day buckets used the
//    record's calendar date, so a 02:00 record under a 04:00
//    day-start disagreed with diary/Límites/trends logical days.
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/daily_kcal_overview.dart';

void main() {
  test('BUILD four places fix26.60', () {
    expect(AppConst.buildTag, '20261227-17.fix26.60');
    for (final path in [
      'web/index.html',
      'web/nb_service_worker.js',
      'lib/core/utils/app_const.dart',
      'lib/features/diary/presentation/widgets/panel_compute_cache.dart',
    ]) {
      expect(
        File(path).readAsStringSync(),
        contains('20261227-17.fix26.60'),
        reason: path,
      );
    }
  });

  test('candidate header current-selection follows kJ', () {
    expect(
      mealDetailCurrentSelectionText(
        locale: const Locale('es'),
        kcal: 100,
        useKj: true,
        kcalLabel: '(+100 kcal de la selección actual)',
      ),
      '(+418 kJ de la selección actual)',
    );
    expect(
      mealDetailCurrentSelectionText(
        locale: const Locale('zh'),
        kcal: 100,
        useKj: true,
        kcalLabel: '（+100 千卡 当前选择）',
      ),
      '（+418 kJ 当前选择）',
    );
    // kcal mode keeps the existing localised label verbatim.
    expect(
      mealDetailCurrentSelectionText(
        locale: const Locale('es'),
        kcal: 100,
        useKj: false,
        kcalLabel: '(+100 kcal de la selección actual)',
      ),
      '(+100 kcal de la selección actual)',
    );
  });

  test('weekly engine buckets 02:00 record into previous logical day', () {
    // Day-start 04:00: 2027-01-01 02:00 belongs to logical
    // 2026-12-31, same bucket as the 2026-12-31 daytime record.
    final records = [
      IntakeRecord(
        date: DateTime(2026, 12, 31, 12),
        amounts: {'sodium': 1000, 'energy': 100},
      ),
      IntakeRecord(
        date: DateTime(2027, 1, 1, 2),
        amounts: {'sodium': 500, 'energy': 100},
      ),
    ];
    final weekly = BudgetEngine.evaluateRolling7Days(
      defaultWeeklyLevelDefinitions,
      records,
      DateTime(2026, 12, 31),
      dayStartOffsetMinutes: 240,
    );
    final sodium = weekly
        .expand((l) => l.nutrients)
        .firstWhere((r) => r.nutrientId == 'sodium');
    expect(sodium.total, closeTo(1500, 0.001));
    expect(sodium.highestDay, DateTime(2026, 12, 31));
    expect(sodium.highestDayTotal, closeTo(1500, 0.001));
    expect(sodium.perDayTotals.length, 1);
    expect(sodium.validDays, 1);
  });

  test('weekly engine without offset keeps calendar bucketing', () {
    final records = [
      IntakeRecord(date: DateTime(2026, 12, 31, 12), amounts: {'sodium': 1000}),
      IntakeRecord(date: DateTime(2027, 1, 1, 2), amounts: {'sodium': 500}),
    ];
    final weekly = BudgetEngine.evaluateRolling7Days(
      defaultWeeklyLevelDefinitions,
      records,
      DateTime(2026, 12, 31),
    );
    final sodium = weekly
        .expand((l) => l.nutrients)
        .firstWhere((r) => r.nutrientId == 'sodium');
    // Calendar window ending 12-31 excludes the 01-01 record.
    expect(sodium.total, closeTo(1000, 0.001));
  });

  test('midnight day-label records are not rolled back by offset', () {
    // Date-only imports / diary-cell stamps are bare midnights
    // naming their calendar day; a 04:00 boundary must not file
    // them a day early (DayBoundaryCalc.dayLabelOf rule).
    final records = [
      IntakeRecord(date: DateTime(2026, 12, 31), amounts: {'sodium': 700}),
    ];
    final weekly = BudgetEngine.evaluateRolling7Days(
      defaultWeeklyLevelDefinitions,
      records,
      DateTime(2026, 12, 31),
      dayStartOffsetMinutes: 240,
    );
    final sodium = weekly
        .expand((l) => l.nutrients)
        .firstWhere((r) => r.nutrientId == 'sodium');
    expect(sodium.total, closeTo(700, 0.001));
    expect(sodium.highestDay, DateTime(2026, 12, 31));
  });

  test('daily engine honours logical day for night record', () {
    final records = [
      IntakeRecord(date: DateTime(2027, 1, 1, 2), amounts: {'sodium': 500}),
    ];
    final daily = BudgetEngine.evaluateDay(
      defaultDailyLevelDefinitions,
      records,
      DateTime(2026, 12, 31),
      dayStartOffsetMinutes: 240,
    );
    final sodium = daily
        .expand((l) => l.nutrients)
        .firstWhere((r) => r.nutrientId == 'sodium');
    expect(sodium.total, closeTo(500, 0.001));
  });
}
