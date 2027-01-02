/// 1-to-7 level nutrition budget accumulation engine.
///
/// Pure Dart, zero dependencies, no UI / storage imports, so it can be
/// unit-tested with a bare Dart SDK and later dropped into
/// OpenNutriTracker's `lib/core/utils/calc/` unchanged.
///
/// Level definitions are data, not code. [defaultDailyLevelDefinitions]
/// and [defaultWeeklyLevelDefinitions] are filled from GY's own text
/// (provided 2026-12-19, adult-male EFSA-based figures; archived at
/// `hidden_files/gy-nutrition-original-2026-12-19.md` in the goal
/// workspace). Rules honoured while filling:
///  * Daily and weekly tables are separate: the same nutrient can sit
///    in different levels in each. Weekly amounts below are WEEK
///    TOTALS (the source gives daily averages; totals = average x 7,
///    matching the bracketed figures where the source states them).
///  * A bound the source does not set stays null = "not set", never
///    zero and never invented. In particular the weekly table gives
///    no separate supplement doses for levels 5-7, so those entries
///    carry no bound and a note pointing at the all-source total cap.
///  * Reference / soft / safe-level figures are labelled via
///    [BudgetStrength] and are NOT EFSA hard upper limits.
///  * "No upper limit" has two opposite meanings, distinguished
///    explicitly by [UpperLimitKind] (GY's principle, 2026-12-19):
///    (A) assessed and no UL needed — relatively safe, never alarms;
///    (B) no safe amount / only a toxicological reference point —
///    lower is better, total is accumulated and shown, and a BMDL
///    reference point is never presented as a safe budget.
///  * Food and supplement intakes accumulate separately
///    ([SourceScope]); magnesium / niacin / synthetic-folate caps
///    count supplements + fortified foods only, the vitamin A cap
///    counts preformed vitamin A only (separate nutrient id), and
///    everything else sums all sources, per the source text.
///  * Full-window basis (GY fix, 2026-12-20): percent-of-energy and
///    per-MJ bounds are converted with the FULL day's (or week's)
///    reference energy ([BudgetEngine.referenceDailyEnergyKcal]),
///    never with the energy recorded so far. Scaling by recorded
///    energy shrank e.g. the saturated-fat reference cap to 6.5 g
///    and the total-fat range top to 22.9 g after a small breakfast;
///    a budget is a whole-day figure from the first record (and on
///    an empty day) onwards.
library;

import 'package:opennutritracker/core/utils/calc/day_boundary_calc.dart';
import 'package:opennutritracker/core/utils/calc/fix23_rules.dart';

/// Which table a level belongs to. Daily levels are checked per day,
/// weekly levels per week (habitual average, not single-day spikes —
/// except vitamin A / iodine / selenium, whose notes flag spikes).
enum BudgetWindow { daily, weekly }

/// Comparator for an upper bound (Astra freeze 2026-12-27): sodium
/// and free/added sugar are strict (<), saturated/trans fat are <=.
/// Compare before rounding (M01).
enum BudgetComparator { lt, lte }

/// Rule purpose: one component can carry several rules (multi-rule
/// engine foundation, BUILD-15). Rule key = ruleId+version.
enum RulePurpose {
  exposure,
  upperLimit,
  dailyControl,
  adequacy,
  structure,
  supplementReview,
  energy,
}

/// Where an intake record came from. GY's framework accumulates the
/// food side and the supplement side separately.
enum IntakeSource { food, fortifiedFood, supplement }

/// Which intake sources count toward a budget.
enum SourceScope {
  /// All sources summed (the default rule in the source text).
  allSources,

  /// Non-supplement food, fortified foods included.
  foodOnly,

  /// Supplements only.
  supplementOnly,

  /// Supplements + fortified foods (magnesium, niacin and synthetic
  /// folate caps in the source text).
  supplementAndFortified,
}

/// How a bound amount is expressed.
enum BudgetBasis {
  /// Absolute amount per window (per day / per week total).
  absolute,

  /// Amount per kg body weight per window (protein floor,
  /// methylmercury / cadmium weekly caps). Needs body weight.
  perKgBodyWeight,

  /// Percent of energy (macronutrient ranges, added-sugar and
  /// saturated-fat reference caps). Amount is the percent number
  /// (e.g. 45 means 45%); conversion uses the FULL window's
  /// reference energy ([BudgetEngine.referenceDailyEnergyKcal] x
  /// days in window) and the nutrient's kcal-per-gram — never the
  /// energy recorded so far, which would shrink the budget as the
  /// day fills up.
  percentOfEnergy,

  /// Amount per megajoule of energy (vitamin B1, niacin floors in
  /// the source text). Converted with the full window's reference
  /// energy, same rule as [percentOfEnergy].
  perMegajoule,
}

/// Nutrients whose only upper figure is an external (non-EFSA)
/// soft reference (P1-07): supplement vitamin C, choline and
/// phosphorus carry IOM ULs where EFSA set none. Their soft rows
/// are view-only by default — the reference amount and progress
/// show, but no over/warning verdict is issued — until the user
/// turns the soft-reference judgement switch on (Settings →
/// Nutrients, default off), at which point the row judges as a
/// soft cap and labels its institution/population/period.
/// Protein's 2x-PRI soft cap is EFSA-derived and is NOT in this
/// set: it always judges as before.
const Set<String> softReferenceNutrientIds = {
  'vitaminC',
  'choline',
  'phosphorus',
};

/// True for a budget row that is an external soft reference:
/// a [BudgetStrength.softLimit] upper bound on one of
/// [softReferenceNutrientIds]. The same nutrient's EFSA floor row
/// (vitamin C PRI, choline/phosphorus AI) is not a soft reference
/// and always evaluates normally.
bool isSoftReferenceBudget(NutrientBudget nb) =>
    nb.upper?.strength == BudgetStrength.softLimit &&
    softReferenceNutrientIds.contains(nb.nutrientId);

/// How authoritative a bound is. Only [official] upper bounds are EFSA
/// ULs; the UI must not present the others as hard limits.
enum BudgetStrength {
  /// EFSA PRI/AI (lower) or UL (upper).
  official,

  /// EFSA "safe level" where no UL was set (iron, manganese).
  safeLevel,

  /// Reference value, not a limit (WHO added-sugar reference,
  /// saturated-fat ≤10% energy, energy AR range).
  reference,

  /// Soft limit from a non-EFSA source or a "considered safe" figure
  /// (supplement vitamin C, protein 2x PRI).
  softLimit,
}

/// What "no upper limit" means for an entry. The two no-limit kinds
/// are opposites and must never collapse into one "not set" bucket
/// (GY's principle, 2026-12-19).
enum UpperLimitKind {
  /// A numeric upper bound applies — either on this entry itself
  /// (official UL / safe level / reference / soft limit) or, for the
  /// weekly level-5/6 supplement entries, as the all-source total
  /// cap recorded in levels 2-3. Behaviour unchanged from before.
  bounded,

  /// (A) No upper limit and relatively safe: authorities assessed
  /// the nutrient and set no UL (e.g. vitamin K1, B12, B1, B2,
  /// pantothenic acid, biotin, food potassium, carotenoids).
  /// Semantics: never alarms, never counts toward any over-limit
  /// verdict; status [BudgetStatus.noUpperLimitSafe] once any
  /// lower target is met (a floor, if present, still applies).
  noUpperLimitSafe,

  /// (B) No upper limit but lower is better: no safe amount, or
  /// only a toxicological reference point (BMDL) exists
  /// (cholesterol, alcohol, inorganic arsenic, lead, acrylamide,
  /// polycyclic aromatic hydrocarbons). Semantics: the total is
  /// accumulated and shown with status [BudgetStatus.lowerIsBetter];
  /// a reference point, when known, is kept for graded prompting
  /// only and must never be worded as "below this is safe".
  lowerIsBetter,
}

/// Outcome of comparing accumulated intake against a budget.
enum BudgetStatus {
  /// Within budget (upper bound not exceeded / lower bound reached).
  ok,

  /// At or above [BudgetEngine.warningThreshold] of the upper bound
  /// but not yet over it.
  warning,

  /// Upper bound exceeded. Check the bound's [BudgetStrength] before
  /// wording this to the user: exceeding a reference value is not
  /// exceeding a hard limit.
  over,

  /// Lower bound (recommended intake) not yet reached. Never reported
  /// for pure-upper-limit items, which must not be "topped up".
  belowTarget,

  /// No numeric bound configured (source sets none), or a bound that
  /// cannot be evaluated at all. Total is still accumulated. Only
  /// for [UpperLimitKind.bounded] entries whose cap lives elsewhere
  /// (weekly supplement entries pointing at the all-source total);
  /// the two no-limit kinds have their own statuses below.
  notSet,

  /// [UpperLimitKind.noUpperLimitSafe]: no upper limit, relatively
  /// safe. Not an alarm and not an over-limit verdict, however high
  /// the total; shown as "无上限（安全）". A lower target, if the
  /// entry has one, is still reported via [belowTarget] until met.
  noUpperLimitSafe,

  /// [UpperLimitKind.lowerIsBetter]: no safe amount / only a
  /// toxicological reference point. Total accumulated and shown as
  /// "越低越好"; graded prompting via
  /// [NutrientResult.exposureTier] when a reference point is known.
  /// Never "over" (there is no cap to exceed) and never "ok/safe".
  lowerIsBetter,

  /// Some in-scope records lack this nutrient, or an input the bound
  /// needs (body weight) is missing, so no firm verdict is possible.
  /// The total is a lower bound only. (Energy is never such an
  /// input: percent-of-energy bounds use the full window's
  /// reference energy, not recorded intake.)
  incompleteData,

  /// No records at all in the window: exposure is not zero, it is
  /// simply not recorded — "暂无法评估", no percent, no quota.
  noRecords,

  /// Records exist in the window but none in this row's source
  /// scope (e.g. a supplement-only row on a food-only day):
  /// not applicable here, distinct from unknown and from zero.
  notApplicable,
}

/// Presentation data state for one row (BUILD-17 fix, Astra E-5):
/// no-record / not-applicable / unknown / partial-known /
/// explicit-zero / known are mutually exclusive and must never
/// collapse into each other (blank week is not zero exposure).
enum BudgetDataState {
  noRecords,
  notApplicable,
  unknown,
  partialKnown,
  explicitZero,
  known,
}

/// One bound (floor or ceiling) of a nutrient budget.
class BudgetBound {
  const BudgetBound(
    this.amount, {
    this.basis = BudgetBasis.absolute,
    this.strength = BudgetStrength.official,
    this.comparator = BudgetComparator.lte,
  });
  final BudgetComparator comparator;

  /// Amount in the nutrient's canonical unit (see [NutrientUnits]),
  /// per kg, as a percent, or per MJ, depending on [basis].
  final double amount;
  final BudgetBasis basis;
  final BudgetStrength strength;
}

/// One nutrient's budget inside a level.
///
/// [lower] is the recommended intake to reach, [upper] the cap not to
/// exceed; either may be null (source sets none — not zero, not
/// unlimited). A budget with only an upper bound, or with
/// [pureUpperLimit] set, is a "pure upper limit" item: reaching the
/// line means stop, falling short is never a shortfall to fix.
class NutrientBudget {
  const NutrientBudget({
    required this.nutrientId,
    this.lower,
    this.upper,
    this.scope = SourceScope.allSources,
    this.pureUpperLimit = false,
    this.upperLimitKind = UpperLimitKind.bounded,
    this.referencePoint,
    this.kcalPerGram,
    this.note,
    this.ruleId,
    this.ruleVersion = 15,
    this.purpose,
    this.deferred = false,
    this.weeklyCumulative = false,
    this.dailyRuleInWeekly = false,
  }) : assert(
         upper == null || upperLimitKind == UpperLimitKind.bounded,
         'an entry with a numeric upper bound is bounded by definition',
       ),
       assert(
         referencePoint == null ||
             upperLimitKind == UpperLimitKind.lowerIsBetter,
         'a toxicological reference point only exists for '
         'lower-is-better entries',
       );

  /// Stable id, e.g. 'sodium', 'vitaminAPreformed', 'methylmercury'.
  final String nutrientId;
  final BudgetBound? lower;
  final BudgetBound? upper;
  final SourceScope scope;

  /// True for the daily level-2 "pure upper limit" items: even when a
  /// reference range is recorded in [lower]/[upper], never report
  /// [BudgetStatus.belowTarget].
  final bool pureUpperLimit;

  /// Which meaning of "no upper limit" applies (see [UpperLimitKind]).
  /// Defaults to [UpperLimitKind.bounded]; every entry without a
  /// numeric [upper] in the default tables is classified explicitly.
  final UpperLimitKind upperLimitKind;

  /// Toxicological reference point (e.g. EFSA BMDL) for
  /// [UpperLimitKind.lowerIsBetter] entries, expressed per window
  /// like a bound. NOT a safe budget: intake below it is not
  /// "safe", it only grades how strongly to prompt "lower is
  /// better" (see [NutrientResult.exposureTier]). Null when no
  /// reference point is known (cholesterol, alcohol).
  final BudgetBound? referencePoint;

  /// Energy density for [BudgetBasis.percentOfEnergy] conversion
  /// (carbohydrate/sugar 4, fat 9 kcal/g).
  final double? kcalPerGram;

  /// Source-text caveat (spike warnings, form restrictions, why a
  /// bound is left empty, ...). Shown to the user, never parsed.
  final String? note;
  final String? ruleId;
  final int ruleVersion;
  final RulePurpose? purpose;

  /// Deferred rule (phosphates ADI/copper ADI/supplemental DHA):
  /// position kept, labelled not-yet-evaluated, never passes silently.
  final bool deferred;

  /// Weekly-table row judged/displayed as a WEEK CUMULATIVE total
  /// (methylmercury / cadmium TWI and the lower-is-better
  /// toxicological reference points). Every other weekly row is a
  /// daily-derived bound x7 and displays as valid-day average +
  /// highest day + coverage (BUILD-17, Astra A20/M16): unrecorded
  /// days never dilute the average and unknown never reads 0%.
  final bool weeklyCumulative;

  /// Weekly-table row whose bound is a PER-DAY rule (nitrite ADI
  /// 0.07mg/kg/day): the bound amount is the daily amount, never
  /// multiplied by 7, and the row is judged by its highest day
  /// against that daily reference (Astra M16). One rule generates
  /// coefficient, unit, absolute amount and prompt in both tables.
  final bool dailyRuleInWeekly;
  String get ruleKey => '${ruleId ?? nutrientId}@v$ruleVersion';

  bool get hasBound => lower != null || upper != null;
}

/// One of the 7 levels in one table: a named group of nutrient
/// budgets checked together (lower level number = higher priority =
/// checked first).
class LevelDefinition {
  const LevelDefinition({
    required this.level,
    required this.window,
    required this.name,
    required this.nutrients,
  }) : assert(level >= 1 && level <= 7);

  final int level;
  final BudgetWindow window;
  final String name;
  final List<NutrientBudget> nutrients;
}

/// A single logged food/supplement's nutrient amounts (canonical
/// units).
///
/// A nutrient absent from [amounts] means "unknown", NOT zero. The
/// engine tracks that distinction so a missing label field can never
/// silently read as a clean bill of health.
class IntakeRecord {
  const IntakeRecord({
    required this.date,
    required this.amounts,
    this.source = IntakeSource.food,
    this.estimatedAmounts = const {},
    this.unknownNutrientIds = const {},
  });

  /// Calendar day the food was eaten (time of day ignored).
  final DateTime date;

  /// nutrientId -> amount in canonical unit.
  final Map<String, double> amounts;

  /// Food vs fortified food vs supplement, for [SourceScope] splits.
  final IntakeSource source;

  /// Portion of [amounts] that is estimated (three-column output:
  /// known / incl. estimate / missing count). Unknown != zero.
  final Map<String, double> estimatedAmounts;

  /// Nutrients whose true amount is only partly known on this
  /// record even though a known floor is present in [amounts]
  /// (free sugars: reported added sugar is a floor, the rest is
  /// unknown). Counted as missing for verdict honesty while the
  /// floor still accumulates (BUILD-17 single free-sugar caliber).
  final Set<String> unknownNutrientIds;
}

/// Result for one nutrient over one window.
class NutrientResult {
  const NutrientResult({
    required this.nutrientId,
    required this.total,
    required this.lowerBudget,
    required this.upperBudget,
    required this.lowerStrength,
    required this.upperStrength,
    this.lowerBasis,
    this.upperBasis,
    this.lowerRawAmount,
    this.upperRawAmount,
    required this.scope,
    required this.pureUpperLimit,
    required this.upperLimitKind,
    required this.referencePointBudget,
    required this.status,
    required this.missingRecords,
    required this.note,
    this.referenceEnergyKcal = BudgetEngine.referenceDailyEnergyKcal,
    this.referenceEnergyIsPersonal = false,
    this.estimatedTotal = 0,
    this.ruleKey = '',
    this.deferred = false,
    this.upperComparator = BudgetComparator.lte,
    this.weeklyCumulative = false,
    this.windowDays = 1,
    this.validDays = 0,
    this.highestDayTotal,
    this.highestDay,
    this.dailyRuleInWeekly = false,
    this.inScopeRecordCount = -1,
    this.windowRecordCount = -1,
    this.knownRecordCount = -1,
    this.recordedDays = 0,
    this.perDayTotals = const {},
    this.softReference = false,
    this.softReferenceOn = false,
  });

  final String nutrientId;

  /// Accumulated in-scope amount over the window (lower bound if
  /// [missingRecords] > 0).
  final double total;

  /// Bounds resolved to absolute window amounts, or null when the
  /// source sets none or an input (body weight) is missing.
  final double? lowerBudget;
  final double? upperBudget;
  final BudgetStrength? lowerStrength;
  final BudgetStrength? upperStrength;

  /// Basis and raw (unconverted) amount of each bound, so the UI can
  /// label e.g. a saturated-fat cap as "≤10%能量参考上限" and a
  /// total-fat range as "区间20–35%能量" instead of presenting the
  /// converted grams as a bare hard limit. Null when no bound.
  final BudgetBasis? lowerBasis;
  final BudgetBasis? upperBasis;
  final double? lowerRawAmount;
  final double? upperRawAmount;
  final SourceScope scope;
  final bool pureUpperLimit;

  /// Which meaning of "no upper limit" applies to this entry, so the
  /// UI can label it ("无上限（安全）" vs "越低越好") even when
  /// [status] is [BudgetStatus.incompleteData].
  final UpperLimitKind upperLimitKind;

  /// Toxicological reference point resolved to an absolute window
  /// amount, or null when none is known or body weight is missing.
  /// Never a safe budget (see [NutrientBudget.referencePoint]).
  final double? referencePointBudget;

  final BudgetStatus status;

  /// In-scope records in the window that did not report this nutrient.
  final int missingRecords;
  final String? note;

  /// Full-day reference energy (kcal/day) this result's
  /// percent-of-energy / per-MJ bounds were converted with: the
  /// personal TDEE when profile data allows computing one, else
  /// [BudgetEngine.referenceDailyEnergyKcal] (2000 kcal fallback).
  /// Carried on the result so UI labels state the actual basis
  /// instead of hard-coding 2000.
  final double referenceEnergyKcal;

  /// True when [referenceEnergyKcal] is a personal TDEE estimate,
  /// false when it is the 2000 kcal fallback (profile incomplete).
  final bool referenceEnergyIsPersonal;
  final double estimatedTotal;
  final String ruleKey;
  final bool deferred;
  final BudgetComparator upperComparator;
  final bool weeklyCumulative;

  /// Days in the evaluated window (1 daily, 7 weekly).
  final int windowDays;

  /// Days carrying at least one in-scope record that reports this
  /// nutrient (explicit zero counts, unknown does not).
  final int validDays;

  /// Largest single-day in-scope total and its date, for weekly
  /// daily-average / highest-day display. Null when no valid day.
  final double? highestDayTotal;
  final DateTime? highestDay;

  /// Bound is a per-day rule shown in the weekly table (nitrite).
  final bool dailyRuleInWeekly;

  /// Records in the window inside this row's source scope, records
  /// in the window overall, and in-scope records that report this
  /// nutrient. -1 = not supplied (hand-built results in tests);
  /// the engine always supplies real counts.
  final int inScopeRecordCount;
  final int windowRecordCount;
  final int knownRecordCount;

  /// Days with at least one in-scope record (reported or not).
  /// Distinct from [validDays] (days with a reported value):
  /// coverage labels must say which one they mean.
  final int recordedDays;

  /// Known in-scope total per calendar day (explicit-zero days
  /// included, unknown days absent).
  final Map<DateTime, double> perDayTotals;

  /// This row is an external soft reference (P1-07, see
  /// [isSoftReferenceBudget]).
  final bool softReference;

  /// The user's soft-reference judgement switch was on for this
  /// evaluation. Soft-reference rows judge (over/warning) only
  /// when this is true; off (the default) they are view-only and
  /// must never read as a verdict in status, colour or wording.
  final bool softReferenceOn;

  /// Mutually exclusive presentation state (see [BudgetDataState]).
  BudgetDataState get dataState {
    if (windowRecordCount >= 0) {
      if (windowRecordCount == 0) return BudgetDataState.noRecords;
      if (inScopeRecordCount == 0) return BudgetDataState.notApplicable;
      if (knownRecordCount == 0) return BudgetDataState.unknown;
    } else if (total == 0 && missingRecords > 0 && estimatedTotal == 0) {
      return BudgetDataState.unknown;
    }
    if (total == 0 && missingRecords == 0) {
      return BudgetDataState.explicitZero;
    }
    if (missingRecords > 0) return BudgetDataState.partialKnown;
    return BudgetDataState.known;
  }

  bool get isNoRecords => dataState == BudgetDataState.noRecords;
  bool get isNotApplicable => dataState == BudgetDataState.notApplicable;

  /// Valid-day average (total / validDays); null when no valid
  /// day — unknown, never a fabricated 0 average.
  double? get dailyAverage => validDays == 0 ? null : total / validDays;

  /// True when records exist but nothing is known about this
  /// nutrient. Percent must hide, never show 0% (Astra A10).
  /// No-record and not-applicable are separate states, not unknown.
  bool get isUnknown => dataState == BudgetDataState.unknown;

  double get knownTotal => total - estimatedTotal;
  bool get hasUnknown => missingRecords > 0;

  /// Fraction of the upper bound used (1.0 = exactly at the cap).
  double? get fractionOfUpperLimit =>
      (upperBudget == null || upperBudget == 0) ? null : total / upperBudget!;

  /// Fraction of the recommended intake reached.
  double? get fractionOfLowerTarget =>
      (lowerBudget == null || lowerBudget == 0) ? null : total / lowerBudget!;

  /// Amount left before hitting the upper bound (negative = over).
  double? get remainingToUpperLimit =>
      upperBudget == null ? null : upperBudget! - total;

  /// Amount still needed to reach the recommended intake
  /// (negative = already past it).
  double? get shortfallToLowerTarget =>
      lowerBudget == null ? null : lowerBudget! - total;

  /// Total as a fraction of the toxicological reference point
  /// (1.0 = at the BMDL). Only for lower-is-better entries with a
  /// known reference point. A fraction below 1 does NOT mean safe.
  double? get fractionOfReferencePoint =>
      (referencePointBudget == null || referencePointBudget == 0)
      ? null
      : total / referencePointBudget!;

  /// Graded prompt level for lower-is-better entries, by
  /// [fractionOfReferencePoint]: 0 = no intake recorded,
  /// 1 = below half the reference point, 2 = half to below the
  /// reference point, 3 = at/above it but below twice it,
  /// 4 = at least twice it. Higher tier = prompt more strongly.
  /// Tier 1 is not "safe" — there is no safe tier. Null when no
  /// reference point is known/resolvable. With missing records the
  /// tier is a minimum (true total can only be higher).
  int? get exposureTier {
    final f = fractionOfReferencePoint;
    if (f == null) return null;
    if (f == 0) return 0;
    if (f < 0.5) return 1;
    if (f < 1) return 2;
    if (f < 2) return 3;
    return 4;
  }
}

/// Result for one level over one window.
class LevelResult {
  const LevelResult({required this.definition, required this.nutrients});

  final LevelDefinition definition;
  final List<NutrientResult> nutrients;

  /// Worst status across the level's nutrients, in severity order:
  /// over > incompleteData > warning > belowTarget > lowerIsBetter
  /// > notSet > noUpperLimitSafe > ok. incompleteData outranks
  /// warning/belowTarget because an unknown total must not be
  /// presented as a near-miss verdict. lowerIsBetter is an
  /// informational prompt, not an alarm, so it ranks below
  /// belowTarget; noUpperLimitSafe never alarms at all.
  BudgetStatus get status {
    const severity = [
      BudgetStatus.over,
      BudgetStatus.incompleteData,
      BudgetStatus.warning,
      BudgetStatus.belowTarget,
      BudgetStatus.lowerIsBetter,
      BudgetStatus.notSet,
      BudgetStatus.noUpperLimitSafe,
      BudgetStatus.noRecords,
      BudgetStatus.notApplicable,
      BudgetStatus.ok,
    ];
    for (final s in severity) {
      if (nutrients.any((n) => n.status == s)) return s;
    }
    return BudgetStatus.ok;
  }
}

/// Canonical units the engine expects amounts in. Chosen to match
/// OpenNutriTracker's existing nutrient fields where they exist
/// (grams for macros, milligrams/micrograms for micros) so
/// integration needs no rescaling.
abstract final class NutrientUnits {
  static const Map<String, String> canonical = {
    'energy': 'kcal',
    'protein': 'g',
    'fat': 'g',
    'saturatedFat': 'g',
    'transFat': 'g',
    'carbohydrates': 'g',
    'addedSugars': 'g',
    'freeSugars': 'g',
    'fibre': 'g',
    'linoleicAcid': 'g',
    'alphaLinolenicAcid': 'g',
    'omega3EpaDha': 'mg',
    'water': 'mL',
    'salt': 'g',
    'sodium': 'mg',
    'potassium': 'mg',
    'calcium': 'mg',
    'iron': 'mg',
    'magnesium': 'mg',
    'zinc': 'mg',
    'copper': 'mg',
    'manganese': 'mg',
    'molybdenum': 'µg',
    'phosphorus': 'mg',
    'cholesterol': 'mg',
    'caffeine': 'mg',
    'alcohol': 'g',
    'vitaminAPreformed': 'µg RE',
    'vitaminATotalRE': 'µg RE',
    'carotenoids': 'µg',
    'vitaminC': 'mg',
    'vitaminD': 'µg',
    'vitaminD2': 'µg',
    'vitaminD3': 'µg',
    'vitaminK2': 'µg',
    'vitaminE': 'mg',
    'vitaminK1': 'µg',
    'vitaminB1': 'mg',
    'vitaminB2': 'mg',
    'vitaminB6': 'mg',
    'vitaminB12': 'µg',
    'niacinNE': 'mg NE',
    'nicotinamide': 'mg',
    'nicotinicAcid': 'mg',
    'pantothenicAcid': 'mg',
    'biotin': 'µg',
    'folateDFE': 'µg DFE',
    'folicAcidSynthetic': 'µg',
    'choline': 'mg',
    'iodine': 'µg',
    'selenium': 'µg',
    'fluoride': 'mg',
    'chromium': 'µg',
    // Contaminants: weekly caps are per kg body weight where set.
    'methylmercury': 'µg',
    'cadmium': 'µg',
    'inorganicArsenic': 'µg',
    'lead': 'µg',
    'acrylamide': 'µg',
    'polycyclicAromaticHydrocarbons': 'µg',
    'nitrite': 'mg',
    'supplementalDha': 'mg',
    'sulfite': 'mg',
    'dryResidue': 'mg',
    'bicarbonate': 'mg',
    'chloride': 'mg',
  };
}

/// Salt <-> sodium conversion (EU labels declare salt,
/// OpenNutriTracker stores sodium, Open Food Facts provides both
/// `salt_100g` and `sodium_100g`).
///
/// EU labelling convention: salt = sodium x 2.5.
abstract final class SaltSodium {
  static const double factor = 2.5;

  /// Basis markers stored on a food whose label gave BOTH salt and
  /// sodium and the two disagree (P1-01): which printed value the
  /// user chose to count by. Both printed values stay stored as-is
  /// (the original label is never overwritten by a conversion);
  /// only the counting resolution follows the choice.
  static const String basisSalt = 'salt';
  static const String basisSodium = 'sodium';

  /// Only the two markers above are a recorded choice. Anything
  /// else (null, '' from a cleared paste, a junk cell in an old or
  /// third-party CSV) is unresolved and must prompt / note as such
  /// everywhere, never bypass the choice dialog (fix26.20 row7).
  static String? normalizeBasis(String? basis) =>
      (basis == basisSalt || basis == basisSodium) ? basis : null;

  /// Sodium in mg from salt in g.
  static double sodiumMgFromSaltG(double saltG) => saltG / factor * 1000;

  /// Salt in g from sodium in mg.
  static double saltGFromSodiumMg(double sodiumMg) => sodiumMg / 1000 * factor;

  /// True when a label's salt (g) and sodium (mg) cannot both be
  /// right under salt = sodium x 2.5, beyond label rounding.
  /// EU labels print salt to 0.1 g (= 40 mg sodium steps, so the
  /// printed salt alone can be ~20 mg of sodium away from the true
  /// value) and sodium is often rounded too, hence a 25 mg floor
  /// plus 10% of the larger reading. Either side unknown, or a
  /// non-finite/negative reading, is not a conflict to prompt on:
  /// unknown stays unknown and implausible values are the
  /// plausibility checks' job, not this one's.
  static bool hasConflict({double? sodiumMg, double? saltG}) {
    if (sodiumMg == null || saltG == null) return false;
    if (!sodiumMg.isFinite || !saltG.isFinite) return false;
    if (sodiumMg < 0 || saltG < 0) return false;
    final fromSalt = sodiumMgFromSaltG(saltG);
    final larger = fromSalt > sodiumMg ? fromSalt : sodiumMg;
    final tolerance = larger * 0.10 > 25 ? larger * 0.10 : 25.0;
    return (fromSalt - sodiumMg).abs() > tolerance;
  }

  /// Resolve a sodium amount (mg) from whatever a label/database
  /// gave. Exactly one quantity is ever returned — salt and sodium
  /// are never accumulated twice. When the user has chosen a
  /// [basis] for a conflicting pair, that printed value counts;
  /// without a choice a directly reported sodium value is
  /// preferred and salt is the fallback conversion. Null when
  /// neither is known (unknown, not zero).
  static double? resolveSodiumMg({
    double? sodiumMg,
    double? saltG,
    String? basis,
  }) {
    if (basis == basisSalt && saltG != null) {
      return sodiumMgFromSaltG(saltG);
    }
    if (basis == basisSodium && sodiumMg != null) return sodiumMg;
    if (sodiumMg != null) return sodiumMg;
    if (saltG != null) return sodiumMgFromSaltG(saltG);
    return null;
  }
}

/// The accumulation engine. Stateless; all inputs are parameters.
abstract final class BudgetEngine {
  /// Fraction of an upper bound at which status becomes
  /// [BudgetStatus.warning].
  static const double warningThreshold = 0.8;

  /// Full-day reference energy (kcal/day) used to convert
  /// percent-of-energy and per-MJ bounds into grams/mg for the
  /// whole window. Labelled reference, not a personal target: the
  /// energy row itself carries EFSA's reference-body AR range
  /// 2220-2560 kcal, and GY's text works with the same order of
  /// magnitude (saturated fat ≤10% energy "约20g", added sugar
  /// <10% "1800 kcal约45g", linoleic acid 4% "约8g"). 2000 kcal
  /// gives saturated-fat reference cap 22.2 g, total-fat range
  /// 44-78 g, carbohydrate range 225-300 g. This is the FALLBACK
  /// when profile data cannot yield a personal TDEE (see
  /// [estimatePersonalEnergy]); callers pass the personal TDEE as
  /// `referenceEnergyKcal` with `referenceEnergyIsPersonal: true`
  /// when they have one, and percent-of-energy bounds (total fat
  /// 20-35%, saturated fat <10%, ...) then scale with the person,
  /// not with 2000. What must never happen is scaling by energy
  /// recorded so far. Reference values stay reference values at
  /// any basis — never hard limits (EFSA-first principle).
  static const double referenceDailyEnergyKcal = 2000;

  /// Evaluate daily-table levels against the records of a single
  /// calendar day. [bodyWeightKg] is needed for per-kg bounds
  /// (protein floor); without it those report incompleteData.
  /// [referenceEnergyKcal] is the FULL day's reference energy for
  /// percent-of-energy / per-MJ conversion (see
  /// [referenceDailyEnergyKcal]); recorded energy never scales a
  /// budget.
  static List<LevelResult> evaluateDay(
    List<LevelDefinition> levels,
    List<IntakeRecord> records,
    DateTime day, {
    double? bodyWeightKg,
    double referenceEnergyKcal = referenceDailyEnergyKcal,
    bool referenceEnergyIsPersonal = false,
    bool softReferenceEnabled = false,
    int dayStartOffsetMinutes = 0,
  }) {
    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(const Duration(days: 1));
    return _evaluate(
      levels,
      records,
      start,
      end,
      bodyWeightKg: bodyWeightKg,
      referenceEnergyKcal: referenceEnergyKcal,
      referenceEnergyIsPersonal: referenceEnergyIsPersonal,
      softReferenceEnabled: softReferenceEnabled,
      dayStartOffsetMinutes: dayStartOffsetMinutes,
      windowDays: 1,
    );
  }

  /// Evaluate weekly-table levels against the ISO week (Mon-Sun)
  /// containing [dayInWeek]. [bodyWeightKg] is needed for the
  /// methylmercury / cadmium per-kg caps.
  static List<LevelResult> evaluateWeek(
    List<LevelDefinition> levels,
    List<IntakeRecord> records,
    DateTime dayInWeek, {
    double? bodyWeightKg,
    double referenceEnergyKcal = referenceDailyEnergyKcal,
    bool referenceEnergyIsPersonal = false,
    bool softReferenceEnabled = false,
    int dayStartOffsetMinutes = 0,
  }) {
    final day = DateTime(dayInWeek.year, dayInWeek.month, dayInWeek.day);
    final monday = day.subtract(Duration(days: day.weekday - 1));
    final nextMonday = monday.add(const Duration(days: 7));
    return _evaluate(
      levels,
      records,
      monday,
      nextMonday,
      bodyWeightKg: bodyWeightKg,
      referenceEnergyKcal: referenceEnergyKcal,
      referenceEnergyIsPersonal: referenceEnergyIsPersonal,
      softReferenceEnabled: softReferenceEnabled,
      dayStartOffsetMinutes: dayStartOffsetMinutes,
      windowDays: 7,
    );
  }

  /// Evaluate against a rolling 7-day window ending on [lastDay]
  /// (inclusive). Weekly averaging in GY's framework is about
  /// habitual intake, not calendar boundaries; both are offered and
  /// the UI can choose.
  static List<LevelResult> evaluateRolling7Days(
    List<LevelDefinition> levels,
    List<IntakeRecord> records,
    DateTime lastDay, {
    double? bodyWeightKg,
    double referenceEnergyKcal = referenceDailyEnergyKcal,
    bool referenceEnergyIsPersonal = false,
    bool softReferenceEnabled = false,
    int dayStartOffsetMinutes = 0,
  }) {
    final endDay = DateTime(lastDay.year, lastDay.month, lastDay.day);
    final start = endDay.subtract(const Duration(days: 6));
    final end = endDay.add(const Duration(days: 1));
    return _evaluate(
      levels,
      records,
      start,
      end,
      bodyWeightKg: bodyWeightKg,
      referenceEnergyKcal: referenceEnergyKcal,
      referenceEnergyIsPersonal: referenceEnergyIsPersonal,
      softReferenceEnabled: softReferenceEnabled,
      dayStartOffsetMinutes: dayStartOffsetMinutes,
      windowDays: 7,
    );
  }

  static List<LevelResult> _evaluate(
    List<LevelDefinition> levels,
    List<IntakeRecord> records,
    DateTime start,
    DateTime end, {
    double? bodyWeightKg,
    required double referenceEnergyKcal,
    bool referenceEnergyIsPersonal = false,
    bool softReferenceEnabled = false,
    int dayStartOffsetMinutes = 0,
    required int windowDays,
  }) {
    // fix26.60 (row22 residual): bucket by logical day, not
    // calendar date — a 02:00 record under a 04:00 day-start
    // belongs to the previous logical day, as in diary/Límites/
    // trends. Bare-midnight day labels stay on their named day
    // (DayBoundaryCalc.dayLabelOf).
    final inWindow = records.where((r) {
      final d = DayBoundaryCalc.dayLabelOf(r.date, dayStartOffsetMinutes);
      return !d.isBefore(start) && d.isBefore(end);
    }).toList();

    // Percent-of-energy / per-MJ bounds convert against the FULL
    // window's reference energy (daily reference x days), never
    // against energy recorded so far: budgets are whole-day /
    // whole-week figures from the first record onwards, including
    // on an empty day.
    final windowReferenceEnergyKcal = referenceEnergyKcal * windowDays;

    // Triage order: level 1 first (highest priority / easiest to exceed).
    final indexed = levels.asMap().entries.toList()
      ..sort((a, b) {
        final c = a.value.level.compareTo(b.value.level);
        return c != 0 ? c : a.key.compareTo(b.key);
      });
    final sorted = [for (final e in indexed) e.value];

    return [
      for (final level in sorted)
        LevelResult(
          definition: level,
          nutrients: [
            for (final nb in level.nutrients)
              _evaluateNutrient(
                nb,
                inWindow,
                bodyWeightKg: bodyWeightKg,
                windowReferenceEnergyKcal: windowReferenceEnergyKcal,
                referenceEnergyKcal: referenceEnergyKcal,
                referenceEnergyIsPersonal: referenceEnergyIsPersonal,
                softReferenceEnabled: softReferenceEnabled,
                dayStartOffsetMinutes: dayStartOffsetMinutes,
                windowDays: windowDays,
              ),
          ],
        ),
    ];
  }

  static bool _inScope(SourceScope scope, IntakeSource source) =>
      switch (scope) {
        SourceScope.allSources => true,
        SourceScope.foodOnly => source != IntakeSource.supplement,
        SourceScope.supplementOnly => source == IntakeSource.supplement,
        SourceScope.supplementAndFortified => source != IntakeSource.food,
      };

  /// Resolve a bound to an absolute window amount, or null when an
  /// input it needs (body weight) is missing. Percent-of-energy and
  /// per-MJ bounds always resolve: they convert against the full
  /// window's reference energy, not recorded intake.
  static double? _resolve(
    BudgetBound? bound,
    NutrientBudget nb, {
    double? bodyWeightKg,
    required double windowReferenceEnergyKcal,
  }) {
    if (bound == null) return null;
    return switch (bound.basis) {
      BudgetBasis.absolute => bound.amount,
      BudgetBasis.perKgBodyWeight =>
        bodyWeightKg == null ? null : bound.amount * bodyWeightKg,
      BudgetBasis.percentOfEnergy =>
        nb.kcalPerGram == null
            ? null
            : bound.amount / 100 * windowReferenceEnergyKcal / nb.kcalPerGram!,
      // kcal -> MJ: x 0.004184.
      BudgetBasis.perMegajoule =>
        bound.amount * windowReferenceEnergyKcal * 0.004184,
    };
  }

  static NutrientResult _evaluateNutrient(
    NutrientBudget nb,
    List<IntakeRecord> inWindow, {
    double? bodyWeightKg,
    required double windowReferenceEnergyKcal,
    double referenceEnergyKcal = referenceDailyEnergyKcal,
    bool referenceEnergyIsPersonal = false,
    bool softReferenceEnabled = false,
    int dayStartOffsetMinutes = 0,
    int windowDays = 1,
  }) {
    var total = 0.0;
    var estimated = 0.0;
    var missing = 0;
    var inScopeRecords = 0;
    var knownRecords = 0;
    final recordedDaySet = <DateTime>{};
    final perDay = <DateTime, double>{};
    // fix26.43 (row24): measured-only per-day totals. The nitrite
    // peak judgement must exclude the estimated portion exactly
    // like every other row's total-estimated judgement.
    final perDayMeasured = <DateTime, double>{};
    for (final r in inWindow) {
      if (!_inScope(nb.scope, r.source)) continue;
      inScopeRecords++;
      recordedDaySet.add(
        DayBoundaryCalc.dayLabelOf(r.date, dayStartOffsetMinutes),
      );
      final v = r.amounts[nb.nutrientId];
      if (v == null) {
        missing++;
      } else {
        knownRecords++;
        total += v;
        estimated += r.estimatedAmounts[nb.nutrientId] ?? 0;
        final day = DayBoundaryCalc.dayLabelOf(r.date, dayStartOffsetMinutes);
        perDay[day] = (perDay[day] ?? 0) + v;
        perDayMeasured[day] =
            (perDayMeasured[day] ?? 0) +
            (v - (r.estimatedAmounts[nb.nutrientId] ?? 0));
        // Known floor present but remainder unknown (free sugars).
        if (r.unknownNutrientIds.contains(nb.nutrientId)) missing++;
      }
    }
    DateTime? highestDay;
    double? highestDayTotal;
    final sortedDays = perDay.keys.toList()..sort();
    for (final day in sortedDays) {
      final v = perDay[day]!;
      if (highestDayTotal == null || v > highestDayTotal) {
        highestDayTotal = v;
        highestDay = day;
      }
    }

    // A per-day rule shown in the weekly table (nitrite ADI)
    // resolves against ONE day, never the 7-day window (M16).
    final boundWindowEnergyKcal = nb.dailyRuleInWeekly
        ? windowReferenceEnergyKcal / windowDays
        : windowReferenceEnergyKcal;
    final lower = _resolve(
      nb.lower,
      nb,
      bodyWeightKg: bodyWeightKg,
      windowReferenceEnergyKcal: boundWindowEnergyKcal,
    );
    final upper = _resolve(
      nb.upper,
      nb,
      bodyWeightKg: bodyWeightKg,
      windowReferenceEnergyKcal: boundWindowEnergyKcal,
    );
    // Reference point resolution never blocks a verdict: without
    // body weight the entry still reports lowerIsBetter, just with
    // no tier.
    final referencePoint = _resolve(
      nb.referencePoint,
      nb,
      bodyWeightKg: bodyWeightKg,
      windowReferenceEnergyKcal: windowReferenceEnergyKcal,
    );
    // A bound exists in the definition but could not be resolved
    // (missing body weight): no firm verdict.
    final unresolvable =
        (nb.lower != null && lower == null) ||
        (nb.upper != null && upper == null);

    final BudgetStatus status;
    final strict = nb.upper?.comparator == BudgetComparator.lt;
    // Daily-rule rows judge the highest day against the daily
    // reference; every other row judges the window total (weekly
    // rows: the week total against the week bound, so a partial
    // known total already past the bound is a proven excess).
    // fix26.13 H3: proven excess judges measured known only;
    // estimates are split out, never judged as measured.
    final judgedTotal = nb.dailyRuleInWeekly
        ? perDayMeasured.values.fold<double>(0, (m, v) => v > m ? v : m)
        : total - estimated;
    // P1-07: an external soft reference (vitamin C / choline /
    // phosphorus IOM figures) does not judge while the user's
    // soft-reference switch is off (the default): no over, no
    // warning, and the level aggregate must not inherit a verdict
    // from it either. Amount/progress still show for viewing.
    final softReference = isSoftReferenceBudget(nb);
    final softReferenceOff = softReference && !softReferenceEnabled;
    if (!softReferenceOff &&
        upper != null &&
        (strict ? judgedTotal >= upper : judgedTotal > upper) &&
        // A strict bound at exactly 0 with no known record is not
        // an excess; judgedTotal>0 or a known record must exist.
        (judgedTotal > 0 || knownRecords > 0)) {
      // A proven excess stays "over" even if other records are
      // missing: missing data can only make the true total higher.
      status = BudgetStatus.over;
    } else if (inWindow.isEmpty) {
      // Blank window: not zero exposure, simply unrecorded.
      status = BudgetStatus.noRecords;
    } else if (inScopeRecords == 0) {
      status = BudgetStatus.notApplicable;
    } else if (softReferenceOff) {
      // View-only soft reference: data states above still apply,
      // everything verdict-shaped stops here (P1-07).
      status = BudgetStatus.notSet;
    } else if (unresolvable) {
      status = BudgetStatus.incompleteData;
    } else if (windowDays > 1 &&
        perDay.length < windowDays &&
        nb.hasBound &&
        !nb.deferred) {
      // Weekly coverage below 7/7: the valid-day average is shown
      // with its coverage, but a full-week verdict is not yet
      // possible (unrecorded days are unknown, not zero). A proven
      // excess above already returned over.
      status = BudgetStatus.incompleteData;
    } else if (missing > 0 &&
        !(nb.upper == null && lower != null && judgedTotal >= lower)) {
      // Missing records: unknown total. Exception: a floor-only
      // budget already reached on known records stays reached.
      // fix26.45 (row25, GY 2026-12-29 adequacy claim): reached
      // means measured-reached — an estimated portion never
      // counts toward meeting a floor, exactly like the upper
      // judgement above.
      status = BudgetStatus.incompleteData;
    } else if (upper != null &&
        upper > 0 &&
        judgedTotal >= upper * warningThreshold) {
      status = BudgetStatus.warning;
    } else if (lower != null && !nb.pureUpperLimit && judgedTotal < lower) {
      // A floor still applies to no-upper-limit-safe entries: "no
      // cap" does not cancel "reach the recommended intake".
      status = BudgetStatus.belowTarget;
    } else if (nb.upperLimitKind == UpperLimitKind.lowerIsBetter) {
      // No cap to exceed and never "safe": accumulate and prompt.
      status = BudgetStatus.lowerIsBetter;
    } else if (nb.upperLimitKind == UpperLimitKind.noUpperLimitSafe) {
      // Never alarms, however high the total.
      status = BudgetStatus.noUpperLimitSafe;
    } else if (!nb.hasBound) {
      // Bounded entry whose cap lives in another entry's total
      // (weekly supplement entries): nothing to judge here.
      status = BudgetStatus.notSet;
    } else {
      status = BudgetStatus.ok;
    }

    return NutrientResult(
      nutrientId: nb.nutrientId,
      total: total,
      lowerBudget: lower,
      upperBudget: upper,
      lowerStrength: nb.lower?.strength,
      upperStrength: nb.upper?.strength,
      lowerBasis: nb.lower?.basis,
      upperBasis: nb.upper?.basis,
      lowerRawAmount: nb.lower?.amount,
      upperRawAmount: nb.upper?.amount,
      scope: nb.scope,
      pureUpperLimit: nb.pureUpperLimit,
      upperLimitKind: nb.upperLimitKind,
      referencePointBudget: referencePoint,
      status: status,
      missingRecords: missing,
      note: nb.note,
      referenceEnergyKcal: referenceEnergyKcal,
      referenceEnergyIsPersonal: referenceEnergyIsPersonal,
      estimatedTotal: estimated,
      ruleKey: nb.ruleKey,
      deferred: nb.deferred,
      upperComparator: nb.upper?.comparator ?? BudgetComparator.lte,
      weeklyCumulative: nb.weeklyCumulative,
      windowDays: windowDays,
      validDays: perDay.length,
      highestDayTotal: highestDayTotal,
      highestDay: highestDay,
      dailyRuleInWeekly: nb.dailyRuleInWeekly,
      inScopeRecordCount: inScopeRecords,
      windowRecordCount: inWindow.length,
      knownRecordCount: knownRecords,
      recordedDays: recordedDaySet.length,
      perDayTotals: Map.unmodifiable(perDay),
      softReference: softReference,
      softReferenceOn: softReference && softReferenceEnabled,
    );
  }
}

// ---------------------------------------------------------------------------
// Default definitions, filled 2026-12-19 from GY's own text
// (adult male, EFSA basis). Amounts are canonical units per window:
// daily table = per day; weekly table = per week total (source daily
// average x 7). Bounds the source does not set stay null.
// ---------------------------------------------------------------------------

/// EFSA 2017 nitrite ADI: 0.07 mg nitrite ion / kg body weight /
/// DAY. Single rule source for both tables (Astra M16): daily and
/// weekly rows generate coefficient, unit, absolute amount and
/// prompt from this one constant; the weekly row never shows a
/// 7x coefficient beside an unmultiplied amount.
const double nitriteAdiMgPerKgDay = 0.07;

/// Daily table: checked every day, accumulate per day, stop at cap.
const List<LevelDefinition> defaultDailyLevelDefinitions = [
  LevelDefinition(
    level: 1,
    window: BudgetWindow.daily,
    name: 'T1 污染物与暴露',
    nutrients: [
      NutrientBudget(
        nutrientId: 'phosphorus',
        ruleId: 'phosphates-adi',
        purpose: RulePurpose.exposure,
        upper: BudgetBound(40, basis: BudgetBasis.perKgBodyWeight),
        pureUpperLimit: true,
        note:
            '磷酸盐组ADI（按膳食总磷估算）40mg元素磷/kg体重/日（EFSA 2019，天然+添加）；添加磷另列明细，未知不妨碍总磷判断；中重度肾功能下降不套用',
      ),
      NutrientBudget(
        nutrientId: 'copper',
        ruleId: 'copper-adi',
        purpose: RulePurpose.exposure,
        upper: BudgetBound(0.07, basis: BudgetBasis.perKgBodyWeight),
        pureUpperLimit: true,
        note:
            '铜ADI 0.07mg/kg体重/日（EFSA 2023，全来源元素铜）；成人UL 5mg/日与AI见周表，三视图并列不相加；无体重只暂停本行',
      ),
      NutrientBudget(
        nutrientId: 'nitrite',
        // EFSA 2017 ADI 0.07mg亚硝酸根/kg/天：按日判定（BUILD-17），
        // 周表只列有效日均/最高日，不按周总量放宽。
        upper: BudgetBound(
          nitriteAdiMgPerKgDay,
          basis: BudgetBasis.perKgBodyWeight,
        ),
        pureUpperLimit: true,
        note: '亚硝酸盐（以亚硝酸根计）按日核对；EFSA 2017 ADI 0.07mg/kg体重/日',
      ),
    ],
  ),
  LevelDefinition(
    level: 2,
    window: BudgetWindow.daily,
    name: 'T2 营养素上限',
    nutrients: [
      NutrientBudget(
        nutrientId: 'calcium',
        lower: BudgetBound(950),
        upper: BudgetBound(2500),
        note:
            '生效参考EFSA成人PRI 950mg/天（本行唯一下限判定母，65岁以上取IOM老年人RDA 1200mg，见定义标注）；个人目标如1000mg只作参考，不双判定；所有来源合计，按元素钙；单次≤500mg吸收更好；菠菜含草酸钙吸收差别算满；碳酸钙随餐、柠檬酸钙可空腹；与铁、锌补剂间隔约2小时',
      ),
      NutrientBudget(
        nutrientId: 'vitaminB6',
        lower: BudgetBound(1.7),
        upper: BudgetBound(12),
        note: '所有来源合计',
      ),
      NutrientBudget(
        nutrientId: 'magnesium',
        upper: BudgetBound(250),
        scope: SourceScope.supplementAndFortified,
        note: '只计补剂+强化食品，按元素镁；氧化镁吸收差易腹泻，柠檬酸镁、甘氨酸镁较好',
      ),
      NutrientBudget(
        nutrientId: 'nicotinamide',
        upper: BudgetBound(900),
        scope: SourceScope.supplementAndFortified,
        note: '烟酰胺，只计补剂+强化食品',
      ),
      NutrientBudget(
        nutrientId: 'nicotinicAcid',
        upper: BudgetBound(10),
        scope: SourceScope.supplementAndFortified,
        note:
            '烟酸（形式）EFSA UL 10mg/天：分母只计补剂+强化食品中的烟酸形式，普通食物NE不计；'
            '未分型NE待核、不计入此行比例（524%类读数是补剂形式超UL，不是全来源烟酸超量）',
      ),
      NutrientBudget(
        nutrientId: 'folicAcidSynthetic',
        upper: BudgetBound(1000), // µg
        scope: SourceScope.supplementAndFortified,
        note: 'T2占用=F+G+S（合成叶酸+强化5-MTHF+补剂5-MTHF），天然叶酸不占',
      ),
      NutrientBudget(
        nutrientId: 'supplementalDha',
        ruleId: 'supplemental-dha',
        purpose: RulePurpose.supplementReview,
        scope: SourceScope.supplementAndFortified,
        upper: BudgetBound(1000, strength: BudgetStrength.safeLevel),
        pureUpperLimit: true,
        note: '补充DHA专项安全水平1000mg/日（非UL）：逐来源EPA/DHA<0.3才计，EPA未知待核，食物DHA不计',
      ),
    ],
  ),
  LevelDefinition(
    level: 3,
    window: BudgetWindow.daily,
    name: 'T3 日常控制',
    nutrients: [
      NutrientBudget(
        nutrientId: 'sodium',
        upper: BudgetBound(
          2000,
          comparator: BudgetComparator.lt,
        ), // mg; WHO <2000严格
        pureUpperLimit: true,
        note: '以钠为准累计，盐=钠×2.5换算显示（2000mg钠≈5g盐），不重复累计；盐标签写"盐"，盐g÷2.5=钠g',
      ),
      NutrientBudget(
        nutrientId: 'addedSugars',
        // EFSA未设上限；WHO参考<10%能量（原文1800 kcal约45g；引擎按全天参考2000 kcal换算约50g），参考值非硬上限。
        upper: BudgetBound(
          10,
          basis: BudgetBasis.percentOfEnergy,
          strength: BudgetStrength.reference,
          comparator: BudgetComparator.lt,
        ),
        pureUpperLimit: true,
        kcalPerGram: 4,
        note:
            '游离糖已知下界：已报游离糖/添加糖全计，果汁/蜂蜜/糖浆全糖全计，同条取较大者；未知项另计缺项数，估算另列不混入下界。参考上限<10%能量（按所选日计划换算，无计划回退维持/2000 kcal），非硬上限，越低越好；EFSA未设上限；乳糖/完整水果天然糖不计',
      ),
      NutrientBudget(
        nutrientId: 'saturatedFat',
        // 参考≤10%能量（原文约20g；引擎按全天参考2000 kcal换算约22g），参考值非硬上限。
        upper: BudgetBound(
          10,
          basis: BudgetBasis.percentOfEnergy,
          strength: BudgetStrength.reference,
        ),
        pureUpperLimit: true,
        kcalPerGram: 9,
        note:
            '参考上限≤10%能量（按所选日计划换算，无计划回退维持消耗，资料缺失回退2000 kcal约22g；恰达10%不算超），非硬上限，越低越好；与总脂肪区间分开看，各食物按总量累计',
      ),
      NutrientBudget(
        nutrientId: 'transFat',
        // WHO 2023指南：反式脂肪酸<1%能量（2000kcal约2.2g），参考值非硬上限。
        upper: BudgetBound(
          1,
          basis: BudgetBasis.percentOfEnergy,
          strength: BudgetStrength.reference,
          comparator: BudgetComparator.lt,
        ),
        pureUpperLimit: true,
        kcalPerGram: 9,
        note:
            '参考上限<1%能量（按所选日计划换算，无计划回退维持消耗，资料缺失回退2000 kcal约2.2g），非EFSA硬上限，越低越好',
      ),
      NutrientBudget(
        nutrientId: 'cholesterol',
        upperLimitKind: UpperLimitKind.lowerIsBetter,
        pureUpperLimit: true,
        note: 'EFSA未设值，IOM亦未设UL，建议尽量少（官方未设）',
      ),
      NutrientBudget(
        nutrientId: 'caffeine',
        upper: BudgetBound(400), // mg/day
        pureUpperLimit: true,
        note: '单次参考200mg、全天400mg；同餐事件累积>200mg提示（事件ID分组，旧记录按餐次近似）',
      ),
      NutrientBudget(
        nutrientId: 'alcohol',
        upperLimitKind: UpperLimitKind.lowerIsBetter,
        pureUpperLimit: true,
        note: 'WHO 2023：无安全量，越少越好（官方未设安全阈值）',
      ),
    ],
  ),
  LevelDefinition(
    level: 4,
    window: BudgetWindow.daily,
    name: 'T4 营养充足',
    nutrients: [
      NutrientBudget(
        nutrientId: 'protein',
        scope: SourceScope.foodOnly,
        lower: BudgetBound(0.83, basis: BudgetBasis.perKgBodyWeight),
        // 未设UL；2倍PRI（约1.66g/kg）被认为是安全的，软上限。
        upper: BudgetBound(
          1.66,
          basis: BudgetBasis.perKgBodyWeight,
          strength: BudgetStrength.softLimit,
        ),
        note: 'EFSA未设上限，1.66g/kg为"被认为安全"软上限；豆类、燕麦消化率略低于蛋奶鱼，混合吃互补',
      ),
      NutrientBudget(
        nutrientId: 'potassium',
        scope: SourceScope.foodOnly,
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        lower: BudgetBound(3500),
        note: 'EFSA未设上限；食物钾吸收好；肾功能异常者不要自行补钾',
      ),
      NutrientBudget(
        nutrientId: 'magnesium',
        scope: SourceScope.foodOnly,
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        lower: BudgetBound(350),
        note: '上限只计补剂+强化食品，见5级；按元素镁；全谷植酸会降低吸收',
      ),
      NutrientBudget(
        nutrientId: 'vitaminC',
        scope: SourceScope.foodOnly,
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        lower: BudgetBound(110),
        note: 'EFSA未设上限；补剂软上限见7级；单次≤500mg',
      ),
      NutrientBudget(
        nutrientId: 'vitaminB1',
        scope: SourceScope.foodOnly,
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        lower: BudgetBound(0.1, basis: BudgetBasis.perMegajoule),
        note: '0.1mg/MJ（按个人TDEE换算，资料缺失回退2000 kcal约0.8mg）；未设上限',
      ),
      NutrientBudget(
        nutrientId: 'vitaminB2',
        scope: SourceScope.foodOnly,
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        lower: BudgetBound(1.6),
        note: '未设上限',
      ),
      NutrientBudget(
        nutrientId: 'pantothenicAcid',
        scope: SourceScope.foodOnly,
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        lower: BudgetBound(5),
        note: '未设上限',
      ),
      NutrientBudget(
        nutrientId: 'biotin',
        scope: SourceScope.foodOnly,
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        lower: BudgetBound(40), // µg
        note: '未设上限；蛋要煮熟，生蛋清含抗生物素蛋白',
      ),
      NutrientBudget(
        nutrientId: 'niacinNE',
        scope: SourceScope.foodOnly,
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        lower: BudgetBound(1.6, basis: BudgetBasis.perMegajoule),
        note: '1.6mg NE/MJ（按个人TDEE换算，资料缺失回退2000 kcal约13mg NE）；上限只计补剂，见5级',
      ),
      NutrientBudget(
        nutrientId: 'folateDFE',
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        lower: BudgetBound(330), // µg DFE
        note:
            'T4 DFE=N+1.7F+1.7G+kS（N天然、F合成叶酸、G强化5-MTHF、S补剂5-MTHF；S日总量<400 k=1.7，≥400 k=2.0整组）；T2占用F+G+S，天然不占',
      ),
      NutrientBudget(
        nutrientId: 'choline',
        scope: SourceScope.foodOnly,
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        lower: BudgetBound(400),
        note: '未设上限；蛋和牛奶是主力来源',
      ),
      NutrientBudget(
        nutrientId: 'linoleicAcid',
        scope: SourceScope.foodOnly,
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        lower: BudgetBound(4, basis: BudgetBasis.percentOfEnergy),
        kcalPerGram: 9,
        note: '4%能量（按个人TDEE换算，资料缺失回退2000 kcal约9g）',
      ),
      NutrientBudget(
        nutrientId: 'alphaLinolenicAcid',
        scope: SourceScope.foodOnly,
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        lower: BudgetBound(0.5, basis: BudgetBasis.percentOfEnergy),
        kcalPerGram: 9,
        note: '0.5%能量（按个人TDEE换算，资料缺失回退2000 kcal约1g）；转化EPA/DHA效率低，不能替代鱼',
      ),
      NutrientBudget(
        nutrientId: 'phosphorus',
        ruleId: 'phosphorus-ai',
        purpose: RulePurpose.adequacy,
        lower: BudgetBound(550),
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        note: '磷AI 550mg/日；EFSA未设营养素UL；磷酸盐ADI尚未评估',
      ),
      NutrientBudget(
        nutrientId: 'fluoride',
        upper: BudgetBound(3.3, strength: BudgetStrength.safeLevel),
        pureUpperLimit: true,
        note:
            '按上限管不凑建议量：EFSA 2025安全摄入水平3.3mg/天（安全水平非UL）；AI约0.05mg/kg（男3.4/女2.9mg/天）高于安全量，证据未收敛；茶和含氟水是主要变量，普通饮食不用专门补',
      ),
      NutrientBudget(
        nutrientId: 'chloride',
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        note: '氯AI成人约3.1g/天，日常随钠一起控制即可，不单独凑',
      ),
      NutrientBudget(
        nutrientId: 'chromium',
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        note: '铬EFSA未设建议量，不必单独操心',
      ),
    ],
  ),
  LevelDefinition(
    level: 5,
    window: BudgetWindow.daily,
    name: 'T5 膳食结构',
    nutrients: [
      NutrientBudget(
        nutrientId: 'carbohydrates',
        scope: SourceScope.foodOnly,
        lower: BudgetBound(45, basis: BudgetBasis.percentOfEnergy),
        upper: BudgetBound(60, basis: BudgetBasis.percentOfEnergy),
        kcalPerGram: 4,
        note: '区间45–60%能量（按所选日计划换算，无计划回退维持消耗，资料缺失回退2000 kcal约225–300g）',
      ),
      NutrientBudget(
        nutrientId: 'fat',
        scope: SourceScope.foodOnly,
        lower: BudgetBound(20, basis: BudgetBasis.percentOfEnergy),
        upper: BudgetBound(35, basis: BudgetBasis.percentOfEnergy),
        kcalPerGram: 9,
        note:
            '总脂肪区间20–35%能量（按所选日计划换算，无计划回退维持消耗，资料缺失回退2000 kcal约44–78g）；区间不是上限，饱和脂肪另按≤10%能量参考上限看',
      ),
      NutrientBudget(
        nutrientId: 'fibre',
        scope: SourceScope.foodOnly,
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        // Single effective reference: EFSA adult AI 25g/day. A diary
        // personal target (e.g. 38g) is reference-only, never a
        // second judging denominator (17残项3).
        lower: BudgetBound(25),
        note: '生效参考EFSA成人AI 25g/天（本行唯一判定母）；个人目标如30g/38g只作参考，不双判定；未设上限',
      ),
      NutrientBudget(
        nutrientId: 'water',
        scope: SourceScope.foodOnly,
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        lower: BudgetBound(2500), // mL，含食物水分
        note: '2.5L，含食物中的水分',
      ),
    ],
  ),
  LevelDefinition(
    level: 6,
    window: BudgetWindow.daily,
    name: 'T6 补充剂复核',
    nutrients: [
      NutrientBudget(
        nutrientId: 'calcium',
        upper: BudgetBound(2500),
        scope: SourceScope.supplementAndFortified,
        note: '补剂+强化食品来源复核：计入T2钙2500mg总量上限（同一数值，非补剂单独上限）；本行只看补剂来源量',
      ),
      NutrientBudget(
        nutrientId: 'vitaminC',
        // 补剂软上限1–2g（美国IOM，非EFSA）；原文"日摄入量不要过2g"。
        upper: BudgetBound(2000, strength: BudgetStrength.softLimit),
        // fix14: IOM UL is all-source — food 250 + supplement 1800
        // compares as 2050, not supplement-only 1800.
        scope: SourceScope.allSources,
        note:
            'EFSA未设上限；外部参考（IOM 19+岁2000mg/日全来源，食物+补剂合计）默认关，开启后标注机构人群周期；本行计全来源，非补剂单独上限',
      ),
      NutrientBudget(
        nutrientId: 'vitaminB1',
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        scope: SourceScope.supplementOnly,
        note: 'EFSA与IOM均未设UL（数据不足，官方未设）',
      ),
      NutrientBudget(
        nutrientId: 'vitaminB2',
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        scope: SourceScope.supplementOnly,
        note: 'EFSA与IOM均未设UL（数据不足，官方未设）',
      ),
      NutrientBudget(
        nutrientId: 'pantothenicAcid',
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        scope: SourceScope.supplementOnly,
        note: 'EFSA与IOM均未设UL（数据不足，官方未设）',
      ),
      NutrientBudget(
        nutrientId: 'biotin',
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        scope: SourceScope.supplementOnly,
        note: 'EFSA与IOM均未设UL（数据不足，官方未设）',
      ),
      NutrientBudget(
        nutrientId: 'choline',
        // EFSA未设UL；IOM UL 3500mg/天（各来源合计），软上限标注来源。
        upper: BudgetBound(3500, strength: BudgetStrength.softLimit),
        note: 'EFSA未设UL；外部参考（IOM 19+岁UL 3500mg/日全来源）默认关，开启后标注机构人群周期',
      ),
      NutrientBudget(
        nutrientId: 'potassium',
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        scope: SourceScope.supplementOnly,
        note: 'EFSA与IOM均未设UL（官方未设）；肾功能异常者不要自行补钾',
      ),
    ],
  ),
  LevelDefinition(
    level: 7,
    window: BudgetWindow.daily,
    name: 'T7 能量平衡',
    nutrients: [
      NutrientBudget(
        nutrientId: 'energy',
        // EFSA参考体型（BMI 22）AR约2220–2560kcal，参考范围非硬上限。
        lower: BudgetBound(2220, strength: BudgetStrength.reference),
        upper: BudgetBound(2560, strength: BudgetStrength.reference),
        pureUpperLimit: true,
        note:
            '资料缺失时为EFSA参考体型AR范围2220–2560 kcal；资料齐全时按个人TDEE±10%参考带（非硬上限）；能量百分比项按个人TDEE换算（缺失回退2000 kcal），不按已记录能量缩',
      ),
    ],
  ),
];

/// Weekly table: checked by weekly average. Amounts are week totals
/// (source daily average x 7).
const List<LevelDefinition> defaultWeeklyLevelDefinitions = [
  LevelDefinition(
    level: 1,
    window: BudgetWindow.weekly,
    name: 'T1 污染物与暴露',
    nutrients: [
      NutrientBudget(
        nutrientId: 'methylmercury',
        upper: BudgetBound(1.3, basis: BudgetBasis.perKgBodyWeight),
        pureUpperLimit: true,
        weeklyCumulative: true,
        note: '甲基汞每周≤1.3µg/kg体重',
      ),
      NutrientBudget(
        nutrientId: 'cadmium',
        upper: BudgetBound(2.5, basis: BudgetBasis.perKgBodyWeight),
        pureUpperLimit: true,
        weeklyCumulative: true,
        note: '镉每周≤2.5µg/kg体重',
      ),
      NutrientBudget(
        nutrientId: 'inorganicArsenic',
        upperLimitKind: UpperLimitKind.lowerIsBetter,
        // 毒理参考点（非安全预算）：EFSA 2024 BMDL05 0.06µg/kg/天×7。
        referencePoint: BudgetBound(
          0.42,
          basis: BudgetBasis.perKgBodyWeight,
          strength: BudgetStrength.reference,
        ),
        pureUpperLimit: true,
        weeklyCumulative: true,
        note: 'EFSA 2024无TWI，BMDL05 0.06µg/kg/天为参考点非上限；越低越好，大米砷高主食轮换',
      ),
      NutrientBudget(
        nutrientId: 'lead',
        upperLimitKind: UpperLimitKind.lowerIsBetter,
        // 毒理参考点（非安全预算）：EFSA 2010 BMDL01 1.5µg/kg/天×7。
        referencePoint: BudgetBound(
          10.5,
          basis: BudgetBasis.perKgBodyWeight,
          strength: BudgetStrength.reference,
        ),
        pureUpperLimit: true,
        weeklyCumulative: true,
        note: 'EFSA 2010无TDI（无阈值），BMDL01 1.5µg/kg/天（成人血压）为参考点非上限；越低越好',
      ),
      NutrientBudget(
        nutrientId: 'acrylamide',
        upperLimitKind: UpperLimitKind.lowerIsBetter,
        // 毒理参考点（非安全预算）：EFSA 2015 BMDL10 0.17mg/kg/天=170µg×7。
        referencePoint: BudgetBound(
          1190,
          basis: BudgetBasis.perKgBodyWeight,
          strength: BudgetStrength.reference,
        ),
        pureUpperLimit: true,
        weeklyCumulative: true,
        note: 'EFSA 2015无TDI，BMDL10 0.17mg/kg/天为参考点非上限；越低越好',
      ),
      NutrientBudget(
        nutrientId: 'polycyclicAromaticHydrocarbons',
        upperLimitKind: UpperLimitKind.lowerIsBetter,
        // 毒理参考点（非安全预算）：EFSA 2008 苯并[a]芘BMDL10 0.07mg/kg/天=70µg×7。
        referencePoint: BudgetBound(
          490,
          basis: BudgetBasis.perKgBodyWeight,
          strength: BudgetStrength.reference,
        ),
        pureUpperLimit: true,
        weeklyCumulative: true,
        note: 'EFSA 2008无TDI，苯并[a]芘BMDL10 0.07mg/kg/天为参考点非上限；越低越好',
      ),
      NutrientBudget(
        nutrientId: 'nitrite',
        // Same daily rule as the daily table (M16): coefficient
        // stays 0.07mg/kg/day in the weekly table, the absolute
        // amount is the daily reference (70kg -> 4.9mg/day), and
        // the highest day is judged against it. Never 0.49.
        upper: BudgetBound(
          nitriteAdiMgPerKgDay,
          basis: BudgetBasis.perKgBodyWeight,
        ),
        pureUpperLimit: true,
        dailyRuleInWeekly: true,
        note:
            '亚硝酸盐（以亚硝酸根计）按日口径：EFSA 2017 ADI 0.07mg/kg体重/日；周表列有效日均与最高日，最高日高于当日参考即提示（不作单日中毒判断），不按周总量放宽',
      ),
      NutrientBudget(
        nutrientId: 'sulfite',
        // EFSA 2022 withdrew the temporary group ADI: no numeric
        // quota and no progress bar in the main view (M16), only
        // the source note. Lower-is-better accumulation only.
        upperLimitKind: UpperLimitKind.lowerIsBetter,
        pureUpperLimit: true,
        note:
            '亚硫酸盐（以SO2当量计）：EFSA 2022撤回临时组ADI，主视图不设数值额度、不画进度条；来源：EFSA食品添加剂再评估（2022，ADI撤回/MOE评估），哮喘/亚硫酸盐敏感者看标签过敏原标注',
      ),
    ],
  ),
  LevelDefinition(
    level: 2,
    window: BudgetWindow.weekly,
    name: 'T2 营养素上限',
    nutrients: [
      NutrientBudget(
        nutrientId: 'vitaminAPreformed',
        upper: BudgetBound(21000), // 3000/day average
        pureUpperLimit: true,
        note:
            'T2上限只计预制维生素A，β-胡萝卜素不进UL；充足量看T4总活性行；周表按有效日均对3000µg RE/天显示并列最高日，单日尖峰有意义（尤其孕期），不要把一周量一天吃完',
      ),
      NutrientBudget(
        nutrientId: 'selenium',
        lower: BudgetBound(490), // 70/day
        upper: BudgetBound(1785), // 255/day average
        note: '单日尖峰有意义；巴西坚果含量差异极大；食物硒（硒代蛋氨酸）吸收好',
      ),
      NutrientBudget(
        nutrientId: 'iodine',
        lower: BudgetBound(1050), // 150/day
        upper: BudgetBound(4200), // 600/day average
        note: '按元素碘；单日尖峰有意义；海藻海带、牛奶波动大',
      ),
      NutrientBudget(
        nutrientId: 'iron',
        lower: BudgetBound(77), // 11/day
        // 无UL，安全水平40mg/天。
        upper: BudgetBound(280, strength: BudgetStrength.safeLevel),
        note:
            'EFSA无UL，40mg/天为安全水平，非硬上限；血红素铁（贻贝、肉）吸收高于植物铁，同餐维C促进，茶、咖啡、钙降低；与钙补剂间隔约2小时',
      ),
      NutrientBudget(
        nutrientId: 'zinc',
        // PRI按植酸摄入分档11.7–14.0mg/天（全范围9.4–16.3），取分档下限。
        lower: BudgetBound(81.9),
        upper: BudgetBound(175), // 25/day
        note:
            'PRI按植酸四档（300/600/900/1200mg→女性7.5/9.3/11.0/12.7、男性9.4/11.7/14.0/16.3mg/天）',
      ),
      NutrientBudget(
        nutrientId: 'copper',
        lower: BudgetBound(11.2), // 1.6/day
        upper: BudgetBound(35), // 5/day
      ),
      NutrientBudget(
        nutrientId: 'manganese',
        lower: BudgetBound(21), // 3/day
        // 安全水平8mg/天。
        upper: BudgetBound(56, strength: BudgetStrength.safeLevel),
        note: '8mg/天为安全水平，非硬上限',
      ),
      NutrientBudget(
        nutrientId: 'molybdenum',
        lower: BudgetBound(455), // µg/week = 65/day
        upper: BudgetBound(4200), // 0.6mg/day
      ),
      NutrientBudget(
        nutrientId: 'phosphorus',
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        lower: BudgetBound(3850), // 550/day
        note: '未设上限；加工食品磷酸盐添加剂吸收近乎完全，要留意',
      ),
      NutrientBudget(
        nutrientId: 'vitaminE',
        lower: BudgetBound(91), // 13/day α-生育酚
        upper: BudgetBound(2100), // 300/day
        note: 'UL按游离α-生育酚判定；补剂/强化只有总量无游离α分项时显待核不判定；EFSA保留原值，仍在审查',
      ),
      NutrientBudget(
        nutrientId: 'vitaminD',
        lower: BudgetBound(105), // µg/week = 15/day
        upper: BudgetBound(700), // 100/day average
        note: '周表按有效日均15–100µg/天显示并列最高日；D3比D2更能提高血25(OH)D，随含脂餐吃；以验血为准',
      ),
      NutrientBudget(
        nutrientId: 'vitaminD',
        upperLimitKind: UpperLimitKind.bounded,
        scope: SourceScope.supplementAndFortified,
        note: '原文周表未给补剂单独剂量，上限计入3级总量（100µg/天均）',
      ),
      // fix25 niacin cross-page: weekly table had no niacin rows
      // at all (daily T2/T4 only) — daily ULs judged on the
      // highest day, same caliber as the daily table.
      NutrientBudget(
        nutrientId: 'nicotinamide',
        upper: BudgetBound(900),
        scope: SourceScope.supplementAndFortified,
        dailyRuleInWeekly: true,
        note: '烟酰胺，只计补剂+强化食品；周表按最高日判日UL 900mg',
      ),
      NutrientBudget(
        nutrientId: 'nicotinicAcid',
        upper: BudgetBound(10),
        scope: SourceScope.supplementAndFortified,
        dailyRuleInWeekly: true,
        note: '烟酸（形式）EFSA UL 10mg/天，只计补剂+强化食品；周表按最高日判，未分型NE待核不计入',
      ),
      NutrientBudget(
        nutrientId: 'vitaminAPreformed',
        upperLimitKind: UpperLimitKind.bounded,
        scope: SourceScope.supplementAndFortified,
        note: '原文周表未给补剂单独剂量，只计预制，上限计入2级总量（3000µg RE/天均）',
      ),
      NutrientBudget(
        nutrientId: 'iron',
        upperLimitKind: UpperLimitKind.bounded,
        scope: SourceScope.supplementAndFortified,
        note: '原文周表未给补剂单独剂量，计入3级总量（安全水平40mg/天均）',
      ),
      NutrientBudget(
        nutrientId: 'zinc',
        upperLimitKind: UpperLimitKind.bounded,
        scope: SourceScope.supplementAndFortified,
        note: '原文周表未给补剂单独剂量，上限计入3级总量（25mg/天均）',
      ),
      NutrientBudget(
        nutrientId: 'selenium',
        upperLimitKind: UpperLimitKind.bounded,
        scope: SourceScope.supplementAndFortified,
        note: '原文周表未给补剂单独剂量，上限计入2级总量（255µg/天均）',
      ),
      NutrientBudget(
        nutrientId: 'iodine',
        upperLimitKind: UpperLimitKind.bounded,
        scope: SourceScope.supplementAndFortified,
        note: '原文周表未给补剂单独剂量，上限计入2级总量（600µg/天均）',
      ),
      NutrientBudget(
        nutrientId: 'copper',
        upperLimitKind: UpperLimitKind.bounded,
        scope: SourceScope.supplementAndFortified,
        note: '原文周表未给补剂单独剂量，上限计入3级总量（5mg/天均）',
      ),
    ],
  ),
  LevelDefinition(
    level: 3,
    window: BudgetWindow.weekly,
    name: 'T3 日常控制',
    nutrients: [
      NutrientBudget(
        nutrientId: 'sodium',
        upper: BudgetBound(14000, comparator: BudgetComparator.lt),
        pureUpperLimit: true,
        note: '周表按有效日均对<2000mg/天（严格小于）显示并列最高日；盐=钠×2.5换算显示，不重复累计',
      ),
      NutrientBudget(
        nutrientId: 'addedSugars',
        upper: BudgetBound(
          10,
          basis: BudgetBasis.percentOfEnergy,
          strength: BudgetStrength.reference,
          comparator: BudgetComparator.lt,
        ),
        pureUpperLimit: true,
        kcalPerGram: 4,
        note: '游离糖已知下界（同日表口径）；周表按有效日均对<10%能量参考上限（按所选日计划换算）显示并列最高日，估算另列',
      ),
      NutrientBudget(
        nutrientId: 'saturatedFat',
        upper: BudgetBound(
          10,
          basis: BudgetBasis.percentOfEnergy,
          strength: BudgetStrength.reference,
        ),
        pureUpperLimit: true,
        kcalPerGram: 9,
        note: '周表按有效日均对≤10%能量参考上限（按所选日计划换算）显示并列最高日，非硬上限',
      ),
      NutrientBudget(
        nutrientId: 'transFat',
        upper: BudgetBound(
          1,
          basis: BudgetBasis.percentOfEnergy,
          strength: BudgetStrength.reference,
          comparator: BudgetComparator.lt,
        ),
        pureUpperLimit: true,
        kcalPerGram: 9,
        note: '周表按有效日均对<1%能量参考上限显示并列最高日，非硬上限',
      ),
      NutrientBudget(
        nutrientId: 'cholesterol',
        upperLimitKind: UpperLimitKind.lowerIsBetter,
        pureUpperLimit: true,
        note: 'EFSA未设值，建议尽量少；周表列有效日均/最高日',
      ),
      NutrientBudget(
        nutrientId: 'caffeine',
        upper: BudgetBound(2800),
        pureUpperLimit: true,
        note: '周表按有效日均对400mg/天显示并列最高日；单次参考200mg，同餐事件累积判定',
      ),
      NutrientBudget(
        nutrientId: 'alcohol',
        upperLimitKind: UpperLimitKind.lowerIsBetter,
        pureUpperLimit: true,
        note: 'WHO 2023：无安全量，越少越好；周表列有效日均/最高日',
      ),
    ],
  ),
  LevelDefinition(
    level: 4,
    window: BudgetWindow.weekly,
    name: 'T4 营养充足',
    nutrients: [
      NutrientBudget(
        nutrientId: 'omega3EpaDha',
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        lower: BudgetBound(1750), // mg/week = 250mg/day
        note: 'EPA+DHA 250mg/天；未设上限；ALA不计入',
      ),
      NutrientBudget(
        nutrientId: 'vitaminK1',
        scope: SourceScope.foodOnly,
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        lower: BudgetBound(490), // µg/week = 70/day
        note: 'AI只针对叶绿醌K1，K2不并入；未设上限；服抗凝药者不要自行补充',
      ),
      // fix25 S10-3: K2 gets its own weekly row (was missing from
      // the weekly table entirely). No official AI/UL for K2 —
      // no bound is invented; explicit 0.0 vs unknown stays
      // distinct via the three-state known/missing counts.
      NutrientBudget(
        nutrientId: 'vitaminK2',
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        note: 'K2无官方推荐量/上限（EFSA AI只针对K1），只列已知摄入不判定；显式0与未知分开计',
      ),
      NutrientBudget(
        nutrientId: 'vitaminB12',
        scope: SourceScope.foodOnly,
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        lower: BudgetBound(28), // µg/week = 4/day
        note: '未设上限；单次吸收有限，宜分散吃；补剂高剂量靠约1%被动吸收',
      ),
      NutrientBudget(
        nutrientId: 'vitaminATotalRE',
        lower: BudgetBound(5250), // µg RE/week = 750/day
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        note: 'T4总活性=预制维A+β-胡萝卜素/6+其他维A原/12；β-胡萝卜素不进T2 UL；泛类胡萝卜素不换算',
      ),
      NutrientBudget(
        nutrientId: 'carotenoids',
        scope: SourceScope.foodOnly,
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        note:
            '无推荐量，EFSA/IOM未设UL（官方未设）；β-胡萝卜素补剂<15mg/天EFSA 2012认为无安全顾虑（非UL），吸烟者慎用补剂；不计入维生素A上限；β-胡萝卜素专属字段按6:1计入T4总活性，泛类胡萝卜素不等价于β-胡萝卜素不换算',
      ),
    ],
  ),
  LevelDefinition(
    level: 5,
    window: BudgetWindow.weekly,
    name: 'T5 膳食结构',
    nutrients: [
      NutrientBudget(
        nutrientId: 'carbohydrates',
        scope: SourceScope.foodOnly,
        lower: BudgetBound(45, basis: BudgetBasis.percentOfEnergy),
        upper: BudgetBound(60, basis: BudgetBasis.percentOfEnergy),
        kcalPerGram: 4,
        note: '周表按有效日均对45–60%能量区间（按所选日计划换算）显示并列最高日',
      ),
      NutrientBudget(
        nutrientId: 'fat',
        scope: SourceScope.foodOnly,
        lower: BudgetBound(20, basis: BudgetBasis.percentOfEnergy),
        upper: BudgetBound(35, basis: BudgetBasis.percentOfEnergy),
        kcalPerGram: 9,
        note: '周表按有效日均对总脂肪20–35%能量区间显示并列最高日；区间不是上限，饱和脂肪另看T3',
      ),
      NutrientBudget(
        nutrientId: 'fibre',
        scope: SourceScope.foodOnly,
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        lower: BudgetBound(175),
        note: '周表按有效日均对EFSA成人AI 25g/天（生效参考，唯一判定母）显示并列最高日；个人目标如30g/38g只作参考，不双判定',
      ),
      NutrientBudget(
        nutrientId: 'water',
        scope: SourceScope.foodOnly,
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        lower: BudgetBound(17500),
        note: '总水2.5L/天（含食物水分）；周表按有效日均显示并列最高日',
      ),
    ],
  ),
  LevelDefinition(
    level: 6,
    window: BudgetWindow.weekly,
    name: 'T6 补充剂复核',
    nutrients: [
      NutrientBudget(
        nutrientId: 'vitaminE',
        upperLimitKind: UpperLimitKind.bounded,
        scope: SourceScope.supplementAndFortified,
        note: '原文周表未给补剂单独剂量，上限计入3级总量（300mg/天均）',
      ),
      NutrientBudget(
        nutrientId: 'manganese',
        upperLimitKind: UpperLimitKind.bounded,
        scope: SourceScope.supplementAndFortified,
        note: '原文周表未给补剂单独剂量，计入3级总量（安全水平8mg/天均）',
      ),
      NutrientBudget(
        nutrientId: 'molybdenum',
        upperLimitKind: UpperLimitKind.bounded,
        scope: SourceScope.supplementAndFortified,
        note: '原文周表未给补剂单独剂量，上限计入3级总量（0.6mg/天均）',
      ),
      NutrientBudget(
        nutrientId: 'phosphorus',
        // EFSA未设UL；IOM UL 4000mg/天（各来源合计）-> 周28000mg，软上限标注来源。
        upper: BudgetBound(28000, strength: BudgetStrength.softLimit),
        note: 'EFSA未设UL；外部参考（IOM 19+岁UL 4000mg/天全来源）默认关，开启后标注机构人群周期；非补剂单独上限',
      ),
      NutrientBudget(
        nutrientId: 'vitaminK1',
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        scope: SourceScope.supplementAndFortified,
        note: 'EFSA与IOM均未设UL（官方未设）；AI只针对K1',
      ),
      NutrientBudget(
        nutrientId: 'vitaminB12',
        upperLimitKind: UpperLimitKind.noUpperLimitSafe,
        scope: SourceScope.supplementAndFortified,
        note: 'EFSA（无已定不良效应）与IOM均未设UL（官方未设）',
      ),
    ],
  ),
  LevelDefinition(
    level: 7,
    window: BudgetWindow.weekly,
    name: 'T7 能量平衡',
    nutrients: [
      NutrientBudget(
        nutrientId: 'energy',
        lower: BudgetBound(15540, strength: BudgetStrength.reference),
        upper: BudgetBound(17920, strength: BudgetStrength.reference),
        pureUpperLimit: true,
        note: '周表按有效日均对所选日计划显示并列最高日/覆盖；无计划时EFSA参考体型AR 2220–2560 kcal/天，非硬上限',
      ),
    ],
  ),
];

// ---------------------------------------------------------------------------
// Sex / age profile tables (2026-12-20 A-block).
//
// The default tables above are GY's adult-male EFSA figures. For a
// female and/or older user only the bounds that officially differ
// are replaced; everything else keeps the default value. EFSA is
// first choice; where EFSA sets no separate figure, IOM/WHO values
// are used and labelled in the row note. No official figure -> the
// bound stays as-is/absent, never invented. Under-18 tables are
// NOT covered (EFSA child DRVs differ per age band); callers get
// the adult table and must label it as such.
// ---------------------------------------------------------------------------

enum BudgetSex { male, female }

/// Activity level for the personal TDEE estimate. The four
/// categories mirror the profile's existing PAL selection
/// (sedentary / lowActive / active / veryActive), so the user is
/// never asked twice. [factor] is the PAL multiplier applied to
/// BMR (TDEE = BMR x PAL by definition of PAL).
///
/// Source of the factors: the category BANDS are IOM 2005
/// (Dietary Reference Intakes for Energy, pp.182-205: sedentary
/// PAL 1.0-<1.4, low active 1.4-<1.6, active 1.6-<1.9, very
/// active 1.9-<2.5); the point values 1.25/1.5/1.75/2.2 are the
/// same in-band representatives this app already uses for its
/// calorie goal (upstream PalCalc), kept identical so the budget
/// panel and the home kcal goal never disagree about what a
/// category means. They are representatives, not measured PAL.
enum BudgetActivityLevel {
  sedentary(1.25, '久坐'),
  lowActive(1.5, '低活动'),
  active(1.75, '活跃'),
  veryActive(2.2, '非常活跃');

  const BudgetActivityLevel(this.factor, this.labelZh);

  /// PAL multiplier (TDEE = BMR x factor).
  final double factor;
  final String labelZh;
}

/// Personal daily energy estimate: BMR by Mifflin-St Jeor, TDEE =
/// BMR x activity factor. A reference for converting
/// percent-of-energy bounds and for the energy row's reference
/// band — never a hard limit.
class PersonalEnergyEstimate {
  final BudgetSex sex;
  final int ageYears;
  final double weightKg;
  final double heightCm;
  final BudgetActivityLevel activity;

  /// Basal metabolic rate, kcal/day (Mifflin-St Jeor).
  final double bmrKcal;

  /// Total daily energy expenditure estimate, kcal/day.
  final double tdeeKcal;

  const PersonalEnergyEstimate({
    required this.sex,
    required this.ageYears,
    required this.weightKg,
    required this.heightCm,
    required this.activity,
    required this.bmrKcal,
    required this.tdeeKcal,
  });
}

/// Mifflin-St Jeor BMR (Mifflin et al., Am J Clin Nutr 1990;
/// 51:241-247): men 10xW(kg) + 6.25xH(cm) - 5xA(y) + 5;
/// women 10xW + 6.25xH - 5xA - 161. TDEE = BMR x PAL factor
/// ([BudgetActivityLevel], IOM 2005 bands).
///
/// Returns null when any input is missing or implausible
/// (age outside 18-120 — the definition tables are adult tables —
/// weight outside 25-400 kg, height outside 80-250 cm, or a
/// non-finite value): callers then fall back to
/// [BudgetEngine.referenceDailyEnergyKcal] and must label that
/// fallback instead of presenting 2000 kcal as personal.
PersonalEnergyEstimate? estimatePersonalEnergy({
  required BudgetSex sex,
  int? ageYears,
  double? weightKg,
  double? heightCm,
  BudgetActivityLevel? activity,
}) {
  if (ageYears == null || weightKg == null || heightCm == null) return null;
  if (activity == null) return null;
  if (!weightKg.isFinite || !heightCm.isFinite) return null;
  if (ageYears < 18 || ageYears > 120) return null;
  if (weightKg < 25 || weightKg > 400) return null;
  if (heightCm < 80 || heightCm > 250) return null;
  final bmr =
      10 * weightKg +
      6.25 * heightCm -
      5 * ageYears +
      (sex == BudgetSex.male ? 5 : -161);
  if (bmr <= 0) return null;
  return PersonalEnergyEstimate(
    sex: sex,
    ageYears: ageYears,
    weightKg: weightKg,
    heightCm: heightCm,
    activity: activity,
    bmrKcal: bmr,
    tdeeKcal: bmr * activity.factor,
  );
}

class _ProfileBound {
  final double? lower;
  final double? upper;
  final String source;
  const _ProfileBound({this.lower, this.upper, required this.source});
}

/// Definitions for [sex]/[ageYears]. Adult male (18-64, or unknown
/// age) returns the default table unchanged. Only bound slots that
/// already exist on an entry are replaced, so e.g. a higher calcium
/// floor never invents a floor on the supplement-only row.
///
/// [personalTdeeKcal] (from [estimatePersonalEnergy]) personalises
/// the daily energy row to a TDEE +/-10% REFERENCE band (labelled
/// non-official, never a hard limit), superseding the EFSA
/// reference-body AR range; percent-of-energy bounds scale with
/// the same TDEE via the evaluate call's `referenceEnergyKcal`.
/// Null/invalid = profile incomplete: EFSA reference range stays
/// and percent bounds fall back to 2000 kcal, labelled as such.

/// fix23 zinc phytate tiers: replace zinc lower bound + note
/// where a zinc lower exists (weekly table); UL 25mg/day
/// (weekly 175) untouched, independent of tier.
List<LevelDefinition> _withZincPhytateTier(
  List<LevelDefinition> defs, {
  required bool weekly,
  required bool female,
  double? phytateMgPerDay,
  bool phytatePartial = false,
}) {
  final tier = zincPhytateTier(
    female: female,
    phytateMgPerDay: phytateMgPerDay,
  );
  final days = weekly ? 7 : 1;
  final note = tier.unknown
      ? 'EFSA锌PRI按植酸四档（300/600/900/1200mg）；植酸未知，覆盖四档待核，'
            '暂按最低档${tier.tierPhytateMg}mg（PRI ${tier.priMg}mg/天），可能低估；'
            'UL 25mg/天独立不变'
      : phytatePartial
      ? 'EFSA锌PRI植酸已知至少${phytateMgPerDay!.toStringAsFixed(0)}mg/天'
            '（部分食物植酸未知/估算未计）→至少${tier.tierPhytateMg}mg档'
            '（PRI ${tier.priMg}mg/天），实际档位可能更高；UL 25mg/天独立不变'
      : 'EFSA锌PRI植酸${phytateMgPerDay!.toStringAsFixed(0)}mg/天→'
            '${tier.tierPhytateMg}mg档（PRI ${tier.priMg}mg/天）；'
            'UL 25mg/天独立不变';
  return [
    for (final level in defs)
      LevelDefinition(
        level: level.level,
        window: level.window,
        name: level.name,
        nutrients: [
          for (final nb in level.nutrients)
            if (nb.nutrientId == 'zinc' &&
                nb.scope == SourceScope.allSources &&
                nb.lower != null)
              NutrientBudget(
                nutrientId: nb.nutrientId,
                lower: BudgetBound(tier.priMg * days),
                upper: nb.upper,
                scope: nb.scope,
                pureUpperLimit: nb.pureUpperLimit,
                upperLimitKind: nb.upperLimitKind,
                kcalPerGram: nb.kcalPerGram,
                ruleId: nb.ruleId,
                ruleVersion: nb.ruleVersion,
                purpose: nb.purpose,
                weeklyCumulative: nb.weeklyCumulative,
                dailyRuleInWeekly: nb.dailyRuleInWeekly,
                note: note,
              )
            else
              nb,
        ],
      ),
  ];
}

List<LevelDefinition> budgetDefinitionsFor({
  required bool weekly,
  BudgetSex sex = BudgetSex.male,
  int? ageYears,
  double? personalTdeeKcal,
  double? planKcal,

  /// fix23 zinc phytate tier: window phytate mg/day, null =
  /// unknown (lowest tier, labelled possibly underestimated).
  double? phytateMgPerDay,
  bool phytatePartial = false,
}) {
  final base = weekly
      ? defaultWeeklyLevelDefinitions
      : defaultDailyLevelDefinitions;
  final female = sex == BudgetSex.female;
  final age = ageYears ?? 30;
  final tdee =
      (personalTdeeKcal != null &&
          personalTdeeKcal.isFinite &&
          personalTdeeKcal > 0)
      ? personalTdeeKcal
      : null;
  final plan = (planKcal != null && planKcal.isFinite && planKcal > 0)
      ? planKcal
      : null;
  List<LevelDefinition> finish(List<LevelDefinition> defs) =>
      _withZincPhytateTier(
        (plan ?? tdee) != null
            ? _withPersonalEnergyBand(
                defs,
                plan ?? tdee!,
                isPlan: plan != null,
                maintenanceKcal: tdee,
                windowDays: weekly ? 7 : 1,
              )
            : defs,
        weekly: weekly,
        female: female,
        phytateMgPerDay: phytateMgPerDay,
        phytatePartial: phytatePartial,
      );
  if (!female && age < 65) return finish(base);

  // key: nutrientId|scopeName. Weekly amounts are week totals.
  final o = <String, _ProfileBound>{};
  void put(
    String id,
    SourceScope scope, {
    double? lower,
    double? upper,
    required String source,
  }) => o['$id|${scope.name}'] = _ProfileBound(
    lower: lower,
    upper: upper,
    source: source,
  );

  if (!weekly) {
    if (female) {
      put(
        'energy',
        SourceScope.allSources,
        lower: 1910,
        upper: 2180,
        source: 'EFSA女性参考体型AR（PAL1.4–1.6）',
      );
      put(
        'water',
        SourceScope.foodOnly,
        lower: 2000,
        source: 'EFSA女性AI总水2.0L（含食物水分）',
      );
      put(
        'vitaminB6',
        SourceScope.allSources,
        lower: 1.6,
        source: 'EFSA女性PRI 1.6mg（UL 12mg不变）',
      );
      put(
        'magnesium',
        SourceScope.foodOnly,
        lower: 300,
        source: 'EFSA女性AI 300mg',
      );
      put(
        'vitaminC',
        SourceScope.foodOnly,
        lower: 95,
        source: 'EFSA女性PRI 95mg',
      );
      put(
        'vitaminB2',
        SourceScope.foodOnly,
        lower: 1.3,
        source: 'EFSA女性PRI 1.3mg',
      );
    }
    if (age >= 65) {
      put(
        'calcium',
        SourceScope.allSources,
        lower: 1200,
        source: 'IOM老年人RDA 1200mg（EFSA成人PRI 950mg，65岁以上取IOM）',
      );
    }
  } else {
    if (female) {
      put(
        'vitaminAPreformed',
        SourceScope.allSources,
        lower: 4550,
        source: 'EFSA女性PRI 650µg RE/天×7（UL不变）',
      );
      put(
        'selenium',
        SourceScope.allSources,
        lower: 455,
        source: 'EFSA女性AI 65µg/天×7（UL 255µg/天不变）',
      );
      put(
        'iron',
        SourceScope.allSources,
        lower: age >= 50 ? 77 : 112,
        source: age >= 50 ? 'EFSA女性50岁以上PRI 11mg/天×7' : 'EFSA育龄女性PRI 16mg/天×7',
      );
      put(
        'zinc',
        SourceScope.allSources,
        lower: 65.1,
        source: 'EFSA女性PRI 9.3mg/天（植酸600mg档）×7',
      );
      put(
        'copper',
        SourceScope.allSources,
        lower: 9.1,
        source: 'EFSA女性AI 1.3mg/天×7',
      );
      put(
        'vitaminE',
        SourceScope.allSources,
        lower: 77,
        source: 'EFSA女性AI 11mg/天×7',
      );
      put(
        'water',
        SourceScope.foodOnly,
        lower: 14000,
        source: 'EFSA女性AI总水2.0L/天×7（含食物水分）',
      );
    }
    if (age >= 70) {
      put(
        'vitaminD',
        SourceScope.allSources,
        lower: 140,
        source: 'IOM 70岁以上RDA 20µg/天×7（EFSA AI 15µg/天）',
      );
    }
  }
  if (o.isEmpty) return finish(base);

  return finish([
    for (final level in base)
      LevelDefinition(
        level: level.level,
        window: level.window,
        name: level.name,
        nutrients: [
          for (final nb in level.nutrients)
            if (o['${nb.nutrientId}|${nb.scope.name}'] case final p?)
              NutrientBudget(
                nutrientId: nb.nutrientId,
                lower: (nb.lower != null && p.lower != null)
                    ? BudgetBound(
                        p.lower!,
                        basis: nb.lower!.basis,
                        strength: nb.lower!.strength,
                        comparator: nb.lower!.comparator,
                      )
                    : nb.lower,
                upper: (nb.upper != null && p.upper != null)
                    ? BudgetBound(
                        p.upper!,
                        basis: nb.upper!.basis,
                        strength: nb.upper!.strength,
                        comparator: nb.upper!.comparator,
                      )
                    : nb.upper,
                scope: nb.scope,
                pureUpperLimit: nb.pureUpperLimit,
                upperLimitKind: nb.upperLimitKind,
                referencePoint: nb.referencePoint,
                kcalPerGram: nb.kcalPerGram,
                ruleId: nb.ruleId,
                ruleVersion: nb.ruleVersion,
                purpose: nb.purpose,
                deferred: nb.deferred,
                weeklyCumulative: nb.weeklyCumulative,
                dailyRuleInWeekly: nb.dailyRuleInWeekly,
                note: [
                  if (nb.note != null && nb.note!.isNotEmpty) nb.note!,
                  '性别/年龄定义：${p.source}',
                ].join('；'),
              )
            else
              nb,
        ],
      ),
  ]);
}

/// Daily energy row as a personal-TDEE reference band. +/-10% is a
/// presentation band around an estimate (day-to-day expenditure
/// varies at least that much), explicitly labelled non-official;
/// strength stays [BudgetStrength.reference], so wording can
/// never present it as a hard cap.
List<LevelDefinition> _withPersonalEnergyBand(
  List<LevelDefinition> defs,
  double tdeeKcal, {
  bool isPlan = false,
  double? maintenanceKcal,
  int windowDays = 1,
}) => [
  for (final level in defs)
    LevelDefinition(
      level: level.level,
      window: level.window,
      name: level.name,
      nutrients: [
        for (final nb in level.nutrients)
          if (nb.nutrientId == 'energy')
            NutrientBudget(
              nutrientId: 'energy',
              lower: BudgetBound(
                (isPlan ? tdeeKcal : tdeeKcal * 0.9) * windowDays,
                strength: BudgetStrength.reference,
              ),
              upper: BudgetBound(
                (isPlan ? tdeeKcal : tdeeKcal * 1.1) * windowDays,
                strength: BudgetStrength.reference,
              ),
              scope: nb.scope,
              pureUpperLimit: nb.pureUpperLimit,
              note: isPlan
                  ? '所选日计划${tdeeKcal.toStringAsFixed(0)} kcal为基准（与日记页顶同一计划），能量百分比项按计划换算；'
                        '维持消耗估算${maintenanceKcal == null ? '未知' : '约${maintenanceKcal.toStringAsFixed(0)} kcal'}单列参考，不作分母；'
                        '实际供能比按已记录能量另列'
                  : '个人TDEE约${tdeeKcal.toStringAsFixed(0)} kcal'
                        '（Mifflin-St Jeor BMR×活动系数），±10%为参考带、非官方值、非硬上限；'
                        '能量百分比项按此TDEE换算，不按已记录能量缩',
            )
          else
            nb,
      ],
    ),
];
