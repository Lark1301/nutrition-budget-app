import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/core/utils/calc/sodium_dual_goal.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_glass_bar.dart';

/// Shared guardline row parts (fix26.69): the 守线 panel
/// (fix26.64-68) and the diary 今日营养素 panel render the same
/// default row — name line, blue bar with fraction + percent at
/// its right end, one short chip only for anomaly kinds, long
/// text in folds. One implementation so the two pages cannot
/// drift apart again (GY 2027-01-01: 全app统一风格).

/// fix26.68 UI recommendation package: normal rows show
/// fraction + percent only, no chip. A short chip appears only
/// for the five anomaly kinds the numbers alone cannot say:
/// unknown records, estimate present, strict bound, personal
/// target, possible over-line incl. estimate. Over / near /
/// soft-cap / lower-is-better / pure-cap / lower-bound read via
/// bar tail + number colour + percent; their wording stays in
/// the caliber/completeness/official folds.
List<String> guardlineStatusChips({
  required Locale locale,
  required NutrientResult result,
  required NutrientAlarmState state,
  BudgetEstimate? estimate,
  BudgetMissingSplit? missingSplit,
  double? personalSodiumGoalMg,
  bool weekly = false,
}) {
  final chips = <String>[];
  if (state == NutrientAlarmState.estimateOver) {
    chips.add(
      budgetPanelText(
        locale,
        '含估算可能超',
        'Puede superar c/est.',
        'May exceed incl. estimate',
        hant: '含估算可能超',
      ),
    );
  } else if (estimate != null && estimate.records > 0) {
    chips.add(
      budgetPanelText(
        locale,
        '估算另列',
        'Estimación aparte',
        'Estimate separate',
        hant: '估算另列',
      ),
    );
  }
  final unknown = missingSplit?.unknownRecords ?? 0;
  if (unknown > 0) {
    chips.add(
      budgetPanelText(
        locale,
        '未知 $unknown 项',
        'Desconocido ×$unknown',
        'Unknown ×$unknown',
        hant: '未知 $unknown 項',
      ),
    );
  }
  if (result.upperComparator == BudgetComparator.lt &&
      result.upperBudget != null) {
    chips.add(
      budgetPanelText(
        locale,
        '严格界',
        'Límite estricto',
        'Strict limit',
        hant: '嚴格界',
      ),
    );
  }
  if (personalSodiumGoalMg != null &&
      shouldShowSodiumDualLine(
        nutrientId: result.nutrientId,
        weekly: weekly,
        dataState: result.dataState,
      )) {
    chips.add(
      budgetPanelText(
        locale,
        '个人目标',
        'Objetivo personal',
        'Personal goal',
        hant: '個人目標',
      ),
    );
  }
  return chips;
}

/// The one combined anomaly chip; renders nothing on a normal
/// row (fraction + percent only).
class GuardlineStatusChip extends StatelessWidget {
  final String semanticsId;
  final List<String> chips;

  const GuardlineStatusChip({
    super.key,
    required this.semanticsId,
    required this.chips,
  });

  @override
  Widget build(BuildContext context) {
    if (chips.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Semantics(
        identifier: semanticsId,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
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
  }
}

/// Blue bar + fraction/percent at its right end in one
/// right-aligned column (fix26.66 Cronometer layout); narrow
/// widths stack the number block under the bar instead of
/// squeezing either. Numbers take the judgement colour
/// (fix26.68); unknown/no-record/not-applicable rows show the
/// status word, never an invented number.
class GuardlineBarNumbers extends StatelessWidget {
  final String semanticsId;
  final NutrientResult result;
  final BudgetHeadline headline;

  /// Localised full amount text; only its main clause is the
  /// fallback when there is no fraction and no status word.
  final String amountText;
  final NutrientAlarmState state;
  final double measuredFraction;
  final double estimateFraction;
  final VoidCallback? onBarTap;

  const GuardlineBarNumbers({
    super.key,
    required this.semanticsId,
    required this.result,
    required this.headline,
    required this.amountText,
    required this.state,
    required this.measuredFraction,
    required this.estimateFraction,
    this.onBarTap,
  });

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final numberColor = nutrientStateNumberColor(
      state,
      Theme.of(context).brightness,
    );
    final sep = amountText.indexOf('；');
    final mainAmountText = sep > 0 ? amountText.substring(0, sep) : amountText;
    final percentLabel = headline.percentLabel == null
        ? null
        : budgetPercentLabelText(locale, headline.percentLabel);
    final percentValue = headline.percentValue;
    return LayoutBuilder(
      builder: (context, constraints) {
        final bar = NutrientGlassBar(
          nutrientId: result.nutrientId,
          state: state,
          measuredFraction: measuredFraction,
          estimateFraction: estimateFraction,
          onTap: onBarTap,
        );
        final fraction = headline.fractionText;
        final statusWord = switch (result.dataState) {
          BudgetDataState.unknown => '未知',
          BudgetDataState.noRecords => '无记录',
          BudgetDataState.notApplicable => '不适用',
          _ => null,
        };
        final numbers = Semantics(
          identifier: semanticsId,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                fraction != null
                    ? budgetHeadlineText(locale, fraction)
                    : budgetHeadlineText(locale, statusWord ?? mainAmountText),
                softWrap: false,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: numberColor,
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
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              if (headline.highestDayText != null)
                Text(
                  budgetHeadlineText(locale, headline.highestDayText!),
                  softWrap: false,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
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
    );
  }
}
