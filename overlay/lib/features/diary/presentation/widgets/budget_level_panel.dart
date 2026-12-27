import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:opennutritracker/core/domain/entity/calories_profile_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_gender_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_pal_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_intake_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_kcal_goal_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_tracked_day_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_user_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_water_intake_usecase.dart';
import 'package:opennutritracker/core/presentation/widgets/app_card.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_contribution_sheet.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_glass_bar.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_info.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/panel_compute_cache.dart';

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

  // 卡顿治理 (audit §6): evaluation, per-scope estimates, vitamin
  // split and water totals for the DISPLAYED window only, memoised
  // under a key covering the record set, quick-water records,
  // anchor date, window, sex/age/weight/height/activity and the
  // build tag (see panel_compute_cache.dart). _largeText is a
  // display-only switch and deliberately not in the key.
  final PanelComputeMemo<_BudgetComputed> _computeMemo = PanelComputeMemo();

  @override
  void initState() {
    super.initState();
    _loadLargeText();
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
    _future ??= _load();
  }

  @override
  void didUpdateWidget(covariant BudgetLevelPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.intakes != widget.intakes ||
        oldWidget.selectedDay != widget.selectedDay ||
        oldWidget.planKcal != widget.planKcal) {
      _future = _load();
    }
  }

  Future<_BudgetData> _load() async {
    // 卡顿治理 (audit §6): profile, week intakes and quick water
    // are independent loads — run them concurrently instead of
    // serially. Each keeps its own fallback, exactly as before.
    Future<
      ({
        double? weightKg,
        double? heightCm,
        BudgetActivityLevel? activity,
        BudgetSex sex,
        int? ageYears,
      })
    >
    loadProfile() async {
      try {
        final user = await locator<GetUserUsecase>().getUserData();
        return (
          weightKg: user.weightKG,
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
          heightCm: null,
          activity: null,
          sex: BudgetSex.male,
          ageYears: null,
        );
      }
    }

    Future<List<IntakeEntity>> loadWeekIntakes() async {
      try {
        final anchor = widget.selectedDay ?? DateTime.now();
        final getIntake = locator<GetIntakeUsecase>();
        // 7 days x 5 meals = 35 queries in parallel (was 35 serial
        // round-trips), assembled in the old serial order.
        return await fetchPanelWeek<IntakeEntity>(
          anchor: anchor,
          fetchers: [
            getIntake.getBreakfastIntakeByDay,
            getIntake.getLunchIntakeByDay,
            getIntake.getDinnerIntakeByDay,
            getIntake.getSnackIntakeByDay,
            getIntake.getSupplementIntakeByDay,
          ],
        );
      } catch (_) {
        return widget.intakes;
      }
    }

    // Quick-water entries (home chip) also count as measured
    // drinking water in the diary total, so top and diary agree
    // whichever way water was logged.
    Future<List<IntakeRecord>> loadQuickWater() async {
      try {
        final anchor = widget.selectedDay ?? DateTime.now();
        var offsetMinutes = 0;
        try {
          offsetMinutes = (await locator<GetConfigUsecase>().getConfig())
              .dayStartOffsetTotalMinutes;
        } catch (_) {}
        final getWater = locator<GetWaterIntakeUsecase>();
        // 7 day queries in parallel, assembled anchor-day-first
        // as the old serial loop produced.
        final entries = await fetchPanelWeek(
          anchor: anchor,
          fetchers: [
            (day) => getWater.getEntriesForDay(
              day,
              dayStartOffsetTotalMinutes: offsetMinutes,
            ),
          ],
        );
        return [
          for (final e in entries)
            IntakeRecord(
              date: e.dateTime,
              amounts: {'water': e.amountMl.toDouble()},
            ),
        ];
      } catch (_) {
        return const [];
      }
    }

    // A04 same source: the SELECTED day's stored plan
    // (TrackedDay.calorieGoal, what the diary header shows) wins;
    // only a day with no stored plan falls back to today's
    // recomputed goal, labelled as not-from-selected-day.
    Future<(double?, bool)> loadPlan() async {
      final override = widget.planKcal;
      if (override != null && override.isFinite && override > 0) {
        return (override, true);
      }
      final anchor = widget.selectedDay ?? DateTime.now();
      try {
        final tracked = await locator<GetTrackedDayUsecase>().getTrackedDay(
          anchor,
        );
        final goal = tracked?.calorieGoal;
        if (goal != null && goal.isFinite && goal > 0) return (goal, true);
      } catch (_) {}
      try {
        final v = await locator<GetKcalGoalUsecase>().getKcalGoal();
        return ((v.isFinite && v > 0) ? v : null, false);
      } catch (_) {
        return (null, false);
      }
    }

    final loaded = await Future.wait<Object?>([
      loadProfile(),
      loadWeekIntakes(),
      loadQuickWater(),
      loadPlan(),
    ]);
    final profile =
        loaded[0]
            as ({
              double? weightKg,
              double? heightCm,
              BudgetActivityLevel? activity,
              BudgetSex sex,
              int? ageYears,
            });
    return _BudgetData(
      weightKg: profile.weightKg,
      heightCm: profile.heightCm,
      activity: profile.activity,
      weekIntakes: loaded[1] as List<IntakeEntity>,
      sex: profile.sex,
      ageYears: profile.ageYears,
      quickWaterRecords: loaded[2] as List<IntakeRecord>,
      planKcal: (loaded[3] as (double?, bool)).$1,
      planFromSelectedDay: (loaded[3] as (double?, bool)).$2,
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
                )
              : BudgetEngine.evaluateDay(
                  definitions,
                  records,
                  anchor,
                  bodyWeightKg: data?.weightKg,
                  referenceEnergyKcal: referenceEnergyKcal,
                  referenceEnergyIsPersonal:
                      data?.planKcal != null || personalEnergy != null,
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
            final day = DateTime(d.year, d.month, d.day);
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
          return _BudgetComputed(
            personalEnergy: personalEnergy,
            results: results,
            estimatesByScope: estimatesByScope,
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
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _weekly
                                ? _panelText(
                                    locale,
                                    '滚动7天：日界限项按有效日均显示并列最高日与覆盖（未记录日不拉低均值，未知不显示0%）；甲基汞/镉按周累计核对；覆盖不足7/7时完整周判定待定。食物端与补剂端分开累计。',
                                    '7 días móviles: los límites diarios se muestran como media de días válidos con día máximo y cobertura (los días sin registro no bajan la media; lo desconocido no es 0%); metilmercurio/cadmio se acumulan por semana; con cobertura menor de 7/7 el juicio semanal queda pendiente.',
                                    'Rolling 7 days: daily-bound rows show the valid-day average with highest day and coverage (unrecorded days never dilute the average; unknown is never 0%); methylmercury/cadmium accumulate weekly; below 7/7 coverage the full-week verdict is pending.',
                                    hant:
                                        '滾動7天：日界限項按有效日均顯示並列最高日與覆蓋（未記錄日不拉低均值，未知不顯示0%）；甲基汞/鎘按週累計核對；覆蓋不足7/7時完整週判定待定。食物端與補劑端分開累計。',
                                  )
                                : _panelText(
                                    locale,
                                    '按全天累计，到上限即止；纯上限项不用凑足。',
                                    'Acumulado de todo el día, hasta el límite; los límites puros no hay que completarlos.',
                                    'Whole-day totals, up to the limit; pure upper limits never need to be reached.',
                                    hant: '按全天累計，到上限即止；純上限項不用湊足。',
                                  ),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            personalEnergyBasisLabelZh(
                              personalEnergy,
                              planKcal: data?.planKcal ?? widget.planKcal,
                              planFromSelectedDay:
                                  data?.planFromSelectedDay ?? false,
                            ),
                            style: Theme.of(context).textTheme.bodySmall,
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
                            ),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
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
                            estimate: estimatesByScope[r.scope]?[r.nutrientId],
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
                    if (split.hasAny) ...[
                      const SizedBox(height: Dimens.spacing12),
                      Text(
                        '维生素D分型与K2（单独累计）',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        '维D2 ${split.d2Ug.toStringAsFixed(1)}µg · '
                        '维D3 ${split.d3Ug.toStringAsFixed(1)}µg'
                        '${split.dUnspecifiedUg > 0 ? ' · 未分型 ${split.dUnspecifiedUg.toStringAsFixed(1)}µg' : ''}'
                        ' · EFSA等值合计 ${split.dTotalEfsaUg.toStringAsFixed(1)}µg（判定口径）',
                      ),
                      Text(
                        '效力估算 ${split.potencyEstimateUg.toStringAsFixed(1)}µg'
                        '（D2/D3等值合计）',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      // K2: amount only, no progress bar, no target —
                      // EFSA set no reference value for K2 and it is
                      // never merged into the K1 verdict.
                      Text(
                        '维生素K2 ${split.k2Ug.toStringAsFixed(1)}µg · 无官方参考值'
                        '（EFSA未设，不并入K1判定）',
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
  final VitaminSplitTotals split;
  final List<IntakeEntity> displayedIntakes;
  final double quickWaterMl;
  final BeverageWaterTotals waterTotals;
  const _BudgetComputed({
    required this.personalEnergy,
    required this.results,
    required this.estimatesByScope,
    required this.split,
    required this.displayedIntakes,
    required this.quickWaterMl,
    required this.waterTotals,
  });
}

class _BudgetData {
  final bool planFromSelectedDay;
  final double? weightKg;
  final double? heightCm;
  final BudgetActivityLevel? activity;
  final List<IntakeEntity> weekIntakes;
  final BudgetSex sex;
  final int? ageYears;
  final List<IntakeRecord> quickWaterRecords;
  final double? planKcal;
  const _BudgetData({
    required this.weightKg,
    this.heightCm,
    this.activity,
    required this.weekIntakes,
    this.sex = BudgetSex.male,
    this.ageYears,
    this.quickWaterRecords = const [],
    this.planKcal,
    this.planFromSelectedDay = false,
  });
}

class _BudgetRow extends StatefulWidget {
  final NutrientResult result;
  final bool weekly;
  final BudgetEstimate? estimate;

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
  const _BudgetRow({
    required this.result,
    this.weekly = false,
    this.estimate,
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
  bool _showInfo = false;
  bool _showDetails = false; // 计算说明默认折叠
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

  /// Combined measured+estimate percentage against the same bound the
  /// measured percentage uses (upper if present, else lower target).
  /// Display only: status judgement stays on measured values.
  String _combinedPercentText(
    Locale locale,
    NutrientResult r,
    double combined,
  ) {
    final bound = r.upperBudget ?? r.lowerBudget;
    if (bound == null || bound <= 0) return '';
    final label = budgetPercentLabel(locale, r);
    final total = budgetPanelText(
      locale,
      '合计',
      'total',
      'combined',
      hant: '合計',
    );
    return ' · $total $label ${(combined / bound * 100).toStringAsFixed(0)}%';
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
    final name = budgetNutrientName(locale, r.nutrientId);
    final rawFraction = r.isUnknown
        ? 0.0
        : (widget.weekly && !r.weeklyCumulative && r.validDays > 0)
        ? ((r.fractionOfUpperLimit ?? r.fractionOfLowerTarget) == null
              ? null
              : (r.fractionOfUpperLimit ?? r.fractionOfLowerTarget)! *
                    7 /
                    r.validDays)
        : (r.fractionOfUpperLimit ?? r.fractionOfLowerTarget);
    // No-bound items (alcohol/cholesterol) scale against a
    // labelled display reference, not full width (BUILD-13).
    final fraction =
        rawFraction ??
        noBoundReferenceFraction(
          r.nutrientId,
          r.total + (estimate?.total ?? 0),
        );
    final weeklyDaily = widget.weekly && !r.weeklyCumulative;
    final boundLabel = widget.weekly
        ? budgetWeeklyBoundLabelZh(r)
        : budgetBoundLabelZh(r);
    // Headline percentage counts measured + estimate when an estimate
    // exists; no per-row estimate label (the legend explains the
    // matte hatch), and status judgement stays on measured.
    // BUILD-17 exceptions: free sugars headline is the known floor
    // only (estimate listed separately, single caliber), and an
    // unknown total never shows 0%.
    final bound = r.upperBudget ?? r.lowerBudget;
    final estimateTotalForHeadline = r.nutrientId == 'addedSugars'
        ? 0.0
        : (estimate?.total ?? 0);
    final displayFraction = r.isUnknown || bound == null || bound <= 0
        ? null
        : weeklyDaily
        ? (r.validDays == 0
              ? null
              : ((r.total + estimateTotalForHeadline) / r.validDays) /
                    (bound / 7))
        : (r.total + estimateTotalForHeadline) / bound;
    final percentLabel = displayFraction == null
        ? null
        : budgetPercentLabel(locale, r);
    final percentValue = displayFraction == null
        ? null
        : '${(displayFraction * 100).toStringAsFixed(0)}%';
    final budgetText = boundLabel.isEmpty ? '' : ' / $boundLabel';
    // Amount and headline percent share one source (GY
    // 2026-12-26 bug: 添加糖 measured 0.0g beside a combined 79%).
    // With an estimate present the headline amount is the
    // measured+estimate combined total the percent uses, with the
    // measured/estimate split spelled out; judgement stays on
    // measured (明细说明 keeps the full breakdown).
    final estimateTotal = estimate?.total ?? 0;
    final referenceLabel = bound == null
        ? noBoundReferenceLabelZh(r.nutrientId)
        : null;
    final String amountTextBase;
    if (widget.weekly) {
      amountTextBase = '${budgetWeeklyAmountLabelZh(r)}$budgetText';
    } else if (r.nutrientId == 'energy' &&
        r.lowerBudget != null &&
        r.lowerBudget == r.upperBudget) {
      // T7 plan line (Astra): 已记 / 计划 / 还差, same plan as the
      // diary header and every percent-of-energy denominator.
      final plan = r.lowerBudget!;
      final diff = plan - r.total;
      amountTextBase =
          '已记 ${_fmt(r.total)} · 计划 ${_fmt(plan)} · '
          '${diff >= 0 ? '还差 ${_fmt(diff)}' : '超出 ${_fmt(-diff)}'} kcal';
    } else if (estimateTotal > 0 && r.nutrientId != 'addedSugars') {
      amountTextBase =
          '${budgetAmountLabelForValueZh(r.nutrientId, r.total + estimateTotal)}'
          '（实测${_fmt(r.total)}$unit+估算${_fmt(estimateTotal)}$unit）'
          '$budgetText';
    } else {
      amountTextBase = '${budgetAmountLabelZh(r)}$budgetText';
    }
    final amountText = referenceLabel == null
        ? amountTextBase
        : '$amountTextBase（$referenceLabel）';
    final state = nutrientAlarmState(
      r,
      combinedTotal: r.total + (estimate?.total ?? 0),
    );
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
          Semantics(
            identifier:
                'budget-row-contribution-${r.nutrientId}-${r.scope.name}',
            button: true,
            child: InkWell(
              onTap: () =>
                  setState(() => _showContribution = !_showContribution),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Right inset matching NutrientAmountLine, so a
                  // long name wrapping to the card edge cannot
                  // clip the › affordance (BUILD-12 batch C).
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            '$name（${budgetScopeLabel(locale, r.scope)}）'
                            '${r.deferred && !name.contains('尚未') && !name.contains('尚未評估') && !name.contains('not yet') && !name.contains('sin evaluar') ? ' · ${budgetStatusLabel(locale, r)}' : ''}',
                            softWrap: true,
                            overflow: TextOverflow.visible,
                          ),
                        ),
                        // Icon, not a text glyph: ›/▾ rendered as
                        // tofu/mismatched glyphs in the bundled
                        // font on first web load (BUILD-13).
                        Icon(
                          _showContribution
                              ? Icons.expand_more_rounded
                              : Icons.chevron_right_rounded,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                  NutrientAmountLine(
                    amountText: amountText,
                    percentLabel: percentLabel,
                    percentValue: percentValue,
                    state: state,
                  ),
                ],
              ),
            ),
          ),
          NutrientGlassBar(
            nutrientId: r.nutrientId,
            measuredFraction: fraction,
            estimateFraction: estimate == null
                ? 0
                : (r.upperBudget ?? r.lowerBudget) != null
                ? estimate!.total /
                      (r.upperBudget ?? r.lowerBudget!) *
                      ((widget.weekly && !r.weeklyCumulative && r.validDays > 0)
                          ? 7 / r.validDays
                          : 1)
                : noBoundReferenceFraction(
                        r.nutrientId,
                        r.total + estimate!.total,
                      ) -
                      noBoundReferenceFraction(r.nutrientId, r.total),
            // Measured detail loads on tap only (lazy, memoised).
            onTap: () => showNutrientContributionSheet(
              context,
              nutrientId: r.nutrientId,
              measured: _measured,
              estimate: estimate,
            ),
          ),
          if (_showContribution)
            NutrientContributionList(
              nutrientId: r.nutrientId,
              scopeLabel: budgetScopeLabel(locale, r.scope),
              // Lazy, memoised per detailsKey, scope-filtered.
              measured: _measured,
              estimate: estimate,
            ),
          InkWell(
            onTap: () => setState(() => _showDetails = !_showDetails),
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                _showDetails
                    ? _panelText(
                        locale,
                        '明细说明 ▾收起',
                        'Detalle ▾ Ocultar',
                        'Details ▾ Hide',
                        hant: '明細說明 ▾收起',
                      )
                    : _panelText(
                        locale,
                        '明细说明 ▸展开',
                        'Detalle ▸ Mostrar',
                        'Details ▸ Show',
                        hant: '明細說明 ▸展開',
                      ),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          if (_showDetails) ...[
            if (waterTotals != null)
              Text(
                '饮水/液体量 ${(waterTotals!.liquidVolumeMl / 1000).toStringAsFixed(2)}L，'
                '其中按含水比例计入总水 '
                '${(waterTotals!.waterContentMl / 1000).toStringAsFixed(2)}L'
                '（纯水100%、牛奶87%等；上方总量为计入总水量，非饮水量）',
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
                    '实测 ${_fmt(measured.total)}$unit'
                    '（${measured.records}条标签实测）'
                    '${_showMeasuredSources ? ' ▾收起来源' : ' ▸点按查看实测来源'}',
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
                        '· ${d.foodName} ${d.amountLabel}：'
                        '${r.nutrientId == 'water' ? '${(d.value / 1000).toStringAsFixed(2)}L' : '${_fmt(d.value)}$unit'}'
                        '｜来源：${d.sourceLabel}｜${d.basisLabel}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    Text(
                      '实测为标签/记录值逐条相加，明细合计=实测总量，'
                      '达标判定按实测；用户/AI标注估算只进估算明细，不混入实测。',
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
                    (r.nutrientId == 'water'
                            ? '食物含水估算另计 ${(estimate!.total / 1000).toStringAsFixed(2)}L'
                                  '（${estimate!.records}条固体食物按含水比例估算，非实测）；'
                                  '实测+估算合计 ${((r.total + estimate!.total) / 1000).toStringAsFixed(2)}L'
                                  '${_combinedPercentText(locale, r, r.total + estimate!.total)}'
                            : '估算另计 ${_fmt(estimate!.total)}$unit'
                                  '（${estimate!.records}条按具体食物/类别典型值估算，非实测）；'
                                  '实测 ${_fmt(r.total)}+估算 ${_fmt(estimate!.total)}'
                                  '=合计 ${_fmt(r.total + estimate!.total)}$unit'
                                  '${_combinedPercentText(locale, r, r.total + estimate!.total)}') +
                        (_showEstimateSources ? ' ▾收起来源' : ' ▸点按查看估算来源'),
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
                        '· ${d.foodName} ${d.amountLabel}：'
                        '${r.nutrientId == 'water' ? '${(d.value / 1000).toStringAsFixed(2)}L' : '${_fmt(d.value)}$unit'}'
                        '｜来源：${d.sourceLabel}'
                        '${d.matchedEntry != null ? '｜匹配：${d.matchedEntry}' : ''}'
                        '｜${d.basisLabel}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    Text(
                      '估算为典型值推算，非标签实测，不参与达标判定；'
                      '标签写了的营养素按实测计，不走估算。',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            if (r.note != null && r.note!.isNotEmpty)
              Text(
                '${_panelText(locale, '说明', 'Nota', 'Note', hant: '說明')}：${r.note}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            Builder(
              builder: (context) {
                final missing = _missingDetails;
                // Estimate-covered records are not missing: only truly
                // uncovered records keep the 数据不完整 label.
                final statusText = r.deferred
                    ? budgetStatusLabel(locale, r)
                    : r.nutrientId == 'addedSugars' && r.missingRecords > 0
                    ? '已知下界，另有${r.missingRecords}项未知（实际可能更高）；估算另列，不混入下界'
                    : r.nutrientId == 'biotin'
                    ? _panelText(
                        locale,
                        '食物库暂无生物素估算（判定按实测，不算数据不完整）',
                        'Sin estimación de biotina en la biblioteca (juicio por lo medido, no es dato incompleto)',
                        'No biotin estimate in the food library (judged on measured, not incomplete data)',
                        hant: '食物庫暫無生物素估算（判定按實測，不算資料不完整）',
                      )
                    : r.status == BudgetStatus.incompleteData && missing.isEmpty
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
                          : () => setState(() => _showMissing = !_showMissing),
                      child: Text(
                        statusText +
                            (r.pureUpperLimit
                                ? _panelText(
                                    locale,
                                    ' · 纯上限，到线即止，不用凑足',
                                    ' · Solo límite, no hay que completarlo',
                                    ' · Upper limit only, never needs reaching',
                                    hant: ' · 純上限，到線即止，不用湊足',
                                  )
                                : '') +
                            (missing.isNotEmpty
                                ? _panelText(
                                        locale,
                                        ' · ${missing.length}条记录缺此项',
                                        ' · ${missing.length} registros sin este dato',
                                        ' · ${missing.length} records missing this',
                                        hant: ' · ${missing.length}條記錄缺此項',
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
                                (m) => _panelText(
                                  locale,
                                  '· $m 缺$name',
                                  '· $m sin $name',
                                  '· $m missing $name',
                                  hant: '· $m 缺$name',
                                ),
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
          ],
          if (info != null)
            InkWell(
              onTap: () => setState(() => _showInfo = !_showInfo),
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '${info.headline}'
                  '${_showInfo ? _panelText(locale, ' ▾收起', ' ▾ Ocultar', ' ▾ Hide', hant: ' ▾收起') : _panelText(locale, ' ▸官方说明', ' ▸ Nota oficial', ' ▸ Official note', hant: ' ▸官方說明')}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          if (_showInfo && info != null)
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 2, bottom: 4),
              child: Text(
                info.detailText,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
