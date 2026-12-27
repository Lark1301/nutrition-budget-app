part of 'calendar_day_bloc.dart';

abstract class CalendarDayState extends Equatable {
  const CalendarDayState();
}

class CalendarDayInitial extends CalendarDayState {
  @override
  List<Object> get props => [];
}

class CalendarDayLoading extends CalendarDayState {
  @override
  List<Object?> get props => [];
}

class CalendarDayLoaded extends CalendarDayState {
  /// The day this state was loaded for (midnight label). Carried
  /// explicitly (BUILD 20261226-11) so followers like the budget
  /// page can sync to the diary's selected day even when the day
  /// has no tracked-day row yet; null only in hand-built states.
  final DateTime? day;
  final TrackedDayEntity? trackedDayEntity;
  final List<UserActivityEntity> userActivityList;
  final List<IntakeEntity> breakfastIntakeList;
  final List<IntakeEntity> lunchIntakeList;
  final List<IntakeEntity> dinnerIntakeList;
  final List<IntakeEntity> snackIntakeList;
  final List<IntakeEntity> supplementIntakeList;
  // #150: per-meal recommended kcal targets for this calendar day.
  // 0 means no daily goal exists for this day, in which case the diary
  // view simply omits the target portion of the section header.
  final double breakfastKcalTarget;
  final double lunchKcalTarget;
  final double dinnerKcalTarget;
  final double snackKcalTarget;
  // #150 follow-up: per-meal share percentages. A 0% share hides the section
  // while it is empty so OMAD / two-meal users don't see meal slots they've
  // explicitly opted out of (one with intakes still shows, #1305).
  final int breakfastSharePct;
  final int lunchSharePct;
  final int dinnerSharePct;
  final int snackSharePct;
  // Persisted per-meal sort preference, keyed by meal type string
  // (breakfast / lunch / dinner / snack) and valued by DiarySortType index.
  // Null when the user has never picked a sort, in which case the diary
  // falls back to DiarySortType.timeAdded.
  final Map<String, int>? diarySortPreferences;

  const CalendarDayLoaded(
    this.trackedDayEntity,
    this.userActivityList,
    this.breakfastIntakeList,
    this.lunchIntakeList,
    this.dinnerIntakeList,
    this.snackIntakeList,
    this.breakfastKcalTarget,
    this.lunchKcalTarget,
    this.dinnerKcalTarget,
    this.snackKcalTarget,
    this.breakfastSharePct,
    this.lunchSharePct,
    this.dinnerSharePct,
    this.snackSharePct, {
    this.diarySortPreferences,
    this.supplementIntakeList = const [],
    this.day,
  });

  // The intake/activity lists belong in props: without them two
  // Loaded states that differ only in their entries compare equal,
  // and a fresh load racing a stale one (trash delete/undo, cross-meal
  // drag each queue several reloads) can be deduped away by the bloc,
  // leaving the Diary showing the pre-undo/pre-move entries while the
  // store already holds the restored/moved row (2026-12-26 audit).
  @override
  List<Object?> get props => [
    day,
    trackedDayEntity,
    userActivityList,
    breakfastIntakeList,
    lunchIntakeList,
    dinnerIntakeList,
    snackIntakeList,
    supplementIntakeList,
    breakfastKcalTarget,
    lunchKcalTarget,
    dinnerKcalTarget,
    snackKcalTarget,
    breakfastSharePct,
    lunchSharePct,
    dinnerSharePct,
    snackSharePct,
    diarySortPreferences,
  ];
}
