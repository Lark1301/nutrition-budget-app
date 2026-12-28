/// Numeric-input guard (fix18 C4): a non-empty nutrient field
/// that does not parse as a finite number must block saving
/// with an explicit message, never silently drop to unknown.
/// Below-detection-limit spellings ("<1", "≤0.5") are the known
/// case: the data model has no detection-limit marker yet
/// (pending Astra), so the honest behaviour is to refuse and
/// say so, not to store nothing while looking saved.
/// Blank stays unknown and an explicit 0 stays 0 (P0-05).
bool isInvalidNumericInput(String text) {
  final raw = text.trim().replaceAll(',', '.').replaceAll(' ', '');
  if (raw.isEmpty) return false;
  // fix23 LOD interval: "<5"/"≤0.5" is valid interval entry
  // (0..upper, judgement at upper bound pending Astra review).
  if ((raw.startsWith('<') || raw.startsWith('≤')) &&
      double.tryParse(raw.substring(1)) != null) {
    return false;
  }
  final value = double.tryParse(raw);
  return value == null || !value.isFinite;
}

/// First field label whose text is invalid numeric input, or
/// null when every field is blank or a finite number.
String? firstInvalidNumericField(Map<String, String> fieldsByLabel) {
  for (final entry in fieldsByLabel.entries) {
    if (isInvalidNumericInput(entry.value)) return entry.key;
  }
  return null;
}

/// Basis rescale factor for the edit-meal 每100/总量 toggle
/// (fix18 C1): values typed per [baseQty] become totals for
/// [mealQty] by x mealQty/baseQty, and back by the inverse.
/// Null when either quantity is missing/non-positive — the
/// toggle must refuse rather than guess a factor.
double? basisRescaleFactor({
  required bool toTotal,
  required double? mealQty,
  required double? baseQty,
}) {
  if (mealQty == null || baseQty == null) return null;
  if (!mealQty.isFinite || !baseQty.isFinite) return null;
  if (mealQty <= 0 || baseQty <= 0) return null;
  return toTotal ? mealQty / baseQty : baseQty / mealQty;
}

/// Trimmed display text for a rescaled field value (6 decimal
/// places, trailing zeros dropped), matching the per-dose
/// divide-by-100 formatting.
String formatRescaledValue(double value) {
  var text = value.toStringAsFixed(6);
  if (text.contains('.')) {
    text = text.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  return text;
}
