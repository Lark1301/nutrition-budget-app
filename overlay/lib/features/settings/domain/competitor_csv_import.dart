import 'package:opennutritracker/core/data/dbo/intake_dbo.dart';
import 'package:opennutritracker/core/data/dbo/intake_type_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_nutriments_dbo.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';

/// Import of diary history exported from Cronometer or MyFitnessPal
/// (BUILD-14 P1-A). Two shapes are recognised, by header NAME, never
/// by column position:
///
///  * Cronometer `servings.csv` — one row per food:
///    `Day, Time, Group, Food Name, Amount, Category, Energy (kcal),
///    Protein (g), …`. The free tier's export carries no nutrient
///    columns; that file is refused with an explanation instead of
///    importing nameless zero rows.
///  * MyFitnessPal Nutrition Summary — one row per meal, no food
///    names: `Date, Meal, Calories, Protein (g), …`. Each row becomes
///    one synthetic record (「早餐（MyFitnessPal导入）」 style, name
///    supplied by the caller per locale).
///
/// Landing shape (R053): a parseable Cronometer `Amount`
/// (50 g / 1.5 oz / 250 ml) lands at that amount/unit with the
/// row totals rescaled into per-100 slots, so portion and totals
/// both reproduce the source. Unparseable amounts keep the old
/// shape (amount = 100 g, totals in per-100 slots) and the raw
/// `Amount` text stays in `servingSize` for provenance. Records go
/// to the intake box only — never into the custom-food library — with
/// `source = custom` and a deterministic hash id, so re-importing the
/// same (or an overlapping) export upserts instead of duplicating.
///
/// Honesty rules, same as everywhere else in the app:
///  * a missing nutrient stays null (unknown), never 0;
///  * total sugars go to `sugars100`, never to `addedSugars` (only an
///    explicit Added Sugars column fills that);
///  * vitamin A RAE is stamped `extra['vitaminATotalRAE']` because a
///    custom-source `vitaminA100` would otherwise be judged as
///    preformed retinol by the budget adapter;
///  * columns with no home here are dropped and LISTED in the
///    preview, not silently swallowed;
///  * approximations (folate read as DFE, MyFitnessPal %DV converted
///    on the old label basis, bare "Vitamin K" read as K1) are
///    surfaced as preview note codes, never hidden.
enum CompetitorSource { cronometer, myFitnessPal }

/// How to read an ambiguous `a/b/yyyy` date.
enum CompetitorDateOrder { monthDayYear, dayMonthYear }

/// Parse failure with a stable code; the dialog localises it.
class CompetitorImportException implements Exception {
  final String code;
  const CompetitorImportException(this.code);
  @override
  String toString() => 'CompetitorImportException($code)';
}

/// One diary record ready to upsert.
class CompetitorImportEntry {
  final String id;
  final DateTime dateTime;
  final IntakeTypeEntity type;
  final String name;
  final String? servingSize;
  final String brand;
  final MealNutrimentsEntity nutriments;
  final double amount;
  final String unit;

  const CompetitorImportEntry({
    required this.id,
    required this.dateTime,
    required this.type,
    required this.name,
    required this.servingSize,
    required this.brand,
    required this.nutriments,
    this.amount = 100,
    this.unit = 'g',
  });

  IntakeDBO toIntakeDBO() => IntakeDBO(
    id: id,
    unit: unit,
    amount: amount,
    type: IntakeTypeDBO.fromIntakeTypeEntity(type),
    meal: MealDBO(
      code: null,
      name: name,
      brands: brand,
      thumbnailImageUrl: null,
      mainImageUrl: null,
      url: null,
      mealQuantity: amount == amount.roundToDouble()
          ? amount.toInt().toString()
          : amount.toString(),
      mealUnit: unit,
      servingQuantity: null,
      servingUnit: null,
      servingSize: servingSize,
      nutriments: MealNutrimentsDBO.fromProductNutrimentsEntity(nutriments),
      source: MealSourceDBO.custom,
      dataVersion: MealDBO.currentDataVersion,
    ),
    dateTime: dateTime,
  );
}

/// Everything the confirmation dialog shows before anything is written.
class CompetitorImportPreview {
  final CompetitorSource source;
  final List<CompetitorImportEntry> entries;

  /// Data rows seen (excluding the header and blank lines).
  final int totalRows;

  /// Skip reason code -> row count (`badDate`, `noName`,
  /// `noNutrients`, `totalsRow`).
  final Map<String, int> skippedReasons;

  /// Header names of columns that were not imported (no matching
  /// nutrient, unknown unit, or a duplicate of an earlier column).
  final List<String> droppedColumns;

  /// Source meal/group label -> the diary section it lands in.
  final Map<String, IntakeTypeEntity> mealMapping;

  /// Group labels that matched nothing and fall back to snack.
  final List<String> unknownMealGroups;

  final DateTime? firstDay;
  final DateTime? lastDay;
  final int dayCount;

  /// True when slash dates could be read either way; the dialog
  /// offers a DMY/MDY switch and re-parses.
  final bool dateOrderAmbiguous;
  final CompetitorDateOrder dateOrder;

  /// Approximation note codes (`folateDfeAssumed`,
  /// `percentDvConverted`, `vitaminKAsK1`, `vitaminAIuApprox`).
  final List<String> notes;

  const CompetitorImportPreview({
    required this.source,
    required this.entries,
    required this.totalRows,
    required this.skippedReasons,
    required this.droppedColumns,
    required this.mealMapping,
    required this.unknownMealGroups,
    required this.firstDay,
    required this.lastDay,
    required this.dayCount,
    required this.dateOrderAmbiguous,
    required this.dateOrder,
    required this.notes,
  });
}

/// Default clock time for a meal section when the export has no time
/// (MyFitnessPal never does; Cronometer sometimes omits it).
const competitorDefaultMealTimes = <IntakeTypeEntity, (int, int)>{
  IntakeTypeEntity.breakfast: (8, 0),
  IntakeTypeEntity.lunch: (12, 30),
  IntakeTypeEntity.dinner: (18, 30),
  IntakeTypeEntity.snack: (15, 0),
  IntakeTypeEntity.supplement: (9, 0),
};

const _mealAliases = <String, IntakeTypeEntity>{
  'breakfast': IntakeTypeEntity.breakfast,
  'desayuno': IntakeTypeEntity.breakfast,
  '早餐': IntakeTypeEntity.breakfast,
  '早饭': IntakeTypeEntity.breakfast,
  '早飯': IntakeTypeEntity.breakfast,
  '早点': IntakeTypeEntity.breakfast,
  '早點': IntakeTypeEntity.breakfast,
  'lunch': IntakeTypeEntity.lunch,
  'almuerzo': IntakeTypeEntity.lunch,
  'comida': IntakeTypeEntity.lunch,
  '午餐': IntakeTypeEntity.lunch,
  '午饭': IntakeTypeEntity.lunch,
  '午飯': IntakeTypeEntity.lunch,
  '中餐': IntakeTypeEntity.lunch,
  'dinner': IntakeTypeEntity.dinner,
  'supper': IntakeTypeEntity.dinner,
  'cena': IntakeTypeEntity.dinner,
  '晚餐': IntakeTypeEntity.dinner,
  '晚饭': IntakeTypeEntity.dinner,
  '晚飯': IntakeTypeEntity.dinner,
  'snack': IntakeTypeEntity.snack,
  'snacks': IntakeTypeEntity.snack,
  'merienda': IntakeTypeEntity.snack,
  '零食': IntakeTypeEntity.snack,
  '加餐': IntakeTypeEntity.snack,
  '小吃': IntakeTypeEntity.snack,
  '点心': IntakeTypeEntity.snack,
  '點心': IntakeTypeEntity.snack,
  '下午茶': IntakeTypeEntity.snack,
  '夜宵': IntakeTypeEntity.snack,
  'supplement': IntakeTypeEntity.supplement,
  'supplements': IntakeTypeEntity.supplement,
  'suplemento': IntakeTypeEntity.supplement,
  'suplementos': IntakeTypeEntity.supplement,
  '补剂': IntakeTypeEntity.supplement,
  '補劑': IntakeTypeEntity.supplement,
  '补充剂': IntakeTypeEntity.supplement,
  '補充劑': IntakeTypeEntity.supplement,
  '营养补充剂': IntakeTypeEntity.supplement,
  '營養補充劑': IntakeTypeEntity.supplement,
};

/// Map a source meal/group label to a diary section, or null when it
/// matches nothing (caller falls back to snack and lists it).
IntakeTypeEntity? competitorMealType(String label) {
  final key = label.trim().toLowerCase();
  if (key.isEmpty) return null;
  final exact = _mealAliases[key];
  if (exact != null) return exact;
  // Custom group names ("My Supplements", "Breakfast 2"): keyword
  // containment, supplement first so "Supplement - morning" is not
  // swallowed by a meal word.
  const order = [
    IntakeTypeEntity.supplement,
    IntakeTypeEntity.breakfast,
    IntakeTypeEntity.lunch,
    IntakeTypeEntity.dinner,
    IntakeTypeEntity.snack,
  ];
  for (final type in order) {
    for (final alias in _mealAliases.entries) {
      if (alias.value == type && key.contains(alias.key)) return type;
    }
  }
  return null;
}

/// A nutrient column target: either a dedicated [MealNutrimentsEntity]
/// field or an `extraNutrients100` budget id, with the canonical unit
/// the value must be converted into (see NutrientUnits.canonical).
class _Target {
  final String key; // field name or extra id
  final bool isExtra;
  final String unit;
  const _Target(this.key, this.isExtra, this.unit);
}

const _fieldTargets = <String, _Target>{
  'energy': _Target('energyKcal100', false, 'kcal'),
  'calories': _Target('energyKcal100', false, 'kcal'),
  'protein': _Target('proteins100', false, 'g'),
  'carbs': _Target('carbohydrates100', false, 'g'),
  'carbohydrates': _Target('carbohydrates100', false, 'g'),
  'carbohydrate': _Target('carbohydrates100', false, 'g'),
  'fat': _Target('fat100', false, 'g'),
  'totalfat': _Target('fat100', false, 'g'),
  'fiber': _Target('fiber100', false, 'g'),
  'fibre': _Target('fiber100', false, 'g'),
  'dietaryfiber': _Target('fiber100', false, 'g'),
  'dietaryfibre': _Target('fiber100', false, 'g'),
  'sugars': _Target('sugars100', false, 'g'),
  'sugar': _Target('sugars100', false, 'g'),
  'totalsugars': _Target('sugars100', false, 'g'),
  'saturated': _Target('saturatedFat100', false, 'g'),
  'saturatedfat': _Target('saturatedFat100', false, 'g'),
  'monounsaturated': _Target('monounsaturatedFat100', false, 'g'),
  'monounsaturatedfat': _Target('monounsaturatedFat100', false, 'g'),
  'polyunsaturated': _Target('polyunsaturatedFat100', false, 'g'),
  'polyunsaturatedfat': _Target('polyunsaturatedFat100', false, 'g'),
  'trans': _Target('transFat100', false, 'g'),
  'transfat': _Target('transFat100', false, 'g'),
  'transfats': _Target('transFat100', false, 'g'),
  'cholesterol': _Target('cholesterol100', false, 'mg'),
  'sodium': _Target('sodium100', false, 'mg'),
  'salt': _Target('salt100', false, 'g'),
  'potassium': _Target('potassium100', false, 'mg'),
  'magnesium': _Target('magnesium100', false, 'mg'),
  'calcium': _Target('calcium100', false, 'mg'),
  'iron': _Target('iron100', false, 'mg'),
  'zinc': _Target('zinc100', false, 'mg'),
  'phosphorus': _Target('phosphorus100', false, 'mg'),
  'chloride': _Target('chloride100', false, 'mg'),
  'vitamina': _Target('vitaminA100', false, 'µg'),
  'vitaminc': _Target('vitaminC100', false, 'mg'),
  'vitamind': _Target('vitaminD100', false, 'µg'),
  'vitaminb6': _Target('vitaminB6100', false, 'mg'),
  'pyridoxine': _Target('vitaminB6100', false, 'mg'),
  'pyridoxineb6': _Target('vitaminB6100', false, 'mg'),
  'vitaminb12': _Target('vitaminB12100', false, 'µg'),
  'cobalamin': _Target('vitaminB12100', false, 'µg'),
  'cobalaminb12': _Target('vitaminB12100', false, 'µg'),
  'niacin': _Target('niacin100', false, 'mg'),
  'vitaminb3': _Target('niacin100', false, 'mg'),
  'niacinb3': _Target('niacin100', false, 'mg'),
};

const _extraTargets = <String, _Target>{
  'alcohol': _Target('alcohol', true, 'g'),
  'caffeine': _Target('caffeine', true, 'mg'),
  'caffeinemg': _Target('caffeine', true, 'mg'),
  'cafeina': _Target('caffeine', true, 'mg'),
  // Header normalisation strips accented letters: cafeína -> cafena.
  'cafena': _Target('caffeine', true, 'mg'),
  'caffeina': _Target('caffeine', true, 'mg'),
  '咖啡因': _Target('caffeine', true, 'mg'),
  '咖啡因mg': _Target('caffeine', true, 'mg'),
  'dha': _Target('dha', true, 'mg'),
  'sulfite': _Target('sulfite', true, 'mg'),
  // fix26.43 (row24): nitrite column was dropped+listed; sulfite
  // Spanish/Chinese headers likewise never counted.
  'sulphite': _Target('sulfite', true, 'mg'),
  'sulfito': _Target('sulfite', true, 'mg'),
  'sulfitos': _Target('sulfite', true, 'mg'),
  '亚硫酸盐': _Target('sulfite', true, 'mg'),
  'nitrite': _Target('nitrite', true, 'mg'),
  'nitrito': _Target('nitrite', true, 'mg'),
  'nitritos': _Target('nitrite', true, 'mg'),
  '亚硝酸盐': _Target('nitrite', true, 'mg'),
  'epa': _Target('epa', true, 'mg'),
  'betacarotene': _Target('betaCarotene', true, 'µg'),
  'otherprovitamina': _Target('otherProvitaminA', true, 'µg'),
  'alphacarotene': _Target('otherProvitaminA', true, 'µg'),
  'betacryptoxanthin': _Target('otherProvitaminA', true, 'µg'),
  'addedsugars': _Target('addedSugars', true, 'g'),
  'addedsugar': _Target('addedSugars', true, 'g'),
  // fix26.78 (row10): a free-sugars column is reported free
  // sugars, not added sugars — own storage key, adapter max.
  'freesugars': _Target('freeSugars', true, 'g'),
  'freesugar': _Target('freeSugars', true, 'g'),
  '游离糖': _Target('freeSugars', true, 'g'),
  '遊離糖': _Target('freeSugars', true, 'g'),
  'vitamink1': _Target('vitaminK1', true, 'µg'),
  'phylloquinone': _Target('vitaminK1', true, 'µg'),
  // Bare "Vitamin K" (Cronometer's total) is read as K1 — food K is
  // overwhelmingly phylloquinone; flagged in the preview notes.
  'vitamink': _Target('vitaminK1', true, 'µg'),
  'vitamink2': _Target('vitaminK2', true, 'µg'),
  'menaquinone': _Target('vitaminK2', true, 'µg'),
  // fix26.45 (row25): Spanish/Chinese K2 headers were dropped.
  'vitaminak2': _Target('vitaminK2', true, 'µg'),
  'menaquinona': _Target('vitaminK2', true, 'µg'),
  '维生素k2': _Target('vitaminK2', true, 'µg'),
  '甲基萘醌': _Target('vitaminK2', true, 'µg'),
  'vitamine': _Target('vitaminE', true, 'mg'),
  'alphatocopherol': _Target('vitaminE', true, 'mg'),
  'vitaminb1': _Target('vitaminB1', true, 'mg'),
  'thiamine': _Target('vitaminB1', true, 'mg'),
  'thiamin': _Target('vitaminB1', true, 'mg'),
  'thiamineb1': _Target('vitaminB1', true, 'mg'),
  'vitaminb2': _Target('vitaminB2', true, 'mg'),
  'riboflavin': _Target('vitaminB2', true, 'mg'),
  'riboflavinb2': _Target('vitaminB2', true, 'mg'),
  // Cronometer/MFP "Folate" is read as µg DFE; whether the source
  // already DFE-weighted synthetic folic acid is not stated in the
  // export, so the preview flags it (存疑) rather than hiding it.
  'folate': _Target('folateDFE', true, 'µg'),
  'vitaminb9': _Target('folateDFE', true, 'µg'),
  'folateb9': _Target('folateDFE', true, 'µg'),
  'choline': _Target('choline', true, 'mg'),
  'selenium': _Target('selenium', true, 'µg'),
  'iodine': _Target('iodine', true, 'µg'),
  'copper': _Target('copper', true, 'mg'),
  'coppermg': _Target('copper', true, 'mg'),
  'cobre': _Target('copper', true, 'mg'),
  'rame': _Target('copper', true, 'mg'),
  '铜': _Target('copper', true, 'mg'),
  '铜mg': _Target('copper', true, 'mg'),
  'manganese': _Target('manganese', true, 'mg'),
  'molybdenum': _Target('molybdenum', true, 'µg'),
  'chromium': _Target('chromium', true, 'µg'),
  'fluoride': _Target('fluoride', true, 'mg'),
  'retinol': _Target('vitaminAPreformed', true, 'µg'),
  'vitaminb5': _Target('pantothenicAcid', true, 'mg'),
  'pantothenicacid': _Target('pantothenicAcid', true, 'mg'),
  'pantothenicacidb5': _Target('pantothenicAcid', true, 'mg'),
  'biotin': _Target('biotin', true, 'µg'),
  'vitaminb7': _Target('biotin', true, 'µg'),
};

/// Old-label %DV basis (MyFitnessPal's Vitamin A/C, Calcium, Iron
/// columns are %DV). 推测: MFP kept the pre-2016 DV table; the
/// preview says these values were converted, so a wrong basis is
/// visible rather than silent. Keyed by target key, in canonical unit.
const _percentDvBasis = <String, double>{
  'vitaminA100': 900, // µg RAE (5000 IU)
  'vitaminC100': 60, // mg
  'calcium100': 1000, // mg
  'iron100': 18, // mg
  'vitaminD100': 10, // µg (400 IU)
  'vitaminK1': 80, // µg
  'potassium100': 3500, // mg
  'sodium100': 2400, // mg
  'cholesterol100': 300, // mg
  'fiber100': 25, // g
  'proteins100': 50, // g
  'carbohydrates100': 300, // g
  'fat100': 65, // g
  'saturatedFat100': 20, // g
};

/// Convert [value] expressed in header [unit] into [target]'s
/// canonical unit. Null when the unit cannot be honoured (the column
/// is then dropped and listed). [notes] collects approximation codes.
double? _convertUnit(
  double value,
  String? unit,
  _Target target,
  Set<String> notes,
) {
  final u = (unit ?? '').trim().toLowerCase().replaceAll(' ', '');
  if (u.isEmpty) return value; // header without unit: canonical assumed
  if (u == '%' || u == '%dv' || u == 'dv%') {
    final basis = _percentDvBasis[target.key];
    if (basis == null) return null;
    notes.add('percentDvConverted');
    return value / 100 * basis;
  }
  if (u == 'iu') {
    // Vitamin D: 40 IU = 1 µg. Retinol / vitamin A: 1 IU = 0.3 µg
    // RAE for retinol (carotenoid IU would differ — flagged).
    if (target.key == 'vitaminD100') return value / 40;
    if (target.key == 'vitaminAPreformed') return value * 0.3;
    if (target.key == 'vitaminA100') {
      notes.add('vitaminAIuApprox');
      return value * 0.3;
    }
    return null;
  }
  if (target.unit == 'kcal') {
    return switch (u) {
      'kcal' || 'cal' || 'cals' || 'calories' => value,
      'kj' => value / 4.184,
      _ => null,
    };
  }
  // Mass units by decimal exponent (g = 0), converted in one step
  // so a same-unit value passes through exactly (60 mcg -> 60 µg,
  // not 59.999… via grams).
  final exponent = switch (u) {
    'g' || 'gram' || 'grams' => 0,
    'mg' => -3,
    'mcg' || 'µg' || 'μg' || 'ug' => -6,
    'kg' => 3,
    _ => null,
  };
  if (u == 'oz') {
    final grams = value * 28.349523125;
    return switch (target.unit) {
      'g' => grams,
      'mg' => grams * 1000,
      'µg' => grams * 1000000,
      _ => null,
    };
  }
  if (exponent == null) return null;
  final targetExponent = switch (target.unit) {
    'g' => 0,
    'mg' => -3,
    'µg' => -6,
    _ => null,
  };
  if (targetExponent == null) return null;
  final shift = exponent - targetExponent;
  var result = value;
  for (var i = 0; i < shift.abs(); i++) {
    result = shift > 0 ? result * 10 : result / 10;
  }
  return result;
}

/// Split CSV text into rows of fields. Handles quoted fields (with
/// embedded delimiters/newlines and doubled quotes), CRLF, a BOM,
/// and `,` / `;` / tab delimiters (detected from the header line).
List<List<String>> _parseCsv(String text) {
  var src = text;
  if (src.startsWith('\uFEFF')) src = src.substring(1);
  // Delimiter: whichever of , ; \t appears most in the first line
  // outside quotes. European exports use ; with decimal commas.
  final firstLine = src.split(RegExp(r'\r?\n')).first;
  var delimiter = ',';
  var best = -1;
  for (final candidate in [',', ';', '\t']) {
    var count = 0;
    var inQuotes = false;
    for (var i = 0; i < firstLine.length; i++) {
      final ch = firstLine[i];
      if (ch == '"') inQuotes = !inQuotes;
      if (!inQuotes && ch == candidate) count++;
    }
    if (count > best) {
      best = count;
      delimiter = candidate;
    }
  }
  final rows = <List<String>>[];
  var row = <String>[];
  var field = StringBuffer();
  var inQuotes = false;
  var i = 0;
  void endField() {
    row.add(field.toString());
    field = StringBuffer();
  }

  void endRow() {
    endField();
    rows.add(row);
    row = <String>[];
  }

  while (i < src.length) {
    final ch = src[i];
    if (inQuotes) {
      if (ch == '"') {
        if (i + 1 < src.length && src[i + 1] == '"') {
          field.write('"');
          i += 2;
          continue;
        }
        inQuotes = false;
        i++;
        continue;
      }
      field.write(ch);
      i++;
      continue;
    }
    if (ch == '"' && field.isEmpty) {
      inQuotes = true;
      i++;
    } else if (ch == delimiter) {
      endField();
      i++;
    } else if (ch == '\r' || ch == '\n') {
      if (ch == '\r' && i + 1 < src.length && src[i + 1] == '\n') i++;
      endRow();
      i++;
    } else {
      field.write(ch);
      i++;
    }
  }
  if (field.isNotEmpty || row.isNotEmpty) endRow();
  return rows;
}

final _headerUnit = RegExp(r'^(.*?)\s*\(([^()]*)\)\s*$');

/// Normalised header key + declared unit: "Vitamin B12 (mcg)" ->
/// ("vitaminb12", "mcg"); "Thiamine (B1) (mg)" -> ("thiamineb1","mg").
(String, String?) _normaliseHeader(String raw) {
  var name = raw.trim();
  String? unit;
  final match = _headerUnit.firstMatch(name);
  if (match != null) {
    name = match.group(1)!;
    unit = match.group(2)!.trim();
  }
  final key = name.toLowerCase().replaceAll(
    RegExp(r'[^a-z0-9\u4e00-\u9fff]'),
    '',
  );
  return (key, unit);
}

double? _parseNumber(String raw, {required bool decimalComma}) {
  var s = raw.trim();
  if (s.isEmpty || s == '-' || s == '—') return null;
  final lower = s.toLowerCase();
  if (lower == 'n/a' || lower == 'na' || lower == 'null') return null;
  s = s.replaceAll(RegExp(r'\s'), '');
  if (decimalComma) {
    // 1.234,5 (dot thousands) or 12,5 (decimal comma).
    if (RegExp(r'^-?\d{1,3}(\.\d{3})+(,\d+)?$').hasMatch(s)) {
      s = s.replaceAll('.', '').replaceAll(',', '.');
    } else {
      s = s.replaceAll(',', '.');
    }
  } else if (RegExp(r'^-?\d{1,3}(,\d{3})+(\.\d+)?$').hasMatch(s)) {
    s = s.replaceAll(',', ''); // quoted thousands: "1,234.5"
  }
  final value = double.tryParse(s);
  if (value == null || !value.isFinite || value < 0) return null;
  return value;
}

const _monthNames = <String, int>{
  'jan': 1,
  'feb': 2,
  'mar': 3,
  'apr': 4,
  'may': 5,
  'jun': 6,
  'jul': 7,
  'aug': 8,
  'sep': 9,
  'sept': 9,
  'oct': 10,
  'nov': 11,
  'dec': 12,
};

/// A raw date cell broken into parts before the DMY/MDY decision.
class _DateParts {
  final int year;
  final int first;
  final int second;

  /// True when the format itself fixes the order (ISO, month name,
  /// dotted European), so [first]/[second] are already month/day.
  final bool orderFixed;
  final (int, int)? time;
  const _DateParts(
    this.year,
    this.first,
    this.second,
    this.orderFixed,
    this.time,
  );
}

(int, int)? _parseTime(String raw) {
  final s = raw.trim().toUpperCase();
  final match = RegExp(
    r'^(\d{1,2}):(\d{2})(?::\d{2})?\s*(AM|PM)?$',
  ).firstMatch(s);
  if (match == null) return null;
  var hour = int.parse(match.group(1)!);
  final minute = int.parse(match.group(2)!);
  final meridiem = match.group(3);
  if (meridiem == 'PM' && hour < 12) hour += 12;
  if (meridiem == 'AM' && hour == 12) hour = 0;
  if (hour > 23 || minute > 59) return null;
  return (hour, minute);
}

_DateParts? _splitDate(String raw) {
  var s = raw.trim();
  if (s.isEmpty) return null;
  (int, int)? time;
  // Trailing time in the same cell ("2026-12-01 08:30", ISO "T08:30").
  final timeMatch = RegExp(
    r'[T ](\d{1,2}:\d{2}(?::\d{2})?\s*(?:AM|PM)?)$',
    caseSensitive: false,
  ).firstMatch(s);
  if (timeMatch != null) {
    time = _parseTime(timeMatch.group(1)!);
    s = s.substring(0, timeMatch.start).trim();
  }
  // ISO / year-first: 2026-12-01, 2026/12/01.
  var m = RegExp(r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})$').firstMatch(s);
  if (m != null) {
    return _DateParts(
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
      true,
      time,
    );
  }
  // a/b/yyyy or a-b-yyyy: order decided across the whole file.
  m = RegExp(r'^(\d{1,2})[/-](\d{1,2})[/-](\d{2,4})$').firstMatch(s);
  if (m != null) {
    var year = int.parse(m.group(3)!);
    if (year < 100) year += 2000;
    return _DateParts(
      year,
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      false,
      time,
    );
  }
  // Dotted European: 01.12.2026 is day-first by convention.
  m = RegExp(r'^(\d{1,2})\.(\d{1,2})\.(\d{4})$').firstMatch(s);
  if (m != null) {
    return _DateParts(
      int.parse(m.group(3)!),
      int.parse(m.group(2)!),
      int.parse(m.group(1)!),
      true,
      time,
    );
  }
  // Month names: 1 Dec 2026 / Dec 1, 2026.
  m = RegExp(r'^(\d{1,2})[ -]([A-Za-z]+)\.?[ -](\d{4})$').firstMatch(s);
  if (m != null) {
    final month = _monthNames[m.group(2)!.toLowerCase()];
    if (month != null) {
      return _DateParts(
        int.parse(m.group(3)!),
        month,
        int.parse(m.group(1)!),
        true,
        time,
      );
    }
  }
  m = RegExp(r'^([A-Za-z]+)\.? (\d{1,2}),? (\d{4})$').firstMatch(s);
  if (m != null) {
    final month = _monthNames[m.group(1)!.toLowerCase()];
    if (month != null) {
      return _DateParts(
        int.parse(m.group(3)!),
        month,
        int.parse(m.group(2)!),
        true,
        time,
      );
    }
  }
  return null;
}

DateTime? _validDate(int year, int month, int day) {
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  final date = DateTime(year, month, day);
  // Reject rollover (31 Feb -> 3 Mar).
  if (date.year != year || date.month != month || date.day != day) return null;
  return date;
}

/// FNV-1a 64-bit over UTF-16 code units, via BigInt so the id is
/// identical on VM and web (where int arithmetic is double-based).
String _hashId(String prefix, String material) {
  var hash = BigInt.parse('14695981039346656037');
  final prime = BigInt.parse('1099511628211');
  final mask = (BigInt.one << 64) - BigInt.one;
  for (final unit in material.codeUnits) {
    hash = ((hash ^ BigInt.from(unit)) * prime) & mask;
  }
  return '$prefix-${hash.toRadixString(16).padLeft(16, '0')}';
}

/// Parse a Cronometer or MyFitnessPal CSV export into a preview.
/// Throws [CompetitorImportException] when the file is empty, is
/// neither format, or carries no nutrient columns. Nothing is
/// written here; the caller confirms, then upserts [entries].
///
/// [dateOrder] forces the reading of ambiguous slash dates; without
/// it the order is inferred from the whole file (any first part > 12
/// means day-first, any second part > 12 means month-first) and, when
/// still ambiguous, defaults to month-first (MyFitnessPal's US
/// default) with [CompetitorImportPreview.dateOrderAmbiguous] set so
/// the dialog can offer the switch.
///
/// [mfpMealNames] names the synthetic MyFitnessPal records per diary
/// Parse a Cronometer Amount cell into (amount, unit) in g/ml.
/// Only mass/volume units with an exact conversion; servings,
/// cups and pieces return null (caller keeps the 100 g shape).
(double, String)? parseCompetitorAmount(String raw) {
  final m = RegExp(
    r'^\s*([0-9]+(?:[.,][0-9]+)?)\s*(g|gram|grams|kg|oz|ounce|ounces|lb|ml|l|liter|liters|litre|litres|fl\s*oz)\s*$',
    caseSensitive: false,
  ).firstMatch(raw.trim());
  if (m == null) return null;
  final value = double.tryParse(m.group(1)!.replaceAll(',', '.'));
  if (value == null || !value.isFinite || value <= 0) return null;
  final unit = m.group(2)!.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  return switch (unit) {
    'g' || 'gram' || 'grams' => (value, 'g'),
    'kg' => (value * 1000, 'g'),
    'oz' || 'ounce' || 'ounces' => (value * 28.349523125, 'g'),
    'lb' => (value * 453.59237, 'g'),
    'ml' => (value, 'ml'),
    'l' || 'liter' || 'liters' || 'litre' || 'litres' => (value * 1000, 'ml'),
    'fl oz' => (value * 29.5735295625, 'ml'),
    _ => null,
  };
}

/// section (localised by the caller); [mfpUnknownMealName] formats a
/// custom meal label. Defaults are the Chinese forms.
CompetitorImportPreview parseCompetitorCsv(
  String text, {
  CompetitorDateOrder? dateOrder,
  Map<IntakeTypeEntity, String> mfpMealNames = const {
    IntakeTypeEntity.breakfast: '早餐（MyFitnessPal导入）',
    IntakeTypeEntity.lunch: '午餐（MyFitnessPal导入）',
    IntakeTypeEntity.dinner: '晚餐（MyFitnessPal导入）',
    IntakeTypeEntity.snack: '零食（MyFitnessPal导入）',
    IntakeTypeEntity.supplement: '补剂（MyFitnessPal导入）',
  },
  String Function(String label)? mfpUnknownMealName,
}) {
  if (text.trim().isEmpty) {
    throw const CompetitorImportException('empty');
  }
  final rows = _parseCsv(
    text,
  ).where((row) => row.any((cell) => cell.trim().isNotEmpty)).toList();
  if (rows.length < 2) {
    throw const CompetitorImportException('empty');
  }
  final decimalComma = _detectDecimalComma(text);
  final headers = rows.first;
  final keys = [for (final h in headers) _normaliseHeader(h)];

  int? columnOf(Set<String> names) {
    for (var i = 0; i < keys.length; i++) {
      if (names.contains(keys[i].$1)) return i;
    }
    return null;
  }

  final foodNameCol = columnOf({'foodname', 'food', 'name'});
  final dateCol = columnOf({'day', 'date'});
  final timeCol = columnOf({'time'});
  final groupCol = columnOf({'group', 'meal'});
  final amountCol = columnOf({'amount', 'quantity', 'serving', 'servingsize'});
  final structural = <int>{
    ?foodNameCol,
    ?dateCol,
    ?timeCol,
    ?groupCol,
    ?amountCol,
    ?columnOf({'category'}),
  };

  final CompetitorSource source;
  if (foodNameCol != null && dateCol != null) {
    source = CompetitorSource.cronometer;
  } else if (groupCol != null && dateCol != null) {
    source = CompetitorSource.myFitnessPal;
  } else {
    throw const CompetitorImportException('unrecognized');
  }

  // Nutrient columns by header name; first column wins per target,
  // later duplicates and unmapped columns are listed as dropped.
  final notes = <String>{};
  final dropped = <String>[];
  final nutrientCols = <int, _Target>{};
  final claimed = <String>{};
  for (var i = 0; i < headers.length; i++) {
    if (structural.contains(i)) continue;
    final (key, unit) = keys[i];
    var target = _fieldTargets[key] ?? _extraTargets[key];
    if (target == null) {
      // fix26: canonical suffix headers (sodiumMg, sulfiteMg...)
      for (final suf in const ['mcg', 'mg', 'ug', 'ml', 'g']) {
        if (key.endsWith(suf) && key.length > suf.length) {
          final base = key.substring(0, key.length - suf.length);
          target = _fieldTargets[base] ?? _extraTargets[base];
          if (target != null) break;
        }
      }
    }
    if (target == null || claimed.contains(target.key)) {
      dropped.add(headers[i].trim());
      continue;
    }
    // Probe the unit once: an unhonourable unit drops the column.
    if (_convertUnit(1, unit, target, <String>{}) == null) {
      dropped.add(headers[i].trim());
      continue;
    }
    claimed.add(target.key);
    nutrientCols[i] = target;
    if (key == 'vitamink') notes.add('vitaminKAsK1');
    if (target.key == 'folateDFE') notes.add('folateDfeAssumed');
  }
  if (nutrientCols.isEmpty) {
    throw CompetitorImportException(
      source == CompetitorSource.cronometer
          ? 'cronometerNoNutrients'
          : 'noNutrients',
    );
  }

  final dataRows = rows.sublist(1);

  // Whole-file slash-date disambiguation.
  var sawDayFirst = false;
  var sawMonthFirst = false;
  final splitDates = <_DateParts?>[];
  for (final row in dataRows) {
    final parts = dateCol < row.length ? _splitDate(row[dateCol]) : null;
    splitDates.add(parts);
    if (parts != null && !parts.orderFixed) {
      if (parts.first > 12) sawDayFirst = true;
      if (parts.second > 12) sawMonthFirst = true;
    }
  }
  final ambiguous =
      !sawDayFirst &&
      !sawMonthFirst &&
      splitDates.any((p) => p != null && !p.orderFixed);
  final order =
      dateOrder ??
      (sawDayFirst && !sawMonthFirst
          ? CompetitorDateOrder.dayMonthYear
          : CompetitorDateOrder.monthDayYear);

  final entries = <CompetitorImportEntry>[];
  final skipped = <String, int>{};
  final mealMapping = <String, IntakeTypeEntity>{};
  final unknownGroups = <String>[];
  final seenKeys = <String, int>{};
  void skip(String reason) => skipped[reason] = (skipped[reason] ?? 0) + 1;

  for (var r = 0; r < dataRows.length; r++) {
    final row = dataRows[r];
    String cell(int? col) =>
        col != null && col < row.length ? row[col].trim() : '';

    final groupLabel = cell(groupCol);
    final groupKey = groupLabel.toLowerCase();
    if (groupKey == 'total' ||
        groupKey == 'totals' ||
        groupKey == '合计' ||
        groupKey == '總計') {
      skip('totalsRow');
      continue;
    }

    final parts = splitDates[r];
    DateTime? day;
    if (parts != null) {
      day = parts.orderFixed
          ? _validDate(parts.year, parts.first, parts.second)
          : order == CompetitorDateOrder.dayMonthYear
          ? _validDate(parts.year, parts.second, parts.first)
          : _validDate(parts.year, parts.first, parts.second);
    }
    if (day == null) {
      skip('badDate');
      continue;
    }

    final type = competitorMealType(groupLabel) ?? IntakeTypeEntity.snack;
    if (groupLabel.isNotEmpty) {
      mealMapping[groupLabel] = type;
      if (competitorMealType(groupLabel) == null &&
          !unknownGroups.contains(groupLabel)) {
        unknownGroups.add(groupLabel);
      }
    }

    final String name;
    final String? servingSize;
    var entryAmount = 100.0;
    var entryUnit = 'g';
    if (source == CompetitorSource.cronometer) {
      name = cell(foodNameCol);
      if (name.isEmpty) {
        skip('noName');
        continue;
      }
      final amount = cell(amountCol);
      servingSize = amount.isEmpty ? null : amount;
      final parsedAmount = parseCompetitorAmount(amount);
      if (parsedAmount != null) {
        entryAmount = parsedAmount.$1;
        entryUnit = parsedAmount.$2;
      }
    } else {
      name = competitorMealType(groupLabel) != null
          ? (mfpMealNames[type] ?? groupLabel)
          : (mfpUnknownMealName?.call(groupLabel) ??
                '$groupLabel（MyFitnessPal导入）');
      servingSize = null;
    }

    // Nutrient totals for the row; missing stays null.
    final fields = <String, double>{};
    final extra = <String, double>{};
    // fix24 LOD cells ("<5" / "≤0.5"): store upper bound plus
    // interval markers (width + open/closed endpoint).
    final lodMarkers = <(String, double, bool)>[];
    for (final entry in nutrientCols.entries) {
      final raw = entry.key < row.length ? row[entry.key] : '';
      final trimmed = raw.trim();
      final lodOpen = trimmed.startsWith('<');
      final isLod = lodOpen || trimmed.startsWith('≤');
      final parsed = _parseNumber(
        isLod ? trimmed.substring(1) : raw,
        decimalComma: decimalComma,
      );
      if (parsed == null) continue;
      final converted = _convertUnit(
        parsed,
        keys[entry.key].$2,
        entry.value,
        notes,
      );
      if (converted == null || !converted.isFinite) continue;
      if (entry.value.isExtra) {
        extra[entry.value.key] = converted;
      } else {
        fields[entry.value.key] = converted;
      }
      if (isLod) {
        const fieldBudgetIds = {
          'energyKcal100': 'energy',
          'proteins100': 'protein',
          'fiber100': 'fibre',
          'vitaminA100': 'vitaminAPreformed',
          'vitaminC100': 'vitaminC',
          'vitaminD100': 'vitaminD',
          'vitaminB6100': 'vitaminB6',
          'vitaminB12100': 'vitaminB12',
          'niacin100': 'niacinNE',
        };
        final budgetId = entry.value.isExtra
            ? entry.value.key
            : fieldBudgetIds[entry.value.key] ??
                  entry.value.key.replaceAll('100', '');
        lodMarkers.add((budgetId, converted, lodOpen));
      }
    }
    if (fields.isEmpty && extra.isEmpty) {
      skip('noNutrients');
      continue;
    }
    // R053: totals -> per-100 at the real portion.
    if (entryAmount != 100) {
      final scale = 100 / entryAmount;
      for (final k in fields.keys.toList()) {
        fields[k] = fields[k]! * scale;
      }
      for (final k in extra.keys.toList()) {
        extra[k] = extra[k]! * scale;
      }
    }
    for (final (budgetId, width, open) in lodMarkers) {
      final scale = entryAmount == 100 ? 1.0 : 100 / entryAmount;
      extra['lod:$budgetId'] = width * scale;
      if (open) extra['lodOpen:$budgetId'] = 1;
    }
    // RAE stamp: a custom-source vitaminA100 reads as preformed to
    // the budget adapter unless this marker says it is total RAE.
    final vitA = fields['vitaminA100'];
    if (vitA != null) extra['vitaminATotalRAE'] = vitA;

    final time =
        _parseTime(cell(timeCol)) ??
        parts?.time ??
        competitorDefaultMealTimes[type]!;
    final dateTime = DateTime(day.year, day.month, day.day, time.$1, time.$2);

    // Deterministic id: same export re-imported upserts. The
    // occurrence index keeps genuinely identical rows (two identical
    // servings in one meal) as two records within one file.
    final material = [
      source.name,
      '${day.year}-${day.month}-${day.day}',
      '${time.$1}:${time.$2}',
      groupLabel,
      name,
      servingSize ?? '',
    ].join('|');
    final occurrence = seenKeys[material] ?? 0;
    seenKeys[material] = occurrence + 1;
    final id = _hashId(
      source == CompetitorSource.cronometer
          ? 'competitor-cronometer'
          : 'competitor-mfp',
      '$material|#$occurrence',
    );

    entries.add(
      CompetitorImportEntry(
        id: id,
        dateTime: dateTime,
        type: type,
        name: name,
        servingSize: servingSize,
        brand: source == CompetitorSource.cronometer
            ? 'Cronometer'
            : 'MyFitnessPal',
        amount: entryAmount,
        unit: entryUnit,
        nutriments: MealNutrimentsEntity(
          energyKcal100: fields['energyKcal100'],
          carbohydrates100: fields['carbohydrates100'],
          fat100: fields['fat100'],
          proteins100: fields['proteins100'],
          sugars100: fields['sugars100'],
          saturatedFat100: fields['saturatedFat100'],
          fiber100: fields['fiber100'],
          monounsaturatedFat100: fields['monounsaturatedFat100'],
          polyunsaturatedFat100: fields['polyunsaturatedFat100'],
          transFat100: fields['transFat100'],
          cholesterol100: fields['cholesterol100'],
          sodium100: fields['sodium100'],
          salt100: fields['salt100'],
          potassium100: fields['potassium100'],
          magnesium100: fields['magnesium100'],
          calcium100: fields['calcium100'],
          iron100: fields['iron100'],
          zinc100: fields['zinc100'],
          phosphorus100: fields['phosphorus100'],
          vitaminA100: fields['vitaminA100'],
          vitaminC100: fields['vitaminC100'],
          vitaminD100: fields['vitaminD100'],
          vitaminB6100: fields['vitaminB6100'],
          vitaminB12100: fields['vitaminB12100'],
          niacin100: fields['niacin100'],
          chloride100: fields['chloride100'],
          extraNutrients100: extra.isEmpty ? null : extra,
        ),
      ),
    );
  }

  if (entries.isEmpty) {
    throw const CompetitorImportException('noRows');
  }
  final days = <String>{
    for (final e in entries)
      '${e.dateTime.year}-${e.dateTime.month}-${e.dateTime.day}',
  };
  final sorted = [...entries]..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  return CompetitorImportPreview(
    source: source,
    entries: entries,
    totalRows: dataRows.length,
    skippedReasons: skipped,
    droppedColumns: dropped,
    mealMapping: mealMapping,
    unknownMealGroups: unknownGroups,
    firstDay: sorted.first.dateTime,
    lastDay: sorted.last.dateTime,
    dayCount: days.length,
    dateOrderAmbiguous: ambiguous,
    dateOrder: order,
    notes: notes.toList(),
  );
}

bool _detectDecimalComma(String text) {
  final firstLine = text.split(RegExp(r'\r?\n')).first;
  // Semicolon-delimited European exports write decimals with commas.
  return firstLine.contains(';') && !firstLine.contains(',');
}
