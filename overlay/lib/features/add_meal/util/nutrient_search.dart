import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/core/utils/calc/food_library.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';

/// Search BY nutrient (GY 2026-12-27, BUILD-13): an independent
/// entry, never mixed into food-name search. The user types a
/// nutrient name (Chinese / English / Spanish aliases), picks the
/// nutrient, and library foods rank by nutrient density per
/// 100 kcal; cards show the per-100g content. Library values are
/// estimates and are labelled as such. Nutrients the 387-food
/// library does not carry (added sugars, selenium, iodine,
/// folate, caffeine, alcohol, contaminants…) get an explicit
/// empty state — no invented ranking.
class NutrientSearchEntry {
  final String nutrientId;
  final List<String> aliases;
  const NutrientSearchEntry(this.nutrientId, this.aliases);
}

/// Extra synonyms beyond the zh/en/es display names.
const Map<String, List<String>> _extraAliases = {
  'protein': ['蛋白', 'proteina', 'proteína'],
  'fibre': ['纤维', '膳食纤维', 'fibra', 'fiber'],
  'sodium': ['盐', '钠盐', 'sal', 'salt'],
  'addedSugars': ['添加糖', '游离糖', 'azucar anadido', 'added sugar'],
  'saturatedFat': ['饱和脂肪', '饱和脂肪酸', 'grasa saturada'],
  'vitaminC': ['维c', '维生素c', 'vitamina c', 'ascorbic'],
  'vitaminD': ['维d', '维生素d', 'vitamina d'],
  'vitaminB12': ['b12', '钴胺素', 'cobalamina'],
  'folateDFE': ['叶酸', 'folato', 'folate', 'dfe'],
  'folicAcidSynthetic': ['合成叶酸', 'acido folico', 'folic acid'],
  'omega3EpaDha': ['omega3', 'omega-3', 'epa', 'dha', '鱼油'],
  'alphaLinolenicAcid': ['ala', '亚麻酸'],
  'linoleicAcid': ['la', '亚油酸'],
  'iron': ['铁质', 'hierro'],
  'calcium': ['钙质', 'calcio'],
  'potassium': ['钾质', 'potasio'],
  'magnesium': ['镁质', 'magnesio'],
  'selenium': ['硒元素', 'selenio'],
  'iodine': ['碘元素', 'yodo'],
  'caffeine': ['咖啡因', 'cafeina', 'cafeína'],
  'alcohol': ['酒精', '乙醇', 'etanol', 'ethanol'],
  'cholesterol': ['胆固醇', 'colesterol'],
  'water': ['水分', 'agua'],
  'energy': ['能量', '热量', '卡路里', 'calorias', 'calories', 'kcal'],
  'carbohydrates': ['碳水', '碳水化合物', 'carbohidratos', 'carbs'],
  'fat': ['脂肪', 'grasa'],
  'zinc': ['锌元素'],
  'vitaminA': ['维a'],
  'vitaminAPreformed': ['维a', '维生素a', '视黄醇', 'retinol'],
  'vitaminE': ['维e', '维生素e', '生育酚', 'tocoferol'],
  'vitaminK1': ['维k', '维生素k', '叶绿醌', 'filoquinona'],
  'niacinNE': ['烟酸', '维生素b3', 'b3', 'niacina'],
  'vitaminB1': ['b1', '硫胺素', 'tiamina'],
  'vitaminB2': ['b2', '核黄素', 'riboflavina'],
  'vitaminB6': ['b6', '吡哆醇', 'piridoxina'],
  'pantothenicAcid': ['b5', '泛酸'],
  'biotin': ['b7', '生物素', 'biotina'],
  'choline': ['胆碱', 'colina'],
  'fluoride': ['氟化物', 'fluor', 'flúor'],
  'chromium': ['铬元素', 'cromo'],
  'chloride': ['氯', 'cloruro'],
};

String _normalize(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r'[\s\-_/()（）]'), '')
    .replaceAll('á', 'a')
    .replaceAll('é', 'e')
    .replaceAll('í', 'i')
    .replaceAll('ó', 'o')
    .replaceAll('ú', 'u')
    .replaceAll('ñ', 'n');

/// Full nutrient dictionary: every catalog nutrient with its
/// Chinese, English and Spanish names plus synonyms.
List<NutrientSearchEntry> nutrientSearchDictionary() {
  final entries = <NutrientSearchEntry>[];
  for (final def in nutrientFieldCatalog) {
    final aliases = <String>{
      def.labelZh,
      budgetNutrientNamesZh[def.id] ?? def.id,
      budgetNutrientNamesEn[def.id] ?? def.id,
      budgetNutrientNamesEs[def.id] ?? def.id,
      def.id,
      ...?_extraAliases[def.id],
    };
    entries.add(NutrientSearchEntry(def.id, aliases.toList()));
  }
  return entries;
}

/// Nutrients whose name matches [query] (substring on normalized
/// aliases). Empty query returns the whole dictionary.
List<NutrientSearchEntry> searchNutrientsByName(String query) {
  final q = _normalize(query.trim());
  final all = nutrientSearchDictionary();
  if (q.isEmpty) return all;
  return [
    for (final e in all)
      if (e.aliases.any((a) => _normalize(a).contains(q))) e,
  ];
}

/// One library food ranked for a nutrient.
class NutrientDensityRow {
  final FoodLibraryEntry entry;

  /// Content per 100g in the canonical unit.
  final double per100g;

  /// Content per 100 kcal (the ranking key).
  final double per100Kcal;

  const NutrientDensityRow(this.entry, this.per100g, this.per100Kcal);
}

/// Library foods carrying [nutrientId], ranked by density per
/// 100 kcal descending. Foods without the value, or without a
/// positive energy value to normalize by, are excluded — never
/// treated as zero. Empty result = library has no data for this
/// nutrient (explicit empty state in the UI).
List<NutrientDensityRow> libraryFoodsByNutrientDensity(
  String nutrientId, {
  int limit = 50,
}) {
  final rows = <NutrientDensityRow>[];
  for (final entry in foodLibraryPhaseA) {
    final value = entry.nutrientsPer100g[nutrientId];
    final energy = entry.nutrientsPer100g['energy'];
    if (value == null || energy == null || energy <= 0) continue;
    if (!value.isFinite || value <= 0) continue;
    rows.add(
      NutrientDensityRow(entry, value, value / energy * 100),
    );
  }
  rows.sort((a, b) => b.per100Kcal.compareTo(a.per100Kcal));
  return rows.take(limit).toList();
}

/// Whether the library carries any value for [nutrientId].
bool libraryHasNutrient(String nutrientId) =>
    foodLibraryPhaseA.any((e) => e.nutrientsPer100g.containsKey(nutrientId));

String nutrientUnit(String nutrientId) =>
    NutrientUnits.canonical[nutrientId] ?? '';
