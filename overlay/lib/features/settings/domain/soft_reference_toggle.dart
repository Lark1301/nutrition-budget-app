import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Soft-reference judgement switch (P1-07).
///
/// Supplement vitamin C, choline and phosphorus carry external
/// (IOM) upper figures where EFSA set no UL. By default those
/// rows are view-only: the reference amount and progress show,
/// but nothing judges over/warning and no add-time warning fires.
/// Turning this switch on (Settings → Nutrients) makes the three
/// rows judge as soft caps, labelled with institution,
/// population and period; it never turns them into EFSA hard
/// limits. Protein's EFSA-derived soft cap is unaffected.
///
/// Stored in SharedPreferences like the disclaimer consent flag:
/// a display/judgement preference, not a storage-structure
/// change, and absent = off (the default every existing install
/// gets). Read failures fall back to off — a broken preference
/// read must never silently start judging by an external figure.
const String softReferenceJudgementKey = 'soft_reference_judgement_v1';

/// R049: live value of the switch. Panels listen and reload the
/// moment it flips instead of serving the state they loaded at
/// first build until a day change / restart.
final ValueNotifier<bool> softReferenceJudgementNotifier =
    ValueNotifier<bool>(false);

Future<bool> loadSoftReferenceJudgement() async {
  try {
    final prefs = await SharedPreferences.getInstance().timeout(
      const Duration(seconds: 3),
    );
    final value = prefs.getBool(softReferenceJudgementKey) ?? false;
    softReferenceJudgementNotifier.value = value;
    return value;
  } catch (_) {
    return false;
  }
}

/// Returns whether the write landed; callers revert the switch
/// and tell the user on false instead of silently keeping the
/// tapped state (R049).
Future<bool> saveSoftReferenceJudgement(bool enabled) async {
  try {
    final prefs = await SharedPreferences.getInstance().timeout(
      const Duration(seconds: 3),
    );
    final ok = await prefs.setBool(softReferenceJudgementKey, enabled);
    if (ok) softReferenceJudgementNotifier.value = enabled;
    return ok;
  } catch (_) {
    return false;
  }
}
