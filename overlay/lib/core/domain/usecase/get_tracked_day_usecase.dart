import 'package:opennutritracker/core/data/repository/tracked_day_repository.dart';
import 'package:opennutritracker/core/domain/entity/tracked_day_entity.dart';

/// The goals a candidate/warning denominator should use for a day
/// (fix26.63): the day's own row when it exists, the inherited
/// goals the write path would stamp when it does not, and the
/// recomputed fallback only where the write path would use it.
class CandidateGoals {
  final double? calorieGoal;
  final double? sodiumGoal;

  /// The day's stored row, when one exists (consumed totals live
  /// there); null on a day not yet created.
  final TrackedDayEntity? trackedDay;

  const CandidateGoals({
    required this.calorieGoal,
    required this.sodiumGoal,
    required this.trackedDay,
  });
}

class GetTrackedDayUsecase {
  final TrackedDayRepository _trackedDayRepository;

  GetTrackedDayUsecase(this._trackedDayRepository);

  Future<TrackedDayEntity?> getTrackedDay(DateTime day) async {
    return await _trackedDayRepository.getTrackedDay(day);
  }

  Future<TrackedDayEntity?> getNearestPriorTrackedDay(DateTime day) {
    return _trackedDayRepository.getNearestPriorTrackedDay(day);
  }

  Future<List<TrackedDayEntity>> getTrackedDaysByRange(
    DateTime start,
    DateTime end,
  ) {
    return _trackedDayRepository.getTrackedDayByRange(start, end);
  }

  /// Candidate goals for [day], mirroring the write path
  /// (`TrackedDayRepository.addNewTrackedDayIfAbsent`, calendar-day
  /// caliber) so a preview denominator matches the row that
  /// logging the candidate would create:
  ///
  /// - row exists: the row's own calorie/sodium goals;
  /// - no row, past calendar day, prior row exists: the prior
  ///   row's goals inherited whole (a backfill preview must not
  ///   divide by today's recomputed goal);
  /// - otherwise (today/future, or past with no prior): the
  ///   recomputed [fallbackCalorieGoal], with the personal sodium
  ///   goal still inherited from the nearest prior row, exactly
  ///   as a fresh today/future row inherits it.
  Future<CandidateGoals> resolveCandidateGoals(
    DateTime day, {
    required Future<double?> Function() fallbackCalorieGoal,
    DateTime? now,
  }) async {
    final tracked = await getTrackedDay(day);
    if (tracked != null) {
      return CandidateGoals(
        calorieGoal: tracked.calorieGoal,
        sodiumGoal: tracked.sodiumGoal,
        trackedDay: tracked,
      );
    }
    final dayLabel = DateTime(day.year, day.month, day.day);
    final moment = now ?? DateTime.now();
    final todayLabel = DateTime(moment.year, moment.month, moment.day);
    final prior = await getNearestPriorTrackedDay(day);
    if (dayLabel.isBefore(todayLabel) && prior != null) {
      return CandidateGoals(
        calorieGoal: prior.calorieGoal,
        sodiumGoal: prior.sodiumGoal,
        trackedDay: null,
      );
    }
    return CandidateGoals(
      calorieGoal: await fallbackCalorieGoal(),
      sodiumGoal: prior?.sodiumGoal,
      trackedDay: null,
    );
  }
}
