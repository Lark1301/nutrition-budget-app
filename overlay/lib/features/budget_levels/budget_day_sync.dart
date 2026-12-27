/// Which day the budget （守线） page shows
/// (BUILD 20261226-11): it used to pin itself to the logical today
/// while the diary calendar could be sitting on another day, so
/// picking the 25th in the diary and switching tabs still showed
/// the 26th's numbers with no explanation. The page now follows
/// the diary's selected day — the day CalendarDayBloc last loaded
/// ([diarySelectedDay]) — and only falls back to the logical
/// [today] before the diary has loaded anything (cold start on
/// this tab). Pure logic so a test locks the precedence.
DateTime resolveBudgetPageDay({
  required DateTime? diarySelectedDay,
  required DateTime today,
}) {
  final selected = diarySelectedDay;
  if (selected == null) return DateTime(today.year, today.month, today.day);
  return DateTime(selected.year, selected.month, selected.day);
}

/// Noon on [day]'s calendar date (BUILD-14). Add-entry points pass
/// a moment, not a bare date label: midnight of the selected day
/// rolls into the *previous* logical day whenever a day-start
/// offset is configured (00:00 is before a 04:00 boundary), so an
/// entry added to the selected day was filed a day early. Noon
/// stays inside the selected calendar date for any sane offset
/// (< 12 h) without touching `addIntake` itself.
DateTime noonOfDay(DateTime day) => DateTime(day.year, day.month, day.day, 12);

/// The moment an add entry (FAB, recipe log, …) should log to
/// (BUILD-14): the diary's selected day when there is one, else
/// the logical [today] — the same precedence as
/// [resolveBudgetPageDay] — composed at noon, see [noonOfDay].
/// Before this the FAB hardcoded `DateTime.now()`, so picking a
/// past day in the diary and tapping + still logged to today.
DateTime resolveAddTargetMoment({
  required DateTime? diarySelectedDay,
  required DateTime today,
}) => noonOfDay(
  resolveBudgetPageDay(diarySelectedDay: diarySelectedDay, today: today),
);
