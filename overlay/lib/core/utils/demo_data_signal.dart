import 'package:flutter/foundation.dart';

/// Demo-mode exit signal: leaving sample data (banner exit or
/// the first real record, P0-01) clears the persisted
/// isDemoData flag and the banner must disappear in place. The
/// sample rows themselves are cleared by the demo registry
/// (demo/demo_registry.dart) before the flag flips, so totals,
/// trends, recent/frequent lists and exports never mix sample
/// and real rows.
class DemoDataSignal {
  DemoDataSignal._();

  /// Set to false when the flag is cleared by a real record.
  /// MainScreen listens and hides the banner immediately.
  static final ValueNotifier<bool?> cleared = ValueNotifier<bool?>(null);

  static void notifyCleared() => cleared.value = false;
}

/// Clears the demo flag if set. Returns whether it cleared.
/// Flag only — row clearing is the registry's job; this remains
/// for paths that have already handled the rows.
Future<bool> clearDemoDataFlag({
  required Future<bool> Function() readIsDemoData,
  required Future<void> Function(bool) writeIsDemoData,
}) async {
  if (!await readIsDemoData()) return false;
  await writeIsDemoData(false);
  DemoDataSignal.notifyCleared();
  return true;
}
