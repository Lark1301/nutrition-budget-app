/// Unit-switch conversion for quantity entry (GY 2026-12-26 batch A,
/// audit item five): switching the unit dropdown must convert the
/// number, not just relabel it — 200 g becomes 7.05 oz, never 200 oz.
///
/// Canonical amount is grams. Millilitres ride on the same number at
/// density ~1, which is an estimate whenever a conversion crosses
/// between volume and mass (see [isDensityEstimateConversion]); the
/// caller labels it, this file only computes.
///
/// Pure functions, no Flutter, so the quantity dialog, the meal-detail
/// sheet and the tests all share one conversion table.
library;

/// Grams per avoirdupois ounce (same factor as UnitCalc.ozToG).
const double gramsPerOz = 28.3495;

/// Millilitres per US fluid ounce (same factor as UnitCalc.flOzToMl).
const double mlPerFlOz = 29.5735;

String _norm(String unit) => unit.split('#').first.trim().toLowerCase();

bool _isVolume(String unit) =>
    const {'ml', 'l', 'fl oz', 'fl.oz', 'dl', 'cl'}.contains(_norm(unit));

/// True when converting between [fromUnit] and [toUnit] crosses
/// volume <-> mass, so the result rests on density ~1 (1 ml ~ 1 g)
/// and must carry the estimate label. g<->oz and ml<->l are exact.
bool isDensityEstimateConversion(String fromUnit, String toUnit) =>
    _isVolume(fromUnit) != _isVolume(toUnit);

/// [quantity] in [unit] as canonical grams (ml at density ~1), or
/// null when the unit cannot be scaled (serving/piece without a gram
/// weight, or an unknown unit) — the caller then keeps the number
/// as typed rather than inventing a conversion.
double? quantityToCanonicalGrams(
  double quantity,
  String unit, {
  double? servingGrams,
  double? pieceGrams,
}) {
  if (!quantity.isFinite) return null;
  return switch (_norm(unit)) {
    'g' || 'ml' || 'g/ml' || 'gml' => quantity,
    'l' => quantity * 1000,
    'dl' => quantity * 100,
    'cl' => quantity * 10,
    'oz' => quantity * gramsPerOz,
    'fl oz' || 'fl.oz' => quantity * mlPerFlOz,
    'serving' =>
      servingGrams == null || servingGrams <= 0
          ? null
          : quantity * servingGrams,
    'piece' =>
      pieceGrams == null || pieceGrams <= 0 ? null : quantity * pieceGrams,
    _ => null,
  };
}

/// Canonical [grams] expressed in [unit], inverse of
/// [quantityToCanonicalGrams]; null on the same unscalable units.
double? canonicalGramsToQuantity(
  double grams,
  String unit, {
  double? servingGrams,
  double? pieceGrams,
}) {
  if (!grams.isFinite) return null;
  return switch (_norm(unit)) {
    'g' || 'ml' || 'g/ml' || 'gml' => grams,
    'l' => grams / 1000,
    'dl' => grams / 100,
    'cl' => grams / 10,
    'oz' => grams / gramsPerOz,
    'fl oz' || 'fl.oz' => grams / mlPerFlOz,
    'serving' =>
      servingGrams == null || servingGrams <= 0 ? null : grams / servingGrams,
    'piece' =>
      pieceGrams == null || pieceGrams <= 0 ? null : grams / pieceGrams,
    _ => null,
  };
}

/// [quantity] converted from [fromUnit] to [toUnit] through canonical
/// grams. Null when either side cannot be scaled.
double? convertQuantityBetweenUnits(
  double quantity,
  String fromUnit,
  String toUnit, {
  double? servingGrams,
  double? pieceGrams,
}) {
  if (_norm(fromUnit) == _norm(toUnit)) return quantity;
  final grams = quantityToCanonicalGrams(
    quantity,
    fromUnit,
    servingGrams: servingGrams,
    pieceGrams: pieceGrams,
  );
  if (grams == null) return null;
  return canonicalGramsToQuantity(
    grams,
    toUnit,
    servingGrams: servingGrams,
    pieceGrams: pieceGrams,
  );
}

/// How a converted quantity reads in the input field. g/ml round to
/// whole numbers at 10 and up, so 200 g -> 7.05 oz -> 200 g exactly
/// (round-trip error well under 1 g); oz/fl.oz/l/serving/piece keep
/// two decimals, trimmed (250 ml -> 0.25 l, 200 g -> 7.05 oz).
String formatQuantityForUnit(double value, String unit) {
  final u = _norm(unit);
  if ((u == 'g' || u == 'ml' || u == 'g/ml' || u == 'gml') &&
      value.abs() >= 10) {
    return value.round().toString();
  }
  var text = value.toStringAsFixed(2);
  if (text.contains('.')) {
    text = text.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  return text;
}
