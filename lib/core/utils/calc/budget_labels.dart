import 'dart:ui' show Locale;

import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/l10n/hant_convert.dart';
import 'package:opennutritracker/core/utils/calc/food_library.dart';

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
  'monounsaturatedFat': 'Monounsaturated fat',
  'polyunsaturatedFat': 'Polyunsaturated fat',
  'transFat': 'Trans fat',
  'carbohydrates': 'Carbohydrates',
  'sugars': 'Total sugars',
  'addedSugars': 'Free sugars (known lower bound)',
  'freeSugars': 'Free sugars (reported)',
  'supplementalDha': 'Supplemental DHA (safe level, not UL)',
  'vitaminATotalRE': 'Vitamin A total activity (preformed + beta-carotene/6)',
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
  'phosphatesAdditives': 'Phosphate additives (not yet evaluated)',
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
  'monounsaturatedFat': 'Grasas monoinsaturadas',
  'polyunsaturatedFat': 'Grasas poliinsaturadas',
  'transFat': 'Grasas trans',
  'carbohydrates': 'Carbohidratos',
  'sugars': 'Azúcares totales',
  'addedSugars': 'Azúcares libres (mínimo conocido)',
  'freeSugars': 'Azúcares libres (declarados)',
  'supplementalDha': 'DHA suplementario (nivel seguro, no UL)',
  'vitaminATotalRE': 'Vitamina A actividad total (preformada + betacaroteno/6)',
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
  'phosphatesAdditives': 'Fosfatos aditivos (sin evaluar)',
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
  'monounsaturatedFat': '單不飽和脂肪',
  'polyunsaturatedFat': '多不飽和脂肪',
  'transFat': '反式脂肪',
  'carbohydrates': '碳水',
  'sugars': '總糖',
  'addedSugars': '遊離糖（已知下界）',
  'freeSugars': '遊離糖（已報）',
  'supplementalDha': '補充DHA專項（安全水平，非UL）',
  'vitaminATotalRE': '維生素A總活性（預製+β-胡蘿蔔素/6）',
  'fibre': '膳食纖維',
  'linoleicAcid': '亞油酸',
  'alphaLinolenicAcid': 'α-亞麻酸',
  'omega3EpaDha': 'Omega3 (EPA+DHA)',
  'water': '水（總水，含食物水分）',
  'salt': '鹽',
  'sodium': '鈉',
  'potassium': '鉀',
  'calcium': '鈣',
  'iron': '鐵',
  'magnesium': '鎂',
  'zinc': '鋅',
  'copper': '銅',
  'manganese': '錳',
  'molybdenum': '鉬',
  'phosphorus': '磷',
  'phosphatesAdditives': '磷酸鹽添加劑（尚未評估）',
  'cholesterol': '膽固醇',
  'caffeine': '咖啡因',
  'alcohol': '酒精',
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
  'biotin': '生物素',
  'folateDFE': '葉酸（DFE）',
  'folicAcidSynthetic': '合成葉酸',
  'choline': '膽鹼',
  'iodine': '碘',
  'selenium': '硒',
  'fluoride': '氟',
  'chromium': '鉻',
  'methylmercury': '甲基汞',
  'cadmium': '鎘',
  'inorganicArsenic': '無機砷',
  'lead': '鉛',
  'acrylamide': '丙烯醯胺',
  'polycyclicAromaticHydrocarbons': '多環芳烴',
  'nitrite': '亞硝酸鹽',
  'sulfite': '亞硫酸鹽',
  'dryResidue': '乾殘渣',
  'bicarbonate': '碳酸氫鹽',
  'chloride': '氯化物',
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
  // Energy plan line: percent is of the selected day's plan,
  // the same denominator as every percent-of-energy bound.
  if (r.nutrientId == 'energy' &&
      r.lowerBudget != null &&
      r.lowerBudget == r.upperBudget) {
    return switch (locale.languageCode) {
      'zh' => isTraditionalChinese(locale) ? '占計劃' : '占计划',
      'es' => 'del plan',
      _ => 'of plan',
    };
  }
  // Nicotinic-acid form UL (17残项9): the percent denominator is
  // the supplement+fortified nicotinic-acid UL (10mg/day), not a
  // total-niacin cap — say so in the qualifier itself so e.g.
  // 524% cannot be misread as all-source niacin over the limit.
  if (r.nutrientId == 'nicotinicAcid' && r.upperBudget != null) {
    return switch (locale.languageCode) {
      'zh' => isTraditionalChinese(locale) ? '占補劑菸鹼酸UL' : '占补剂烟酸UL',
      'es' => 'del UL de ácido nicotínico (suplementos)',
      _ => 'of supplement nicotinic-acid UL',
    };
  }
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

/// Shared zh/Hant/es/en panel string picker (BUILD-14 P1-B):
/// Traditional Chinese gets its own wording instead of falling
/// back to Simplified. [hant] defaults to [zh] only where the
/// glyphs genuinely read the same.
String budgetPanelText(
  Locale locale,
  String zh,
  String es,
  String en, {
  String? hant,
}) {
  if (locale.languageCode == 'zh') {
    return isTraditionalChinese(locale) ? (hant ?? zh) : zh;
  }
  if (locale.languageCode == 'es') return es;
  return en;
}

/// Locale-aware status label; Simplified wording is
/// [budgetStatusLabelZh] verbatim, other locales mirror it
/// (lower-is-better is never "safe", a reference cap is never
/// a hard limit).
String budgetStatusLabel(Locale locale, NutrientResult r) {
  if (r.deferred) {
    return switch (locale.languageCode) {
      'zh' => isTraditionalChinese(locale) ? '尚未評估' : '尚未评估',
      'es' => 'Sin evaluar todavía',
      _ => 'Not yet evaluated',
    };
  }
  if (locale.languageCode == 'zh' && !isTraditionalChinese(locale)) {
    return budgetStatusLabelZh(r);
  }
  // P1-07 soft reference, switch off: view-only wording in every
  // locale, never a verdict (data states keep their labels).
  if (r.softReference &&
      !r.softReferenceOn &&
      r.status != BudgetStatus.noRecords &&
      r.status != BudgetStatus.notApplicable) {
    return switch (locale.languageCode) {
      'zh' => '軟參考（未開啟判定）',
      'es' => 'Referencia blanda (juicio desactivado)',
      _ => 'Soft reference (judgement off)',
    };
  }
  final official = r.upperStrength == BudgetStrength.official;
  // fix26.24 (row10 M06): strict-bound equality is exactly-at,
  // never above/over, in every locale (zh already did this).
  final atStrictLine =
      r.status == BudgetStatus.over &&
      r.upperComparator == BudgetComparator.lt &&
      r.upperBudget != null &&
      ((r.dailyRuleInWeekly ? (r.highestDayTotal ?? r.total) : r.total) -
                  r.upperBudget!)
              .abs() <=
          1e-9;
  if (locale.languageCode == 'zh') {
    return switch (r.status) {
      BudgetStatus.ok =>
        r.pureUpperLimit && r.upperStrength == BudgetStrength.reference
            ? '未超參考上限（越低越好）'
            : (r.lowerBudget != null &&
                  r.upperBudget != null &&
                  !r.pureUpperLimit)
            ? '在區間內'
            : '未超線',
      BudgetStatus.warning => official ? '接近上限' : '接近參考上限',
      BudgetStatus.over =>
        atStrictLine
            ? '恰達參考上限，不滿足嚴格上限'
            : official
            ? '超上限'
            : '超參考值',
      BudgetStatus.belowTarget =>
        (r.lowerBudget != null && r.upperBudget != null) ? '低於區間下限' : '未達推薦量',
      BudgetStatus.notSet => '上限計入總量判定',
      BudgetStatus.noUpperLimitSafe => '無上限（安全）',
      BudgetStatus.lowerIsBetter =>
        r.exposureTier == null ? '越低越好' : '越低越好 · 提示檔位${r.exposureTier}/4',
      BudgetStatus.incompleteData => '資料不完整',
      BudgetStatus.noRecords =>
        r.windowDays > 1 ? '近7天無記錄，暫無法評估' : '當日無記錄，暫無法評估',
      BudgetStatus.notApplicable => '不適用（本窗口無此來源記錄）',
    };
  }
  if (locale.languageCode == 'es') {
    return switch (r.status) {
      BudgetStatus.ok =>
        r.pureUpperLimit && r.upperStrength == BudgetStrength.reference
            ? 'Sin superar el límite de referencia (cuanto menos, mejor)'
            : (r.lowerBudget != null &&
                  r.upperBudget != null &&
                  !r.pureUpperLimit)
            ? 'Dentro del rango'
            : 'Sin superar la línea',
      BudgetStatus.warning =>
        official ? 'Cerca del límite' : 'Cerca del límite de referencia',
      BudgetStatus.over =>
        atStrictLine
            ? 'Justo en el límite de referencia, sin cumplir el límite estricto'
            : official
            ? 'Sobre el límite'
            : 'Sobre el valor de referencia',
      BudgetStatus.belowTarget =>
        (r.lowerBudget != null && r.upperBudget != null)
            ? 'Bajo el mínimo del rango'
            : 'Bajo la cantidad recomendada',
      BudgetStatus.notSet => 'El límite cuenta en el total',
      BudgetStatus.noUpperLimitSafe => 'Sin límite superior (seguro)',
      BudgetStatus.lowerIsBetter =>
        r.exposureTier == null
            ? 'Cuanto menos, mejor'
            : 'Cuanto menos, mejor · nivel ${r.exposureTier}/4',
      BudgetStatus.incompleteData => 'Datos incompletos',
      BudgetStatus.noRecords =>
        r.windowDays > 1
            ? 'Sin registros en 7 días, no evaluable'
            : 'Sin registros hoy, no evaluable',
      BudgetStatus.notApplicable => 'No aplica (sin registros de esta fuente)',
    };
  }
  return switch (r.status) {
    BudgetStatus.ok =>
      r.pureUpperLimit && r.upperStrength == BudgetStrength.reference
          ? 'Under reference limit (lower is better)'
          : (r.lowerBudget != null &&
                r.upperBudget != null &&
                !r.pureUpperLimit)
          ? 'Within range'
          : 'Under the line',
    BudgetStatus.warning =>
      official ? 'Near the limit' : 'Near the reference limit',
    BudgetStatus.over =>
      atStrictLine
          ? 'Exactly at the reference limit, strict limit not met'
          : official
          ? 'Over the limit'
          : 'Over the reference value',
    BudgetStatus.belowTarget =>
      (r.lowerBudget != null && r.upperBudget != null)
          ? 'Below range minimum'
          : 'Below recommended amount',
    BudgetStatus.notSet => 'Limit counts toward the total',
    BudgetStatus.noUpperLimitSafe => 'No upper limit (safe)',
    BudgetStatus.lowerIsBetter =>
      r.exposureTier == null
          ? 'Lower is better'
          : 'Lower is better · tier ${r.exposureTier}/4',
    BudgetStatus.incompleteData => 'Incomplete data',
    BudgetStatus.noRecords =>
      r.windowDays > 1
          ? 'No records in 7 days, cannot assess'
          : 'No records today, cannot assess',
    BudgetStatus.notApplicable =>
      'Not applicable (no records from this source)',
  };
}

/// Row status text (fix26.24 row10): the free-sugars lower-bound
/// note must never hide the verdict — at/over the strict line the
/// 恰达/over label stays beside 已知下界， so title, body and
/// screen-reader text (same Text) agree.
String budgetRowStatusText(
  Locale locale,
  NutrientResult r, {
  int unknownRecords = 0,
}) {
  if (r.nutrientId != 'addedSugars' || unknownRecords <= 0) {
    return budgetStatusLabel(locale, r);
  }
  final note = switch (locale.languageCode) {
    'zh' when isTraditionalChinese(locale) =>
      '已知下界，另有$unknownRecords項未知（實際可能更高）；估算另列，不混入下界',
    'zh' => '已知下界，另有$unknownRecords项未知（实际可能更高）；估算另列，不混入下界',
    'es' =>
      'límite inferior conocido, $unknownRecords desconocidos (puede ser más); estimaciones aparte',
    _ =>
      'known lower bound, $unknownRecords unknown (may be higher); estimates listed separately',
  };
  return '${budgetStatusLabel(locale, r)}；$note';
}

/// Level heading names (engine names are Simplified Chinese);
/// keyed by the engine name so daily/weekly variants both map.
String budgetLevelName(Locale locale, String engineName) {
  const hant = {
    'T1 污染物与暴露': 'T1 污染物與暴露',
    'T2 营养素上限': 'T2 營養素上限',
    'T3 日常控制': 'T3 日常控制',
    'T4 营养充足': 'T4 營養充足',
    'T5 膳食结构': 'T5 膳食結構',
    'T6 补充剂复核': 'T6 補充劑複核',
    'T7 能量平衡': 'T7 能量平衡',
    '无上限但伴污染物': '無上限但伴污染物',
    '纯上限项（到线即止，不用凑足）': '純上限項（到線即止，不用湊足）',
    '非补剂食物，有上限，不易超': '非補劑食物，有上限，不易超',
    '非补剂食物，无上限或上限只计补剂': '非補劑食物，無上限或上限只計補劑',
    '补剂，有上限，容易超': '補劑，有上限，容易超',
    '补剂，有上限，不易超': '補劑，有上限，不易超',
    '补剂，无上限，不易超': '補劑，無上限，不易超',
    '无营养素上限，但伴污染物': '無營養素上限，但伴污染物',
    '非补剂食物，有上限，容易超': '非補劑食物，有上限，容易超',
    '非补剂食物，无上限': '非補劑食物，無上限',
  };
  const es = {
    'T1 污染物与暴露': 'T1 Contaminantes y exposición',
    'T2 营养素上限': 'T2 Límites de nutrientes',
    'T3 日常控制': 'T3 Control diario',
    'T4 营养充足': 'T4 Suficiencia',
    'T5 膳食结构': 'T5 Estructura dietética',
    'T6 补充剂复核': 'T6 Revisión de suplementos',
    'T7 能量平衡': 'T7 Equilibrio energético',
    '无上限但伴污染物': 'Sin límite, pero con contaminantes',
    '纯上限项（到线即止，不用凑足）': 'Solo límite (no hay que completarlo)',
    '非补剂食物，有上限，不易超': 'Alimentos, con límite, difícil de superar',
    '非补剂食物，无上限或上限只计补剂': 'Alimentos, sin límite o límite solo de suplementos',
    '补剂，有上限，容易超': 'Suplementos, con límite, fácil de superar',
    '补剂，有上限，不易超': 'Suplementos, con límite, difícil de superar',
    '补剂，无上限，不易超': 'Suplementos, sin límite',
    '无营养素上限，但伴污染物': 'Sin límite de nutrientes, con contaminantes',
    '非补剂食物，有上限，容易超': 'Alimentos, con límite, fácil de superar',
    '非补剂食物，无上限': 'Alimentos, sin límite',
  };
  const en = {
    'T1 污染物与暴露': 'T1 Contaminants & exposure',
    'T2 营养素上限': 'T2 Nutrient upper limits',
    'T3 日常控制': 'T3 Daily control',
    'T4 营养充足': 'T4 Adequacy',
    'T5 膳食结构': 'T5 Dietary structure',
    'T6 补充剂复核': 'T6 Supplement review',
    'T7 能量平衡': 'T7 Energy balance',
    '无上限但伴污染物': 'No limit, but with contaminants',
    '纯上限项（到线即止，不用凑足）': 'Upper limit only (never needs reaching)',
    '非补剂食物，有上限，不易超': 'Food, capped, hard to exceed',
    '非补剂食物，无上限或上限只计补剂': 'Food, uncapped or cap counts supplements only',
    '补剂，有上限，容易超': 'Supplements, capped, easy to exceed',
    '补剂，有上限，不易超': 'Supplements, capped, hard to exceed',
    '补剂，无上限，不易超': 'Supplements, uncapped',
    '无营养素上限，但伴污染物': 'No nutrient cap, but with contaminants',
    '非补剂食物，有上限，容易超': 'Food, capped, easy to exceed',
    '非补剂食物，无上限': 'Food, uncapped',
  };
  if (locale.languageCode == 'zh') {
    return isTraditionalChinese(locale)
        ? (hant[engineName] ?? engineName)
        : engineName;
  }
  if (locale.languageCode == 'es') return es[engineName] ?? engineName;
  return en[engineName] ?? engineName;
}

/// Row-set difference between two panels/windows (P1-06): ids in
/// [otherIds] that [presentIds] does not contain, deduped, in
/// [otherIds] order. The daily and weekly tables deliberately
/// carry different rows (daily-only floors/caps vs weekly-only
/// contaminants and cumulative rows), and the diary summary
/// dedupes to one all-source row per nutrient — without naming
/// what a view omits, a missing row reads as "not tracked".
List<String> rowSetMissingIds(
  Iterable<String> presentIds,
  Iterable<String> otherIds,
) {
  final present = presentIds.toSet();
  final seen = <String>{};
  return [
    for (final id in otherIds)
      if (!present.contains(id) && seen.add(id)) id,
  ];
}

/// Label naming the rows the current window does not carry and
/// where they live (P1-06). Empty when nothing is missing.
String panelRowSetMissingText(
  Locale locale, {
  required bool weekly,
  required List<String> missingIds,
}) {
  if (missingIds.isEmpty) return '';
  final names = missingIds
      .map((id) => budgetNutrientName(locale, id))
      .join(locale.languageCode == 'zh' ? '、' : ', ');
  return budgetPanelText(
    locale,
    '本${weekly ? '周' : '日'}表未含以下行（见${weekly ? '日' : '周'}表）：$names。',
    'Esta vista ${weekly ? 'semanal' : 'diaria'} no incluye (ver la ${weekly ? 'diaria' : 'semanal'}): $names.',
    'Not in this ${weekly ? 'weekly' : 'daily'} view (see the ${weekly ? 'daily' : 'weekly'} view): $names.',
    hant: '本${weekly ? '週' : '日'}表未含以下行（見${weekly ? '日' : '週'}表）：$names。',
  );
}

/// Summary-panel row-set partition (fix18 C3): ids missing from
/// the current summary window split into those the OTHER summary
/// window carries and those only the 1-7 level （守线） table
/// carries. Contaminants (sulfite included) live only in the
/// weekly level table — the weekly summary excludes them by
/// design — so naming them "see the weekly view" from the daily
/// summary pointed at a view with no such row.
({List<String> inOtherSummary, List<String> levelOnly}) summaryRowSetMissing({
  required Iterable<String> presentIds,
  required Iterable<String> otherSummaryIds,
  required Iterable<String> levelIds,
}) {
  final present = presentIds.toSet();
  final other = otherSummaryIds.toSet();
  final inOther = <String>[];
  final levelOnly = <String>[];
  final seen = <String>{};
  for (final id in levelIds) {
    if (present.contains(id) || !seen.add(id)) continue;
    (other.contains(id) ? inOther : levelOnly).add(id);
  }
  return (inOtherSummary: inOther, levelOnly: levelOnly);
}

/// Summary-panel missing-rows label (fix18 C3): each part names
/// the view that actually carries the rows.
String panelSummaryMissingText(
  Locale locale, {
  required bool weekly,
  required List<String> inOtherSummaryIds,
  required List<String> levelOnlyIds,
}) {
  String names(List<String> ids) => ids
      .map((id) => budgetNutrientName(locale, id))
      .join(locale.languageCode == 'zh' ? '、' : ', ');
  final parts = <String>[
    if (inOtherSummaryIds.isNotEmpty)
      panelRowSetMissingText(
        locale,
        weekly: weekly,
        missingIds: inOtherSummaryIds,
      ),
    if (levelOnlyIds.isNotEmpty)
      budgetPanelText(
        locale,
        '本${weekly ? '周' : '日'}汇总表未含以下行（见下方1–7级守线表）：${names(levelOnlyIds)}。',
        'Este resumen ${weekly ? 'semanal' : 'diario'} no incluye (ver Límites 1-7): ${names(levelOnlyIds)}.',
        'Not in this ${weekly ? 'weekly' : 'daily'} summary (see Limits 1-7 below): ${names(levelOnlyIds)}.',
        hant:
            '本${weekly ? '週' : '日'}彙總表未含以下行（見下方1–7級守線表）：${names(levelOnlyIds)}。',
      ),
  ];
  return parts.join(locale.languageCode == 'zh' ? '' : ' ');
}

/// Label naming rows folded behind 显示更多 (P1-06), so the
/// collapsed state says what is not on screen, not just a count.
String panelFoldedRowsText(Locale locale, List<String> foldedIds) {
  if (foldedIds.isEmpty) return '';
  final names = foldedIds
      .map((id) => budgetNutrientName(locale, id))
      .join(locale.languageCode == 'zh' ? '、' : ', ');
  return budgetPanelText(
    locale,
    '未展开 ${foldedIds.length} 项：$names。',
    'Sin desplegar (${foldedIds.length}): $names.',
    'Folded (${foldedIds.length}): $names.',
    hant: '未展開 ${foldedIds.length} 項：$names。',
  );
}

/// Engine-note localization (fix26.48, row27): the engine
/// [NutrientResult.note] strings are Simplified Chinese by
/// construction and were shown verbatim under a translated
/// "Note:" heading in Spanish/English. This layer maps every
/// definition note exactly (same institution, numbers and
/// judging caliber; nothing re-derived), plus the dynamic
/// zinc-phytate, sex/age-source and energy-plan notes by
/// pattern. An unmapped note never shows Chinese in es/en:
/// it falls back to a localized generic line (coverage is
/// asserted by count in the row27 audit; target unmapped 0).
/// Simplified is verbatim; Traditional glyph-converts the
/// Simplified original (fix26.48 row27, never English).
String budgetEngineNoteText(Locale locale, String? note) {
  if (note == null || note.isEmpty) return '';
  if (locale.languageCode == 'zh') {
    return isTraditionalChinese(locale) ? toTraditionalGlyphs(note) : note;
  }
  final es = locale.languageCode == 'es';
  String pick((String, String) pair) => es ? pair.$1 : pair.$2;
  final exact = _engineNoteExact[note];
  if (exact != null) return pick(exact);
  // Sex/age override appends "；性别/年龄定义：<source>".
  const marker = '；性别/年龄定义：';
  final at = note.indexOf(marker);
  if (at >= 0) {
    final base = note.substring(0, at);
    final source = note.substring(at + marker.length);
    final baseText = budgetEngineNoteText(locale, base);
    final sourcePair = _engineNoteSexAgeSource[source];
    final sourceText = sourcePair == null
        ? (es ? 'definición por sexo/edad' : 'sex/age definition')
        : pick(sourcePair);
    return '$baseText; $sourceText';
  }
  final dynamic = _engineNoteDynamic(locale, note);
  if (dynamic != null) return dynamic;
  return es
      ? 'Nota oficial de esta fila (ver la nota oficial del nutriente).'
      : 'Official note for this row (see the nutrient official note).';
}

/// Dynamic engine notes: zinc phytate tiers (3 shapes) and
/// the personal-energy / selected-day-plan energy notes.
String? _engineNoteDynamic(Locale locale, String note) {
  final es = locale.languageCode == 'es';
  var m = RegExp(
    r'^EFSA锌PRI按植酸四档（300/600/900/1200mg）；植酸未知，覆盖四档待核，暂按最低档(\d+)mg（PRI ([\d.]+)mg/天），可能低估；UL 25mg/天独立不变$',
  ).firstMatch(note);
  if (m != null) {
    return es
        ? 'PRI de zinc EFSA por cuatro niveles de fitato (300/600/900/1200 mg); fitato desconocido, los cuatro niveles quedan por verificar, de momento el nivel más bajo ${m[1]} mg (PRI ${m[2]} mg/día), puede subestimar; UL 25 mg/día sin cambios'
        : 'EFSA zinc PRI by four phytate tiers (300/600/900/1200 mg); phytate unknown, all four tiers to verify, lowest tier ${m[1]} mg for now (PRI ${m[2]} mg/day), may underestimate; UL 25 mg/day unchanged';
  }
  m = RegExp(
    r'^EFSA锌PRI植酸已知至少(\d+)mg/天（部分食物植酸未知/估算未计）→至少(\d+)mg档（PRI ([\d.]+)mg/天），实际档位可能更高；UL 25mg/天独立不变$',
  ).firstMatch(note);
  if (m != null) {
    return es
        ? 'PRI de zinc EFSA: fitato conocido de al menos ${m[1]} mg/día (fitato de algunos alimentos desconocido/estimado sin contar), nivel de al menos ${m[2]} mg (PRI ${m[3]} mg/día); el nivel real puede ser mayor; UL 25 mg/día sin cambios'
        : 'EFSA zinc PRI: known phytate at least ${m[1]} mg/day (some foods phytate unknown/estimated, not counted), tier at least ${m[2]} mg (PRI ${m[3]} mg/day); the real tier may be higher; UL 25 mg/day unchanged';
  }
  m = RegExp(
    r'^EFSA锌PRI植酸(\d+)mg/天→(\d+)mg档（PRI ([\d.]+)mg/天）；UL 25mg/天独立不变$',
  ).firstMatch(note);
  if (m != null) {
    return es
        ? 'PRI de zinc EFSA: fitato ${m[1]} mg/día, nivel ${m[2]} mg (PRI ${m[3]} mg/día); UL 25 mg/día sin cambios'
        : 'EFSA zinc PRI: phytate ${m[1]} mg/day, tier ${m[2]} mg (PRI ${m[3]} mg/day); UL 25 mg/day unchanged';
  }
  m = RegExp(
    r'^所选日计划(\d+) kcal为基准（与日记页顶同一计划），能量百分比项按计划换算；维持消耗估算(未知|约\d+ kcal)单列参考，不作分母；实际供能比按已记录能量另列$',
  ).firstMatch(note);
  if (m != null) {
    final maint = m[2] == '未知'
        ? (es ? 'desconocido' : 'unknown')
        : (es ? 'aprox. ${m[2]!.substring(1)}' : 'about ${m[2]!.substring(1)}');
    return es
        ? 'Base: plan del día elegido ${m[1]} kcal (el mismo plan que arriba en el diario); los porcentajes de energía se convierten según el plan; gasto de mantenimiento estimado $maint como referencia aparte, no como denominador; la proporción real de energía se lista según la energía registrada'
        : 'Basis: selected-day plan ${m[1]} kcal (same plan as the diary header); energy-percent rows convert against the plan; estimated maintenance expenditure $maint listed as reference only, never the denominator; actual energy shares listed from recorded energy';
  }
  m = RegExp(
    r'^个人TDEE约(\d+) kcal（Mifflin-St Jeor BMR×活动系数），±10%为参考带、非官方值、非硬上限；能量百分比项按此TDEE换算，不按已记录能量缩$',
  ).firstMatch(note);
  if (m != null) {
    return es
        ? 'TDEE personal aprox. ${m[1]} kcal (BMR Mifflin-St Jeor por factor de actividad); ±10% es una banda de referencia, no un valor oficial ni un tope duro; los porcentajes de energía se convierten según este TDEE, sin escalar por la energía registrada'
        : 'Personal TDEE about ${m[1]} kcal (Mifflin-St Jeor BMR times activity factor); ±10% is a reference band, not an official value or hard cap; energy-percent rows convert against this TDEE, never scaled by recorded energy';
  }
  return null;
}

const Map<String, (String, String)> _engineNoteSexAgeSource = {
  'EFSA女性参考体型AR（PAL1.4–1.6）': (
    'definición por sexo/edad: AR EFSA de cuerpo de referencia femenino (PAL 1,4-1,6)',
    'sex/age definition: EFSA female reference-body AR (PAL 1.4-1.6)',
  ),
  'EFSA女性AI总水2.0L（含食物水分）': (
    'definición por sexo/edad: IA EFSA femenina de agua total 2,0 L (incluye agua de alimentos)',
    'sex/age definition: EFSA female total-water AI 2.0 L (incl. food water)',
  ),
  'EFSA女性PRI 1.6mg（UL 12mg不变）': (
    'definición por sexo/edad: PRI EFSA femenina 1,6 mg (UL 12 mg sin cambios)',
    'sex/age definition: EFSA female PRI 1.6 mg (UL 12 mg unchanged)',
  ),
  'EFSA女性AI 300mg': (
    'definición por sexo/edad: IA EFSA femenina 300 mg',
    'sex/age definition: EFSA female AI 300 mg',
  ),
  'EFSA女性PRI 95mg': (
    'definición por sexo/edad: PRI EFSA femenina 95 mg',
    'sex/age definition: EFSA female PRI 95 mg',
  ),
  'EFSA女性PRI 1.3mg': (
    'definición por sexo/edad: PRI EFSA femenina 1,3 mg',
    'sex/age definition: EFSA female PRI 1.3 mg',
  ),
  'IOM老年人RDA 1200mg（EFSA成人PRI 950mg，65岁以上取IOM）': (
    'definición por sexo/edad: RDA IOM de mayores 1200 mg (PRI adulta EFSA 950 mg; desde los 65 años se toma IOM)',
    'sex/age definition: IOM older-adult RDA 1200 mg (EFSA adult PRI 950 mg; from age 65 IOM applies)',
  ),
  'EFSA女性PRI 650µg RE/天×7（UL不变）': (
    'definición por sexo/edad: PRI EFSA femenina 650 µg RE/día x7 (UL sin cambios)',
    'sex/age definition: EFSA female PRI 650 µg RE/day x7 (UL unchanged)',
  ),
  'EFSA女性AI 65µg/天×7（UL 255µg/天不变）': (
    'definición por sexo/edad: IA EFSA femenina 65 µg/día x7 (UL 255 µg/día sin cambios)',
    'sex/age definition: EFSA female AI 65 µg/day x7 (UL 255 µg/day unchanged)',
  ),
  'EFSA女性50岁以上PRI 11mg/天×7': (
    'definición por sexo/edad: PRI EFSA femenina desde los 50 años 11 mg/día x7',
    'sex/age definition: EFSA female PRI from age 50, 11 mg/day x7',
  ),
  'EFSA育龄女性PRI 16mg/天×7': (
    'definición por sexo/edad: PRI EFSA de mujeres en edad fértil 16 mg/día x7',
    'sex/age definition: EFSA PRI for women of childbearing age 16 mg/day x7',
  ),
  'EFSA女性PRI 9.3mg/天（植酸600mg档）×7': (
    'definición por sexo/edad: PRI EFSA femenina 9,3 mg/día (nivel de fitato 600 mg) x7',
    'sex/age definition: EFSA female PRI 9.3 mg/day (phytate 600 mg tier) x7',
  ),
  'EFSA女性AI 1.3mg/天×7': (
    'definición por sexo/edad: IA EFSA femenina 1,3 mg/día x7',
    'sex/age definition: EFSA female AI 1.3 mg/day x7',
  ),
  'EFSA女性AI 11mg/天×7': (
    'definición por sexo/edad: IA EFSA femenina 11 mg/día x7',
    'sex/age definition: EFSA female AI 11 mg/day x7',
  ),
  'EFSA女性AI总水2.0L/天×7（含食物水分）': (
    'definición por sexo/edad: IA EFSA femenina de agua total 2,0 L/día x7 (incluye agua de alimentos)',
    'sex/age definition: EFSA female total-water AI 2.0 L/day x7 (incl. food water)',
  ),
  'IOM 70岁以上RDA 20µg/天×7（EFSA AI 15µg/天）': (
    'definición por sexo/edad: RDA IOM desde los 70 años 20 µg/día x7 (IA EFSA 15 µg/día)',
    'sex/age definition: IOM RDA from age 70, 20 µg/day x7 (EFSA AI 15 µg/day)',
  ),
};

/// Exact definition notes, keyed by the engine Simplified
/// string; value is (Spanish, English). Count and coverage
/// are verified against budget_engine.dart in the audit.
const Map<String, (String, String)> _engineNoteExact = {
  '0.1mg/MJ（按个人TDEE换算，资料缺失回退2000 kcal约0.8mg）；未设上限': (
    '0,1 mg/MJ (convertido según el TDEE personal; sin datos, reserva 2000 kcal, aprox. 0,8 mg); sin tope fijado',
    '0.1 mg/MJ (converted by personal TDEE; missing data falls back to 2000 kcal, about 0.8 mg); no cap set',
  ),
  '0.5%能量（按个人TDEE换算，资料缺失回退2000 kcal约1g）；转化EPA/DHA效率低，不能替代鱼': (
    '0,5% de la energía (convertido según el TDEE personal; sin datos, reserva 2000 kcal, aprox. 1 g); la conversión a EPA/DHA es poco eficiente, no sustituye al pescado',
    '0.5% of energy (converted by personal TDEE; missing data falls back to 2000 kcal, about 1 g); conversion to EPA/DHA is inefficient, no substitute for fish',
  ),
  '1.6mg NE/MJ（按个人TDEE换算，资料缺失回退2000 kcal约13mg NE）；上限只计补剂，见5级': (
    '1,6 mg NE/MJ (convertido según el TDEE personal; sin datos, reserva 2000 kcal, aprox. 13 mg NE); el tope cuenta solo suplementos, ver nivel 5',
    '1.6 mg NE/MJ (converted by personal TDEE; missing data falls back to 2000 kcal, about 13 mg NE); cap counts supplements only, see tier 5',
  ),
  '2.5L，含食物中的水分': (
    '2,5 L, incluyendo el agua de los alimentos',
    '2.5 L, including water in food',
  ),
  '4%能量（按个人TDEE换算，资料缺失回退2000 kcal约9g）': (
    '4% de la energía (convertido según el TDEE personal; sin datos, reserva 2000 kcal, aprox. 9 g)',
    '4% of energy (converted by personal TDEE; missing data falls back to 2000 kcal, about 9 g)',
  ),
  '8mg/天为安全水平，非硬上限': (
    '8 mg/día es un nivel seguro, no un tope duro',
    '8 mg/day is a safe level, not a hard cap',
  ),
  'AI只针对叶绿醌K1，K2不并入；未设上限；服抗凝药者不要自行补充': (
    'La IA es solo para filoquinona K1, la K2 no se suma; sin tope fijado; con anticoagulantes no suplementes por tu cuenta',
    'AI covers phylloquinone K1 only, K2 is not merged in; no cap set; people on anticoagulants should not self-supplement',
  ),
  'EFSA 2008无TDI，苯并[a]芘BMDL10 0.07mg/kg/天为参考点非上限；越低越好': (
    'EFSA 2008 sin TDI; BMDL10 de benzo[a]pireno 0,07 mg/kg/día como punto de referencia, no tope; cuanto menos, mejor',
    'EFSA 2008 no TDI; benzo[a]pyrene BMDL10 0.07 mg/kg/day as reference point, not a cap; lower is better',
  ),
  'EFSA 2010无TDI（无阈值），BMDL01 1.5µg/kg/天（成人血压）为参考点非上限；越低越好': (
    'EFSA 2010 sin TDI (sin umbral); BMDL01 1,5 µg/kg/día (presión arterial adulta) como punto de referencia, no tope; cuanto menos, mejor',
    'EFSA 2010 no TDI (no threshold); BMDL01 1.5 µg/kg/day (adult blood pressure) as reference point, not a cap; lower is better',
  ),
  'EFSA 2015无TDI，BMDL10 0.17mg/kg/天为参考点非上限；越低越好': (
    'EFSA 2015 sin TDI; BMDL10 0,17 mg/kg/día como punto de referencia, no tope; cuanto menos, mejor',
    'EFSA 2015 no TDI; BMDL10 0.17 mg/kg/day as reference point, not a cap; lower is better',
  ),
  'EFSA 2024无TWI，BMDL05 0.06µg/kg/天为参考点非上限；越低越好，大米砷高主食轮换': (
    'EFSA 2024 sin IST; BMDL05 0,06 µg/kg/día como punto de referencia, no tope; cuanto menos, mejor; el arroz tiene arsénico alto, rota el alimento base',
    'EFSA 2024 no TWI; BMDL05 0.06 µg/kg/day as reference point, not a cap; lower is better; rice is high in arsenic, rotate staples',
  ),
  'EFSA与IOM均未设UL（官方未设）；AI只针对K1': (
    'Ni EFSA ni IOM fijaron UL (sin fijar oficialmente); la IA es solo para K1',
    'Neither EFSA nor IOM set a UL (officially unset); AI covers K1 only',
  ),
  'EFSA与IOM均未设UL（官方未设）；肾功能异常者不要自行补钾': (
    'Ni EFSA ni IOM fijaron UL (sin fijar oficialmente); con función renal alterada no suplementes potasio por tu cuenta',
    'Neither EFSA nor IOM set a UL (officially unset); impaired kidney function: do not self-supplement potassium',
  ),
  'EFSA与IOM均未设UL（数据不足，官方未设）': (
    'Ni EFSA ni IOM fijaron UL (datos insuficientes, sin fijar oficialmente)',
    'Neither EFSA nor IOM set a UL (insufficient data, officially unset)',
  ),
  'EFSA无UL，40mg/天为安全水平，非硬上限；血红素铁（贻贝、肉）吸收高于植物铁，同餐维C促进，茶、咖啡、钙降低；与钙补剂间隔约2小时': (
    'EFSA sin UL; 40 mg/día es un nivel seguro, no un tope duro; el hierro hemo (mejillones, carne) se absorbe mejor que el vegetal, la vitamina C en la misma comida ayuda, té/café/calcio lo reducen; separa unas 2 horas del suplemento de calcio',
    'EFSA no UL; 40 mg/day is a safe level, not a hard cap; haem iron (mussels, meat) absorbs better than plant iron, vitamin C in the same meal helps, tea/coffee/calcium reduce it; keep about 2 hours from calcium supplements',
  ),
  'EFSA未设UL；外部参考（IOM 19+岁UL 3500mg/日全来源）默认关，开启后标注机构人群周期': (
    'EFSA no fijó UL; referencia externa (UL IOM 19+ años 3500 mg/día, todas las fuentes) desactivada por defecto; al activarla se etiqueta institución/población/periodo',
    'EFSA set no UL; external reference (IOM age 19+ UL 3500 mg/day, all sources) off by default; when on, institution/population/period are labelled',
  ),
  'EFSA未设UL；外部参考（IOM 19+岁UL 4000mg/天全来源）默认关，开启后标注机构人群周期；非补剂单独上限': (
    'EFSA no fijó UL; referencia externa (UL IOM 19+ años 4000 mg/día, todas las fuentes) desactivada por defecto; al activarla se etiqueta institución/población/periodo; no es un tope solo de suplementos',
    'EFSA set no UL; external reference (IOM age 19+ UL 4000 mg/day, all sources) off by default; when on, institution/population/period are labelled; not a supplement-only cap',
  ),
  'EFSA未设上限，1.66g/kg为"被认为安全"软上限；豆类、燕麦消化率略低于蛋奶鱼，混合吃互补': (
    'EFSA no fijó tope; 1,66 g/kg es un tope blando «considerado seguro»; legumbres y avena se digieren algo peor que huevo/lácteos/pescado, mezclar complementa',
    'EFSA set no cap; 1.66 g/kg is a "considered safe" soft cap; legumes and oats digest slightly worse than egg/dairy/fish, mixing complements',
  ),
  'EFSA未设上限；外部参考（IOM 19+岁2000mg/日全来源，食物+补剂合计）默认关，开启后标注机构人群周期；本行计全来源，非补剂单独上限': (
    'EFSA no fijó tope; referencia externa (IOM 19+ años 2000 mg/día, todas las fuentes, comida + suplemento) desactivada por defecto; al activarla se etiqueta institución/población/periodo; esta fila cuenta todas las fuentes, no es un tope solo de suplementos',
    'EFSA set no cap; external reference (IOM age 19+ 2000 mg/day, all sources, food + supplement) off by default; when on, institution/population/period are labelled; this row counts all sources, not a supplement-only cap',
  ),
  'EFSA未设上限；补剂软上限见7级；单次≤500mg': (
    'EFSA no fijó tope; tope blando de suplementos en el nivel 7; por toma máx. 500 mg',
    'EFSA set no cap; supplement soft cap in tier 7; at most 500 mg per dose',
  ),
  'EFSA未设上限；食物钾吸收好；肾功能异常者不要自行补钾': (
    'EFSA no fijó tope; el potasio alimentario se absorbe bien; con función renal alterada no suplementes potasio por tu cuenta',
    'EFSA set no cap; food potassium absorbs well; impaired kidney function: do not self-supplement potassium',
  ),
  'EFSA未设值，IOM亦未设UL，建议尽量少（官方未设）': (
    'EFSA no fijó valor e IOM tampoco fijó UL; se aconseja lo menos posible (sin fijar oficialmente)',
    'EFSA set no value and IOM set no UL either; as little as possible advised (officially unset)',
  ),
  'EFSA未设值，建议尽量少；周表列有效日均/最高日': (
    'EFSA no fijó valor; se aconseja lo menos posible; la vista semanal lista media de días válidos / día máximo',
    'EFSA set no value; as little as possible advised; weekly view lists valid-day average / highest day',
  ),
  'EFSA（无已定不良效应）与IOM均未设UL（官方未设）': (
    'EFSA (sin efecto adverso establecido) e IOM no fijaron UL (sin fijar oficialmente)',
    'EFSA (no established adverse effect) and IOM set no UL (officially unset)',
  ),
  'EPA+DHA 250mg/天；未设上限；ALA不计入': (
    'EPA+DHA 250 mg/día; sin tope fijado; el ALA no cuenta',
    'EPA+DHA 250 mg/day; no cap set; ALA does not count',
  ),
  'K2无官方推荐量/上限（EFSA AI只针对K1），只列已知摄入不判定；显式0与未知分开计': (
    'K2 sin cantidad recomendada ni tope oficial (la IA EFSA es solo para K1); solo se lista la ingesta conocida, sin juicio; el 0 explícito y lo desconocido se cuentan aparte',
    'K2 has no official recommended amount or cap (EFSA AI covers K1 only); known intake listed only, no verdict; explicit 0 and unknown counted separately',
  ),
  'PRI按植酸四档（300/600/900/1200mg→女性7.5/9.3/11.0/12.7、男性9.4/11.7/14.0/16.3mg/天）': (
    'PRI por cuatro niveles de fitato (300/600/900/1200 mg: mujeres 7,5/9,3/11,0/12,7, hombres 9,4/11,7/14,0/16,3 mg/día)',
    'PRI by four phytate tiers (300/600/900/1200 mg: women 7.5/9.3/11.0/12.7, men 9.4/11.7/14.0/16.3 mg/day)',
  ),
  'T2上限只计预制维生素A，β-胡萝卜素不进UL；充足量看T4总活性行；周表按有效日均对3000µg RE/天显示并列最高日，单日尖峰有意义（尤其孕期），不要把一周量一天吃完': (
    'El tope T2 cuenta solo vitamina A preformada, el betacaroteno no entra en el UL; la suficiencia se mira en la fila de actividad total T4; la vista semanal muestra la media de días válidos frente a 3000 µg RE/día con el día máximo; un pico de un día importa (sobre todo en embarazo), no comas la cantidad de una semana en un día',
    'T2 cap counts preformed vitamin A only, beta-carotene does not enter the UL; adequacy is the T4 total-activity row; weekly view shows valid-day average against 3000 µg RE/day with the highest day; a one-day spike matters (especially in pregnancy), do not eat a week amount in one day',
  ),
  'T2占用=F+G+S（合成叶酸+强化5-MTHF+补剂5-MTHF），天然叶酸不占': (
    'Ocupación T2 = F+G+S (ácido fólico sintético + 5-MTHF fortificado + 5-MTHF de suplemento); el folato natural no ocupa',
    'T2 occupancy = F+G+S (synthetic folic acid + fortified 5-MTHF + supplement 5-MTHF); natural folate does not occupy',
  ),
  'T4 DFE=N+1.7F+1.7G+kS（N天然、F合成叶酸、G强化5-MTHF、S补剂5-MTHF；S日总量<400 k=1.7，≥400 k=2.0整组）；T2占用F+G+S，天然不占': (
    'DFE T4 = N+1,7F+1,7G+kS (N natural, F ácido fólico sintético, G 5-MTHF fortificado, S 5-MTHF de suplemento; total diario S <400 k=1,7, ≥400 k=2,0 para todo el grupo); ocupación T2 F+G+S, lo natural no ocupa',
    'T4 DFE = N+1.7F+1.7G+kS (N natural, F synthetic folic acid, G fortified 5-MTHF, S supplement 5-MTHF; daily S total <400 k=1.7, ≥400 k=2.0 for the whole group); T2 occupancy F+G+S, natural does not occupy',
  ),
  'T4总活性=预制维A+β-胡萝卜素/6+其他维A原/12；β-胡萝卜素不进T2 UL；泛类胡萝卜素不换算': (
    'Actividad total T4 = vitamina A preformada + betacaroteno/6 + otros provitamina A/12; el betacaroteno no entra en el UL T2; los carotenoides generales no se convierten',
    'T4 total activity = preformed vitamin A + beta-carotene/6 + other provitamin A/12; beta-carotene does not enter the T2 UL; generic carotenoids are not converted',
  ),
  'UL按游离α-生育酚判定；补剂/强化只有总量无游离α分项时显待核不判定；EFSA保留原值，仍在审查': (
    'El UL se juzga por alfa-tocoferol libre; si suplemento/fortificado solo da el total sin desglose de alfa libre se muestra por verificar, sin juicio; EFSA mantiene el valor original, aún en revisión',
    'UL judged on free alpha-tocopherol; supplement/fortified totals without a free-alpha split show as to-verify, no verdict; EFSA keeps the original value, still under review',
  ),
  'WHO 2023：无安全量，越少越好（官方未设安全阈值）': (
    'OMS 2023: sin cantidad segura, cuanto menos mejor (sin umbral seguro oficial)',
    'WHO 2023: no safe amount, less is better (no official safe threshold)',
  ),
  'WHO 2023：无安全量，越少越好；周表列有效日均/最高日': (
    'OMS 2023: sin cantidad segura, cuanto menos mejor; la vista semanal lista media de días válidos / día máximo',
    'WHO 2023: no safe amount, less is better; weekly view lists valid-day average / highest day',
  ),
  '上限只计补剂+强化食品，见5级；按元素镁；全谷植酸会降低吸收': (
    'El tope cuenta solo suplementos + alimentos fortificados, ver nivel 5; como magnesio elemental; el fitato de cereales integrales reduce la absorción',
    'Cap counts supplements + fortified foods only, see tier 5; as elemental magnesium; whole-grain phytate lowers absorption',
  ),
  '亚硝酸盐（以亚硝酸根计）按日口径：EFSA 2017 ADI 0.07mg/kg体重/日；周表列有效日均与最高日，最高日高于当日参考即提示（不作单日中毒判断），不按周总量放宽': (
    'Nitrito (como ion nitrito) en criterio diario: IDA EFSA 2017 0,07 mg/kg de peso/día; la vista semanal lista media de días válidos y día máximo; si el día máximo pasa la referencia diaria se avisa (no es un juicio de intoxicación de un día), sin relajar por el total semanal',
    'Nitrite (as nitrite ion) on a daily basis: EFSA 2017 ADI 0.07 mg/kg body weight/day; weekly view lists valid-day average and highest day; a highest day above the daily reference is flagged (not a one-day poisoning verdict), never relaxed by the weekly total',
  ),
  '亚硝酸盐（以亚硝酸根计）按日核对；EFSA 2017 ADI 0.07mg/kg体重/日': (
    'Nitrito (como ion nitrito) comprobado por día; IDA EFSA 2017 0,07 mg/kg de peso/día',
    'Nitrite (as nitrite ion) checked daily; EFSA 2017 ADI 0.07 mg/kg body weight/day',
  ),
  '亚硫酸盐（以SO2当量计）：EFSA 2022撤回临时组ADI，主视图不设数值额度、不画进度条；来源：EFSA食品添加剂再评估（2022，ADI撤回/MOE评估），哮喘/亚硫酸盐敏感者看标签过敏原标注': (
    'Sulfito (como equivalente SO2): EFSA retiró en 2022 la IDA temporal de grupo; la vista principal no fija cuota numérica ni dibuja barra; fuente: reevaluación de aditivos EFSA (2022, IDA retirada/evaluación MOE); asma/sensibilidad a sulfitos: mira el etiquetado de alérgenos',
    'Sulfite (as SO2 equivalent): EFSA withdrew the temporary group ADI in 2022; main view sets no numeric quota and draws no bar; source: EFSA food-additive re-evaluation (2022, ADI withdrawn/MOE assessment); asthma/sulfite sensitivity: check allergen labelling',
  ),
  '以钠为准累计，盐=钠×2.5换算显示（2000mg钠≈5g盐），不重复累计；盐标签写"盐"，盐g÷2.5=钠g': (
    'Se acumula por sodio; la sal se muestra convertida, sal = sodio x2,5 (2000 mg de sodio aprox. 5 g de sal), sin doble conteo; si la etiqueta dice «sal», sal g /2,5 = sodio g',
    'Accumulated as sodium; salt shown converted, salt = sodium x2.5 (2000 mg sodium about 5 g salt), never double-counted; a label saying "salt": salt g /2.5 = sodium g',
  ),
  '区间45–60%能量（按所选日计划换算，无计划回退维持消耗，资料缺失回退2000 kcal约225–300g）': (
    'Rango 45-60% de la energía (convertido según el plan del día elegido; sin plan, gasto de mantenimiento; sin datos, reserva 2000 kcal, aprox. 225-300 g)',
    'Range 45-60% of energy (converted by the selected-day plan; no plan falls back to maintenance expenditure; missing data falls back to 2000 kcal, about 225-300 g)',
  ),
  '单日尖峰有意义；巴西坚果含量差异极大；食物硒（硒代蛋氨酸）吸收好': (
    'Un pico de un día importa; la nuez de Brasil varía enormemente; el selenio alimentario (selenometionina) se absorbe bien',
    'A one-day spike matters; Brazil-nut content varies enormously; food selenium (selenomethionine) absorbs well',
  ),
  '单次参考200mg、全天400mg；同餐事件累积>200mg提示（事件ID分组，旧记录按餐次近似）': (
    'Referencia por toma 200 mg, día completo 400 mg; aviso si el evento de una misma comida acumula >200 mg (agrupado por ID de evento; registros antiguos aproximados por comida)',
    'Single-dose reference 200 mg, whole day 400 mg; flag when one meal event accumulates >200 mg (grouped by event ID; old records approximated by meal)',
  ),
  '原文周表未给补剂单独剂量，上限计入2级总量（255µg/天均）': (
    'La tabla semanal original no da dosis separada de suplemento; el tope cuenta en el total del nivel 2 (255 µg/día de media)',
    'Original weekly table gives no separate supplement dose; cap counts into the tier 2 total (255 µg/day average)',
  ),
  '原文周表未给补剂单独剂量，上限计入2级总量（600µg/天均）': (
    'La tabla semanal original no da dosis separada de suplemento; el tope cuenta en el total del nivel 2 (600 µg/día de media)',
    'Original weekly table gives no separate supplement dose; cap counts into the tier 2 total (600 µg/day average)',
  ),
  '原文周表未给补剂单独剂量，上限计入3级总量（0.6mg/天均）': (
    'La tabla semanal original no da dosis separada de suplemento; el tope cuenta en el total del nivel 3 (0,6 mg/día de media)',
    'Original weekly table gives no separate supplement dose; cap counts into the tier 3 total (0.6 mg/day average)',
  ),
  '原文周表未给补剂单独剂量，上限计入3级总量（100µg/天均）': (
    'La tabla semanal original no da dosis separada de suplemento; el tope cuenta en el total del nivel 3 (100 µg/día de media)',
    'Original weekly table gives no separate supplement dose; cap counts into the tier 3 total (100 µg/day average)',
  ),
  '原文周表未给补剂单独剂量，上限计入3级总量（25mg/天均）': (
    'La tabla semanal original no da dosis separada de suplemento; el tope cuenta en el total del nivel 3 (25 mg/día de media)',
    'Original weekly table gives no separate supplement dose; cap counts into the tier 3 total (25 mg/day average)',
  ),
  '原文周表未给补剂单独剂量，上限计入3级总量（300mg/天均）': (
    'La tabla semanal original no da dosis separada de suplemento; el tope cuenta en el total del nivel 3 (300 mg/día de media)',
    'Original weekly table gives no separate supplement dose; cap counts into the tier 3 total (300 mg/day average)',
  ),
  '原文周表未给补剂单独剂量，上限计入3级总量（5mg/天均）': (
    'La tabla semanal original no da dosis separada de suplemento; el tope cuenta en el total del nivel 3 (5 mg/día de media)',
    'Original weekly table gives no separate supplement dose; cap counts into the tier 3 total (5 mg/day average)',
  ),
  '原文周表未给补剂单独剂量，只计预制，上限计入2级总量（3000µg RE/天均）': (
    'La tabla semanal original no da dosis separada de suplemento; cuenta solo lo preformado y el tope entra en el total del nivel 2 (3000 µg RE/día de media)',
    'Original weekly table gives no separate supplement dose; preformed only, cap counts into the tier 2 total (3000 µg RE/day average)',
  ),
  '原文周表未给补剂单独剂量，计入3级总量（安全水平40mg/天均）': (
    'La tabla semanal original no da dosis separada de suplemento; cuenta en el total del nivel 3 (nivel seguro 40 mg/día de media)',
    'Original weekly table gives no separate supplement dose; counts into the tier 3 total (safe level 40 mg/day average)',
  ),
  '原文周表未给补剂单独剂量，计入3级总量（安全水平8mg/天均）': (
    'La tabla semanal original no da dosis separada de suplemento; cuenta en el total del nivel 3 (nivel seguro 8 mg/día de media)',
    'Original weekly table gives no separate supplement dose; counts into the tier 3 total (safe level 8 mg/day average)',
  ),
  '参考上限<1%能量（按所选日计划换算，无计划回退维持消耗，资料缺失回退2000 kcal约2.2g），非EFSA硬上限，越低越好': (
    'Tope de referencia <1% de la energía (convertido según el plan del día elegido; sin plan, gasto de mantenimiento; sin datos, reserva 2000 kcal, aprox. 2,2 g); no es un tope duro EFSA, cuanto menos mejor',
    'Reference cap <1% of energy (converted by the selected-day plan; no plan falls back to maintenance expenditure; missing data falls back to 2000 kcal, about 2.2 g); not an EFSA hard cap, lower is better',
  ),
  '参考上限≤10%能量（按所选日计划换算，无计划回退维持消耗，资料缺失回退2000 kcal约22g；恰达10%不算超），非硬上限，越低越好；与总脂肪区间分开看，各食物按总量累计': (
    'Tope de referencia máx. 10% de la energía (convertido según el plan del día elegido; sin plan, gasto de mantenimiento; sin datos, reserva 2000 kcal, aprox. 22 g; justo en el 10% no cuenta como pasarse); no es un tope duro, cuanto menos mejor; míralo aparte del rango de grasa total, cada alimento acumula por su total',
    'Reference cap at most 10% of energy (converted by the selected-day plan; no plan falls back to maintenance expenditure; missing data falls back to 2000 kcal, about 22 g; exactly 10% is not over); not a hard cap, lower is better; read separately from the total-fat range, foods accumulate by total',
  ),
  '只计补剂+强化食品，按元素镁；氧化镁吸收差易腹泻，柠檬酸镁、甘氨酸镁较好': (
    'Cuenta solo suplementos + alimentos fortificados, como magnesio elemental; el óxido de magnesio se absorbe mal y da diarrea fácil, citrato y glicinato de magnesio mejor',
    'Counts supplements + fortified foods only, as elemental magnesium; magnesium oxide absorbs poorly and easily causes diarrhoea, magnesium citrate/glycinate are better',
  ),
  '周表按有效日均15–100µg/天显示并列最高日；D3比D2更能提高血25(OH)D，随含脂餐吃；以验血为准': (
    'La vista semanal muestra la media de días válidos frente a 15-100 µg/día con el día máximo; la D3 sube más la 25(OH)D en sangre que la D2, tómala con una comida con grasa; manda el análisis de sangre',
    'Weekly view shows valid-day average against 15-100 µg/day with the highest day; D3 raises blood 25(OH)D more than D2, take with a fatty meal; blood test decides',
  ),
  '周表按有效日均对400mg/天显示并列最高日；单次参考200mg，同餐事件累积判定': (
    'La vista semanal muestra la media de días válidos frente a 400 mg/día con el día máximo; referencia por toma 200 mg, juicio por acumulación del evento de la misma comida',
    'Weekly view shows valid-day average against 400 mg/day with the highest day; single-dose reference 200 mg, judged by same-meal event accumulation',
  ),
  '周表按有效日均对45–60%能量区间（按所选日计划换算）显示并列最高日': (
    'La vista semanal muestra la media de días válidos frente al rango 45-60% de la energía (convertido según el plan del día elegido) con el día máximo',
    'Weekly view shows valid-day average against the 45-60% of energy range (converted by the selected-day plan) with the highest day',
  ),
  '周表按有效日均对<1%能量参考上限显示并列最高日，非硬上限': (
    'La vista semanal muestra la media de días válidos frente al tope de referencia <1% de la energía con el día máximo; no es un tope duro',
    'Weekly view shows valid-day average against the <1% of energy reference cap with the highest day; not a hard cap',
  ),
  '周表按有效日均对<2000mg/天（严格小于）显示并列最高日；盐=钠×2.5换算显示，不重复累计': (
    'La vista semanal muestra la media de días válidos frente a <2000 mg/día (estrictamente menor) con el día máximo; la sal se muestra convertida, sal = sodio x2,5, sin doble conteo',
    'Weekly view shows valid-day average against <2000 mg/day (strictly less) with the highest day; salt shown converted, salt = sodium x2.5, never double-counted',
  ),
  '周表按有效日均对EFSA成人AI 25g/天（生效参考，唯一判定母）显示并列最高日；个人目标如30g/38g只作参考，不双判定': (
    'La vista semanal muestra la media de días válidos frente a la IA adulta EFSA 25 g/día (referencia vigente, único denominador de juicio) con el día máximo; metas personales como 30 g/38 g son solo referencia, sin doble juicio',
    'Weekly view shows valid-day average against EFSA adult AI 25 g/day (effective reference, sole judging denominator) with the highest day; personal goals such as 30 g/38 g are reference only, never a second verdict',
  ),
  '周表按有效日均对≤10%能量参考上限（按所选日计划换算）显示并列最高日，非硬上限': (
    'La vista semanal muestra la media de días válidos frente al tope de referencia máx. 10% de la energía (convertido según el plan del día elegido) con el día máximo; no es un tope duro',
    'Weekly view shows valid-day average against the at-most-10% of energy reference cap (converted by the selected-day plan) with the highest day; not a hard cap',
  ),
  '周表按有效日均对总脂肪20–35%能量区间显示并列最高日；区间不是上限，饱和脂肪另看T3': (
    'La vista semanal muestra la media de días válidos frente al rango de grasa total 20-35% de la energía con el día máximo; el rango no es un tope, la grasa saturada se mira en T3',
    'Weekly view shows valid-day average against the total-fat 20-35% of energy range with the highest day; a range is not a cap, saturated fat is read in T3',
  ),
  '周表按有效日均对所选日计划显示并列最高日/覆盖；无计划时EFSA参考体型AR 2220–2560 kcal/天，非硬上限': (
    'La vista semanal muestra la media de días válidos frente al plan del día elegido con día máximo/cobertura; sin plan, AR EFSA de cuerpo de referencia 2220-2560 kcal/día, no un tope duro',
    'Weekly view shows valid-day average against the selected-day plan with highest day/coverage; with no plan, EFSA reference-body AR 2220-2560 kcal/day, not a hard cap',
  ),
  '总水2.5L/天（含食物水分）；周表按有效日均显示并列最高日': (
    'Agua total 2,5 L/día (incluye agua de alimentos); la vista semanal muestra la media de días válidos con el día máximo',
    'Total water 2.5 L/day (incl. food water); weekly view shows valid-day average with the highest day',
  ),
  '总脂肪区间20–35%能量（按所选日计划换算，无计划回退维持消耗，资料缺失回退2000 kcal约44–78g）；区间不是上限，饱和脂肪另按≤10%能量参考上限看': (
    'Rango de grasa total 20-35% de la energía (convertido según el plan del día elegido; sin plan, gasto de mantenimiento; sin datos, reserva 2000 kcal, aprox. 44-78 g); el rango no es un tope, la grasa saturada se mira por su tope de referencia máx. 10% de la energía',
    'Total-fat range 20-35% of energy (converted by the selected-day plan; no plan falls back to maintenance expenditure; missing data falls back to 2000 kcal, about 44-78 g); a range is not a cap, saturated fat is read by its at-most-10% of energy reference cap',
  ),
  '所有来源合计': ('Suma de todas las fuentes', 'All sources combined'),
  '按上限管不凑建议量：EFSA 2025安全摄入水平3.3mg/天（安全水平非UL）；AI约0.05mg/kg（男3.4/女2.9mg/天）高于安全量，证据未收敛；茶和含氟水是主要变量，普通饮食不用专门补': (
    'Se gestiona por el tope, sin perseguir la cantidad recomendada: nivel seguro de ingesta EFSA 2025 3,3 mg/día (nivel seguro, no UL); IA aprox. 0,05 mg/kg (hombres 3,4 / mujeres 2,9 mg/día) por encima del nivel seguro, evidencia sin converger; té y agua fluorada son las variables principales, la dieta ordinaria no necesita aporte especial',
    'Managed by the cap, not by chasing the recommended amount: EFSA 2025 safe intake level 3.3 mg/day (safe level, not a UL); AI about 0.05 mg/kg (men 3.4 / women 2.9 mg/day) sits above the safe level, evidence not converged; tea and fluoridated water are the main variables, an ordinary diet needs no special top-up',
  ),
  '按元素碘；单日尖峰有意义；海藻海带、牛奶波动大': (
    'Como yodo elemental; un pico de un día importa; algas/kelp y leche varían mucho',
    'As elemental iodine; a one-day spike matters; seaweed/kelp and milk vary widely',
  ),
  '无推荐量，EFSA/IOM未设UL（官方未设）；β-胡萝卜素补剂<15mg/天EFSA 2012认为无安全顾虑（非UL），吸烟者慎用补剂；不计入维生素A上限；β-胡萝卜素专属字段按6:1计入T4总活性，泛类胡萝卜素不等价于β-胡萝卜素不换算': (
    'Sin cantidad recomendada; EFSA/IOM no fijaron UL (sin fijar oficialmente); suplemento de betacaroteno <15 mg/día sin preocupación de seguridad según EFSA 2012 (no es UL), fumadores cuidado con el suplemento; no cuenta en el tope de vitamina A; el campo específico de betacaroteno cuenta 6:1 en la actividad total T4, los carotenoides generales no equivalen a betacaroteno y no se convierten',
    'No recommended amount; EFSA/IOM set no UL (officially unset); beta-carotene supplement <15 mg/day considered no safety concern by EFSA 2012 (not a UL), smokers be careful with supplements; not counted in the vitamin A cap; the dedicated beta-carotene field counts 6:1 into T4 total activity, generic carotenoids are not beta-carotene and are not converted',
  ),
  '未设上限': ('Sin tope fijado', 'No cap set'),
  '未设上限；加工食品磷酸盐添加剂吸收近乎完全，要留意': (
    'Sin tope fijado; los fosfatos aditivos de procesados se absorben casi por completo, ojo',
    'No cap set; phosphate additives in processed foods absorb almost completely, take care',
  ),
  '未设上限；单次吸收有限，宜分散吃；补剂高剂量靠约1%被动吸收': (
    'Sin tope fijado; la absorción por toma es limitada, mejor repartir; dosis altas de suplemento dependen de aprox. 1% de absorción pasiva',
    'No cap set; per-dose absorption is limited, spread intake; high supplement doses rely on about 1% passive absorption',
  ),
  '未设上限；蛋和牛奶是主力来源': (
    'Sin tope fijado; huevo y leche son las fuentes principales',
    'No cap set; eggs and milk are the main sources',
  ),
  '未设上限；蛋要煮熟，生蛋清含抗生物素蛋白': (
    'Sin tope fijado; cocina bien el huevo, la clara cruda contiene avidina',
    'No cap set; cook eggs through, raw egg white contains avidin',
  ),
  '氯AI成人约3.1g/天，日常随钠一起控制即可，不单独凑': (
    'IA de cloruro adulta aprox. 3,1 g/día; en el día a día contrólalo junto con el sodio, sin perseguirlo solo',
    'Adult chloride AI about 3.1 g/day; day to day control it together with sodium, do not chase it alone',
  ),
  '游离糖已知下界（同日表口径）；周表按有效日均对<10%能量参考上限（按所选日计划换算）显示并列最高日，估算另列': (
    'Mínimo conocido de azúcares libres (mismo criterio que la vista diaria); la vista semanal muestra la media de días válidos frente al tope de referencia <10% de la energía (convertido según el plan del día elegido) con el día máximo, estimaciones aparte',
    'Free-sugars known lower bound (same basis as the daily view); weekly view shows valid-day average against the <10% of energy reference cap (converted by the selected-day plan) with the highest day, estimates listed separately',
  ),
  '游离糖已知下界：已报游离糖/添加糖全计，果汁/蜂蜜/糖浆全糖全计，同条取较大者；未知项另计缺项数，估算另列不混入下界。参考上限<10%能量（按所选日计划换算，无计划回退维持/2000 kcal），非硬上限，越低越好；EFSA未设上限；乳糖/完整水果天然糖不计': (
    'Mínimo conocido de azúcares libres: los azúcares libres/añadidos declarados cuentan enteros, el azúcar total de zumo/miel/jarabe cuenta entero, en el mismo registro se toma el mayor; los desconocidos se cuentan como huecos aparte, las estimaciones van aparte y no entran en el mínimo. Tope de referencia <10% de la energía (convertido según el plan del día elegido; sin plan, reserva mantenimiento/2000 kcal), no un tope duro, cuanto menos mejor; EFSA no fijó tope; lactosa y azúcar natural de fruta entera no cuentan',
    'Free-sugars known lower bound: reported free/added sugar counts in full, total sugar of juice/honey/syrup counts in full, the largest within one entry; unknowns counted separately as missing items, estimates listed separately and never mixed into the bound. Reference cap <10% of energy (converted by the selected-day plan; no plan falls back to maintenance/2000 kcal), not a hard cap, lower is better; EFSA set no cap; lactose and whole-fruit natural sugars do not count',
  ),
  '烟酰胺，只计补剂+强化食品': (
    'Nicotinamida, cuenta solo suplementos + alimentos fortificados',
    'Nicotinamide, counts supplements + fortified foods only',
  ),
  '烟酰胺，只计补剂+强化食品；周表按最高日判日UL 900mg': (
    'Nicotinamida, cuenta solo suplementos + alimentos fortificados; la vista semanal juzga el día máximo contra el UL diario 900 mg',
    'Nicotinamide, counts supplements + fortified foods only; weekly view judges the highest day against the daily UL 900 mg',
  ),
  '烟酸（形式）EFSA UL 10mg/天，只计补剂+强化食品；周表按最高日判，未分型NE待核不计入': (
    'Ácido nicotínico (forma) UL EFSA 10 mg/día, cuenta solo suplementos + alimentos fortificados; la vista semanal juzga el día máximo, el NE sin tipificar queda por verificar y no cuenta',
    'Nicotinic acid (form) EFSA UL 10 mg/day, counts supplements + fortified foods only; weekly view judges the highest day, untyped NE stays to-verify and does not count',
  ),
  '烟酸（形式）EFSA UL 10mg/天：分母只计补剂+强化食品中的烟酸形式，普通食物NE不计；未分型NE待核、不计入此行比例（524%类读数是补剂形式超UL，不是全来源烟酸超量）': (
    'Ácido nicotínico (forma) UL EFSA 10 mg/día: el denominador cuenta solo la forma de ácido nicotínico en suplementos + alimentos fortificados, el NE de comida ordinaria no cuenta; el NE sin tipificar queda por verificar y fuera de esta proporción (lecturas tipo 524% son la forma de suplemento sobre el UL, no niacina total sobre el límite)',
    'Nicotinic acid (form) EFSA UL 10 mg/day: denominator counts only the nicotinic-acid form in supplements + fortified foods, ordinary-food NE does not count; untyped NE stays to-verify and outside this ratio (readings like 524% are the supplement form over the UL, not all-source niacin over a cap)',
  ),
  '生效参考EFSA成人AI 25g/天（本行唯一判定母）；个人目标如30g/38g只作参考，不双判定；未设上限': (
    'Referencia vigente IA adulta EFSA 25 g/día (único denominador de juicio de esta fila); metas personales como 30 g/38 g solo referencia, sin doble juicio; sin tope fijado',
    'Effective reference EFSA adult AI 25 g/day (sole judging denominator of this row); personal goals such as 30 g/38 g reference only, never a second verdict; no cap set',
  ),
  '生效参考EFSA成人PRI 950mg/天（本行唯一下限判定母，65岁以上取IOM老年人RDA 1200mg，见定义标注）；个人目标如1000mg只作参考，不双判定；所有来源合计，按元素钙；单次≤500mg吸收更好；菠菜含草酸钙吸收差别算满；碳酸钙随餐、柠檬酸钙可空腹；与铁、锌补剂间隔约2小时': (
    'Referencia vigente PRI adulta EFSA 950 mg/día (único denominador de juicio del mínimo de esta fila; desde los 65 años RDA IOM de mayores 1200 mg, ver etiqueta de definición); metas personales como 1000 mg solo referencia, sin doble juicio; suma de todas las fuentes, como calcio elemental; por toma máx. 500 mg se absorbe mejor; la espinaca lleva oxalato y su calcio se absorbe distinto, no lo cuentes lleno; carbonato de calcio con comida, citrato en ayunas; separa unas 2 horas de suplementos de hierro y zinc',
    'Effective reference EFSA adult PRI 950 mg/day (sole judging denominator for this row floor; from age 65 IOM older-adult RDA 1200 mg, see definition label); personal goals such as 1000 mg reference only, never a second verdict; all sources combined, as elemental calcium; at most 500 mg per dose absorbs better; spinach carries oxalate so its calcium absorbs differently, do not count it full; calcium carbonate with food, calcium citrate can be fasting; keep about 2 hours from iron and zinc supplements',
  ),
  '甲基汞每周≤1.3µg/kg体重': (
    'Metilmercurio máx. 1,3 µg/kg de peso por semana',
    'Methylmercury at most 1.3 µg/kg body weight per week',
  ),
  '磷AI 550mg/日；EFSA未设营养素UL；磷酸盐ADI尚未评估': (
    'IA de fósforo 550 mg/día; EFSA no fijó UL del nutriente; la IDA de fosfatos aún sin evaluar',
    'Phosphorus AI 550 mg/day; EFSA set no nutrient UL; phosphate ADI not yet evaluated',
  ),
  '磷酸盐组ADI（按膳食总磷估算）40mg元素磷/kg体重/日（EFSA 2019，天然+添加）；添加磷另列明细，未知不妨碍总磷判断；中重度肾功能下降不套用': (
    'IDA de grupo de fosfatos (estimada por el fósforo dietético total) 40 mg de fósforo elemental/kg de peso/día (EFSA 2019, natural + añadido); el fósforo añadido se detalla aparte, lo desconocido no impide juzgar el fósforo total; no aplicar con función renal moderada-grave reducida',
    'Phosphate group ADI (estimated from total dietary phosphorus) 40 mg elemental phosphorus/kg body weight/day (EFSA 2019, natural + added); added phosphorus detailed separately, unknowns do not block the total-phosphorus verdict; do not apply with moderate-severe reduced kidney function',
  ),
  '补充DHA专项安全水平1000mg/日（非UL）：逐来源EPA/DHA<0.3才计，EPA未知待核，食物DHA不计': (
    'Nivel seguro específico de DHA suplementario 1000 mg/día (no UL): cuenta solo si por fuente EPA/DHA <0,3, EPA desconocido queda por verificar, el DHA de comida no cuenta',
    'Supplemental DHA specific safe level 1000 mg/day (not a UL): counts only when per-source EPA/DHA <0.3, unknown EPA stays to-verify, food DHA does not count',
  ),
  '补剂+强化食品来源复核：计入T2钙2500mg总量上限（同一数值，非补剂单独上限）；本行只看补剂来源量': (
    'Revisión de fuentes suplemento + fortificado: cuenta en el tope total de calcio T2 2500 mg (mismo valor, no un tope solo de suplementos); esta fila mira solo la cantidad de fuentes suplementarias',
    'Supplement + fortified source review: counts into the T2 calcium total cap 2500 mg (same value, not a supplement-only cap); this row shows supplement-source amount only',
  ),
  '资料缺失时为EFSA参考体型AR范围2220–2560 kcal；资料齐全时按个人TDEE±10%参考带（非硬上限）；能量百分比项按个人TDEE换算（缺失回退2000 kcal），不按已记录能量缩': (
    'Sin datos, rango AR EFSA de cuerpo de referencia 2220-2560 kcal; con datos completos, banda de referencia TDEE personal ±10% (no un tope duro); los porcentajes de energía se convierten según el TDEE personal (sin datos, reserva 2000 kcal), sin escalar por la energía registrada',
    'Missing data: EFSA reference-body AR range 2220-2560 kcal; complete data: personal TDEE ±10% reference band (not a hard cap); energy-percent rows convert by personal TDEE (missing falls back to 2000 kcal), never scaled by recorded energy',
  ),
  '铜ADI 0.07mg/kg体重/日（EFSA 2023，全来源元素铜）；成人UL 5mg/日与AI见周表，三视图并列不相加；无体重只暂停本行': (
    'IDA de cobre 0,07 mg/kg de peso/día (EFSA 2023, cobre elemental de todas las fuentes); UL adulto 5 mg/día e IA en la vista semanal, tres vistas en paralelo sin sumarse; sin peso solo se pausa esta fila',
    'Copper ADI 0.07 mg/kg body weight/day (EFSA 2023, all-source elemental copper); adult UL 5 mg/day and AI in the weekly view, three views side by side never added; no weight pauses this row only',
  ),
  '铬EFSA未设建议量，不必单独操心': (
    'EFSA no fijó cantidad recomendada de cromo; no hace falta vigilarlo solo',
    'EFSA set no recommended chromium amount; no need to track it alone',
  ),
  '镉每周≤2.5µg/kg体重': (
    'Cadmio máx. 2,5 µg/kg de peso por semana',
    'Cadmium at most 2.5 µg/kg body weight per week',
  ),
};

/// Headline / detail phrase localization (fix26.48, row27):
/// amount, bound, estimate-secondary, LOD, zinc-tier,
/// energy-plan, personal-energy-basis, estimate-crossing and
/// measured/estimate detail labels are composed in Simplified
/// Chinese by the adapter (not editable in this batch). The
/// panels run the composed string through here for es/en:
/// ordered longest-first phrase replacement over every
/// template fragment the adapter can emit, plus date/count
/// patterns. Numbers, units and verdicts are untouched —
/// only the wording around them changes. Simplified is
/// verbatim; Traditional glyph-converts the fragments
/// (fix26.48 row27, never English).
/// User food names inside detail lines are data, not UI
/// wording, and pass through unchanged.
String budgetHeadlineText(Locale locale, String zhText) =>
    _budgetPhraseText(locale, zhText);

/// Percent-label prefixes the adapter prepends to the already
/// localized base label （含估算/已知/区间上界/...), plus the
/// two bare labels （占计划/最高日占当日参考）.
String budgetPercentLabelText(Locale locale, String? label) {
  if (label == null) return '';
  if (locale.languageCode == 'zh') {
    if (!isTraditionalChinese(locale)) return label;
    var out = label;
    const hantPrefixes = {
      '占计划': '占計劃',
      '最高日占当日参考': '最高日佔當日參考',
      '区间上界': '區間上界',
      '有效日均': '有效日均',
      '含估算': '含估算',
      '已知至少': '已知至少',
      '已知': '已知',
      '至少': '至少',
    };
    for (final e in hantPrefixes.entries) {
      if (out.startsWith(e.key)) {
        out = e.value + out.substring(e.key.length);
        break;
      }
    }
    return out;
  }
  final es = locale.languageCode == 'es';
  // fix26.71: composite weekly label 有效日均·<inner> — localise
  // both layers so no Chinese leaks into es/en.
  if (label.startsWith('有效日均·')) {
    final inner = budgetPercentLabelText(locale, label.substring(5));
    return '${es ? 'media de días válidos' : 'valid-day average'} · $inner';
  }
  const prefixes = <(String, String, String)>[
    (
      '最高日占当日参考',
      'día máximo frente a la referencia diaria',
      'highest day vs daily reference',
    ),
    ('占计划', 'del plan', 'of plan'),
    ('区间上界', 'tope del intervalo ', 'interval top '),
    ('有效日均', 'media de días válidos ', 'valid-day average '),
    ('含估算', 'incl. estimación ', 'incl. estimate '),
    ('已知至少', 'conocido, al menos ', 'known, at least '),
    ('已知', 'conocido ', 'known '),
    ('至少', 'al menos ', 'at least '),
  ];
  for (final (zh, esText, enText) in prefixes) {
    if (label.startsWith(zh)) {
      return '${es ? esText : enText}${label.substring(zh.length)}';
    }
  }
  return label;
}

/// Estimate-crossing status line (adapter Zh wording) in
/// es/en; Simplified/Traditional keep the original.
String budgetEstimateCrossingText(
  Locale locale,
  BudgetEstimateCrossing crossing, {
  String? nutrientId,
}) {
  if (locale.languageCode == 'zh') {
    final zh = budgetEstimateCrossingLabelZh(crossing, nutrientId: nutrientId);
    return isTraditionalChinese(locale) ? toTraditionalGlyphs(zh) : zh;
  }
  final pollutant = nutrientId == 'methylmercury' || nutrientId == 'cadmium';
  if (locale.languageCode == 'es') {
    return switch (crossing) {
      BudgetEstimateCrossing.none => '',
      BudgetEstimateCrossing.mayExceed =>
        'Con estimación puede superar el tope (medido sin superar, juicio por lo medido)'
            '${pollutant ? '; se aconseja evitar seguir ingiriendo alimentos con este contaminante' : ''}',
      BudgetEstimateCrossing.mayReachStrictLine =>
        'Con estimación justo en el tope, sin cumplir el tope estricto (medido sin llegar, juicio por lo medido)',
    };
  }
  return switch (crossing) {
    BudgetEstimateCrossing.none => '',
    BudgetEstimateCrossing.mayExceed =>
      'Including estimates may exceed the cap (measured under, judged on measured)'
          '${pollutant ? '; advised to avoid further foods containing this contaminant' : ''}',
    BudgetEstimateCrossing.mayReachStrictLine =>
      'Including estimates exactly at the cap, strict cap not met (measured under, judged on measured)',
  };
}

/// Missing-record detail line; [detail] is the food label
/// (user data) and [nutrientName] already localized.
String budgetMissingDetailText(
  Locale locale,
  String detail,
  String nutrientName,
) {
  // fix26.48 (row27): the detail label itself can carry system
  // Chinese ('未命名食物 2片'); localise those parts, user food
  // names pass through as data.
  final localDetail = budgetFoodNameText(locale, detail);
  if (locale.languageCode == 'zh') {
    return isTraditionalChinese(locale)
        ? '· $localDetail $nutrientName未知（未標註，不按0計；明確0不會列入）'
        : budgetMissingDetailLabelZh(localDetail, nutrientName);
  }
  return locale.languageCode == 'es'
      ? '· $localDetail $nutrientName desconocido (sin declarar, no cuenta como 0; el 0 explícito no se lista)'
      : '· $localDetail $nutrientName unknown (unreported, not counted as 0; explicit 0 is never listed)';
}

/// Display name for a detail-line food label (fix26.48 row27):
/// system-generated names (unnamed, quick water, food-library
/// entries stored under their Chinese name, 【估算】 prefix)
/// render in the UI language; user-typed names are data and
/// pass through unchanged.
String budgetFoodNameText(Locale locale, String name) {
  var out = name;
  final hant = isTraditionalChinese(locale);
  if (locale.languageCode == 'zh') {
    if (hant) {
      out = out
          .replaceAll('快速饮水', '快速飲水')
          .replaceAll('胶囊', '膠囊')
          .replaceAll('【估算】', '【估算】');
    }
    return out;
  }
  final es = locale.languageCode == 'es';
  out = out
      .replaceAll('（未命名食物）', es ? '(sin nombre)' : '(unnamed food)')
      .replaceAll('未命名食物', es ? 'alimento sin nombre' : 'unnamed food')
      .replaceAll('快速饮水', es ? 'agua rápida' : 'quick water')
      .replaceAll('【估算】', es ? '[estimado] ' : '[estimate] ');
  // Food-library entries logged under their Chinese name.
  for (final entry in foodLibraryPhaseA) {
    if (out == entry.nameZh) return es ? entry.nameEs : entry.nameEn;
  }
  // Dose units riding in a missing-detail label ('2片').
  out = _budgetPhraseText(locale, out);
  return out;
}

/// Matched food-library entry label ('菠菜（生）（Spinach, raw）')
/// in the UI language (fix26.48 row27).
String budgetMatchedEntryText(Locale locale, String matched) {
  if (locale.languageCode == 'zh') {
    return isTraditionalChinese(locale)
        ? toTraditionalGlyphs(matched)
        : matched;
  }
  // '<nameZh>（<usdaDescription>）' — nameZh itself may carry
  // full-width parentheses ('菠菜（生）'), so match by library
  // prefix, never by a naive parenthesis split.
  final trimmed = matched.trim();
  for (final entry in foodLibraryPhaseA) {
    final prefix = '${entry.nameZh}（';
    if (trimmed.startsWith(prefix) && trimmed.endsWith('）')) {
      final usda = trimmed.substring(prefix.length, trimmed.length - 1);
      final local = locale.languageCode == 'es' ? entry.nameEs : entry.nameEn;
      return '$local ($usda)';
    }
  }
  return budgetFoodNameText(locale, matched);
}

/// Measured/estimate detail source+basis labels composed by
/// the adapter, localized by the same phrase layer.
String budgetDetailLabelText(Locale locale, String zhText) =>
    _budgetPhraseText(locale, zhText);

String _budgetPhraseText(Locale locale, String text) {
  if (text.isEmpty) return text;
  if (locale.languageCode == 'zh') {
    return isTraditionalChinese(locale) ? toTraditionalGlyphs(text) : text;
  }
  final es = locale.languageCode == 'es';
  var out = text;
  // Embedded zinc note inside the headline: localize whole
  // note shapes first so fragments cannot half-translate.
  out = out.replaceAllMapped(
    RegExp(r'EFSA锌PRI.*?UL 25mg/天独立不变'),
    (m) => budgetEngineNoteText(locale, m[0]),
  );
  // Intake amount labels (row27 tail): dose units and the
  // density-estimate suffix ride inside amountLabel/basisLabel
  // ('2片', '250ml（估算）', '每片 500mg × 2片') and must not leak
  // bare Chinese into es/en detail lines.
  out = out.replaceAll('（估算）', es ? ' (estimado)' : ' (estimate)');
  out = out.replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)(胶囊|粒|片|份|颗)'), (m) {
    final word = switch (m[2]) {
      '胶囊' => es ? 'cápsula' : 'capsule',
      '片' => es ? 'comprimido' : 'tablet',
      '份' => es ? 'porción' : 'serving',
      '颗' => es ? 'unidad' : 'piece',
      _ => es ? 'unidad' : 'dose',
    };
    return '${m[1]} $word';
  });
  // Dates: 最高日 3月5日 -> es día máximo 5/3, en highest day 3/5.
  out = out.replaceAllMapped(RegExp(r'最高日 (\d+)月(\d+)日'), (m) {
    return es ? 'día máximo ${m[2]}/${m[1]}' : 'highest day ${m[1]}/${m[2]}';
  });
  out = out.replaceAllMapped(RegExp(r'(\d+)月(\d+)日'), (m) {
    return es ? '${m[2]}/${m[1]}' : '${m[1]}/${m[2]}';
  });
  // Longest fragment first: a short fragment （上限/盐/已知）
  // must never half-translate a longer template containing it.
  final phrases = [..._budgetPhrases]
    ..sort((a, b) => b.$1.length.compareTo(a.$1.length));
  for (final (zh, esText, enText) in phrases) {
    if (out.contains(zh)) out = out.replaceAll(zh, es ? esText : enText);
  }
  // Count patterns left after phrase replacement.
  out = out.replaceAllMapped(RegExp(r'另有(\d+)项'), (m) {
    return es ? 'con ${m[1]} más' : 'plus ${m[1]} more';
  });
  out = out.replaceAllMapped(RegExp(r'(\d+)项'), (m) {
    return es ? '${m[1]} elementos' : '${m[1]} items';
  });
  out = out.replaceAllMapped(RegExp(r'(\d+)条'), (m) {
    return es ? '${m[1]} registros' : '${m[1]} records';
  });
  out = out.replaceAllMapped(RegExp(r'(\d+)/7天'), (m) {
    return es ? '${m[1]}/7 días' : '${m[1]}/7 days';
  });
  out = out.replaceAllMapped(RegExp(r'有效(\d+)天'), (m) {
    return es ? '${m[1]} días válidos' : '${m[1]} valid days';
  });
  return out;
}

/// Ordered longest-first: (Simplified fragment, Spanish,
/// English). Every adapter template fragment with Chinese
/// wording is listed; see the row27 audit for the inventory.
const List<(String, String, String)> _budgetPhrases = [
  // Personal-energy basis (calculation notes).
  (
    '总能量行、饱和脂肪/游离糖等能量百分比项都按此计划换算',
    'la fila de energía total y los porcentajes de energía como grasa saturada/azúcares libres se convierten según este plan',
    'the total-energy row and energy-percent rows such as saturated fat/free sugars convert against this plan',
  ),
  (
    '用户资料不完整（年龄/性别/体重/身高/活动量缺一不可）',
    'datos de usuario incompletos (edad/sexo/peso/altura/actividad, todos necesarios)',
    'user data incomplete (age/sex/weight/height/activity all required)',
  ),
  (
    '总能量与能量百分比项按全天参考',
    'energía total y porcentajes de energía convertidos con la referencia de día completo ',
    'total energy and energy-percent rows converted with the whole-day reference ',
  ),
  (
    '能量百分比项（总脂肪20–35%、饱和脂肪≤10%等）按此TDEE换算',
    'los porcentajes de energía (grasa total 20-35%, grasa saturada máx. 10%, etc.) se convierten según este TDEE',
    'energy-percent rows (total fat 20-35%, saturated fat at most 10%, etc.) convert against this TDEE',
  ),
  (
    '维持消耗未知（资料不完整）',
    'gasto de mantenimiento desconocido (datos incompletos)',
    'maintenance expenditure unknown (data incomplete)',
  ),
  (
    '与日记页顶同一计划',
    'el mismo plan que arriba en el diario',
    'the same plan as the diary header',
  ),
  (
    '实际供能比按已记录能量另列',
    'la proporción real de energía se lista según la energía registrada',
    'actual energy shares listed from recorded energy',
  ),
  (
    '只作参考，不作分母；参考值非硬上限',
    'solo como referencia, no como denominador; el valor de referencia no es un tope duro',
    'reference only, never the denominator; reference values are not hard caps',
  ),
  (
    '参考值非硬上限',
    'el valor de referencia no es un tope duro',
    'reference values are not hard caps',
  ),
  (
    '换算（回退值，非个人目标）',
    ' (valor de reserva, no una meta personal)',
    ' (fallback value, not a personal goal)',
  ),
  (
    '维持消耗估算约',
    'gasto de mantenimiento estimado aprox. ',
    'estimated maintenance expenditure about ',
  ),
  (
    '总能量按个人TDEE约',
    'energía total según el TDEE personal, aprox. ',
    'total energy by personal TDEE, about ',
  ),
  (
    '分母为所选日计划',
    'Denominador: plan del día elegido ',
    'Denominator: selected-day plan ',
  ),
  ('分母为计划', 'Denominador: plan ', 'Denominator: plan '),
  // fix26.63: weekly daily-rule peak wording (fix26.61) leaked
  // Chinese into es/en headlines.
  (
    '含估算最高日约',
    'día máximo incl. estimación aprox. ',
    'highest day incl. estimate about ',
  ),
  ('活动系数×', 'factor de actividad x', 'activity factor x'),
  (
    'IOM 2005 PAL分档代表值，与资料中的活动量档位一致',
    'valor representativo de nivel PAL IOM 2005, coherente con el nivel de actividad del perfil',
    'IOM 2005 PAL tier representative value, matching the profile activity tier',
  ),
  (
    '男 BMR=10×体重kg+6.25×身高cm−5×年龄+5',
    'hombre BMR=10xpeso kg+6,25xaltura cm-5xedad+5',
    'male BMR=10xweight kg+6.25xheight cm-5xage+5',
  ),
  (
    '女 BMR=10×体重kg+6.25×身高cm−5×年龄−161',
    'mujer BMR=10xpeso kg+6,25xaltura cm-5xedad-161',
    'female BMR=10xweight kg+6.25xheight cm-5xage-161',
  ),
  ('BMR约', 'BMR aprox. ', 'BMR about '),
  ('「久坐」档', ' nivel «sedentario»', ' "sedentary" tier'),
  ('「低活动」档', ' nivel «actividad baja»', ' "low activity" tier'),
  ('「非常活跃」档', ' nivel «muy activo»', ' "very active" tier'),
  ('「活跃」档', ' nivel «activo»', ' "active" tier'),
  // Bound labels.
  (
    '（EFSA UL，只计补剂+强化食品中的烟酸形式；普通食物NE不计，未分型NE待核、不计入此比例）',
    'tope (UL EFSA, cuenta solo la forma de ácido nicotínico en suplementos + fortificados; el NE de comida ordinaria no cuenta, el NE sin tipificar queda por verificar y fuera de esta proporción)',
    'cap (EFSA UL, counts only the nicotinic-acid form in supplements + fortified foods; ordinary-food NE does not count, untyped NE stays to-verify and outside this ratio)',
  ),
  (
    '下限为IOM老年人RDA（65岁以上，生效参考）',
    'el mínimo es la RDA IOM de mayores (desde los 65 años, referencia vigente)',
    'floor is the IOM older-adult RDA (from age 65, effective reference)',
  ),
  (
    '下限为EFSA成人PRI（生效参考）',
    'el mínimo es la PRI adulta EFSA (referencia vigente)',
    'floor is the EFSA adult PRI (effective reference)',
  ),
  (
    '个人目标如1000mg只作参考，不双判定',
    'metas personales como 1000 mg solo referencia, sin doble juicio',
    'personal goals such as 1000 mg reference only, never a second verdict',
  ),
  (
    'EFSA成人AI，生效参考；个人目标如30g/38g只作参考，不双判定',
    'IA adulta EFSA, referencia vigente; metas personales como 30 g/38 g solo referencia, sin doble juicio',
    'EFSA adult AI, effective reference; personal goals such as 30 g/38 g reference only, never a second verdict',
  ),
  (
    'IOM 19+岁UL 2000mg/日（全来源；本行计全来源）',
    'UL IOM 19+ años 2000 mg/día (todas las fuentes; esta fila cuenta todas las fuentes)',
    'IOM age 19+ UL 2000 mg/day (all sources; this row counts all sources)',
  ),
  (
    'IOM 19+岁UL 3500mg/日（全来源）',
    'UL IOM 19+ años 3500 mg/día (todas las fuentes)',
    'IOM age 19+ UL 3500 mg/day (all sources)',
  ),
  (
    'IOM 19+岁UL 4000mg/日（全来源）',
    'UL IOM 19+ años 4000 mg/día (todas las fuentes)',
    'IOM age 19+ UL 4000 mg/day (all sources)',
  ),
  (
    '已开启判定，非EFSA硬上限',
    'juicio activado, no un tope duro EFSA',
    'judgement on, not an EFSA hard cap',
  ),
  (
    '默认关，未开启不判定',
    'desactivado por defecto, sin juicio mientras esté apagado',
    'off by default, no judgement while off',
  ),
  (
    '上限为安全水平，非硬上限/非UL',
    'el tope es un nivel seguro, no un tope duro ni un UL',
    'cap is a safe level, not a hard cap or UL',
  ),
  ('参考区间', 'rango de referencia ', 'reference range '),
  ('非硬上限', 'no un tope duro', 'not a hard cap'),
  ('严格小于', 'estrictamente menor', 'strictly less'),
  (
    '外部机构参考',
    'referencia de institución externa',
    'external-institution reference',
  ),
  ('软参考', 'referencia blanda ', 'soft reference '),
  ('软上限', 'tope blando ', 'soft cap '),
  ('非EFSA硬上限', 'no un tope duro EFSA', 'not an EFSA hard cap'),
  ('安全水平', 'nivel seguro ', 'safe level '),
  ('参考上限', 'tope de referencia ', 'reference cap '),
  ('推荐量', 'cantidad recomendada ', 'recommended amount '),
  ('区间', 'rango ', 'range '),
  ('上限', 'tope ', 'cap '),
  ('界限', 'límite ', 'bound '),
  ('计划', 'plan ', 'plan '),
  ('%能量', '% de la energía', '% of energy'),
  ('/kg体重/周', '/kg de peso/semana', '/kg body weight/week'),
  ('/kg体重/日', '/kg de peso/día', '/kg body weight/day'),
  ('/天', '/día', '/day'),
  ('/日', '/día', '/day'),
  // Amount / missing / coverage.
  (
    '近7天无记录，暂无法评估',
    'sin registros en 7 días, no evaluable por ahora',
    'no records in 7 days, cannot assess yet',
  ),
  (
    '当日无记录，暂无法评估',
    'sin registros hoy, no evaluable por ahora',
    'no records today, cannot assess yet',
  ),
  (
    '不适用（本窗口无补剂+强化食品记录）',
    'no aplica (sin registros de suplementos+fortificados en esta ventana)',
    'not applicable (no supplement+fortified records in this window)',
  ),
  (
    '不适用（本窗口无各来源合计记录）',
    'no aplica (sin registros de todas las fuentes en esta ventana)',
    'not applicable (no all-source records in this window)',
  ),
  (
    '不适用（本窗口无食物端记录）',
    'no aplica (sin registros de alimentos en esta ventana)',
    'not applicable (no food records in this window)',
  ),
  (
    '不适用（本窗口无补剂端记录）',
    'no aplica (sin registros de suplementos en esta ventana)',
    'not applicable (no supplement records in this window)',
  ),
  (
    '项组成未知，实际可能更高',
    ' elementos de composición desconocida, puede ser más',
    ' items of unknown composition, may be higher',
  ),
  ('项未报此项', ' elementos sin declarar esto', ' items not reporting this'),
  ('项估算覆盖', ' elementos cubiertos por estimación', ' items estimate-covered'),
  ('项真未知', ' elementos realmente desconocidos', ' items truly unknown'),
  ('，实际可能更高', ', puede ser más', ', may be higher'),
  ('，非实测', ', no medido', ', not measured'),
  // fix26.72: standalone status words from guardline row
  // (无记录/不适用) must match whole before 记录 fragment,
  // else es/en leaked 无registros / 无recorded.
  ('无记录', 'sin registros', 'no records'),
  ('不适用', 'no aplica', 'not applicable'),
  ('记录', 'registros ', 'recorded '),
  ('有效能量', 'energía válida ', 'valid energy '),
  ('有效值', 'valores válidos ', 'valid values '),
  ('日均按有效', 'media según ', 'average over '),
  ('天，未知不算0', ' días, lo desconocido no es 0', ' days, unknown is not 0'),
  (
    '覆盖（有有效值或估算）',
    'cobertura (valor válido o estimación) ',
    'coverage (valid value or estimate) ',
  ),
  ('覆盖（有有效值）', 'cobertura (con valor válido) ', 'coverage (with valid value) '),
  ('周累计', 'total semanal ', 'weekly total '),
  ('周下界', 'mínimo semanal', 'weekly lower bound'),
  ('已知日均', 'media diaria conocida ', 'known daily average '),
  (
    '含估算日均约',
    'media diaria incl. estimación aprox. ',
    'daily average incl. estimate about ',
  ),
  ('日均', 'media diaria ', 'daily average '),
  ('已知至少', 'conocido, al menos ', 'known, at least '),
  ('已知', 'conocido ', 'known '),
  ('至少', 'al menos ', 'at least '),
  ('未知', 'desconocido', 'unknown'),
  ('另有', 'con ', 'plus '),
  ('≈盐', 'aprox. sal ', 'approx. salt '),
  ('盐', 'sal ', 'salt '),
  // Estimate secondary / crossing / adequacy.
  (
    '类别比例估算，非已确认游离糖，不混入下界；条形与%只计已知下界',
    'estimación por proporción de categoría, no azúcares libres confirmados, no entra en el mínimo; barra y % cuentan solo el mínimo conocido',
    'category-ratio estimate, not confirmed free sugars, never mixed into the bound; bar and % count the known lower bound only',
  ),
  (
    '不计入实测总计与百分比；含估算约',
    'no cuenta en el total medido ni en el porcentaje; incl. estimación aprox. ',
    'not counted in the measured total or percent; incl. estimate about ',
  ),
  (
    '建议避免继续摄入含该污染物的食物（估算口径，非实测超限）',
    'se aconseja evitar seguir ingiriendo alimentos con este contaminante (criterio de estimación, no exceso medido)',
    'advised to avoid further foods containing this contaminant (estimate basis, not a measured excess)',
  ),
  (
    '含估算可能达标，估算不算达标（判定按实测）',
    'con estimación puede alcanzar la meta, la estimación no cuenta como alcanzada (juicio por lo medido)',
    'including estimates may reach the target, estimates do not count as met (judged on measured)',
  ),
  (
    '含估算恰达参考上限，不满足严格上限',
    'con estimación justo en el tope de referencia, sin cumplir el tope estricto',
    'including estimates exactly at the reference cap, strict cap not met',
  ),
  (
    '含估算可能超过参考上限',
    'con estimación puede superar el tope de referencia',
    'including estimates may exceed the reference cap',
  ),
  (
    '含估算恰达上限，不满足严格上限',
    'con estimación justo en el tope, sin cumplir el tope estricto',
    'including estimates exactly at the cap, strict cap not met',
  ),
  (
    '含估算可能超过上限',
    'con estimación puede superar el tope',
    'including estimates may exceed the cap',
  ),
  (
    '估算另计周合计',
    'estimación aparte, total semanal ',
    'estimate listed separately, weekly total ',
  ),
  ('估算另计', 'estimación aparte ', 'estimate listed separately '),
  ('含估算约', 'incl. estimación aprox. ', 'incl. estimate about '),
  ('含估算', 'incl. estimación ', 'incl. estimate '),
  // Deferred / sulfite / nitrite / DHA / K2 / zinc tier.
  (
    '无数值额度（EFSA撤回临时ADI）',
    'sin cuota numérica (EFSA retiró la IDA temporal)',
    'no numeric quota (EFSA withdrew the temporary ADI)',
  ),
  (
    '最高日高于当日参考',
    'el día máximo supera la referencia diaria',
    'highest day above the daily reference',
  ),
  ('高于当日参考', 'por encima de la referencia diaria', 'above the daily reference'),
  (
    'DHA已记录但EPA未知待核，填EPA或声明纯DHA后计入专项',
    'DHA registrado pero EPA desconocido por verificar; rellena EPA o declara DHA puro para contar en el apartado específico',
    'DHA recorded but EPA unknown to verify; fill in EPA or declare pure DHA to count in the specific row',
  ),
  (
    '已知0.0（显式0），另有未知项未计',
    'conocido 0,0 (0 explícito), con elementos desconocidos sin contar',
    'known 0.0 (explicit 0), with unknown items not counted',
  ),
  (
    '本行只计补剂+强化食品，普通食物锌不计入本行，计入各来源合计行判定PRI植酸档位与UL',
    'esta fila cuenta solo suplementos + fortificados, el zinc de comida ordinaria no entra aquí y cuenta en la fila de todas las fuentes para el nivel de fitato PRI y el UL',
    'this row counts supplements + fortified foods only, ordinary-food zinc does not enter here and counts in the all-source row for the PRI phytate tier and UL',
  ),
  (
    '各来源合计（含普通食物）',
    'todas las fuentes (incluye comida ordinaria)',
    'all sources (incl. ordinary food)',
  ),
  ('（含普通食物）', ' (incluye comida ordinaria)', ' (incl. ordinary food)'),
  ('尚未评估', 'sin evaluar todavía', 'not yet evaluated'),
  // LOD interval.
  (
    '含检出限区间，下界定冲突、上界排除，中点不放行',
    'incluye intervalo de límite de detección: el extremo inferior decide el conflicto, el superior se excluye, el punto medio no aprueba',
    'includes detection-limit interval: lower bound decides conflict, upper bound excluded, midpoint never passes',
  ),
  (
    '含检出限区间',
    'incluye intervalo de límite de detección ',
    'includes detection-limit interval ',
  ),
  (
    '下界定冲突、上界排除，中点不放行',
    'el extremo inferior decide el conflicto, el superior se excluye, el punto medio no aprueba',
    'lower bound decides conflict, upper bound excluded, midpoint never passes',
  ),
  ('检出限区间', 'intervalo de límite de detección', 'detection-limit interval'),
  // Energy plan line.
  ('已记', 'registrado ', 'logged '),
  ('还差 约', 'faltan aprox. ', 'remaining about '),
  ('超出 约', 'exceso aprox. ', 'over by about '),
  ('还差', 'faltan ', 'remaining '),
  ('超出', 'exceso ', 'over by '),
  // Detail source/basis labels.
  (
    '盐/钠标签不一致：盐原值',
    'etiqueta sal/sodio incoherente: sal original ',
    'salt/sodium label mismatch: original salt ',
  ),
  ('钠原值', 'sodio original ', 'original sodium '),
  (
    '按所选盐计，钠原值保留不计；编辑可改选',
    'contado según la sal elegida, el sodio original se conserva sin contar; editable para cambiar la elección',
    'counted by the chosen salt, original sodium kept but not counted; edit to change the choice',
  ),
  (
    '按所选钠计，盐原值保留不计；编辑可改选',
    'contado según el sodio elegido, la sal original se conserva sin contar; editable para cambiar la elección',
    'counted by the chosen sodium, original salt kept but not counted; edit to change the choice',
  ),
  (
    '尚未选择，暂按钠原值计；编辑时请核对选择',
    'sin elegir aún, de momento cuenta el sodio original; comprueba y elige al editar',
    'not chosen yet, original sodium counted for now; check and choose when editing',
  ),
  (
    '游离糖已知下界（已报游离糖/添加糖全计，果汁/蜂蜜/糖浆全糖全计，取较大者）',
    'mínimo conocido de azúcares libres (azúcares libres/añadidos declarados enteros, azúcar total de zumo/miel/jarabe entero, se toma el mayor)',
    'free-sugars known lower bound (reported free/added sugar in full, total sugar of juice/honey/syrup in full, larger taken)',
  ),
  ('其中强化量', 'de ello cantidad fortificada ', 'of which fortified amount '),
  (
    '按强化来源计，只算一次',
    'contado como fuente fortificada, una sola vez',
    'counted as fortified source, once only',
  ),
  ('液体', 'líquido ', 'liquid '),
  ('含水比例', 'proporción de agua ', 'water-content ratio '),
  ('含水', 'agua ', 'water '),
  ('密度≈1估算', 'estimación densidad aprox. 1', 'density approx. 1 estimate'),
  ('纯水', 'agua pura ', 'pure water '),
  ('快速饮水', 'agua rápida', 'quick water'),
  ('未命名食物', 'alimento sin nombre', 'unnamed food'),
  ('标签实测', 'medido en etiqueta', 'label-measured'),
  (
    '用户/AI标注估算',
    'estimación marcada por usuario/IA',
    'user/AI-labelled estimate',
  ),
  ('类别比例', 'proporción de categoría', 'category ratio'),
  ('类别典型值', 'valor típico de categoría', 'category typical value'),
  (
    '香料表·USDA典型值',
    'tabla de especias · valor típico USDA',
    'spice table · USDA typical value',
  ),
  (
    '具体食物表·USDA典型值',
    'tabla de alimento concreto · valor típico USDA',
    'specific-food table · USDA typical value',
  ),
  (
    '食物库·USDA SR Legacy',
    'biblioteca de alimentos · USDA SR Legacy',
    'food library · USDA SR Legacy',
  ),
  (
    '食物库·Ciqual 2025（合成）',
    'biblioteca de alimentos · Ciqual 2025 (sintetizado)',
    'food library · Ciqual 2025 (synthesised)',
  ),
  (
    '食物库·Ciqual 2025',
    'biblioteca de alimentos · Ciqual 2025',
    'food library · Ciqual 2025',
  ),
  ('标签值', 'valor de etiqueta', 'label value'),
  ('未分型', 'sin tipificar ', 'untyped '),
  ('合成叶酸每', 'ácido fólico sintético por ', 'synthetic folic acid per '),
  (
    '预制+β-胡萝卜素/6+其他维A原/12',
    'preformada + betacaroteno/6 + otros provitamina A/12',
    'preformed + beta-carotene/6 + other provitamin A/12',
  ),
  ('维A总量(RAE)', 'vitamina A total (RAE) ', 'vitamin A total (RAE) '),
  ('总糖', 'azúcares totales ', 'total sugars '),
  ('总脂肪', 'grasa total ', 'total fat '),
  ('碳水', 'carbohidratos ', 'carbohydrates '),
  ('钠=盐÷2.5', 'sodio = sal /2,5', 'sodium = salt /2.5'),
  ('换算钠', 'sodio convertido ', 'converted sodium '),
  ('每胶囊', 'por cápsula', 'per capsule'),
  ('每片', 'por comprimido', 'per tablet'),
  ('每粒', 'por unidad', 'per dose'),
  ('每份', 'por porción', 'per serving'),
  ('每颗', 'por unidad', 'per piece'),
  ('每', 'por ', 'per '),
  ('钠', 'sodio ', 'sodium '),
];
