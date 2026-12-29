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
  'monounsaturatedFat': 'Monounsaturated fat',
  'polyunsaturatedFat': 'Polyunsaturated fat',
  'transFat': 'Trans fat',
  'carbohydrates': 'Carbohydrates',
  'sugars': 'Total sugars',
  'addedSugars': 'Free sugars (known lower bound)',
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
      BudgetStatus.over => atStrictLine ? '恰達參考上限，不滿足嚴格上限' : official ? '超上限' : '超參考值',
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
      BudgetStatus.over => atStrictLine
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
    BudgetStatus.over => atStrictLine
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
