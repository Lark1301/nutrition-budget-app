import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/tracked_day_entity.dart';
import 'package:opennutritracker/core/domain/entity/water_intake_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart'
    show mealLiquidWaterMl;
import 'package:opennutritracker/core/utils/calc/day_boundary_calc.dart';

/// Trend totals recomputed live from intakes (GY 2026-12-24).
///
/// The trends page used to plot [TrackedDayEntity.caloriesTracked],
/// a running snapshot some intake paths (copy-yesterday, combo
/// meals, share import, in-place edits) do not keep in step within
/// a session: the diary showed 1668 kcal for today while the trend
/// point said 586 and the streak counted 0. The diary sums intakes
/// live, so the trend now does the same and only borrows the goals
/// from the snapshot rows. Snapshot storage itself is untouched —
/// the startup reconciler still owns repairing it on disk.
///
/// Days that have intakes but no snapshot row yet are synthesised
/// with the nearest prior snapshot row's goals (fix26.36 row18:
/// a later goal change must not rewrite an earlier day; 0/unknown
/// when no prior row exists),
/// so a first log of the day still appears and counts for the
/// streak. Days with a snapshot row but no intakes keep the row
/// (goals/activity history) with live totals of 0.
List<TrackedDayEntity> liveTrackedDays({
  required List<TrackedDayEntity> snapshotDays,
  required List<IntakeEntity> intakes,
  required int dayStartOffsetMinutes,
}) {
  String keyOf(DateTime moment) =>
      DayBoundaryCalc.dayKeyOf(moment, dayStartOffsetMinutes);

  final totals =
      <String, ({double kcal, double carbs, double fat, double protein})>{};
  for (final intake in intakes) {
    final key = keyOf(intake.dateTime);
    final t = totals[key] ?? (kcal: 0.0, carbs: 0.0, fat: 0.0, protein: 0.0);
    double finite(double v) => v.isFinite ? v : 0;
    totals[key] = (
      kcal: t.kcal + finite(intake.totalKcal),
      carbs: t.carbs + finite(intake.totalCarbsGram),
      fat: t.fat + finite(intake.totalFatsGram),
      protein: t.protein + finite(intake.totalProteinsGram),
    );
  }

  TrackedDayEntity withLiveTotals(
    TrackedDayEntity row,
    ({double kcal, double carbs, double fat, double protein})? t,
  ) {
    return TrackedDayEntity(
      day: row.day,
      calorieGoal: row.calorieGoal,
      caloriesTracked: t?.kcal ?? 0,
      carbsGoal: row.carbsGoal,
      carbsTracked: t?.carbs ?? 0,
      fatGoal: row.fatGoal,
      fatTracked: t?.fat ?? 0,
      proteinGoal: row.proteinGoal,
      proteinTracked: t?.protein ?? 0,
      fibreGoal: row.fibreGoal,
      satFatGoal: row.satFatGoal,
      sugarsGoal: row.sugarsGoal,
      sodiumGoal: row.sodiumGoal,
      calciumGoal: row.calciumGoal,
      ironGoal: row.ironGoal,
      potassiumGoal: row.potassiumGoal,
      vitaminDGoal: row.vitaminDGoal,
      vitaminB12Goal: row.vitaminB12Goal,
      magnesiumGoal: row.magnesiumGoal,
      carbsGoalPct: row.carbsGoalPct,
      fatGoalPct: row.fatGoalPct,
      proteinGoalPct: row.proteinGoalPct,
      macroGoalIsApproximate: row.macroGoalIsApproximate,
    );
  }

  final result = <TrackedDayEntity>[];
  final covered = <String>{};
  // One row per logical day: duplicate snapshot rows for the same
  // day (repair/import artefacts) would each take the day's live
  // totals and double-count it in the averages, so the last row
  // for a day wins and earlier duplicates are dropped.
  final rowByKey = <String, TrackedDayEntity>{};
  for (final row in snapshotDays) {
    rowByKey[keyOf(DateTime(row.day.year, row.day.month, row.day.day))] = row;
  }
  for (final entry in rowByKey.entries) {
    covered.add(entry.key);
    result.add(withLiveTotals(entry.value, totals[entry.key]));
  }

  // Intake days with no snapshot row: synthesise from the nearest
  // PRIOR row's goals (historical goal locking, fix26.36 row18).
  // Never borrow a later row: changing today's goal must not
  // recalculate an earlier day's summary.
  final sortedRows = snapshotDays.toList()
    ..sort((a, b) => a.day.compareTo(b.day));
  for (final entry in totals.entries) {
    if (covered.contains(entry.key)) continue;
    final parts = entry.key.split('-').map(int.parse).toList();
    final day = DateTime(parts[0], parts[1], parts[2]);
    TrackedDayEntity? template;
    for (final row in sortedRows) {
      final rowDay = DateTime(row.day.year, row.day.month, row.day.day);
      if (rowDay.isBefore(day)) template = row;
    }
    result.add(
      withLiveTotals(
        TrackedDayEntity(
          day: day,
          calorieGoal: template?.calorieGoal ?? 0,
          caloriesTracked: 0,
          carbsGoal: template?.carbsGoal,
          fatGoal: template?.fatGoal,
          proteinGoal: template?.proteinGoal,
          fibreGoal: template?.fibreGoal,
          satFatGoal: template?.satFatGoal,
          sugarsGoal: template?.sugarsGoal,
          sodiumGoal: template?.sodiumGoal,
          calciumGoal: template?.calciumGoal,
          ironGoal: template?.ironGoal,
          potassiumGoal: template?.potassiumGoal,
          vitaminDGoal: template?.vitaminDGoal,
          vitaminB12Goal: template?.vitaminB12Goal,
          magnesiumGoal: template?.magnesiumGoal,
          carbsGoalPct: template?.carbsGoalPct,
          fatGoalPct: template?.fatGoalPct,
          proteinGoalPct: template?.proteinGoalPct,
          macroGoalIsApproximate: template?.macroGoalIsApproximate ?? false,
        ),
        entry.value,
      ),
    );
  }
  result.sort((a, b) => a.day.compareTo(b.day));
  return result;
}

/// One day's energy composition in kcal, converted from macro grams
/// (GY 2026-12-25 stacked bars; fibre segment BUILD-12): protein /
/// net carbs 4, fibre 2, fat 9, alcohol 7 kcal/g — the same
/// factors and net-carbs rule as the meal-detail energy ring, so a
/// food's segments read identically in both places. [carbsKcal] is
/// NET carbs (total carbs minus fibre, clamped at 0 per intake):
/// fibre is part of total carbs, so stacking full carbs plus a
/// fibre segment would count fibre energy twice. This is a
/// composition view, not a second calorie total — label rounding
/// and missing macro fields make it differ from the recorded
/// energy, and the card says so.
typedef DailyEnergyComposition = ({
  double proteinKcal,
  double carbsKcal,
  double fatKcal,
  double alcoholKcal,
  double fibreKcal,
});

/// Per-day [DailyEnergyComposition] from the same live intakes the
/// trend totals use, keyed by the intake's budget day (day-start
/// offset applied, same as [liveTrackedDays]). Only days that have
/// intakes appear in the map: a missing day is "no record", never
/// a zero bar pretending the user ate nothing. A recorded day whose
/// macros are all zero/missing maps to all-zero segments.
///
/// Alcohol grams come from `extraNutrients100['alcohol']` (g/100,
/// the budget adapter's canonical slot); absent means no alcohol
/// segment, not an estimate. Fibre grams come from `fiber100`;
/// absent means no fibre segment and carbs stay un-netted (the
/// ring's rule: unknown fibre is never treated as measured zero
/// for display, it just cannot be split out).
Map<DateTime, DailyEnergyComposition> dailyEnergyComposition({
  required List<IntakeEntity> intakes,
  required int dayStartOffsetMinutes,
}) {
  double segment(double grams, double kcalPerGram) =>
      grams.isFinite && grams > 0 ? grams * kcalPerGram : 0;
  final byDay = <DateTime, DailyEnergyComposition>{};
  for (final intake in intakes) {
    final key = DayBoundaryCalc.dayKeyOf(
      intake.dateTime,
      dayStartOffsetMinutes,
    );
    final parts = key.split('-').map(int.parse).toList();
    final day = DateTime(parts[0], parts[1], parts[2]);
    final nutriments = intake.meal.nutriments;
    final alcoholPer100 = nutriments.extraNutrients100?['alcohol'];
    final alcoholGrams = alcoholPer100 == null
        ? 0.0
        : alcoholPer100 * intake.amount / 100.0;
    final fibrePer100 = nutriments.fiber100;
    final fibreGrams = fibrePer100 == null
        ? 0.0
        : fibrePer100 * intake.amount / 100.0;
    // Net carbs per intake (ring rule): fibre cannot exceed the
    // carbs it is part of, so clamp instead of going negative
    // when a label's fibre > carbs.
    final netCarbsGrams = intake.totalCarbsGram - fibreGrams;
    final t =
        byDay[day] ??
        (
          proteinKcal: 0.0,
          carbsKcal: 0.0,
          fatKcal: 0.0,
          alcoholKcal: 0.0,
          fibreKcal: 0.0,
        );
    byDay[day] = (
      proteinKcal: t.proteinKcal + segment(intake.totalProteinsGram, 4),
      carbsKcal: t.carbsKcal + segment(netCarbsGrams, 4),
      fatKcal: t.fatKcal + segment(intake.totalFatsGram, 9),
      alcoholKcal: t.alcoholKcal + segment(alcoholGrams, 7),
      fibreKcal: t.fibreKcal + segment(fibreGrams, 2),
    );
  }
  return byDay;
}

/// Drinking-source water per logical day, in ml — the same
/// numerator as the diary drinking chip (BUILD-17 residuals 2+4):
/// quick-water entries plus meal liquids converted at their
/// water-content ratio ([mealLiquidWaterMl], milk 87%, pure water
/// 100%), food moisture excluded. The trends water card used to
/// plot quick-water entries only, by calendar day, so a day whose
/// water came as meal liquids read lower there than on the chip
/// for the same day. Keys are logical-day labels (day-start
/// offset applied to both sources, as the chip's logical day
/// does); a day with no drinking water is absent, never a
/// zero pretending nothing was drunk.
Map<DateTime, int> drinkingWaterMlByDay({
  required List<WaterIntakeEntity> waterEntries,
  required List<IntakeEntity> intakes,
  required int dayStartOffsetMinutes,
}) {
  DateTime labelOf(DateTime moment) {
    final key = DayBoundaryCalc.dayKeyOf(moment, dayStartOffsetMinutes);
    final parts = key.split('-').map(int.parse).toList();
    return DateTime(parts[0], parts[1], parts[2]);
  }

  final byDay = <DateTime, double>{};
  for (final e in waterEntries) {
    if (e.amountMl <= 0) continue;
    final day = labelOf(e.dateTime);
    byDay[day] = (byDay[day] ?? 0) + e.amountMl;
  }
  final intakesByDay = <DateTime, List<IntakeEntity>>{};
  for (final intake in intakes) {
    intakesByDay.putIfAbsent(labelOf(intake.dateTime), () => []).add(intake);
  }
  for (final entry in intakesByDay.entries) {
    final ml = mealLiquidWaterMl(entry.value);
    if (ml <= 0) continue;
    byDay[entry.key] = (byDay[entry.key] ?? 0) + ml;
  }
  return {for (final e in byDay.entries) e.key: e.value.round()};
}
