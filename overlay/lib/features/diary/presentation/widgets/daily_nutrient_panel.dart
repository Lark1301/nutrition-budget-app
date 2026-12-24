import 'package:flutter/material.dart';
import 'package:opennutritracker/core/domain/entity/calories_profile_entity.dart';
import 'package:opennutritracker/core/domain/entity/config_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/tracked_day_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_gender_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_intake_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_user_usecase.dart';
import 'package:opennutritracker/core/presentation/widgets/app_card.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/dri_reference.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_info.dart';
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
  // Published DRIs / FDA Daily Values used when the user hasn't set their
  // own target in Settings → Nutrient goals. Iron and magnesium default
  // to a gender-aware value; the rest are gender-neutral.
  static const double defaultFibreRefG = 30.0;
  static const double defaultSaturatedFatRefG = 20.0;
  static const double defaultSugarRefG = 50.0;
  static const double defaultSodiumRefMg = 2300.0;
  static const double defaultCalciumRefMg = 1000.0;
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
  bool isAlarm(NutrientResult r) =>
      nutrientBarColor(
        r,
        combinedTotal: r.total + (estimates[r.nutrientId]?.total ?? 0),
      ) ==
      NutrientBarColors.alarm;
  return [
    for (final r in results)
      if (isAlarm(r) ||
          userOn.contains(r.nutrientId) ||
          (dailyPanelDefaultVisibleIds.contains(r.nutrientId) &&
              !userOff.contains(r.nutrientId)))
        r,
  ];
}

/// EFSA summary panel (GY 2026-12-22): same position/style as the
/// upstream IOM panel, but references are EFSA PRI/AI from the
/// budget definitions, coverage is the full daily (30) + weekly
/// (16, contaminants excluded) nutrient set, food+supplement are
/// combined, and measured+estimate are combined with the estimate
/// segment hatched blue-purple. One colour, one meaning (see
/// NutrientBarColors). The 1-7 level panel below keeps the graded
/// scope-split verdicts; this panel answers "达标没有" at a glance.
class _DailyNutrientPanelState extends State<DailyNutrientPanel> {
  // GY 2026-12-24: no whole-panel collapse. Six defaults + alarm
  // rows show; the rest sit behind one 显示更多 layer. Day/week
  // switching keeps the expanded state (same State object).
  bool _showMore = false;
  bool _weekly = false;
  Future<_PanelData>? _panelDataFuture;
  final Set<String> _showInfo = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _panelDataFuture ??= _loadPanelData();
  }

  @override
  void didUpdateWidget(covariant DailyNutrientPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.intakes != widget.intakes ||
        oldWidget.selectedDay != widget.selectedDay) {
      _panelDataFuture = _loadPanelData();
    }
  }

  Future<_PanelData> _loadPanelData() async {
    UserEntity? user;
    try {
      user = await locator<GetUserUsecase>().getUserData();
    } catch (_) {
      user = null;
    }
    List<IntakeEntity> weekIntakes = widget.intakes;
    try {
      final anchor = widget.selectedDay ?? DateTime.now();
      weekIntakes = await _fetchLastSevenDaysIntakes(anchor);
    } catch (_) {
      weekIntakes = widget.intakes;
    }
    var visibility = const <String, bool>{};
    try {
      visibility = (await locator<GetConfigUsecase>().getConfig())
          .nutrientPanelVisibility;
    } catch (_) {
      visibility = const {};
    }
    return _PanelData(
      user: user,
      visibility: visibility,
      weekIntakes: weekIntakes,
    );
  }

  Future<List<IntakeEntity>> _fetchLastSevenDaysIntakes(DateTime anchor) async {
    final getIntakeUsecase = locator<GetIntakeUsecase>();
    final all = <IntakeEntity>[];
    for (int dayOffset = 0; dayOffset < 7; dayOffset++) {
      final day = DateTime(
        anchor.year,
        anchor.month,
        anchor.day,
      ).subtract(Duration(days: dayOffset));
      all
        ..addAll(await getIntakeUsecase.getBreakfastIntakeByDay(day))
        ..addAll(await getIntakeUsecase.getLunchIntakeByDay(day))
        ..addAll(await getIntakeUsecase.getDinnerIntakeByDay(day))
        ..addAll(await getIntakeUsecase.getSnackIntakeByDay(day))
        ..addAll(await getIntakeUsecase.getSupplementIntakeByDay(day));
    }
    return all;
  }

  /// Dedupe definitions by nutrientId (all-source scope for the
  /// summary), preferring entries that carry a lower bound.
  List<NutrientBudget> _summaryBudgets(List<LevelDefinition> defs) {
    final byId = <String, NutrientBudget>{};
    for (final level in defs) {
      for (final nb in level.nutrients) {
        final existing = byId[nb.nutrientId];
        if (existing == null || (existing.lower == null && nb.lower != null)) {
          byId[nb.nutrientId] = NutrientBudget(
            nutrientId: nb.nutrientId,
            lower: nb.lower,
            upper: nb.upper,
            scope: SourceScope.allSources,
            pureUpperLimit: nb.pureUpperLimit,
            upperLimitKind: nb.upperLimitKind,
            referencePoint: nb.referencePoint,
            kcalPerGram: nb.kcalPerGram,
            note: nb.note,
          );
        }
      }
    }
    return byId.values.toList();
  }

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
        final dailyDefs = budgetDefinitionsFor(
          weekly: false,
          sex: sex,
          ageYears: user?.age,
        );
        final weeklyDefs = budgetDefinitionsFor(
          weekly: true,
          sex: sex,
          ageYears: user?.age,
        );
        const contaminants = {
          'methylmercury',
          'cadmium',
          'inorganicArsenic',
          'lead',
          'acrylamide',
          'polycyclicAromaticHydrocarbons',
          'nitrite',
          'sulfite',
        };
        final dailyBudgets = _summaryBudgets(dailyDefs);
        // Week view shows the full weekly summary (same six
        // defaults, weekly bounds, rolling 7 days), not only the
        // weekly-only nutrients.
        final weeklyBudgets = _summaryBudgets(
          weeklyDefs,
        ).where((b) => !contaminants.contains(b.nutrientId)).toList();
        List<NutrientResult> evaluate(
          List<NutrientBudget> budgets,
          List<IntakeEntity> intakes,
          bool weekly,
        ) {
          final defs = [
            LevelDefinition(
              level: 1,
              window: weekly ? BudgetWindow.weekly : BudgetWindow.daily,
              name: 'summary',
              nutrients: budgets,
            ),
          ];
          final records = budgetRecordsFromIntakes(intakes);
          final results = weekly
              ? BudgetEngine.evaluateRolling7Days(
                  defs,
                  records,
                  anchor,
                  bodyWeightKg: user?.weightKG,
                )
              : BudgetEngine.evaluateDay(
                  defs,
                  records,
                  anchor,
                  bodyWeightKg: user?.weightKG,
                );
          return results.first.nutrients;
        }

        final dailyResults = evaluate(dailyBudgets, widget.intakes, false);
        final weeklyResults = evaluate(
          weeklyBudgets,
          data?.weekIntakes ?? widget.intakes,
          true,
        );
        final dailyEstimates = budgetEstimatesFromIntakes(widget.intakes);
        final weeklyEstimates = budgetEstimatesFromIntakes(
          data?.weekIntakes ?? widget.intakes,
        );
        final results = _weekly ? weeklyResults : dailyResults;
        final estimates = _weekly ? weeklyEstimates : dailyEstimates;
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
        return AppCard(
          child: Padding(
            padding: const EdgeInsets.all(Dimens.spacing16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _weekly ? '每周营养素（滚动7天，EFSA）' : '今日营养素（EFSA）',
                        style: Theme.of(context).textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Semantics(
                      identifier: 'daily-nutrient-panel-range',
                      child: SegmentedButton<bool>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(value: false, label: Text('日')),
                          ButtonSegment(value: true, label: Text('周')),
                        ],
                        selected: {_weekly},
                        onSelectionChanged: (sel) =>
                            setState(() => _weekly = sel.first),
                      ),
                    ),
                  ],
                ),
                Text(
                  '参考量EFSA PRI/AI；食物+补剂合计，实测+估算合计'
                  '（估算蓝紫斜纹段）；分级判定见下方1到7级预算。',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                for (final r in visible)
                  _row(context, r, estimates[r.nutrientId]),
                if (_showMore)
                  for (final r in hidden)
                    _row(context, r, estimates[r.nutrientId]),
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
                        _showMore ? '收起' : '显示更多（另有${hidden.length}项）',
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _row(BuildContext context, NutrientResult r, BudgetEstimate? est) {
    final name = budgetNutrientNamesZh[r.nutrientId] ?? r.nutrientId;
    final unit = NutrientUnits.canonical[r.nutrientId] ?? '';
    final combined = r.total + (est?.total ?? 0);
    final bound = r.upperBudget ?? r.lowerBudget;
    // No-bound items (alcohol/cholesterol) still get a bar: full
    // status-colour bar when present, empty green track when zero.
    final fraction = bound == null || bound == 0
        ? (combined > 0 ? 1.0 : 0.0)
        : combined / bound;
    final measuredFraction = bound == null || bound == 0
        ? (r.total > 0 ? 1.0 : 0.0)
        : r.total / bound;
    final color = nutrientBarColor(r, combinedTotal: combined);
    String fmt(double v) =>
        v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
    final info = nutrientInfoFor(r.nutrientId);
    final showInfo = _showInfo.contains(r.nutrientId);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              Flexible(
                child: Text(
                  '${fmt(combined)}$unit'
                  '${bound != null ? ' / ${fmt(bound)}$unit' : ''}'
                  '${bound != null ? ' · ${(fraction * 100).toStringAsFixed(0)}%' : ''}'
                  '${est != null ? '（含估算）' : ''}',
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          est == null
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
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final measuredW = measuredFraction.clamp(0.0, 1.0) * width;
                    final combinedW = fraction.clamp(0.0, 1.0) * width;
                    final estimateW = (combinedW - measuredW).clamp(0.0, width);
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(8.0),
                      child: Container(
                        height: 8,
                        color: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest,
                        child: Row(
                          children: [
                            Container(
                              width: measuredW,
                              // Status colour covers the measured
                              // segment (sodium over = red bar);
                              // estimate keeps its hatch.
                              color: color,
                            ),
                            SizedBox(
                              width: estimateW,
                              child: CustomPaint(
                                painter: _HatchPainter(
                                  NutrientBarColors.estimate,
                                ),
                                size: Size(estimateW, 8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
          if (info != null)
            InkWell(
              onTap: () => setState(() {
                showInfo
                    ? _showInfo.remove(r.nutrientId)
                    : _showInfo.add(r.nutrientId);
              }),
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '${info.headline}${showInfo ? ' ▾收起' : ' ▸官方说明'}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          if (showInfo && info != null)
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

class _HatchPainter extends CustomPainter {
  final Color color;
  const _HatchPainter(this.color);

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
  bool shouldRepaint(_HatchPainter old) => old.color != color;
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
      sodiumMg: sum((n) => n.sodium100),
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

class _PanelData {
  final UserEntity? user;
  final Map<String, bool> visibility;
  final List<IntakeEntity> weekIntakes;

  _PanelData({
    required this.user,
    required this.visibility,
    required this.weekIntakes,
  });
}
