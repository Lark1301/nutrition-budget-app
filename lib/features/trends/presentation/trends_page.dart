import 'package:auto_size_text/auto_size_text.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:opennutritracker/core/domain/entity/body_weight_unit_entity.dart';
import 'package:opennutritracker/core/domain/entity/tracked_day_entity.dart';
import 'package:opennutritracker/core/domain/entity/weight_log_entity.dart';
import 'package:opennutritracker/core/domain/usecase/add_weight_log_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_user_usecase.dart';
import 'package:opennutritracker/core/presentation/widgets/app_card.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/calc/unit_calc.dart';
import 'package:opennutritracker/core/utils/energy_display.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';
import 'package:opennutritracker/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/set_weight_dialog.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/weight_trend_chart.dart';
import 'package:opennutritracker/features/trends/presentation/bloc/trends_bloc.dart';
import 'package:opennutritracker/features/trends/presentation/bloc/trends_live_totals.dart';
import 'package:opennutritracker/features/trends/presentation/trends_calc.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';

/// Static glass gradient for a stacked-bar segment (audit item 5):
/// a light stripe left of centre over the identity colour, darker
/// at both edges — the same measured-is-glossy read as the nutrient
/// glass bar, with no BackdropFilter. Estimate segments (matte
/// hatch) live in the nutrient panel; this chart has no estimate
/// split, so nothing here is drawn matte.
LinearGradient _glassGradient(Color base) => LinearGradient(
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
  colors: [
    Color.lerp(base, Colors.black, 0.10)!,
    Color.lerp(base, Colors.white, 0.34)!,
    base,
    Color.lerp(base, Colors.black, 0.14)!,
  ],
  stops: const [0, 0.30, 0.58, 1],
);

/// fix26.71 trends unification: long caliber prose folds behind
/// an info icon (original text retained verbatim, default
/// hidden), same rule as guardline/diary rows — graphics and
/// numbers first, explanation one tap away.
class _CaliberFold extends StatefulWidget {
  final Widget child;
  const _CaliberFold({required this.child});
  @override
  State<_CaliberFold> createState() => _CaliberFoldState();
}

class _CaliberFoldState extends State<_CaliberFold> {
  bool _open = false;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          identifier: 'trends-caliber-fold',
          child: InkWell(
            onTap: () => setState(() => _open = !_open),
            child: Icon(
              _open ? Icons.info : Icons.info_outline,
              size: 18,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (_open) widget.child,
      ],
    );
  }
}

class TrendsPage extends StatefulWidget {
  const TrendsPage({super.key});

  @override
  State<TrendsPage> createState() => _TrendsPageState();
}

class _TrendsPageState extends State<TrendsPage> {
  // The bloc is a GetIt singleton, so provide it by value rather than letting
  // BlocProvider close it on dispose. Settings holds the same instance and
  // pokes it with LoadTrendsEvent when the body-weight unit changes.
  final TrendsBloc _trendsBloc = locator<TrendsBloc>();

  @override
  void initState() {
    super.initState();
    _trendsBloc.add(const LoadTrendsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TrendsBloc>.value(
      value: _trendsBloc,
      child: const _TrendsView(),
    );
  }
}

class _TrendsView extends StatelessWidget {
  const _TrendsView();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    return BlocBuilder<TrendsBloc, TrendsState>(
      builder: (context, state) {
        if (state is! TrendsLoaded) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(
            Dimens.spacing16,
            Dimens.spacing8,
            Dimens.spacing16,
            Dimens.spacing32,
          ),
          children: [
            _StreakCard(
              days: state.days,
              priorWeek: state.priorWeek,
              rangeDays: state.windowDays,
              palette: palette,
              logicalToday: state.logicalToday,
            ),
            const SizedBox(height: Dimens.spacing16),
            _RangeSelector(rangeDays: state.rangeDays),
            const SizedBox(height: Dimens.spacing16),
            _EnergyCompositionCard(
              days: state.days,
              compositionByDay: state.energyCompositionByDay,
              rangeDays: state.windowDays,
              palette: palette,
              logicalToday: state.logicalToday,
            ),
            const SizedBox(height: Dimens.spacing16),
            _MacrosTrendCard(
              days: state.days,
              rangeDays: state.windowDays,
              palette: palette,
              recordedDayKeys: state.energyCompositionByDay.keys.toSet(),
              unknownEnergyCount: state.unknownEnergyCount,
              logicalToday: state.logicalToday,
            ),
            const SizedBox(height: Dimens.spacing16),
            _WaterTrendCard(
              waterByDay: state.waterByDay,
              goalMl: state.waterGoalMl,
              goalIsCustom: state.waterGoalIsCustom,
              rangeDays: state.windowDays,
              palette: palette,
              usesImperialUnits: state.usesImperialFoodUnits,
              logicalToday: state.logicalToday,
            ),
            const SizedBox(height: Dimens.spacing16),
            _WeightCard(
              entries: state.weight,
              bodyWeightUnit: state.bodyWeightUnit,
              targetWeightKg: state.targetWeightKg,
              rangeDays: state.windowDays,
              palette: palette,
            ),
          ],
        );
      },
    );
  }
}

class _RangeSelector extends StatelessWidget {
  final int rangeDays;
  const _RangeSelector({required this.rangeDays});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        identifier: 'trends-range-selector',
        child: SegmentedButton<int>(
          showSelectedIcon: false,
          segments: [
            const ButtonSegment(value: 7, label: Text('7d')),
            const ButtonSegment(value: 30, label: Text('30d')),
            const ButtonSegment(value: 90, label: Text('90d')),
            // 0 is the "All" sentinel; the bloc resolves it to the full span.
            ButtonSegment(value: 0, label: Text(S.of(context).allItemsLabel)),
          ],
          selected: {rangeDays},
          onSelectionChanged: (s) => context.read<TrendsBloc>().add(
            LoadTrendsEvent(rangeDays: s.first),
          ),
        ),
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  final List<TrackedDayEntity> days;
  final List<TrackedDayEntity> priorWeek;
  final int rangeDays;
  final AppPalette palette;
  final DateTime? logicalToday;
  const _StreakCard({
    required this.days,
    required this.priorWeek,
    required this.rangeDays,
    required this.palette,
    this.logicalToday,
  });

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final errorColor = Theme.of(context).colorScheme.error;
    final text = Theme.of(context).textTheme;
    // fix26.41 (row22): anchor on the logical today, not the
    // calendar day, matching the diary/day-boundary bucketing.
    final now = DateTime.now();
    final today = logicalToday ?? DateTime(now.year, now.month, now.day);
    final windowStart = DateTime(
      today.year,
      today.month,
      today.day - (rangeDays - 1),
    );
    final weekEnd = today;
    final weekStart = weekEnd.subtract(const Duration(days: 6));

    bool onTrack(TrackedDayEntity d) =>
        d.getCalendarDayRatingColor(context) != errorColor;

    final onTrackDays = <DateTime>{
      for (final d in days)
        if (onTrack(d)) DateTime(d.day.year, d.day.month, d.day.day),
    };
    final stats = streakStats(onTrackDays, windowStart, today);

    // Week-over-week on-track delta (this week vs the prior week).
    // Suppress the chip when the prior week is empty — a new user with
    // no baseline would otherwise see a large green delta against 0.
    final priorOnTrack = priorWeek.where(onTrack).toList();
    final thisWeek = onTrackDays
        .where(
          (day) =>
              day.isAfter(weekStart.subtract(const Duration(days: 1))) &&
              day.isBefore(weekEnd.add(const Duration(days: 1))),
        )
        .length;
    final delta = priorOnTrack.isNotEmpty ? thisWeek - priorOnTrack.length : 0;

    return AppCard(
      padding: const EdgeInsets.all(Dimens.spacing20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(Dimens.spacing12),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.local_fire_department_rounded,
              color: accent,
              size: 28,
            ),
          ),
          const SizedBox(width: Dimens.spacing16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${stats.current}', style: text.headlineSmall),
                Text(
                  S.of(context).trendsDayStreakLabel,
                  style: text.bodyMedium?.copyWith(color: palette.textMuted),
                ),
                // Say what the number counts, so a streak beside
                // an unfinished today does not read as a
                // contradiction (Orion BUILD-17), and a 0 does
                // not read as "missed today" when there are no
                // records at all (audit residual item 8). Wording
                // only; streakStats arithmetic is untouched.
                _CaliberFold(
                  child: Text(
                    uiStreakNoteText(
                      Localizations.localeOf(context),
                      current: stats.current,
                      hasAnyRecord: days.any((d) => d.hasConsumed),
                      todayRecorded: days.any(
                        (d) =>
                            d.hasConsumed &&
                            d.day.year == today.year &&
                            d.day.month == today.month &&
                            d.day.day == today.day,
                      ),
                      todayOnTrack: onTrackDays.contains(today),
                    ),
                    style: text.bodySmall?.copyWith(color: palette.textMuted),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (delta != 0) ...[
                _WeekDeltaChip(delta: delta, palette: palette),
                const SizedBox(height: 6),
              ],
              Text(
                '${S.of(context).trendsBestStreakLabel} ${stats.longest}',
                style: text.bodySmall?.copyWith(color: palette.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Week-over-week change in on-track days, shown as a coloured arrow + number
/// (locale-neutral — no wording needed).
class _WeekDeltaChip extends StatelessWidget {
  final int delta;
  final AppPalette palette;
  const _WeekDeltaChip({required this.delta, required this.palette});

  @override
  Widget build(BuildContext context) {
    final up = delta > 0;
    // Up/down keeps its own semantics, apart from macro colours:
    // energy green up, alarm red down.
    final color = up
        ? nutrientIdentityColor('energy', palette.brightness)
        : (palette.brightness == Brightness.dark
              ? NutrientStateColors.alarmDark
              : NutrientStateColors.alarmLight);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimens.spacing12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: Dimens.borderRadiusS,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            up ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            color: color,
            size: 16,
          ),
          const SizedBox(width: 2),
          Text(
            '${delta.abs()}',
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

/// Daily energy composition as stacked bars (GY 2026-12-25;
/// fibre segment BUILD-12): protein / net carbs / fat / alcohol /
/// fibre kcal per day, converted from grams at 4/4/9/7/2 kcal/g
/// (see [dailyEnergyComposition]). Days
/// with no record are gaps — never zero-filled bars. Display only:
/// no expenditure/net figures, and streak / daily-average cards do
/// not read this data. Windows longer than 90 days show the most
/// recent 90 so bars stay legible; the note says so.
class _EnergyCompositionCard extends StatelessWidget {
  final List<TrackedDayEntity> days;
  final Map<DateTime, DailyEnergyComposition> compositionByDay;
  final int rangeDays;
  final AppPalette palette;
  final DateTime? logicalToday;
  const _EnergyCompositionCard({
    required this.days,
    required this.compositionByDay,
    required this.rangeDays,
    required this.palette,
    this.logicalToday,
  });

  // Macro colours come from MacroColors, the single definition
  // (five-colour set, GY 2026-12-26 21:52): protein #1F8FCE,
  // carbs #AA6B14, fat #F24157, alcohol #A648F1, fibre #3F8B5A,
  // same hex light/dark. Segment order is the existing stack
  // order with fibre appended last (BUILD-12). Adjacent stack
  // segments are separated by a 2px background gap (below) and
  // the legend above carries the text labels, so neighbours
  // never rely on colour alone.

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final s = S.of(context);
    // fix26.41 (row22): anchor on the logical today, not the
    // calendar day, matching the diary/day-boundary bucketing.
    final now = DateTime.now();
    final today = logicalToday ?? DateTime(now.year, now.month, now.day);
    final shownDays = rangeDays > 90 ? 90 : rangeDays;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    double conv(double kcal) => EnergyDisplay.convert(context, kcal);
    final brightness = isDark ? Brightness.dark : Brightness.light;
    final segments = <(String, Color, double Function(DailyEnergyComposition))>[
      (
        s.proteinLabel,
        MacroColors.protein(brightness),
        (c) => conv(c.proteinKcal),
      ),
      (
        uiText(
          Localizations.localeOf(context),
          zh: '净碳水',
          hant: '淨碳水',
          es: 'Carbohidratos netos',
          en: 'Net carbs',
        ),
        MacroColors.carbs(brightness),
        (c) => conv(c.carbsKcal),
      ),
      (s.fatLabel, MacroColors.fat(brightness), (c) => conv(c.fatKcal)),
      (
        s.alcoholLabel,
        MacroColors.alcohol(brightness),
        (c) => conv(c.alcoholKcal),
      ),
      (s.fiberLabel, MacroColors.fibre(brightness), (c) => conv(c.fibreKcal)),
    ];
    // Dashed average-goal reference, carried over from the old
    // calories line card (GY 2026-12-26: stacked bars replace the
    // line, goal line stays).
    final goals = [
      for (final d in this.days)
        if (d.calorieGoal > 0) conv(d.calorieGoal),
    ];
    final avgGoal = goals.isEmpty
        ? 0.0
        : goals.reduce((a, b) => a + b) / goals.length;
    final days = [
      for (int i = 0; i < shownDays; i++)
        today.subtract(Duration(days: shownDays - 1 - i)),
    ];
    double totalOf(DailyEnergyComposition c) =>
        c.proteinKcal + c.carbsKcal + c.fatKcal + c.alcoholKcal + c.fibreKcal;
    final maxTotal = days.fold<double>(0, (m, d) {
      final c = compositionByDay[d];
      if (c == null) return m;
      final t = totalOf(c);
      return t > m ? t : m;
    });
    // fix25: maxTotal is kcal, avgGoal already converted (kJ).
    final maxY =
        [conv(maxTotal), avgGoal].reduce((a, b) => a > b ? a : b) * 1.15 + 1;
    final barWidth = shownDays <= 7
        ? 20.0
        : shownDays <= 30
        ? 9.0
        : 4.0;
    return AppCard(
      padding: const EdgeInsets.all(Dimens.spacing20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.trendsCaloriesLabel, style: text.titleMedium),
          const SizedBox(height: Dimens.spacing12),
          Wrap(
            spacing: Dimens.spacing16,
            runSpacing: Dimens.spacing4,
            children: [
              for (final (label, color, _) in segments)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        gradient: _glassGradient(color),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(label, style: text.bodySmall),
                  ],
                ),
            ],
          ),
          const SizedBox(height: Dimens.spacing16),
          Semantics(
            identifier: 'trends-energy-composition',
            label: s.trendsEnergyCompositionLabel,
            child: SizedBox(
              height: 160,
              child: BarChart(
                BarChartData(
                  maxY: maxY,
                  alignment: BarChartAlignment.spaceAround,
                  extraLinesData: avgGoal <= 0
                      ? const ExtraLinesData()
                      : ExtraLinesData(
                          horizontalLines: [
                            HorizontalLine(
                              y: avgGoal,
                              color: palette.textMuted,
                              strokeWidth: 1.2,
                              dashArray: const [6, 4],
                            ),
                          ],
                        ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: maxY / 4,
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 22,
                        interval: shownDays <= 7
                            ? 1
                            : shownDays <= 30
                            ? 5
                            : 15,
                        getTitlesWidget: (value, meta) {
                          final i = value.toInt();
                          if (i < 0 || i >= days.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '${days[i].day}',
                              style: text.bodySmall?.copyWith(
                                color: palette.textMuted,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final day = days[group.x];
                        final c = compositionByDay[day];
                        final date = '${day.month}/${day.day}';
                        if (c == null) {
                          return BarTooltipItem(
                            '$date\n—',
                            text.labelMedium ?? const TextStyle(),
                          );
                        }
                        final lines = [
                          for (final (label, _, valueOf) in segments)
                            if (valueOf(c) > 0)
                              '$label ${valueOf(c).round()} ${EnergyDisplay.unitLabel(context)}',
                        ];
                        return BarTooltipItem(
                          // Total includes the alcohol segment and
                          // follows the energy unit like the lines
                          // below (BUILD-13).
                          '$date · ${conv(totalOf(c)).round()} ${EnergyDisplay.unitLabel(context)}'
                          '${lines.isEmpty ? '' : '\n${lines.join('\n')}'}',
                          text.labelMedium ?? const TextStyle(),
                        );
                      },
                    ),
                  ),
                  barGroups: [
                    for (int i = 0; i < days.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          () {
                            final c = compositionByDay[days[i]];
                            if (c == null) {
                              // No record: a gap, not a zero bar.
                              return BarChartRodData(
                                toY: 0,
                                width: barWidth,
                                color: Colors.transparent,
                              );
                            }
                            var from = 0.0;
                            final stack = <BarChartRodStackItem>[];
                            final present = [
                              for (final (_, color, valueOf) in segments)
                                if (valueOf(c) > 0) (color, valueOf(c)),
                            ];
                            // 2px gap between adjacent segments
                            // (GY 2026-12-26 five-colour set): the
                            // chart is 160dp tall with a 22dp title
                            // strip, so 2px of plot height is
                            // maxY * 2 / 138 in data units. Each
                            // segment but the top one stops that
                            // much short, leaving the card
                            // background showing through; segment
                            // order and totals are unchanged.
                            final gapUnits = maxY * 2 / 138;
                            for (var si = 0; si < present.length; si++) {
                              final (color, v) = present[si];
                              final isTop = si == present.length - 1;
                              final shrink = isTop
                                  ? 0.0
                                  : (gapUnits < v / 2 ? gapUnits : v / 2);
                              stack.add(
                                BarChartRodStackItem(
                                  from,
                                  from + v - shrink,
                                  null,
                                  gradient: _glassGradient(color),
                                ),
                              );
                              from += v;
                            }
                            return BarChartRodData(
                              toY: from,
                              width: barWidth,
                              color: Colors.transparent,
                              rodStackItems: stack,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4),
                              ),
                            );
                          }(),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: Dimens.spacing8),
          _CaliberFold(
            child: Text(
              '${rangeDays > 90 ? '${s.trendsEnergyCompositionNote} (90d)' : s.trendsEnergyCompositionNote} '
              '${uiText(Localizations.localeOf(context), zh: '纤维/酒精字段缺失时不估算，碳水不扣减；日记碳水为总碳水。', hant: '纖維/酒精欄位缺失時不估算，碳水不扣減；日記碳水為總碳水。', es: 'Sin datos de fibra/alcohol no se estima y los carbohidratos no se netean; en el diario son totales.', en: 'Missing fibre/alcohol fields are not estimated and carbs stay un-netted; diary carbs are total carbs.')}',
              style: text.bodySmall?.copyWith(color: palette.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

class _WaterTrendCard extends StatelessWidget {
  // Drinking-source water per logical day (chip numerator: quick
  // water + meal liquids at water-content ratio, food moisture
  // excluded) against the drinking goal — not the budget page's
  // total-water row (EFSA AI, food moisture included). The caption
  // under the title states both calibers (BUILD-17 residual 2).
  final Map<DateTime, int> waterByDay;
  final int goalMl;
  final bool goalIsCustom;
  final int rangeDays;
  final AppPalette palette;
  final bool usesImperialUnits;
  final DateTime? logicalToday;
  const _WaterTrendCard({
    required this.waterByDay,
    required this.goalMl,
    required this.rangeDays,
    required this.palette,
    this.goalIsCustom = false,
    this.usesImperialUnits = false,
    this.logicalToday,
  });

  // #1306: plot, label and tooltip in fl oz with imperial food units, the way
  // the calorie card follows the energy unit (#1362).
  double _toUnit(num ml) =>
      usesImperialUnits ? UnitCalc.mlToFlOz(ml.toDouble()) : ml.toDouble();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // Water identity blue; palette.protein is the macro blue
    // (five-colour set) and must not colour water.
    final color = nutrientIdentityColor('water', palette.brightness);
    // fix26.41 (row22): anchor on the logical today, not the
    // calendar day, matching the diary/day-boundary bucketing.
    final now = DateTime.now();
    final today = logicalToday ?? DateTime(now.year, now.month, now.day);
    // Daily bars, not a line (GY 2026-12-26 batch A: no line charts
    // on the trends page); a day with no water logged is a gap.
    final values = <double?>[];
    var sum = 0;
    var loggedDays = 0;
    for (int i = 0; i < rangeDays; i++) {
      final day = today.subtract(Duration(days: rangeDays - 1 - i));
      final ml = waterByDay[DateTime(day.year, day.month, day.day)] ?? 0;
      values.add(ml > 0 ? _toUnit(ml) : null);
      if (ml > 0) {
        sum += ml;
        loggedDays++;
      }
    }
    // Average over logged days only, like the macros card:
    // dividing by the whole window treated unlogged days as
    // zero-drinking days and disagreed with that denominator.
    final avgMl = loggedDays == 0 ? 0 : (sum / loggedDays).round();
    final goal = _toUnit(goalMl);
    final maxWater = values.fold<double>(0, (m, v) => (v ?? 0) > m ? v! : m);
    final maxY = [maxWater, goal].reduce((a, b) => a > b ? a : b) * 1.15 + 1;

    return AppCard(
      padding: const EdgeInsets.all(Dimens.spacing20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AutoSizeText(
                  S.of(context).trendsWaterLabel,
                  style: text.titleMedium,
                  maxLines: 1,
                  minFontSize: 12,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                usesImperialUnits
                    ? S
                          .of(context)
                          .waterChipLabelFlOz(
                            _toUnit(avgMl).round(),
                            goal.round(),
                          )
                    : S.of(context).waterChipLabel(avgMl, goalMl),
                style: text.bodySmall?.copyWith(
                  color: palette.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          _CaliberFold(
            child: Text(
              uiText(
                Localizations.localeOf(context),
                zh: '饮水口径（与日记饮水chip同源）：液体折算水量，不含食物水分；上方为有饮水记录的 $loggedDays 天日均（区间 $rangeDays 天，空日不计入），目标为${goalIsCustom ? '自设饮水目标' : 'EFSA总水AI减食物水分约20%'}。守线总水行含食物水分（EFSA AI），口径不同。',
                hant:
                    '飲水口徑（與日記飲水chip同源）：液體折算水量，不含食物水分；上方為有飲水記錄的 $loggedDays 天日均（區間 $rangeDays 天，空日不計入），目標為${goalIsCustom ? '自設飲水目標' : 'EFSA總水AI減食物水分約20%'}。守線總水行含食物水分（EFSA AI），口徑不同。',
                es: 'Agua de bebidas (igual que el chip del diario): por contenido, sin humedad de alimentos; media de $loggedDays días con registro (ventana $rangeDays, días vacíos excluidos), meta ${goalIsCustom ? 'propia' : 'IA total EFSA menos ~20% de alimentos'}. La fila de agua total incluye alimentos (EFSA).',
                en: 'Drinking caliber (same source as the diary chip): beverage water content, excl. food moisture; average over $loggedDays logged days (window $rangeDays, empty days excluded), goal ${goalIsCustom ? 'your own drinking goal' : 'EFSA total-water AI minus ~20% food moisture'}. The Limits total-water row incl. food (EFSA AI) differs.',
              ),
              style: text.bodySmall?.copyWith(color: palette.textMuted),
            ),
          ),
          const SizedBox(height: Dimens.spacing20),
          Semantics(
            label: S.of(context).trendsWaterLabel,
            child: SizedBox(
              height: 140,
              child: BarChart(
                BarChartData(
                  maxY: maxY,
                  alignment: BarChartAlignment.spaceAround,
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                          BarTooltipItem(
                            values[group.x] == null
                                ? '—'
                                : values[group.x]!.round().toString(),
                            text.labelMedium ?? const TextStyle(),
                          ),
                    ),
                  ),
                  extraLinesData: goalMl <= 0
                      ? const ExtraLinesData()
                      : ExtraLinesData(
                          horizontalLines: [
                            HorizontalLine(
                              y: goal,
                              color: palette.textMuted,
                              strokeWidth: 1.2,
                              dashArray: const [6, 4],
                            ),
                          ],
                        ),
                  barGroups: [
                    for (int i = 0; i < values.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: values[i] ?? 0,
                            width: rangeDays <= 7
                                ? 20.0
                                : rangeDays <= 30
                                ? 9.0
                                : 4.0,
                            color: values[i] == null
                                ? Colors.transparent
                                : color,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MacrosTrendCard extends StatelessWidget {
  final List<TrackedDayEntity> days;
  final AppPalette palette;
  final int rangeDays;

  /// Logical days that have at least one intake (the energy
  /// composition map's keys, same live intakes). A recorded day is
  /// "has entries", not "kcal > 0": a day logged with zero/missing
  /// energy but real macros used to drop out of both numerator and
  /// denominator while the diary showed its macros (BUILD-17
  /// residual 4). Empty when the caller seeded days without
  /// intakes (tests); then any positive tracked value counts.
  final Set<DateTime> recordedDayKeys;
  final int unknownEnergyCount;
  final DateTime? logicalToday;
  const _MacrosTrendCard({
    required this.days,
    required this.palette,
    required this.rangeDays,
    this.recordedDayKeys = const {},
    this.unknownEnergyCount = 0,
    this.logicalToday,
  });

  bool _recorded(TrackedDayEntity d) {
    if (recordedDayKeys.isNotEmpty) {
      return recordedDayKeys.contains(
        DateTime(d.day.year, d.day.month, d.day.day),
      );
    }
    return d.caloriesTracked > 0 ||
        (d.carbsTracked ?? 0) > 0 ||
        (d.fatTracked ?? 0) > 0 ||
        (d.proteinTracked ?? 0) > 0;
  }

  // Intake average over recorded days only (empty days excluded
  // from numerator and denominator, denominator shown in the UI).
  // Same source as the diary macro card: every logged entry summed
  // live, supplements included, estimate-labelled entries at their
  // recorded grams — the budget page's measured rows exclude
  // estimates, which the caption states.
  double _avgIntake(double? Function(TrackedDayEntity) pick) =>
      recordedDailyAverage([
        for (final d in days) (value: pick(d) ?? 0, recorded: _recorded(d)),
      ]).average;

  // Goal average over recorded days that actually carry a goal: a
  // recorded day with no stored goal used to enter as 0 and drag
  // the average goal below every diary day's goal. Returns the
  // denominator too so the UI can state it when it differs.
  ({double average, int denominator}) _avgGoal(
    double? Function(TrackedDayEntity) pick,
  ) => recordedDailyAverage([
    for (final d in days)
      (value: pick(d) ?? 0, recorded: _recorded(d) && (pick(d) ?? 0) > 0),
  ]);

  int get _recordedDays => days.where(_recorded).length;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context);
    final rows = [
      (
        S.of(context).carbsLabel,
        _avgIntake((d) => d.carbsTracked),
        _avgGoal((d) => d.carbsGoal),
        palette.carbs,
      ),
      (
        S.of(context).fatLabel,
        _avgIntake((d) => d.fatTracked),
        _avgGoal((d) => d.fatGoal),
        palette.fat,
      ),
      (
        S.of(context).proteinLabel,
        _avgIntake((d) => d.proteinTracked),
        _avgGoal((d) => d.proteinGoal),
        palette.protein,
      ),
    ];
    final goalDays = rows.map((r) => r.$3.denominator).toSet();
    final approxDays = days.where((d) => d.macroGoalIsApproximate).length;
    // Same-day reconciliation line: today's live totals in the
    // diary card's own truncation, so the average above can be
    // checked against the diary for the same day at a glance.
    // fix26.41 (row22): anchor on the logical today, not the
    // calendar day, matching the diary/day-boundary bucketing.
    final now = DateTime.now();
    final today = logicalToday ?? DateTime(now.year, now.month, now.day);
    TrackedDayEntity? todayRow;
    for (final d in days) {
      if (DateTime(d.day.year, d.day.month, d.day.day) == today &&
          _recorded(d)) {
        todayRow = d;
      }
    }
    String todayPart(String label, double? intake, double? goal) =>
        '$label ${(intake ?? 0).round()}/${(goal ?? 0).round()}';
    return AppCard(
      padding: const EdgeInsets.all(Dimens.spacing20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Average intake vs goal over the window — daily-average macros.
          Text(S.of(context).trendsDailyAverageLabel, style: text.titleMedium),
          _CaliberFold(
            child: Text(
              uiText(
                locale,
                zh: '按有饮食记录的 $_recordedDays 天平均（区间 $rangeDays 天，空日不计入）；与日记宏量卡同源：全部条目（含补剂）实时求和，估算标注条目按记录值计入（守线实测行不含估算）。${goalDays.length == 1 && goalDays.first != _recordedDays ? '目标按有目标记录的 ${goalDays.first} 天平均。' : ''}${approxDays > 0 ? '其中 $approxDays 天无比例快照，宏量目标按默认 60/25/15 近似，非实测比例。' : ''}',
                hant:
                    '按有飲食記錄的 $_recordedDays 天平均（區間 $rangeDays 天，空日不計入）；與日記宏量卡同源：全部條目（含補劑）即時求和，估算標註條目按記錄值計入（守線實測行不含估算）。${goalDays.length == 1 && goalDays.first != _recordedDays ? '目標按有目標記錄的 ${goalDays.first} 天平均。' : ''}${approxDays > 0 ? '其中 $approxDays 天無比例快照，宏量目標按預設 60/25/15 近似，非實測比例。' : ''}',
                es: 'Media de $_recordedDays días con registro (ventana $rangeDays, días vacíos excluidos); misma fuente que la tarjeta del diario: todas las entradas (incl. suplementos) en vivo, estimaciones por su valor registrado (las filas medidas de Límites las excluyen).${goalDays.length == 1 && goalDays.first != _recordedDays ? ' Meta promediada en ${goalDays.first} días con meta.' : ''}${approxDays > 0 ? ' $approxDays días sin instantánea: metas aproximadas 60/25/15, no el reparto real.' : ''}',
                en: 'Average over $_recordedDays recorded days (window $rangeDays, empty days excluded); same source as the diary macro card: all entries (incl. supplements) summed live, estimate-labelled entries at recorded grams (Limits measured rows exclude estimates).${goalDays.length == 1 && goalDays.first != _recordedDays ? ' Goal averaged over ${goalDays.first} days with a goal.' : ''}${approxDays > 0 ? ' $approxDays days have no split snapshot: macro goals approximated at default 60/25/15, not measured.' : ''}',
              ),
              style: text.bodySmall?.copyWith(color: palette.textMuted),
            ),
          ),
          if (unknownEnergyCount > 0)
            Text(
              uiText(
                locale,
                zh: '区间内 $unknownEnergyCount 项能量未知：能量合计为已知下界，未知不按 0 计。',
                hant: '區間內 $unknownEnergyCount 項能量未知：能量合計為已知下界，未知不按 0 計。',
                es: '$unknownEnergyCount entradas sin energía conocida: el total es una cota inferior conocida, no cero.',
                en: '$unknownEnergyCount entries with unknown energy: totals are known lower bounds, unknown is not counted as 0.',
              ),
              style: text.bodySmall?.copyWith(color: palette.textMuted),
            ),
          if (todayRow != null)
            Text(
              uiText(
                locale,
                zh: '今日（与日记同日对账，g）：${todayPart(S.of(context).carbsLabel, todayRow.carbsTracked, todayRow.carbsGoal)} · ${todayPart(S.of(context).fatLabel, todayRow.fatTracked, todayRow.fatGoal)} · ${todayPart(S.of(context).proteinLabel, todayRow.proteinTracked, todayRow.proteinGoal)}',
                hant:
                    '今日（與日記同日對賬，g）：${todayPart(S.of(context).carbsLabel, todayRow.carbsTracked, todayRow.carbsGoal)} · ${todayPart(S.of(context).fatLabel, todayRow.fatTracked, todayRow.fatGoal)} · ${todayPart(S.of(context).proteinLabel, todayRow.proteinTracked, todayRow.proteinGoal)}',
                es: 'Hoy (concilia con el diario, g): ${todayPart(S.of(context).carbsLabel, todayRow.carbsTracked, todayRow.carbsGoal)} · ${todayPart(S.of(context).fatLabel, todayRow.fatTracked, todayRow.fatGoal)} · ${todayPart(S.of(context).proteinLabel, todayRow.proteinTracked, todayRow.proteinGoal)}',
                en: 'Today (reconciles with diary, g): ${todayPart(S.of(context).carbsLabel, todayRow.carbsTracked, todayRow.carbsGoal)} · ${todayPart(S.of(context).fatLabel, todayRow.fatTracked, todayRow.fatGoal)} · ${todayPart(S.of(context).proteinLabel, todayRow.proteinTracked, todayRow.proteinGoal)}',
              ),
              style: text.bodySmall?.copyWith(color: palette.textMuted),
            ),
          const SizedBox(height: Dimens.spacing16),
          for (final (label, intake, goal, color) in rows) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: text.labelMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: Dimens.spacing8),
                Text(
                  goal.denominator == 0
                      ? '${intake.round()} / — g'
                      : '${intake.round()} / ${goal.average.round()} g'
                            ' · ${goal.average <= 0 ? 0 : (intake / goal.average * 100).round()}%',
                  style: text.bodySmall?.copyWith(
                    color: palette.textStrong,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: goal.average <= 0
                    ? 0
                    : (intake / goal.average).clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: palette.surfaceMuted,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
            const SizedBox(height: Dimens.spacing16),
          ],
        ],
      ),
    );
  }
}

class _WeightCard extends StatelessWidget {
  final List<WeightLogEntity> entries;
  final BodyWeightUnit bodyWeightUnit;
  final double? targetWeightKg;
  final int rangeDays;
  final AppPalette palette;
  const _WeightCard({
    required this.entries,
    required this.bodyWeightUnit,
    required this.targetWeightKg,
    required this.rangeDays,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final projection = weightProjection([
      for (final e in entries) (date: e.date, kg: e.weightKg),
    ], targetWeightKg);
    return AppCard(
      padding: const EdgeInsets.all(Dimens.spacing20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AutoSizeText(
                  S.of(context).weightHistoryWeightLabel,
                  style: text.titleMedium,
                  maxLines: 1,
                  minFontSize: 12,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Semantics(
                identifier: 'trends-log-weight',
                // Tight bounds: without this the node inherits the whole
                // card's box (the container gotcha) and coordinate taps miss.
                container: true,
                child: IconButton(
                  tooltip: S.of(context).weightHistoryAddEntry,
                  icon: const Icon(Icons.add_rounded),
                  onPressed: () => _logWeight(context),
                ),
              ),
            ],
          ),
          if (projection != null)
            Text(
              _projectionLabel(context, projection),
              style: text.bodySmall?.copyWith(color: palette.textMuted),
            ),
          const SizedBox(height: Dimens.spacing12),
          WeightTrendChart(
            entries: entries,
            bodyWeightUnit: bodyWeightUnit,
            targetWeightKg: targetWeightKg,
            windowDays: rangeDays,
          ),
        ],
      ),
    );
  }

  /// One-line weight outlook: the weekly rate of change (in the user's unit),
  /// plus a rough number of weeks to the target when one is set and the trend
  /// is heading toward it.
  String _projectionLabel(
    BuildContext context,
    ({double ratePerWeek, int? weeksToTarget}) projection,
  ) {
    final String rateStr;
    switch (bodyWeightUnit) {
      case BodyWeightUnit.kg:
        final rate = projection.ratePerWeek;
        final sign = rate >= 0 ? '+' : '';
        rateStr = '$sign${rate.toStringAsFixed(1)} ${S.of(context).kgLabel}';
      case BodyWeightUnit.lb:
        final rate = projection.ratePerWeek * 2.20462;
        final sign = rate >= 0 ? '+' : '';
        rateStr = '$sign${rate.toStringAsFixed(1)} ${S.of(context).lbsLabel}';
      case BodyWeightUnit.st:
        // Decimal stones for rate display.
        final rate = projection.ratePerWeek * 2.20462 / 14;
        final sign = rate >= 0 ? '+' : '';
        rateStr = '$sign${rate.toStringAsFixed(2)} ${S.of(context).stLabel}';
    }
    var label = '$rateStr${S.of(context).trendsPerWeekSuffix}';
    if (projection.weeksToTarget != null) {
      label +=
          ' · ~${projection.weeksToTarget} '
          '${S.of(context).trendsWeeksToGoalLabel}';
    }
    return label;
  }

  /// Logs a weight entry from the trends view, reusing the same dialog and
  /// persistence path as the home weight chip, then reloads the trend so the
  /// chart reflects the new point. Keeping weight editable here means it no
  /// longer lives only behind the home widget.
  Future<void> _logWeight(BuildContext context) async {
    final trendsBloc = context.read<TrendsBloc>();
    final rangeDays = trendsBloc.state is TrendsLoaded
        ? (trendsBloc.state as TrendsLoaded).rangeDays
        : 7;
    final user = await locator<GetUserUsecase>().getUserData();
    if (!context.mounted) return;
    final entered = await showDialog<({double weight, DateTime date})>(
      context: context,
      builder: (_) => SetWeightDialog(
        initialKg: user.weightKG,
        unit: bodyWeightUnit,
        allowDateSelection: true,
      ),
    );
    if (entered == null) return;
    // The dialog now always returns kg in the weight slot.
    final kg = entered.weight;
    final d = entered.date;
    await locator<AddWeightLogUsecase>().addEntry(
      WeightLogEntity(date: DateTime(d.year, d.month, d.day), weightKg: kg),
    );
    final updated = await locator<GetUserUsecase>().getUserData();
    await locator<ProfileBloc>().updateUser(updated);
    if (context.mounted) {
      trendsBloc.add(LoadTrendsEvent(rangeDays: rangeDays));
    }
  }
}
