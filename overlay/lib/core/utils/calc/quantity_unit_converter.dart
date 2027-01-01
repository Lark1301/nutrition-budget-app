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

String _trimFixed(double value, int decimals) {
  var text = value.toStringAsFixed(decimals);
  if (text.contains('.')) {
    text = text
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }
  return text;
}

bool _isGramOrMl(String u) =>
    u == 'g' || u == 'ml' || u == 'g/ml' || u == 'gml';

/// DISPLAY-ONLY rounding: how a converted quantity reads. g/ml round
/// to whole numbers at 10 and up, so 200 g -> 7.05 oz -> 200 g reads
/// cleanly; oz/fl.oz/l/serving/piece keep two decimals, trimmed
/// (250 ml -> 0.25 l, 200 g -> 7.05 oz).
///
/// Never seed an edit field with this and never parse it back into a
/// stored amount (R047): 62.5 g would prefill as '63' and confirming
/// without touching anything would rewrite the record — at a strict
/// bound (sodium 400 mg/100 g, limit <2000 mg) 499.9 g prefilling as
/// '500' flips 1999.6 mg to 2000 mg. Edit fields use
/// [formatQuantityForEdit]; this stays for pure display only.
String formatQuantityForUnit(double value, String unit) {
  final u = _norm(unit);
  if (_isGramOrMl(u) && value.abs() >= 10) {
    return value.round().toString();
  }
  return _trimFixed(value, 2);
}

/// How a quantity reads in an EDIT field whose text is parsed back
/// and stored on confirm (edit-dialog initial value and unit switch,
/// quantity dialog, meal-detail sheet). Confirming without changes
/// must not change the record (R047) — that half is the callers'
/// unedited-confirm guard ([quantityFromEditedDisplay] and the
/// initial-text guards in the quantity dialog / meal-detail sheet),
/// which return the original amount whenever the text still reads
/// as this formatting of it.
///
/// g/ml read to two decimals, trimmed (fix26.63 observation: full
/// precision leaked float tails like 62.5000000001 into the field):
/// 62.5 -> '62.5', 499.9 -> '499.9', 500 -> '500', 499.999 -> '500'
/// on screen while the guard keeps 499.999 stored. Litres keep four
/// decimals (0.4999 l = 499.9 ml, so the strict-bound side survives
/// a ml -> l switch; 0.25 l still reads '0.25'), serving/piece four
/// decimals trimmed. oz/fl.oz keep the accepted two-decimal
/// conversion reading (200 g -> '7.05' oz); that is conversion
/// rounding on an explicit unit switch, not stored-value rounding.
String formatQuantityForEdit(double value, String unit) {
  final u = _norm(unit);
  if (_isGramOrMl(u)) {
    return _trimFixed(value, 2);
  }
  if (u == 'l' || u == 'serving' || u == 'piece') {
    return _trimFixed(value, 4);
  }
  return _trimFixed(value, 2);
}

/// fix26.6 quantity-drift guard: unit-switch display rounding
/// (100 g -> '3.53' oz) must not become a new stored amount
/// (3.53 oz = 100.0737 g, sodium 4400 -> 4402.8 mg). Switching
/// back with the text unedited restores the exact original;
/// edited text converts for real.
class QuantitySwitchMemory {
  String? _fromText;
  String? _fromUnit;
  String? _toText;
  String? _toUnit;

  String? convert(
    String text,
    String fromUnit,
    String toUnit, {
    double? servingGrams,
    double? pieceGrams,
  }) {
    // fix26.10: wheel selectors pass intermediate units
    // (g -> l -> oz); keep the chain origin so an unedited
    // return to the origin unit restores exactly (65g, not
    // 64.92g from 2.29oz). Edited text breaks the chain below.
    final inChain = text == _toText && fromUnit == _toUnit;
    if (inChain && toUnit == _fromUnit) {
      final restored = _fromText;
      _fromText = _toText = _fromUnit = _toUnit = null;
      return restored;
    }
    final value = double.tryParse(text.trim().replaceAll(',', '.'));
    if (value == null) return null;
    final converted = convertQuantityBetweenUnits(
      value,
      fromUnit,
      toUnit,
      servingGrams: servingGrams,
      pieceGrams: pieceGrams,
    );
    if (converted == null) return null;
    final formatted = formatQuantityForEdit(converted, toUnit);
    if (!inChain) {
      _fromText = text;
      _fromUnit = fromUnit;
    }
    _toText = formatted;
    _toUnit = toUnit;
    return formatted;
  }
}

/// fix26.7: confirming an unedited rounded imperial display must
/// return the original grams (Pages drift: dialog opened in oz,
/// 3.53 confirmed -> 100.0737g). Edited values convert for real.
double? quantityFromEditedDisplay(
  String text,
  String unit, {
  required double originalGrams,
  double? servingGrams,
  double? pieceGrams,
}) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  if (value == null) return null;
  final originalDisplay = canonicalGramsToQuantity(
    originalGrams,
    unit,
    servingGrams: servingGrams,
    pieceGrams: pieceGrams,
  );
  if (originalDisplay != null &&
      formatQuantityForEdit(originalDisplay, unit) ==
          formatQuantityForEdit(value, unit)) {
    return originalGrams;
  }
  return quantityToCanonicalGrams(
    value,
    unit,
    servingGrams: servingGrams,
    pieceGrams: pieceGrams,
  );
}
