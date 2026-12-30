import 'package:flutter/material.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/utils/calc/quantity_unit_converter.dart';
import 'package:opennutritracker/core/utils/calc/unit_calc.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/add_meal/util/per_dose.dart';
import 'package:opennutritracker/generated/l10n.dart';

class MealValueUnitText extends StatelessWidget {
  final double value;
  final MealEntity meal;
  final String? displayUnit;
  final bool usesImperialUnits;
  final TextStyle? textStyle;
  final String? prefix;

  const MealValueUnitText({
    super.key,
    required this.value,
    required this.meal,
    this.displayUnit,
    required this.usesImperialUnits,
    this.textStyle,
    this.prefix = '',
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    // P0-01 (fix14): per-dose entries read in doses (1 粒）, never g.
    final doseUnit = perDoseUnitOf(meal);
    if (doseUnit != null && displayUnit == null) {
      return Text(
        '$prefix${_formatValue(value)} ${_localizedUnit(context, doseUnit)}',
        style: textStyle,
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      );
    }
    // Single-food page: [value] is the canonical base amount and
    // [displayUnit] the unit the user picked, so convert base ->
    // picked (250 base in litres reads 0.25 l, never 250 l).
    if (displayUnit != null) {
      final converted = canonicalGramsToQuantity(value, displayUnit!);
      if (converted != null) {
        final estimate =
            isDensityEstimateConversion('g', displayUnit!) &&
            !meal.isLiquid &&
            isLiquidFoodName(meal.name, meal.brands);
        return Text(
          '$prefix${_formatValue(converted)} '
          '${_unitLabel(context, displayUnit!)}'
          '${estimate ? _estimateSuffix(context) : ''}',
          style: textStyle,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        );
      }
    }
    // Liquid foods read ml everywhere (audit item six): a gram-based
    // liquid (local-library milk, mealUnit 'g') shows its canonical
    // amount as ml at density ~1 with the estimate label, the same
    // figure the contribution table shows. Records already liquid
    // by a non-ml volume unit keep that unit (package quantity).
    final mealUnitRaw = meal.mealUnit?.trim().toLowerCase();
    final liquid = liquidAmountDisplay(
      mealUnit: meal.mealUnit,
      name: meal.name,
      brands: meal.brands,
    );
    if (liquid != null &&
        (mealUnitRaw == null ||
            mealUnitRaw == 'g' ||
            mealUnitRaw == 'gml' ||
            mealUnitRaw == 'g/ml' ||
            mealUnitRaw == 'ml')) {
      final shown = usesImperialUnits ? UnitCalc.mlToFlOz(value) : value;
      final unit = usesImperialUnits ? s.flOzUnit : s.milliliterUnit;
      return Text(
        '$prefix${_formatValue(shown)} $unit'
        '${liquid.densityEstimated ? _estimateSuffix(context) : ''}',
        style: textStyle,
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      );
    }
    final mealUnit = meal.mealUnit ?? s.gramMilliliterUnit;
    final unitToDisplay = displayUnit ?? _convertUnit(context, mealUnit);
    final convertedValue = _convertValue(value, mealUnit, unitToDisplay);

    return Text(
      '$prefix${_formatValue(convertedValue)} $unitToDisplay',
      style: textStyle,
      overflow: TextOverflow.ellipsis,
      maxLines: 1,
    );
  }

  String _estimateSuffix(BuildContext context) => uiText(
    Localizations.localeOf(context),
    zh: '（估算）',
    hant: '（估算）',
    es: ' (estimado)',
    en: ' (estimate)',
  );

  /// Display rendering of a stored Chinese dose/piece unit. The
  /// stored value itself (粒/片/份/胶囊/颗…) is never rewritten —
  /// old records, backups and per-dose detection keep reading it.
  String _localizedUnit(BuildContext context, String unit) {
    final locale = Localizations.localeOf(context);
    return switch (unit.trim()) {
      '颗（50g）' => uiText(
        locale,
        zh: '颗（50g）',
        hant: '顆（50g）',
        es: 'unidad (50 g)',
        en: 'piece (50 g)',
      ),
      '颗' => uiText(locale, zh: '颗', hant: '顆', es: 'unidad', en: 'piece'),
      '粒' || '片' => uiText(
        locale,
        zh: unit.trim(),
        hant: unit.trim(),
        es: 'comprimido',
        en: 'tablet',
      ),
      '份' => uiText(locale, zh: '份', hant: '份', es: 'ración', en: 'serving'),
      '胶囊' => uiText(
        locale,
        zh: '胶囊',
        hant: '膠囊',
        es: 'cápsula',
        en: 'capsule',
      ),
      '克' => 'g',
      '毫升' => 'ml',
      '升' => 'l',
      _ => unit,
    };
  }

  String _unitLabel(BuildContext context, String unit) {
    final s = S.of(context);
    return switch (unit.split('#').first.trim().toLowerCase()) {
      'g' => s.gramUnit,
      'ml' => s.milliliterUnit,
      'l' => s.literUnit,
      'oz' => s.ozUnit,
      'fl oz' || 'fl.oz' => s.flOzUnit,
      'g/ml' || 'gml' => s.gramMilliliterUnit,
      _ => _localizedUnit(context, unit),
    };
  }

  double _convertValue(double value, String fromUnit, String toUnit) {
    // If units are the same, no conversion needed
    if (fromUnit == toUnit) return value;

    // Convert to base unit first (g or ml)
    double baseValue = _convertToBaseUnit(value, fromUnit);

    // Then convert from base unit to target unit
    return _convertFromBaseUnit(baseValue, toUnit);
  }

  double _convertToBaseUnit(double value, String fromUnit) {
    switch (fromUnit) {
      case 'oz':
        return UnitCalc.ozToG(value);
      case 'fl oz' || 'fl.oz':
        return UnitCalc.flOzToMl(value);
      default:
        return value;
    }
  }

  double _convertFromBaseUnit(double value, String toUnit) {
    switch (toUnit) {
      case 'oz':
        return UnitCalc.gToOz(value);
      case 'fl oz' || 'fl.oz':
        return UnitCalc.mlToFlOz(value);
      default:
        return value;
    }
  }

  String _convertUnit(BuildContext context, String unit) {
    switch (unit) {
      case 'g':
        return usesImperialUnits
            ? S.of(context).ozUnit
            : S.of(context).gramUnit;
      case 'ml':
        return usesImperialUnits
            ? S.of(context).flOzUnit
            : S.of(context).milliliterUnit;
      case 'gml':
        // Generic "per 100 g/ml" base unit; show the friendly label rather
        // than the raw token (which read as "100 gml" on cards).
        return S.of(context).gramMilliliterUnit;
      default:
        return _localizedUnit(context, unit);
    }
  }

  String _formatValue(double value) {
    final formattedValue = value.toStringAsFixed(2);
    return formattedValue.endsWith('.00')
        ? formattedValue.substring(0, formattedValue.length - 3)
        : formattedValue.endsWith('0')
        ? formattedValue.substring(0, formattedValue.length - 1)
        : formattedValue;
  }
}
