import 'dart:ui' show Locale;

import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/fix23_rules.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/core/utils/calc/sodium_dual_goal.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';

/// Add-time upper-limit warning (GY 2026-12-27, BUILD-13;
/// BUILD-14 P0 rework).
///
/// When a nutrient's total on the target day is already over its
/// upper bound, at/above 90% of it, or this portion would push it
/// over, and the food/supplement being added contains that
/// nutrient, the add screen shows a red line. Three states are
/// worded distinctly （已过量 / 已接近摄入上限 / 加本份将超摄入上限）,
/// and the day word follows the target day （今日 vs 该日）, since
/// adding now follows the diary's selected day. Reminder only —
/// never blocks adding.
///
/// BUILD-14: the warning total is measured + declared estimates
/// (values the user/AI marked 估算 on the entry), tracked
/// separately so the wording can say 估算含/含估算； an estimated
/// candidate amount can itself trigger the crosses state. The
/// 守线 panel's status judgement is untouched and stays
/// measured-only — this layer is advisory, so it errs early.
/// Library/category auto-estimates are deliberately NOT counted
/// here: they are guesses about unreported nutrients, and a red
/// line built on them would fire on foods that may contain none.
/// Queued tray items ([queuedIntakes]) count into the day total,
/// so the second helping warns before the tray is logged, not
/// after. Weekly-table caps that are daily rules scaled x7 are
/// checked as daily averages (upper / 7) against the target
/// day's total, so selenium/iodine/vitamin A spikes warn on the
/// day they happen. Weekly-CUMULATIVE contaminant caps
/// (methylmercury/cadmium TWI, A19/M15) are NOT divided by 7:
/// the preview sums the rolling 7 days ending on the target day
/// (priorWeekIntakes + target day + queued + candidate) against
/// the full weekly reference — 85µg already logged + 8µg
/// candidate crosses the 91µg/week line (70kg), while a lone
/// 14µg portion in an empty week does not warn merely for
/// passing the 13µg/day average.
///
/// BUILD-17 (salmon false alarm): percent-of-energy caps resolve
/// against the SELECTED DAY's plan ([planKcal], the diary header
/// calorieGoal), falling back to maintenance TDEE, then the
/// labelled 2000 kcal reference — never silently 2000 when a plan
/// exists. Before, the default 2000 kcal denominator capped
/// saturated fat at 22.2g, so a 25.3g day warned "already over"
/// for a 1g salmon portion although the plan cap was 36.7g.
///
/// Niacin: a supplement/fortified entry that only fills
/// `niacinNE` with no nicotinamide/nicotinic-acid split is
/// counted, in this warning layer only, as nicotinic acid
/// against its 10 mg cap (conservative: the form is unknown and
/// nicotinic acid is the form with the low cap). The parser
/// keeps 烟酸/niacin as NE on purpose — a food label's niacin is
/// mostly nicotinamide/tryptophan-derived and rewriting storage
/// would corrupt the NE floor judgement; only the warning
/// assumes the risky form, and only supplement-side.
enum UlWarningState {
  /// Day total already at/over the bound （已过量）.
  over,

  /// Day total at/above 90% of the bound and this portion does
  /// not cross it （已接近摄入上限）.
  near,

  /// Day total not yet over, but this portion crosses the bound
  /// （加本份将超摄入上限）. Checked BEFORE [near]: a day already
  /// at 90%+ whose portion pushes it over the line is a crossing,
  /// not merely near (P0-02: 1800mg + 100g bread at 4mg/g = 2200mg
  /// against the strict <2000mg sodium line).
  crosses,

  /// Day already over, candidate explicitly contains 0 of the
  /// nutrient: existing risk stays, this portion adds none
  /// (P0-02 three-state, fix14).
  overZeroCandidate,

  /// Day already over, candidate content unknown: cannot judge
  /// whether it adds risk — never worded as safe (P0-02).
  overUnknownCandidate,

  /// Single portion over the 200 mg single-dose caffeine
  /// reference while the day total is still under 400 mg.
  caffeineSingleDose,

  /// Sodium only (fix15): the portion takes the day over (or
  /// the day already sits over / near) the user's PERSONAL
  /// sodium goal while the public <2000 mg line is not itself
  /// near/crossed. Wording is the dual line （个人目标 beside
  /// 公共上限）, never 已过量 against the public bound. When the
  /// public line does warn, that state wins and the dual line
  /// rides along in its text instead.
  personalGoal,
}

/// Severity rank for dedup/sort, independent of enum declaration
/// order and of the order bounds are considered in: a crossing
/// always outranks near, an already-over day outranks both.
int ulWarningSeverity(UlWarningState state) => switch (state) {
  UlWarningState.over => 5,
  UlWarningState.overUnknownCandidate => 4,
  UlWarningState.crosses => 3,
  UlWarningState.personalGoal => 2,
  UlWarningState.caffeineSingleDose => 2,
  UlWarningState.near => 1,
  UlWarningState.overZeroCandidate => 0,
};

/// One candidate portion being added (a tray/bulk batch passes
/// several; their amounts sum for the crosses test).
typedef UlCandidate = ({MealEntity meal, double grams, bool isSupplement});

class UlWarning {
  final String nutrientId;
  final UlWarningState state;

  /// Candidate content is purely an estimate （估算含）, not measured.
  final bool candidateEstimated;

  /// A declared estimate participates anywhere in the numbers
  /// behind this warning (day total, queued tray, or candidate).
  final bool estimateInvolved;

  /// Niacin form was unspecified and counted as nicotinic acid.
  final bool niacinFormAssumed;

  /// The target day is (logical) today, so the wording says
  /// 今日； otherwise 该日.
  final bool targetIsToday;

  /// Day total before this portion: measured + declared
  /// estimates + queued tray items, in the cap's source scope.
  final double todayTotal;
  final double upperDaily;
  final double candidateAmount;

  /// Projected total split (fix18 C2): measured part and
  /// declared-estimate part of todayTotal + candidateAmount,
  /// so the wording can say 实测85+估算8 instead of a bare
  /// 估算含. Null on hand-built warnings (tests) — wording then
  /// falls back to the plain estimate label.
  final double? measuredTotal;
  final double? estimateTotal;

  /// Bound is strict (<, e.g. sodium <2000mg): reaching the line
  /// exactly already fails it, but must be worded 恰达/不满足严格
  /// 上限， never 高于 (P1-05 equality wording).
  final bool strictBound;

  /// Strength of the bound behind this warning (R048): official
  /// UL wording （将超上限/已过量） is only for
  /// [BudgetStrength.official]; a safe level (iron/manganese/
  /// fluoride) reads 高于安全摄入水平需复核， a reference value
  /// 高于参考值， a soft limit 高于软参考. Null on hand-built
  /// warnings (tests) keeps the legacy official wording.
  final BudgetStrength? upperStrength;

  /// External soft reference (P1-07): only ever warned when the
  /// user turned soft-reference judgement on; wording labels it
  /// as an IOM soft reference, never an EFSA hard limit.
  final bool softReference;

  /// Weekly-cumulative contaminant cap (A19/M15): [todayTotal]
  /// is the rolling-7-day total before this portion and
  /// [upperDaily] the full weekly reference, so wording says
  /// 近7天累计/周参考， never 当日/全天.
  final bool weeklyCumulative;

  /// Sodium only (fix15): target day's personal sodium goal.
  /// When set, [text] always carries the dual line （个人目标
  /// beside 公共 <2000) for the projected total, whatever state
  /// fired; public judgement itself is unchanged.
  final double? personalSodiumGoalMg;

  /// Candidate sodium content is known (incl. explicit 0), for
  /// the personalGoal state's 本份含0 / 含量未知 wording.
  final bool candidateKnown;

  /// fix26.30: same-meal cumulative caffeine (mg) behind a
  /// caffeineSingleDose warning; wording states this total,
  /// not the portion alone (120+120 read as portion 120 > 200).
  final double? caffeineMealCumulative;

  const UlWarning({
    required this.nutrientId,
    required this.state,
    required this.candidateEstimated,
    this.estimateInvolved = false,
    this.niacinFormAssumed = false,
    this.targetIsToday = true,
    required this.todayTotal,
    required this.upperDaily,
    required this.candidateAmount,
    this.measuredTotal,
    this.estimateTotal,
    this.strictBound = false,
    this.softReference = false,
    this.upperStrength,
    this.weeklyCumulative = false,
    this.personalSodiumGoalMg,
    this.candidateKnown = true,
    this.caffeineMealCumulative,
  });

  bool get alreadyOver => state == UlWarningState.over;

  /// Whole-day wording (Astra D-12, BUILD-17 fix): the old line
  /// ended in the fragment "该食物含请注意！" with no numbers.
  /// Every state now states the day total after adding this
  /// portion and the day's reference, e.g. 加入这份后，全天饱和
  /// 脂肪约 37.7 g，高于当日参考 36.7 g. Estimate involvement and
  /// the niacin-form caveat stay labelled.
  String text(Locale locale, {required bool isSupplement}) {
    final name = budgetNutrientName(locale, nutrientId);
    // R048: bound-strength wording. Null = official (legacy).
    final strength = upperStrength ?? BudgetStrength.official;
    final isSafeLevel = strength == BudgetStrength.safeLevel;
    // zh "may cross" fragment for estimate notes, per strength.
    String mayCrossZh(bool hant) => switch (strength) {
      BudgetStrength.official => hant ? '可能超上限' : '可能超上限',
      BudgetStrength.safeLevel => hant ? '可能高於安全水平' : '可能高于安全水平',
      BudgetStrength.reference => hant ? '可能高於參考值' : '可能高于参考值',
      BudgetStrength.softLimit => hant ? '可能高於軟參考' : '可能高于软参考',
    };
    // Fix15 dual line: projected total (day + this portion)
    // against personal goal AND public <2000, side by side.
    // fix26.40 (row21): two-layer estimate caliber, same as the
    // diary/守线 panels — the personal/public verdict reads the
    // MEASURED projected total, estimates ride along as a
    // labelled 含估算约 combined figure instead of silently
    // deciding 超个人目标. An unknown candidate marks the
    // projected total incomplete.
    final dualHasSplit =
        estimateInvolved &&
        measuredTotal != null &&
        estimateTotal != null &&
        estimateTotal! > 0;
    final dual = nutrientId == 'sodium'
        ? sodiumDualGoalText(
            locale,
            totalMg: dualHasSplit
                ? measuredTotal!
                : todayTotal + candidateAmount,
            personalMg: personalSodiumGoalMg,
            projected: true,
            estimateMg: dualHasSplit ? estimateTotal! : 0,
            incomplete: !candidateKnown,
          )
        : null;
    final dualSuffix = dual == null
        ? ''
        : locale.languageCode == 'zh'
        ? ' $dual。'
        : ' $dual.';
    // fix18 C2: measured+estimate split wording, shared by every
    // state that mentions estimates.
    String fmtSplit(double v) => v == v.roundToDouble() && v.abs() >= 100
        ? v.round().toString()
        : v.toStringAsFixed(1);
    final splitUnit = NutrientUnits.canonical[nutrientId] ?? '';
    final hasSplit =
        estimateInvolved &&
        measuredTotal != null &&
        estimateTotal != null &&
        estimateTotal! > 0;
    String splitNote({required bool crosses}) {
      if (!hasSplit) {
        return !estimateInvolved
            ? ''
            : locale.languageCode == 'zh'
            ? (crosses
                  ? (candidateEstimated
                        ? '（估算含，${mayCrossZh(isTraditionalChinese(locale))}）'
                        : '（含估算，${mayCrossZh(isTraditionalChinese(locale))}）')
                  : '（含估算）')
            : locale.languageCode == 'es'
            ? ' (incluye estimaciones)'
            : ' (includes estimates)';
      }
      final m = fmtSplit(measuredTotal!);
      final e = fmtSplit(estimateTotal!);
      if (locale.languageCode == 'zh') {
        final hant = isTraditionalChinese(locale);
        return crosses
            ? (hant
                  ? '（實測$m+估算$e $splitUnit，含估算${mayCrossZh(true)}）'
                  : '（实测$m+估算$e $splitUnit，含估算${mayCrossZh(false)}）')
            : (hant ? '（實測$m+估算$e $splitUnit）' : '（实测$m+估算$e $splitUnit）');
      }
      if (locale.languageCode == 'es') {
        return ' (medido $m + estimado $e $splitUnit)';
      }
      return ' (measured $m + estimated $e $splitUnit)';
    }

    if (state == UlWarningState.personalGoal && dual != null) {
      final estimateNote = splitNote(crosses: false);
      final candidateNote = candidateAmount > 0
          ? ''
          : candidateKnown
          ? (locale.languageCode == 'zh'
                ? '本份明确含钠 0，不增加此风险，可继续。'
                : locale.languageCode == 'es'
                ? 'Esta porción contiene explícitamente 0 de sodio y no añade este riesgo.'
                : 'This portion explicitly contains 0 sodium and adds none of this risk.')
          : (locale.languageCode == 'zh'
                ? '本份钠含量未知，不能判断是否增加风险，不等于安全。'
                : locale.languageCode == 'es'
                ? 'El sodio de esta porción es desconocido: no se puede juzgar si añade riesgo, no equivale a seguro.'
                : "This portion's sodium content is unknown — cannot judge whether it adds risk, which is not the same as safe.");
      final head = locale.languageCode == 'zh'
          ? '$name个人目标提示：$dual$estimateNote。'
          : locale.languageCode == 'es'
          ? 'Aviso de objetivo personal de $name: $dual$estimateNote.'
          : '$name personal-goal note: $dual$estimateNote.';
      return candidateNote.isEmpty ? head : '$head$candidateNote';
    }
    // P0-02 three-state + caffeine single-dose wording (fix14).
    if (state == UlWarningState.overZeroCandidate ||
        state == UlWarningState.overUnknownCandidate ||
        state == UlWarningState.caffeineSingleDose) {
      final unit0 = NutrientUnits.canonical[nutrientId] ?? '';
      String fmt0(double v) => v == v.roundToDouble() && v.abs() >= 100
          ? v.round().toString()
          : v.toStringAsFixed(1);
      final before0 = fmt0(todayTotal);
      final cap0 = fmt0(upperDaily);
      final cand0 = fmt0(caffeineMealCumulative ?? candidateAmount);
      final hant0 = locale.languageCode == 'zh' && isTraditionalChinese(locale);
      // fix25 equality: exactly at a strict bound is 恰达, never
      // 高于 (overZero/overUnknown branches included).
      final atLine0 = strictBound && (todayTotal - upperDaily).abs() < 1e-9;
      // R048 bound phrases for the already-over states.
      final overZh0 = atLine0
          ? (hant0 ? '恰達界限，不滿足嚴格上限' : '恰达界限，不满足严格上限')
          : switch (strength) {
              BudgetStrength.official => hant0 ? '已過量' : '已过量',
              BudgetStrength.safeLevel =>
                hant0 ? '已高於安全攝入水平，需複核' : '已高于安全摄入水平，需复核',
              BudgetStrength.reference => hant0 ? '已高於參考值' : '已高于参考值',
              BudgetStrength.softLimit => hant0 ? '已高於軟參考' : '已高于软参考',
            };
      final refZh0 = switch (strength) {
        BudgetStrength.official => hant0 ? '參考' : '参考',
        BudgetStrength.safeLevel => hant0 ? '安全攝入水平' : '安全摄入水平',
        BudgetStrength.reference => hant0 ? '參考值' : '参考值',
        BudgetStrength.softLimit => hant0 ? '軟參考' : '软参考',
      };
      final overEs0 = atLine0
          ? 'está justo en el límite estricto, sin superarlo'
          : switch (strength) {
              BudgetStrength.official => 'ya supera el límite',
              BudgetStrength.safeLevel =>
                'ya está sobre el nivel seguro de ingesta, conviene revisarlo',
              BudgetStrength.reference => 'ya supera el valor de referencia',
              BudgetStrength.softLimit => 'ya supera la referencia blanda',
            };
      final refEs0 = switch (strength) {
        BudgetStrength.official => 'referencia',
        BudgetStrength.safeLevel => 'nivel seguro de ingesta',
        BudgetStrength.reference => 'valor de referencia',
        BudgetStrength.softLimit => 'referencia blanda',
      };
      final overEn0 = atLine0
          ? 'is exactly at the strict limit, not above it'
          : switch (strength) {
              BudgetStrength.official => 'is already over the limit',
              BudgetStrength.safeLevel =>
                'is already above the safe intake level and should be reviewed',
              BudgetStrength.reference =>
                'is already above the reference value',
              BudgetStrength.softLimit => 'is already above the soft reference',
            };
      final refEn0 = switch (strength) {
        BudgetStrength.official => 'reference',
        BudgetStrength.safeLevel => 'safe intake level',
        BudgetStrength.reference => 'reference value',
        BudgetStrength.softLimit => 'soft reference',
      };
      if (locale.languageCode == 'zh') {
        final dayWord0 = weeklyCumulative
            ? (hant0 ? '近7天累計' : '近7天累计')
            : targetIsToday
            ? (hant0 ? '今日' : '今日')
            : (hant0 ? '該日' : '该日');
        return (switch (state) {
              UlWarningState.overZeroCandidate =>
                hant0
                    ? '$name$dayWord0$overZh0（已記約 $before0 $unit0，${atLine0 ? '恰達' : '高於'}$refZh0 $cap0 $unit0）；本份明確含 0，不增加此風險，可繼續。'
                    : '$name$dayWord0$overZh0（已记约 $before0 $unit0，${atLine0 ? '恰达' : '高于'}$refZh0 $cap0 $unit0）；本份明确含 0，不增加此风险，可继续。',
              UlWarningState.overUnknownCandidate =>
                hant0
                    ? '$name$dayWord0$overZh0（已記約 $before0 $unit0，${atLine0 ? '恰達' : '高於'}$refZh0 $cap0 $unit0）；本份$name含量未知，範圍不足、不能判斷是否增加風險，不等於安全。'
                    : '$name$dayWord0$overZh0（已记约 $before0 $unit0，${atLine0 ? '恰达' : '高于'}$refZh0 $cap0 $unit0）；本份$name含量未知，范围不足、不能判断是否增加风险，不等于安全。',
              _ =>
                hant0
                    ? '同餐咖啡因累積約 $cand0 mg，高於單次參考 200 mg（全天參考 400 mg）。'
                    : '同餐咖啡因累积约 $cand0 mg，高于单次参考 200 mg（全天参考 400 mg）。',
            }) +
            splitNote(crosses: false) +
            dualSuffix;
      }
      if (locale.languageCode == 'es') {
        return (switch (state) {
              UlWarningState.overZeroCandidate =>
                '$name $overEs0 (unos $before0 $unit0, $refEs0 $cap0 $unit0); esta porción contiene explícitamente 0 y no añade este riesgo.',
              UlWarningState.overUnknownCandidate =>
                '$name $overEs0 (unos $before0 $unit0, $refEs0 $cap0 $unit0); el contenido de $name de esta porción es desconocido: no se puede juzgar si añade riesgo, no equivale a seguro.',
              _ =>
                'La cafeína acumulada en esta comida es de unos $cand0 mg, sobre la referencia de dosis única de 200 mg (día 400 mg).',
            }) +
            splitNote(crosses: false) +
            dualSuffix;
      }
      return (switch (state) {
            UlWarningState.overZeroCandidate =>
              '$name $overEn0 (about $before0 $unit0, $refEn0 $cap0 $unit0); this portion explicitly contains 0 and adds none of this risk.',
            UlWarningState.overUnknownCandidate =>
              '$name $overEn0 (about $before0 $unit0, $refEn0 $cap0 $unit0); this portion\'s $name content is unknown — cannot judge whether it adds risk, which is not the same as safe.',
            _ =>
              'Caffeine accumulated in this meal is about $cand0 mg, above the 200 mg single-dose reference (400 mg/day).',
          }) +
          splitNote(crosses: false) +
          dualSuffix;
    }
    final unit = NutrientUnits.canonical[nutrientId] ?? '';
    String fmt(double v) => v == v.roundToDouble() && v.abs() >= 100
        ? v.round().toString()
        : v.toStringAsFixed(1);
    final after = fmt(todayTotal + candidateAmount);
    final before = fmt(todayTotal);
    final cap = fmt(upperDaily);
    // P1-05: exactly at the line is 恰达， never 高于/above. A
    // strict bound (<2000mg sodium) is already failed at equality
    // and says so; a <= bound at equality is not above it.
    final afterTotal = todayTotal + candidateAmount;
    final atLine = (afterTotal - upperDaily).abs() <= upperDaily.abs() * 1e-9;
    final aboveLine = !atLine && afterTotal > upperDaily;
    // fix25 sodium automatic suggestion (2026-12-27 wording,
    // unclaimed through fix24): maximum whole servings of this
    // portion that keep the day strictly below the cap.
    int? maxWholeServings;
    if (nutrientId == 'sodium' &&
        candidateAmount > 0 &&
        todayTotal < upperDaily) {
      final room = upperDaily - todayTotal;
      var n = (room / candidateAmount).floor();
      if (strictBound && todayTotal + n * candidateAmount >= upperDaily) {
        n -= 1;
      }
      if (n >= 0) maxWholeServings = n;
    }
    if (locale.languageCode == 'zh') {
      final hant = isTraditionalChinese(locale);
      final dayWord = targetIsToday ? '今日' : (hant ? '該日' : '该日');
      final estimateNote = splitNote(crosses: state == UlWarningState.crosses);
      final niacinNote = niacinFormAssumed
          ? (hant ? '（未分型，待核）' : '（未分型，待核）')
          : '';
      // R048: bound noun per strength; official keeps legacy
      // 上限/当日参考 wording byte-for-byte.
      final boundZh = switch (strength) {
        BudgetStrength.official => weeklyCumulative ? '周上限' : '上限',
        BudgetStrength.safeLevel =>
          weeklyCumulative
              ? (hant ? '周安全攝入水平' : '周安全摄入水平')
              : (hant ? '安全攝入水平' : '安全摄入水平'),
        BudgetStrength.reference =>
          weeklyCumulative ? (hant ? '周參考值' : '周参考值') : (hant ? '參考值' : '参考值'),
        BudgetStrength.softLimit =>
          weeklyCumulative ? (hant ? '周軟參考' : '周软参考') : (hant ? '軟參考' : '软参考'),
      };
      final reviewZh = isSafeLevel ? (hant ? '，需複核' : '，需复核') : '';
      final overZh = strength == BudgetStrength.official
          ? (hant ? '已過量' : '已过量')
          : '${hant ? '已高於' : '已高于'}$boundZh$reviewZh';
      final nearZh = '${hant ? '已接近' : '已接近'}$boundZh';
      final crossesZh = atLine
          ? (hant ? '恰達$boundZh' : '恰达$boundZh')
          : strength == BudgetStrength.official
          ? '${hant ? '將超' : '将超'}$boundZh'
          : '${hant ? '將高於' : '将高于'}$boundZh$reviewZh';
      final refWord = strength == BudgetStrength.official
          ? (weeklyCumulative
                ? (hant ? '周參考' : '周参考')
                : (hant ? '當日參考' : '当日参考'))
          : boundZh;
      final relation = atLine
          ? (strictBound
                ? (hant
                      ? '恰達$refWord $cap $unit，不滿足嚴格${strength == BudgetStrength.official ? '上限' : boundZh}（須低於 $cap $unit）'
                      : '恰达$refWord $cap $unit，不满足严格${strength == BudgetStrength.official ? '上限' : boundZh}（须低于 $cap $unit）')
                : (hant
                      ? '恰達$refWord $cap $unit，未高於${strength == BudgetStrength.official ? '參考' : boundZh}'
                      : '恰达$refWord $cap $unit，未高于${strength == BudgetStrength.official ? '参考' : boundZh}'))
          : aboveLine
          ? (hant ? '高於$refWord $cap $unit' : '高于$refWord $cap $unit')
          : '$refWord $cap $unit';
      final head = weeklyCumulative
          ? switch (state) {
              UlWarningState.over =>
                hant
                    ? '$name近7天累計$overZh：加入這份後約 $after $unit，$relation'
                    : '$name近7天累计$overZh：加入这份后约 $after $unit，$relation',
              UlWarningState.near =>
                hant
                    ? '$name近7天累計$nearZh：已記約 $before $unit，加入這份後約 $after $unit，$relation'
                    : '$name近7天累计$nearZh：已记约 $before $unit，加入这份后约 $after $unit，$relation',
              UlWarningState.crosses =>
                hant
                    ? '加入這份後$crossesZh：近7天累計$name約 $after $unit，$relation'
                    : '加入这份后$crossesZh：近7天累计$name约 $after $unit，$relation',
              UlWarningState.overZeroCandidate ||
              UlWarningState.overUnknownCandidate ||
              UlWarningState.caffeineSingleDose ||
              UlWarningState.personalGoal => '',
            }
          : switch (state) {
              UlWarningState.over =>
                hant
                    ? '$name$dayWord$overZh：加入這份後全天約 $after $unit，$relation'
                    : '$name$dayWord$overZh：加入这份后全天约 $after $unit，$relation',
              UlWarningState.near =>
                hant
                    ? '$name$dayWord$nearZh：全天已記約 $before $unit，加入這份後約 $after $unit，$relation'
                    : '$name$dayWord$nearZh：全天已记约 $before $unit，加入这份后约 $after $unit，$relation',
              UlWarningState.crosses =>
                hant
                    ? '加入這份後$crossesZh：全天$name約 $after $unit，$relation'
                    : '加入这份后$crossesZh：全天$name约 $after $unit，$relation',
              UlWarningState.overZeroCandidate ||
              UlWarningState.overUnknownCandidate ||
              UlWarningState.caffeineSingleDose ||
              UlWarningState.personalGoal => '',
            };
      final softNote = softReference
          ? (hant ? '（軟參考：IOM 19+歲，非EFSA硬上限）' : '（软参考：IOM 19+岁，非EFSA硬上限）')
          : '';
      final servingNote = maxWholeServings == null
          ? ''
          : hant
          ? '按此份量，$dayWord最多還可吃 $maxWholeServings 整份並保持低於 $cap $unit${estimateInvolved ? '（含估算）' : ''}。'
          : '按此份量，$dayWord最多还可吃 $maxWholeServings 整份并保持低于 $cap $unit${estimateInvolved ? '（含估算）' : ''}。';
      return '$head$estimateNote$niacinNote$softNote。$servingNote$dualSuffix';
    }
    if (locale.languageCode == 'es') {
      final dayWord = targetIsToday ? 'hoy' : 'ese día';
      final estimateNote = splitNote(crosses: state == UlWarningState.crosses);
      final niacinNote = niacinFormAssumed
          ? ' (forma no especificada; contado como ácido nicotínico)'
          : '';
      final refKind = weeklyCumulative ? 'semanal ' : '';
      // R048 bound phrases (es).
      final boundEs = switch (strength) {
        BudgetStrength.official =>
          weeklyCumulative ? 'límite semanal' : 'límite',
        BudgetStrength.safeLevel =>
          weeklyCumulative
              ? 'nivel seguro semanal de ingesta'
              : 'nivel seguro de ingesta',
        BudgetStrength.reference =>
          weeklyCumulative
              ? 'valor de referencia semanal'
              : 'valor de referencia',
        BudgetStrength.softLimit =>
          weeklyCumulative ? 'referencia blanda semanal' : 'referencia blanda',
      };
      final refEs = switch (strength) {
        BudgetStrength.official => 'referencia',
        BudgetStrength.safeLevel => 'nivel seguro de ingesta',
        BudgetStrength.reference => 'valor de referencia',
        BudgetStrength.softLimit => 'referencia blanda',
      };
      // Article-bearing forms (gender: referencia f., rest m.).
      final boundEsArt =
          '${strength == BudgetStrength.softLimit ? 'la' : 'el'} $boundEs';
      final nearEs =
          '${strength == BudgetStrength.softLimit ? 'de la' : 'del'} $boundEs';
      final refEsArt =
          '${strength == BudgetStrength.official || strength == BudgetStrength.softLimit ? 'la' : 'el'} $refEs';
      final relation = atLine
          ? (strictBound
                ? 'justo en $refEsArt ${refKind}de $cap $unit, sin cumplir ${strength == BudgetStrength.official ? 'el límite estricto' : boundEsArt} (debe quedar por debajo de $cap $unit)'
                : 'justo en $refEsArt ${refKind}de $cap $unit, sin superarla')
          : aboveLine
          ? 'sobre $refEsArt ${refKind}de $cap $unit'
          : '$refEs ${refKind}$cap $unit';
      final head = weeklyCumulative
          ? switch (state) {
              UlWarningState.over =>
                strength == BudgetStrength.official
                    ? '$name ya supera el límite semanal: con esta porción los últimos 7 días suman unos $after $unit, $relation'
                    : '$name ya está sobre $boundEsArt${isSafeLevel ? ', conviene revisarlo' : ''}: con esta porción los últimos 7 días suman unos $after $unit, $relation',
              UlWarningState.near =>
                '$name está cerca $nearEs: los últimos 7 días llevan unos $before $unit y con esta porción unos $after $unit ($relation)',
              UlWarningState.crosses =>
                isSafeLevel
                    ? 'Con esta porción se supera $boundEsArt y conviene revisarlo: los últimos 7 días suman unos $after $unit de $name, $relation'
                    : 'Con esta porción, los últimos 7 días suman unos $after $unit de $name, $relation',
              UlWarningState.overZeroCandidate ||
              UlWarningState.overUnknownCandidate ||
              UlWarningState.caffeineSingleDose ||
              UlWarningState.personalGoal => '',
            }
          : switch (state) {
              UlWarningState.over =>
                strength == BudgetStrength.official
                    ? '$name ya supera el límite de $dayWord: con esta porción el día suma unos $after $unit, $relation'
                    : '$name ya está sobre $boundEsArt de $dayWord${isSafeLevel ? ', conviene revisarlo' : ''}: con esta porción el día suma unos $after $unit, $relation',
              UlWarningState.near =>
                strength == BudgetStrength.official
                    ? '$name está cerca del límite de $dayWord: el día lleva unos $before $unit y con esta porción unos $after $unit ($relation)'
                    : '$name está cerca $nearEs de $dayWord: el día lleva unos $before $unit y con esta porción unos $after $unit ($relation)',
              UlWarningState.crosses =>
                isSafeLevel
                    ? 'Con esta porción se supera $boundEsArt y conviene revisarlo: el día suma unos $after $unit de $name, $relation'
                    : 'Con esta porción, el día suma unos $after $unit de $name, $relation',
              UlWarningState.overZeroCandidate ||
              UlWarningState.overUnknownCandidate ||
              UlWarningState.caffeineSingleDose ||
              UlWarningState.personalGoal => '',
            };
      final softNote = softReference
          ? ' (referencia blanda IOM 19+ años, no límite duro EFSA)'
          : '';
      final servingNote = maxWholeServings == null
          ? ''
          : ' Con esta porción, $dayWord caben como máximo $maxWholeServings porciones enteras más quedando por debajo de $cap $unit${estimateInvolved ? ' (incluye estimación)' : ''}.';
      return '$head$estimateNote$niacinNote$softNote.$servingNote$dualSuffix';
    }
    final dayWord = targetIsToday ? "today's" : "that day's";
    final estimateNote = splitNote(crosses: state == UlWarningState.crosses);
    final niacinNote = niacinFormAssumed
        ? ' (form unspecified; counted as nicotinic acid)'
        : '';
    final refKind = weeklyCumulative ? 'weekly ' : '';
    // R048 bound phrases (en).
    final boundEn = switch (strength) {
      BudgetStrength.official => 'limit',
      BudgetStrength.safeLevel => 'safe intake level',
      BudgetStrength.reference => 'reference value',
      BudgetStrength.softLimit => 'soft reference',
    };
    final relation = atLine
        ? (strictBound
              ? 'exactly at the $cap $unit ${refKind}${strength == BudgetStrength.official ? 'reference' : boundEn}, which does not satisfy the strict ${strength == BudgetStrength.official ? 'limit' : boundEn} (must stay below $cap $unit)'
              : 'exactly at the $cap $unit ${refKind}${strength == BudgetStrength.official ? 'reference' : boundEn}, not above it')
        : aboveLine
        ? 'above the $cap $unit ${refKind}${strength == BudgetStrength.official ? 'reference' : boundEn}'
        : '${refKind}${strength == BudgetStrength.official ? 'reference' : boundEn} $cap $unit';
    final head = weeklyCumulative
        ? switch (state) {
            UlWarningState.over =>
              strength == BudgetStrength.official
                  ? '$name is already over the weekly limit: with this portion the last 7 days total about $after $unit, $relation'
                  : '$name is already above the weekly $boundEn${isSafeLevel ? ' and should be reviewed' : ''}: with this portion the last 7 days total about $after $unit, $relation',
            UlWarningState.near =>
              '$name is close to the weekly $boundEn: the last 7 days are at about $before $unit, and about $after $unit with this portion ($relation)',
            UlWarningState.crosses =>
              isSafeLevel
                  ? 'Adding this portion goes above the weekly $boundEn and should be reviewed: the last 7 days total about $after $unit of $name, $relation'
                  : 'Adding this portion brings the last 7 days to about $after $unit of $name, $relation',
            UlWarningState.overZeroCandidate ||
            UlWarningState.overUnknownCandidate ||
            UlWarningState.caffeineSingleDose ||
            UlWarningState.personalGoal => '',
          }
        : switch (state) {
            UlWarningState.over =>
              strength == BudgetStrength.official
                  ? '$name is already over $dayWord limit: with this portion the day totals about $after $unit, $relation'
                  : '$name is already above $dayWord $boundEn${isSafeLevel ? ' and should be reviewed' : ''}: with this portion the day totals about $after $unit, $relation',
            UlWarningState.near =>
              '$name is close to $dayWord $boundEn: the day is at about $before $unit, and about $after $unit with this portion ($relation)',
            UlWarningState.crosses =>
              isSafeLevel
                  ? 'Adding this portion goes above the $boundEn and should be reviewed: the day totals about $after $unit of $name, $relation'
                  : 'Adding this portion brings the day to about $after $unit of $name, $relation',
            UlWarningState.overZeroCandidate ||
            UlWarningState.overUnknownCandidate ||
            UlWarningState.caffeineSingleDose ||
            UlWarningState.personalGoal => '',
          };
    final softNote = softReference
        ? ' (soft reference: IOM age 19+, not an EFSA hard limit)'
        : '';
    final servingNote = maxWholeServings == null
        ? ''
        : ' At this portion size, at most $maxWholeServings more whole servings fit ${targetIsToday ? 'today' : 'that day'} while staying below $cap $unit${estimateInvolved ? ' (includes estimate)' : ''}.';
    return '$head$estimateNote$niacinNote$softNote.$servingNote$dualSuffix';
  }
}

const _excludedIds = {'energy', 'carbohydrates', 'fat', 'protein'};

bool _scopeIncludes(SourceScope scope, IntakeSource source) => switch (scope) {
  SourceScope.allSources => true,
  SourceScope.foodOnly => source != IntakeSource.supplement,
  SourceScope.supplementOnly => source == IntakeSource.supplement,
  SourceScope.supplementAndFortified => source != IntakeSource.food,
};

/// fix26.59 (row13 residual): declared-estimate F/G/S imply
/// supplement/fortified source for T2 occupancy even in an
/// ordinary meal, mirroring measured source promotion.
bool _scopeIncludesForNutrient(
  SourceScope scope,
  IntakeSource source,
  IntakeEntity intake,
  String nutrientId,
) {
  if (_scopeIncludes(scope, source)) return true;
  if (scope != SourceScope.supplementAndFortified ||
      nutrientId != 'folicAcidSynthetic') {
    return false;
  }
  final n = intake.meal.nutriments;
  for (final id in const [
    'folicAcidSynthetic',
    'folate5MthfFortified',
    'folate5MthfSupplement',
  ]) {
    final v = n.extraNutrients100?[id];
    if (n.isEstimated(id) && v != null && v.isFinite) return true;
  }
  return false;
}

/// Declared-estimate amount of [nutrientId] in [intake] (marked
/// 估算 values only), in canonical units. Mirrors the adapter's
/// measured syntheses: salt/sodium are one quantity, D2/D3 feed
/// the vitamin D total, synthetic folate feeds DFE at 1.7x.
double declaredEstimateAmount(IntakeEntity intake, String nutrientId) {
  final n = intake.meal.nutriments;
  final factor = intake.amount / 100.0;
  if (!factor.isFinite || factor <= 0) return 0;
  final values = nutrientValuesFromEntity(n);
  double marked(String id) {
    if (!n.isEstimated(id)) return 0;
    final per100 = id == 'vitaminAPreformed'
        ? (n.extraNutrients100?['vitaminAPreformed'] ?? values[id])
        : values[id];
    if (per100 == null || !per100.isFinite) return 0;
    return per100 * factor;
  }

  return switch (nutrientId) {
    // Salt (g) and sodium (mg) are one quantity; a mark on
    // either twin makes the whole quantity an estimate.
    'sodium' => () {
      final sodium = marked('sodium');
      if (sodium > 0) return sodium;
      if (n.isEstimated('salt') || n.isEstimated('sodium')) {
        final salt = values['salt'];
        if (salt != null && salt.isFinite) return salt * 400 * factor;
      }
      return 0.0;
    }(),
    'vitaminD' =>
      marked('vitaminD') + marked('vitaminD2') + marked('vitaminD3'),
    'folateDFE' =>
      marked('folateDFE') +
          1.7 *
              (marked('folicAcidSynthetic') +
                  marked('folate5MthfFortified') +
                  marked('folate5MthfSupplement')),
    'vitaminATotalRE' =>
      marked('vitaminAPreformed') +
          marked('betaCarotene') / 6 +
          marked('otherProvitaminA') / 12,
    'folicAcidSynthetic' =>
      marked('folicAcidSynthetic') +
          marked('folate5MthfFortified') +
          marked('folate5MthfSupplement'),
    _ => marked(nutrientId),
  };
}

/// Niacin amount to count as nicotinic acid for [intake] in the
/// warning layer: supplement/fortified source, `niacinNE` filled
/// (measured or declared estimate), and no nicotinamide /
/// nicotinic-acid split filled. Returns (amount, estimated).
(double, bool) _assumedNicotinicAcid(IntakeEntity intake) =>
    (0, false); // BUILD-15: NE untyped = 待核, never conservative

/// Warnings for adding [candidates] on top of [todayIntakes]
/// (the target day's logged entries) plus [queuedIntakes]
/// (tray items already picked but not yet logged).
List<UlWarning> ulWarningsForCandidates({
  required List<IntakeEntity> todayIntakes,
  required List<UlCandidate> candidates,
  List<IntakeEntity> queuedIntakes = const [],

  /// fix26.31: meal section candidates are being added to.
  /// Hardcoding snack made breakfast/lunch/dinner candidates
  /// never match logged same-meal caffeine, so 120+120 in
  /// breakfast accumulated in totals but never warned.
  IntakeTypeEntity candidateType = IntakeTypeEntity.snack,

  /// Logged intakes of the 6 days before the target day, for
  /// weekly-cumulative contaminant caps only (A19/M15). Daily
  /// caps never read these.
  List<IntakeEntity> priorWeekIntakes = const [],
  DateTime? day,
  bool? targetIsToday,

  /// Selected day's plan kcal (TrackedDay.calorieGoal, same source
  /// as the diary header). Percent-of-energy denominators.
  double? planKcal,

  /// Maintenance TDEE estimate, fallback denominator only.
  double? personalTdeeKcal,
  BudgetSex sex = BudgetSex.male,
  int? ageYears,
  double? bodyWeightKg,

  /// Soft-reference judgement switch (P1-07), default off: while
  /// off, vitamin C / choline / phosphorus soft rows never warn
  /// here either — the same not-always-judged rule as the panels.
  bool softReferenceEnabled = false,

  /// Target day's personal sodium goal (fix15): sodium warnings
  /// carry the dual line, and crossing/near/over the personal
  /// goal alone (public line untouched) raises a personalGoal
  /// prompt. Null = not customised, behaviour exactly as before.
  double? personalSodiumGoalMg,
}) {
  final usable = [
    for (final c in candidates)
      if (c.grams > 0 && c.grams.isFinite) c,
  ];
  if (usable.isEmpty) return const [];
  final targetDay = day ?? DateTime.now();
  final now = DateTime.now();
  final isToday =
      targetIsToday ??
      (targetDay.year == now.year &&
          targetDay.month == now.month &&
          targetDay.day == now.day);
  final records = budgetRecordsFromIntakes(todayIntakes);
  final queuedRecords = budgetRecordsFromIntakes(queuedIntakes);

  // Candidate intakes through the same adapter (measured amounts
  // and source scope); declared estimates ride separately.
  final candidateIntakes = [
    for (var i = 0; i < usable.length; i++)
      IntakeEntity(
        id: 'ul-warning-candidate-$i',
        unit: 'g',
        amount: usable[i].grams,
        type: usable[i].isSupplement
            ? IntakeTypeEntity.supplement
            : candidateType,
        meal: usable[i].meal,
        dateTime: targetDay,
      ),
  ];
  final candidateRecords = budgetRecordsFromIntakes(candidateIntakes);

  // Extra day total beyond the engine's measured scope total:
  // declared estimates in today's + queued entries, queued
  // measured amounts, and assumed nicotinic acid. Returns
  // (queuedMeasured, estimateAmount, estimateInvolved,
  // niacinAssumed) — split for the C2 measured+estimate wording.
  (double, double, bool, bool) extraDayTotal(
    String nutrientId,
    SourceScope scope, {
    bool includePriorWeek = false,
  }) {
    var queuedMeasured = 0.0;
    var estimateAmount = 0.0;
    var estimate = false;
    var niacin = false;
    void addIntake(IntakeEntity intake, {required bool queued}) {
      if (!_scopeIncludesForNutrient(
        scope,
        intakeSourceOf(intake),
        intake,
        nutrientId,
      )) {
        return;
      }
      if (queued) {
        queuedMeasured +=
            budgetRecordFromIntake(intake).amounts[nutrientId] ?? 0;
      }
      final est = declaredEstimateAmount(intake, nutrientId);
      if (est > 0) {
        estimateAmount += est;
        estimate = true;
      }
      if (nutrientId == 'nicotinicAcid') {
        final (amount, estimated) = _assumedNicotinicAcid(intake);
        if (amount > 0) {
          niacin = true;
          if (estimated) {
            estimateAmount += amount;
            estimate = true;
          } else {
            queuedMeasured += amount;
          }
        }
      }
    }

    for (final intake in todayIntakes) {
      addIntake(intake, queued: false);
    }
    for (final intake in queuedIntakes) {
      addIntake(intake, queued: true);
    }
    if (includePriorWeek) {
      // Prior days' measured amounts join via measuredDayTotal;
      // only their declared estimates ride here, like today's.
      for (final intake in priorWeekIntakes) {
        addIntake(intake, queued: false);
      }
    }
    return (queuedMeasured, estimateAmount, estimate, niacin);
  }

  // Candidate amount in [scope]: (total, measured, estimate,
  // niacinAssumed, known). Known = a measured value (incl.
  // explicit 0) or a declared estimate exists in scope; unknown
  // candidates must not read as zero (P0-02).
  (double, double, double, bool, bool) candidateAmount(
    String nutrientId,
    SourceScope scope,
  ) {
    var measured = 0.0;
    var estimate = 0.0;
    var niacin = false;
    var known = false;
    for (var i = 0; i < candidateIntakes.length; i++) {
      if (!_scopeIncludesForNutrient(
        scope,
        candidateRecords[i].source,
        candidateIntakes[i],
        nutrientId,
      )) {
        continue;
      }
      if (candidateRecords[i].amounts.containsKey(nutrientId)) {
        known = true;
      }
      measured += candidateRecords[i].amounts[nutrientId] ?? 0;
      final estAmount = declaredEstimateAmount(candidateIntakes[i], nutrientId);
      if (estAmount > 0) known = true;
      estimate += estAmount;
      if (nutrientId == 'nicotinicAcid') {
        final (amount, estimated) = _assumedNicotinicAcid(candidateIntakes[i]);
        if (amount > 0) {
          niacin = true;
          if (estimated) {
            estimate += amount;
          } else {
            measured += amount;
          }
        }
      }
    }
    return (measured + estimate, measured, estimate, niacin, known);
  }

  final referenceEnergyKcal =
      (planKcal != null && planKcal.isFinite && planKcal > 0)
      ? planKcal
      : (personalTdeeKcal != null &&
            personalTdeeKcal.isFinite &&
            personalTdeeKcal > 0)
      ? personalTdeeKcal
      : BudgetEngine.referenceDailyEnergyKcal;

  // fix23/24 caffeine same-meal cumulative: candidate + queued
  // + already-logged of the same meal EVENT (event id stamped
  // at log time; one tray batch = one event). The candidate is
  // read as continuing the latest same-type event today;
  // earlier separate events do not accumulate. Old records
  // without an event id fall back to same-IntakeType grouping.
  double _caffeineMealCumulative(double candidateAmount) {
    final types = {for (final c in candidateIntakes) c.type};
    var total = candidateAmount;
    double caffeineOf(IntakeEntity intake) =>
        (budgetRecordFromIntake(intake).amounts['caffeine'] ?? 0) +
        declaredEstimateAmount(intake, 'caffeine');
    for (final intake in queuedIntakes) {
      if (types.contains(intake.type)) total += caffeineOf(intake);
    }
    final sameType = [
      for (final intake in todayIntakes)
        if (types.contains(intake.type)) intake,
    ];
    double? latestEvent;
    for (final intake in sameType) {
      final event = caffeineEventIdOfIntake(intake);
      if (event != null && (latestEvent == null || event > latestEvent)) {
        latestEvent = event;
      }
    }
    for (final intake in sameType) {
      final event = caffeineEventIdOfIntake(intake);
      // Legacy (no event id) always groups; stamped records
      // group only with the latest event.
      if (event == null || event == latestEvent) total += caffeineOf(intake);
    }
    return total;
  }

  final warnings = <String, UlWarning>{};
  void consider({
    required String nutrientId,
    required SourceScope scope,
    required double measuredDayTotal,
    required double upperDaily,
    BudgetComparator comparator = BudgetComparator.lte,
    bool softReference = false,
    BudgetStrength? upperStrength,
    bool weeklyCumulative = false,
  }) {
    if (_excludedIds.contains(nutrientId)) return;
    if (upperDaily <= 0 || !upperDaily.isFinite) return;
    final (amount, measured, estimate, candidateNiacin, candidateKnown) =
        candidateAmount(nutrientId, scope);
    final (queuedMeasured, dayEstimateAmount, dayEstimate, dayNiacin) =
        extraDayTotal(nutrientId, scope, includePriorWeek: weeklyCumulative);
    final dayTotal = measuredDayTotal + queuedMeasured + dayEstimateAmount;
    // Strict bounds (sodium / free sugars <): reaching the line
    // is already over; <= bounds (saturated fat) cross only past it.
    final strict = comparator == BudgetComparator.lt;
    bool overLine(double v) => strict ? v >= upperDaily : v > upperDaily;
    // P0-02: crosses before near. A day at/above 90% that this
    // portion pushes over (or, strict bound, exactly onto) the
    // line is a crossing; near is only for portions that stay
    // under the line.
    // P0-02 three-state when already over: positive adds risk
    // (over), explicit 0 adds none, unknown cannot be judged.
    // Caffeine: a single portion over 200 mg warns even under
    // the 400 mg day line.
    final caffeineCumulative = nutrientId == 'caffeine'
        ? _caffeineMealCumulative(amount)
        : null;
    final state = overLine(dayTotal)
        ? amount > 0
              ? UlWarningState.over
              : candidateKnown
              ? UlWarningState.overZeroCandidate
              : UlWarningState.overUnknownCandidate
        : amount <= 0
        ? null
        : overLine(dayTotal + amount)
        ? UlWarningState.crosses
        : nutrientId == 'caffeine' &&
              caffeineMealOverReference(caffeineCumulative ?? 0)
        ? UlWarningState.caffeineSingleDose
        : dayTotal >= 0.9 * upperDaily
        ? UlWarningState.near
        : null;
    // Fix15: personal sodium goal prompts on its own even when
    // the public line is nowhere near (personal 1900, day 1000 +
    // 950 portion = 1950: over personal by 50, public uncrossed
    // and not near by the 90% rule). Public states above always
    // win; this only fills the silent gap. Daily bound only —
    // the weekly sodium row is deduped against the daily one.
    final personalGoal = nutrientId == 'sodium' && !weeklyCumulative
        ? personalSodiumGoalMg
        : null;
    final effectiveState =
        state ??
        (hasPersonalSodiumGoal(personalGoal) &&
                (dayTotal > personalGoal! ||
                    (amount > 0 && dayTotal + amount > personalGoal) ||
                    // fix26.40 (row21): an unknown-sodium candidate
                    // near the personal goal must prompt too —
                    // unknown is not 0 and may cross either line.
                    ((amount > 0 || !candidateKnown) &&
                        dayTotal >= 0.9 * personalGoal))
            ? UlWarningState.personalGoal
            : null);
    if (effectiveState == null) return;
    final warning = UlWarning(
      nutrientId: nutrientId,
      state: effectiveState,
      candidateEstimated: measured <= 0 && estimate > 0,
      estimateInvolved: dayEstimate || estimate > 0,
      niacinFormAssumed: candidateNiacin || dayNiacin,
      targetIsToday: isToday,
      todayTotal: dayTotal,
      upperDaily: upperDaily,
      candidateAmount: amount,
      measuredTotal: measuredDayTotal + queuedMeasured + measured,
      estimateTotal: dayEstimateAmount + estimate,
      strictBound: strict,
      softReference: softReference,
      upperStrength: upperStrength,
      weeklyCumulative: weeklyCumulative,
      personalSodiumGoalMg: personalGoal,
      candidateKnown: candidateKnown,
      caffeineMealCumulative: caffeineCumulative,
    );
    // Order-independent dedup (P0-02): whichever bound/scope is
    // considered first, the surviving warning is the most severe
    // (over > crosses > near), then the fullest day fraction.
    final existing = warnings[nutrientId];
    if (existing == null ||
        ulWarningSeverity(warning.state) > ulWarningSeverity(existing.state) ||
        (warning.state == existing.state &&
            warning.todayTotal / warning.upperDaily >
                existing.todayTotal / existing.upperDaily)) {
      warnings[nutrientId] = warning;
    }
  }

  // Daily table: engine resolves bounds (percent-of-energy etc.)
  // and measured scope totals; estimates/queued/niacin add on.
  final daily = BudgetEngine.evaluateDay(
    budgetDefinitionsFor(
      weekly: false,
      sex: sex,
      ageYears: ageYears,
      personalTdeeKcal: personalTdeeKcal,
      planKcal: planKcal,
    ),
    records,
    targetDay,
    bodyWeightKg: bodyWeightKg,
    referenceEnergyKcal: referenceEnergyKcal,
    referenceEnergyIsPersonal:
        referenceEnergyKcal != BudgetEngine.referenceDailyEnergyKcal,
    softReferenceEnabled: softReferenceEnabled,
  );
  for (final level in daily) {
    for (final r in level.nutrients) {
      if (r.upperBudget == null || r.deferred) continue;
      // Soft rows warn only for opted-in soft references (P1-07);
      // protein's EFSA soft cap keeps its old no-warning rule.
      if (r.upperStrength == BudgetStrength.softLimit &&
          !(r.softReference && softReferenceEnabled)) {
        continue;
      }
      consider(
        nutrientId: r.nutrientId,
        scope: r.scope,
        measuredDayTotal: r.total,
        upperDaily: r.upperBudget!,
        comparator: r.upperComparator,
        softReference: r.softReference,
        upperStrength: r.upperStrength,
      );
    }
  }

  // Weekly table. Nutrients already checked on the daily table
  // (sodium, free sugars, saturated fat, nitrite, ...) are not
  // re-warned from the weekly row. Weekly-only daily-rule caps
  // scaled x7 (vitamin D/A, selenium, ...) use upper / 7 as the
  // daily-average line for the target day. Weekly-cumulative
  // contaminant caps (methylmercury/cadmium TWI) instead sum
  // the rolling 7 days against the FULL weekly upper (A19/M15):
  // dividing by 7 both missed 85+8=93>91µg/week crossings when
  // the 85µg sat on prior days and false-alarmed a lone 14µg
  // portion against the 13µg/day average.
  final dailyChecked = <String>{
    for (final level in daily)
      for (final r in level.nutrients)
        if (r.upperBudget != null && !r.deferred) r.nutrientId,
  };
  final weekly = BudgetEngine.evaluateRolling7Days(
    budgetDefinitionsFor(
      weekly: true,
      sex: sex,
      ageYears: ageYears,
      personalTdeeKcal: personalTdeeKcal,
      planKcal: planKcal,
    ),
    records,
    targetDay,
    bodyWeightKg: bodyWeightKg,
    referenceEnergyKcal: referenceEnergyKcal,
    referenceEnergyIsPersonal:
        referenceEnergyKcal != BudgetEngine.referenceDailyEnergyKcal,
    softReferenceEnabled: softReferenceEnabled,
  );
  for (final level in weekly) {
    for (final r in level.nutrients) {
      if (r.upperBudget == null || r.deferred) continue;
      if (dailyChecked.contains(r.nutrientId)) continue;
      if (r.upperStrength == BudgetStrength.softLimit &&
          !(r.softReference && softReferenceEnabled)) {
        continue;
      }
      var measuredTotal = 0.0;
      for (final record in records) {
        if (!_scopeIncludes(r.scope, record.source)) continue;
        measuredTotal += record.amounts[r.nutrientId] ?? 0;
      }
      if (r.weeklyCumulative) {
        for (final record in budgetRecordsFromIntakes(priorWeekIntakes)) {
          if (!_scopeIncludes(r.scope, record.source)) continue;
          measuredTotal += record.amounts[r.nutrientId] ?? 0;
        }
      }
      // Queued measured amounts join via extraDayTotal; the
      // queuedRecords list only documents that split.
      assert(queuedRecords.length == queuedIntakes.length);
      consider(
        nutrientId: r.nutrientId,
        scope: r.scope,
        measuredDayTotal: measuredTotal,
        // Daily-rule rows (nitrite ADI) already carry the daily
        // amount; never divide them by 7 (M16). Weekly-cumulative
        // rows carry the weekly amount against the 7-day sum;
        // never divide those by 7 either (A19/M15).
        upperDaily: (r.dailyRuleInWeekly || r.weeklyCumulative)
            ? r.upperBudget!
            : r.upperBudget! / 7,
        comparator: r.upperComparator,
        softReference: r.softReference,
        upperStrength: r.upperStrength,
        weeklyCumulative: r.weeklyCumulative,
      );
    }
  }

  final out = warnings.values.toList()
    ..sort((a, b) {
      final bySeverity = ulWarningSeverity(
        b.state,
      ).compareTo(ulWarningSeverity(a.state));
      if (bySeverity != 0) return bySeverity;
      return (b.todayTotal / b.upperDaily).compareTo(
        a.todayTotal / a.upperDaily,
      );
    });
  return out;
}

/// Single-candidate convenience (meal detail, quantity dialog…).
List<UlWarning> ulWarningsForCandidate({
  required List<IntakeEntity> todayIntakes,
  required MealEntity candidate,
  required double candidateGrams,
  required bool candidateIsSupplement,
  List<IntakeEntity> queuedIntakes = const [],
  List<IntakeEntity> priorWeekIntakes = const [],
  DateTime? day,
  bool? targetIsToday,
  double? planKcal,
  double? personalTdeeKcal,
  BudgetSex sex = BudgetSex.male,
  int? ageYears,
  double? bodyWeightKg,
  bool softReferenceEnabled = false,
  double? personalSodiumGoalMg,
}) => ulWarningsForCandidates(
  todayIntakes: todayIntakes,
  candidates: [
    (
      meal: candidate,
      grams: candidateGrams,
      isSupplement: candidateIsSupplement,
    ),
  ],
  queuedIntakes: queuedIntakes,
  priorWeekIntakes: priorWeekIntakes,
  day: day,
  targetIsToday: targetIsToday,
  planKcal: planKcal,
  personalTdeeKcal: personalTdeeKcal,
  sex: sex,
  ageYears: ageYears,
  bodyWeightKg: bodyWeightKg,
  softReferenceEnabled: softReferenceEnabled,
  personalSodiumGoalMg: personalSodiumGoalMg,
);
