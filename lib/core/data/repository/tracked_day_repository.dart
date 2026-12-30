import 'package:opennutritracker/core/data/data_source/tracked_day_data_source.dart';
import 'package:opennutritracker/core/data/dbo/tracked_day_dbo.dart';
import 'package:opennutritracker/core/domain/entity/tracked_day_entity.dart';

class TrackedDayRepository {
  final TrackedDayDataSource _trackedDayDataSource;

  TrackedDayRepository(this._trackedDayDataSource);

  Future<List<TrackedDayDBO>> getAllTrackedDaysDBO() async {
    return await _trackedDayDataSource.getAllTrackedDays();
  }

  Future<TrackedDayEntity?> getTrackedDay(DateTime day) async {
    final trackedDay = await _trackedDayDataSource.getTrackedDay(day);
    if (trackedDay != null) {
      return TrackedDayEntity.fromTrackedDayDBO(trackedDay);
    } else {
      return null;
    }
  }

  Future<bool> hasTrackedDay(DateTime day) async {
    final trackedDay = await getTrackedDay(day);
    if (trackedDay != null) {
      return true;
    } else {
      return false;
    }
  }

  Future<List<TrackedDayEntity>> getTrackedDayByRange(
    DateTime start,
    DateTime end,
  ) async {
    final List<TrackedDayDBO> trackedDaysDBO =
        await _trackedDayDataSource.getTrackedDaysInRange(start, end);

    return trackedDaysDBO
        .map(
          (trackedDayDBO) => TrackedDayEntity.fromTrackedDayDBO(trackedDayDBO),
        )
        .toList();
  }

  Future<void> updateDayCalorieGoal(DateTime day, double calorieGoal) async {
    await _trackedDayDataSource.updateDayCalorieGoal(day, calorieGoal);
  }

  Future<void> increaseDayCalorieGoal(DateTime day, double amount) async {
    await _trackedDayDataSource.increaseDayCalorieGoal(day, amount);
  }

  Future<void> reduceDayCalorieGoal(DateTime day, double amount) async {
    await _trackedDayDataSource.reduceDayCalorieGoal(day, amount);
  }

  /// Writes a fresh row for [day] with every tracked total at zero,
  /// replacing any row already there. To create a day only when it is
  /// missing, use [addNewTrackedDayIfAbsent].
  Future<void> addNewTrackedDay(
    DateTime day,
    double totalKcalGoal,
    double totalCarbsGoal,
    double totalFatGoal,
    double totalProteinGoal,
  ) async {
    await _trackedDayDataSource.saveTrackedDay(
      _emptyTrackedDay(
        day,
        totalKcalGoal,
        totalCarbsGoal,
        totalFatGoal,
        totalProteinGoal,
      ),
    );
  }

  /// Creates [day] with these goals and nothing tracked, unless a row for it
  /// already exists, which is left exactly as it is. Returns whether the day
  /// was created (#1373).
  Future<bool> addNewTrackedDayIfAbsent(
    DateTime day,
    double totalKcalGoal,
    double totalCarbsGoal,
    double totalFatGoal,
    double totalProteinGoal,
  ) async {
    // fix26.36 (row18 historical goal locking): backfilling a past
    // blank day must not stamp it with today's recomputed goal.
    // Inherit the nearest prior stored day's goals (calorie/macro/
    // personal nutrient/split snapshot).
    // fix26.40 (row21 personal sodium goal): a newly created
    // today/future day keeps the caller-supplied calorie/macro
    // goals but inherits the nearest prior row's personal
    // nutrient goals — a personal goal set yesterday (e.g.
    // sodium 1900) must not silently reset to the public 2000
    // just because a new day row was created. A reset (nearest
    // prior null) propagates the same way and never resurrects
    // an older goal. Existing rows are never touched.
    final dayLabel = DateTime(day.year, day.month, day.day);
    final now = DateTime.now();
    final todayLabel = DateTime(now.year, now.month, now.day);
    final prior = await _nearestPriorRow(dayLabel);
    if (dayLabel.isBefore(todayLabel)) {
      if (prior != null) {
        return await _trackedDayDataSource.saveTrackedDayIfAbsent(
          TrackedDayDBO(
            day: day,
            calorieGoal: prior.calorieGoal,
            caloriesTracked: 0,
            carbsGoal: prior.carbsGoal,
            carbsTracked: 0,
            fatGoal: prior.fatGoal,
            fatTracked: 0,
            proteinGoal: prior.proteinGoal,
            proteinTracked: 0,
            fibreGoal: prior.fibreGoal,
            satFatGoal: prior.satFatGoal,
            sugarsGoal: prior.sugarsGoal,
            sodiumGoal: prior.sodiumGoal,
            calciumGoal: prior.calciumGoal,
            ironGoal: prior.ironGoal,
            potassiumGoal: prior.potassiumGoal,
            vitaminDGoal: prior.vitaminDGoal,
            vitaminB12Goal: prior.vitaminB12Goal,
            magnesiumGoal: prior.magnesiumGoal,
            carbsGoalPct: prior.carbsGoalPct,
            fatGoalPct: prior.fatGoalPct,
            proteinGoalPct: prior.proteinGoalPct,
          ),
        );
      }
    }
    final fresh = _emptyTrackedDay(
      day,
      totalKcalGoal,
      totalCarbsGoal,
      totalFatGoal,
      totalProteinGoal,
    );
    if (prior != null) {
      fresh
        ..fibreGoal = prior.fibreGoal
        ..satFatGoal = prior.satFatGoal
        ..sugarsGoal = prior.sugarsGoal
        ..sodiumGoal = prior.sodiumGoal
        ..calciumGoal = prior.calciumGoal
        ..ironGoal = prior.ironGoal
        ..potassiumGoal = prior.potassiumGoal
        ..vitaminDGoal = prior.vitaminDGoal
        ..vitaminB12Goal = prior.vitaminB12Goal
        ..magnesiumGoal = prior.magnesiumGoal;
    }
    return await _trackedDayDataSource.saveTrackedDayIfAbsent(fresh);
  }

  /// Nearest stored row strictly before [dayLabel], or null.
  Future<TrackedDayDBO?> _nearestPriorRow(DateTime dayLabel) async {
    TrackedDayDBO? prior;
    DateTime? priorDay;
    for (final row in await _trackedDayDataSource.getAllTrackedDays()) {
      final rowDay = DateTime(row.day.year, row.day.month, row.day.day);
      if (rowDay.isBefore(dayLabel) &&
          (priorDay == null || rowDay.isAfter(priorDay))) {
        prior = row;
        priorDay = rowDay;
      }
    }
    return prior;
  }

  /// The nearest prior day's row as an entity (fix26.40 row21):
  /// settings reads personal goals through here when today's row
  /// does not exist yet, so the screen shows the carried-forward
  /// goal instead of the public default and an unrelated save
  /// cannot wipe it.
  Future<TrackedDayEntity?> getNearestPriorTrackedDay(DateTime day) async {
    final prior = await _nearestPriorRow(
      DateTime(day.year, day.month, day.day),
    );
    return prior == null ? null : TrackedDayEntity.fromTrackedDayDBO(prior);
  }

  TrackedDayDBO _emptyTrackedDay(
    DateTime day,
    double totalKcalGoal,
    double totalCarbsGoal,
    double totalFatGoal,
    double totalProteinGoal,
  ) => TrackedDayDBO(
    day: day,
    calorieGoal: totalKcalGoal,
    caloriesTracked: 0,
    carbsGoal: totalCarbsGoal,
    carbsTracked: 0,
    fatGoal: totalFatGoal,
    fatTracked: 0,
    proteinGoal: totalProteinGoal,
    proteinTracked: 0,
    // fix25 R041 split snapshot at row creation.
    carbsGoalPct: totalKcalGoal > 0
        ? totalCarbsGoal * 4 / totalKcalGoal
        : null,
    fatGoalPct: totalKcalGoal > 0 ? totalFatGoal * 9 / totalKcalGoal : null,
    proteinGoalPct: totalKcalGoal > 0
        ? totalProteinGoal * 4 / totalKcalGoal
        : null,
  );

  Future<void> addAllTrackedDays(List<TrackedDayDBO> trackedDaysDBO) async {
    await _trackedDayDataSource.saveAllTrackedDays(trackedDaysDBO);
  }

  Future<void> addDayTrackedCalories(DateTime day, double addCalories) async {
    if (await _trackedDayDataSource.hasTrackedDay(day)) {
      await _trackedDayDataSource.addDayCaloriesTracked(day, addCalories);
    }
  }

  Future<void> removeDayTrackedCalories(
    DateTime day,
    double addCalories,
  ) async {
    if (await _trackedDayDataSource.hasTrackedDay(day)) {
      await _trackedDayDataSource.decreaseDayCaloriesTracked(day, addCalories);
    }
  }

  Future<void> updateDayMacroGoal(
    DateTime day, {
    double? carbGoal,
    double? fatGoal,
    double? proteinGoal,
  }) async {
    await _trackedDayDataSource.updateDayMacroGoals(
      day,
      carbsGoal: carbGoal,
      fatGoal: fatGoal,
      proteinGoal: proteinGoal,
    );
  }

  Future<void> increaseDayMacroGoal(
    DateTime day, {
    double? carbGoal,
    double? fatGoal,
    double? proteinGoal,
  }) async {
    await _trackedDayDataSource.increaseDayMacroGoal(
      day,
      carbsAmount: carbGoal,
      fatAmount: fatGoal,
      proteinAmount: proteinGoal,
    );
  }

  Future<void> reduceDayMacroGoal(
    DateTime day, {
    double? carbGoal,
    double? fatGoal,
    double? proteinGoal,
  }) async {
    await _trackedDayDataSource.reduceDayMacroGoal(
      day,
      carbsAmount: carbGoal,
      fatAmount: fatGoal,
      proteinAmount: proteinGoal,
    );
  }

  Future<void> addDayMacrosTracked(
    DateTime day, {
    double? carbsTracked,
    double? fatTracked,
    double? proteinTracked,
  }) async {
    await _trackedDayDataSource.addDayMacroTracked(
      day,
      carbsAmount: carbsTracked,
      fatAmount: fatTracked,
      proteinAmount: proteinTracked,
    );
  }

  Future<void> removeDayMacrosTracked(
    DateTime day, {
    double? carbsTracked,
    double? fatTracked,
    double? proteinTracked,
  }) async {
    await _trackedDayDataSource.removeDayMacroTracked(
      day,
      carbsAmount: carbsTracked,
      fatAmount: fatTracked,
      proteinAmount: proteinTracked,
    );
  }

  // #173 (+follow-up): persist user-set per-nutrient goals for the
  // given day. Mirrors the macro-goal write path. Pass null for any
  // nutrient you don't want to touch; the on-disk column keeps its
  // current value in that case.
  Future<void> updateDayNutrientGoals(
    DateTime day, {
    double? fibreGoal,
    double? satFatGoal,
    double? sugarsGoal,
    double? sodiumGoal,
    double? calciumGoal,
    double? ironGoal,
    double? potassiumGoal,
    double? vitaminDGoal,
    double? vitaminB12Goal,
    double? magnesiumGoal,
    bool clearAll = false,
  }) async {
    await _trackedDayDataSource.updateDayNutrientGoals(
      day,
      fibreGoal: fibreGoal,
      satFatGoal: satFatGoal,
      sugarsGoal: sugarsGoal,
      sodiumGoal: sodiumGoal,
      calciumGoal: calciumGoal,
      ironGoal: ironGoal,
      potassiumGoal: potassiumGoal,
      vitaminDGoal: vitaminDGoal,
      vitaminB12Goal: vitaminB12Goal,
      magnesiumGoal: magnesiumGoal,
      clearAll: clearAll,
    );
  }

  Future<void> reconcileDayTracked(DateTime day,
      double calories, double carbs, double fat, double protein) async {
    await _trackedDayDataSource.reconcileCaloriesAndMacrosTracked(
        day, calories, carbs, fat, protein);
  }
}
