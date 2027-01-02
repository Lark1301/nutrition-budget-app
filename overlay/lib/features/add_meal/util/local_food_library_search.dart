import 'dart:ui' show Locale;

import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/utils/calc/food_library.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/util/per_dose.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/nutrient_plausibility.dart';

/// Local food-library search (feedback 29/30, GY 2026-12-21).
///
/// The 387-entry library (Chinese/Spanish/English names,
/// Ciqual 2025 / USDA SR Legacy typical values per nutrient) used to feed only the estimate layer, so
/// searching `huevo crudo` found nothing local and an external
/// all-zero entry could be picked instead. Now the library is a
/// first-class local search source: all three languages match,
/// singular/plural and word order are normalised, a one-letter
/// typo in a longer word still matches (`crude` -> `crudo`), and
/// it never depends on a remote source answering.
///
/// Library values are typical-composition ESTIMATES: every value
/// on the returned meal is declared in `estimatedNutrientIds`, so
/// logging one feeds the estimate totals, never the measured
/// judgement. The name/brands say so in the result list.

const _accentFold = {
  'á': 'a',
  'à': 'a',
  'ä': 'a',
  'â': 'a',
  'é': 'e',
  'è': 'e',
  'ë': 'e',
  'ê': 'e',
  'í': 'i',
  'ì': 'i',
  'ï': 'i',
  'î': 'i',
  'ó': 'o',
  'ò': 'o',
  'ö': 'o',
  'ô': 'o',
  'ú': 'u',
  'ù': 'u',
  'ü': 'u',
  'û': 'u',
  'ñ': 'n',
  'ç': 'c',
};

/// Lowercase, accent-folded, punctuation as spaces.
String normalizeFoodSearchText(String text) {
  final buffer = StringBuffer();
  for (final ch in text.toLowerCase().split('')) {
    final folded = _accentFold[ch] ?? ch;
    buffer.write(
      RegExp(r'[a-z0-9\u4e00-\u9fff]').hasMatch(folded) ? folded : ' ',
    );
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Crude singular stem for Spanish/English plurals: huevos->huevo,
/// tomates->tomate, eggs->egg, berries->berry. Chinese tokens pass
/// through untouched.
String _stem(String token) {
  if (token.length <= 3) return token;
  if (token.endsWith('ies')) return '${token.substring(0, token.length - 3)}y';
  if (token.endsWith('es') && !token.endsWith('ses') && token.length > 4) {
    return token.substring(0, token.length - 1);
  }
  if (token.endsWith('s')) return token.substring(0, token.length - 1);
  return token;
}

/// Spanish function words carry no food identity (clara de huevo,
/// farelo de aveia): never let them match (GY 2026-12-22 false hits).
const _stopwords = {'de', 'la', 'el', 'con', 'los', 'las', 'un', 'una'};

List<String> _tokens(String text) => normalizeFoodSearchText(text)
    .split(' ')
    .where((t) => t.isNotEmpty && !_stopwords.contains(t))
    .map(_stem)
    .toList();

/// Edit distance capped at 2 (typo tolerance stays conservative).
int _editDistance(String a, String b) {
  if ((a.length - b.length).abs() > 2) return 3;
  var prev = List.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final cur = [i, ...List.filled(b.length, 0)];
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      cur[j] = [
        prev[j] + 1,
        cur[j - 1] + 1,
        prev[j - 1] + cost,
      ].reduce((x, y) => x < y ? x : y);
    }
    prev = cur;
  }
  return prev[b.length];
}

bool _tokenMatches(String queryToken, String aliasToken) {
  if (queryToken == aliasToken) return true;
  // Chinese: the alias may extend the query (菠菜 in 菠菜（生）),
  // never the reverse — 鸡蛋面 must not match 鸡蛋 just because the
  // query contains it (audit residual, GY 2026-12-24).
  final cjk = RegExp(r'[\u4e00-\u9fff]');
  if (cjk.hasMatch(queryToken) || cjk.hasMatch(aliasToken)) {
    // Substring matching needs at least 2 characters on both sides:
    // a lone 生/熟 qualifier must not match 带皮生杏仁/维生素
    // (GY 2026-12-22 false hits).
    if (queryToken.length < 2 || aliasToken.length < 2) return false;
    if (aliasToken.contains(queryToken)) return true;
    // Reverse direction only when the query adds form qualifiers
    // around the alias (菠菜熟 -> 菠菜, 炒鸡蛋 -> 鸡蛋): a food-
    // changing extra character (鸡蛋面 -> 鸡蛋) is a different food.
    const qualifiers = {
      '生',
      '熟',
      '干',
      '鲜',
      '冷',
      '冻',
      '炒',
      '煮',
      '蒸',
      '烤',
      '煎',
      '卤',
    };
    if (queryToken.contains(aliasToken)) {
      final rest = queryToken.replaceFirst(aliasToken, '');
      return rest.isNotEmpty && rest.split('').every(qualifiers.contains);
    }
    return false;
  }
  // Latin prefix only for a short suffix (plural/ending variants):
  // egg must not match eggplant, milk must not match milkshake
  // (audit residual, GY 2026-12-24).
  if (aliasToken.startsWith(queryToken) &&
      queryToken.length >= 3 &&
      aliasToken.length - queryToken.length <= 2) {
    return true;
  }
  // One-letter typo in a word of 4+ letters (crude -> crudo).
  if (queryToken.length >= 4 &&
      aliasToken.length >= 4 &&
      _editDistance(queryToken, aliasToken) <= 1) {
    return true;
  }
  return false;
}

/// Score 0..1: fraction of query tokens matched by one alias,
/// exact-alias bonus. Any single token matching surfaces the food
/// (huevos crudo finds the egg even though the alias is singular),
/// fuller matches rank first.
double foodLibraryMatchScore(FoodLibraryEntry entry, String query) {
  final queryTokens = _tokens(query);
  if (queryTokens.isEmpty) return 0;
  var best = 0.0;
  for (final alias in entry.aliases) {
    final aliasTokens = _tokens(alias);
    if (aliasTokens.isEmpty) continue;
    var matched = 0;
    for (final qt in queryTokens) {
      if (aliasTokens.any((at) => _tokenMatches(qt, at))) matched++;
    }
    var score = matched / queryTokens.length;
    // Exact-alias bonus: single-character CJK qualifier tokens
    // （生）/（熟） do not count against exactness, so 鸡蛋（生）
    // ties 炒鸡蛋 on relevance and completeness decides
    // (GY 2026-12-22: 鸡蛋（生） must rank first in-library).
    final effectiveAliasTokens = aliasTokens
        .where(
          (at) => !(at.length == 1 && RegExp(r'[\u4e00-\u9fff]').hasMatch(at)),
        )
        .toList();
    if (matched == queryTokens.length &&
        effectiveAliasTokens.join(' ') == queryTokens.join(' ')) {
      score += 0.2;
    }
    if (score > best) best = score;
  }
  return best;
}

/// Whole-egg foods recorded by the piece (feedback 31): 1 piece is
/// about 50 g edible (M egg). Egg white/yolk/noodles/cake are not
/// whole eggs and stay gram-based.
bool isWholeEggFoodName(String? name) {
  final n = normalizeFoodSearchText(name ?? '');
  if (n.isEmpty) return false;
  const excluded = [
    '蛋清',
    '蛋黄',
    '面条',
    '蛋糕',
    '蛋挞',
    'clara',
    'yema',
    'fideos',
    'noodle',
    'cake',
    'white',
    'yolk',
  ];
  if (excluded.any(n.contains)) return false;
  const markers = [
    '鸡蛋',
    '水煮蛋',
    '煎蛋',
    '炒蛋',
    '茶叶蛋',
    '卤蛋',
    'huevo',
    'huevos',
    'egg',
    'eggs',
  ];
  final tokens = n.split(' ');
  return markers.any(
    (m) => RegExp(r'[\u4e00-\u9fff]').hasMatch(m)
        ? n.contains(m)
        : tokens.contains(m),
  );
}

/// Liquid foods measured by volume (GY 2026-12-26: whole milk offered
/// only grams). Local-library entries all carry mealUnit 'g', so the
/// unit dropdown never offered ml for milk/juice/oil. Name-based like
/// [isWholeEggFoodName] and beverageWaterRatio: exclusion first so
/// cheese/butter/milk powder/watermelon/avocado never read as liquid.
/// Only gates the extra ml/l dropdown options; the stored base stays
/// grams and ml converts at density ~1, labelled an estimate in the
/// sheet. A record already liquid by unit needs no name match.
bool isLiquidFoodName(String? name, [String? brands]) {
  final n = normalizeFoodSearchText('${name ?? ''} ${brands ?? ''}');
  if (n.isEmpty) return false;
  const excluded = [
    // Dairy solids and powders.
    '奶酪', '奶粉', '黄油', '奶油奶酪', '冰淇淋', '酸奶', '炼乳',
    'queso', 'cheese', 'mantequilla', 'butter', 'helado', 'ice cream',
    'yogur', 'yogurt', 'yoghurt', 'en polvo', 'dry milk', 'condensada',
    'condensed',
    // Names containing a liquid word but solid foods.
    '西瓜', '牛油果', '油桃', '红醋栗', '酸黄瓜', '水煮', '荸荠',
    '空心菜', '西洋菜', '蜜瓜', '油浸', '水浸', '罐头',
    'sandia', 'watermelon', 'aguacate', 'avocado', 'nectarina',
    'nectarine', 'grosella', 'currant', 'pepinillo', 'pickles',
    'melon', 'en aceite', 'in oil', 'in water', 'en lata', 'canned',
    'water chestnut', 'watercress', 'water spinach', 'honeydew',
    // Fats that are solid at room temperature, sauces eaten by spoon.
    '猪油', '牛油', '人造黄油', '椰子油', '蛋黄酱', '番茄酱',
    '辣椒酱', '莎莎酱', '蒜泥蛋黄酱',
    'manteca', 'lard', 'sebo', 'tallow', 'margarina', 'margarine',
    'mayonesa', 'mayonnaise', 'ketchup', 'salsa picante', 'hot sauce',
    'salsa de tomate', 'salsa', 'alioli',
  ];
  if (excluded.any(n.contains)) return false;
  const markers = [
    // Chinese: milk/juice/oil/soup/tea/coffee/wine/drinks.
    '牛奶', '山羊奶', '豆浆', '椰子水', '椰奶', '燕麦奶', '杏仁奶',
    '奶茶', '果汁', '橙汁', '苹果汁', '葡萄汁', '蔬菜汁', '柠檬汁',
    '橄榄油', '葵花籽油', '菜籽油', '玉米油', '大豆油', '花生油',
    '芝麻油', '食用油', '植物油', '酱油', '鱼露', '蚝油', '苹果醋',
    '红酒醋', '黑咖啡', '咖啡', '红茶', '绿茶', '茶水', '啤酒',
    '葡萄酒', '红酒', '白酒', '雪利酒', '可乐', '汽水', '苏打水',
    '矿泉水', '饮用水', '蜂蜜', '枫糖浆', '玉米糖浆', '糖浆',
    '淡奶油', '半脂奶油', '酸奶油', '汤', '饮料',
    // Spanish.
    'leche entera', 'leche desnatada', 'leche semidesnatada',
    'leche de cabra', 'bebida de soja', 'agua de coco', 'zumo',
    'aceite de oliva', 'aceite de girasol', 'aceite de colza',
    'aceite de maiz', 'aceite de soja', 'aceite de cacahuete',
    'aceite de sesamo', 'salsa de soja', 'salsa de pescado',
    'salsa de ostras', 'vinagre', 'cafe solo', 'cafe', 'te negro',
    'cerveza', 'vino', 'nata para montar', 'nata ligera', 'nata agria',
    'miel', 'jarabe', 'sopa', 'caldo', 'bebida',
    // English.
    'whole milk', 'skim milk', 'low-fat milk', 'goat milk', 'soy milk',
    'coconut water', 'coconut milk', 'oat milk', 'almond milk',
    'milk tea', 'juice', 'olive oil', 'sunflower oil', 'canola oil',
    'corn oil', 'soybean oil', 'peanut oil', 'sesame oil',
    'soy sauce', 'fish sauce', 'oyster sauce', 'vinegar',
    'black coffee', 'coffee', 'black tea', 'green tea', 'beer',
    'wine', 'cola', 'soda', 'mineral water', 'drinking water',
    'honey', 'maple syrup', 'corn syrup', 'syrup', 'heavy cream',
    'half and half', 'sour cream', 'soup', 'broth', 'beverage',
  ];
  return markers.any(n.contains);
}

/// How a logged amount of a liquid food reads everywhere (GY
/// 2026-12-26 batch A, audit item six): home row, diary, contribution
/// table and the single-food page all take the unit from here, so one
/// milk record never reads 250 g in one place and 250 ml in another.
/// [densityEstimated] is true for gram-based liquids (local-library
/// milk/juice/oil): the stored grams are shown as ml at density ~1
/// and carry the estimate label. A record already liquid by unit is
/// exact ml, no label. Null for solids — exclusions inside
/// [isLiquidFoodName] (cheese/milk powder/yogurt...) stay grams.
typedef LiquidAmountDisplay = ({String unit, bool densityEstimated});

LiquidAmountDisplay? liquidAmountDisplay({
  String? storedUnit,
  String? mealUnit,
  String? name,
  String? brands,
}) {
  const liquidUnits = {'ml', 'l', 'dl', 'cl', 'fl oz', 'fl.oz'};
  final stored = storedUnit?.split('#').first.trim().toLowerCase();
  final meal = mealUnit?.trim().toLowerCase();
  if (liquidUnits.contains(stored) || liquidUnits.contains(meal)) {
    return (unit: 'ml', densityEstimated: false);
  }
  if (isLiquidFoodName(name, brands)) {
    return (unit: 'ml', densityEstimated: true);
  }
  return null;
}

/// "250ml（估算）" / "250ml" / "200g" for a stored intake amount,
/// the one label the diary copy list and the contribution table use.
String intakeAmountLabel({
  required double amount,
  required String storedUnit,
  String? mealUnit,
  String? servingUnit,
  String? servingSize,
  String? name,
  String? brands,
}) {
  String fmtNum(double v) {
    if (v == v.roundToDouble()) return v.toStringAsFixed(0);
    var t = v.toStringAsFixed(2);
    while (t.endsWith('0')) {
      t = t.substring(0, t.length - 1);
    }
    if (t.endsWith('.')) t = t.substring(0, t.length - 1);
    return t;
  }

  // R035 (Astra 19b): a per-dose supplement keeps its dose unit
  // everywhere — 1 tablet reads 1粒/1片， never 1g. Legacy rows
  // (servingSize 1片， unit g) resolve through the same rule as
  // perDoseUnitOf.
  final doseUnit = [servingUnit, mealUnit, storedUnit]
      .map((u) => u?.split('#').first.trim())
      .whereType<String>()
      .where(perDoseUnits.contains)
      .firstOrNull;
  final legacyDose = servingSize == null
      ? null
      : RegExp(r'^\s*1\s*(粒|片|份|胶囊)\s*$').firstMatch(servingSize)?.group(1);
  final dose = doseUnit ?? legacyDose;
  if (dose != null) return '${fmtNum(amount)}$dose';
  final liquid = liquidAmountDisplay(
    storedUnit: storedUnit,
    mealUnit: mealUnit,
    name: name,
    brands: brands,
  );
  final stored = storedUnit.split('#').first.trim().toLowerCase();
  final value = switch (stored) {
    'l' => amount * 1000,
    'dl' => amount * 100,
    'cl' => amount * 10,
    'fl oz' || 'fl.oz' => amount * 29.5735,
    _ => amount,
  };
  final rawUnit = storedUnit.split('#').first.trim().toLowerCase();
  final unit =
      liquid?.unit ?? (const {'g', 'ml'}.contains(rawUnit) ? rawUnit : 'g');
  return '${fmtNum(value)}$unit${liquid?.densityEstimated == true ? '（估算）' : ''}';
}

const double eggPieceGrams = 50;

/// Library entry as a loggable meal. All values declared estimates.
/// fix26.48 (row27): name/brands follow the UI [locale] when given
/// (canonical Chinese when null, e.g. library-original lookup);
/// the code stays `library:<nameZh>` as the stable identity.
MealEntity mealFromFoodLibraryEntry(FoodLibraryEntry entry, {Locale? locale}) {
  final v = entry.nutrientsPer100g;
  double? pick(String id) => v[id];
  final extra = <String, double>{
    for (final e in v.entries)
      if (!_dedicatedIds.contains(e.key)) e.key: e.value,
  };
  final isEgg =
      isWholeEggFoodName(entry.nameZh) || isWholeEggFoodName(entry.nameEs);
  return MealEntity(
    code: 'library:${entry.nameZh}',
    name: locale == null
        ? entry.nameZh
        : uiText(
            locale,
            zh: entry.nameZh,
            hant: entry.nameZh,
            es: entry.nameEs,
            en: entry.nameEn,
          ),
    brands: locale == null
        ? '本地食物库·${entry.ciqualCode == null ? 'USDA SR Legacy 2018-04·${entry.usdaDescription}' : 'Ciqual 2025 #${entry.ciqualCode} ${entry.ciqualNameFr} / USDA 逐营养素'}（估算）'
        : uiText(
            locale,
            zh: '本地食物库·${entry.ciqualCode == null ? 'USDA SR Legacy 2018-04·${entry.usdaDescription}' : 'Ciqual 2025 #${entry.ciqualCode} ${entry.ciqualNameFr} / USDA 逐营养素'}（估算）',
            hant: '本地食物庫·${entry.ciqualCode == null ? 'USDA SR Legacy 2018-04·${entry.usdaDescription}' : 'Ciqual 2025 #${entry.ciqualCode} ${entry.ciqualNameFr} / USDA 逐營養素'}（估算）',
            es: 'Biblioteca local · ${entry.ciqualCode == null ? 'USDA SR Legacy 2018-04 · ${entry.usdaDescription}' : 'Ciqual 2025 #${entry.ciqualCode} ${entry.ciqualNameFr} / USDA por nutriente'} (estimado)',
            en: 'Local food library · ${entry.ciqualCode == null ? 'USDA SR Legacy 2018-04 · ${entry.usdaDescription}' : 'Ciqual 2025 #${entry.ciqualCode} ${entry.ciqualNameFr} / USDA per nutrient'} (estimate)',
          ),
    url: null,
    mealQuantity: '100',
    mealUnit: 'g',
    servingQuantity: isEgg ? eggPieceGrams : null,
    servingUnit: isEgg ? 'g' : null,
    servingSize: isEgg ? '1颗（约50g）' : null,
    nutriments: MealNutrimentsEntity(
      energyKcal100: pick('energy'),
      carbohydrates100: pick('carbohydrates'),
      fat100: pick('fat'),
      proteins100: pick('protein'),
      sugars100: null,
      saturatedFat100: pick('saturatedFat'),
      fiber100: pick('fibre'),
      transFat100: pick('transFat'),
      cholesterol100: pick('cholesterol'),
      sodium100: pick('sodium'),
      potassium100: pick('potassium'),
      magnesium100: pick('magnesium'),
      calcium100: pick('calcium'),
      iron100: pick('iron'),
      zinc100: pick('zinc'),
      phosphorus100: pick('phosphorus'),
      vitaminC100: pick('vitaminC'),
      vitaminD100: pick('vitaminD'),
      vitaminB6100: pick('vitaminB6'),
      vitaminB12100: pick('vitaminB12'),
      niacin100: pick('niacinNE'),
      extraNutrients100: extra.isEmpty ? null : extra,
      estimatedNutrientIds: v.keys.toList(),
    ),
    source: MealSourceEntity.custom,
    // fix26.83: Ciqual-matched entries carry the dual-source code so
    // the search pill reads "Ciqual 2025 / USDA", not USDA alone;
    // USDA-only entries keep the USDA code.
    backendSource: entry.ciqualCode == null
        ? 'local_library'
        : 'local_library_ciqual',
    detailed: true,
  );
}

const _dedicatedIds = {
  'energy',
  'carbohydrates',
  'fat',
  'protein',
  'saturatedFat',
  'fibre',
  'transFat',
  'cholesterol',
  'sodium',
  'potassium',
  'magnesium',
  'calcium',
  'iron',
  'zinc',
  'phosphorus',
  'vitaminC',
  'vitaminD',
  'vitaminB6',
  'vitaminB12',
  'niacinNE',
};

/// Default-form tier for a generic-name search (GY 2026-12-22 22:46):
/// searching 燕麦/牛奶 means the base form （燕麦片/全脂牛奶）, not a
/// processed variant （燕麦粥/低脂牛奶） that merely has more filled
/// nutrients. 3 = exact generic name, 2 = base form （生/原味/全脂/
/// 干品， raw/plain/whole/entera), 1 = neutral, 0 = processed form
/// （粥/低脂/脱脂/调味/熟， cooked/low-fat/skim/gachas). When the
/// query itself names a form （低脂牛奶/燕麦粥）, no tier applies and
/// relevance alone decides.
int defaultFormTier(FoodLibraryEntry entry, String query) {
  const baseMarkers = [
    '（生）',
    '（干）',
    '原味',
    '全脂',
    'crudo',
    'cruda',
    'entera',
    'entero',
    'raw',
    'plain',
    'whole',
  ];
  const processedMarkers = [
    '（熟）',
    '低脂',
    '脱脂',
    '半脱脂',
    '调味',
    '风味',
    '罐头',
    '即食',
    '速食',
    '粥',
    '面条',
    '蛋糕',
    'semidesnatada',
    'desnatada',
    'gachas',
    'barrita',
    'granola',
    'cooked',
    'lowfat',
    'low fat',
    'skim',
    'flavored',
    'flavoured',
    'instant',
  ];
  final q = normalizeFoodSearchText(query);
  bool queryNamesForm(String marker) =>
      q.contains(normalizeFoodSearchText(marker));
  if (baseMarkers.any(queryNamesForm) || processedMarkers.any(queryNamesForm)) {
    return 1;
  }
  if (normalizeFoodSearchText(entry.nameZh) == q) return 3;
  final names = entry.aliases.map(normalizeFoodSearchText).join(' | ');
  final rawNames = entry.aliases.join(' | ');
  bool has(String marker) =>
      rawNames.contains(marker) ||
      names.contains(normalizeFoodSearchText(marker));
  if (processedMarkers.any(has)) return 0;
  if (baseMarkers.any(has)) return 2;
  return 1;
}

/// Ranked local-library results for [query] (best first, capped).
List<MealEntity> searchLocalFoodLibrary(
  String query, {
  int limit = 10,
  Locale? locale,
}) {
  if (query.trim().length < 2) return const [];
  final scored = <(double, FoodLibraryEntry)>[];
  for (final entry in foodLibraryPhaseA) {
    final score = foodLibraryMatchScore(entry, query);
    if (score > 0) scored.add((score, entry));
  }
  // Relevance first; within equal relevance the default/base form
  // before processed variants (GY 2026-12-22 22:46: 燕麦->燕麦片 not
  // 燕麦粥， 牛奶->全脂牛奶 not 低脂牛奶）; completeness (most filled
  // nutrients) decides within the same form tier.
  scored.sort((a, b) {
    final byScore = b.$1.compareTo(a.$1);
    if (byScore != 0) return byScore;
    final byForm = defaultFormTier(
      b.$2,
      query,
    ).compareTo(defaultFormTier(a.$2, query));
    if (byForm != 0) return byForm;
    // Completeness = filled non-zero nutrients, same definition as
    // mealNutrientCompleteness (a field present but 0 is not data).
    int filled(FoodLibraryEntry e) =>
        e.nutrientsPer100g.values.where((v) => v != 0).length;
    return filled(b.$2).compareTo(filled(a.$2));
  });
  return [
    for (final s in scored.take(limit))
      mealFromFoodLibraryEntry(s.$2, locale: locale),
  ];
}

/// True when a search result carries no usable nutrition at all
/// (feedback 30: 0 kcal and every macro 0/absent). Such entries
/// are labelled in results, ranked after complete entries, and
/// warned about before adding — logging one as-is records a
/// silent zero day.
bool mealHasNoNutritionData(MealEntity meal) {
  final n = meal.nutriments;
  bool empty(double? v) => v == null || v == 0;
  if (!empty(n.energyKcal100) ||
      !empty(n.carbohydrates100) ||
      !empty(n.fat100) ||
      !empty(n.proteins100)) {
    return false;
  }
  // Supplement false alarm (BUILD-14 P1-B): a supplement carrying
  // only micronutrients (extra map / micro slots, zero macros) is
  // real data, not an empty entry. Any non-zero nutrient value
  // anywhere counts.
  final slots = <double?>[
    n.sugars100,
    n.saturatedFat100,
    n.fiber100,
    n.monounsaturatedFat100,
    n.polyunsaturatedFat100,
    n.transFat100,
    n.cholesterol100,
    n.sodium100,
    n.salt100,
    n.potassium100,
    n.magnesium100,
    n.calcium100,
    n.iron100,
    n.zinc100,
    n.phosphorus100,
    n.vitaminA100,
    n.vitaminC100,
    n.vitaminD100,
    n.vitaminB6100,
    n.vitaminB12100,
    n.niacin100,
    n.dryResidue100,
    n.bicarbonate100,
    n.chloride100,
  ];
  if (slots.any((v) => !empty(v))) return false;
  return !(n.extraNutrients100?.values.any((v) => v != 0) ?? false);
}

/// Number of filled nutrient fields (dedicated slots + extra map).
int mealNutrientCompleteness(MealEntity meal) {
  final n = meal.nutriments;
  final slots = <double?>[
    n.energyKcal100,
    n.carbohydrates100,
    n.fat100,
    n.proteins100,
    n.sugars100,
    n.saturatedFat100,
    n.fiber100,
    n.transFat100,
    n.cholesterol100,
    n.sodium100,
    n.potassium100,
    n.magnesium100,
    n.calcium100,
    n.iron100,
    n.zinc100,
    n.phosphorus100,
    n.vitaminC100,
    n.vitaminD100,
    n.vitaminB6100,
    n.vitaminB12100,
    n.niacin100,
  ];
  return slots.where((v) => v != null && v != 0).length +
      (n.extraNutrients100?.values.where((v) => v != 0).length ?? 0);
}

/// Most complete data first (GY 2026-12-22): sort by filled
/// nutrient count descending, stable for ties; all-empty last.
List<MealEntity> rankCompleteMealsFirst(List<MealEntity> meals) {
  final indexed = meals.asMap().entries.toList();
  indexed.sort((a, b) {
    final byCompleteness = mealNutrientCompleteness(
      b.value,
    ).compareTo(mealNutrientCompleteness(a.value));
    if (byCompleteness != 0) return byCompleteness;
    return a.key.compareTo(b.key);
  });
  return [for (final e in indexed) e.value];
}

/// Whether a user's own meal (custom template / recipe / logged copy)
/// answers [query], bridging languages through the food library's
/// trilingual aliases (GY 2026-12-22): his manually supplemented egg is
/// named "Huevos", so a search for 鸡蛋 never contained it and the food
/// looked lost. Direct name/brand match first; otherwise the meal
/// matches when one library entry matches both the query and the meal's
/// name (鸡蛋 <-> 鸡蛋（生）/huevo crudo <-> Huevos).
bool mealMatchesFoodQuery(MealEntity meal, String query) {
  final q = normalizeFoodSearchText(query);
  if (q.isEmpty) return false;
  final name = normalizeFoodSearchText(meal.name ?? '');
  final brands = normalizeFoodSearchText(meal.brands ?? '');
  if (name.contains(q) || brands.contains(q)) return true;
  if (name.isEmpty) return false;
  for (final entry in foodLibraryPhaseA) {
    // Both sides must fully match (>= 1.0): a partial score let
    // unrelated own foods bridge in via 生/de (GY 2026-12-22).
    if (foodLibraryMatchScore(entry, query) >= 1.0 &&
        foodLibraryMatchScore(entry, meal.name ?? '') >= 1.0) {
      return true;
    }
  }
  return false;
}

/// A meal the user made themselves (custom template or recipe), as
/// opposed to a local-library entry (also source=custom, code
/// 'library:…') or a remote product.
bool isOwnCustomMeal(MealEntity meal) =>
    (meal.source == MealSourceEntity.custom ||
        meal.source == MealSourceEntity.recipe) &&
    !(meal.code?.startsWith('library:') ?? false);

/// The library original behind a `library:<name>` code, or null when
/// the library no longer carries that entry. Exact-name lookup, not
/// a search: a search's top-10 cut must not make an original look
/// missing (or a copy look like the original).
MealEntity? libraryOriginalForCode(String code) {
  if (!code.startsWith('library:')) return null;
  final name = code.substring('library:'.length);
  for (final entry in foodLibraryPhaseA) {
    if (entry.nameZh == name) return mealFromFoodLibraryEntry(entry);
  }
  return null;
}

/// True when a library-coded [meal] differs from the library
/// [original] in anything the user could have edited: name/brands,
/// serving, any nutrient value (null vs 0 counts — clearing a wrong
/// field is an edit), the extra-nutrient map, or the estimated
/// marks. Audit 2026-12-22 §1: the old rescue compared completeness
/// only, so a copy that merely corrected a value, dropped a wrong
/// field or changed a mark (completeness equal or lower) was
/// swallowed by search and had no delete entry. An unedited copy
/// (a history/favourite snapshot of the original itself) compares
/// equal on every field and still deduplicates away.
bool isModifiedLibraryCopy(MealEntity meal, MealEntity original) {
  // fix26.48 (row27): a copy logged under a Spanish/English UI
  // carries the localised name/brands; that is not an edit.
  final entry = () {
    final code = original.code ?? '';
    if (!code.startsWith('library:')) return null;
    final zh = code.substring('library:'.length);
    for (final e in foodLibraryPhaseA) {
      if (e.nameZh == zh) return e;
    }
    return null;
  }();
  final nameVariants = {
    original.name,
    if (entry != null) ...[entry.nameZh, entry.nameEs, entry.nameEn],
  };
  final brandVariants = {
    original.brands,
    if (entry != null) ...[
      // Current dual-source brands in every UI locale (fix26.82),
      // generated by the same code path that stamps new copies.
      for (final locale in const [
        Locale('zh'),
        Locale('zh', 'TW'),
        Locale('es'),
        Locale('en'),
      ])
        mealFromFoodLibraryEntry(entry, locale: locale).brands,
      // Legacy USDA-only brands on pre-fix26.82 snapshots: an old
      // unedited copy must still deduplicate, not look edited.
      '本地食物库·USDA SR Legacy 2018-04·${entry.usdaDescription}（估算）',
      '本地食物庫·USDA SR Legacy 2018-04·${entry.usdaDescription}（估算）',
      'Biblioteca local · USDA SR Legacy 2018-04 · '
          '${entry.usdaDescription} (estimado)',
      'Local food library · USDA SR Legacy 2018-04 · '
          '${entry.usdaDescription} (estimate)',
    ],
  };
  if (!nameVariants.contains(meal.name) ||
      !brandVariants.contains(meal.brands) ||
      meal.thumbnailImageUrl != original.thumbnailImageUrl ||
      meal.mainImageUrl != original.mainImageUrl ||
      meal.url != original.url ||
      meal.mealQuantity != original.mealQuantity ||
      meal.mealUnit != original.mealUnit ||
      meal.servingQuantity != original.servingQuantity ||
      meal.servingUnit != original.servingUnit ||
      meal.servingSize != original.servingSize) {
    return true;
  }
  final a = meal.nutriments;
  final b = original.nutriments;
  final slotsA = <double?>[
    a.energyKcal100,
    a.carbohydrates100,
    a.fat100,
    a.proteins100,
    a.sugars100,
    a.saturatedFat100,
    a.fiber100,
    a.monounsaturatedFat100,
    a.polyunsaturatedFat100,
    a.transFat100,
    a.cholesterol100,
    a.sodium100,
    a.salt100,
    a.potassium100,
    a.magnesium100,
    a.calcium100,
    a.iron100,
    a.zinc100,
    a.phosphorus100,
    a.vitaminA100,
    a.vitaminC100,
    a.vitaminD100,
    a.vitaminB6100,
    a.vitaminB12100,
    a.niacin100,
    a.dryResidue100,
    a.bicarbonate100,
    a.chloride100,
  ];
  final slotsB = <double?>[
    b.energyKcal100,
    b.carbohydrates100,
    b.fat100,
    b.proteins100,
    b.sugars100,
    b.saturatedFat100,
    b.fiber100,
    b.monounsaturatedFat100,
    b.polyunsaturatedFat100,
    b.transFat100,
    b.cholesterol100,
    b.sodium100,
    b.salt100,
    b.potassium100,
    b.magnesium100,
    b.calcium100,
    b.iron100,
    b.zinc100,
    b.phosphorus100,
    b.vitaminA100,
    b.vitaminC100,
    b.vitaminD100,
    b.vitaminB6100,
    b.vitaminB12100,
    b.niacin100,
    b.dryResidue100,
    b.bicarbonate100,
    b.chloride100,
  ];
  for (var i = 0; i < slotsA.length; i++) {
    if (slotsA[i] != slotsB[i]) return true;
  }
  final extraA = a.extraNutrients100 ?? const <String, double>{};
  final extraB = b.extraNutrients100 ?? const <String, double>{};
  if (extraA.length != extraB.length) return true;
  for (final e in extraA.entries) {
    if (extraB[e.key] != e.value) return true;
  }
  final marksA = (a.estimatedNutrientIds ?? const <String>[]).toSet();
  final marksB = (b.estimatedNutrientIds ?? const <String>[]).toSet();
  return marksA.length != marksB.length || !marksA.containsAll(marksB);
}

/// Origin badge for search results (GY 2026-12-22 23:25: own vs
/// library must be obvious at a glance). '我的' for the user's own
/// entries — including a library copy saved before the
/// edit-mints-new-identity fix (library code, but modified against
/// the library original at any completeness, audit §1) — '食物库'
/// for library originals and their unedited snapshots, null for
/// remote products (they carry their database chip already).
String? mealOriginBadge(MealEntity meal) {
  final code = meal.code ?? '';
  if (code.startsWith('library:')) {
    final original = libraryOriginalForCode(code);
    // The library no longer carries this entry, so a library-coded
    // meal can only be the user's surviving copy.
    if (original == null) return '我的';
    return isModifiedLibraryCopy(meal, original) ? '我的' : '食物库';
  }
  if (isOwnCustomMeal(meal)) return '我的';
  return null;
}

/// Whether [meal] is the user's own entry and so carries the delete
/// menu. The card still verifies a template/recipe actually exists
/// before offering deletion: a snapshot-only own entry (history or
/// favourite, template already gone) is explicitly not deletable
/// there instead of fake-deleting (audit 2026-12-22 §8).
bool isDeletableOwnMeal(MealEntity meal) => mealOriginBadge(meal) == '我的';

/// Search-result order (GY 2026-12-22, delivery gate 22:28): the
/// first result must be the most complete and accurate one. Own foods
/// lead only when their best entry is clean (no impossible per-100
/// values) and at least as complete as the library's best; a dirty or
/// sparse own entry (the el granjero Huevos) must not outrank the
/// library's 鸡蛋（生）. Dirty own entries sink below the library.
List<MealEntity> ownMealsFirst({
  required List<MealEntity> candidates,
  required List<MealEntity> library,
}) {
  // Rescue (GY 2026-12-22 23:21; audit §1): a copy saved before the
  // edit-mints-new-identity fix still carries the library code in
  // the custom box. Candidates only ever hold library-coded meals
  // from the custom box / intake history, never the library itself
  // (that is [library]); one modified against the library original
  // — supplemented, corrected, field dropped or mark changed, at
  // ANY completeness — is the user's version and counts as own,
  // with the original kept beside it. An unedited history copy
  // stays a duplicate and drops.
  bool isRescuedLibraryCopy(MealEntity m) {
    if (!(m.code?.startsWith('library:') ?? false)) return false;
    final original =
        library.where((l) => l.code == m.code).firstOrNull ??
        libraryOriginalForCode(m.code!);
    if (original == null) return true;
    return isModifiedLibraryCopy(m, original);
  }

  bool isOwn(MealEntity m) => isOwnCustomMeal(m) || isRescuedLibraryCopy(m);
  final seen = <String>{};
  bool freshOwn(MealEntity m) =>
      seen.add('own:${m.source.name}:${m.code ?? m.name ?? ''}');
  bool freshLib(MealEntity m) =>
      seen.add('lib:${m.source.name}:${m.code ?? m.name ?? ''}');
  bool freshRest(MealEntity m) =>
      seen.add('${m.source.name}:${m.code ?? m.name ?? ''}');
  final own = candidates.where(isOwn).where(freshOwn).toList();
  final lib = library.where(freshLib).toList();
  // Unedited library-coded history copies duplicate the library
  // original below; only modified ones (rescued above) show.
  final rest = candidates
      .where((m) => !isOwn(m))
      .where((m) => !(m.code?.startsWith('library:') ?? false))
      .where(freshRest)
      .toList();
  bool dirty(MealEntity m) =>
      impossiblePer100Violations(m.nutriments).isNotEmpty;
  final cleanOwn = rankCompleteMealsFirst(own.where((m) => !dirty(m)).toList());
  final dirtyOwn = rankCompleteMealsFirst(own.where(dirty).toList());
  final libraryBest = lib.isEmpty ? 0 : mealNutrientCompleteness(lib.first);
  // GY 2026-12-24 residual: the user's own EDITED version of a
  // library entry tops that entry even when the edit left it less
  // complete than the original (a corrected value, a dropped wrong
  // field) — editing mints a fresh identity under the same name, or
  // the rescued copy still carries the library code. A merely
  // sparse/dirty own food that is not an edit of a result here
  // (the el granjero Huevos) still does not outrank the library,
  // and library-internal form-priority order is untouched.
  final libraryNames = {
    for (final l in lib) normalizeFoodSearchText(l.name ?? ''),
  };
  bool isEditedVersionOfResult(MealEntity m) =>
      isRescuedLibraryCopy(m) ||
      libraryNames.contains(normalizeFoodSearchText(m.name ?? ''));
  final ownLeads =
      cleanOwn.isNotEmpty &&
      (mealNutrientCompleteness(cleanOwn.first) >= libraryBest ||
          cleanOwn.any(isEditedVersionOfResult));
  return [
    if (ownLeads) ...cleanOwn,
    ...lib,
    if (!ownLeads) ...cleanOwn,
    ...dirtyOwn,
    ...rankCompleteMealsFirst(rest),
  ];
}
