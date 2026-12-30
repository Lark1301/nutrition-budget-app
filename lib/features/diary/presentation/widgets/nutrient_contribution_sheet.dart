import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/core/utils/calc/fix23_rules.dart';

/// One food's contribution to a nutrient total, for the tap-a-bar
/// ranking. [estimated] rows are labelled 估算 and never merged
/// into the measured judgement.
class NutrientContribution {
  final String foodName;
  final String amountLabel;
  final double value;
  final bool estimated;
  // R038: basis text (e.g. salt/sodium conflict originals + chosen
  // basis) must survive into the ranking; dropping it left only
  // "10g：400mg" with no indication which printed value counted.
  final String basisLabel;
  final bool lodUpperBound;
  const NutrientContribution({
    required this.foodName,
    required this.amountLabel,
    required this.value,
    required this.estimated,
    this.basisLabel = '',
    this.lodUpperBound = false,
  });
  String valueLabel(String unit) => lodUpperBound
      ? lodTotalIntervalText(0, value, unit, upperOpen: true)
      : '${value >= 100 ? value.toStringAsFixed(0) : value.toStringAsFixed(1)}$unit';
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
        basisLabel: d.basisLabel,
        lodUpperBound: d.lodUpperBound,
      ),
    for (final d in estimate?.details ?? const <BudgetEstimateDetail>[])
      NutrientContribution(
        foodName: d.foodName,
        amountLabel: d.amountLabel,
        value: d.value,
        estimated: true,
        basisLabel: d.basisLabel,
      ),
  ];
  rows.sort((a, b) => b.value.compareTo(a.value));
  return rows;
}

/// fix26.3: unknown-contribution lines name the unknown item
/// itself (food + 镉未知）, never a bare count; explicit 0 never
/// enters (split already excludes it).
List<String> unknownContributionLinesZh(
  List<String> details,
  String nutrientName,
) => [for (final d in details) budgetMissingDetailLabelZh(d, nutrientName)];

/// Bottom sheet ranking the foods behind one nutrient bar.
Future<void> showNutrientContributionSheet(
  BuildContext context, {
  required String nutrientId,
  required BudgetEstimate? measured,
  required BudgetEstimate? estimate,
  String? windowLabel,
  List<String> unknownDetails = const [],
}) {
  final locale = Localizations.localeOf(context);
  final name = budgetNutrientName(locale, nutrientId);
  final window =
      windowLabel ?? budgetPanelText(locale, '当日', 'hoy', 'today', hant: '當日');
  final unit = NutrientUnits.canonical[nutrientId] ?? '';
  final rows = nutrientContributionRanking(measured, estimate);
  final total = rows.fold(0.0, (sum, r) => sum + r.value);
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
              budgetPanelText(
                locale,
                '$name · $window食物贡献',
                '$name · contribución de $window',
                '$name · $window food contribution',
                hant: '$name · $window食物貢獻',
              ),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              budgetPanelText(
                locale,
                '按贡献量排序；标「估算」的是推算值，不进实测判定。',
                'Ordenado por contribución; lo marcado «estimado» es calculado y no entra en el juicio medido.',
                'Ranked by contribution; rows marked "estimate" are calculated and never enter the measured judgement.',
                hant: '按貢獻量排序；標「估算」的是推算值，不進實測判定。',
              ),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            if (rows.isEmpty)
              Text(
                budgetPanelText(
                  locale,
                  '暂无记录贡献此项。',
                  'Ningún registro aporta esto.',
                  'No records contribute this.',
                  hant: '暫無記錄貢獻此項。',
                ),
              )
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
                        budgetFoodNameText(locale, r.foodName),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        r.basisLabel.contains('盐/钠标签不一致')
                            ? '${budgetDetailLabelText(locale, r.amountLabel)}｜${budgetDetailLabelText(locale, r.basisLabel)}'
                            : budgetDetailLabelText(locale, r.amountLabel),
                      ),
                      trailing: Text(
                        '${r.valueLabel(unit)}$share'
                        '${r.estimated ? budgetPanelText(locale, '（估算）', ' (estimado)', ' (estimate)', hant: '（估算）') : ''}',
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
            if (unknownDetails.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                budgetPanelText(
                  locale,
                  '$name未知（未标注，不按0计；明确0不会列入）',
                  '$name desconocido (sin dato, no cuenta como 0)',
                  '$name unknown (unreported, not counted as 0)',
                  hant: '$name未知（未標註，不按0計；明確0不會列入）',
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              for (final line in unknownDetails.map(
                (d) => budgetMissingDetailText(locale, d, name),
              ))
                Text(line, style: Theme.of(context).textTheme.bodySmall),
            ],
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
  final List<String> unknownDetails;
  const NutrientContributionList({
    super.key,
    required this.nutrientId,
    required this.scopeLabel,
    required this.measured,
    required this.estimate,
    this.unknownDetails = const [],
  });

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final unit = NutrientUnits.canonical[nutrientId] ?? '';
    final rows = nutrientContributionRanking(measured, estimate);
    final total = rows.fold(0.0, (sum, r) => sum + r.value);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(color: muted);
    return Padding(
      padding: const EdgeInsets.only(left: 8, top: 2, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            budgetPanelText(
              locale,
              '食物贡献（$scopeLabel，按贡献量排序；标「估算」不进实测判定）',
              'Contribución ($scopeLabel, por cantidad; «estimado» no entra en el juicio)',
              'Food contribution ($scopeLabel, ranked; "estimate" rows never enter the judgement)',
              hant: '食物貢獻（$scopeLabel，按貢獻量排序；標「估算」不進實測判定）',
            ),
            style: style,
          ),
          if (rows.isEmpty)
            Text(
              budgetPanelText(
                locale,
                '暂无记录贡献此项。',
                'Ningún registro aporta esto.',
                'No records contribute this.',
                hant: '暫無記錄貢獻此項。',
              ),
              style: style,
            )
          else
            for (var i = 0; i < rows.length; i++)
              Text(
                '${i + 1}. ${budgetFoodNameText(locale, rows[i].foodName)} ${budgetDetailLabelText(locale, rows[i].amountLabel)}：'
                '${rows[i].valueLabel(unit)}'
                '${total > 0 ? ' · ${(rows[i].value / total * 100).toStringAsFixed(0)}%' : ''}'
                '${rows[i].estimated ? budgetPanelText(locale, '（估算）', ' (estimado)', ' (estimate)', hant: '（估算）') : ''}'
                '${rows[i].basisLabel.contains('盐/钠标签不一致') ? '｜${budgetDetailLabelText(locale, rows[i].basisLabel)}' : ''}',
                style: style,
              ),
          if (unknownDetails.isNotEmpty) ...[
            Text(
              budgetPanelText(
                locale,
                '${budgetNutrientName(locale, nutrientId)}未知（未标注，不按0计；明确0不会列入）',
                '${budgetNutrientName(locale, nutrientId)} desconocido (sin dato, no cuenta como 0)',
                '${budgetNutrientName(locale, nutrientId)} unknown (unreported, not counted as 0)',
                hant:
                    '${budgetNutrientName(locale, nutrientId)}未知（未標註，不按0計；明確0不會列入）',
              ),
              style: style,
            ),
            for (final line in unknownDetails.map(
              (d) => budgetMissingDetailText(
                locale,
                d,
                budgetNutrientName(locale, nutrientId),
              ),
            ))
              Text(line, style: style),
          ],
        ],
      ),
    );
  }
}
