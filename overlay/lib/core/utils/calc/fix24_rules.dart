/// fix24 rules (Astra/GY 2026-12-28): 5-MTHF adapter synthesis,
/// beta-carotene T4, supplemental DHA screening, vitamin E free
/// alpha UL, caffeine meal-event grouping, LOD open/closed
/// endpoints. Pure helpers; wiring lives in the intake adapter,
/// ul_warning and the entry form. Reuses fix23 folateAstra /
/// dhaScreenedMg / betaCaroteneRe / lodJudgement.
import 'fix23_rules.dart';

/// Extra-map key holding the meal-event id (epoch minutes as a
/// double, exact below 2^53) stamped on the intake's meal
/// snapshot at log time. Old records have no marker: grouping
/// falls back to same IntakeType (legacy, fix23 behaviour).
const String caffeineEventExtraKey = 'caffeineEventMin';

/// LOD endpoint markers: extra['lod:<id>'] = interval width
/// (fix23); extra['lodOpen:<id>'] = 1 when the printed bound
/// was "<X" (open upper end), absent/0 for "≤X" (closed).
/// Old records carry only the width: read as closed (the
/// conservative reading for exclusion, see lodJudgement).
String lodOpenExtraKey(String nutrientId) => 'lodOpen:$nutrientId';

bool lodUpperOpen(Map<String, double>? extra, String nutrientId) =>
    (extra?[lodOpenExtraKey(nutrientId)] ?? 0) > 0;

/// Parse "<X" (open) / "≤X" (closed) detection-limit spelling.
/// Null when not LOD spelling.
({double upper, bool open})? detectionLimitParse(String text) {
  final raw = text.trim().replaceAll(',', '.').replaceAll(' ', '');
  final open = raw.startsWith('<');
  if (!open && !raw.startsWith('≤')) return null;
  final v = double.tryParse(raw.substring(1));
  if (v == null || !v.isFinite || v < 0) return null;
  return (upper: v, open: open);
}

/// Vitamin E UL amount for one record: the free alpha-tocopherol
/// figure when known. A supplement/fortified total without the
/// free-alpha split is form-insufficient (ester-inclusive total
/// overstates free alpha) -> null = 待核， never judged as known.
/// Food-source vitamin E is natural alpha-TE and counts as-is.
double? vitaminEFreeAlphaAmount({
  required double? totalVitaminE,
  required double? freeAlpha,
  required bool supplementOrFortified,
}) {
  if (freeAlpha != null && freeAlpha.isFinite) return freeAlpha;
  if (totalVitaminE == null || !totalVitaminE.isFinite) return null;
  return supplementOrFortified ? null : totalVitaminE;
}

/// Supplemental DHA for one source record: screened by the
/// per-source EPA/DHA < 0.3 rule (fix23 dhaScreenedMg).
/// Returns (countedMg, pending): pending = DHA present but EPA
/// unknown, so the专项 cannot judge this source yet （待核）.
/// Food-source DHA never enters the supplemental专项.
({double? countedMg, bool pending}) supplementalDhaForRecord({
  required double? dhaMg,
  required double? epaMg,
  required bool supplementOrFortified,
}) {
  if (!supplementOrFortified) return (countedMg: null, pending: false);
  if (dhaMg == null || !dhaMg.isFinite) {
    return (countedMg: null, pending: false);
  }
  final screened = dhaScreenedMg(dhaMg: dhaMg, epaMg: epaMg);
  if (screened == null) return (countedMg: null, pending: true);
  return (countedMg: screened, pending: false);
}

/// Folate day synthesis (Astra): given one record's parts and
/// the DAY total of supplement 5-MTHF S (the k tier is decided
/// by the whole day, S<400 -> k1.7, S>=400 -> k2.0), returns
/// (T4 DFE contribution, T2 UL occupancy F+G+S, dfePartial).
/// Natural folate N never occupies T2. dfePartial = some DFE
/// component unknown, so the contribution is a known floor.
({double? dfe, double? ulOccupancy, bool dfePartial}) folateRecordParts({
  required double? natural,
  required double? folicAcid,
  required double? fortified5Mthf,
  required double? supplement5Mthf,
  required double daySupplement5MthfTotal,
}) {
  final anyKnown =
      natural != null ||
      folicAcid != null ||
      fortified5Mthf != null ||
      supplement5Mthf != null;
  if (!anyKnown) return (dfe: null, ulOccupancy: null, dfePartial: false);
  final k = daySupplement5MthfTotal >= 400 ? 2.0 : 1.7;
  final dfe =
      (natural ?? 0) +
      1.7 * (folicAcid ?? 0) +
      1.7 * (fortified5Mthf ?? 0) +
      k * (supplement5Mthf ?? 0);
  final occupancyKnown =
      folicAcid != null || fortified5Mthf != null || supplement5Mthf != null;
  return (
    dfe: dfe,
    ulOccupancy: occupancyKnown
        ? (folicAcid ?? 0) + (fortified5Mthf ?? 0) + (supplement5Mthf ?? 0)
        : null,
    // Absent synthetic parts on a food record read as none
    // (labels state fortification); a fortified record whose
    // natural part is unknown is a floor only.
    dfePartial: fortified5Mthf != null && natural == null,
  );
}

/// Beta-carotene contribution to total vitamin A activity:
/// 6 µg food beta-carotene = 1 µg RE (T4 adequacy only, never
/// the T2 preformed UL).
double betaCaroteneReContribution(double? betaCaroteneUg) =>
    betaCaroteneUg == null || !betaCaroteneUg.isFinite
    ? 0
    : betaCaroteneRe(betaCaroteneUg);

/// Other provitamin A carotenoids (alpha-carotene,
/// beta-cryptoxanthin): 12 ug = 1 ug RE (EFSA), T4 only.
double otherProvitaminAReContribution(double? ug) =>
    ug == null || !ug.isFinite ? 0 : ug / 12;
