import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:opennutritracker/core/domain/entity/calories_profile_entity.dart';
import 'package:opennutritracker/core/domain/entity/config_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/tracked_day_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_gender_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_pal_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_intake_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_kcal_goal_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_user_usecase.dart';
import 'package:opennutritracker/core/presentation/widgets/app_card.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/day_boundary_calc.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/data/repository/weight_log_repository.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/core/utils/calc/fix23_rules.dart';
import 'package:opennutritracker/core/utils/calc/sodium_dual_goal.dart';
import 'package:opennutritracker/core/utils/energy_display.dart';
import 'package:opennutritracker/core/utils/hive_db_provider.dart';
import 'package:opennutritracker/core/utils/calc/dri_reference.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/guardline_row_parts.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_contribution_sheet.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_glass_bar.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_info.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/panel_compute_cache.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/quick_water_records.dart';
import 'package:opennutritracker/features/settings/domain/soft_reference_toggle.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';

/// Daily micronutrient summary that aggregates the nutrients reporters keep
/// asking for — fibre, sodium, saturated fat, sugar, calcium, iron, potassium,
/// vitamin D, vitamin B12, and magnesium — across the day's intake list and
/// renders each as a "value / reference" row with a small progress bar.
///
/// The references are sensible DRIs for an average adult (FDA Daily Values
/// where applicable). Iron and magnesium are gender-aware because the gap
/// between female and male DRIs is large enough that a single number would
/// mislead one group or the other.
///
/// As a follow-up to #160 the panel now supports two extra dimensions:
///   * a Day / Week SegmentedButton toggle. "Week" computes a 7-day rolling
///     average (today + the previous 6 days) so the user can see whether a
///     single low-iron day was actually an outlier; references stay the
///     same. The previous days' intakes are fetched via [GetIntakeUsecase]
///     in [didChangeDependencies] and again whenever [selectedDay] changes.
///   * a per-nutrient show/hide map persisted on [ConfigEntity]. Defaults to
///     "everything visible"; the user can hide individual nutrients from
///     Settings → Nutrients (see [NutrientPanelKeys]).
///
/// Computation is on the fly from [intakes] (plus the fetched week window
/// when Week is selected). PR #314 added the per-meal micronutrient fields
/// on [MealNutrimentsDBO]; this widget simply sums them.
class DailyNutrientPanel extends StatefulWidget {
  final List<IntakeEntity> intakes;

  /// The day the panel is summarising. Used as the anchor for the weekly
  /// rolling average (today + the previous 6 days). Defaults to "today".
  final DateTime? selectedDay;

  /// Forwarded from the diary day view so the panel can prefer the user's
  /// per-nutrient goals (set in Settings → Nutrient goals, #173) over
  /// the published daily references. Null on days the user hasn't tracked
  /// yet — in which case the panel falls back to the default DRIs.
  final TrackedDayEntity? trackedDay;

  const DailyNutrientPanel({
    super.key,
    required this.intakes,
    this.selectedDay,
    this.trackedDay,
  });

  // ---- Default daily references (#173) ----------------------------------
  // Published references used when the user hasn't set their own
  // target in Settings → Nutrient goals. Fibre and calcium read
  // the SAME effective reference the diary/守线 judgement uses
  // (P1-03): EFSA adult AI 25 g/day and EFSA adult PRI
  // 950 mg/day — not the old 30 g / 1000 mg figures, which made
  // settings and the panel disagree about the denominator. A
  // personal goal (e.g. fibre 30/38 g, calcium 1000 mg) stays
  // reference-only and never becomes a second judging母.
  // Iron and magnesium default to a gender-aware value; the rest
  // are gender-neutral.
  static const double defaultFibreRefG = 25.0;
  static const double defaultSaturatedFatRefG = 20.0;
  static const double defaultSugarRefG = 50.0;
  // Public sodium line (WHO strict <2000 mg/day), not the old
  // FDA-style 2300: a personal goal displays beside this line
  // (sodium_dual_goal.dart), never instead of it (fix15).
  static const double defaultSodiumRefMg = publicSodiumLimitMg;
  static const double defaultCalciumRefMg = 950.0;
  static const double defaultPotassiumRefMg = 3500.0;
  static const double defaultVitaminDRefUg = 15.0;
  static const double defaultVitaminB12RefUg = 2.4;
  static const double defaultMagnesiumRefMg = 355.0; // non-binary midpoint

  /// Pure helpers that prefer the user's [TrackedDayEntity] per-nutrient
  /// goal when set, falling back to the published default otherwise.
  /// Public because the unit test suite asserts each one in isolation.
  static double resolveFibreReference(TrackedDayEntity? trackedDay) =>
      trackedDay?.fibreGoal ?? defaultFibreRefG;

  /// The reference used when the user has set no goal of their own: the
  /// IOM row for [user]'s age and gender (#245) when the table has one,
  /// else [fallback]. The panel and Settings -> Nutrient goals both read
  /// their defaults through here, so the two cannot disagree (#1365).
  static double defaultReferenceFor(
    String nutrientKey,
    UserEntity? user,
    double fallback,
  ) {
    if (user != null) {
      final dri = getReferenceFor(nutrient: nutrientKey, user: user);
      if (dri != null) return dri.amount;
    }
    return fallback;
  }

  static double resolveSatFatReference(TrackedDayEntity? trackedDay) =>
      trackedDay?.satFatGoal ?? defaultSaturatedFatRefG;

  static double resolveSugarsReference(TrackedDayEntity? trackedDay) =>
      trackedDay?.sugarsGoal ?? defaultSugarRefG;

  static double resolveSodiumReference(TrackedDayEntity? trackedDay) =>
      trackedDay?.sodiumGoal ?? defaultSodiumRefMg;

  static double resolveCalciumReference(TrackedDayEntity? trackedDay) =>
      trackedDay?.calciumGoal ?? defaultCalciumRefMg;

  /// Iron uses a gender-aware default that the caller supplies, since the
  /// female / male DRIs (18 vs 8 mg) are far enough apart that an averaged
  /// number would mislead one group.
  static double resolveIronReference(
    TrackedDayEntity? trackedDay,
    double genderDefault,
  ) => trackedDay?.ironGoal ?? genderDefault;

  static double resolvePotassiumReference(TrackedDayEntity? trackedDay) =>
      trackedDay?.potassiumGoal ?? defaultPotassiumRefMg;

  static double resolveVitaminDReference(TrackedDayEntity? trackedDay) =>
      trackedDay?.vitaminDGoal ?? defaultVitaminDRefUg;

  static double resolveVitaminB12Reference(TrackedDayEntity? trackedDay) =>
      trackedDay?.vitaminB12Goal ?? defaultVitaminB12RefUg;

  static double resolveMagnesiumReference(TrackedDayEntity? trackedDay) =>
      trackedDay?.magnesiumGoal ?? defaultMagnesiumRefMg;

  @override
  State<DailyNutrientPanel> createState() => _DailyNutrientPanelState();
}

/// Default-visible summary nutrients (GY 2026-12-24 approved plan):
/// sodium, added sugars, saturated fat, total energy, protein,
/// fibre — the six that answer "am I over / under" at a glance.
const List<String> dailyPanelDefaultVisibleIds = [
  'sodium',
  'addedSugars',
  'saturatedFat',
  'energy',
  'protein',
  'fibre',
];

/// Settings visibility keys ([NutrientPanelKeys]) -> budget ids.
const Map<String, String> _panelKeyToBudgetId = {
  NutrientPanelKeys.fiber: 'fibre',
  NutrientPanelKeys.sodium: 'sodium',
  NutrientPanelKeys.saturatedFat: 'saturatedFat',
  NutrientPanelKeys.sugar: 'addedSugars',
  NutrientPanelKeys.calcium: 'calcium',
  NutrientPanelKeys.iron: 'iron',
  NutrientPanelKeys.potassium: 'potassium',
  NutrientPanelKeys.vitaminD: 'vitaminD',
  NutrientPanelKeys.vitaminB12: 'vitaminB12',
  NutrientPanelKeys.magnesium: 'magnesium',
};

/// Which result rows show before "显示更多" (GY 2026-12-24):
/// the six defaults, any alarm-red row (true upper-limit excess or
/// alcohol present — promoted even if the user hid it, an over-limit
/// must not hide), and rows the user explicitly switched on in
/// Settings. A row the user explicitly switched off stays hidden
/// unless it is alarm-red. Order follows [results] order.
List<NutrientResult> dailyPanelVisibleResults(
  List<NutrientResult> results,
  Map<String, BudgetEstimate> estimates,
  Map<String, bool> visibility,
) {
  final userOn = <String>{};
  final userOff = <String>{};
  visibility.forEach((key, visible) {
    final id = _panelKeyToBudgetId[key] ?? key;
    (visible ? userOn : userOff).add(id);
  });
  // Judged by the state enum, never by bar colour: a colour
  // comparison would silently stop promoting over-limit rows.
  // Estimate-only excess is
  // estimateOver, not alarm, and does not promote.
  bool isAlarm(NutrientResult r) =>
      nutrientAlarmState(
        r,
        combinedTotal: r.total + (estimates[r.nutrientId]?.total ?? 0),
      ) ==
      NutrientAlarmState.alarm;
  return [
    for (final r in results)
      if (isAlarm(r) ||
          userOn.contains(r.nutrientId) ||
          (dailyPanelDefaultVisibleIds.contains(r.nutrientId) &&
              !userOff.contains(r.nutrientId)))
        r,
  ];
}

/// Parent -> child nutrients that also exist as their own budget
/// rows (碳水→膳食纤维, Omega3→ALA). A child renders as an
/// indented sub-row only when its own main row is not currently
/// rendered; otherwise the same value would appear twice (GY
/// 2026-12-26: fibre main row + carbs child row). The main row
/// wins because it carries the budget bar, percent, state colour,
/// official note, tap-for-contribution and alarm promotion —
/// none of which a value-only child row has. Display-only:
/// evaluation, judgement and promotion are untouched.
const Map<String, List<String>> panelParentChildIds = {
  'carbohydrates': ['fibre'],
  'omega3EpaDha': ['alphaLinolenicAcid'],
};

/// True when [childId]'s own main row is among [renderedIds], so
/// a parent must not repeat it as a child row.
bool panelChildRowSuppressed(String childId, Set<String> renderedIds) =>
    renderedIds.contains(childId);

/// Dedupe definitions by nutrientId for the diary summary panel,
/// preferring entries that carry a lower bound.
///
/// fix14 (niacin cross-page caliber): supplement-scoped caps
/// (nicotinic acid / nicotinamide / synthetic folate) keep their
/// scope — forcing allSources judged an ordinary breakfast's
/// 11 mg niacin against the 10 mg supplement nicotinic-acid UL
/// (110% in Diary, not-applicable in Limits). Vitamin C merges
/// its EFSA floor with the all-source IOM soft reference so food
/// + supplement compare against 2000 mg together.
/// Contaminant rows the weekly SUMMARY excludes by design; they
/// live in the weekly 1-7 level table only (fix18 C3).
const summaryWeeklyExcludedContaminants = {
  'methylmercury',
  'cadmium',
  'inorganicArsenic',
  'lead',
  'acrylamide',
  'polycyclicAromaticHydrocarbons',
  'nitrite',
  'sulfite',
};

List<NutrientBudget> summaryBudgetsForPanel(List<LevelDefinition> defs) {
  final byId = <String, NutrientBudget>{};
  int score(NutrientBudget nb) =>
      (nb.deferred ? 0 : 4) +
      (nb.lower != null ? 2 : 0) +
      (nb.upper != null ? 1 : 0);
  NutrientBudget copyWithScope(NutrientBudget nb, SourceScope scope) =>
      NutrientBudget(
        nutrientId: nb.nutrientId,
        lower: nb.lower,
        upper: nb.upper,
        scope: scope,
        pureUpperLimit: nb.pureUpperLimit,
        upperLimitKind: nb.upperLimitKind,
        referencePoint: nb.referencePoint,
        kcalPerGram: nb.kcalPerGram,
        note: nb.note,
        ruleId: nb.ruleId,
        ruleVersion: nb.ruleVersion,
        purpose: nb.purpose,
        deferred: nb.deferred,
        weeklyCumulative: nb.weeklyCumulative,
        dailyRuleInWeekly: nb.dailyRuleInWeekly,
      );
  for (final level in defs) {
    for (final nb in level.nutrients) {
      final existing = byId[nb.nutrientId];
      if (existing == null || score(nb) > score(existing)) {
        final keepScope =
            nb.lower == null &&
            nb.upper != null &&
            (nb.scope == SourceScope.supplementOnly ||
                nb.scope == SourceScope.supplementAndFortified);
        byId[nb.nutrientId] = copyWithScope(
          nb,
          keepScope ? nb.scope : SourceScope.allSources,
        );
      }
    }
  }
  // Vitamin C: floor row (food) + all-source soft upper (T6).
  NutrientBudget? vitCFloor;
  NutrientBudget? vitCUpper;
  for (final level in defs) {
    for (final nb in level.nutrients) {
      if (nb.nutrientId != 'vitaminC') continue;
      if (nb.lower != null) vitCFloor = nb;
      if (nb.upper?.strength == BudgetStrength.softLimit) vitCUpper = nb;
    }
  }
  if (vitCFloor != null && vitCUpper != null) {
    byId['vitaminC'] = NutrientBudget(
      nutrientId: 'vitaminC',
      lower: vitCFloor.lower,
      upper: vitCUpper.upper,
      scope: SourceScope.allSources,
      note: vitCUpper.note,
    );
  }
  return byId.values.toList();
}

/// EFSA summary panel (GY 2026-12-22): same position/style as the
/// upstream IOM panel, but references are EFSA PRI/AI from the
/// budget definitions, coverage is the full daily (30) + weekly
/// (16, contaminants excluded) nutrient set, food+supplement are
/// combined, and measured+estimate are combined with the estimate
/// segment matte-hatched. Bar fill is the nutrient identity
/// colour; status moves only the number colour (see
/// NutrientAlarmState). The 1-7 level panel below keeps the graded
/// scope-split verdicts; this panel answers "达标没有" at a glance.
class _DailyNutrientPanelState extends State<DailyNutrientPanel> {
  // GY 2026-12-24: no whole-panel collapse. Six defaults + alarm
  // rows show; the rest sit behind one 显示更多 layer. Day/week
  // switching keeps the expanded state (same State object).
  bool _showMore = false;
  bool _weekly = false;
  // Rows whose contribution ranking is expanded in place from the
  // source label (GY 2026-12-26); independent of 显示更多 and of
  // the parent/child rows.
  final Set<String> _showContribution = {};
  Future<_PanelData>? _panelDataFuture;
  // fix26.50 (row27): locked-weight label is baked into the
  // cached future in the load-time language; reload on switch.
  Locale? _loadedLocale;
  final Set<String> _showInfo = {};

  // 卡顿治理 (audit §6): evaluation + estimates for the DISPLAYED
  // window only, memoised under a key covering the record set,
  // anchor date, window, sex/age/weight and the build tag (see
  // panel_compute_cache.dart). Parent rebuilds (scroll, drag)
  // reuse it; any input change recomputes, so numbers always
  // follow the records.
  final PanelComputeMemo<_DailyComputed> _computeMemo = PanelComputeMemo();

  void _onSoftReferenceChanged() {
    if (mounted) setState(() => _panelDataFuture = _loadPanelData());
  }

  // fix26.63: watch the weight-log and user boxes whole (same
  // shape as BudgetLevelPanel fix26.61) — deleting/adding a
  // weight reading changes the locked weight behind per-kg
  // denominators, but nothing reloaded this panel, so it kept
  // judging by the deleted weight. Reloads coalesce per
  // microtask; box identity is re-checked on rebuild so a
  // profile switch re-arms on the new profile's boxes.
  final List<StreamSubscription<BoxEvent>> _dataSubs = [];
  Object? _watchedWeightBox;
  Object? _watchedUserBox;
  bool _reloadScheduled = false;

  void _scheduleReload() {
    if (_reloadScheduled || !mounted) return;
    _reloadScheduled = true;
    scheduleMicrotask(() {
      _reloadScheduled = false;
      if (mounted) setState(() => _panelDataFuture = _loadPanelData());
    });
  }

  void _watchDataBoxes() {
    try {
      final provider = locator<HiveDBProvider>();
      final weightLogBox = provider.weightLogBox;
      final userBox = provider.userBox;
      if (identical(weightLogBox, _watchedWeightBox) &&
          identical(userBox, _watchedUserBox) &&
          _dataSubs.isNotEmpty) {
        return;
      }
      _watchedWeightBox = weightLogBox;
      _watchedUserBox = userBox;
      for (final sub in _dataSubs) {
        sub.cancel();
      }
      _dataSubs
        ..clear()
        ..add(weightLogBox.watch().listen((_) => _scheduleReload()))
        ..add(userBox.watch().listen((_) => _scheduleReload()));
    } catch (_) {
      // No Hive/locator in widget tests: panel still loads once.
    }
  }

  @override
  void initState() {
    super.initState();
    softReferenceJudgementNotifier.addListener(_onSoftReferenceChanged);
  }

  @override
  void dispose() {
    softReferenceJudgementNotifier.removeListener(_onSoftReferenceChanged);
    for (final sub in _dataSubs) {
      sub.cancel();
    }
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (_panelDataFuture == null || locale != _loadedLocale) {
      _loadedLocale = locale;
      _panelDataFuture = _loadPanelData();
    }
    _watchDataBoxes();
  }

  @override
  void didUpdateWidget(covariant DailyNutrientPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.intakes != widget.intakes ||
        oldWidget.selectedDay != widget.selectedDay ||
        (oldWidget.trackedDay == null) != (widget.trackedDay == null)) {
      _panelDataFuture = _loadPanelData();
    }
    _watchDataBoxes();
  }

  Future<_PanelData> _loadPanelData() async {
    // 卡顿治理 (audit §6): user, week intakes and visibility are
    // independent loads — run them concurrently instead of serially.
    // Each keeps its own fallback, exactly as before.
    Future<UserEntity?> loadUser() async {
      try {
        return await locator<GetUserUsecase>().getUserData();
      } catch (_) {
        return null;
      }
    }

    // fix26.60 (row22 residual): week fetch must use the
    // configured day-start offset, like Límites — offset-0
    // fetchers bucketed the diary weekly panel by calendar day.
    final configFuture = () async {
      try {
        return await locator<GetConfigUsecase>().getConfig();
      } catch (_) {
        return null;
      }
    }();

    Future<List<IntakeEntity>> loadWeek() async {
      try {
        final anchor = widget.selectedDay ?? DateTime.now();
        final config = await configFuture;
        return await _fetchLastSevenDaysIntakes(
          anchor,
          dayStartOffsetHours: config?.dayStartOffsetHours ?? 0,
          dayStartOffsetMinutes: config?.dayStartOffsetMinutes ?? 0,
        );
      } catch (_) {
        return widget.intakes;
      }
    }

    // A04: plan = selected day's TrackedDay.calorieGoal (passed
    // in, diary-header source). Only a day with no stored plan
    // falls back to the recomputed goal.
    Future<double?> loadFallbackPlan() async {
      final goal = widget.trackedDay?.calorieGoal;
      if (goal != null && goal.isFinite && goal > 0) return null;
      try {
        final v = await locator<GetKcalGoalUsecase>().getKcalGoal();
        return (v.isFinite && v > 0) ? v : null;
      } catch (_) {
        return null;
      }
    }

    Future<Map<String, bool>> loadVisibility() async {
      return (await configFuture)?.nutrientPanelVisibility ?? const {};
    }

    Future<int> loadDayStartOffsetMinutes() async {
      return (await configFuture)?.dayStartOffsetTotalMinutes ?? 0;
    }

    // fix25 weight lock (GY 11:55 ruling): historical day uses
    // that day's locked weight here too, not current profile.
    Future<(double?, String)?> loadLockedWeight() async {
      final localeCode = Localizations.localeOf(context).toString();
      try {
        final user = await loadUser();
        if (user == null) return null;
        final logs = await locator<WeightLogRepository>().getAllEntries();
        return resolveLockedWeight(
          entries: logs.map(
            (e) => (date: e.filedDay ?? e.date, kg: e.weightKg),
          ),
          day: widget.selectedDay ?? DateTime.now(),
          profileKg: user.weightKG,
          today: DateTime.now(),
          languageCode: localeCode,
        );
      } catch (_) {
        return null;
      }
    }

    final loaded = await Future.wait<Object?>([
      loadUser(),
      loadWeek(),
      loadVisibility(),
      loadFallbackPlan(),
      // P1-06: quick-water entries count in this panel's water
      // row exactly as in the chip and the 守线 panel (shared
      // loader); P1-07: soft-reference judgement switch.
      loadQuickWaterRecords(widget.selectedDay ?? DateTime.now()),
      loadSoftReferenceJudgement(),
      loadLockedWeight(),
      loadDayStartOffsetMinutes(),
    ]);
    return _PanelData(
      user: loaded[0] as UserEntity?,
      weekIntakes: loaded[1] as List<IntakeEntity>,
      visibility: loaded[2] as Map<String, bool>,
      fallbackPlanKcal: loaded[3] as double?,
      quickWaterRecords: loaded[4] as List<IntakeRecord>,
      softReferenceOn: loaded[5] as bool,
      lockedWeight: loaded[6] as (double?, String)?,
      dayStartOffsetMinutes: loaded[7] as int,
    );
  }

  Future<List<IntakeEntity>> _fetchLastSevenDaysIntakes(
    DateTime anchor, {
    int dayStartOffsetHours = 0,
    int dayStartOffsetMinutes = 0,
  }) {
    final getIntakeUsecase = locator<GetIntakeUsecase>();
    Future<List<IntakeEntity>> byDay(
      Future<List<IntakeEntity>> Function(
        DateTime, {
        int dayStartOffsetHours,
        int dayStartOffsetMinutes,
      })
      fetch,
      DateTime day,
    ) => fetch(
      day,
      dayStartOffsetHours: dayStartOffsetHours,
      dayStartOffsetMinutes: dayStartOffsetMinutes,
    );
    // 7 days x 5 meals = 35 queries in parallel (was 35 serial
    // round-trips), assembled in the old serial order.
    return fetchPanelWeek<IntakeEntity>(
      anchor: anchor,
      fetchers: [
        (d) => byDay(getIntakeUsecase.getBreakfastIntakeByDay, d),
        (d) => byDay(getIntakeUsecase.getLunchIntakeByDay, d),
        (d) => byDay(getIntakeUsecase.getDinnerIntakeByDay, d),
        (d) => byDay(getIntakeUsecase.getSnackIntakeByDay, d),
        (d) => byDay(getIntakeUsecase.getSupplementIntakeByDay, d),
      ],
    );
  }

  List<NutrientBudget> _summaryBudgets(List<LevelDefinition> defs) =>
      summaryBudgetsForPanel(defs);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_PanelData>(
      future: _panelDataFuture,
      builder: (context, snapshot) {
        final data = snapshot.data;
        final user = data?.user;
        final sex =
            user?.gender == UserGenderEntity.female ||
                user?.caloriesProfile == CaloriesProfileEntity.estrogenTypical
            ? BudgetSex.female
            : BudgetSex.male;
        final anchor = widget.selectedDay ?? DateTime.now();
        // 卡顿治理 (audit §6): compute ONLY the displayed window
        // (the old build evaluated day AND week, plus estimates for
        // both, on every rebuild), memoised under a key covering
        // the record set, anchor date, window, sex/age/weight and
        // the build tag. Toggling 日/周 computes the other window
        // once and then hits the memo both ways.
        final windowIntakes = _weekly
            ? (data?.weekIntakes ?? widget.intakes)
            : widget.intakes;
        final trackedGoal = widget.trackedDay?.calorieGoal;
        final planKcal =
            (trackedGoal != null && trackedGoal.isFinite && trackedGoal > 0)
            ? trackedGoal
            : data?.fallbackPlanKcal;
        final quickWaterRecords =
            data?.quickWaterRecords ?? const <IntakeRecord>[];
        final quickWaterFp = intakeRecordListFingerprint(quickWaterRecords);
        final computed = _computeMemo.get(
          panelComputeKey(
            panel: 'dailyNutrientPanel',
            weekly: _weekly,
            anchor: anchor,
            records: intakeListFingerprint(windowIntakes),
            inputs: {
              'sex': sex.name,
              'ageYears': user?.age,
              'weightKg': data?.lockedWeight?.$1,
              'heightCm': user?.heightCM,
              'pal': user?.pal.name,
              // A04: plan in the key, or the first frame's
              // fallback denominators stick (BUILD-16 bug).
              'planKcal': planKcal,
              // P1-06/P1-07: quick-water set and the soft-reference
              // switch are inputs; changing either must recompute.
              'quickWater': '${quickWaterFp.$1}.${quickWaterFp.$2}',
              'softReferenceOn': data?.softReferenceOn ?? false,
              'dayStartOffsetMinutes': data?.dayStartOffsetMinutes ?? 0,
              'dataLoaded': data != null,
            },
          ),
          () {
            const contaminants = summaryWeeklyExcludedContaminants;
            final personalEnergyForDefs = user == null
                ? null
                : estimatePersonalEnergy(
                    sex: sex,
                    ageYears: user.age,
                    weightKg: data?.lockedWeight?.$1,
                    heightCm: user.heightCM,
                    activity: switch (user.pal) {
                      UserPALEntity.sedentary => BudgetActivityLevel.sedentary,
                      UserPALEntity.lowActive => BudgetActivityLevel.lowActive,
                      UserPALEntity.active => BudgetActivityLevel.active,
                      UserPALEntity.veryActive =>
                        BudgetActivityLevel.veryActive,
                    },
                  );
            final defs = budgetDefinitionsFor(
              weekly: _weekly,
              sex: sex,
              ageYears: user?.age,
              personalTdeeKcal: personalEnergyForDefs?.tdeeKcal,
              planKcal: planKcal,
            );
            // Week view shows the full weekly summary (same six
            // defaults, weekly bounds, rolling 7 days), not only
            // the weekly-only nutrients.
            final budgets = _weekly
                ? _summaryBudgets(
                    defs,
                  ).where((b) => !contaminants.contains(b.nutrientId)).toList()
                : _summaryBudgets(defs);
            final levelDefs = [
              LevelDefinition(
                level: 1,
                window: _weekly ? BudgetWindow.weekly : BudgetWindow.daily,
                name: 'summary',
                nutrients: budgets,
              ),
            ];
            final records = [
              ...budgetRecordsFromIntakes(windowIntakes),
              ...quickWaterRecords,
            ];
            // BUILD-17 A04 same source: selected day's plan
            // (TrackedDay.calorieGoal = diary header) is the
            // denominator here, on the 守线 page and in warnings;
            // maintenance TDEE is fallback/reference only.
            final personalEnergy = personalEnergyForDefs;
            final refE =
                planKcal ??
                personalEnergy?.tdeeKcal ??
                BudgetEngine.referenceDailyEnergyKcal;
            final evaluated = _weekly
                ? BudgetEngine.evaluateRolling7Days(
                    levelDefs,
                    records,
                    anchor,
                    bodyWeightKg: data?.lockedWeight?.$1,
                    referenceEnergyKcal: refE,
                    referenceEnergyIsPersonal:
                        planKcal != null || personalEnergy != null,
                    softReferenceEnabled: data?.softReferenceOn ?? false,
                    dayStartOffsetMinutes: data?.dayStartOffsetMinutes ?? 0,
                  )
                : BudgetEngine.evaluateDay(
                    levelDefs,
                    records,
                    anchor,
                    bodyWeightKg: data?.lockedWeight?.$1,
                    referenceEnergyKcal: refE,
                    referenceEnergyIsPersonal:
                        planKcal != null || personalEnergy != null,
                    softReferenceEnabled: data?.softReferenceOn ?? false,
                    dayStartOffsetMinutes: data?.dayStartOffsetMinutes ?? 0,
                  );
            final anchorDay = DateTime(anchor.year, anchor.month, anchor.day);
            final windowStart = _weekly
                ? anchorDay.subtract(const Duration(days: 6))
                : anchorDay;
            final quickWaterMl = quickWaterRecords
                .where((r) {
                  final d = DayBoundaryCalc.dayLabelOf(
                    r.date,
                    data?.dayStartOffsetMinutes ?? 0,
                  );
                  return !d.isBefore(windowStart) && !d.isAfter(anchorDay);
                })
                .fold(0.0, (sum, r) => sum + (r.amounts['water'] ?? 0));
            return _DailyComputed(
              quickWaterMl: quickWaterMl,
              results: evaluated.first.nutrients,
              estimates: budgetEstimatesFromIntakes(windowIntakes),
              // P1-08 missing split, same memoised compute.
              splits: budgetMissingSplitsFromIntakes(
                windowIntakes,
                SourceScope.allSources,
                {for (final r in evaluated.first.nutrients) r.nutrientId},
              ),
              windowIntakes: windowIntakes,
            );
          },
        );
        final locale = Localizations.localeOf(context);
        final results = computed.results;
        final estimates = computed.estimates;
        // Visibility split is O(rows) and depends on the settings
        // map, so it stays outside the memo: a visibility change
        // re-splits instantly without re-evaluating.
        final visible = dailyPanelVisibleResults(
          results,
          estimates,
          data?.visibility ?? const {},
        );
        final visibleIds = visible.map((r) => r.nutrientId).toSet();
        final hidden = [
          for (final r in results)
            if (!visibleIds.contains(r.nutrientId)) r,
        ];
        // Rows actually on screen right now; a parent suppresses a
        // child sub-row whose own main row is in this set, and
        // keeps it when the main row is still behind 显示更多.
        final renderedIds = {
          ...visibleIds,
          if (_showMore) ...hidden.map((r) => r.nutrientId),
        };
        // RepaintBoundary: scrolling/dragging neighbouring meal
        // lists composites this panel's cached layer instead of
        // repainting every bar. No inner scrollable is introduced,
        // so the outer drag/scroll gestures are untouched.
        return RepaintBoundary(
          child: AppCard(
            child: Padding(
              padding: const EdgeInsets.all(Dimens.spacing16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _weekly
                              ? budgetPanelText(
                                  locale,
                                  '每周营养素（滚动7天，EFSA）',
                                  'Nutrientes semanales (7 días móviles, EFSA)',
                                  'Weekly nutrients (rolling 7 days, EFSA)',
                                  hant: '每週營養素（滾動7天，EFSA）',
                                )
                              : budgetPanelText(
                                  locale,
                                  '今日营养素（EFSA）',
                                  'Nutrientes de hoy (EFSA)',
                                  "Today's nutrients (EFSA)",
                                  hant: '今日營養素（EFSA）',
                                ),
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Semantics(
                        identifier: 'daily-nutrient-panel-range',
                        child: SegmentedButton<bool>(
                          showSelectedIcon: false,
                          segments: [
                            ButtonSegment(
                              value: false,
                              label: Text(
                                budgetPanelText(locale, '日', 'Día', 'Day'),
                              ),
                            ),
                            ButtonSegment(
                              value: true,
                              label: Text(
                                budgetPanelText(
                                  locale,
                                  '周',
                                  'Semana',
                                  'Week',
                                  hant: '週',
                                ),
                              ),
                            ),
                          ],
                          selected: {_weekly},
                          onSelectionChanged: (sel) =>
                              setState(() => _weekly = sel.first),
                        ),
                      ),
                    ],
                  ),
                  if (data?.lockedWeight != null)
                    Text(
                      data!.lockedWeight!.$2,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  Semantics(
                    identifier: 'daily-panel-note',
                    child: ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      initiallyExpanded: false,
                      title: Text(
                        budgetPanelText(
                          locale,
                          '说明',
                          'Nota',
                          'Note',
                          hant: '說明',
                        ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            budgetPanelText(
                              locale,
                              '参考量EFSA PRI/AI；各来源合计，右端分式为已知口径、明细子折含估算口径（估算哑光斜纹段，判定只看实测，金额与百分比同组数）；无记录显暂无法评估、成分未知显未知、明确为0显0；柱身蓝色为实测、斜纹为估算，超限尾段与数字同步变色；点行名/柱看食物贡献；水行含快捷饮水（与饮水chip、守线总水行同一口径）；本表为各来源合计汇总行，食物端/补剂端分行与软参考行（补剂维C/胆碱/磷）见下方1到7级守线。',
                              'Referencias EFSA PRI/AI; alimentos+suplementos, medido+estimado (estimación en segmento mate rayado, el juicio solo mira lo medido); el cuerpo azul es lo medido, el rayado la estimación, y el tramo final sobre el límite cambia con los números; toca el nombre o la barra para ver la contribución; el juicio por niveles está en Límites 1-7.',
                              'EFSA PRI/AI references; food+supplements, measured+estimate combined (estimate is the matte hatched segment, judgement reads measured only); blue bar body is measured, hatch is estimate, and the over-limit tail changes with the numbers; tap a row name or bar for food contribution; tiered judgement is under Limits 1-7.',
                              hant:
                                  '參考量EFSA PRI/AI；食物+補劑合計，實測+估算合計（估算啞光斜紋段，判定只看實測）；柱身藍色為實測、斜紋為估算，超限尾段與數字同步變色；點行名/柱看食物貢獻；分級判定見下方1到7級守線。',
                            ),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Row-set missing label (P1-06): name the rows
                  // this window does not carry (daily/weekly tables
                  // differ by design; the weekly summary also
                  // folds contaminant rows into the daily/守线
                  // view) instead of letting absence read as
                  // "not tracked".
                  Builder(
                    builder: (context) {
                      // fix18 C3: partition missing rows by where
                      // they actually live — other summary window
                      // vs only the 1-7 level table (contaminants,
                      // sulfite included). The old single list
                      // pointed daily-summary readers at a weekly
                      // summary that excludes those rows.
                      final otherDefs = _weekly
                          ? defaultDailyLevelDefinitions
                          : defaultWeeklyLevelDefinitions;
                      final otherSummaryIds = [
                        for (final nb in summaryBudgetsForPanel(otherDefs))
                          if (_weekly ||
                              !summaryWeeklyExcludedContaminants.contains(
                                nb.nutrientId,
                              ))
                            nb.nutrientId,
                      ];
                      final missing = summaryRowSetMissing(
                        presentIds: [for (final r in results) r.nutrientId],
                        otherSummaryIds: otherSummaryIds,
                        levelIds: [
                          for (final l in [
                            ...defaultDailyLevelDefinitions,
                            ...defaultWeeklyLevelDefinitions,
                          ])
                            for (final nb in l.nutrients) nb.nutrientId,
                        ],
                      );
                      final text = panelSummaryMissingText(
                        locale,
                        weekly: _weekly,
                        inOtherSummaryIds: missing.inOtherSummary,
                        levelOnlyIds: missing.levelOnly,
                      );
                      if (text.isEmpty) return const SizedBox.shrink();
                      return Semantics(
                        identifier: 'daily-panel-rowset-missing',
                        child: ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          initiallyExpanded: false,
                          title: Text(
                            budgetPanelText(
                              locale,
                              '本窗口未列项目',
                              'Filas no listadas aquí',
                              'Rows not listed here',
                              hant: '本窗口未列項目',
                            ),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                text,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  // Per-row RepaintBoundary + stable key: one row's
                  // repaint (or alarm promotion reordering rows) does
                  // not repaint/rebuild its neighbours. Hidden rows
                  // stay unbuilt until 显示更多, as before.
                  for (final r in visible)
                    RepaintBoundary(
                      key: ValueKey('daily-row-${r.nutrientId}'),
                      child: _row(context, r, computed, renderedIds),
                    ),
                  if (_showMore)
                    for (final r in hidden)
                      RepaintBoundary(
                        key: ValueKey('daily-row-${r.nutrientId}'),
                        child: _row(context, r, computed, renderedIds),
                      ),
                  if (hidden.isNotEmpty && !_showMore)
                    Semantics(
                      identifier: 'daily-panel-folded-rows',
                      child: Text(
                        panelFoldedRowsText(locale, [
                          for (final r in hidden) r.nutrientId,
                        ]),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  if (hidden.isNotEmpty)
                    Semantics(
                      identifier: 'daily-nutrient-panel-show-more',
                      child: TextButton.icon(
                        onPressed: () => setState(() => _showMore = !_showMore),
                        icon: Icon(
                          _showMore
                              ? Icons.expand_less_rounded
                              : Icons.expand_more_rounded,
                        ),
                        label: Text(
                          _showMore
                              ? budgetPanelText(
                                  locale,
                                  '收起',
                                  'Mostrar menos',
                                  'Show less',
                                  hant: '收起',
                                )
                              : budgetPanelText(
                                  locale,
                                  '显示更多（另有${hidden.length}项）',
                                  'Mostrar más (${hidden.length} más)',
                                  'Show more (${hidden.length} more)',
                                  hant: '顯示更多（另有${hidden.length}項）',
                                ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _row(
    BuildContext context,
    NutrientResult r,
    _DailyComputed computed,
    Set<String> renderedIds,
  ) {
    final est = computed.estimates[r.nutrientId];
    final locale = Localizations.localeOf(context);
    final name = budgetNutrientName(locale, r.nutrientId);
    // Same headline source as the 守线 panel (Astra C-12/E-5/N04):
    // known main caliber + labelled estimate-inclusive secondary,
    // amount/percent/bar from one group of numbers, scope stated
    // on the row. Free sugars: known floor main, estimate listed
    // separately inside the headline, never summed into the floor.
    final bound = r.upperBudget ?? r.lowerBudget;
    final headline = budgetHeadlineZh(
      r,
      weekly: _weekly,
      estimate: est,
      percentLabelBase: budgetPercentLabel(locale, r),
      missingSplit: computed.splits[r.nutrientId],
      // fix26.42 (row23): headline main number is the interval
      // here too — this panel previously dropped the LOD width
      // and showed the upper bound as a measured point.
      lodIntervalWidth: lodIntervalWidthFromIntakes(
        computed.windowIntakes,
        r.nutrientId,
        r.scope,
      ),
      lodUpperOpen: lodUpperOpenFromIntakes(
        computed.windowIntakes,
        r.nutrientId,
        r.scope,
      ),
      lodHighestDayWidth: r.highestDay == null
          ? null
          : lodIntervalWidthFromIntakes(
              computed.windowIntakes,
              r.nutrientId,
              r.scope,
              day: r.highestDay,
            ),
      useKj: EnergyDisplay.usesKj(context),
    );
    // fix26.43 (row24): daily-rule rows alarm on the combined
    // highest day (headline fractions are peak/bound), so a
    // measured-under + estimate-over peak reads estimateOver.
    final combinedForAlarm = r.dailyRuleInWeekly && bound != null
        ? (headline.measuredFraction + headline.estimateFraction) * bound
        : (_weekly && !r.weeklyCumulative && bound != null)
        ? (headline.measuredFraction + headline.estimateFraction) * bound
        : r.total + (est?.total ?? 0);
    final state = nutrientAlarmState(r, combinedTotal: combinedForAlarm);
    // fix26.69: same default row as 守线 — fraction + percent at
    // the bar's right end, anomaly chip only, full amount prose
    // and official note verbatim in the ⓘ fold.
    final amountText = budgetHeadlineText(locale, headline.amountText);
    final info = nutrientInfoFor(r.nutrientId);
    final showInfo = _showInfo.contains(r.nutrientId);
    final showContribution = _showContribution.contains(r.nutrientId);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // fix26.69 unified row (shared with 守线): name line
          // with contribution chevron + details ⓘ; fraction +
          // percent move to the bar's right end below.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Semantics(
                  identifier: 'daily-row-contribution-${r.nutrientId}',
                  button: true,
                  child: InkWell(
                    onTap: () => setState(() {
                      showContribution
                          ? _showContribution.remove(r.nutrientId)
                          : _showContribution.add(r.nutrientId);
                    }),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            '$name（${budgetScopeLabel(locale, r.scope)}）',
                            softWrap: true,
                            overflow: TextOverflow.visible,
                          ),
                        ),
                        Icon(
                          showContribution
                              ? Icons.expand_more_rounded
                              : Icons.chevron_right_rounded,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Semantics(
                identifier: 'daily-row-details-${r.nutrientId}',
                button: true,
                label: budgetPanelText(
                  locale,
                  '明细说明',
                  'Detalle',
                  'Details',
                  hant: '明細說明',
                ),
                child: InkWell(
                  onTap: () => setState(() {
                    showInfo
                        ? _showInfo.remove(r.nutrientId)
                        : _showInfo.add(r.nutrientId);
                  }),
                  child: Icon(
                    showInfo ? Icons.info_rounded : Icons.info_outline_rounded,
                    size: 18,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          // Sulfite has no bar/quota: main clause stays a text
          // row, full prose in the ⓘ fold (as on 守线).
          if (r.nutrientId == 'sulfite')
            Text(
              amountText.contains('；')
                  ? amountText.substring(0, amountText.indexOf('；'))
                  : amountText,
              softWrap: true,
              overflow: TextOverflow.visible,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          // Personal sodium goal side by side with the public
          // <2000 line (fix15): the SELECTED day's own stored
          // goal only — a history day without one shows no dual
          // line and is never rewritten by today's setting.
          // Daily window only (a week sum must not compare
          // against a daily goal); unknown/no-record rows keep
          // their 暂无法评估/未知 headline with no dual verdict.
          // Public judgement (status/alarm/bar) is untouched.
          if (shouldShowSodiumDualLine(
            nutrientId: r.nutrientId,
            weekly: _weekly,
            dataState: r.dataState,
          ))
            Builder(
              builder: (context) {
                final dual = sodiumDualGoalText(
                  locale,
                  totalMg: r.total,
                  personalMg: widget.trackedDay?.sodiumGoal,
                  estimateMg: est?.total ?? 0,
                  incomplete: r.missingRecords > 0,
                );
                if (dual == null) return const SizedBox.shrink();
                return Semantics(
                  identifier: 'daily-sodium-dual-goal',
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      dual,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                );
              },
            ),
          // Empty glass slot kept for unknown/no-record/no-bound
          // rows (GY 2026-12-27): no fill, no percent; estimate
          // striped bars unchanged when showBar. fix26.43 (row24):
          // sulfite gets NO bar at all (withdrawn ADI, no quota
          // track); contribution still opens from the row name.
          if (r.nutrientId != 'sulfite')
            GuardlineBarNumbers(
              semanticsId: 'daily-row-amount-${r.nutrientId}',
              result: r,
              headline: headline,
              amountText: amountText,
              state: state,
              measuredFraction: !headline.showBar
                  ? 0
                  : bound == null
                  ? noBoundReferenceFraction(r.nutrientId, r.total)
                  : headline.measuredFraction,
              estimateFraction: !headline.showBar
                  ? 0
                  : bound == null
                  ? (est == null
                        ? 0
                        : noBoundReferenceFraction(
                                r.nutrientId,
                                r.total + est.total,
                              ) -
                              noBoundReferenceFraction(r.nutrientId, r.total))
                  : headline.estimateFraction,
              onBarTap: () => showNutrientContributionSheet(
                context,
                nutrientId: r.nutrientId,
                // Computed on tap only, then memoised per nutrient
                // in the cached window result.
                measured: computed.measuredDetailsFor(r.nutrientId, r.scope),
                estimate: est,
                unknownDetails:
                    computed.splits[r.nutrientId]?.unknownDetails ?? const [],
                windowLabel: _weekly
                    ? budgetPanelText(
                        locale,
                        '近7天',
                        'últimos 7 días',
                        'last 7 days',
                        hant: '近7天',
                      )
                    : budgetPanelText(locale, '当日', 'hoy', 'today', hant: '當日'),
              ),
            ),
          GuardlineStatusChip(
            semanticsId: 'daily-row-chip-${r.nutrientId}',
            chips: guardlineStatusChips(
              locale: locale,
              result: r,
              state: state,
              estimate: est,
              missingSplit: computed.splits[r.nutrientId],
              personalSodiumGoalMg: widget.trackedDay?.sodiumGoal,
              weekly: _weekly,
            ),
          ),
          if (showContribution)
            NutrientContributionList(
              nutrientId: r.nutrientId,
              scopeLabel: budgetScopeLabel(locale, r.scope),
              measured: computed.measuredDetailsFor(r.nutrientId, r.scope),
              estimate: est,
              unknownDetails:
                  computed.splits[r.nutrientId]?.unknownDetails ?? const [],
            ),
          // Parent/child display hierarchy (values only, dashed
          // guide, no bars; aggregation untouched).
          ..._childRows(context, r, computed, renderedIds),
          // ⓘ fold: full amount prose (caliber, estimate-inclusive
          // sentence, coverage) and the official note, verbatim —
          // folded, never deleted (GY 2027-01-01).
          if (showInfo)
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 2, bottom: 4),
              child: Text(
                [
                  amountText,
                  if (info != null)
                    '${nutrientInfoHeadlineText(locale, r.nutrientId) ?? info.headline}\n'
                        '${nutrientInfoDetailText(locale, r.nutrientId) ?? info.detailText}',
                ].join('\n'),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Indented dashed child rows: 碳水→膳食纤维→可溶/不可溶 and
  /// Omega3→ALA/EPA/DHA. Child values come from the already
  /// computed results / extra-nutrient sums; a child with no split
  /// data shows 无拆分数据, never an invented zero.
  List<Widget> _childRows(
    BuildContext context,
    NutrientResult r,
    _DailyComputed computed,
    Set<String> renderedIds,
  ) {
    final estimates = computed.estimates;
    NutrientResult? byId(String id) {
      for (final x in computed.results) {
        if (x.nutrientId == id) return x;
      }
      return null;
    }

    String fmt(double v) =>
        v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

    Widget child(int depth, String label, String value) => Padding(
      padding: EdgeInsets.only(left: 12.0 * depth, top: 1),
      child: Row(
        children: [
          const DashedGuide(height: 16),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );

    final locale = Localizations.localeOf(context);
    String extraValue(List<String> keys, String unit) {
      // Memoised per key-group in the cached window result: the
      // old build rescanned every intake for each split row on
      // every rebuild.
      final sum = computed.extraTotalFor(keys);
      if (!sum.any) {
        return budgetPanelText(
          locale,
          '无拆分数据',
          'Sin desglose',
          'No split data',
          hant: '無拆分數據',
        );
      }
      return '${fmt(sum.total)}$unit';
    }

    final rows = <Widget>[];
    // Generic dedupe: a child that has its own main row on screen
    // is not repeated under its parent (fibre under carbs, ALA
    // under Omega3). When the main row is still behind 显示更多,
    // the child row stays so the value is never lost. Split-only
    // children (可溶/不可溶, EPA/DHA) have no main row and always
    // show, under the nearest rendered ancestor.
    final fibreSuppressed = panelChildRowSuppressed('fibre', renderedIds);
    if (r.nutrientId == 'fibre' ||
        (r.nutrientId == 'carbohydrates' && !fibreSuppressed)) {
      if (r.nutrientId == 'carbohydrates') {
        final fibre = byId('fibre');
        if (fibre != null) {
          final est = estimates['fibre'];
          rows.add(
            child(
              1,
              budgetNutrientName(locale, 'fibre'),
              '${fmt(fibre.total + (est?.total ?? 0))}g',
            ),
          );
        }
      }
      final subDepth = r.nutrientId == 'carbohydrates' ? 2 : 1;
      rows
        ..add(
          child(
            subDepth,
            budgetPanelText(
              locale,
              '可溶性纤维',
              'Fibra soluble',
              'Soluble fibre',
              hant: '可溶性纖維',
            ),
            extraValue(const ['solubleFibre', 'solubleFiber'], 'g'),
          ),
        )
        ..add(
          child(
            subDepth,
            budgetPanelText(
              locale,
              '不可溶性纤维',
              'Fibra insoluble',
              'Insoluble fibre',
              hant: '不可溶性纖維',
            ),
            extraValue(const ['insolubleFibre', 'insolubleFiber'], 'g'),
          ),
        );
    }
    if (r.nutrientId == 'omega3EpaDha') {
      if (!panelChildRowSuppressed('alphaLinolenicAcid', renderedIds)) {
        final ala = byId('alphaLinolenicAcid');
        final alaEst = estimates['alphaLinolenicAcid'];
        rows.add(
          child(
            1,
            budgetPanelText(
              locale,
              'ALA（α-亚麻酸）',
              'ALA (ácido α-linolénico)',
              'ALA (α-linolenic acid)',
              hant: 'ALA（α-亞麻酸）',
            ),
            ala == null
                ? budgetPanelText(
                    locale,
                    '无拆分数据',
                    'Sin desglose',
                    'No split data',
                    hant: '無拆分數據',
                  )
                : '${fmt(ala.total + (alaEst?.total ?? 0))}g',
          ),
        );
      }
      rows
        ..add(child(1, 'EPA', extraValue(const ['epa', 'EPA'], 'mg')))
        ..add(child(1, 'DHA', extraValue(const ['dha', 'DHA'], 'mg')));
    }
    return rows;
  }
}

/// Sum of extra-nutrient [keys] over [intakes] for display-only
/// child rows. [any] is false when no record reports the split, so
/// callers show 无拆分数据 instead of a fabricated zero.
({double total, bool any, bool estimated}) extraNutrientTotalFromIntakes(
  List<IntakeEntity> intakes,
  List<String> keys,
) {
  var total = 0.0;
  var any = false;
  var estimated = false;
  for (final intake in intakes) {
    final n = intake.meal.nutriments;
    for (final key in keys) {
      final per100 = n.extraNutrients100?[key];
      if (per100 != null && per100.isFinite) {
        any = true;
        total += per100 * intake.amount / 100.0;
        if (n.isEstimated(key)) estimated = true;
      }
    }
  }
  return (total: total, any: any, estimated: estimated);
}

/// Pure-function helper that aggregates a list of intakes into per-nutrient
/// totals. Pulled out of the widget so unit tests can exercise it directly
/// without spinning up a Flutter binding. `weekly: true` divides every total
/// by 7 to convert a seven-day window into an average daily intake.
class NutrientPanelTotals {
  final double fiberG;
  final double sodiumMg;
  final double saturatedFatG;
  final double sugarG;
  final double calciumMg;
  final double ironMg;
  final double potassiumMg;
  final double vitaminDMcg;
  final double vitaminB12Mcg;
  final double magnesiumMg;

  const NutrientPanelTotals({
    required this.fiberG,
    required this.sodiumMg,
    required this.saturatedFatG,
    required this.sugarG,
    required this.calciumMg,
    required this.ironMg,
    required this.potassiumMg,
    required this.vitaminDMcg,
    required this.vitaminB12Mcg,
    required this.magnesiumMg,
  });

  factory NutrientPanelTotals.fromIntakes(
    List<IntakeEntity> intakes, {
    bool weekly = false,
  }) {
    final divisor = weekly ? 7.0 : 1.0;
    double sum(double? Function(MealNutrimentsEntity n) pick) {
      return intakes.fold<double>(0, (running, intake) {
            final per100 = pick(intake.meal.nutriments);
            if (per100 == null) return running;
            return running + intake.amount * per100 / 100.0;
          }) /
          divisor;
    }

    return NutrientPanelTotals(
      fiberG: sum((n) => n.fiber100),
      // Salt-only labels count too (sodium derived once, by the
      // P1-01 chosen basis when the printed pair conflicts);
      // summing sodium100 alone silently dropped them.
      sodiumMg: sum(
        (n) => SaltSodium.resolveSodiumMg(
          sodiumMg: n.sodium100,
          saltG: n.salt100,
          basis: n.saltSodiumBasis,
        ),
      ),
      saturatedFatG: sum((n) => n.saturatedFat100),
      sugarG: sum((n) => n.sugars100),
      calciumMg: sum((n) => n.calcium100),
      ironMg: sum((n) => n.iron100),
      potassiumMg: sum((n) => n.potassium100),
      vitaminDMcg: sum((n) => n.vitaminD100),
      vitaminB12Mcg: sum((n) => n.vitaminB12100),
      magnesiumMg: sum((n) => n.magnesium100),
    );
  }
}

/// Stable identifiers for the panel's nutrient rows. These are the keys the
/// per-nutrient visibility map uses on [ConfigEntity], so renaming any of
/// them is a backward-incompatible change: existing visibility overrides
/// would silently lose their associations.
class NutrientPanelKeys {
  NutrientPanelKeys._();

  static const String fiber = 'fiber';
  static const String sodium = 'sodium';
  static const String saturatedFat = 'saturated_fat';
  static const String sugar = 'sugar';
  static const String calcium = 'calcium';
  static const String iron = 'iron';
  static const String potassium = 'potassium';
  static const String vitaminD = 'vitamin_d';
  static const String vitaminB12 = 'vitamin_b12';
  static const String magnesium = 'magnesium';

  static const List<String> all = <String>[
    fiber,
    sodium,
    saturatedFat,
    sugar,
    calcium,
    iron,
    potassium,
    vitaminD,
    vitaminB12,
    magnesium,
  ];
}

/// One displayed window's computed panel data (卡顿治理 audit §6).
/// Held by the State memo under a full-input key; the lazy detail
/// maps below are filled on first use (bar tap / split child row)
/// and die with the entry when any input changes, so they can
/// never outlive the records they were computed from.
class _DailyComputed {
  final List<NutrientResult> results;
  final Map<String, BudgetEstimate> estimates;
  final Map<String, BudgetMissingSplit> splits;
  final List<IntakeEntity> windowIntakes;
  final double quickWaterMl;

  final Map<String, BudgetEstimate> _measuredDetails = {};
  final Map<String, ({double total, bool any, bool estimated})> _extraTotals =
      {};

  _DailyComputed({
    required this.results,
    required this.estimates,
    required this.splits,
    required this.windowIntakes,
    this.quickWaterMl = 0,
  });

  BudgetEstimate measuredDetailsFor(String nutrientId, SourceScope scope) =>
      _measuredDetails.putIfAbsent(
        '$nutrientId|${scope.name}',
        () => budgetMeasuredDetailsFromIntakes(
          windowIntakes,
          nutrientId,
          scope,
          // R042: diary water contribution includes quick
          // water, same as the 守线 panel.
          quickWaterMl: nutrientId == 'water' ? quickWaterMl : 0,
        ),
      );

  ({double total, bool any, bool estimated}) extraTotalFor(List<String> keys) =>
      _extraTotals.putIfAbsent(
        keys.join('|'),
        () => extraNutrientTotalFromIntakes(windowIntakes, keys),
      );
}

class _PanelData {
  final UserEntity? user;
  final Map<String, bool> visibility;
  final List<IntakeEntity> weekIntakes;
  final double? fallbackPlanKcal;

  /// Quick-water records for the anchor week (P1-06 shared
  /// loader with the 守线 panel).
  final List<IntakeRecord> quickWaterRecords;

  /// Soft-reference judgement switch (P1-07), default off.
  final bool softReferenceOn;

  /// fix25: (locked kg, label) for the selected day.
  final (double?, String)? lockedWeight;

  /// fix26.60: configured day-start offset for logical-day
  /// bucketing in the weekly panel.
  final int dayStartOffsetMinutes;

  _PanelData({
    required this.user,
    required this.visibility,
    required this.weekIntakes,
    this.fallbackPlanKcal,
    this.quickWaterRecords = const [],
    this.softReferenceOn = false,
    this.lockedWeight,
    this.dayStartOffsetMinutes = 0,
  });
}
