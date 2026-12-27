import 'dart:ui' show Locale;

import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';

/// Locale-aware row labels for the 1-7 budget panels (BUILD-13).
///
/// The panel header branched zh/es/en since BUILD-12, but every
/// row (nutrient name, source scope, percent label) was still
/// Chinese-only — an English or Spanish user saw a Chinese table
/// under a translated title. This layer covers the row surface:
/// nutrient names, scope, percent-of-bound wording and status.
/// Detail notes (engine `note` strings, estimate source breakdowns,
/// official-info text) remain Chinese l10n debt, reported as such.
///
/// Traditional Chinese uses its own name map where glyphs differ;
/// scope/status wording follows the same split.
bool isTraditionalChinese(Locale locale) =>
    locale.languageCode == 'zh' &&
    (locale.scriptCode == 'Hant' ||
        const {'TW', 'HK', 'MO'}.contains(locale.countryCode));

const Map<String, String> budgetNutrientNamesEn = {
  'energy': 'Total energy',
  'protein': 'Protein',
  'fat': 'Total fat',
  'saturatedFat': 'Saturated fat',
  'transFat': 'Trans fat',
  'carbohydrates': 'Carbohydrates',
  'addedSugars': 'Added sugars',
  'fibre': 'Dietary fibre',
  'linoleicAcid': 'Linoleic acid',
  'alphaLinolenicAcid': 'α-Linolenic acid',
  'omega3EpaDha': 'Omega-3 (EPA+DHA)',
  'water': 'Water (total, incl. food)',
  'salt': 'Salt',
  'sodium': 'Sodium',
  'potassium': 'Potassium',
  'calcium': 'Calcium',
  'iron': 'Iron',
  'magnesium': 'Magnesium',
  'zinc': 'Zinc',
  'copper': 'Copper',
  'manganese': 'Manganese',
  'molybdenum': 'Molybdenum',
  'phosphorus': 'Phosphorus',
  'cholesterol': 'Cholesterol',
  'caffeine': 'Caffeine',
  'alcohol': 'Alcohol',
  'vitaminAPreformed': 'Vitamin A (preformed)',
  'carotenoids': 'Carotenoids',
  'vitaminC': 'Vitamin C',
  'vitaminD': 'Vitamin D (D2+D3)',
  'vitaminD2': 'Vitamin D2',
  'vitaminD3': 'Vitamin D3',
  'vitaminK2': 'Vitamin K2',
  'vitaminE': 'Vitamin E',
  'vitaminK1': 'Vitamin K1',
  'vitaminB1': 'Vitamin B1',
  'vitaminB2': 'Vitamin B2',
  'vitaminB6': 'Vitamin B6',
  'vitaminB12': 'Vitamin B12',
  'niacinNE': 'Niacin (NE)',
  'nicotinamide': 'Nicotinamide',
  'nicotinicAcid': 'Nicotinic acid',
  'pantothenicAcid': 'Pantothenic acid',
  'biotin': 'Biotin',
  'folateDFE': 'Folate (DFE)',
  'folicAcidSynthetic': 'Synthetic folic acid',
  'choline': 'Choline',
  'iodine': 'Iodine',
  'selenium': 'Selenium',
  'fluoride': 'Fluoride',
  'chromium': 'Chromium',
  'methylmercury': 'Methylmercury',
  'cadmium': 'Cadmium',
  'inorganicArsenic': 'Inorganic arsenic',
  'lead': 'Lead',
  'acrylamide': 'Acrylamide',
  'polycyclicAromaticHydrocarbons': 'PAH',
  'nitrite': 'Nitrite',
  'sulfite': 'Sulfite',
  'dryResidue': 'Dry residue',
  'bicarbonate': 'Bicarbonate',
  'chloride': 'Chloride',
};

const Map<String, String> budgetNutrientNamesEs = {
  'energy': 'Energía total',
  'protein': 'Proteínas',
  'fat': 'Grasa total',
  'saturatedFat': 'Grasas saturadas',
  'transFat': 'Grasas trans',
  'carbohydrates': 'Carbohidratos',
  'addedSugars': 'Azúcares añadidos',
  'fibre': 'Fibra alimentaria',
  'linoleicAcid': 'Ácido linoleico',
  'alphaLinolenicAcid': 'Ácido α-linolénico',
  'omega3EpaDha': 'Omega-3 (EPA+DHA)',
  'water': 'Agua (total, incl. alimentos)',
  'salt': 'Sal',
  'sodium': 'Sodio',
  'potassium': 'Potasio',
  'calcium': 'Calcio',
  'iron': 'Hierro',
  'magnesium': 'Magnesio',
  'zinc': 'Zinc',
  'copper': 'Cobre',
  'manganese': 'Manganeso',
  'molybdenum': 'Molibdeno',
  'phosphorus': 'Fósforo',
  'cholesterol': 'Colesterol',
  'caffeine': 'Cafeína',
  'alcohol': 'Alcohol',
  'vitaminAPreformed': 'Vitamina A (preformada)',
  'carotenoids': 'Carotenoides',
  'vitaminC': 'Vitamina C',
  'vitaminD': 'Vitamina D (D2+D3)',
  'vitaminD2': 'Vitamina D2',
  'vitaminD3': 'Vitamina D3',
  'vitaminK2': 'Vitamina K2',
  'vitaminE': 'Vitamina E',
  'vitaminK1': 'Vitamina K1',
  'vitaminB1': 'Vitamina B1',
  'vitaminB2': 'Vitamina B2',
  'vitaminB6': 'Vitamina B6',
  'vitaminB12': 'Vitamina B12',
  'niacinNE': 'Niacina (NE)',
  'nicotinamide': 'Nicotinamida',
  'nicotinicAcid': 'Ácido nicotínico',
  'pantothenicAcid': 'Ácido pantoténico',
  'biotin': 'Biotina',
  'folateDFE': 'Folato (DFE)',
  'folicAcidSynthetic': 'Ácido fólico sintético',
  'choline': 'Colina',
  'iodine': 'Yodo',
  'selenium': 'Selenio',
  'fluoride': 'Flúor',
  'chromium': 'Cromo',
  'methylmercury': 'Metilmercurio',
  'cadmium': 'Cadmio',
  'inorganicArsenic': 'Arsénico inorgánico',
  'lead': 'Plomo',
  'acrylamide': 'Acrilamida',
  'polycyclicAromaticHydrocarbons': 'HAP',
  'nitrite': 'Nitrito',
  'sulfite': 'Sulfito',
  'dryResidue': 'Residuo seco',
  'bicarbonate': 'Bicarbonato',
  'chloride': 'Cloruro',
};

/// Traditional-Chinese overrides where glyphs differ from the
/// Simplified map; ids not listed read identically in both.
const Map<String, String> budgetNutrientNamesHant = {
  'energy': '總能量',
  'protein': '蛋白質',
  'fat': '總脂肪',
  'saturatedFat': '飽和脂肪',
  'transFat': '反式脂肪',
  'fibre': '膳食纖維',
  'linoleicAcid': '亞油酸',
  'alphaLinolenicAcid': 'α-亞麻酸',
  'water': '水（總水，含食物水分）',
  'salt': '鹽',
  'sodium': '鈉',
  'potassium': '鉀',
  'calcium': '鈣',
  'iron': '鐵',
  'magnesium': '鎂',
  'zinc': '鋅',
  'manganese': '錳',
  'molybdenum': '鉬',
  'cholesterol': '膽固醇',
  'vitaminAPreformed': '維生素A（預製）',
  'carotenoids': '類胡蘿蔔素',
  'vitaminC': '維生素C',
  'vitaminD': '維生素D（D2+D3等值）',
  'vitaminD2': '維生素D2',
  'vitaminD3': '維生素D3',
  'vitaminK2': '維生素K2',
  'vitaminE': '維生素E',
  'vitaminK1': '維生素K1',
  'vitaminB1': '維生素B1',
  'vitaminB2': '維生素B2',
  'vitaminB6': '維生素B6',
  'vitaminB12': '維生素B12',
  'niacinNE': '菸鹼酸（NE）',
  'nicotinamide': '菸鹼醯胺',
  'nicotinicAcid': '菸鹼酸',
  'pantothenicAcid': '泛酸',
  'folateDFE': '葉酸（DFE）',
  'folicAcidSynthetic': '合成葉酸',
  'choline': '膽鹼',
  'chromium': '鉻',
  'cadmium': '鎘',
  'inorganicArsenic': '無機砷',
  'lead': '鉛',
  'acrylamide': '丙烯醯胺',
  'polycyclicAromaticHydrocarbons': '多環芳烴',
  'nitrite': '亞硝酸鹽',
  'sulfite': '亞硫酸鹽',
  'dryResidue': '乾殘渣',
  'bicarbonate': '碳酸氫鹽',
};

String budgetNutrientName(Locale locale, String nutrientId) {
  if (locale.languageCode == 'zh') {
    if (isTraditionalChinese(locale)) {
      return budgetNutrientNamesHant[nutrientId] ??
          budgetNutrientNamesZh[nutrientId] ??
          nutrientId;
    }
    return budgetNutrientNamesZh[nutrientId] ?? nutrientId;
  }
  if (locale.languageCode == 'es') {
    return budgetNutrientNamesEs[nutrientId] ?? nutrientId;
  }
  return budgetNutrientNamesEn[nutrientId] ?? nutrientId;
}

String budgetScopeLabel(Locale locale, SourceScope scope) {
  if (locale.languageCode == 'zh') {
    if (!isTraditionalChinese(locale)) return budgetScopeLabelZh(scope);
    return switch (scope) {
      SourceScope.allSources => '各來源合計',
      SourceScope.foodOnly => '食物端',
      SourceScope.supplementOnly => '補劑端',
      SourceScope.supplementAndFortified => '補劑+強化食品',
    };
  }
  if (locale.languageCode == 'es') {
    return switch (scope) {
      SourceScope.allSources => 'todas las fuentes',
      SourceScope.foodOnly => 'alimentos',
      SourceScope.supplementOnly => 'suplementos',
      SourceScope.supplementAndFortified => 'suplementos+fortificados',
    };
  }
  return switch (scope) {
    SourceScope.allSources => 'all sources',
    SourceScope.foodOnly => 'food',
    SourceScope.supplementOnly => 'supplements',
    SourceScope.supplementAndFortified => 'supplements+fortified',
  };
}

/// Percent-of-bound qualifier shown before the percentage.
String budgetPercentLabel(Locale locale, NutrientResult r) {
  final kind = r.upperBudget == null
      ? 'target'
      : (r.lowerBudget != null && !r.pureUpperLimit)
      ? 'rangeTop'
      : r.upperStrength == BudgetStrength.official
      ? 'limit'
      : 'referenceLimit';
  if (locale.languageCode == 'zh') {
    if (!isTraditionalChinese(locale)) {
      return switch (kind) {
        'target' => '达推荐量',
        'rangeTop' => '占区间上限',
        'limit' => '占上限',
        _ => '占参考上限',
      };
    }
    return switch (kind) {
      'target' => '達推薦量',
      'rangeTop' => '占區間上限',
      'limit' => '占上限',
      _ => '占參考上限',
    };
  }
  if (locale.languageCode == 'es') {
    return switch (kind) {
      'target' => 'del objetivo',
      'rangeTop' => 'del tope del rango',
      'limit' => 'del límite',
      _ => 'del límite de referencia',
    };
  }
  return switch (kind) {
    'target' => 'of target',
    'rangeTop' => 'of range top',
    'limit' => 'of limit',
    _ => 'of reference limit',
  };
}
