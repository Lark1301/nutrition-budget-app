import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:opennutritracker/core/domain/entity/calories_profile_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_gender_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_pal_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_intake_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_user_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_water_intake_usecase.dart';
import 'package:opennutritracker/core/presentation/widgets/app_card.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_info.dart';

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
/// contribution.
class BudgetLevelPanel extends StatefulWidget {
  final List<IntakeEntity> intakes;
  final DateTime? selectedDay;

  const BudgetLevelPanel({super.key, required this.intakes, this.selectedDay});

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
        oldWidget.selectedDay != widget.selectedDay) {
      _future = _load();
    }
  }

  Future<_BudgetData> _load() async {
    double? weightKg;
    double? heightCm;
    BudgetActivityLevel? activity;
    BudgetSex sex = BudgetSex.male;
    int? ageYears;
    try {
      final user = await locator<GetUserUsecase>().getUserData();
      weightKg = user.weightKG;
      // Onboarding profile drives the definition table; nonBinary
      // falls back to the male table unless a calories profile
      // says female.
      sex =
          user.gender == UserGenderEntity.female ||
              user.caloriesProfile == CaloriesProfileEntity.estrogenTypical
          ? BudgetSex.female
          : BudgetSex.male;
      ageYears = user.age;
      // Existing profile fields, read-only: height + PAL category
      // complete the Mifflin-St Jeor TDEE inputs.
      heightCm = user.heightCM;
      activity = switch (user.pal) {
        UserPALEntity.sedentary => BudgetActivityLevel.sedentary,
        UserPALEntity.lowActive => BudgetActivityLevel.lowActive,
        UserPALEntity.active => BudgetActivityLevel.active,
        UserPALEntity.veryActive => BudgetActivityLevel.veryActive,
      };
    } catch (_) {
      weightKg = null;
      heightCm = null;
      activity = null;
      ageYears = null;
    }
    var weekIntakes = widget.intakes;
    try {
      final anchor = widget.selectedDay ?? DateTime.now();
      final getIntake = locator<GetIntakeUsecase>();
      final all = <IntakeEntity>[];
      for (var offset = 0; offset < 7; offset++) {
        final day = DateTime(
          anchor.year,
          anchor.month,
          anchor.day,
        ).subtract(Duration(days: offset));
        all
          ..addAll(await getIntake.getBreakfastIntakeByDay(day))
          ..addAll(await getIntake.getLunchIntakeByDay(day))
          ..addAll(await getIntake.getDinnerIntakeByDay(day))
          ..addAll(await getIntake.getSnackIntakeByDay(day))
          ..addAll(await getIntake.getSupplementIntakeByDay(day));
      }
      weekIntakes = all;
    } catch (_) {
      weekIntakes = widget.intakes;
    }
    // Quick-water entries (home chip) also count as measured
    // drinking water in the diary total, so top and diary agree
    // whichever way water was logged.
    var quickWaterRecords = const <IntakeRecord>[];
    try {
      final anchor = widget.selectedDay ?? DateTime.now();
      var offsetMinutes = 0;
      try {
        offsetMinutes = (await locator<GetConfigUsecase>().getConfig())
            .dayStartOffsetTotalMinutes;
      } catch (_) {}
      final getWater = locator<GetWaterIntakeUsecase>();
      final records = <IntakeRecord>[];
      for (var offset = 0; offset < 7; offset++) {
        final day = DateTime(
          anchor.year,
          anchor.month,
          anchor.day,
        ).subtract(Duration(days: offset));
        for (final e in await getWater.getEntriesForDay(
          day,
          dayStartOffsetTotalMinutes: offsetMinutes,
        )) {
          records.add(
            IntakeRecord(
              date: e.dateTime,
              amounts: {'water': e.amountMl.toDouble()},
            ),
          );
        }
      }
      quickWaterRecords = records;
    } catch (_) {}
    return _BudgetData(
      weightKg: weightKg,
      heightCm: heightCm,
      activity: activity,
      weekIntakes: weekIntakes,
      sex: sex,
      ageYears: ageYears,
      quickWaterRecords: quickWaterRecords,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_BudgetData>(
      future: _future,
      builder: (context, snapshot) {
        final data = snapshot.data;
        final anchor = widget.selectedDay ?? DateTime.now();
        // Personal TDEE from the existing profile (age/sex/weight/
        // height/PAL); null = incomplete profile -> labelled
        // 2000 kcal fallback for percent-of-energy bounds.
        final personalEnergy = estimatePersonalEnergy(
          sex: data?.sex ?? BudgetSex.male,
          ageYears: data?.ageYears,
          weightKg: data?.weightKg,
          heightCm: data?.heightCm,
          activity: data?.activity,
        );
        final referenceEnergyKcal =
            personalEnergy?.tdeeKcal ?? BudgetEngine.referenceDailyEnergyKcal;
        final definitions = budgetDefinitionsFor(
          weekly: _weekly,
          sex: data?.sex ?? BudgetSex.male,
          ageYears: data?.ageYears,
          personalTdeeKcal: personalEnergy?.tdeeKcal,
        );
        final results = _weekly
            ? BudgetEngine.evaluateRolling7Days(
                definitions,
                [
                  ...budgetRecordsFromIntakes(
                    data?.weekIntakes ?? widget.intakes,
                  ),
                  ...?data?.quickWaterRecords,
                ],
                anchor,
                bodyWeightKg: data?.weightKg,
                referenceEnergyKcal: referenceEnergyKcal,
                referenceEnergyIsPersonal: personalEnergy != null,
              )
            : BudgetEngine.evaluateDay(
                definitions,
                [
                  ...budgetRecordsFromIntakes(widget.intakes),
                  ...?data?.quickWaterRecords,
                ],
                anchor,
                bodyWeightKg: data?.weightKg,
                referenceEnergyKcal: referenceEnergyKcal,
                referenceEnergyIsPersonal: personalEnergy != null,
              );
        // Estimates are computed per row scope (feedback 34): the
        // supplement-side estimate excludes food, the food-side
        // estimate excludes supplements, same as measured detail.
        final estimateIntakes = _weekly
            ? (data?.weekIntakes ?? widget.intakes)
            : widget.intakes;
        final estimatesByScope = <SourceScope, Map<String, BudgetEstimate>>{
          for (final scope in SourceScope.values)
            scope: budgetEstimatesFromIntakes(estimateIntakes, scope: scope),
        };
        final split = vitaminSplitTotals(
          _weekly ? (data?.weekIntakes ?? widget.intakes) : widget.intakes,
        );
        // Drinking volume vs total-water contribution, for the
        // water row: meal liquids by water ratio + quick water
        // (pure water, 100% both ways), window-filtered like the
        // evaluation (day, or rolling 7 days ending on anchor).
        final anchorDay = DateTime(anchor.year, anchor.month, anchor.day);
        final windowStart = _weekly
            ? anchorDay.subtract(const Duration(days: 6))
            : anchorDay;
        bool inWindow(DateTime d) {
          final day = DateTime(d.year, d.month, d.day);
          return !day.isBefore(windowStart) && !day.isAfter(anchorDay);
        }

        final displayedIntakes =
            (_weekly ? (data?.weekIntakes ?? widget.intakes) : widget.intakes)
                .where((i) => inWindow(i.dateTime))
                .toList();
        final beverageTotals = beverageWaterTotals(displayedIntakes);
        final quickWaterMl = (data?.quickWaterRecords ?? const [])
            .where((r) => inWindow(r.date))
            .fold(0.0, (sum, r) => sum + (r.amounts['water'] ?? 0));
        final waterTotals = BeverageWaterTotals(
          beverageTotals.liquidVolumeMl + quickWaterMl,
          beverageTotals.waterContentMl + quickWaterMl,
        );
        return AppCard(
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
                          '营养预算（1到7级）',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Semantics(
                        identifier: 'budget-panel-window-toggle',
                        child: SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment(value: false, label: Text('每日')),
                            ButtonSegment(value: true, label: Text('每周')),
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
                          '大字（仅放大本面板）',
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
                      '计算说明',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _weekly
                              ? '滚动7天累计，按周预算核对；周表数值均为7天总量（日均×7）；食物端与补剂端分开累计。'
                              : '按全天累计，到上限即止；纯上限项不用凑足。',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          personalEnergyBasisLabelZh(personalEnergy),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '估算另计行（蓝紫斜纹段）含用户/AI标注估算值，以及按食物成分库具体食物典型值（387种，USDA SR Legacy）/类别比例自动估算的标签缺失项，非实测、不混入判定；点开来源可逐条核对；污染物、维K2、叶酸、碘、硒、咖啡因、酒精不估算。水行总量为总水（目标2.5L含食物水分，EFSA）：液体按含水比例计入（纯水100%、牛奶87%，未识别液体按100%），饮水/液体量在水行另行标注；首页饮水目标1.9L为总水减食物水分约20%，同一口径。颜色：一色一义——绿=达标/无上限安全，灰蓝=下限0-50%，青蓝=下限50-99%，红=酒精有量/真超上限，深橙=蛋白质超软上限，橙黄=接近上限，状态色盖过实测段（超标整柱红），估算段蓝紫斜纹。',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                  for (final level in results)
                    if (level.nutrients.isNotEmpty) ...[
                      const SizedBox(height: Dimens.spacing12),
                      Text(
                        '${level.definition.level}级 · ${level.definition.name}',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      for (final r in level.nutrients)
                        _BudgetRow(
                          result: r,
                          estimate: estimatesByScope[r.scope]?[r.nutrientId],
                          measured: budgetMeasuredDetailsFromIntakes(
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
                          missingDetails: budgetMissingDetailsFromIntakes(
                            displayedIntakes,
                            r.nutrientId,
                            r.scope,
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
                      '（D2按0.55折算，仅估算显示，不影响判定）',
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
        );
      },
    );
  }
}

class _BudgetData {
  final double? weightKg;
  final double? heightCm;
  final BudgetActivityLevel? activity;
  final List<IntakeEntity> weekIntakes;
  final BudgetSex sex;
  final int? ageYears;
  final List<IntakeRecord> quickWaterRecords;
  const _BudgetData({
    required this.weightKg,
    this.heightCm,
    this.activity,
    required this.weekIntakes,
    this.sex = BudgetSex.male,
    this.ageYears,
    this.quickWaterRecords = const [],
  });
}

class _BudgetRow extends StatefulWidget {
  final NutrientResult result;
  final BudgetEstimate? estimate;

  /// Measured per-record breakdown (feedback 32), expandable like
  /// the estimate sources; detail sum = measured total.
  final BudgetEstimate? measured;

  /// Water row only: drinking volume vs total-water contribution.
  final BeverageWaterTotals? waterTotals;

  /// Records truly missing this nutrient (estimate-covered records
  /// excluded), expandable for error screening.
  final List<String> missingDetails;
  const _BudgetRow({
    required this.result,
    this.estimate,
    this.measured,
    this.waterTotals,
    this.missingDetails = const [],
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

  NutrientResult get result => widget.result;
  BudgetEstimate? get estimate => widget.estimate;
  BudgetEstimate? get measured => widget.measured;
  BeverageWaterTotals? get waterTotals => widget.waterTotals;

  String _fmt(double v) =>
      v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  /// Combined measured+estimate percentage against the same bound the
  /// measured percentage uses (upper if present, else lower target).
  /// Display only: status judgement stays on measured values.
  String _combinedPercentText(NutrientResult r, double combined) {
    final bound = r.upperBudget ?? r.lowerBudget;
    if (bound == null || bound <= 0) return '';
    final label = r.upperBudget == null
        ? '达推荐量'
        : r.lowerBudget != null && !r.pureUpperLimit
        ? '占区间上限'
        : r.upperStrength == BudgetStrength.official
        ? '占上限'
        : '占参考上限';
    return ' · 合计$label${(combined / bound * 100).toStringAsFixed(0)}%';
  }

  @override
  Widget build(BuildContext context) {
    final r = result;
    final unit = NutrientUnits.canonical[r.nutrientId] ?? '';
    final name = budgetNutrientNamesZh[r.nutrientId] ?? r.nutrientId;
    final rawFraction = r.fractionOfUpperLimit ?? r.fractionOfLowerTarget;
    // No-bound items (alcohol/cholesterol) still get a bar.
    final fraction =
        rawFraction ?? (r.total + (estimate?.total ?? 0) > 0 ? 1.0 : 0.0);
    final boundLabel = budgetBoundLabelZh(r);
    // Headline percentage counts measured + estimate when an estimate
    // exists, labeled 含估算; status judgement stays on measured.
    final bound = r.upperBudget ?? r.lowerBudget;
    final displayFraction = (estimate != null && bound != null && bound > 0)
        ? (r.total + estimate!.total) / bound
        : rawFraction;
    final percentText = displayFraction == null
        ? ''
        : ' · ${r.upperBudget == null
                  ? '达推荐量'
                  : r.lowerBudget != null && !r.pureUpperLimit
                  ? '占区间上限'
                  : r.upperStrength == BudgetStrength.official
                  ? '占上限'
                  : '占参考上限'}'
              '${(displayFraction * 100).toStringAsFixed(0)}%'
              '${estimate != null ? '（含估算）' : ''}';
    final budgetText = boundLabel.isEmpty ? '' : ' / $boundLabel';
    final color = nutrientBarColor(
      r,
      combinedTotal: r.total + (estimate?.total ?? 0),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '$name（${budgetScopeLabelZh(r.scope)}）',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: Dimens.spacing8),
              Flexible(
                child: Text(
                  '${budgetAmountLabelZh(r)}$budgetText$percentText',
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          estimate == null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: LinearProgressIndicator(
                    value: fraction.clamp(0.0, 1.0),
                    minHeight: 8.0,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                )
              : _TwoSegmentBar(
                  measuredFraction: fraction,
                  estimateFraction:
                      estimate!.total / (r.upperBudget ?? r.lowerBudget ?? 1),
                  measuredColor: color, // status colour covers measured
                  // Blue-purple, fully distinct from the orange/amber
                  // near-limit warning colour (GY 2026-12-20).
                  estimateColor: NutrientBarColors.estimate,
                ),
          InkWell(
            onTap: () => setState(() => _showDetails = !_showDetails),
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                _showDetails ? '明细说明 ▾收起' : '明细说明 ▸展开',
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
            if (measured != null && measured!.details.isNotEmpty)
              InkWell(
                onTap: () => setState(
                  () => _showMeasuredSources = !_showMeasuredSources,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    '实测 ${_fmt(measured!.total)}$unit'
                    '（${measured!.records}条标签实测）'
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
                    for (final d in measured!.details)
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
                                  '${_combinedPercentText(r, r.total + estimate!.total)}'
                            : '估算另计 ${_fmt(estimate!.total)}$unit'
                                  '（${estimate!.records}条按具体食物/类别典型值估算，非实测）；'
                                  '实测 ${_fmt(r.total)}+估算 ${_fmt(estimate!.total)}'
                                  '=合计 ${_fmt(r.total + estimate!.total)}$unit'
                                  '${_combinedPercentText(r, r.total + estimate!.total)}') +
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
                '说明：${r.note}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            Builder(
              builder: (context) {
                final missing = widget.missingDetails;
                // Estimate-covered records are not missing: only truly
                // uncovered records keep the 数据不完整 label.
                final statusText = r.nutrientId == 'biotin'
                    ? '食物库暂无生物素估算（判定按实测，不算数据不完整）'
                    : r.status == BudgetStatus.incompleteData && missing.isEmpty
                    ? '估算已补齐缺项（判定按实测）'
                    : budgetStatusLabelZh(r);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: missing.isEmpty
                          ? null
                          : () => setState(() => _showMissing = !_showMissing),
                      child: Text(
                        statusText +
                            (r.pureUpperLimit ? ' · 纯上限，到线即止，不用凑足' : '') +
                            (missing.isNotEmpty
                                ? ' · ${missing.length}条记录缺此项'
                                      '${_showMissing ? ' ▾收起' : ' ▸点按查看哪几条'}'
                                : ''),
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: color),
                      ),
                    ),
                    if (_showMissing)
                      Padding(
                        padding: const EdgeInsets.only(left: 8, top: 2),
                        child: Text(
                          missing.map((m) => '· $m 缺$name').join('\n'),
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
          if (nutrientInfoFor(r.nutrientId) != null)
            InkWell(
              onTap: () => setState(() => _showInfo = !_showInfo),
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '${nutrientInfoFor(r.nutrientId)!.headline}'
                  '${_showInfo ? ' ▾收起' : ' ▸官方说明'}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          if (_showInfo && nutrientInfoFor(r.nutrientId) != null)
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 2, bottom: 4),
              child: Text(
                nutrientInfoFor(r.nutrientId)!.detailText,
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

/// Same-axis two-segment progress bar: measured segment in the status
/// color, estimate segment appended in blue-purple diagonal hatch
/// (never amber/orange, which means near-limit warning), so the combined length
/// reads as measured+estimate against the same bound. Fractions above
/// 1 are clamped to the track; the numeric combined % stays exact.
class _TwoSegmentBar extends StatelessWidget {
  final double measuredFraction;
  final double estimateFraction;
  final Color measuredColor;
  final Color estimateColor;
  const _TwoSegmentBar({
    required this.measuredFraction,
    required this.estimateFraction,
    required this.measuredColor,
    required this.estimateColor,
  });

  @override
  Widget build(BuildContext context) {
    final track = Theme.of(context).colorScheme.surfaceContainerHighest;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final measuredW = (measuredFraction.clamp(0.0, 1.0)) * width;
        final combinedW =
            ((measuredFraction + estimateFraction).clamp(0.0, 1.0)) * width;
        final estimateW = (combinedW - measuredW).clamp(0.0, width);
        return Semantics(
          label:
              '实测${(measuredFraction * 100).toStringAsFixed(0)}%，'
              '估算另加${(estimateFraction * 100).toStringAsFixed(0)}%，'
              '合计${((measuredFraction + estimateFraction) * 100).toStringAsFixed(0)}%',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8.0),
            child: Container(
              height: 8,
              color: track,
              child: Row(
                children: [
                  Container(width: measuredW, color: measuredColor),
                  SizedBox(
                    width: estimateW,
                    child: CustomPaint(
                      painter: _EstimateHatchPainter(estimateColor),
                      size: Size(estimateW, 8),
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
}

/// Diagonal hatch for the estimate segment: blue-purple stripes on a
/// lighter blue-purple ground, so estimate reads as "different kind
/// of number" at a glance and can never be confused with the
/// orange/amber near-limit warning segment.
class _EstimateHatchPainter extends CustomPainter {
  final Color color;
  const _EstimateHatchPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = color.withValues(alpha: 0.35),
    );
    final stripe = Paint()
      ..color = color
      ..strokeWidth = 2;
    for (var x = -size.height; x < size.width; x += 6) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        stripe,
      );
    }
  }

  @override
  bool shouldRepaint(_EstimateHatchPainter old) => old.color != color;
}
