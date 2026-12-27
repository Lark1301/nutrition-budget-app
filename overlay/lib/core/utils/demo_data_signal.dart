import 'package:flutter/foundation.dart';

/// Demo-mode exit signal (BUILD-14 P1-B): the first real record
/// clears the persisted isDemoData flag and the banner must
/// disappear in place, without wiping the demo rows (the user
/// may still want to inspect/delete them; the banner's own
/// "set up your profile" flow remains the wipe path).
class DemoDataSignal {
  DemoDataSignal._();

  /// Set to false when the flag is cleared by a real record.
  /// MainScreen listens and hides the banner immediately.
  static final ValueNotifier<bool?> cleared = ValueNotifier<bool?>(null);

  static void notifyCleared() => cleared.value = false;
}

/// Clears the demo flag if set. Returns whether it cleared.
/// Demo rows are deliberately left untouched.
Future<bool> clearDemoDataFlag({
  required Future<bool> Function() readIsDemoData,
  required Future<void> Function(bool) writeIsDemoData,
}) async {
  if (!await readIsDemoData()) return false;
  await writeIsDemoData(false);
  DemoDataSignal.notifyCleared();
  return true;
}
