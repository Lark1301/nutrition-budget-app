import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';

/// Adapter from OpenNutriTracker's [IntakeEntity] to the budget
/// engine's [IntakeRecord] (1-to-7 level nutrition budget, GY's
/// framework). Pure function, unit-tested.
///
/// Honesty rules, mirroring the engine's missing != zero semantics:
///  * A nutrient the meal does not report stays absent from
///    [IntakeRecord.amounts] (unknown), never 0.
///  * `sugars100` is TOTAL sugars, not added sugars, so it is NOT
///    mapped to the engine's `addedSugars` budget — that entry will
///    honestly report incomplete data until a source distinguishes
///    added sugar.
///  * `vitaminA100` is µg RAE (preformed + carotenoid conversion),
///    not preformed vitamin A only, so it is NOT mapped to
///    `vitaminAPreformed` (whose cap counts preformed only).
///  * `niacin100` is preformed niacin (mg); mapped to `niacinNE`
///    as a lower bound (tryptophan contribution unknown).
///  * Sodium is the single accumulated quantity: it falls back to
///    EU label salt via [SaltSodium] (salt = sodium x 2.5) when
///    only salt is reported, and salt itself is NOT put into
///    [IntakeRecord.amounts] — salt is a display conversion of
///    sodium, never a second accumulation (no double counting).
///  * Source marking: 【补剂】/补充剂/supplement in the meal name
///    marks [IntakeSource.supplement], 【强化】 marks fortified;
///    default food (GY scheme 2026-12-20).
IntakeRecord budgetRecordFromIntake(IntakeEntity intake) {
  final n = intake.meal.nutriments;
  final factor = intake.amount / 100.0;
  final amounts = <String, double>{};

  void put(String id, double? per100) {
    if (per100 != null && per100.isFinite) amounts[id] = per100 * factor;
  }

  put('energy', n.energyKcal100);
  put('protein', n.proteins100);
  put('fat', n.fat100);
  put('saturatedFat', n.saturatedFat100);
  put('transFat', n.transFat100);
  put('cholesterol', n.cholesterol100);
  put('carbohydrates', n.carbohydrates100);
  put('fibre', n.fiber100);
  put('potassium', n.potassium100);
  put('magnesium', n.magnesium100);
  put('calcium', n.calcium100);
  put('iron', n.iron100);
  put('zinc', n.zinc100);
  put('phosphorus', n.phosphorus100);
  put('vitaminC', n.vitaminC100);
  put('vitaminD', n.vitaminD100);
  put('vitaminB6', n.vitaminB6100);
  put('vitaminB12', n.vitaminB12100);
  put('niacinNE', n.niacin100);
  put('dryResidue', n.dryResidue100);
  put('bicarbonate', n.bicarbonate100);
  put('chloride', n.chloride100);
  // No 'salt' amount: sodium below is canonical, salt = sodium x 2.5
  // is display-only (see budgetAmountLabelZh / budgetBoundLabelZh).

  final sodiumMg = SaltSodium.resolveSodiumMg(
    sodiumMg: n.sodium100 == null ? null : n.sodium100! * factor,
    saltG: n.salt100 == null ? null : n.salt100! * factor,
  );
  if (sodiumMg != null && sodiumMg.isFinite) amounts['sodium'] = sodiumMg;

  // Source marking (GY scheme 2026-12-20): text entry marks source
  // in the name — 【补剂】/【强化】 prefix or supplement keywords.
  // Default food. Barcode/search category preselection is next stage.
  final label = '${intake.meal.name ?? ''} ${intake.meal.brands ?? ''}';
  // Entries logged in the diary's supplement section count 100%
  // supplement-side by type, so the visible name stays clean (no
  // 【补剂】 marker needed); name markers remain for meal-type entries.
  final source =
      intake.type.name == 'supplement' ||
          label.contains('【补剂】') ||
          label.contains('补充剂') ||
          label.toLowerCase().contains('supplement')
      ? IntakeSource.supplement
      : label.contains('【强化】')
      ? IntakeSource.fortifiedFood
      : IntakeSource.food;
  return IntakeRecord(date: intake.dateTime, amounts: amounts, source: source);
}

List<IntakeRecord> budgetRecordsFromIntakes(List<IntakeEntity> intakes) => [
  for (final i in intakes) budgetRecordFromIntake(i),
];

/// Chinese display names for engine nutrient ids (panel is GY's
/// framework; upstream l10n has no keys for most of these yet).
const Map<String, String> budgetNutrientNamesZh = {
  'energy': '总能量',
  'protein': '蛋白质',
  'fat': '总脂肪',
  'saturatedFat': '饱和脂肪',
  'transFat': '反式脂肪',
  'carbohydrates': '碳水',
  'addedSugars': '添加糖',
  'fibre': '膳食纤维',
  'linoleicAcid': '亚油酸',
  'alphaLinolenicAcid': 'α-亚麻酸',
  'omega3EpaDha': 'Omega3 (EPA+DHA)',
  'water': '水（总水，含食物水分）',
  'salt': '盐',
  'sodium': '钠',
  'potassium': '钾',
  'calcium': '钙',
  'iron': '铁',
  'magnesium': '镁',
  'zinc': '锌',
  'copper': '铜',
  'manganese': '锰',
  'molybdenum': '钼',
  'phosphorus': '磷',
  'cholesterol': '胆固醇',
  'caffeine': '咖啡因',
  'alcohol': '酒精',
  'vitaminAPreformed': '维生素A（预制）',
  'carotenoids': '类胡萝卜素',
  'vitaminC': '维生素C',
  'vitaminD': '维生素D',
  'vitaminE': '维生素E',
  'vitaminK1': '维生素K1',
  'vitaminB1': '维生素B1',
  'vitaminB2': '维生素B2',
  'vitaminB6': '维生素B6',
  'vitaminB12': '维生素B12',
  'niacinNE': '烟酸（NE）',
  'nicotinamide': '烟酰胺',
  'nicotinicAcid': '烟酸',
  'pantothenicAcid': '泛酸',
  'biotin': '生物素',
  'folateDFE': '叶酸（DFE）',
  'folicAcidSynthetic': '合成叶酸',
  'choline': '胆碱',
  'iodine': '碘',
  'selenium': '硒',
  'fluoride': '氟',
  'methylmercury': '甲基汞',
  'cadmium': '镉',
  'inorganicArsenic': '无机砷',
  'lead': '铅',
  'acrylamide': '丙烯酰胺',
  'polycyclicAromaticHydrocarbons': '多环芳烃',
  'nitrite': '亚硝酸盐',
  'sulfite': '亚硫酸盐',
  'dryResidue': '干残渣',
  'bicarbonate': '碳酸氢盐',
  'chloride': '氯化物',
};

/// Scope label shown next to a budget row so food-side and
/// supplement-side accumulation are visibly separate.
String budgetScopeLabelZh(SourceScope scope) => switch (scope) {
  SourceScope.allSources => '各来源合计',
  SourceScope.foodOnly => '食物端',
  SourceScope.supplementOnly => '补剂端',
  SourceScope.supplementAndFortified => '补剂+强化食品',
};

/// Status label. Wording follows GY's principle: lower-is-better is
/// never "安全", no-upper-limit-safe is never an alarm, and a
/// reference/soft bound is not a hard limit.
String budgetStatusLabelZh(NutrientResult r) => switch (r.status) {
  // A range (total fat / carbohydrate / energy) is not a cap, and a
  // reference cap (saturated fat / added sugar) is not a hard limit:
  // wording must keep the three apart.
  BudgetStatus.ok =>
    r.pureUpperLimit && r.upperStrength == BudgetStrength.reference
        ? '未超参考上限（越低越好）'
        : (r.lowerBudget != null && r.upperBudget != null && !r.pureUpperLimit)
        ? '在区间内'
        : '在预算内',
  BudgetStatus.warning =>
    r.upperStrength == BudgetStrength.official ? '接近上限' : '接近参考上限',
  BudgetStatus.over =>
    r.upperStrength == BudgetStrength.official ? '超上限' : '超参考值',
  BudgetStatus.belowTarget =>
    (r.lowerBudget != null && r.upperBudget != null) ? '低于区间下限' : '未达推荐量',
  BudgetStatus.notSet => '上限计入总量判定',
  BudgetStatus.noUpperLimitSafe => '无上限（安全）',
  BudgetStatus.lowerIsBetter =>
    r.exposureTier == null ? '越低越好' : '越低越好 · 提示档位${r.exposureTier}/4',
  BudgetStatus.incompleteData => '数据不完整',
};

/// --- Amount / bound display labels -----------------------------------
/// Full-window basis (2026-12-20): converted bounds already use the
/// full day's reference energy in the engine; these labels say so
/// and keep range vs reference-cap vs hard-cap wording apart.
/// Energy is shown as kcal/kJ only. Sodium is canonical; salt
/// (sodium x 2.5) is a display conversion, never accumulated twice.
/// Water is stored in mL but shown in L.
String _fmtBudgetNum(double v) =>
    v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

String _fmtRawNum(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

/// [value] in the nutrient's canonical unit, formatted with unit.
String _withUnit(String nutrientId, double value) => switch (nutrientId) {
  'energy' =>
    '${_fmtBudgetNum(value)} kcal（${_fmtBudgetNum(value * 4.184)} kJ）',
  'sodium' =>
    '${_fmtBudgetNum(value)}mg（≈盐${_fmtBudgetNum(SaltSodium.saltGFromSodiumMg(value))}g）',
  'water' => '${(value / 1000).toStringAsFixed(2)}L',
  _ => '${_fmtBudgetNum(value)}${NutrientUnits.canonical[nutrientId] ?? ''}',
};

/// Accumulated total with unit, e.g. `800mg（≈盐2.0g）`,
/// `400 kcal（1674 kJ）`, `20.0g`.
String budgetAmountLabelZh(NutrientResult r) =>
    _withUnit(r.nutrientId, r.total);

String _basisSuffix(
  String nutrientId,
  BudgetBasis? basis,
  double? raw,
) => switch (basis) {
  BudgetBasis.percentOfEnergy when raw != null =>
    '（${_fmtRawNum(raw)}%能量，按全天参考${_fmtRawNum(BudgetEngine.referenceDailyEnergyKcal)} kcal换算）',
  BudgetBasis.perMegajoule when raw != null =>
    '（${_fmtRawNum(raw)}mg/MJ，按全天参考${_fmtRawNum(BudgetEngine.referenceDailyEnergyKcal)} kcal换算）',
  BudgetBasis.perKgBodyWeight when raw != null =>
    '（${_fmtRawNum(raw)}${NutrientUnits.canonical[nutrientId] ?? ''}/kg体重）',
  _ => '',
};

/// Bound label, e.g. total fat `区间 44.4g–77.8g（20–35%能量，…）`,
/// saturated fat `参考上限 22.2g（<10%能量，…，非硬上限）`,
/// sodium `上限 2000mg（≈盐5.0g）`. Empty when no numeric bound.
String budgetBoundLabelZh(NutrientResult r) {
  final lower = r.lowerBudget;
  final upper = r.upperBudget;
  if (lower != null && upper != null) {
    final range =
        '${_withUnit(r.nutrientId, lower)}–${_withUnit(r.nutrientId, upper)}';
    if (r.lowerBasis == BudgetBasis.percentOfEnergy &&
        r.lowerRawAmount != null &&
        r.upperRawAmount != null) {
      return '区间 $range（${_fmtRawNum(r.lowerRawAmount!)}–'
          '${_fmtRawNum(r.upperRawAmount!)}%能量，按全天参考'
          '${_fmtRawNum(BudgetEngine.referenceDailyEnergyKcal)} kcal换算）';
    }
    return r.upperStrength == BudgetStrength.reference
        ? '参考区间 $range（非硬上限）'
        : '区间 $range';
  }
  if (upper != null) {
    final amount = _withUnit(r.nutrientId, upper);
    final suffix = _basisSuffix(r.nutrientId, r.upperBasis, r.upperRawAmount);
    return switch (r.upperStrength) {
      BudgetStrength.official => '上限 $amount$suffix',
      BudgetStrength.safeLevel => '安全水平 $amount$suffix（非硬上限）',
      BudgetStrength.reference =>
        '参考上限 $amount'
            '${r.upperBasis == BudgetBasis.percentOfEnergy && r.upperRawAmount != null ? '（<${_fmtRawNum(r.upperRawAmount!)}%能量，按全天参考${_fmtRawNum(BudgetEngine.referenceDailyEnergyKcal)} kcal换算，非硬上限）' : '$suffix（非硬上限）'}',
      BudgetStrength.softLimit => '软上限 $amount$suffix（非EFSA硬上限）',
      null => '上限 $amount$suffix',
    };
  }
  if (lower != null) {
    return '推荐量 ${_withUnit(r.nutrientId, lower)}'
        '${_basisSuffix(r.nutrientId, r.lowerBasis, r.lowerRawAmount)}';
  }
  return '';
}

/// --- Estimates (估算) -------------------------------------------------
/// GY-approved 2026-12-20: when a budget nutrient is not reported,
/// estimate it from a reported proxy by food-type typical ratio.
/// Estimates are accumulated SEPARATELY from measured totals and
/// labelled 估算 in the panel: missing != 0, estimate != measured.
/// The engine status keeps judging measured data only.
///
/// * addedSugars: no source distinguishes added from total sugars,
///   so estimate = total sugars x type ratio (sweet drinks/candy
///   ~all added; plain milk/fruit ~none; unknown processed ~half).
/// * saturatedFat: only when the label omits it,
///   estimate = total fat x type ratio.
class BudgetEstimate {
  final double total;
  final int records;
  const BudgetEstimate(this.total, this.records);
}

double _addedSugarRatio(String name) {
  bool has(List<String> ks) => ks.any(name.contains);
  if (has([
    '牛奶',
    '酸奶原味',
    'milk',
    '水果',
    '蓝莓',
    '番茄',
    'tomate',
    '菠菜',
    '蔬菜',
    '鸡蛋',
    'egg',
  ])) {
    return 0.0;
  }
  if (has([
    '可乐',
    '汽水',
    '果汁',
    '饮料',
    '糖果',
    '巧克力',
    '蜂蜜',
    '果酱',
    'cola',
    'soda',
    'juice',
    'candy',
    'chocolate',
    'honey',
    'jam',
    '美乃滋',
    'mayonnaise',
    '酱',
  ])) {
    return 0.95;
  }
  if (has([
    '面包',
    '吐司',
    '法棍',
    '饼干',
    '蛋糕',
    '麦片',
    '燕麦',
    'bread',
    'toast',
    'biscuit',
    'cake',
    'cereal',
  ])) {
    return 0.7;
  }
  return 0.5;
}

double _saturatedFatRatio(String name) {
  bool has(List<String> ks) => ks.any(name.contains);
  if (has([
    '黄油',
    '奶酪',
    '芝士',
    '奶油',
    '椰子',
    '棕榈',
    'butter',
    'cheese',
    'cream',
    'coconut',
    'palm',
  ])) {
    return 0.6;
  }
  if (has([
    '香肠',
    '培根',
    '火腿',
    '牛肉',
    '猪肉',
    'sausage',
    'bacon',
    'ham',
    'beef',
    'pork',
  ])) {
    return 0.4;
  }
  if (has([
    '杏仁',
    '坚果',
    '奇亚',
    '橄榄油',
    '沙丁鱼',
    '鲭鱼',
    'almond',
    'nut',
    'chia',
    'olive oil',
    'sardine',
    'mackerel',
  ])) {
    return 0.15;
  }
  return 0.3;
}

/// nutrientId -> estimate over [intakes] (already window-filtered).
Map<String, BudgetEstimate> budgetEstimatesFromIntakes(
  List<IntakeEntity> intakes,
) {
  final totals = <String, double>{};
  final counts = <String, int>{};
  void add(String id, double v) {
    totals[id] = (totals[id] ?? 0) + v;
    counts[id] = (counts[id] ?? 0) + 1;
  }

  for (final i in intakes) {
    final n = i.meal.nutriments;
    final factor = i.amount / 100.0;
    final name = '${i.meal.name ?? ''} ${i.meal.brands ?? ''}'.toLowerCase();
    bool has(List<String> ks) => ks.any(name.contains);
    // Added sugars from total sugars (no source distinguishes them).
    if (n.sugars100 != null && n.sugars100!.isFinite) {
      add('addedSugars', n.sugars100! * factor * _addedSugarRatio(name));
    }
    // Saturated / trans fat from total fat when label omits them.
    if (n.fat100 != null && n.fat100!.isFinite) {
      if (n.saturatedFat100 == null) {
        add('saturatedFat', n.fat100! * factor * _saturatedFatRatio(name));
      }
      if (n.transFat100 == null) {
        final r = has(['饼干', '蛋糕', '油炸', 'biscuit', 'cake', 'fried'])
            ? 0.02
            : 0.005;
        add('transFat', n.fat100! * factor * r);
      }
    }
    // Preformed vitamin A from total RAE: animal foods mostly
    // preformed, plant foods mostly carotenoid (not counted).
    if (n.vitaminA100 != null && n.vitaminA100!.isFinite) {
      final r =
          has([
            '肝',
            '蛋',
            '牛奶',
            '奶酪',
            '黄油',
            '鱼',
            'liver',
            'egg',
            'milk',
            'cheese',
            'butter',
            'fish',
          ])
          ? 0.9
          : 0.05;
      add('vitaminAPreformed', n.vitaminA100! * factor * r);
    }
    // Cholesterol typical per-100g by type when label omits it;
    // plant foods ~0. Crude, labelled estimate.
    if (n.cholesterol100 == null) {
      double? per100;
      if (has(['蛋', 'egg'])) {
        per100 = 370;
      } else if (has(['虾', '蟹', 'shrimp', 'crab'])) {
        per100 = 150;
      } else if (has([
        '肉',
        '火鸡',
        '鸡',
        '鱼',
        'meat',
        'turkey',
        'chicken',
        'fish',
        '沙丁',
        '鲭',
      ])) {
        per100 = 70;
      } else if (has(['牛奶', '奶酪', '黄油', 'milk', 'cheese', 'butter'])) {
        per100 = 30;
      }
      if (per100 != null) add('cholesterol', per100 * factor);
    }
    // Fibre from carbohydrates when omitted.
    if (n.fiber100 == null &&
        n.carbohydrates100 != null &&
        n.carbohydrates100!.isFinite) {
      final r =
          has([
            '燕麦',
            '全麦',
            '豆',
            '蔬菜',
            '水果',
            'oat',
            'whole',
            'bean',
            'vegetable',
            'fruit',
          ])
          ? 0.15
          : 0.03;
      add('fibre', n.carbohydrates100! * factor * r);
    }
    // Omega-3 EPA+DHA typical per-100g for oily fish (no field).
    if (has(['沙丁鱼', 'sardine'])) {
      add('omega3EpaDha', 1900 * factor);
    } else if (has(['鲭鱼', 'mackerel', 'caballa'])) {
      add('omega3EpaDha', 1060 * factor);
    } else if (has(['三文鱼', 'salmon'])) {
      add('omega3EpaDha', 1500 * factor);
    }
    // NOT estimated (no reliable proxy, would be inventing numbers):
    // contaminants (methylmercury, cadmium, inorganic arsenic, lead,
    // acrylamide, PAH, nitrite, sulfite), vitamin K1, folate, B1/B2,
    // iodine, selenium, caffeine, alcohol — panel notes this.
  }
  return {
    for (final id in totals.keys) id: BudgetEstimate(totals[id]!, counts[id]!),
  };
}
