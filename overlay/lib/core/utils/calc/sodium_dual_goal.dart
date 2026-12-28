import 'dart:ui' show Locale;

import 'package:opennutritracker/core/utils/calc/budget_engine.dart'
    show BudgetDataState;

import 'package:opennutritracker/core/l10n/ui_text.dart';

/// Personal sodium goal shown SIDE BY SIDE with the public line
/// (stage-13, fix15).
///
/// The public judgement never changes: sodium strictly below
/// 2000 mg/day (WHO), the same rule the budget engine, the diary
/// panel, the 守线 panel and the add-time warning already judge
/// by. A personal goal (Settings → Nutrient goals, stored on the
/// day it was saved for) is an additional, stricter-or-looser
/// reference the user set for themselves — before fix15 saving
/// e.g. 1900 mg changed nothing visible: the diary/守线 rows
/// still read only against 2000 and the settings text claimed
/// the personal goal "replaces it on screen", so 1950 mg read as
/// simply fine although it is 50 mg over the user's own goal.
///
/// Semantics, kept distinct on purpose:
///  * personal goal is a ≤ goal: exactly at it is 恰达、未超，
///    only above it is 超个人目标 X mg;
///  * public line is strict <: exactly 2000 mg already fails it
///    （恰达 2000，不满足严格上限）, above it is 已跨公共线.
/// The two relations are computed independently, so a personal
/// goal above 2000 (e.g. 2300) words 2100 mg as 已跨公共线、
/// 未超个人目标 — neither line ever borrows the other's verdict,
/// and the engine's status/alarm judgement is untouched.

/// Public sodium line: strictly below this many mg/day.
const double publicSodiumLimitMg = 2000;

/// Whether a stored personal goal is usable for display: a
/// finite positive number. Null / 0 / negative / non-finite is
/// "not customised" and shows no dual line at all.
bool hasPersonalSodiumGoal(double? personalMg) =>
    personalMg != null && personalMg.isFinite && personalMg > 0;

enum SodiumPersonalRelation { under, atGoal, over }

enum SodiumPublicRelation { under, atStrictLine, over }

/// Both relations for one day total, computed independently.
class SodiumDualGoalAssessment {
  final double totalMg;
  final double personalMg;
  const SodiumDualGoalAssessment({
    required this.totalMg,
    required this.personalMg,
  });

  SodiumPersonalRelation get personalRelation => totalMg > personalMg
      ? SodiumPersonalRelation.over
      : totalMg == personalMg
      ? SodiumPersonalRelation.atGoal
      : SodiumPersonalRelation.under;

  SodiumPublicRelation get publicRelation => totalMg > publicSodiumLimitMg
      ? SodiumPublicRelation.over
      : totalMg == publicSodiumLimitMg
      ? SodiumPublicRelation.atStrictLine
      : SodiumPublicRelation.under;

  /// True once the strict public line is failed (at or above).
  bool get publicCrossed => publicRelation != SodiumPublicRelation.under;

  bool get personalOver => personalRelation == SodiumPersonalRelation.over;
}

/// Assess [totalMg] against [personalMg]; null when there is no
/// usable personal goal or the total is not a real number, so
/// callers simply show no dual line (history days without their
/// own stored goal stay exactly as they were).
SodiumDualGoalAssessment? assessSodiumDualGoal({
  required double totalMg,
  required double? personalMg,
}) {
  if (!hasPersonalSodiumGoal(personalMg)) return null;
  if (!totalMg.isFinite || totalMg < 0) return null;
  return SodiumDualGoalAssessment(totalMg: totalMg, personalMg: personalMg!);
}

String _fmt(double v) =>
    v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

/// The side-by-side line, e.g. (personal 1900, total 1950):
/// `个人目标 1900mg：超个人目标 50mg；公共上限 <2000mg：未跨公共线（距线 50mg）`.
///
/// [projected] prefixes 加入这份后 for the add-time （选餐） prompt,
/// where [totalMg] is the day total after the candidate portion.
/// [estimateMg] > 0 appends the estimate-inclusive total so a
/// measured-only 未超 never hides an estimate crossing.
/// [incomplete] marks the total as a known lower bound (records
/// missing sodium), so 未超 is not read as a promise.
String? sodiumDualGoalText(
  Locale locale, {
  required double totalMg,
  required double? personalMg,
  bool projected = false,
  double estimateMg = 0,
  bool incomplete = false,
}) {
  final a = assessSodiumDualGoal(totalMg: totalMg, personalMg: personalMg);
  if (a == null) return null;
  final personal = _fmt(a.personalMg);
  final personalDiff = _fmt((a.totalMg - a.personalMg).abs());
  final publicDiff = _fmt((a.totalMg - publicSodiumLimitMg).abs());
  final personalPart = switch (a.personalRelation) {
    SodiumPersonalRelation.over => uiText(
      locale,
      zh: '个人目标 ${personal}mg：超个人目标 ${personalDiff}mg',
      hant: '個人目標 ${personal}mg：超個人目標 ${personalDiff}mg',
      es: 'objetivo personal $personal mg: $personalDiff mg por encima',
      en: 'personal goal $personal mg: $personalDiff mg over it',
    ),
    SodiumPersonalRelation.atGoal => uiText(
      locale,
      zh: '个人目标 ${personal}mg：恰达个人目标，未超',
      hant: '個人目標 ${personal}mg：恰達個人目標，未超',
      es: 'objetivo personal $personal mg: justo en el objetivo, sin pasarlo',
      en: 'personal goal $personal mg: exactly at it, not over',
    ),
    SodiumPersonalRelation.under => uiText(
      locale,
      zh: '个人目标 ${personal}mg：未超个人目标（还差 ${personalDiff}mg）',
      hant: '個人目標 ${personal}mg：未超個人目標（還差 ${personalDiff}mg）',
      es: 'objetivo personal $personal mg: sin pasarlo (faltan $personalDiff mg)',
      en: 'personal goal $personal mg: not over it ($personalDiff mg to go)',
    ),
  };
  final publicPart = switch (a.publicRelation) {
    SodiumPublicRelation.over => uiText(
      locale,
      zh: '公共上限 <2000mg：已跨公共线（超线 ${publicDiff}mg）',
      hant: '公共上限 <2000mg：已跨公共線（超線 ${publicDiff}mg）',
      es: 'límite público <2000 mg: línea pública cruzada ($publicDiff mg por encima)',
      en: 'public limit <2000 mg: public line crossed ($publicDiff mg over)',
    ),
    SodiumPublicRelation.atStrictLine => uiText(
      locale,
      zh: '公共上限 <2000mg：恰达 2000mg，不满足严格上限（已跨公共线）',
      hant: '公共上限 <2000mg：恰達 2000mg，不滿足嚴格上限（已跨公共線）',
      es: 'límite público <2000 mg: justo en 2000 mg, no cumple el límite estricto (línea cruzada)',
      en: 'public limit <2000 mg: exactly 2000 mg does not satisfy the strict limit (line crossed)',
    ),
    SodiumPublicRelation.under => uiText(
      locale,
      zh: '公共上限 <2000mg：未跨公共线（距线 ${publicDiff}mg）',
      hant: '公共上限 <2000mg：未跨公共線（距線 ${publicDiff}mg）',
      es: 'límite público <2000 mg: línea pública sin cruzar ($publicDiff mg hasta la línea)',
      en: 'public limit <2000 mg: public line not crossed ($publicDiff mg to the line)',
    ),
  };
  final sep = locale.languageCode == 'zh' ? '；' : '; ';
  var text = '$personalPart$sep$publicPart';
  if (projected) {
    text =
        '${uiText(locale, zh: '加入这份后', hant: '加入這份後', es: 'Con esta porción', en: 'With this portion')}${locale.languageCode == 'zh' ? '：' : ': '}$text';
  }
  if (estimateMg > 0 && estimateMg.isFinite) {
    final combined = _fmt(totalMg + estimateMg);
    text += uiText(
      locale,
      zh: '（实测口径；含估算约 ${combined}mg）',
      hant: '（實測口徑；含估算約 ${combined}mg）',
      es: ' (medido; con estimaciones, unos $combined mg)',
      en: ' (measured; about $combined mg including estimates)',
    );
  }
  if (incomplete) {
    text += uiText(
      locale,
      zh: '（已知量，另有记录缺钠，实际可能更高）',
      hant: '（已知量，另有記錄缺鈉，實際可能更高）',
      es: ' (cantidad conocida; hay registros sin sodio, puede ser más)',
      en: ' (known amount; some records lack sodium, may be higher)',
    );
  }
  return text;
}

/// Whether the side-by-side personal/public line may show for a
/// sodium row (fix16, one condition for diary + 守线 panels so the
/// two can never disagree): daily window only (a week sum must
/// not compare against a daily goal), and unknown / no-record /
/// not-applicable rows keep their 暂无法评估/未知 headline with
/// no dual verdict. A usable personal goal is still required —
/// [sodiumDualGoalText] returns null without one.
bool shouldShowSodiumDualLine({
  required String nutrientId,
  required bool weekly,
  required BudgetDataState dataState,
}) =>
    nutrientId == 'sodium' &&
    !weekly &&
    dataState != BudgetDataState.noRecords &&
    dataState != BudgetDataState.notApplicable &&
    dataState != BudgetDataState.unknown;
