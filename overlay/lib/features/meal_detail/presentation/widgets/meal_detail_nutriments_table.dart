import 'package:flutter/material.dart';
import 'package:opennutritracker/core/presentation/widgets/app_card.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/core/utils/energy_display.dart';
import 'package:opennutritracker/core/utils/extensions.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/util/per_dose.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/generated/l10n.dart';

/// Shown in place of a nutrient value the food doesn't carry, so a missing
/// value never reads as a real 0 (#1474).
const missingNutrientPlaceholder = '—';

class MealDetailNutrimentsTable extends StatelessWidget {
  final MealEntity product;
  final bool usesImperialUnits;
  final double? servingQuantity;
  final String? servingUnit;
  final bool showMicronutrients;

  /// Supplement detail (BUILD-15): the micronutrient section is
  /// always present and expanded, listing every catalog mineral /
  /// vitamin row — filled values shown, unknown left blank (—),
  /// never zero — plus any other filled `extraNutrients100` entry
  /// so nothing the user filled in is hidden. The Settings
  /// micronutrient switch does not gate a supplement's own label.
  final bool isSupplement;

  /// Selected day's plan kcal (same source as the diary header /
  /// 守线 denominators) for the added-sugars reference denominator:
  /// free sugars <10% of plan energy / 4 kcal/g. Null = labelled
  /// 2000 kcal fallback, never silently presented as the plan.
  final double? planKcal;

  const MealDetailNutrimentsTable({
    super.key,
    required this.product,
    required this.usesImperialUnits,
    this.servingQuantity,
    this.servingUnit,
    this.showMicronutrients = false,
    this.isSupplement = false,
    this.planKcal,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    final textStyleNormal =
        Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: palette.textStrong) ??
        const TextStyle();
    final textStyleBold =
        Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: palette.textMuted,
        ) ??
        const TextStyle();

    // Per-dose supplement (fix15): stored values are per-dose
    // amounts x100 in the per-100 fields (1 entry unit = 1
    // tablet), so the table must read 每粒 and show the per-dose
    // amount — the old per-100g header displayed a 1.25 g/tablet
    // salt value as 盐 125g. Applies to every nutrient row
    // (energy, macros, salt/sodium, all micros/extras), which
    // all funnel through _adjustValueForServing.
    final doseUnit = perDoseUnitOf(product);
    final headerText = doseUnit != null
        ? _perDoseHeaderLabel(context, doseUnit)
        : usesImperialUnits && servingQuantity != null
        ? "${S.of(context).perServingLabel} (${servingQuantity!.roundToPrecision(1)}${servingUnit ?? 'g/ml'})"
        : S.of(context).per100gmlLabel;

    final n = product.nutriments;
    final hasMicroData = n.hasMicronutrientData;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.of(context).nutritionInfoLabel,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: Dimens.spacing16),
        AppCard(
          color: palette.surfaceMuted,
          padding: const EdgeInsets.symmetric(
            horizontal: Dimens.spacing16,
            vertical: Dimens.spacing8,
          ),
          child: Table(
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            border: TableBorder(
              horizontalInside: BorderSide(
                color: palette.border,
                width: Dimens.hairline,
              ),
            ),
            children: <TableRow>[
              _getNutrimentsTableRow("", headerText, textStyleBold),
              _getNutrimentsTableRow(
                S.of(context).energyLabel,
                n.energyKcal100 == null
                    ? missingNutrientPlaceholder
                    : EnergyDisplay.formatBothKcalKj(
                            _adjustValueForServing(n.energyKcal100!.toDouble()),
                          ) +
                          (n.isEstimated('energy')
                              ? ' (${_estimateLabel(context)})'
                              : ''),
                textStyleNormal,
              ),
              _getNutrimentsTableRow(
                S.of(context).fatLabel,
                _formatEstimated(context, 'fat', n.fat100, 'g'),
                textStyleNormal,
              ),
              _getNutrimentsTableRow(
                '   ${S.of(context).saturatedFatLabel}',
                _formatEstimated(
                  context,
                  'saturatedFat',
                  n.saturatedFat100,
                  'g',
                ),
                textStyleNormal,
              ),
              _getNutrimentsTableRow(
                S.of(context).carbohydrateLabel,
                _formatEstimated(
                  context,
                  'carbohydrates',
                  n.carbohydrates100,
                  'g',
                ),
                textStyleNormal,
              ),
              _getNutrimentsTableRow(
                '    ${S.of(context).sugarLabel}',
                _formatEstimated(context, 'sugars', n.sugars100, 'g'),
                textStyleNormal,
              ),
              // Added sugars (BUILD-13): extra slot, shown as its own
              // row under total sugars; absent stays — (never total
              // sugars dressed as added).
              _getNutrimentsTableRow(
                '      ${_addedSugarsLabel(context)}',
                '${_formatEstimated(context, 'addedSugars', n.extraNutrients100?['addedSugars'], 'g')}'
                    ' / ${_addedSugarsDenominatorLabel(context)}',
                textStyleNormal,
              ),
              if (n.extraNutrients100?['alcohol'] != null)
                _getNutrimentsTableRow(
                  _alcoholLabel(context),
                  _formatEstimated(
                    context,
                    'alcohol',
                    n.extraNutrients100!['alcohol'],
                    'g',
                  ),
                  textStyleNormal,
                ),
              _getNutrimentsTableRow(
                S.of(context).fiberLabel,
                _formatEstimated(context, 'fibre', n.fiber100, 'g'),
                textStyleNormal,
              ),
              _getNutrimentsTableRow(
                S.of(context).proteinLabel,
                _formatEstimated(context, 'protein', n.proteins100, 'g'),
                textStyleNormal,
              ),
            ],
          ),
        ),
        // The Settings switch decides whether the section exists at all
        // (#1361); the data only decides whether it opens expanded.
        // A supplement always shows it, expanded (BUILD-15).
        if (showMicronutrients || isSupplement) ...[
          const SizedBox(height: Dimens.spacing8),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(
                S.of(context).micronutrientsLabel,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              initiallyExpanded: isSupplement || hasMicroData,
              children: [
                AppCard(
                  color: palette.surfaceMuted,
                  padding: const EdgeInsets.symmetric(
                    horizontal: Dimens.spacing16,
                    vertical: Dimens.spacing8,
                  ),
                  child: Table(
                    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                    border: TableBorder(
                      horizontalInside: BorderSide(
                        color: palette.border,
                        width: Dimens.hairline,
                      ),
                    ),
                    children: isSupplement
                        ? _supplementMicroRows(context, textStyleNormal)
                        : [
                            // Extended lipid profile
                            _microRow(
                              context,
                              'monounsaturatedFat',
                              '   ${S.of(context).monounsaturatedFatLabel}',
                              n.monounsaturatedFat100,
                              'g',
                              textStyleNormal,
                            ),
                            _microRow(
                              context,
                              'polyunsaturatedFat',
                              '   ${S.of(context).polyunsaturatedFatLabel}',
                              n.polyunsaturatedFat100,
                              'g',
                              textStyleNormal,
                            ),
                            _microRow(
                              context,
                              'transFat',
                              '   ${S.of(context).transFatLabel}',
                              n.transFat100,
                              'g',
                              textStyleNormal,
                            ),
                            _microRow(
                              context,
                              'cholesterol',
                              S.of(context).cholesterolLabel,
                              n.cholesterol100,
                              'mg',
                              textStyleNormal,
                            ),
                            // Minerals
                            _microRow(
                              context,
                              'sodium',
                              S.of(context).sodiumLabel,
                              n.sodium100,
                              'mg',
                              textStyleNormal,
                            ),
                            _microRow(
                              context,
                              'potassium',
                              S.of(context).potassiumLabel,
                              n.potassium100,
                              'mg',
                              textStyleNormal,
                            ),
                            _microRow(
                              context,
                              'magnesium',
                              S.of(context).magnesiumLabel,
                              n.magnesium100,
                              'mg',
                              textStyleNormal,
                            ),
                            _microRow(
                              context,
                              'calcium',
                              S.of(context).calciumLabel,
                              n.calcium100,
                              'mg',
                              textStyleNormal,
                            ),
                            _microRow(
                              context,
                              'iron',
                              S.of(context).ironLabel,
                              n.iron100,
                              'mg',
                              textStyleNormal,
                            ),
                            _microRow(
                              context,
                              'zinc',
                              S.of(context).zincLabel,
                              n.zinc100,
                              'mg',
                              textStyleNormal,
                            ),
                            _microRow(
                              context,
                              'phosphorus',
                              S.of(context).phosphorusLabel,
                              n.phosphorus100,
                              'mg',
                              textStyleNormal,
                            ),
                            // Vitamins
                            _microRow(
                              context,
                              'vitaminAPreformed',
                              S.of(context).vitaminALabel,
                              n.vitaminA100,
                              'µg',
                              textStyleNormal,
                            ),
                            _microRow(
                              context,
                              'vitaminC',
                              S.of(context).vitaminCLabel,
                              n.vitaminC100,
                              'mg',
                              textStyleNormal,
                            ),
                            _microRow(
                              context,
                              'vitaminD',
                              S.of(context).vitaminDLabel,
                              n.vitaminD100,
                              'µg',
                              textStyleNormal,
                            ),
                            _microRow(
                              context,
                              'vitaminB6',
                              S.of(context).vitaminB6Label,
                              n.vitaminB6100,
                              'mg',
                              textStyleNormal,
                            ),
                            _microRow(
                              context,
                              'vitaminB12',
                              S.of(context).vitaminB12Label,
                              n.vitaminB12100,
                              'µg',
                              textStyleNormal,
                            ),
                            _microRow(
                              context,
                              'niacinNE',
                              S.of(context).niacinLabel,
                              n.niacin100,
                              'mg',
                              textStyleNormal,
                            ),
                          ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  double _adjustValueForServing(double value) {
    // Per-dose: undo the x100 storage scaling, 1 dose = label
    // amount, whatever the imperial/serving settings say.
    if (perDoseUnitOf(product) != null) {
      return perDoseNutrientAmount(value, 1) ?? value;
    }
    if (!usesImperialUnits || servingQuantity == null) {
      return value;
    }
    // Calculate per serving value based on 100g reference
    return (value * servingQuantity!) / 100;
  }

  String _formatValue(double? valuePer100, String unit) {
    if (valuePer100 == null) return missingNutrientPlaceholder;
    final adjusted = _adjustValueForServing(valuePer100);
    return '${adjusted.roundToPrecision(2)}$unit';
  }

  /// Value with the estimate marker when this nutrient's stored
  /// value is a declared estimate (BUILD-14 P1-B: saturated fat
  /// and every other estimated row must say so in the detail
  /// table, not read as a label measurement).
  String _formatEstimated(
    BuildContext context,
    String nutrientId,
    double? valuePer100,
    String unit,
  ) {
    final base = _formatValue(valuePer100, unit);
    if (valuePer100 == null ||
        !(product.nutriments.isEstimated(nutrientId) ||
            (nutrientId == 'vitaminAPreformed' &&
                product.nutriments.isEstimated('vitaminA')) ||
            (nutrientId == 'niacinNE' &&
                product.nutriments.isEstimated('niacin')))) {
      return base;
    }
    return '$base (${_estimateLabel(context)})';
  }

  /// Every micronutrient row for a supplement (BUILD-15): all
  /// catalog minerals and vitamins (plus the lipid-profile rows
  /// the food table already lists), filled or blank (—), then any
  /// remaining filled extra entry not already covered above or in
  /// the main table, so a filled value is never hidden.
  List<TableRow> _supplementMicroRows(
    BuildContext context,
    TextStyle textStyle,
  ) {
    final locale = Localizations.localeOf(context);
    final values = nutrientValuesFromEntity(product.nutriments);
    const lipidIds = {
      'monounsaturatedFat',
      'polyunsaturatedFat',
      'transFat',
      'cholesterol',
    };
    final defs = [
      for (final def in nutrientFieldCatalog)
        if (def.group == NutrientFieldGroup.mineral ||
            def.group == NutrientFieldGroup.vitamin ||
            lipidIds.contains(def.id))
          def,
    ];
    final covered = {
      for (final def in defs) def.id,
      // Already rows in the main table above.
      'energy',
      'protein',
      'fat',
      'saturatedFat',
      'carbohydrates',
      'sugars',
      'addedSugars',
      'alcohol',
      'fibre',
    };
    final catalogById = {for (final def in nutrientFieldCatalog) def.id: def};
    final extraFilled = [
      for (final entry
          in (product.nutriments.extraNutrients100 ?? const <String, double>{})
              .entries)
        if (!covered.contains(entry.key)) entry,
    ]..sort((a, b) => a.key.compareTo(b.key));
    return [
      for (final def in defs)
        _microRow(
          context,
          def.id,
          budgetNutrientName(locale, def.id),
          // Preformed vitamin A may live only in the extra slot
          // while the legacy slot is null (same split the UL
          // warning handles); a filled extra value must show.
          values[def.id] ?? product.nutriments.extraNutrients100?[def.id],
          def.unit,
          textStyle,
        ),
      for (final entry in extraFilled)
        _microRow(
          context,
          entry.key,
          budgetNutrientName(locale, entry.key),
          entry.value,
          catalogById[entry.key]?.unit ?? '',
          textStyle,
        ),
    ];
  }

  TableRow _microRow(
    BuildContext context,
    String nutrientId,
    String label,
    double? valuePer100,
    String unit,
    TextStyle textStyle,
  ) {
    return _getNutrimentsTableRow(
      label,
      _formatEstimated(context, nutrientId, valuePer100, unit),
      textStyle,
    );
  }

  TableRow _getNutrimentsTableRow(
    String label,
    String quantityString,
    TextStyle textStyle,
  ) {
    return TableRow(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: Dimens.spacing12),
          child: Text(label, style: textStyle),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: Dimens.spacing12),
          child: Text(
            quantityString,
            style: textStyle,
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}

extension on MealDetailNutrimentsTable {
  /// Reference denominator for the added-sugars row, same caliber
  /// as the 守线 free-sugars row: <10% of the selected day's plan
  /// energy (4 kcal/g), labelled fallback when no plan is known.
  String _addedSugarsDenominatorLabel(BuildContext context) {
    final plan = planKcal;
    final hasPlan = plan != null && plan.isFinite && plan > 0;
    final basisKcal = hasPlan ? plan : 2000.0;
    final grams = basisKcal * 0.10 / 4;
    final gramsText = grams == grams.roundToDouble()
        ? grams.toStringAsFixed(0)
        : grams.toStringAsFixed(1);
    return uiText(
      Localizations.localeOf(context),
      zh: '参考上限<$gramsText g/天（<10%能量，${hasPlan ? '按当日计划${basisKcal.toStringAsFixed(0)} kcal' : '无计划回退2000 kcal参考'}，非硬上限）',
      hant:
          '參考上限<$gramsText g/天（<10%能量，${hasPlan ? '按當日計劃${basisKcal.toStringAsFixed(0)} kcal' : '無計劃回退2000 kcal參考'}，非硬上限）',
      es: 'límite de referencia <$gramsText g/día (<10% energía, ${hasPlan ? 'plan del día ${basisKcal.toStringAsFixed(0)} kcal' : 'referencia 2000 kcal sin plan'})',
      en: 'reference limit <$gramsText g/day (<10% energy, ${hasPlan ? 'day plan ${basisKcal.toStringAsFixed(0)} kcal' : '2000 kcal fallback, no plan'})',
    );
  }
}

/// Table header for a per-dose supplement: 每粒/每片/每份/每胶囊
/// (never 每100g — see the doseUnit note in build).
String _perDoseHeaderLabel(BuildContext context, String doseUnit) {
  // Display only: the stored dose unit （粒/片/份/胶囊/tablet/capsule)
  // is mapped to the reader's language, never rewritten.
  final (zh, hant, es, en) = switch (doseUnit) {
    '片' || 'tablet' => ('每片', '每片', 'Por comprimido', 'Per tablet'),
    '胶囊' || 'capsule' => ('每胶囊', '每膠囊', 'Por cápsula', 'Per capsule'),
    '份' => ('每份', '每份', 'Por porción', 'Per serving'),
    _ => ('每粒', '每粒', 'Por unidad', 'Per dose'),
  };
  return uiText(
    Localizations.localeOf(context),
    zh: zh,
    hant: hant,
    es: es,
    en: en,
  );
}

String _addedSugarsLabel(BuildContext context) => uiText(
  Localizations.localeOf(context),
  zh: '添加糖',
  hant: '添加糖',
  es: 'Azúcares añadidos',
  en: 'Added sugars',
);

String _alcoholLabel(BuildContext context) => uiText(
  Localizations.localeOf(context),
  zh: '酒精',
  hant: '酒精',
  es: 'Alcohol',
  en: 'Alcohol',
);

String _estimateLabel(BuildContext context) => uiText(
  Localizations.localeOf(context),
  zh: '估算',
  hant: '估算',
  es: 'estimado',
  en: 'estimate',
);
