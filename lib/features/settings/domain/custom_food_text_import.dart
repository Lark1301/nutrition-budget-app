import 'dart:convert';

import 'package:opennutritracker/core/data/data_source/custom_meal_data_source.dart';
import 'package:opennutritracker/core/data/dbo/meal_dbo.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';

/// Generic import of user-supplied custom foods. No food data is bundled
/// with the app: the user pastes their own text or JSON, and the entries
/// are stored only in their local custom-meal library.
///
/// Accepted formats (all values per 100 g / 100 ml):
///
/// 1. JSON array:
///    [{"name":"Food A","kcal":100,"protein":10,"carbs":20,"sugar":5,
///      "fat":3,"saturatedFat":1,"fiber":2,"salt":0.5,"sodiumMg":200,
///      "potassiumMg":300,"calciumMg":100,"magnesiumMg":50,
///      "phosphorusMg":80,"ironMg":2,"zincMg":1,"vitaminCMg":10,
///      "vitaminDUg":5,"unit":"g","note":"optional",
///      "estimatedNutrients":["potassiumMg"]}]
///    Values listed in estimatedNutrients are declared estimates,
///    not label measurements, and never count as measured.
///
/// 2. One food per line, name first, then labelled values separated by
///    `|` or `,`:
///    Food A: 100 kcal | protein 10g | carbs 20g | fat 3g | salt 0.5g
///    Chinese labels are also accepted: 蛋白/碳水/糖/脂肪/饱和/纤维/盐/
///    钠/钾/钙/镁/磷/铁/锌/维C/维D.
///
/// Salt (g) and sodium (mg) are cross-filled with salt = sodium x 2.5
/// when only one of them is given. Unknown values stay null.

class CustomFoodImportResult {
  final int added;
  final int skipped;
  final List<String> errors;
  const CustomFoodImportResult({
    required this.added,
    required this.skipped,
    required this.errors,
  });
}

Future<CustomFoodImportResult> importCustomFoodText(
  CustomMealDataSource dataSource,
  String input,
) async {
  final parsed = parseCustomFoodText(input);
  final existingNames = dataSource
      .getAllCustomMeals()
      .map((m) => m.name)
      .whereType<String>()
      .toSet();
  var added = 0;
  var skipped = 0;
  for (final meal in parsed.meals) {
    if (existingNames.contains(meal.name)) {
      skipped++;
      continue;
    }
    await dataSource.saveCustomMeal(MealDBO.fromMealEntity(meal));
    existingNames.add(meal.name!);
    added++;
  }
  return CustomFoodImportResult(
    added: added,
    skipped: skipped,
    errors: parsed.errors,
  );
}

class ParsedCustomFoods {
  final List<MealEntity> meals;
  final List<String> errors;
  const ParsedCustomFoods(this.meals, this.errors);
}

ParsedCustomFoods parseCustomFoodText(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) {
    return const ParsedCustomFoods([], ['输入为空']);
  }
  if (trimmed.startsWith('[') || trimmed.startsWith('{')) {
    return _parseJson(trimmed);
  }
  return _parseLines(trimmed);
}

ParsedCustomFoods _parseJson(String input) {
  final meals = <MealEntity>[];
  final errors = <String>[];
  Object? decoded;
  try {
    decoded = jsonDecode(input);
  } catch (e) {
    return ParsedCustomFoods([], ['JSON 解析失败：$e']);
  }
  final list = decoded is List ? decoded : [decoded];
  for (var i = 0; i < list.length; i++) {
    final item = list[i];
    if (item is! Map) {
      errors.add('第${i + 1}项不是对象，已跳过');
      continue;
    }
    final name = (item['name'] ?? '').toString().trim();
    if (name.isEmpty) {
      errors.add('第${i + 1}项缺少 name，已跳过');
      continue;
    }
    double? num_(List<String> keys) {
      for (final k in keys) {
        final v = item[k];
        if (v is num) return v.toDouble();
        if (v is String) {
          // Decimal comma (fix14): "1,25" is 1.25, never 125 or 1.
          final cleaned = v
              .trim()
              .replaceAll(RegExp(r'[^0-9.,\-]'), '')
              .replaceAll(',', '.');
          final p = double.tryParse(cleaned);
          if (p != null) return p;
        }
      }
      return null;
    }

    meals.add(
      _meal(
        name: name,
        note: (item['note'] ?? item['brands'] ?? '').toString(),
        unit: (item['unit'] ?? 'g').toString() == 'ml' ? 'ml' : 'g',
        kcal: num_(['kcal', 'energyKcal', 'calories']),
        protein: num_(['protein', 'proteins']),
        carbs: num_(['carbs', 'carbohydrates']),
        sugar: num_(['sugar', 'sugars']),
        fat: num_(['fat']),
        saturatedFat: num_(['saturatedFat', 'saturated']),
        fiber: num_(['fiber', 'fibre']),
        salt: num_(['salt', 'sal']),
        sodiumMg: num_(['sodiumMg', 'sodium', 'sodio']),
        potassiumMg: num_(['potassiumMg', 'potassium']),
        calciumMg: num_(['calciumMg', 'calcium']),
        magnesiumMg: num_(['magnesiumMg', 'magnesium']),
        phosphorusMg: num_(['phosphorusMg', 'phosphorus']),
        ironMg: num_(['ironMg', 'iron']),
        zincMg: num_(['zincMg', 'zinc']),
        vitaminCMg: num_(['vitaminCMg', 'vitaminC']),
        vitaminDUg: num_(['vitaminDUg', 'vitaminD']),
        // fix25: caffeineMg/copperMg/"<X" etc. were silently
        // dropped by this importer too. Per-100 values as given;
        // dedicated-slot ids already read above are removed so
        // nothing double-counts.
        extra: extraNutrientsFromJsonEntry(item)
          ..removeWhere(
            (id, _) => const {
              'energy',
              'protein',
              'fat',
              'carbohydrates',
              'sugars',
              'fibre',
              'salt',
              'saturatedFat',
              'sodium',
              'potassium',
              'calcium',
              'magnesium',
              'phosphorus',
              'iron',
              'zinc',
              'vitaminC',
              'vitaminD',
            }.contains(id),
          ),
        estimatedIds: normalizeEstimatedNutrientIds(
          item['estimatedNutrients'] is List
              ? item['estimatedNutrients'] as List
              : item['estimatedNutrientIds'] is List
              ? item['estimatedNutrientIds'] as List
              : const [],
        ),
      ),
    );
  }
  return ParsedCustomFoods(meals, errors);
}

const _labelPatterns = <String, List<String>>{
  'kcal': ['kcal', '热量', '能量'],
  'protein': ['protein', '蛋白'],
  'carbs': ['carbs', 'carbohydrate', '碳水'],
  // fix26.78 (row10): line format dropped added/free sugars and
  // read the 糖 inside 游离糖/添加糖 as total sugar. Longest
  // labels first; the sugar guard below skips nested matches.
  'addedSugars': ['added sugars', 'added sugar', 'azúcares añadidos', '添加糖'],
  'freeSugars': [
    'free sugars',
    'free sugar',
    'azúcares libres',
    'azúcar libre',
    '游离糖',
    '遊離糖',
  ],
  'sugar': ['sugar', '糖'],
  'fat': ['fat', '脂肪'],
  'saturatedFat': ['saturated', '饱和'],
  'fiber': ['fiber', 'fibre', '纤维'],
  // fix26.63: Spanish labels print sal/sodio; without them a
  // Spanish line import silently dropped salt and sodium.
  'salt': ['salt', 'sal', '盐'],
  'sodiumMg': ['sodium', 'sodio', '钠'],
  'potassiumMg': ['potassium', '钾'],
  'calciumMg': ['calcium', '钙'],
  'magnesiumMg': ['magnesium', '镁'],
  'phosphorusMg': ['phosphorus', '磷'],
  'ironMg': ['iron', '铁'],
  'zincMg': ['zinc', '锌'],
  'vitaminCMg': ['vitamin c', '维c', '维生素c'],
  'vitaminDUg': ['vitamin d', '维d', '维生素d'],
  // fix26.30: line format dropped caffeine (JSON kept it).
  'caffeineMg': ['caffeine', 'cafeína', 'cafeina', '咖啡因'],
  // fix26.39 row20: line format likewise dropped copper/DHA/EPA
  // (JSON kept them via extraNutrientsFromJsonEntry), so a line
  // import never counted toward copper ADI / DHA专项.
  'copperMg': ['copper', 'cobre', 'rame', '铜'],
  'dhaMg': ['dha'],
  'epaMg': ['epa'],
  // fix26.42 (row23): line format dropped the pollutants
  // entirely (JSON kept them), so a line import never counted
  // toward the weekly cadmium/methylmercury rows.
  'cadmium': ['cadmium', 'cadmio', '镉'],
  'methylmercury': ['methylmercury', 'metilmercurio', '甲基汞'],
  // fix26.43 (row24): line format dropped sulfite/nitrite entirely
  // (JSON kept them), so a line import never counted toward the
  // sulfite track / nitrite peak. Longest labels first so
  // 亚硫酸盐 never reads as a shorter nested label.
  'sulfite': [
    'sulfites',
    'sulfite',
    'sulphites',
    'sulphite',
    'sulfitos',
    'sulfito',
    '亚硫酸盐',
  ],
  'nitrite': ['nitrites', 'nitrite', 'nitritos', 'nitrito', '亚硝酸盐'],
  // fix26.45 (row25): line format dropped vitamin K2 entirely
  // (JSON kept it), so a line import never counted toward the
  // weekly K2 row. Bare 维生素K/vitamin K is never guessed.
  'vitaminK2Ug': [
    'vitamina k2',
    'vitamin k2',
    'vitamink2ug',
    '维生素k2',
    '维k2',
    'menaquinone',
    'menaquinona',
    '甲基萘醌',
    'mk-7',
  ],
};

ParsedCustomFoods _parseLines(String input) {
  final meals = <MealEntity>[];
  final errors = <String>[];
  final lines = input.split('\n');
  for (var i = 0; i < lines.length; i++) {
    var line = lines[i].trim();
    if (line.isEmpty) continue;
    // Strip leading numbering like "1." / "1、".
    line = line.replaceFirst(RegExp(r'^\d+\s*[.、)]\s*'), '');
    final sep = line.indexOf(RegExp(r'[:：|]'));
    final name = (sep > 0 ? line.substring(0, sep) : line).trim();
    if (name.isEmpty || !RegExp(r'\d').hasMatch(line)) {
      errors.add('第${i + 1}行无法识别，已跳过');
      continue;
    }
    final lower = line.toLowerCase();
    // fix26.42 (row23): "<X"/"≤X" is a detection-limit interval;
    // the regex already tolerated '<' but the marker was lost
    // and the upper bound saved as a measured point.
    final lodOpenByKey = <String, bool>{};
    double? value(String key) {
      // kcal may appear as a bare "100 kcal".
      if (key == 'kcal') {
        final m = RegExp(r'(\d+(?:[.,]\d+)?)\s*kcal').firstMatch(lower);
        if (m != null) return double.parse(m.group(1)!.replaceAll(',', '.'));
      }
      for (final label in _labelPatterns[key]!) {
        // Avoid 糖 matching inside 碳水化合物（糖）style nesting is fine;
        // require the number right after the label (optional ~ / < / =).
        // Decimal comma accepted (fix14): salt 1,25g = 1.25 g
        // (sodium 500 mg), not 1 g / 400 mg.
        // fix26.63: a Latin label must not match inside a longer
        // word — 'sal' inside 'ensalada' (or any letter-prefixed
        // fragment) is not the salt label. Dart RegExp supports
        // lookbehind; the line is already lowercased.
        final boundary = RegExp(r'^[a-z]').hasMatch(label)
            ? r'(?<![a-z])'
            : '';
        final re = RegExp(
          '$boundary${RegExp.escape(label)}\\s*[~≈=:]?\\s*(<|≤)?\\s*(\\d+(?:[.,]\\d+)?)',
        );
        for (final m in re.allMatches(lower)) {
          // fix26.78: 糖/sugar inside 游离糖/添加糖/free sugars
          // is not the total-sugars row — skip nested matches.
          if (key == 'sugar') {
            final before = lower.substring(0, m.start);
            if (before.endsWith('游离') ||
                before.endsWith('遊離') ||
                before.endsWith('添加') ||
                before.endsWith('free ') ||
                before.endsWith('added ')) {
              continue;
            }
          }
          if (m.group(1) != null) lodOpenByKey[key] = m.group(1) == '<';
          return double.parse(m.group(2)!.replaceAll(',', '.'));
        }
      }
      return null;
    }

    // 糖 must not be read from a 碳水 value; the label regex anchors on 糖
    // itself, so this is already safe. 脂肪 similarly anchors on itself,
    // 饱和 is checked before 脂肪 values are read independently.
    meals.add(
      _meal(
        name: name,
        kcal: value('kcal'),
        protein: value('protein'),
        carbs: value('carbs'),
        sugar: value('sugar'),
        fat: value('fat'),
        saturatedFat: value('saturatedFat'),
        fiber: value('fiber'),
        salt: value('salt'),
        sodiumMg: value('sodiumMg'),
        potassiumMg: value('potassiumMg'),
        calciumMg: value('calciumMg'),
        magnesiumMg: value('magnesiumMg'),
        phosphorusMg: value('phosphorusMg'),
        ironMg: value('ironMg'),
        zincMg: value('zincMg'),
        vitaminCMg: value('vitaminCMg'),
        vitaminDUg: value('vitaminDUg'),
        extra: () {
          // Read every field once so lodOpenByKey is complete
          // before markers are built (value() has side effects).
          final fields = <String, double?>{
            for (final k in _labelPatterns.keys) k: value(k),
          };
          const budgetIds = {
            'kcal': 'energy',
            'protein': 'protein',
            'carbs': 'carbohydrates',
            'sugar': 'sugars',
            'addedSugars': 'addedSugars',
            'freeSugars': 'freeSugars',
            'fat': 'fat',
            'saturatedFat': 'saturatedFat',
            'fiber': 'fibre',
            'salt': 'salt',
            'sodiumMg': 'sodium',
            'potassiumMg': 'potassium',
            'calciumMg': 'calcium',
            'magnesiumMg': 'magnesium',
            'phosphorusMg': 'phosphorus',
            'ironMg': 'iron',
            'zincMg': 'zinc',
            'vitaminCMg': 'vitaminC',
            'vitaminDUg': 'vitaminD',
            'caffeineMg': 'caffeine',
            'copperMg': 'copper',
            'dhaMg': 'dha',
            'epaMg': 'epa',
            'cadmium': 'cadmium',
            'methylmercury': 'methylmercury',
            'sulfite': 'sulfite',
            'nitrite': 'nitrite',
            'vitaminK2Ug': 'vitaminK2',
          };
          return <String, double>{
            if (fields['addedSugars'] != null)
              'addedSugars': fields['addedSugars']!,
            if (fields['freeSugars'] != null)
              'freeSugars': fields['freeSugars']!,
            if (fields['caffeineMg'] != null) 'caffeine': fields['caffeineMg']!,
            if (fields['copperMg'] != null) 'copper': fields['copperMg']!,
            if (fields['dhaMg'] != null) 'dha': fields['dhaMg']!,
            if (fields['epaMg'] != null) 'epa': fields['epaMg']!,
            if (fields['cadmium'] != null) 'cadmium': fields['cadmium']!,
            if (fields['methylmercury'] != null)
              'methylmercury': fields['methylmercury']!,
            if (fields['sulfite'] != null) 'sulfite': fields['sulfite']!,
            if (fields['nitrite'] != null) 'nitrite': fields['nitrite']!,
            if (fields['vitaminK2Ug'] != null)
              'vitaminK2': fields['vitaminK2Ug']!,
            for (final e in lodOpenByKey.entries)
              if (fields[e.key] != null && fields[e.key]! > 0) ...{
                'lod:${budgetIds[e.key]}': fields[e.key]!,
                if (e.value) 'lodOpen:${budgetIds[e.key]}': 1,
              },
          };
        }(),
      ),
    );
  }
  return ParsedCustomFoods(meals, errors);
}

MealEntity _meal({
  required String name,
  String note = '',
  String unit = 'g',
  double? kcal,
  double? protein,
  double? carbs,
  double? sugar,
  double? fat,
  double? saturatedFat,
  double? fiber,
  double? salt,
  double? sodiumMg,
  double? potassiumMg,
  double? calciumMg,
  double? magnesiumMg,
  double? phosphorusMg,
  double? ironMg,
  double? zincMg,
  double? vitaminCMg,
  double? vitaminDUg,
  Map<String, double> extra = const {},
  Set<String> estimatedIds = const {},
}) {
  // salt (g) = sodium (g) x 2.5; cross-fill when only one is known.
  final saltWasDerived = salt == null && sodiumMg != null;
  final sodiumWasDerived = sodiumMg == null && salt != null;
  salt ??= sodiumMg == null ? null : sodiumMg * 2.5 / 1000;
  sodiumMg ??= salt == null ? null : salt * 400;
  // fix26.42 (row23): a derived twin inherits the interval
  // marker, else the canonical sodium row reads a point value.
  if (saltWasDerived && extra.containsKey('lod:sodium')) {
    extra = {
      ...extra,
      'lod:salt': salt!,
      if (extra.containsKey('lodOpen:sodium')) 'lodOpen:salt': 1,
    };
  }
  if (sodiumWasDerived && extra.containsKey('lod:salt')) {
    extra = {
      ...extra,
      'lod:sodium': sodiumMg!,
      if (extra.containsKey('lodOpen:salt')) 'lodOpen:sodium': 1,
    };
  }
  return MealEntity(
    code: 'custom-import-${name.hashCode.abs()}',
    name: name,
    brands: note.isEmpty ? null : note,
    url: null,
    mealQuantity: null,
    mealUnit: unit,
    servingQuantity: null,
    servingUnit: unit,
    servingSize: null,
    nutriments: MealNutrimentsEntity(
      energyKcal100: kcal,
      carbohydrates100: carbs,
      fat100: fat,
      proteins100: protein,
      sugars100: sugar,
      saturatedFat100: saturatedFat,
      fiber100: fiber,
      sodium100: sodiumMg,
      salt100: salt,
      potassium100: potassiumMg,
      magnesium100: magnesiumMg,
      calcium100: calciumMg,
      iron100: ironMg,
      zinc100: zincMg,
      phosphorus100: phosphorusMg,
      vitaminC100: vitaminCMg,
      vitaminD100: vitaminDUg,
      extraNutrients100: extra.isEmpty ? null : extra,
      estimatedNutrientIds: estimatedIds.isEmpty
          ? null
          : (estimatedIds.toList()..sort()),
    ),
    source: MealSourceEntity.custom,
    detailed: true,
  );
}
