/// Row28 (fix26.51): one display-precision caliber everywhere.
/// Differences and sums are computed from the ROUNDED display values
/// (3301-2720=581, never 580 from raw subtraction), macro grams round
/// instead of truncating, and share percents use largest-remainder so
/// they always sum to 100.
library;

int roundedDisplayDifference(double a, double b) => a.round() - b.round();

/// Round each part, then adjust the largest part so the parts sum to
/// the rounded total (0.4+0.4 displays as parts summing to 1).
List<int> roundedDisplayParts(List<double> parts) {
  if (parts.isEmpty) return const [];
  final out = [for (final p in parts) p.round()];
  final target = parts.fold<double>(0, (a, b) => a + b).round();
  var diff = target - out.fold<int>(0, (a, b) => a + b);
  var idx = 0;
  for (var i = 1; i < parts.length; i++) {
    if (parts[i].abs() > parts[idx].abs()) idx = i;
  }
  while (diff != 0) {
    final step = diff > 0 ? 1 : -1;
    if (out[idx] + step < 0 && parts[idx] >= 0) break;
    out[idx] += step;
    diff -= step;
  }
  return out;
}

int macroGramDisplay(double grams) =>
    grams.isFinite ? grams.round() : 0;

/// Largest-remainder percents summing to exactly 100 (all-zero -> zeros).
List<int> sharePercents(List<double> values) {
  final total = values.fold<double>(0, (a, b) => a + (b > 0 ? b : 0));
  if (total <= 0) return [for (final _ in values) 0];
  final raw = [for (final v in values) (v > 0 ? v : 0) / total * 100];
  final out = [for (final r in raw) r.floor()];
  var rem = 100 - out.fold<int>(0, (a, b) => a + b);
  final order = List<int>.generate(values.length, (i) => i)
    ..sort((a, b) => (raw[b] - out[b]).compareTo(raw[a] - out[a]));
  for (final i in order) {
    if (rem <= 0) break;
    out[i]++;
    rem--;
  }
  return out;
}

/// User-visible food-data attribution (row28, fix26.82): the built-in
/// library is dual-source per nutrient — ANSES Ciqual 2025 values
/// where matched/reported, USDA SR Legacy otherwise (food_library.dart
/// header); both are attributed here and per estimate.
const List<String> foodDataAttributionLines = [
  'Open Food Facts — product data under the Open Database License (ODbL): '
      'https://world.openfoodfacts.org',
  'USDA FoodData Central, SR Legacy 2018-04 (CC0 public domain) — '
      'built-in food library estimates: https://fdc.nal.usda.gov',
  'Bundeslebensmittelschlüssel (BLS), © Max Rubner-Institut, CC BY 4.0: '
      'https://www.blsdb.de',
  'ANSES Ciqual 2025 (2025-11-19, DOI 10.57745/RDMHWY, Etalab 2.0 '
      'open licence) — built-in food library estimates, per nutrient '
      'where matched: https://ciqual.anses.fr',
];
