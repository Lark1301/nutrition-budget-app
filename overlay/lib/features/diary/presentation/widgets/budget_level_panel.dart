import 'package:flutter/material.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_intake_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_user_usecase.dart';
import 'package:opennutritracker/core/presentation/widgets/app_card.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/locator.dart';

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
///    the full day's reference energy (2000 kcal, labelled), never
///    against energy recorded so far; total-fat/carbohydrate ranges
///    and the saturated-fat reference cap are labelled distinctly
///    (区间 vs 参考上限，非硬上限). Energy shows kcal/kJ; sodium is
///    canonical with salt = sodium x 2.5 as display conversion only.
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
  Future<_BudgetData>? _future;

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
    try {
      weightKg = (await locator<GetUserUsecase>().getUserData()).weightKG;
    } catch (_) {
      weightKg = null;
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
    return _BudgetData(weightKg: weightKg, weekIntakes: weekIntakes);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_BudgetData>(
      future: _future,
      builder: (context, snapshot) {
        final data = snapshot.data;
        final anchor = widget.selectedDay ?? DateTime.now();
        final results = _weekly
            ? BudgetEngine.evaluateRolling7Days(
                defaultWeeklyLevelDefinitions,
                budgetRecordsFromIntakes(data?.weekIntakes ?? widget.intakes),
                anchor,
                bodyWeightKg: data?.weightKg,
              )
            : BudgetEngine.evaluateDay(
                defaultDailyLevelDefinitions,
                budgetRecordsFromIntakes(widget.intakes),
                anchor,
                bodyWeightKg: data?.weightKg,
              );
        final estimates = budgetEstimatesFromIntakes(
          _weekly ? (data?.weekIntakes ?? widget.intakes) : widget.intakes,
        );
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
                const SizedBox(height: Dimens.spacing8),
                Text(
                  _weekly
                      ? '滚动7天累计，按周预算核对；周表数值均为7天总量（日均×7）；食物端与补剂端分开累计。'
                      : '按全天累计，到上限即止；纯上限项不用凑足。能量百分比项（饱和脂肪、总脂肪、碳水、添加糖等）按全天参考2000 kcal换算，不随已记录能量缩。',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  '估算另计行按食物类型比例估算，非实测；污染物、维K1、叶酸、碘、硒等无可靠代理，不估算。水为总水2.5L（含食物水分，EFSA），首页饮水目标1.9L为总水减食物水分约20%，同一口径。',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                for (final level in results)
                  if (level.nutrients.isNotEmpty) ...[
                    const SizedBox(height: Dimens.spacing12),
                    Text(
                      '${level.definition.level}级 · ${level.definition.name}',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    for (final r in level.nutrients)
                      _BudgetRow(result: r, estimate: estimates[r.nutrientId]),
                  ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BudgetData {
  final double? weightKg;
  final List<IntakeEntity> weekIntakes;
  const _BudgetData({required this.weightKg, required this.weekIntakes});
}

class _BudgetRow extends StatelessWidget {
  final NutrientResult result;
  final BudgetEstimate? estimate;
  const _BudgetRow({required this.result, this.estimate});

  String _fmt(double v) =>
      v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final r = result;
    final unit = NutrientUnits.canonical[r.nutrientId] ?? '';
    final name = budgetNutrientNamesZh[r.nutrientId] ?? r.nutrientId;
    final fraction = r.fractionOfUpperLimit ?? r.fractionOfLowerTarget;
    final boundLabel = budgetBoundLabelZh(r);
    final percentText = fraction == null
        ? ''
        : ' · ${r.upperBudget == null
                  ? '达推荐量'
                  : r.lowerBudget != null && !r.pureUpperLimit
                  ? '占区间上限'
                  : r.upperStrength == BudgetStrength.official
                  ? '占上限'
                  : '占参考上限'}'
              '${(fraction * 100).toStringAsFixed(0)}%';
    final budgetText = boundLabel.isEmpty ? '' : ' / $boundLabel';
    final color = switch (r.status) {
      BudgetStatus.over => Theme.of(context).colorScheme.error,
      BudgetStatus.warning => Colors.orange,
      BudgetStatus.lowerIsBetter => Colors.deepOrange,
      BudgetStatus.incompleteData => Theme.of(
        context,
      ).colorScheme.onSurfaceVariant,
      _ => Theme.of(context).colorScheme.primary,
    };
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
          if (fraction != null)
            LinearProgressIndicator(
              value: fraction.clamp(0.0, 1.0),
              color: color,
            ),
          if (estimate != null)
            Text(
              '估算另计 ${_fmt(estimate!.total)}$unit'
              '（${estimate!.records}条按食物类型比例估算，非实测）',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          if (r.note != null && r.note!.isNotEmpty)
            Text(
              '说明：${r.note}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          Text(
            budgetStatusLabelZh(r) +
                (r.pureUpperLimit ? ' · 纯上限，到线即止，不用凑足' : '') +
                (r.missingRecords > 0 ? ' · ${r.missingRecords}条记录缺此项' : ''),
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
