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

Future<bool> loadSoftReferenceJudgement() async {
  try {
    final prefs = await SharedPreferences.getInstance().timeout(
      const Duration(seconds: 3),
    );
    return prefs.getBool(softReferenceJudgementKey) ?? false;
  } catch (_) {
    return false;
  }
}

Future<void> saveSoftReferenceJudgement(bool enabled) async {
  try {
    final prefs = await SharedPreferences.getInstance().timeout(
      const Duration(seconds: 3),
    );
    await prefs.setBool(softReferenceJudgementKey, enabled);
  } catch (_) {
    // Best effort: the in-screen state already reflects the tap;
    // a failed write simply keeps the default-off behaviour.
  }
}
