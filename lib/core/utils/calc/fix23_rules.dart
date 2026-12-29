/// fix23 rules (GY 2026-12-28 rulings): weight-history lock,
/// diff display precision, caffeine same-meal accumulation,
/// zinc phytate tiers, detection-limit intervals.
/// Pure functions, unit-tested; wiring lives in panel /
/// ul_warning / entry form.

/// Weight locked to [day]: latest log entry on/before that day.
/// Returns (kg, logDate) or null when no entry qualifies —
/// caller falls back to profile weight and labels it as such.
(double, DateTime)? weightForDay(
  Iterable<({DateTime date, double kg})> entries,
  DateTime day,
) {
  final anchor = DateTime(day.year, day.month, day.day);
  (double, DateTime)? best;
  for (final e in entries) {
    if (!e.kg.isFinite || e.kg <= 0) continue;
    final d = DateTime(e.date.year, e.date.month, e.date.day);
    if (d.isAfter(anchor)) continue;
    if (best == null || d.isAfter(best.$2)) best = (e.kg, d);
  }
  return best;
}

/// fix25: shared locked-weight resolution for every panel /
/// warning surface (GY 2026-12-28 11:55 ruling: historical day
/// locks to that day's weight; no update -> profile weight).
/// Returns (kg, zh label naming the adopted weight and date).
(double?, String) resolveLockedWeight({
  required Iterable<({DateTime date, double kg})> entries,
  required DateTime day,
  required double profileKg,
}) {
  final locked = weightForDay(entries, day);
  if (locked != null) {
    final d = locked.$2;
    final ds =
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    return (locked.$1, '体重 ${locked.$1.toStringAsFixed(1)}kg（$ds 记录，当日锁定）');
  }
  // fix26.13 H7: logs exist but all after [day] — current profile
  // weight must not backfill history; pending, no verdict basis.
  final hasValidLog = entries.any((e) => e.kg.isFinite && e.kg > 0);
  if (hasValidLog) {
    return (null, '缺该日及以前体重记录，周参考待核（不以当前资料体重回算）');
  }
  // No logs at all (legacy/import): profile fallback, labelled;
  // invalid profile weight is truly no weight (H0).
  if (!profileKg.isFinite || profileKg <= 0) {
    return (null, '缺体重，周参考待核');
  }
  return (profileKg, '体重 ${profileKg.toStringAsFixed(1)}kg（资料，无体重记录）');
}

/// Difference text following the raw values' display precision:
/// both sides rounded to [decimals] first, diff is their
/// difference, so displayed figures always reconcile
/// (3301-2720=581, never 580 from raw subtraction).
String diffDisplayText(double a, double b, {int decimals = 0}) {
  final fa = double.parse(a.toStringAsFixed(decimals));
  final fb = double.parse(b.toStringAsFixed(decimals));
  final diff = fa - fb;
  return diff.toStringAsFixed(decimals);
}

/// Caffeine same-meal cumulative (mg): existing same-meal +
/// queued same-meal + candidate. Single-dose reference 200mg
/// applies to the cumulative, per GY ruling.
bool caffeineMealOverReference(double cumulativeMg) =>
    cumulativeMg.isFinite && cumulativeMg > 200;

/// EFSA zinc PRI phytate tiers (mg phytate/day -> PRI mg/day).
/// Unknown phytate: lowest tier, labelled possibly-underestimated.
({int tierPhytateMg, double priMg, bool unknown}) zincPhytateTier({
  required bool female,
  double? phytateMgPerDay,
}) {
  // Astra 2026-12-28 / EFSA: phytate 300/600/900/1200.
  const tiers = [300, 600, 900, 1200];
  const femalePri = [7.5, 9.3, 11.0, 12.7];
  const malePri = [9.4, 11.7, 14.0, 16.3];
  final pri = female ? femalePri : malePri;
  if (phytateMgPerDay == null ||
      !phytateMgPerDay.isFinite ||
      phytateMgPerDay < 0) {
    return (tierPhytateMg: tiers.first, priMg: pri.first, unknown: true);
  }
  var idx = 0;
  for (var i = 0; i < tiers.length; i++) {
    if (phytateMgPerDay >= tiers[i]) idx = i;
  }
  return (tierPhytateMg: tiers[idx], priMg: pri[idx], unknown: false);
}

/// Detection-limit interval parse: "<5" / "≤0.5" -> upper bound
/// (interval 0..upper). Null when not LOD spelling.
double? detectionLimitUpper(String text) {
  final raw = text.trim().replaceAll(',', '.').replaceAll(' ', '');
  if (!raw.startsWith('<') && !raw.startsWith('≤')) return null;
  final v = double.tryParse(raw.substring(1));
  if (v == null || !v.isFinite || v < 0) return null;
  return v;
}

/// Total range label for LOD-inclusive totals: [total] already
/// counts intervals at their upper bound (judgement caliber,
/// pending Astra review); lower = total - interval width.
String lodRangeText(
  double total,
  double intervalWidth,
  String unit, {
  bool upperOpen = false,
}) {
  if (intervalWidth <= 0) return '';
  return '（含检出限区间 '
      '${lodTotalIntervalText(total - intervalWidth, intervalWidth, unit, upperOpen: upperOpen)}，'
      '下界定冲突、上界排除，中点不放行）';
}

/// fix26.5: THE single wording for partial-known / interval
/// amounts. Every surface (daily, weekly, diary header, percent
/// label) goes through here so 已知至少/区间 phrasing cannot
/// drift between pages again.
/// fix26.6 THE interval semantics: total = [measured, measured+LOD
/// width). Pure measured (width 0) is a point; pure LOD measured=0.
/// Never pair [0,upper) with 已知至少 upper (upper is excluded).
String lodTotalIntervalText(
  double measured,
  double width,
  String unit, {
  bool upperOpen = false,
}) {
  String fmt(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
  if (width <= 0) return '${fmt(measured)}$unit';
  return '[${fmt(measured < 0 ? 0 : measured)}, '
      '${fmt(measured + width)}${upperOpen ? ')' : ']'}$unit';
}

String knownAtLeastText(String amountWithUnit) => '已知至少 $amountWithUnit';
String knownAtLeastPrefix() => '已知至少';
String lodIntervalNoteText() => '（含检出限区间，下界定冲突、上界排除，中点不放行）';

/// Import result counts by id: new vs duplicate-skipped
/// (upsert merge; duplicates overwrite same id, count unchanged).
({int added, int duplicates}) importResultCounts(
  Iterable<String> existingIds,
  Iterable<String> importedIds,
) {
  final existing = existingIds.toSet();
  var added = 0;
  var duplicates = 0;
  final seenImported = <String>{};
  for (final id in importedIds) {
    if (!seenImported.add(id)) {
      duplicates++;
    } else if (existing.contains(id)) {
      duplicates++;
    } else {
      added++;
    }
  }
  return (added: added, duplicates: duplicates);
}

/// Aggregate import counts across every dataset in a backup
/// (fix26.35, row17): each dataset contributes its own identity
/// space, so a backup holding only custom meals or recipes still
/// reports its real added/duplicate counts instead of the intake
/// count alone.
({int added, int duplicates}) importResultCountsForDatasets(
  Iterable<({Iterable<String> existing, Iterable<String> imported})> datasets,
) {
  var added = 0;
  var duplicates = 0;
  for (final dataset in datasets) {
    final counts = importResultCounts(dataset.existing, dataset.imported);
    added += counts.added;
    duplicates += counts.duplicates;
  }
  return (added: added, duplicates: duplicates);
}

/// Import result labels: explicit added / duplicate counts in all
/// four shipped languages, with no-growth wording when everything
/// was duplicate. Before fix26.35 only Simplified Chinese and
/// English carried the counts; Traditional Chinese and Spanish
/// showed the file's row counts, so a second import of the same
/// backup still read as if its rows had been added again.
String importResultLabelZh(int added, int duplicates) => added == 0
    ? '新增 0 条，跳过重复 $duplicates 条，记录条数不增'
    : '新增 $added 条，跳过重复 $duplicates 条';

String importResultLabelHant(int added, int duplicates) => added == 0
    ? '新增 0 條，略過重複 $duplicates 條，記錄條數不增'
    : '新增 $added 條，略過重複 $duplicates 條';

String importResultLabelEs(int added, int duplicates) => added == 0
    ? '0 añadidos, $duplicates duplicados omitidos, sin aumento de registros'
    : '$added añadidos, $duplicates duplicados omitidos';

String importResultLabelEn(int added, int duplicates) => added == 0
    ? '0 added, $duplicates duplicates skipped, record count unchanged'
    : '$added added, $duplicates duplicates skipped';

/// LOD interval judgement (Astra): lower bound decides definite
/// conflict, upper bound decides exclusion, midpoint never
/// releases. [strict] = x < T rule; else x <= T.
enum LodJudgement { definiteConflict, excluded, possibleConflict }

LodJudgement lodJudgement({
  required double lower,
  required double upper,
  required bool upperOpen,
  required double threshold,
  required bool strict,
}) {
  if (strict) {
    if (lower >= threshold) return LodJudgement.definiteConflict;
    if (upper < threshold || (upper == threshold && upperOpen)) {
      return LodJudgement.excluded;
    }
    return LodJudgement.possibleConflict;
  }
  if (lower > threshold) return LodJudgement.definiteConflict;
  if (upper <= threshold) return LodJudgement.excluded;
  return LodJudgement.possibleConflict;
}

/// 5-MTHF / folate (Astra): T4 DFE = N + 1.7F + 1.7G + kS,
/// k=2.0 when supplement 5-MTHF daily S>=400 else 1.7 (whole
/// group). T2 UL occupancy = F+G+S (natural excluded).
({double dfe, double ulOccupancy}) folateAstra({
  required double natural,
  required double folicAcid,
  required double fortified5Mthf,
  required double supplement5Mthf,
}) {
  final k = supplement5Mthf >= 400 ? 2.0 : 1.7;
  return (
    dfe: natural + 1.7 * folicAcid + 1.7 * fortified5Mthf + k * supplement5Mthf,
    ulOccupancy: folicAcid + fortified5Mthf + supplement5Mthf,
  );
}

/// Supplemental DHA screening (Astra): per source, counts only
/// when DHA>0 and pure-DHA proven or EPA/DHA < 0.3 strictly.
/// Returns counted DHA mg, or null =专项待核.
double? dhaScreenedMg({
  required double dhaMg,
  double? epaMg,
  bool pureDhaProven = false,
}) {
  if (dhaMg <= 0) return 0;
  if (pureDhaProven) return dhaMg;
  if (epaMg == null) return null;
  return 10 * epaMg < 3 * dhaMg ? dhaMg : 0;
}

/// Beta-carotene RE (Astra/EFSA): food beta-carotene ug / 6.
/// Generic carotenoids never use this.
double betaCaroteneRe(double betaCaroteneUg) => betaCaroteneUg / 6;
