import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';

/// One food's contribution to a nutrient total, for the tap-a-bar
/// ranking. [estimated] rows are labelled 估算 and never merged
/// into the measured judgement.
class NutrientContribution {
  final String foodName;
  final String amountLabel;
  final double value;
  final bool estimated;
  const NutrientContribution({
    required this.foodName,
    required this.amountLabel,
    required this.value,
    required this.estimated,
  });
}

/// Merge measured + estimate per-food details into one ranking,
/// largest first. Pure function for tests.
List<NutrientContribution> nutrientContributionRanking(
  BudgetEstimate? measured,
  BudgetEstimate? estimate,
) {
  final rows = <NutrientContribution>[
    for (final d in measured?.details ?? const <BudgetEstimateDetail>[])
      NutrientContribution(
        foodName: d.foodName,
        amountLabel: d.amountLabel,
        value: d.value,
        estimated: false,
      ),
    for (final d in estimate?.details ?? const <BudgetEstimateDetail>[])
      NutrientContribution(
        foodName: d.foodName,
        amountLabel: d.amountLabel,
        value: d.value,
        estimated: true,
      ),
  ];
  rows.sort((a, b) => b.value.compareTo(a.value));
  return rows;
}

/// Bottom sheet ranking the foods behind one nutrient bar.
Future<void> showNutrientContributionSheet(
  BuildContext context, {
  required String nutrientId,
  required BudgetEstimate? measured,
  required BudgetEstimate? estimate,
  String windowLabel = '当日',
}) {
  final name = budgetNutrientNamesZh[nutrientId] ?? nutrientId;
  final unit = NutrientUnits.canonical[nutrientId] ?? '';
  final rows = nutrientContributionRanking(measured, estimate);
  final total = rows.fold(0.0, (sum, r) => sum + r.value);
  String fmt(double v) =>
      v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$name · $windowLabel食物贡献',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              '按贡献量排序；标「估算」的是推算值，不进实测判定。',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            if (rows.isEmpty)
              const Text('暂无记录贡献此项。')
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: rows.length,
                  itemBuilder: (context, i) {
                    final r = rows[i];
                    final share = total > 0
                        ? ' · ${(r.value / total * 100).toStringAsFixed(0)}%'
                        : '';
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Text('${i + 1}'),
                      title: Text(
                        r.foodName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(r.amountLabel),
                      trailing: Text(
                        '${fmt(r.value)}$unit$share'
                        '${r.estimated ? '（估算）' : ''}',
                        style: r.estimated
                            ? TextStyle(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              )
                            : null,
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Inline contribution ranking shown under a nutrient row when its
/// source label (食物端/补剂端/各来源合计） is tapped (GY
/// 2026-12-26 contribution entry): same ranking and estimate
/// labelling as the bottom sheet, expanded in place so the same
/// tap area collapses it again. [scopeLabel] states the scope the
/// rows were accumulated under; callers pass scope-filtered
/// measured/estimate details, so a food-side row never lists
/// supplements (and vice versa).
class NutrientContributionList extends StatelessWidget {
  final String nutrientId;
  final String scopeLabel;
  final BudgetEstimate? measured;
  final BudgetEstimate? estimate;
  const NutrientContributionList({
    super.key,
    required this.nutrientId,
    required this.scopeLabel,
    required this.measured,
    required this.estimate,
  });

  @override
  Widget build(BuildContext context) {
    final unit = NutrientUnits.canonical[nutrientId] ?? '';
    final rows = nutrientContributionRanking(measured, estimate);
    final total = rows.fold(0.0, (sum, r) => sum + r.value);
    String fmt(double v) =>
        v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(color: muted);
    return Padding(
      padding: const EdgeInsets.only(left: 8, top: 2, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('食物贡献（$scopeLabel，按贡献量排序；标「估算」不进实测判定）', style: style),
          if (rows.isEmpty)
            Text('暂无记录贡献此项。', style: style)
          else
            for (var i = 0; i < rows.length; i++)
              Text(
                '${i + 1}. ${rows[i].foodName} ${rows[i].amountLabel}：'
                '${fmt(rows[i].value)}$unit'
                '${total > 0 ? ' · ${(rows[i].value / total * 100).toStringAsFixed(0)}%' : ''}'
                '${rows[i].estimated ? '（估算）' : ''}',
                style: style,
              ),
        ],
      ),
    );
  }
}
