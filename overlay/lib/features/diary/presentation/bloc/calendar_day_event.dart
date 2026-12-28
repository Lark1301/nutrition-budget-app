part of 'calendar_day_bloc.dart';

abstract class CalendarDayEvent extends Equatable {
  const CalendarDayEvent();
}

class LoadCalendarDayEvent extends CalendarDayEvent {
  final DateTime day;

  const LoadCalendarDayEvent(this.day);

  @override
  List<Object?> get props => [];
}

class RefreshCalendarDayEvent extends CalendarDayEvent {
  const RefreshCalendarDayEvent();

  @override
  List<Object?> get props => [];
}

/// Forget the selected day entirely (fix20 R036): a profile switch
/// (or onboarding completion for a new profile) must not carry the
/// outgoing profile's picked day into the new one. The diary page
/// is recreated on today, but this bloc is a locator singleton, so
/// without a reset its [CalendarDayBloc.currentDay] still named the
/// old profile's day — the calendar showed today while the add
/// entry (FAB, budget page, recipe log) targeted the stale day
/// （补记12月2日 under a 12月28日 diary). After a reset the diary
/// reloads its own selected day (today) and add entries fall back
/// to the logical today until it does.
class ResetCalendarDayEvent extends CalendarDayEvent {
  const ResetCalendarDayEvent();

  @override
  List<Object?> get props => [];
}
