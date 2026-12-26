/// Which day the budget （七级/预算） page shows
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
