import 'package:flutter/widgets.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/utils/energy_display.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/add_meal/util/per_dose.dart';
import 'package:opennutritracker/features/add_meal/util/portion_label.dart';
import 'package:opennutritracker/features/add_meal/util/portion_unit.dart';
import 'package:opennutritracker/features/meal_detail/presentation/bloc/meal_detail_bloc.dart';
import 'package:opennutritracker/features/meal_detail/util/meal_quantity_converter.dart';
import 'package:opennutritracker/features/insights/borrowed_logic.dart';
import 'package:opennutritracker/generated/l10n.dart';

/// One food waiting on the add-food screen's "To log" list.
///
/// Holds exactly what `MealDetailBloc.addIntake` is later called with, so
/// the list writes the same intake the screen it came from would have
/// written: [unit] is the stored unit, [amount] the quantity already
/// converted to grams or millilitres.
@immutable
class LogTrayItem {
  final MealEntity meal;
  final String unit;
  final double amount;

  /// How the amount reads on screen — "1 slice", "200 g" — fixed when the
  /// item is added, because it is the user's own wording of the amount and
  /// the converted [amount] cannot reproduce it.
  final String amountLabel;

  /// The quantity/unit as the user chose them (2 颗， 200 g), kept so
  /// the tray row can reopen the quantity window with the same
  /// values (GY 2026-12-22 23:22). Null on items built elsewhere;
  /// the window then falls back to [amount] in [unit].
  final double? quantity;
  final String? displayUnit;

  const LogTrayItem({
    required this.meal,
    required this.unit,
    required this.amount,
    required this.amountLabel,
    this.quantity,
    this.displayUnit,
  });

  /// Energy for this amount, or 0 when the food carries none.
  /// [kcalKnown] distinguishes explicit 0 from unknown (P0-02):
  /// unknown must never render as 0 kcal.
  double get kcal => amount * (meal.nutriments.energyPerUnit ?? 0);
  bool get kcalKnown => meal.nutriments.energyKcal100 != null;
}

/// The "To log" list of the add-food screen.
///
/// Owned by that screen and handed to every screen it opens — meal detail,
/// the scanner, the review screen — so that each of them adds to the list
/// instead of writing to the diary. Nothing is logged until the list's own
/// button is pressed, and then all of it at once.
class LogTray extends ChangeNotifier {
  final List<LogTrayItem> _items = [];

  List<LogTrayItem> get items => List.unmodifiable(_items);

  bool get isEmpty => _items.isEmpty;

  int get length => _items.length;

  int _pending = 0;

  /// Whether a new food should join the list rather than be logged on its
  /// own: the list holds something, or a food is still on its way onto it.
  ///
  /// Logging on its own leaves the add-food screen, so a sheet that went by
  /// [isEmpty] alone would leave while a + was still fetching its food, and
  /// that food would arrive on a list nobody logs.
  bool get collects => _items.isNotEmpty || _pending > 0;

  /// Marks a food as on its way onto the list, until [endPending].
  void beginPending() {
    _pending++;
    notifyListeners();
  }

  /// The food [beginPending] announced has arrived or will not come.
  void endPending() {
    assert(_pending > 0, 'endPending without beginPending');
    _pending--;
    notifyListeners();
  }

  double get totalKcal => _items.fold(0, (sum, item) => sum + item.kcal);

  void add(LogTrayItem item) {
    _items.add(item);
    notifyListeners();
  }

  void addAll(Iterable<LogTrayItem> items) {
    _items.addAll(items);
    notifyListeners();
  }

  void removeAt(int index) {
    _items.removeAt(index);
    notifyListeners();
  }

  /// Replaces the item at [index] (quantity edited in the tray).
  void updateAt(int index, LogTrayItem item) {
    _items[index] = item;
    notifyListeners();
  }

  /// Removes exactly these entries, by identity rather than position: two
  /// helpings of the same food are two entries, and only the ones named
  /// here go.
  void removeAll(Iterable<LogTrayItem> items) {
    final gone = items.toList();
    _items.removeWhere((item) => gone.any((g) => identical(g, item)));
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}

/// The amount the + on a search result adds without asking: the same
/// default the detail screen opens with, so a quick add and an untouched
/// detail screen put the same thing on the list.
///
/// One serving where the food has one the app can scale, unless the user
/// prefers raw units (#1126); otherwise 100 g/ml, or 1 oz/fl oz in imperial.
/// Null when the food has unknown macros — the caller opens the
/// detail screen instead, so the user sees what is unknown before
/// adding it as unknown (P0-05; adding there is not locked).
LogTrayItem? defaultLogTrayItem(
  BuildContext context,
  MealEntity meal, {
  required bool usesImperialUnits,
  required bool defaultToRawFoodUnits,
}) {
  final n = meal.nutriments;
  if (n.energyKcal100 == null ||
      n.carbohydrates100 == null ||
      n.fat100 == null ||
      n.proteins100 == null) {
    return null;
  }

  final (quantity, unit) = defaultQuantityUnit(
    meal,
    usesImperialUnits: usesImperialUnits,
    defaultToRawFoodUnits: defaultToRawFoodUnits,
  );
  return makeLogTrayItem(context, meal, quantity, unit);
}

/// The quantity/unit the quantity window opens with (GY 2026-12-22
/// 23:22: tapping + shows a quantity window, not a silent default).
/// Whole eggs open at 1 颗； one serving where scalable; else 100 g/ml.
(double, String) defaultQuantityUnit(
  MealEntity meal, {
  required bool usesImperialUnits,
  required bool defaultToRawFoodUnits,
}) {
  // P0-01 (fix14): per-dose supplements always open at 1 dose,
  // even when raw units are preferred for ordinary foods.
  if (isPerDoseMeal(meal)) {
    return (1, UnitDropdownItem.serving.toString());
  }
  if (isWholeEggFoodName(meal.name) && !defaultToRawFoodUnits) {
    return (1, UnitDropdownItem.piece.toString());
  }
  if (meal.scalableServingQuantity != null && !defaultToRawFoodUnits) {
    return (1, UnitDropdownItem.serving.toString());
  }
  // Gram-based liquids (local-library milk) default to ml too, the
  // same display rule as home/diary (audit item six).
  final liquidByName =
      !meal.isLiquid && isLiquidFoodName(meal.name, meal.brands);
  final unit = meal.isLiquid || liquidByName
      ? (usesImperialUnits
            ? UnitDropdownItem.flOz.toString()
            : UnitDropdownItem.ml.toString())
      : meal.isSolid
      ? (usesImperialUnits
            ? UnitDropdownItem.oz.toString()
            : UnitDropdownItem.g.toString())
      : UnitDropdownItem.gml.toString();
  return (usesImperialUnits ? 1 : 100, unit);
}

/// Units the quantity window offers for [meal]: 颗 for whole eggs,
/// serving where scalable, then the base units — g/oz for solids
/// (audit 2026-12-26 §1: oats offered g alone, so the wheel had
/// nothing to switch to and its blank slots read as an empty unit),
/// ml/l for liquids. Never empty, blank, or duplicated: the wheel
/// renders exactly this list.
List<String> quantityUnitOptions(MealEntity meal) {
  if (isPerDoseMeal(meal)) return [UnitDropdownItem.serving.toString()];
  final units = <String>[];
  if (isWholeEggFoodName(meal.name)) {
    units.add(UnitDropdownItem.piece.toString());
  }
  if (meal.scalableServingQuantity != null) {
    units.add(UnitDropdownItem.serving.toString());
  }
  if (meal.isLiquid) {
    units.addAll([
      UnitDropdownItem.ml.toString(),
      UnitDropdownItem.l.toString(),
    ]);
  } else if (meal.isSolid) {
    // GY 2026-12-26: gram-based liquids (local-library milk/juice/oil)
    // offer ml first, matching the meal-detail dropdown and the
    // ml display rule; grams stay available.
    if (isLiquidFoodName(meal.name, meal.brands)) {
      units.addAll([
        UnitDropdownItem.ml.toString(),
        UnitDropdownItem.l.toString(),
        UnitDropdownItem.g.toString(),
        UnitDropdownItem.oz.toString(),
      ]);
    } else {
      units.addAll([
        UnitDropdownItem.g.toString(),
        UnitDropdownItem.oz.toString(),
      ]);
    }
  } else {
    // Unknown base (g/ml record): keep g/ml first so the default
    // selection is unchanged, but never leave the wheel a single
    // item with blank slots either side.
    units.addAll([
      UnitDropdownItem.gml.toString(),
      UnitDropdownItem.g.toString(),
      UnitDropdownItem.oz.toString(),
      UnitDropdownItem.ml.toString(),
      UnitDropdownItem.l.toString(),
    ]);
  }
  final seen = <String>{};
  return [
    for (final unit in units)
      if (unit.trim().isNotEmpty && seen.add(unit)) unit,
  ];
}

/// A tray item for [quantity] of [meal] in [unit] as chosen in the
/// quantity window; amount converted to base g/ml for storage.
LogTrayItem makeLogTrayItem(
  BuildContext context,
  MealEntity meal,
  double quantity,
  String unit,
) => LogTrayItem(
  // Volume on a gram-based liquid converts at density ~1: estimate,
  // marked whole-entry like the meal-detail sheet (GY 2026-12-26).
  meal:
      !meal.isLiquid &&
          isLiquidFoodName(meal.name, meal.brands) &&
          (unit == UnitDropdownItem.ml.toString() ||
              unit == UnitDropdownItem.l.toString())
      ? mealWithAllNutrientsEstimated(meal)
      : meal,
  unit: storedBaseUnit(unit),
  amount: convertQuantityToBaseUnit(quantity, unit, meal),
  amountLabel: logTrayAmountLabel(context, quantity, unit, meal),
  quantity: quantity,
  displayUnit: unit,
);

/// "1 slice", "200 g", "3 ×" — the amount as the user chose it.
String logTrayAmountLabel(
  BuildContext context,
  double quantity,
  String unit,
  MealEntity meal,
) {
  // Volume wording on a gram-based liquid rests on density ~1.
  final estimate =
      !meal.isLiquid &&
      isLiquidFoodName(meal.name, meal.brands) &&
      const {
        'ml',
        'l',
        'fl oz',
        'fl.oz',
      }.contains(unit.split('#').first.trim().toLowerCase());
  final estimateSuffix = estimate
      ? uiText(
          Localizations.localeOf(context),
          zh: '（估算）',
          hant: '（估算）',
          es: ' (estimado)',
          en: ' (estimate)',
        )
      : '';
  return '${_formatQuantity(quantity)} '
      '${logTrayUnitLabel(context, unit, meal)}'
      '$estimateSuffix';
}

/// The word for [unit] on [meal]: a fixed unit, or the food's own name for
/// its portion when that name is in the reader's language (#966).
String logTrayUnitLabel(BuildContext context, String unit, MealEntity meal) {
  final languageCode = Localizations.localeOf(context).languageCode;
  if (isPortionUnit(unit) && meal.portions.isNotEmpty) {
    final index = effectivePortionIndex(unit);
    if (index < meal.portions.length) {
      final portion = meal.portions[index];
      final label = householdPortionLabel(
        portion.label,
        languageCode: languageCode,
        textIsLocalized: portion.localized,
      );
      if (label != null) return label;
    }
  }
  final s = S.of(context);
  return switch (UnitDropdownItem.g.fromString(storedUnit(unit))) {
    UnitDropdownItem.g => s.gramUnit,
    UnitDropdownItem.ml => s.milliliterUnit,
    UnitDropdownItem.l => s.literUnit,
    UnitDropdownItem.gml => s.gramMilliliterUnit,
    UnitDropdownItem.oz => s.ozUnit,
    UnitDropdownItem.flOz => s.flOzUnit,
    UnitDropdownItem.piece => uiText(
      Localizations.localeOf(context),
      zh: '颗（1颗≈50g）',
      hant: '顆（1顆≈50g）',
      es: 'pieza (1 pieza ≈ 50 g)',
      en: 'piece (1 piece ≈ 50 g)',
    ),
    UnitDropdownItem.serving =>
      _doseUnitLabel(context, perDoseUnitOf(meal)) ??
          householdPortionLabel(
            meal.servingSize,
            languageCode: languageCode,
            textIsLocalized: meal.servingSizeIsLocalized,
          ) ??
          s.servingLabel,
  };
}

/// Display word for a stored per-dose unit （粒/片/份/胶囊/tablet/
/// capsule). The stored value itself is never rewritten — only
/// what the tray row reads.
String? _doseUnitLabel(BuildContext context, String? doseUnit) {
  if (doseUnit == null) return null;
  return switch (doseUnit) {
    '片' || 'tablet' => uiText(
      Localizations.localeOf(context),
      zh: '片',
      hant: '片',
      es: 'comprimido',
      en: 'tablet',
    ),
    '胶囊' || 'capsule' => uiText(
      Localizations.localeOf(context),
      zh: '胶囊',
      hant: '膠囊',
      es: 'cápsula',
      en: 'capsule',
    ),
    '份' => uiText(
      Localizations.localeOf(context),
      zh: '份',
      hant: '份',
      es: 'porción',
      en: 'serving',
    ),
    _ => uiText(
      Localizations.localeOf(context),
      zh: '粒',
      hant: '粒',
      es: 'unidad',
      en: 'dose',
    ),
  };
}

/// The energy of [item] as the rest of the app writes it — kcal or kJ.
/// Unknown energy ([known] false) reads —, never 0 (P0-02).
String logTrayKcalLabel(
  BuildContext context,
  double kcal, {
  bool known = true,
}) => known
    ? EnergyDisplay.formatWithUnit(context, kcal)
    : '— ${EnergyDisplay.unitLabel(context)}';

String _formatQuantity(double value) {
  final rounded = (value * 100).round() / 100;
  return rounded == rounded.roundToDouble()
      ? rounded.toStringAsFixed(0)
      : rounded.toString();
}
