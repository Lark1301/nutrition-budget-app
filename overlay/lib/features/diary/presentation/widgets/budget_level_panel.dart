import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:opennutritracker/core/domain/entity/calories_profile_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_gender_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_pal_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_intake_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_kcal_goal_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_tracked_day_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_user_usecase.dart';
import 'package:opennutritracker/core/presentation/widgets/app_card.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/data/repository/weight_log_repository.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/day_boundary_calc.dart';
import 'package:opennutritracker/core/utils/calc/fix23_rules.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/core/utils/calc/sodium_dual_goal.dart';
import 'package:opennutritracker/core/utils/energy_display.dart';
import 'package:opennutritracker/core/utils/hive_db_provider.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_contribution_sheet.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_glass_bar.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_info.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/panel_compute_cache.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/quick_water_records.dart';
import 'package:opennutritracker/features/settings/domain/soft_reference_toggle.dart';

/// 1-to-7 level nutrition budget panel (GY's framework, EFSA basis,
/// adult-male default table). Minimal usable panel for phase 1B:
/// daily table for the selected day + weekly table over the rolling
/// 7 days ending on it, levels in priority order 1 -> 7.
///
/// Presentation rules from the framework:
///  * Pure-upper-limit items (daily level 2) show used % of the cap
///    and "到线即止，不用凑足" — never a shortfall.
///  * A-class no-upper-limit-safe entries are labelled
///    "无上限（安全）" and never alarm.
///  * B-class lower-is-better entries are labelled "越低越好"
///    (+ exposure tier when a reference point exists) and are
///    never presented as safe.
///  * Food-side and supplement-side scopes are labelled per row.
///  * Full-window basis: percent-of-energy bounds convert against
///    the personal TDEE (Mifflin-St Jeor BMR x activity factor from
///    the existing profile: age/sex/weight/height/PAL), falling
///    back to a labelled 2000 kcal when profile data is incomplete
///    — never against energy recorded so far. Total-fat range and
///    saturated-fat reference cap stay labelled distinctly
///    (区间 vs 参考上限，非硬上限). Energy shows kcal/kJ; sodium is
///    canonical with salt = sodium x 2.5 as display conversion only.
///  * Water: the row total is TOTAL water; liquids contribute by
///    water-content ratio (pure water 100%, milk 87%), and the
///    drinking/liquid volume is shown separately so 850 ml drunk
///    (500 milk + 350 water) reads as 785 ml total water.
///
/// Strings are hard-coded Chinese for this fork's phase 1B; moving
/// them into intl_en.arb / Weblate is l10n debt before any upstream
/// contribution. BUILD-12 batch C: the panel header block (title,
/// daily/weekly toggle, large-text switch, calculation notes) now
/// branches zh / es / en like the bubble guide; row-level strings
/// (nutrient names, scope/status/bound labels, notes) are still
/// Chinese-only l10n debt.

/// Panel title by locale (BUILD-12 rename, GY final): 累计摄入 ·
/// 七级把关 / 累計攝入 · 七級把關 / Ingesta · 7 niveles de
/// prioridad / Intake · 7 Priority Tiers.
String budgetPanelTitle(Locale locale) {
  if (locale.languageCode == 'zh') {
    final traditional =
        locale.scriptCode == 'Hant' ||
        const {'TW', 'HK', 'MO'}.contains(locale.countryCode);
    return traditional ? '累計攝入 · 七級把關' : '累计摄入 · 七级把关';
  }
  if (locale.languageCode == 'es') {
    return 'Ingesta · 7 niveles de prioridad';
  }
  return 'Intake · 7 Priority Tiers';
}

String _panelText(
  Locale locale,
  String zh,
  String es,
  String en, {
  String? hant,
}) => budgetPanelText(locale, zh, es, en, hant: hant);

/// fix23 window phytate mg/day, null when no phytate recorded
/// (zinc tier then lowest + labelled possibly underestimated).
/// fix26.29: only measured phytate counts; declared-estimate
/// phytate and intakes with unknown phytate make the known sum
/// a floor (partial), never a complete daily total. Weekly
/// average is per recorded day, matching the zinc valid-day
/// average, not diluted over unrecorded days.
({double? mgPerDay, bool partial}) _phytateWindow(
  List<IntakeEntity> intakes,
  int days, {
  int dayStartOffsetMinutes = 0,
}) {
  var total = 0.0;
  var seen = false;
  var partial = false;
  final recordedDays = <DateTime>{};
  for (final intake in intakes) {
    recordedDays.add(
      DayBoundaryCalc.dayLabelOf(intake.dateTime, dayStartOffsetMinutes),
    );
    final n = intake.meal.nutriments;
    final per100 = n.extraNutrients100?['phytate'];
    if (per100 == null || n.isEstimated('phytate')) {
      partial = true;
      continue;
    }
    seen = true;
    total += per100 * intake.amount / 100;
  }
  if (!seen) return (mgPerDay: null, partial: partial);
  final divisor = days > 1 && recordedDays.isNotEmpty
      ? recordedDays.length
      : days;
  return (mgPerDay: total / divisor, partial: partial);
}

// fix26.64 graphic legend + info chip (presentation only).
Widget _legendDot(
  BuildContext context,
  Locale locale,
  Color color,
  String zh,
  String es,
  String en, {
  String? hant,
}) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 4),
      Text(
        _panelText(locale, zh, es, en, hant: hant),
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ],
  );
}

Widget _legendSwatch(BuildContext context, Locale locale, bool hatched) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 22,
        height: 10,
        decoration: BoxDecoration(
          color: hatched
              ? Theme.of(context).colorScheme.surfaceContainerHighest
              : Theme.of(context).colorScheme.primary,
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          borderRadius: BorderRadius.circular(3),
        ),
        child: hatched ? const CustomPaint(painter: _HatchPainter()) : null,
      ),
      const SizedBox(width: 4),
      Text(
        hatched
            ? _panelText(locale, '估算', 'Estimación', 'Estimate', hant: '估算')
            : _panelText(locale, '实测', 'Medido', 'Measured', hant: '實測'),
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ],
  );
}

class _HatchPainter extends CustomPainter {
  const _HatchPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF9E9E9E)
      ..strokeWidth = 1;
    for (var x = -size.height; x < size.width; x += 4) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Widget _infoChip(BuildContext context, String text) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
    decoration: BoxDecoration(
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(text, style: Theme.of(context).textTheme.bodySmall),
  );
}

class BudgetLevelPanel extends StatefulWidget {
  final List<IntakeEntity> intakes;
  final DateTime? selectedDay;

  /// Selected day's plan kcal override (TrackedDay.calorieGoal).
  /// Null = load it for [selectedDay] (diary-header source), then
  /// fall back to the recomputed goal (BUILD-17 A04).
  final double? planKcal;

  const BudgetLevelPanel({
    super.key,
    required this.intakes,
    this.selectedDay,
    this.planKcal,
  });

  @override
  State<BudgetLevelPanel> createState() => _BudgetLevelPanelState();
}

class _BudgetLevelPanelState extends State<BudgetLevelPanel> {
  bool _weekly = false;
  // Large-text switch (feedback 13): default off (= unchanged),
  // scales only this panel's text, persisted locally. Stored in
  // its own Hive box so no existing box/key is touched.
  bool _largeText = false;
  static const _prefsBox = 'BudgetPanelPrefsBox';
  static const _largeTextKey = 'budgetPanelLargeText';
  Future<_BudgetData>? _future;
  // fix26.50 (row27): weightLabel is baked into _future in the
  // load-time language; a language switch must reload it.
  Locale? _loadedLocale;

  // fix16: the personal sodium goal lives on the selected day's
  // TrackedDay row; saving it changes no intake, so neither the
  // page (early-return on unchanged day+intakes) nor didUpdateWidget
  // reloaded this panel and the dual line stayed missing on 守线
  // while diary/candidate (fresh reads) showed it.
  // fix26.61 (row24 residual): watching only the selected day's
  // TrackedDay row left the WEEKLY window stale — an intake added
  // or imported on another day of the displayed week (supervision
  // construction: estimated nitrite +3mg on 12-30 while viewing
  // 12-31) never reloaded, so the estimate-over deep-orange peak
  // did not present until an unrelated selected-day change. Watch
  // both boxes whole; reloads coalesce per microtask so a bulk
  // import pays one reload, not one per record.
  final List<StreamSubscription<BoxEvent>> _dataSubs = [];
  Object? _watchedIntakeBox;
  Object? _watchedTrackedBox;
  Object? _watchedWeightBox;
  Object? _watchedUserBox;
  bool _reloadScheduled = false;

  void _scheduleReload() {
    if (_reloadScheduled || !mounted) return;
    _reloadScheduled = true;
    scheduleMicrotask(() {
      _reloadScheduled = false;
      if (mounted) setState(() => _future = _load());
    });
  }

  void _watchDataBoxes() {
    try {
      final provider = locator<HiveDBProvider>();
      final intakeBox = provider.intakeBox;
      final trackedBox = provider.trackedDayBox;
      // fix26.63: weight log + user whole too — deleting/adding a
      // weight reading changes the locked weight (and profile
      // weight) behind per-kg denominators, but neither box was
      // watched, so an open panel kept the deleted weight.
      final weightLogBox = provider.weightLogBox;
      final userBox = provider.userBox;
      if (identical(intakeBox, _watchedIntakeBox) &&
          identical(trackedBox, _watchedTrackedBox) &&
          identical(weightLogBox, _watchedWeightBox) &&
          identical(userBox, _watchedUserBox) &&
          _dataSubs.isNotEmpty) {
        return;
      }
      _watchedIntakeBox = intakeBox;
      _watchedTrackedBox = trackedBox;
      _watchedWeightBox = weightLogBox;
      _watchedUserBox = userBox;
      for (final sub in _dataSubs) {
        sub.cancel();
      }
      _dataSubs
        ..clear()
        ..add(intakeBox.watch().listen((_) => _scheduleReload()))
        ..add(trackedBox.watch().listen((_) => _scheduleReload()))
        ..add(weightLogBox.watch().listen((_) => _scheduleReload()))
        ..add(userBox.watch().listen((_) => _scheduleReload()));
    } catch (_) {
      // No Hive/locator in widget tests: panel still loads once.
    }
  }

  @override
  void dispose() {
    softReferenceJudgementNotifier.removeListener(_onSoftReferenceChanged);
    for (final sub in _dataSubs) {
      sub.cancel();
    }
    super.dispose();
  }

  // 卡顿治理 (audit §6): evaluation, per-scope estimates, vitamin
  // split and water totals for the DISPLAYED window only, memoised
  // under a key covering the record set, quick-water records,
  // anchor date, window, sex/age/weight/height/activity and the
  // build tag (see panel_compute_cache.dart). _largeText is a
  // display-only switch and deliberately not in the key.
  final PanelComputeMemo<_BudgetComputed> _computeMemo = PanelComputeMemo();

  void _onSoftReferenceChanged() {
    if (mounted) setState(() => _future = _load());
  }

  @override
  void initState() {
    super.initState();
    _loadLargeText();
    // R049: soft-reference flip reloads immediately.
    softReferenceJudgementNotifier.addListener(_onSoftReferenceChanged);
  }

  Future<void> _loadLargeText() async {
    try {
      final box = await Hive.openBox<dynamic>(_prefsBox);
      final v = box.get(_largeTextKey);
      if (mounted && v is bool) setState(() => _largeText = v);
    } catch (_) {
      // No Hive in widget tests: keep default off.
    }
  }

  Future<void> _setLargeText(bool v) async {
    setState(() => _largeText = v);
    try {
      final box = await Hive.openBox<dynamic>(_prefsBox);
      await box.put(_largeTextKey, v);
    } catch (_) {}
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (_future == null || locale != _loadedLocale) {
      _loadedLocale = locale;
      _future = _load();
    }
    _watchDataBoxes();
  }

  @override
  void didUpdateWidget(covariant BudgetLevelPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.intakes != widget.intakes ||
        oldWidget.selectedDay != widget.selectedDay ||
        oldWidget.planKcal != widget.planKcal) {
      _future = _load();
    }
    _watchDataBoxes();
  }

  Future<_BudgetData> _load() async {
    // 卡顿治理 (audit §6): profile, week intakes and quick water
    // are independent loads — run them concurrently instead of
    // serially. Each keeps its own fallback, exactly as before.
    Future<
      ({
        double? weightKg,
        String? weightLabel,
        double? heightCm,
        BudgetActivityLevel? activity,
        BudgetSex sex,
        int? ageYears,
      })
    >
    loadProfile() async {
      final locale = Localizations.localeOf(context);
      // fix26.48 (row27): resolveLockedWeight keys on
      // zh_Hant/es/en; a full locale string (zh_Hant_TW)
      // fell back to Simplified.
      final localeCode = isTraditionalChinese(locale)
          ? 'zh_Hant'
          : locale.languageCode;
      try {
        final user = await locator<GetUserUsecase>().getUserData();
        // fix23 weight lock: selected day uses latest weight
        // log on/before it; profile only as labelled fallback.
        final anchor = widget.selectedDay ?? DateTime.now();
        var entries = const <({DateTime date, double kg})>[];
        var logsLoaded = true;
        try {
          final logs = await locator<WeightLogRepository>().getAllEntries();
          entries = logs
              .map((e) => (date: e.filedDay ?? e.date, kg: e.weightKg))
              .toList();
        } catch (_) {
          logsLoaded = false;
        }
        // fix26.46 (row26): a failed log load is pending, never a
        // labelled profile fallback claiming "no weight log".
        final resolved = logsLoaded
            ? resolveLockedWeight(
                entries: entries,
                day: anchor,
                profileKg: user.weightKG,
                today: DateTime.now(),
                languageCode: localeCode,
              )
            : (
                null,
                _panelText(
                  locale,
                  '体重记录读取失败，周参考待核',
                  'No se pudo leer el registro de peso; referencia semanal pendiente',
                  'Weight log could not be read; weekly reference pending',
                  hant: '體重記錄讀取失敗，週參考待核',
                ),
              );
        return (
          weightKg: resolved.$1,
          weightLabel: resolved.$2,
          // Existing profile fields, read-only: height + PAL
          // category complete the Mifflin-St Jeor TDEE inputs.
          heightCm: user.heightCM,
          activity: switch (user.pal) {
            UserPALEntity.sedentary => BudgetActivityLevel.sedentary,
            UserPALEntity.lowActive => BudgetActivityLevel.lowActive,
            UserPALEntity.active => BudgetActivityLevel.active,
            UserPALEntity.veryActive => BudgetActivityLevel.veryActive,
          },
          // Onboarding profile drives the definition table;
          // nonBinary falls back to the male table unless a
          // calories profile says female.
          sex:
              user.gender == UserGenderEntity.female ||
                  user.caloriesProfile == CaloriesProfileEntity.estrogenTypical
              ? BudgetSex.female
              : BudgetSex.male,
          ageYears: user.age,
        );
      } catch (_) {
        return (
          weightKg: null,
          weightLabel: null,
          heightCm: null,
          activity: null,
          sex: BudgetSex.male,
          ageYears: null,
        );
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

    Future<List<IntakeEntity>> loadWeekIntakes() async {
      try {
        final anchor = widget.selectedDay ?? DateTime.now();
        final config = await configFuture;
        final getIntake = locator<GetIntakeUsecase>();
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
          dayStartOffsetHours: config?.dayStartOffsetHours ?? 0,
          dayStartOffsetMinutes: config?.dayStartOffsetMinutes ?? 0,
        );
        // 7 days x 5 meals = 35 queries in parallel (was 35 serial
        // round-trips), assembled in the old serial order.
        return await fetchPanelWeek<IntakeEntity>(
          anchor: anchor,
          fetchers: [
            (d) => byDay(getIntake.getBreakfastIntakeByDay, d),
            (d) => byDay(getIntake.getLunchIntakeByDay, d),
            (d) => byDay(getIntake.getDinnerIntakeByDay, d),
            (d) => byDay(getIntake.getSnackIntakeByDay, d),
            (d) => byDay(getIntake.getSupplementIntakeByDay, d),
          ],
        );
      } catch (_) {
        return widget.intakes;
      }
    }

    Future<int> loadDayStartOffsetMinutes() async {
      return (await configFuture)?.dayStartOffsetTotalMinutes ?? 0;
    }

    // Quick-water entries (home chip) count as measured drinking
    // water here and in the diary summary panel through the one
    // shared loader (P1-06), so chip / diary / 守线 agree.
    Future<List<IntakeRecord>> loadQuickWater() =>
        loadQuickWaterRecords(widget.selectedDay ?? DateTime.now());

    // A04 same source: the SELECTED day's stored plan
    // (TrackedDay.calorieGoal, what the diary header shows) wins;
    // only a day with no stored plan falls back to today's
    // recomputed goal, labelled as not-from-selected-day.
    // Third value: the SELECTED day's own personal sodium goal
    // (fix15 dual display). Read from that day's row only — a
    // history day keeps whatever goal it was saved with (or
    // none); today's setting never rewrites it.
    Future<(double?, bool, double?)> loadPlan() async {
      final anchor = widget.selectedDay ?? DateTime.now();
      double? sodiumGoal;
      double? storedPlan;
      try {
        final tracked = await locator<GetTrackedDayUsecase>().getTrackedDay(
          anchor,
        );
        sodiumGoal = tracked?.sodiumGoal;
        final goal = tracked?.calorieGoal;
        if (goal != null && goal.isFinite && goal > 0) storedPlan = goal;
      } catch (_) {}
      final override = widget.planKcal;
      if (override != null && override.isFinite && override > 0) {
        return (override, true, sodiumGoal);
      }
      if (storedPlan != null) return (storedPlan, true, sodiumGoal);
      try {
        final v = await locator<GetKcalGoalUsecase>().getKcalGoal();
        return ((v.isFinite && v > 0) ? v : null, false, sodiumGoal);
      } catch (_) {
        return (null, false, sodiumGoal);
      }
    }

    final loaded = await Future.wait<Object?>([
      loadProfile(),
      loadWeekIntakes(),
      loadQuickWater(),
      loadPlan(),
      loadSoftReferenceJudgement(),
      loadDayStartOffsetMinutes(),
    ]);
    final profile =
        loaded[0]
            as ({
              double? weightKg,
              String? weightLabel,
              double? heightCm,
              BudgetActivityLevel? activity,
              BudgetSex sex,
              int? ageYears,
            });
    return _BudgetData(
      weightKg: profile.weightKg,
      weightLabel: profile.weightLabel,
      heightCm: profile.heightCm,
      activity: profile.activity,
      weekIntakes: loaded[1] as List<IntakeEntity>,
      sex: profile.sex,
      ageYears: profile.ageYears,
      quickWaterRecords: loaded[2] as List<IntakeRecord>,
      planKcal: (loaded[3] as (double?, bool, double?)).$1,
      planFromSelectedDay: (loaded[3] as (double?, bool, double?)).$2,
      personalSodiumGoalMg: (loaded[3] as (double?, bool, double?)).$3,
      softReferenceOn: loaded[4] as bool,
      dayStartOffsetMinutes: loaded[5] as int,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_BudgetData>(
      future: _future,
      builder: (context, snapshot) {
        final data = snapshot.data;
        final anchor = widget.selectedDay ?? DateTime.now();
        // 卡顿治理 (audit §6): compute ONLY the displayed window,
        // memoised under a key covering the record set, quick-water
        // records, anchor date, window, sex/age/weight/height/
        // activity and the build tag. The old build re-ran the
        // evaluation, all four estimate scopes, the vitamin split
        // and the water totals on every rebuild.
        final windowIntakes = _weekly
            ? (data?.weekIntakes ?? widget.intakes)
            : widget.intakes;
        final quickWaterRecords =
            data?.quickWaterRecords ?? const <IntakeRecord>[];
        final quickWaterFp = intakeRecordListFingerprint(quickWaterRecords);
        final computeKey = panelComputeKey(
          panel: 'budgetLevelPanel',
          weekly: _weekly,
          anchor: anchor,
          records: intakeListFingerprint(windowIntakes),
          inputs: {
            'sex': (data?.sex ?? BudgetSex.male).name,
            'ageYears': data?.ageYears,
            'weightKg': data?.weightKg,
            'heightCm': data?.heightCm,
            'activity': data?.activity?.name,
            'quickWater': '${quickWaterFp.$1}.${quickWaterFp.$2}',
            // A04: plan MUST be in the key — without it the
            // data==null first frame memoised TDEE denominators
            // and the loaded plan never took effect (BUILD-16).
            'planKcal': data?.planKcal ?? widget.planKcal,
            'planFromSelectedDay': data?.planFromSelectedDay,
            // P1-07: toggling soft-reference judgement must
            // re-evaluate, never serve the other state's verdicts.
            'softReferenceOn': data?.softReferenceOn ?? false,
            'dayStartOffsetMinutes': data?.dayStartOffsetMinutes ?? 0,
            'dataLoaded': data != null,
          },
        );
        final computed = _computeMemo.get(computeKey, () {
          // Personal TDEE from the existing profile (age/sex/
          // weight/height/PAL); null = incomplete profile ->
          // labelled 2000 kcal fallback for percent-of-energy
          // bounds.
          final personalEnergy = estimatePersonalEnergy(
            sex: data?.sex ?? BudgetSex.male,
            ageYears: data?.ageYears,
            weightKg: data?.weightKg,
            heightCm: data?.heightCm,
            activity: data?.activity,
          );
          // A04: percent-of-energy bounds use personal plan E first,
          // maintenance TDEE only as labelled fallback/reference.
          final referenceEnergyKcal =
              data?.planKcal ??
              personalEnergy?.tdeeKcal ??
              BudgetEngine.referenceDailyEnergyKcal;
          final definitions = budgetDefinitionsFor(
            weekly: _weekly,
            sex: data?.sex ?? BudgetSex.male,
            ageYears: data?.ageYears,
            personalTdeeKcal: personalEnergy?.tdeeKcal,
            planKcal: data?.planKcal,
            phytateMgPerDay: _phytateWindow(
              windowIntakes,
              _weekly ? 7 : 1,
              dayStartOffsetMinutes: data?.dayStartOffsetMinutes ?? 0,
            ).mgPerDay,
            phytatePartial: _phytateWindow(
              windowIntakes,
              _weekly ? 7 : 1,
              dayStartOffsetMinutes: data?.dayStartOffsetMinutes ?? 0,
            ).partial,
          );
          final records = [
            ...budgetRecordsFromIntakes(windowIntakes),
            ...quickWaterRecords,
          ];
          final results = _weekly
              ? BudgetEngine.evaluateRolling7Days(
                  definitions,
                  records,
                  anchor,
                  bodyWeightKg: data?.weightKg,
                  referenceEnergyKcal: referenceEnergyKcal,
                  referenceEnergyIsPersonal:
                      data?.planKcal != null || personalEnergy != null,
                  softReferenceEnabled: data?.softReferenceOn ?? false,
                  dayStartOffsetMinutes: data?.dayStartOffsetMinutes ?? 0,
                )
              : BudgetEngine.evaluateDay(
                  definitions,
                  records,
                  anchor,
                  bodyWeightKg: data?.weightKg,
                  referenceEnergyKcal: referenceEnergyKcal,
                  referenceEnergyIsPersonal:
                      data?.planKcal != null || personalEnergy != null,
                  softReferenceEnabled: data?.softReferenceOn ?? false,
                  dayStartOffsetMinutes: data?.dayStartOffsetMinutes ?? 0,
                );
          // Estimates are computed per row scope (feedback 34):
          // the supplement-side estimate excludes food, the
          // food-side estimate excludes supplements, same as
          // measured detail. Only scopes actually present in the
          // results are computed.
          final presentScopes = <SourceScope>{
            for (final level in results)
              for (final r in level.nutrients) r.scope,
          };
          final estimatesByScope = <SourceScope, Map<String, BudgetEstimate>>{
            for (final scope in presentScopes)
              scope: budgetEstimatesFromIntakes(windowIntakes, scope: scope),
          };
          final split = vitaminSplitTotals(windowIntakes);
          // Drinking volume vs total-water contribution, for the
          // water row: meal liquids by water ratio + quick water
          // (pure water, 100% both ways), window-filtered like
          // the evaluation (day, or rolling 7 days ending on
          // anchor).
          final anchorDay = DateTime(anchor.year, anchor.month, anchor.day);
          final windowStart = _weekly
              ? anchorDay.subtract(const Duration(days: 6))
              : anchorDay;
          bool inWindow(DateTime d) {
            final day = DayBoundaryCalc.dayLabelOf(
              d,
              data?.dayStartOffsetMinutes ?? 0,
            );
            return !day.isBefore(windowStart) && !day.isAfter(anchorDay);
          }

          final displayedIntakes = windowIntakes
              .where((i) => inWindow(i.dateTime))
              .toList();
          final beverageTotals = beverageWaterTotals(displayedIntakes);
          final quickWaterMl = quickWaterRecords
              .where((r) => inWindow(r.date))
              .fold(0.0, (sum, r) => sum + (r.amounts['water'] ?? 0));
          final waterTotals = BeverageWaterTotals(
            beverageTotals.liquidVolumeMl + quickWaterMl,
            beverageTotals.waterContentMl + quickWaterMl,
          );
          // P1-08: missing split (estimate-covered vs truly
          // unknown) per scope, one pass per scope over the
          // displayed window, inside the same memoised compute.
          final splitsByScope = <SourceScope, Map<String, BudgetMissingSplit>>{
            for (final scope in presentScopes)
              scope: budgetMissingSplitsFromIntakes(displayedIntakes, scope, {
                for (final level in results)
                  for (final r in level.nutrients)
                    if (r.scope == scope) r.nutrientId,
              }),
          };
          return _BudgetComputed(
            personalEnergy: personalEnergy,
            results: results,
            estimatesByScope: estimatesByScope,
            splitsByScope: splitsByScope,
            split: split,
            displayedIntakes: displayedIntakes,
            quickWaterMl: quickWaterMl,
            waterTotals: waterTotals,
          );
        });
        final personalEnergy = computed.personalEnergy;
        // BUILD-16: merge same-tier sections (T2/T6 were duplicated),
        // canonical T1-T7 headings only, all seven always present.
        const tierNames = {
          1: 'T1 污染物与暴露',
          2: 'T2 营养素上限',
          3: 'T3 日常控制',
          4: 'T4 营养充足',
          5: 'T5 膳食结构',
          6: 'T6 补充剂复核',
          7: 'T7 能量平衡',
        };
        final byTier = <int, List<NutrientResult>>{};
        for (final l in computed.results) {
          byTier.putIfAbsent(l.definition.level, () => []).addAll(l.nutrients);
        }
        // Energy belongs to T7, EPA+DHA adequacy to T4 (already weekly).
        final energyRows = <NutrientResult>[];
        for (final rows in byTier.values) {
          energyRows.addAll(rows.where((r) => r.nutrientId == 'energy'));
          rows.removeWhere((r) => r.nutrientId == 'energy');
        }
        if (energyRows.isNotEmpty) {
          byTier.putIfAbsent(7, () => []).addAll(energyRows);
        }
        final results = [
          for (var t = 1; t <= 7; t++)
            LevelResult(
              definition: LevelDefinition(
                level: t,
                window: _weekly ? BudgetWindow.weekly : BudgetWindow.daily,
                name: tierNames[t]!,
                nutrients: const [],
              ),
              nutrients: byTier[t] ?? const [],
            ),
        ];
        final estimatesByScope = computed.estimatesByScope;
        final splitsByScope = computed.splitsByScope;
        final split = computed.split;
        final displayedIntakes = computed.displayedIntakes;
        final quickWaterMl = computed.quickWaterMl;
        final waterTotals = computed.waterTotals;
        final locale = Localizations.localeOf(context);
        // RepaintBoundary: scrolling/dragging neighbouring meal
        // lists composites this panel's cached layer instead of
        // repainting every bar. No inner scrollable is introduced,
        // so the outer drag/scroll gestures are untouched.
        return RepaintBoundary(
          child: AppCard(
            child: Padding(
              padding: const EdgeInsets.all(Dimens.spacing16),
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(
                    MediaQuery.textScalerOf(context).scale(1) *
                        (_largeText ? 1.35 : 1.0),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            budgetPanelTitle(locale),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Semantics(
                          identifier: 'budget-panel-window-toggle',
                          child: SegmentedButton<bool>(
                            // Inner-edge padding on both labels
                            // (build12): the selected segment's
                            // check + text used to sit against the
                            // centre divider. Padding the inner side
                            // of each label moves 每日 left and 每周
                            // right, symmetrically, in both states —
                            // so toggling never shifts the layout.
                            segments: [
                              ButtonSegment(
                                value: false,
                                label: Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: Text(
                                    _panelText(
                                      locale,
                                      '每日',
                                      'Diario',
                                      'Daily',
                                      hant: '每日',
                                    ),
                                  ),
                                ),
                              ),
                              ButtonSegment(
                                value: true,
                                label: Padding(
                                  padding: const EdgeInsets.only(left: 8),
                                  child: Text(
                                    _panelText(
                                      locale,
                                      '每周',
                                      'Semanal',
                                      'Weekly',
                                      hant: '每週',
                                    ),
                                  ),
                                ),
                              ),
                            ],
                            selected: {_weekly},
                            onSelectionChanged: (s) =>
                                setState(() => _weekly = s.first),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _panelText(
                              locale,
                              '大字（仅放大本面板）',
                              'Texto grande (solo este panel)',
                              'Large text (this panel only)',
                              hant: '大字（僅放大本面板）',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Semantics(
                          identifier: 'budget-panel-large-text-toggle',
                          container: true,
                          child: Switch(
                            value: _largeText,
                            onChanged: _setLargeText,
                          ),
                        ),
                      ],
                    ),
                    if (data?.weightLabel != null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          data!.weightLabel!,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    const SizedBox(height: Dimens.spacing8),
                    // 计算说明默认折叠 (GY 2026-12-22): one tap to expand.
                    ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      initiallyExpanded: false,
                      title: Text(
                        _panelText(
                          locale,
                          '计算说明',
                          'Cómo se calcula',
                          "How it's calculated",
                          hant: '計算說明',
                        ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      children: [
                        // fix26.64 L2: subfolds, no stacked long text.
                        ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          initiallyExpanded: false,
                          title: Text(
                            _panelText(
                              locale,
                              '窗口口径',
                              'Ventana',
                              'Window basis',
                              hant: '窗口口徑',
                            ),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                _weekly
                                    ? _panelText(
                                        locale,
                                        '滚动7天：日界限项按有效日均显示并列最高日与覆盖（覆盖=有有效值天数/7，明确为0算有效值，未记录日不拉低均值）；甲基汞/镉等按周累计，亚硝酸盐按日参考看最高日，亚硫酸盐无数值额度。主行已知口径、次行含估算口径，平均/最高/覆盖/百分比同组数；近7天无记录显暂无法评估，有记录成分未知显未知，明确为0显0。食物端与补剂端分开累计。',
                                        '7 días móviles: los límites diarios se muestran como media de días válidos con día máximo y cobertura (los días sin registro no bajan la media; lo desconocido no es 0%); metilmercurio/cadmio se acumulan por semana; con cobertura menor de 7/7 el juicio semanal queda pendiente.',
                                        'Rolling 7 days: daily-bound rows show the valid-day average with highest day and coverage (unrecorded days never dilute the average; unknown is never 0%); methylmercury/cadmium accumulate weekly; below 7/7 coverage the full-week verdict is pending.',
                                        hant:
                                            '滾動7天：日界限項按有效日均顯示並列最高日與覆蓋（覆蓋=有有效值天數/7，明確為0算有效值，未記錄日不拉低均值）；甲基汞/鎘等按週累計，亞硝酸鹽按日參考看最高日，亞硫酸鹽無數值額度。主行已知口徑、次行含估算口徑，平均/最高/覆蓋/百分比同組數；近7天無記錄顯暫無法評估，有記錄成分未知顯未知，明確為0顯0。食物端與補劑端分開累計。',
                                      )
                                    : _panelText(
                                        locale,
                                        '按全天累计，到上限即止；纯上限项不用凑足。主行已知口径、次行含估算口径，金额与百分比同组数；当日无记录显暂无法评估，有记录成分未知显未知，明确为0显0，无此来源记录显不适用。',
                                        'Acumulado de todo el día, hasta el límite; los límites puros no hay que completarlos.',
                                        'Whole-day totals, up to the limit; pure upper limits never need to be reached.',
                                        hant:
                                            '按全天累計，到上限即止；純上限項不用湊足。主行已知口徑、次行含估算口徑，金額與百分比同組數；當日無記錄顯暫無法評估，有記錄成分未知顯未知，明確為0顯0，無此來源記錄顯不適用。',
                                      ),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                        ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          initiallyExpanded: false,
                          title: Text(
                            _panelText(
                              locale,
                              '能量基准',
                              'Base energética',
                              'Energy basis',
                              hant: '能量基準',
                            ),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                budgetHeadlineText(
                                  locale,
                                  personalEnergyBasisLabelZh(
                                    personalEnergy,
                                    planKcal: data?.planKcal ?? widget.planKcal,
                                    planFromSelectedDay:
                                        data?.planFromSelectedDay ?? false,
                                    useKj: EnergyDisplay.usesKj(context),
                                  ),
                                ),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                        ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          initiallyExpanded: false,
                          title: Text(
                            _panelText(
                              locale,
                              '估算·水·颜色图例',
                              'Estimación · agua · colores',
                              'Estimate · water · colour legend',
                              hant: '估算·水·顏色圖例',
                            ),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          children: [
                            // fix26.64: graphic legend first.
                            Semantics(
                              identifier: 'budget-panel-legend',
                              child: Wrap(
                                spacing: 10,
                                runSpacing: 4,
                                children: [
                                  _legendSwatch(context, locale, false),
                                  _legendSwatch(context, locale, true),
                                  _legendDot(
                                    context,
                                    locale,
                                    const Color(0xFFD32F2F),
                                    '红',
                                    'Rojo',
                                    'Red',
                                    hant: '紅',
                                  ),
                                  _legendDot(
                                    context,
                                    locale,
                                    const Color(0xFFE65100),
                                    '深橙',
                                    'Naranja oscuro',
                                    'Deep orange',
                                    hant: '深橙',
                                  ),
                                  _legendDot(
                                    context,
                                    locale,
                                    const Color(0xFFF9A825),
                                    '橙',
                                    'Naranja',
                                    'Orange',
                                    hant: '橙',
                                  ),
                                ],
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                _panelText(
                                  locale,
                                  '估算另计行（哑光斜纹段）含用户/AI标注估算值，以及按食物成分库具体食物典型值（387种，USDA SR Legacy）/类别比例自动估算的标签缺失项，非实测、不混入判定；点开来源可逐条核对；污染物、维K2、叶酸、碘、硒、咖啡因、酒精不估算。水行总量为总水（目标2.5L含食物水分，EFSA）：液体按含水比例计入（纯水100%、牛奶87%，未识别液体按100%），饮水/液体量在水行另行标注；首页饮水目标1.9L为总水减食物水分约20%，同一口径。颜色：柱色为营养素身份色（玻璃亮面=实测，哑光斜纹=估算），状态只动数字颜色——红=酒精有量/实测真超上限，深橙=蛋白质超软上限/含估算超标，橙=达上限80%警告；点行名（来源标注）或柱看食物贡献排行。',
                                  'La fila de estimación (segmento mate rayado) contiene estimaciones marcadas por el usuario o la IA y huecos de etiqueta estimados automáticamente con valores típicos de alimentos concretos de la biblioteca (387 alimentos, USDA SR Legacy) o proporciones por categoría. Las estimaciones no son medidas y nunca entran en el juicio; abre las fuentes para comprobar cada una. Contaminantes, vitamina K2, folato, yodo, selenio, cafeína y alcohol no se estiman. El total de agua es agua total (objetivo 2,5 L incluyendo el agua de los alimentos, EFSA): los líquidos cuentan por su proporción de agua (agua pura 100%, leche 87%, líquidos no reconocidos 100%), y el volumen bebido/líquido se indica aparte en la fila de agua; el objetivo de bebida de 1,9 L es el agua total menos ~20% de agua de alimentos, la misma base. Colores: el relleno es el color de identidad del nutriente (cristal brillante = medido, rayado mate = estimación); el estado solo mueve el color del número: rojo = alcohol presente / medido realmente sobre el límite, naranja oscuro = proteína sobre su límite blando / sobre el límite incluyendo estimaciones, naranja = aviso al 80% del límite. Toca el nombre de una fila (etiqueta de fuente) o la barra para ver el ranking de contribución.',
                                  'The estimate row (matte hatched segment) holds user/AI-labelled estimates and label gaps auto-estimated from typical values of specific foods in the food library (387 foods, USDA SR Legacy) or category ratios. Estimates are not measured and never enter the judgement; open the sources to check each one. Contaminants, vitamin K2, folate, iodine, selenium, caffeine and alcohol are not estimated. The water row total is total water (2.5 L target including food water, EFSA): liquids count by water-content ratio (pure water 100%, milk 87%, unrecognised liquids 100%), and drinking/liquid volume is labelled separately on the water row; the home drinking target of 1.9 L is total water minus about 20% food water, the same basis. Colours: bar fills are nutrient identity colours (glossy glass = measured, matte hatch = estimate); status moves only the number colour — red = alcohol present / measured truly over the limit, deep orange = protein over its soft cap / over including estimates, orange = 80%-of-limit warning. Tap a row name (source label) or bar for the food contribution ranking.',
                                  hant:
                                      '估算另計行（啞光斜紋段）含用戶/AI標註估算值，以及按食物成分庫具體食物典型值（387種，USDA SR Legacy）/類別比例自動估算的標籤缺失項，非實測、不混入判定；點開來源可逐條核對；污染物、維K2、葉酸、碘、硒、咖啡因、酒精不估算。水行總量為總水（目標2.5L含食物水分，EFSA）：液體按含水比例計入（純水100%、牛奶87%，未識別液體按100%），飲水/液體量在水行另行標註；首頁飲水目標1.9L為總水減食物水分約20%，同一口徑。顏色：柱色為營養素身份色（玻璃亮面=實測，啞光斜紋=估算），狀態只動數字顏色——紅=酒精有量/實測真超上限，深橙=蛋白質超軟上限/含估算超標，橙=達上限80%警告；點行名（來源標註）或柱看食物貢獻排行。',
                                ),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    // Row-set missing label (P1-06): the daily and
                    // weekly tables carry different rows by design;
                    // name what this window omits and where it
                    // lives, so a missing row never reads as
                    // "not tracked".
                    Builder(
                      builder: (context) {
                        final missing = rowSetMissingIds(
                          [
                            for (final l in results)
                              for (final r in l.nutrients) r.nutrientId,
                          ],
                          [
                            for (final l
                                in (_weekly
                                    ? defaultDailyLevelDefinitions
                                    : defaultWeeklyLevelDefinitions))
                              for (final nb in l.nutrients) nb.nutrientId,
                          ],
                        );
                        final text = panelRowSetMissingText(
                          locale,
                          weekly: _weekly,
                          missingIds: missing,
                        );
                        if (text.isEmpty) return const SizedBox.shrink();
                        return Semantics(
                          identifier: 'budget-panel-rowset-missing',
                          child: ExpansionTile(
                            tilePadding: EdgeInsets.zero,
                            initiallyExpanded: false,
                            title: Text(
                              _panelText(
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
                    for (final level in results) ...[
                      const SizedBox(height: Dimens.spacing12),
                      Text(
                        budgetPanelText(
                          locale,
                          level.definition.name,
                          budgetLevelName(locale, level.definition.name),
                          budgetLevelName(locale, level.definition.name),
                          hant: budgetLevelName(locale, level.definition.name),
                        ),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      // Empty level (daily 1级: pollutants are
                      // weekly-only, GY 2026-12-26 21:40): show
                      // the heading plus a placeholder line
                      // pointing at the other window instead of
                      // hiding the level, so 1-7 headings are
                      // always complete. No values, no verdict.
                      if (level.nutrients.isEmpty)
                        Text(
                          _panelText(
                            locale,
                            '本级在${_weekly ? '每周' : '每日'}表暂无项目（见另一窗口）。',
                            'Este nivel no tiene filas en la vista ${_weekly ? 'semanal' : 'diaria'} (ver la otra ventana).',
                            'No rows in this tier in the ${_weekly ? 'weekly' : 'daily'} view (see the other window).',
                            hant: '本級在${_weekly ? '每週' : '每日'}表暫無項目（見另一窗口）。',
                          ),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      for (final (rowIndex, r) in level.nutrients.indexed)
                        // Per-row RepaintBoundary + stable key
                        // (level+index+nutrient+scope: the same
                        // nutrient can appear in more than one
                        // level, and the index guarantees uniqueness
                        // within a level).
                        RepaintBoundary(
                          key: ValueKey(
                            'budget-row-${level.definition.level}-'
                            '$rowIndex-${r.nutrientId}-${r.scope.name}',
                          ),
                          child: _BudgetRow(
                            result: r,
                            weekly: _weekly,
                            personalSodiumGoalMg: r.nutrientId == 'sodium'
                                ? data?.personalSodiumGoalMg
                                : null,
                            estimate: estimatesByScope[r.scope]?[r.nutrientId],
                            missingSplit: splitsByScope[r.scope]?[r.nutrientId],
                            // fix26.42 (row23): scope-aware width;
                            // food LOD must not leak into the
                            // supplement+fortified row.
                            lodIntervalWidth: lodIntervalWidthFromIntakes(
                              displayedIntakes,
                              r.nutrientId,
                              r.scope,
                            ),
                            lodUpperOpen: lodUpperOpenFromIntakes(
                              displayedIntakes,
                              r.nutrientId,
                              r.scope,
                            ),
                            lodHighestDayWidth: r.highestDay == null
                                ? null
                                : lodIntervalWidthFromIntakes(
                                    displayedIntakes,
                                    r.nutrientId,
                                    r.scope,
                                    day: r.highestDay,
                                  ),
                            // 卡顿治理 (audit §6): measured/missing
                            // details are lazy loaders, not build-
                            // time scans. The old build ran both
                            // full-intake scans for EVERY row on
                            // EVERY rebuild, although they are only
                            // shown after 明细说明 is expanded or the
                            // bar is tapped. The row memoises the
                            // loaded values under detailsKey, so a
                            // record/window/profile change reloads
                            // them and stale details never show.
                            detailsKey: computeKey,
                            measuredLoader: () =>
                                budgetMeasuredDetailsFromIntakes(
                                  displayedIntakes,
                                  r.nutrientId,
                                  r.scope,
                                  quickWaterMl: r.nutrientId == 'water'
                                      ? quickWaterMl
                                      : 0,
                                ),
                            waterTotals: r.nutrientId == 'water'
                                ? waterTotals
                                : null,
                            missingDetailsLoader: () =>
                                budgetMissingDetailsFromIntakes(
                                  displayedIntakes,
                                  r.nutrientId,
                                  r.scope,
                                ),
                          ),
                        ),
                    ],
                    if (split.hasAny ||
                        split.k2Known ||
                        windowIntakes.isNotEmpty) ...[
                      const SizedBox(height: Dimens.spacing12),
                      Text(
                        _panelText(
                          locale,
                          '维生素D分型与K2（单独累计）',
                          'Vitamina D por tipo y K2 (acumulado aparte)',
                          'Vitamin D by type and K2 (accumulated separately)',
                          hant: '維生素D分型與K2（單獨累計）',
                        ),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Wrap(
                        spacing: 4,
                        runSpacing: 2,
                        children: [
                          _infoChip(
                            context,
                            _panelText(
                              locale,
                              '维D2 ${split.d2Ug.toStringAsFixed(1)}µg · '
                                  '维D3 ${split.d3Ug.toStringAsFixed(1)}µg'
                                  '${split.dUnspecifiedUg > 0 ? ' · 未分型 ${split.dUnspecifiedUg.toStringAsFixed(1)}µg' : ''}'
                                  ' · EFSA等值合计 ${split.dTotalEfsaUg.toStringAsFixed(1)}µg（判定口径）',
                              'D2 ${split.d2Ug.toStringAsFixed(1)} µg · '
                                  'D3 ${split.d3Ug.toStringAsFixed(1)} µg'
                                  '${split.dUnspecifiedUg > 0 ? ' · sin tipificar ${split.dUnspecifiedUg.toStringAsFixed(1)} µg' : ''}'
                                  ' · total equivalente EFSA ${split.dTotalEfsaUg.toStringAsFixed(1)} µg (criterio de juicio)',
                              'D2 ${split.d2Ug.toStringAsFixed(1)} µg · '
                                  'D3 ${split.d3Ug.toStringAsFixed(1)} µg'
                                  '${split.dUnspecifiedUg > 0 ? ' · untyped ${split.dUnspecifiedUg.toStringAsFixed(1)} µg' : ''}'
                                  ' · EFSA-equivalent total ${split.dTotalEfsaUg.toStringAsFixed(1)} µg (judging basis)',
                              hant:
                                  '維D2 ${split.d2Ug.toStringAsFixed(1)}µg · '
                                  '維D3 ${split.d3Ug.toStringAsFixed(1)}µg'
                                  '${split.dUnspecifiedUg > 0 ? ' · 未分型 ${split.dUnspecifiedUg.toStringAsFixed(1)}µg' : ''}'
                                  ' · EFSA等值合計 ${split.dTotalEfsaUg.toStringAsFixed(1)}µg（判定口徑）',
                            ),
                          ),
                          _infoChip(
                            context,
                            _panelText(
                              locale,
                              '效力估算 ${split.potencyEstimateUg.toStringAsFixed(1)}µg'
                                  '（D2/D3等值合计）',
                              'Estimación de potencia ${split.potencyEstimateUg.toStringAsFixed(1)} µg'
                                  ' (total equivalente D2/D3)',
                              'Potency estimate ${split.potencyEstimateUg.toStringAsFixed(1)} µg'
                                  ' (D2/D3 equivalent total)',
                              hant:
                                  '效力估算 ${split.potencyEstimateUg.toStringAsFixed(1)}µg'
                                  '（D2/D3等值合計）',
                            ),
                          ),
                          // K2: amount only, no progress bar, no target —
                          // EFSA set no reference value for K2 and it is
                          // never merged into the K1 verdict.
                          _infoChip(
                            context,
                            split.k2Known
                                ? _panelText(
                                    locale,
                                    '维生素K2 ${split.k2Ug.toStringAsFixed(1)}µg · 无官方参考值'
                                        '（EFSA未设，不并入K1判定）',
                                    'Vitamina K2 ${split.k2Ug.toStringAsFixed(1)} µg · sin valor de referencia oficial'
                                        ' (EFSA no lo fijó, no entra en el juicio K1)',
                                    'Vitamin K2 ${split.k2Ug.toStringAsFixed(1)} µg · no official reference value'
                                        ' (EFSA set none, never merged into the K1 verdict)',
                                    hant:
                                        '維生素K2 ${split.k2Ug.toStringAsFixed(1)}µg · 無官方參考值'
                                        '（EFSA未設，不併入K1判定）',
                                  )
                                : _panelText(
                                    locale,
                                    '维生素K2 未知（无记录含K2数据）· 无官方参考值'
                                        '（EFSA未设，不并入K1判定）',
                                    'Vitamina K2 desconocida (ningún registro trae datos K2) · sin valor de referencia oficial'
                                        ' (EFSA no lo fijó, no entra en el juicio K1)',
                                    'Vitamin K2 unknown (no record carries K2 data) · no official reference value'
                                        ' (EFSA set none, never merged into the K1 verdict)',
                                    hant:
                                        '維生素K2 未知（無記錄含K2數據）· 無官方參考值'
                                        '（EFSA未設，不併入K1判定）',
                                  ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// One displayed window's computed panel data (卡顿治理 audit §6),
/// held by the State memo under a full-input key.
class _BudgetComputed {
  final PersonalEnergyEstimate? personalEnergy;
  final List<LevelResult> results;
  final Map<SourceScope, Map<String, BudgetEstimate>> estimatesByScope;
  final Map<SourceScope, Map<String, BudgetMissingSplit>> splitsByScope;
  final VitaminSplitTotals split;
  final List<IntakeEntity> displayedIntakes;
  final double quickWaterMl;
  final BeverageWaterTotals waterTotals;
  const _BudgetComputed({
    required this.personalEnergy,
    required this.results,
    required this.estimatesByScope,
    required this.splitsByScope,
    required this.split,
    required this.displayedIntakes,
    required this.quickWaterMl,
    required this.waterTotals,
  });
}

class _BudgetData {
  final bool planFromSelectedDay;
  final double? weightKg;

  /// fix23 weight source label (locked log date / profile).
  final String? weightLabel;
  final double? heightCm;
  final BudgetActivityLevel? activity;
  final List<IntakeEntity> weekIntakes;
  final BudgetSex sex;
  final int? ageYears;
  final List<IntakeRecord> quickWaterRecords;
  final double? planKcal;

  /// Soft-reference judgement switch (P1-07), default off.
  final bool softReferenceOn;

  /// Selected day's own personal sodium goal (fix15), null when
  /// that day has none stored.
  final double? personalSodiumGoalMg;

  /// fix26.60: configured day-start offset for logical-day
  /// bucketing in the weekly panel.
  final int dayStartOffsetMinutes;
  const _BudgetData({
    required this.weightKg,
    this.weightLabel,
    this.heightCm,
    this.activity,
    required this.weekIntakes,
    this.sex = BudgetSex.male,
    this.ageYears,
    this.quickWaterRecords = const [],
    this.planKcal,
    this.planFromSelectedDay = false,
    this.softReferenceOn = false,
    this.personalSodiumGoalMg,
    this.dayStartOffsetMinutes = 0,
  });
}

class _BudgetRow extends StatefulWidget {
  final NutrientResult result;
  final bool weekly;
  final BudgetEstimate? estimate;

  /// P1-08 missing split for this row (estimate-covered vs
  /// truly unknown), computed once per window in the memo.
  final BudgetMissingSplit? missingSplit;

  /// fix23 LOD interval width in this row total.
  final double lodIntervalWidth;
  final bool lodUpperOpen;
  final double? lodHighestDayWidth;

  /// Identity of the panel computation these details belong to
  /// (the memo key). When it changes, lazily loaded details are
  /// dropped and reloaded on next use — never shown stale.
  final String detailsKey;

  /// Measured per-record breakdown (feedback 32), expandable like
  /// the estimate sources; detail sum = measured total. Lazy:
  /// only invoked when 明细说明 is expanded or the bar is tapped
  /// (卡顿治理 audit §6), then memoised in State.
  final BudgetEstimate Function() measuredLoader;

  /// Water row only: drinking volume vs total-water contribution.
  final BeverageWaterTotals? waterTotals;

  /// Records truly missing this nutrient (estimate-covered records
  /// excluded), expandable for error screening. Lazy like
  /// [measuredLoader].
  final List<String> Function() missingDetailsLoader;

  /// Sodium row only: selected day's personal goal for the
  /// side-by-side dual line (fix15); null on every other row.
  final double? personalSodiumGoalMg;
  const _BudgetRow({
    required this.result,
    this.weekly = false,
    this.personalSodiumGoalMg,
    this.estimate,
    this.missingSplit,
    this.lodIntervalWidth = 0,
    this.lodUpperOpen = false,
    this.lodHighestDayWidth,
    required this.detailsKey,
    required this.measuredLoader,
    this.waterTotals,
    required this.missingDetailsLoader,
  });

  @override
  State<_BudgetRow> createState() => _BudgetRowState();
}

class _BudgetRowState extends State<_BudgetRow> {
  bool _showEstimateSources = false;
  bool _showMeasuredSources = false;
  bool _showMissing = false;
  bool _showDetails = false; // 计算说明默认折叠
  // fix26.64 (guardline folding UI): L1 subfolds inside 明细说明
  // are mutually exclusive — opening one closes the others, so
  // expanding a row shows a menu, never stacked long text.
  // 'sources' | 'caliber' | 'completeness' | 'official' | null.
  String? _openSection;
  // Contribution ranking expanded in place from the source label
  // (GY 2026-12-26); independent of 明细说明/官方说明 toggles.
  bool _showContribution = false;

  NutrientResult get result => widget.result;
  BudgetEstimate? get estimate => widget.estimate;
  BeverageWaterTotals? get waterTotals => widget.waterTotals;

  // Lazily loaded details, memoised per detailsKey.
  String? _loadedDetailsKey;
  BudgetEstimate? _measuredCache;
  List<String>? _missingCache;

  void _dropStaleDetails() {
    if (_loadedDetailsKey != widget.detailsKey) {
      _loadedDetailsKey = widget.detailsKey;
      _measuredCache = null;
      _missingCache = null;
    }
  }

  BudgetEstimate get _measured {
    _dropStaleDetails();
    return _measuredCache ??= widget.measuredLoader();
  }

  List<String> get _missingDetails {
    _dropStaleDetails();
    return _missingCache ??= widget.missingDetailsLoader();
  }

  String _fmt(double v) =>
      v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  // fix26.64: L1 subfold header (menu row, not long text).
  Widget _sectionHeader(
    BuildContext context,
    Locale locale,
    String section,
    String zh,
    String es,
    String en, {
    String? hant,
  }) {
    final open = _openSection == section;
    return Semantics(
      identifier:
          'budget-row-fold-$section-${result.nutrientId}-${result.scope.name}',
      button: true,
      child: InkWell(
        onTap: () => setState(() => _openSection = open ? null : section),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              Icon(
                open ? Icons.expand_more_rounded : Icons.chevron_right_rounded,
                size: 16,
              ),
              Expanded(
                child: Text(
                  _panelText(locale, zh, es, en, hant: hant),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // fix26.64: L0 status chips — short words only; judgement
  // (over / estimate-over / unknown count / estimate separate /
  // pure cap) stays visible by default, explanation folds to L1.
  List<String> _statusChips(Locale locale, NutrientAlarmState state) {
    final r = result;
    final chips = <String>[];
    switch (state) {
      case NutrientAlarmState.alarm:
        chips.add(
          _panelText(
            locale,
            '超上限',
            'Sobre el límite',
            'Over limit',
            hant: '超上限',
          ),
        );
      case NutrientAlarmState.estimateOver:
        chips.add(
          _panelText(
            locale,
            '含估算可能超',
            'Puede superar c/est.',
            'May exceed incl. estimate',
            hant: '含估算可能超',
          ),
        );
      case NutrientAlarmState.warning:
        chips.add(
          _panelText(
            locale,
            '近线',
            'Cerca del límite',
            'Near limit',
            hant: '近線',
          ),
        );
      case NutrientAlarmState.softCap:
        chips.add(
          _panelText(
            locale,
            '超软上限',
            'Sobre límite blando',
            'Over soft cap',
            hant: '超軟上限',
          ),
        );
      case NutrientAlarmState.lowerIsBetter:
        chips.add(
          _panelText(
            locale,
            '越低越好',
            'Menos es mejor',
            'Lower is better',
            hant: '越低越好',
          ),
        );
      case NutrientAlarmState.customReminder:
      case NutrientAlarmState.ok:
        break;
    }
    final unknown = widget.missingSplit?.unknownRecords ?? 0;
    if (unknown > 0) {
      chips.add(
        _panelText(
          locale,
          '未知 $unknown 项',
          'Desconocido ×$unknown',
          'Unknown ×$unknown',
          hant: '未知 $unknown 項',
        ),
      );
    }
    if (estimate != null && estimate!.records > 0) {
      chips.add(
        _panelText(
          locale,
          '估算另列',
          'Estimación aparte',
          'Estimate separate',
          hant: '估算另列',
        ),
      );
    }
    if (r.pureUpperLimit && r.upperBudget != null) {
      chips.add(
        _panelText(locale, '纯上限', 'Solo límite', 'Cap only', hant: '純上限'),
      );
    }
    // fix26.65: salt conversion sentence folds to caliber.
    if (r.nutrientId == 'addedSugars') {
      chips.add(
        _panelText(
          locale,
          '已知下界',
          'Mínimo conocido',
          'Known lower bound',
          hant: '已知下界',
        ),
      );
    }
    return chips;
  }

  @override
  Widget build(BuildContext context) {
    final r = result;
    // Lazy details (卡顿治理 audit §6): loaded on first expansion
    // or bar tap, memoised per detailsKey; collapsed rows and
    // plain rebuilds never run the per-record scans.
    final measured = _showDetails ? _measured : null;
    final info = nutrientInfoFor(r.nutrientId);
    final unit = NutrientUnits.canonical[r.nutrientId] ?? '';
    final locale = Localizations.localeOf(context);
    // T1 row is the phosphate-additive ADI exposure rule, not
    // phosphorus the nutrient (adequacy is T4 phosphorus-ai).
    final name = budgetNutrientName(
      locale,
      r.ruleKey.startsWith('phosphates-adi@')
          ? 'phosphatesAdditives'
          : r.nutrientId,
    );
    // Single headline source (Astra N04/E-5/M16): amount, percent
    // and bar fractions come from the same group of numbers;
    // known is the main caliber, estimate-inclusive is a labelled
    // secondary caliber. No-record / not-applicable / unknown
    // rows show no percent and no bar; sulfite has no quota/bar.
    final bound = r.upperBudget ?? r.lowerBudget;
    final headline = budgetHeadlineZh(
      r,
      weekly: widget.weekly,
      estimate: estimate,
      percentLabelBase: budgetPercentLabel(locale, r),
      missingSplit: widget.missingSplit,
      lodIntervalWidth: widget.lodIntervalWidth,
      lodUpperOpen: widget.lodUpperOpen,
      lodHighestDayWidth: widget.lodHighestDayWidth,
      useKj: EnergyDisplay.usesKj(context),
    );
    final referenceLabel = bound == null && headline.showBar
        ? noBoundReferenceLabel(locale, r.nutrientId)
        : null;
    // fix26.48 (row27): adapter headline wording is Simplified
    // by construction; es/en run through the phrase layer,
    // Simplified verbatim.
    final localizedAmount = budgetHeadlineText(locale, headline.amountText);
    final amountText = referenceLabel == null
        ? localizedAmount
        : '$localizedAmount（$referenceLabel）';
    // fix26.65 L0 slim: main clause only on the default row;
    // secondary caliber sentence (estimate/peak/coverage/zinc
    // tier) moves verbatim into the caliber subfold. Judgement
    // stays visible via percent, bar and the single status chip.
    final sep = amountText.indexOf('；');
    final mainAmountText = sep > 0 ? amountText.substring(0, sep) : amountText;
    final percentLabel = headline.percentLabel == null
        ? null
        : budgetPercentLabelText(locale, headline.percentLabel);
    final percentValue = headline.percentValue;
    // Alarm estimate-over check on the same caliber as the bound:
    // weekly daily-derived rows compare the combined valid-day
    // average scaled to the week bound; daily-rule rows compare
    // the highest day, never the week sum.
    // fix26.43 (row24): daily-rule rows alarm on the combined
    // highest day (headline fractions are peak/bound), so a
    // measured-under + estimate-over peak reads estimateOver.
    final combinedForAlarm = r.dailyRuleInWeekly && bound != null
        ? (headline.measuredFraction + headline.estimateFraction) * bound
        : (widget.weekly && !r.weeklyCumulative && bound != null)
        ? (headline.measuredFraction + headline.estimateFraction) * bound
        : r.total + (estimate?.total ?? 0);
    final state = nutrientAlarmState(r, combinedTotal: combinedForAlarm);
    final numberColor = nutrientStateNumberColor(
      state,
      Theme.of(context).brightness,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name on its own line, fraction + percentage on the
          // next, both complete (GY 2026-12-26: the shared row
          // ellipsised name and bound text, losing information).
          // Contribution entry (GY 2026-12-26): the source label
          // itself is the entry — name line + amount line (占比/
          // 上限 text) form one tap area, › hints it, and the same
          // area expands/collapses the contribution ranking in
          // place. Scope matches the label: measured/estimate
          // details here are already scope-filtered, so a food-
          // side row never lists supplements. The bar tap keeps
          // opening the same ranking as a sheet.
          // fix26.66 L0: name row only (name + contribution
          // chevron + details icon); fraction/percent move to
          // the bar's right end below.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Semantics(
                  identifier:
                      'budget-row-contribution-${r.nutrientId}-${r.scope.name}',
                  button: true,
                  child: InkWell(
                    onTap: () =>
                        setState(() => _showContribution = !_showContribution),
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
                          _showContribution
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
                identifier:
                    'budget-row-details-${r.nutrientId}-${r.scope.name}',
                button: true,
                label: _panelText(
                  locale,
                  '明细说明',
                  'Detalle',
                  'Details',
                  hant: '明細說明',
                ),
                child: InkWell(
                  onTap: () => setState(() => _showDetails = !_showDetails),
                  child: Icon(
                    _showDetails
                        ? Icons.info_rounded
                        : Icons.info_outline_rounded,
                    size: 18,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          // Sulfite has no bar/quota: its amount stays a text row.
          if (r.nutrientId == 'sulfite')
            Text(
              mainAmountText,
              softWrap: true,
              overflow: TextOverflow.visible,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          // Personal sodium goal beside the public <2000 line
          // (fix15), same wording as the diary panel. Daily
          // window only; unknown/no-record rows show no dual
          // verdict; engine status/alarm above is untouched.
          if (shouldShowSodiumDualLine(
            nutrientId: r.nutrientId,
            weekly: widget.weekly,
            dataState: r.dataState,
          ))
            Builder(
              builder: (context) {
                final dual = sodiumDualGoalText(
                  locale,
                  totalMg: r.total,
                  personalMg: widget.personalSodiumGoalMg,
                  estimateMg: estimate?.total ?? 0,
                  incomplete: r.missingRecords > 0,
                );
                if (dual == null) return const SizedBox.shrink();
                return Semantics(
                  identifier: 'budget-sodium-dual-goal',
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
          // fix26.66: fraction + percent sit at the bar's right
          // end in one right-aligned column (Cronometer layout,
          // GY 2027-01-01); narrow widths stack the number block
          // under the bar instead of squeezing either.
          if (r.nutrientId != 'sulfite')
            LayoutBuilder(
              builder: (context, constraints) {
                final bar = NutrientGlassBar(
                  nutrientId: r.nutrientId,
                  measuredFraction: !headline.showBar
                      ? 0
                      : bound == null
                      ? noBoundReferenceFraction(r.nutrientId, r.total)
                      : headline.measuredFraction,
                  estimateFraction: !headline.showBar
                      ? 0
                      : bound == null
                      ? (estimate == null
                            ? 0
                            : noBoundReferenceFraction(
                                    r.nutrientId,
                                    r.total + estimate!.total,
                                  ) -
                                  noBoundReferenceFraction(
                                    r.nutrientId,
                                    r.total,
                                  ))
                      : headline.estimateFraction,
                  onTap: () => showNutrientContributionSheet(
                    context,
                    nutrientId: r.nutrientId,
                    measured: _measured,
                    estimate: estimate,
                    unknownDetails: _missingDetails,
                  ),
                );
                final fraction = headline.fractionText;
                final statusWord = switch (r.dataState) {
                  BudgetDataState.unknown => '未知',
                  BudgetDataState.noRecords => '无记录',
                  BudgetDataState.notApplicable => '不适用',
                  _ => null,
                };
                final numbers = Semantics(
                  identifier:
                      'budget-row-amount-${r.nutrientId}-${r.scope.name}',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        fraction != null
                            ? budgetHeadlineText(locale, fraction)
                            : budgetHeadlineText(
                                locale,
                                statusWord ?? mainAmountText,
                              ),
                        softWrap: false,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (percentValue != null)
                        Text.rich(
                          TextSpan(
                            children: [
                              if (percentLabel != null)
                                TextSpan(
                                  text: '$percentLabel ',
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              TextSpan(
                                text: percentValue,
                                style: TextStyle(
                                  color: numberColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          softWrap: false,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                        ),
                    ],
                  ),
                );
                if (constraints.maxWidth < 360) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      bar,
                      Align(alignment: Alignment.centerRight, child: numbers),
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: bar),
                    const SizedBox(width: 8),
                    numbers,
                  ],
                );
              },
            ),
          // fix26.65 L0: one combined status chip.
          Builder(
            builder: (context) {
              final chips = _statusChips(locale, state);
              if (chips.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Semantics(
                  identifier: 'budget-row-chip-${r.nutrientId}-${r.scope.name}',
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      chips.join(' · '),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
              );
            },
          ),
          if (_showContribution)
            NutrientContributionList(
              nutrientId: r.nutrientId,
              scopeLabel: budgetScopeLabel(locale, r.scope),
              // Lazy, memoised per detailsKey, scope-filtered.
              measured: _measured,
              estimate: estimate,
              unknownDetails: _missingDetails,
            ),
          if (_showDetails) ...[
            _sectionHeader(
              context,
              locale,
              'sources',
              '来源明细',
              'Fuentes',
              'Sources',
              hant: '來源明細',
            ),
            if (_openSection == 'sources') ...[
              if (waterTotals != null)
                Text(
                  _panelText(
                    locale,
                    '饮水/液体量 ${(waterTotals!.liquidVolumeMl / 1000).toStringAsFixed(2)}L，'
                        '其中按含水比例计入总水 '
                        '${(waterTotals!.waterContentMl / 1000).toStringAsFixed(2)}L'
                        '（纯水100%、牛奶87%等；上方总量为计入总水量，非饮水量）',
                    'Bebida/líquido ${(waterTotals!.liquidVolumeMl / 1000).toStringAsFixed(2)} L, '
                        'del que cuenta como agua total por proporción '
                        '${(waterTotals!.waterContentMl / 1000).toStringAsFixed(2)} L'
                        ' (agua pura 100%, leche 87%, etc.; el total de arriba es el agua total contada, no el volumen bebido)',
                    'Drinking/liquid volume ${(waterTotals!.liquidVolumeMl / 1000).toStringAsFixed(2)} L, '
                        'of which counted into total water by ratio '
                        '${(waterTotals!.waterContentMl / 1000).toStringAsFixed(2)} L'
                        ' (pure water 100%, milk 87%, etc.; the total above is counted total water, not drinking volume)',
                    hant:
                        '飲水/液體量 ${(waterTotals!.liquidVolumeMl / 1000).toStringAsFixed(2)}L，'
                        '其中按含水比例計入總水 '
                        '${(waterTotals!.waterContentMl / 1000).toStringAsFixed(2)}L'
                        '（純水100%、牛奶87%等；上方總量為計入總水量，非飲水量）',
                  ),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              if (measured != null && measured.details.isNotEmpty)
                InkWell(
                  onTap: () => setState(
                    () => _showMeasuredSources = !_showMeasuredSources,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      _panelText(
                        locale,
                        '实测 ${_fmt(measured.total)}$unit'
                            '（${measured.records}条标签实测）'
                            '${_showMeasuredSources ? ' ▾收起来源' : ' ▸点按查看实测来源'}',
                        'Medido ${_fmt(measured.total)}$unit'
                            ' (${measured.records} registros medidos en etiqueta)'
                            '${_showMeasuredSources ? ' ▾ Ocultar fuentes' : ' ▸ Ver fuentes medidas'}',
                        'Measured ${_fmt(measured.total)}$unit'
                            ' (${measured.records} label-measured records)'
                            '${_showMeasuredSources ? ' ▾ Hide sources' : ' ▸ Show measured sources'}',
                        hant:
                            '實測 ${_fmt(measured.total)}$unit'
                            '（${measured.records}條標籤實測）'
                            '${_showMeasuredSources ? ' ▾收起來源' : ' ▸點按查看實測來源'}',
                      ),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              if (measured != null && _showMeasuredSources)
                Padding(
                  padding: const EdgeInsets.only(left: 8, top: 2, bottom: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final d in measured.details)
                        Text(
                          '· ${budgetFoodNameText(locale, d.foodName)} ${budgetDetailLabelText(locale, d.amountLabel)}：'
                          '${r.nutrientId == 'water' ? '${(d.value / 1000).toStringAsFixed(2)}L' : '${_fmt(d.value)}$unit'}'
                          '｜${_panelText(locale, '来源', 'Fuente', 'Source', hant: '來源')}：${budgetDetailLabelText(locale, d.sourceLabel)}｜${budgetDetailLabelText(locale, d.basisLabel)}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      Text(
                        _panelText(
                          locale,
                          '实测为标签/记录值逐条相加，明细合计=实测总量，'
                              '达标判定按实测；用户/AI标注估算只进估算明细，不混入实测。',
                          'Lo medido suma valor a valor de etiqueta/registro; el detalle suma el total medido y el juicio de cumplimiento va por lo medido; las estimaciones marcadas por usuario/IA van solo al detalle de estimación, nunca mezcladas en lo medido.',
                          'Measured sums label/record values entry by entry; details add up to the measured total and adequacy is judged on measured; user/AI-labelled estimates go to estimate details only, never mixed into measured.',
                          hant:
                              '實測為標籤/記錄值逐條相加，明細合計=實測總量，'
                              '達標判定按實測；用戶/AI標註估算只進估算明細，不混入實測。',
                        ),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              if (estimate != null)
                InkWell(
                  onTap: () => setState(
                    () => _showEstimateSources = !_showEstimateSources,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      _panelText(
                        locale,
                        (r.nutrientId == 'water'
                                ? '食物含水估算另计 ${(estimate!.total / 1000).toStringAsFixed(2)}L'
                                      '（${estimate!.records}条固体食物按含水比例估算，非实测；含估算口径见上方次行）'
                                : '估算另计 ${_fmt(estimate!.total)}$unit'
                                      '（${estimate!.records}条按具体食物/类别典型值估算，非实测；含估算口径见上方次行）') +
                            (_showEstimateSources ? ' ▾收起来源' : ' ▸点按查看估算来源'),
                        (r.nutrientId == 'water'
                                ? 'Agua de alimentos estimada aparte ${(estimate!.total / 1000).toStringAsFixed(2)} L'
                                      ' (${estimate!.records} alimentos sólidos estimados por proporción de agua, no medidos; criterio incl. estimación en la línea secundaria de arriba)'
                                : 'Estimación aparte ${_fmt(estimate!.total)}$unit'
                                      ' (${estimate!.records} registros estimados por valor típico de alimento concreto/categoría, no medidos; criterio incl. estimación en la línea secundaria de arriba)') +
                            (_showEstimateSources
                                ? ' ▾ Ocultar fuentes'
                                : ' ▸ Ver fuentes de estimación'),
                        (r.nutrientId == 'water'
                                ? 'Food-water estimate listed separately ${(estimate!.total / 1000).toStringAsFixed(2)} L'
                                      ' (${estimate!.records} solid foods estimated by water ratio, not measured; estimate-inclusive basis in the secondary line above)'
                                : 'Estimate listed separately ${_fmt(estimate!.total)}$unit'
                                      ' (${estimate!.records} records estimated by specific-food/category typical values, not measured; estimate-inclusive basis in the secondary line above)') +
                            (_showEstimateSources
                                ? ' ▾ Hide sources'
                                : ' ▸ Show estimate sources'),
                        hant:
                            (r.nutrientId == 'water'
                                ? '食物含水估算另計 ${(estimate!.total / 1000).toStringAsFixed(2)}L'
                                      '（${estimate!.records}條固體食物按含水比例估算，非實測；含估算口徑見上方次行）'
                                : '估算另計 ${_fmt(estimate!.total)}$unit'
                                      '（${estimate!.records}條按具體食物/類別典型值估算，非實測；含估算口徑見上方次行）') +
                            (_showEstimateSources ? ' ▾收起來源' : ' ▸點按查看估算來源'),
                      ),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              if (estimate != null && _showEstimateSources)
                Padding(
                  padding: const EdgeInsets.only(left: 8, top: 2, bottom: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final d in estimate!.details)
                        Text(
                          '· ${budgetFoodNameText(locale, d.foodName)} ${budgetDetailLabelText(locale, d.amountLabel)}：'
                          '${r.nutrientId == 'water' ? '${(d.value / 1000).toStringAsFixed(2)}L' : '${_fmt(d.value)}$unit'}'
                          '｜${_panelText(locale, '来源', 'Fuente', 'Source', hant: '來源')}：${budgetDetailLabelText(locale, d.sourceLabel)}'
                          '${d.matchedEntry != null ? '｜${_panelText(locale, '匹配', 'Coincidencia', 'Match', hant: '匹配')}：${budgetMatchedEntryText(locale, d.matchedEntry!)}' : ''}'
                          '｜${budgetDetailLabelText(locale, d.basisLabel)}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      Text(
                        _panelText(
                          locale,
                          '估算为典型值推算，非标签实测，不参与达标判定；'
                              '标签写了的营养素按实测计，不走估算。',
                          'La estimación se calcula con valores típicos, no es medición de etiqueta y no entra en el juicio de cumplimiento; los nutrientes declarados en etiqueta cuentan como medidos, no estimados.',
                          'Estimates are typical-value calculations, not label measurements, and never enter the adequacy verdict; nutrients printed on the label count as measured, not estimated.',
                          hant:
                              '估算為典型值推算，非標籤實測，不參與達標判定；'
                              '標籤寫了的營養素按實測計，不走估算。',
                        ),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            // fix26.66: caliber subfold always present; full
            // amount prose (bound/coverage/secondary) lives here
            // verbatim now that L0 shows only the fraction.
            ...[
              _sectionHeader(
                context,
                locale,
                'caliber',
                '口径说明',
                'Criterio',
                'Basis',
                hant: '口徑說明',
              ),
              if (_openSection == 'caliber')
                Text(
                  [
                    amountText,
                    if (r.note != null && r.note!.isNotEmpty)
                      '${_panelText(locale, '说明', 'Nota', 'Note', hant: '說明')}：${budgetEngineNoteText(locale, r.note)}',
                  ].join('\n'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
            _sectionHeader(
              context,
              locale,
              'completeness',
              '数据完整性',
              'Completitud',
              'Completeness',
              hant: '資料完整性',
            ),
            if (_openSection == 'completeness')
              Builder(
                builder: (context) {
                  final missing = _missingDetails;
                  final split = widget.missingSplit;
                  // P1-08: estimate-inclusive crossing outranks the
                  // 估算已补齐/数据不完整 labels — measured under the
                  // line but含估算 over it is 可能超过， said plainly.
                  final crossing = r.upperBudget == null || bound == null
                      ? BudgetEstimateCrossing.none
                      : budgetEstimateCrossing(
                          measuredTotal: r.dailyRuleInWeekly
                              ? (r.highestDayTotal ?? 0)
                              : (widget.weekly && !r.weeklyCumulative)
                              ? headline.measuredFraction * bound
                              : r.total,
                          combinedTotal: combinedForAlarm,
                          upper: bound,
                          comparator: r.upperComparator,
                        );
                  // Estimate-covered records are not missing: only truly
                  // uncovered records keep the 数据不完整 label.
                  final statusText = r.deferred
                      ? budgetStatusLabel(locale, r)
                      : crossing != BudgetEstimateCrossing.none
                      ? budgetEstimateCrossingText(
                              locale,
                              crossing,
                              nutrientId: r.nutrientId,
                            ) +
                            (split != null && split.unknownRecords > 0
                                ? _panelText(
                                    locale,
                                    '；另有${split.unknownRecords}项真未知',
                                    '; con ${split.unknownRecords} realmente desconocidos',
                                    '; plus ${split.unknownRecords} truly unknown',
                                    hant: '；另有${split.unknownRecords}項真未知',
                                  )
                                : split != null && split.estimatedRecords > 0
                                ? _panelText(
                                    locale,
                                    '；估算覆盖${split.estimatedRecords}项',
                                    '; ${split.estimatedRecords} cubiertos por estimación',
                                    '; ${split.estimatedRecords} estimate-covered',
                                    hant: '；估算覆蓋${split.estimatedRecords}項',
                                  )
                                : '')
                      : r.nutrientId == 'addedSugars' && r.missingRecords > 0
                      ? budgetRowStatusText(
                          locale,
                          r,
                          unknownRecords:
                              split?.unknownRecords ?? r.missingRecords,
                        )
                      : r.nutrientId == 'biotin'
                      ? _panelText(
                          locale,
                          '食物库暂无生物素估算（判定按实测，不算数据不完整）',
                          'Sin estimación de biotina en la biblioteca (juicio por lo medido, no es dato incompleto)',
                          'No biotin estimate in the food library (judged on measured, not incomplete data)',
                          hant: '食物庫暫無生物素估算（判定按實測，不算資料不完整）',
                        )
                      : r.status == BudgetStatus.incompleteData &&
                            missing.isEmpty &&
                            estimate != null &&
                            estimate!.records > 0 &&
                            (split?.unknownRecords ?? 0) == 0
                      ? _panelText(
                          locale,
                          '估算已补齐缺项（判定按实测）',
                          'La estimación cubre los huecos (juicio por lo medido)',
                          'Estimates cover the gaps (judged on measured)',
                          hant: '估算已補齊缺項（判定按實測）',
                        )
                      : budgetStatusLabel(locale, r);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: missing.isEmpty
                            ? null
                            : () =>
                                  setState(() => _showMissing = !_showMissing),
                        child: Text(
                          statusText +
                              (r.pureUpperLimit &&
                                      r.nutrientId != 'sulfite' &&
                                      bound != null
                                  ? _panelText(
                                      locale,
                                      ' · 纯上限，到线即止，不用凑足',
                                      ' · Solo límite, no hay que completarlo',
                                      ' · Upper limit only, never needs reaching',
                                      hant: ' · 純上限，到線即止，不用湊足',
                                    )
                                  : '') +
                              ((split?.estimatedRecords ?? 0) > 0
                                  ? _panelText(
                                      locale,
                                      ' · ${split!.estimatedRecords}条估算覆盖',
                                      ' · ${split.estimatedRecords} con estimación',
                                      ' · ${split.estimatedRecords} estimate-covered',
                                      hant: ' · ${split.estimatedRecords}條估算覆蓋',
                                    )
                                  : '') +
                              (missing.isNotEmpty
                                  ? _panelText(
                                          locale,
                                          ' · ${missing.length}条记录缺此项且无估算覆盖（真未知）',
                                          ' · ${missing.length} registros sin este dato',
                                          ' · ${missing.length} records missing this',
                                          hant:
                                              ' · ${missing.length}條記錄缺此項且無估算覆蓋（真未知）',
                                        ) +
                                        (_showMissing
                                            ? _panelText(
                                                locale,
                                                ' ▾收起',
                                                ' ▾ Ocultar',
                                                ' ▾ Hide',
                                                hant: ' ▾收起',
                                              )
                                            : _panelText(
                                                locale,
                                                ' ▸点按查看哪几条',
                                                ' ▸ Ver cuáles',
                                                ' ▸ See which',
                                                hant: ' ▸點按查看哪幾條',
                                              ))
                                  : ''),
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(color: numberColor),
                        ),
                      ),
                      if (_showMissing)
                        Padding(
                          padding: const EdgeInsets.only(left: 8, top: 2),
                          child: Text(
                            missing
                                .map(
                                  (m) =>
                                      budgetMissingDetailText(locale, m, name),
                                )
                                .join('\n'),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            if (info != null) ...[
              _sectionHeader(
                context,
                locale,
                'official',
                '官方说明',
                'Nota oficial',
                'Official note',
                hant: '官方說明',
              ),
              if (_openSection == 'official') ...[
                Text(
                  nutrientInfoHeadlineText(locale, r.nutrientId) ??
                      info.headline,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8, top: 2, bottom: 4),
                  child: Text(
                    nutrientInfoDetailText(locale, r.nutrientId) ??
                        info.detailText,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ],
          ],
        ],
      ),
    );
  }
}
