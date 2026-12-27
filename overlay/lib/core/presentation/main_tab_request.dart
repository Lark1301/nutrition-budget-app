import 'package:flutter/foundation.dart';

/// Cross-route request to switch the MainScreen bottom tab
/// (BUILD 20261226-11): after adding food the flow pops back to the
/// main route, which keeps whatever tab it was left on — adding
/// from the budget （守线） page via the centre FAB therefore
/// landed back on the budget page instead of the diary where the
/// entry now sits. Add flows set [request] to [diaryTabIndex]
/// before popping; MainScreen listens and switches.
///
/// P1-09: the request can also carry the day the entry was
/// logged to ([diaryDayRequest]). Quick Add used to rebuild the
/// main route (pushNamedAndRemoveUntil), which recreated the
/// diary on today even when the entry went to a picked past
/// day; it now pops back to the existing main route and asks
/// the diary to open on the entry's day.
///
/// NOTE: the MainScreen listener half is intentionally not in this
/// batch (another change owns main_screen.dart's bottom bar). Until
/// it lands, setting the request is a harmless no-op. The listener
/// to add in `_MainScreenState.initState`/`dispose`:
///
/// ```dart
/// MainTabRequest.request.addListener(_onTabRequest);
/// // dispose: MainTabRequest.request.removeListener(_onTabRequest);
/// void _onTabRequest() {
///   final index = MainTabRequest.request.value;
///   if (index == null || !mounted) return;
///   MainTabRequest.request.value = null;
///   _setPage(index);
/// }
/// ```
class MainTabRequest {
  MainTabRequest._();

  /// Bottom-bar indices, mirroring MainScreen's constants.
  static const int levelsTabIndex = 0;
  static const int diaryTabIndex = 1;

  static final ValueNotifier<int?> request = ValueNotifier<int?>(null);

  /// Day the diary should open on when it next consumes a tab
  /// request (P1-09): the day the just-saved entry belongs to.
  /// Null = keep whatever day the diary already shows.
  static final ValueNotifier<DateTime?> diaryDayRequest =
      ValueNotifier<DateTime?>(null);

  static void requestDiaryTab({DateTime? day}) {
    if (day != null) {
      diaryDayRequest.value = DateTime(day.year, day.month, day.day);
    }
    request.value = diaryTabIndex;
  }

  /// Take the pending diary day, clearing it so a later tab
  /// switch never re-applies a stale day.
  static DateTime? consumeDiaryDay() {
    final day = diaryDayRequest.value;
    diaryDayRequest.value = null;
    return day;
  }
}

/// The diary's picked-date value for a requested [day] (P1-09):
/// null while the requested day is the logical [today] (the
/// diary then follows today as it moves), the date label
/// otherwise (a picked day stays picked).
DateTime? resolveDiaryPickedDate(DateTime day, DateTime today) {
  final label = DateTime(day.year, day.month, day.day);
  final todayLabel = DateTime(today.year, today.month, today.day);
  return label == todayLabel ? null : label;
}
