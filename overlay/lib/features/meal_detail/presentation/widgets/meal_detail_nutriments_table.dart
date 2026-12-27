import 'package:flutter/material.dart';
import 'package:opennutritracker/core/presentation/widgets/app_card.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/core/utils/energy_display.dart';
import 'package:opennutritracker/core/utils/extensions.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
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

  const MealDetailNutrimentsTable({
    super.key,
    required this.product,
    required this.usesImperialUnits,
    this.servingQuantity,
    this.servingUnit,
    this.showMicronutrients = false,
    this.isSupplement = false,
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

    final headerText = usesImperialUnits && servingQuantity != null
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
                _formatEstimated(
                  context,
                  'addedSugars',
                  n.extraNutrients100?['addedSugars'],
                  'g',
                ),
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

String _addedSugarsLabel(BuildContext context) =>
    switch (Localizations.localeOf(context).languageCode) {
      'zh' => '添加糖',
      'es' => 'Azúcares añadidos',
      _ => 'Added sugars',
    };

String _alcoholLabel(BuildContext context) =>
    switch (Localizations.localeOf(context).languageCode) {
      'zh' => '酒精',
      'es' => 'Alcohol',
      _ => 'Alcohol',
    };

String _estimateLabel(BuildContext context) =>
    switch (Localizations.localeOf(context).languageCode) {
      'zh' => '估算',
      'es' => 'estimado',
      _ => 'estimate',
    };
