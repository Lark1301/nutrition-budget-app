import 'package:flutter/foundation.dart';

/// Cross-route request to switch the MainScreen bottom tab
/// (BUILD 20261226-11): after adding food the flow pops back to the
/// main route, which keeps whatever tab it was left on — adding
/// from the budget （七级/预算） page via the centre FAB therefore
/// landed back on the budget page instead of the diary where the
/// entry now sits. Add flows set [request] to [diaryTabIndex]
/// before popping; MainScreen listens and switches.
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

  static void requestDiaryTab() => request.value = diaryTabIndex;
}
