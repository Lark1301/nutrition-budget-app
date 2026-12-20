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
  // Append-only extra nutrients (vitaminK2/D2/D3/B2/K1/E/...),
  // keyed by budget nutrientId, canonical unit per 100g/ml.
  final extra = n.extraNutrients100;
  if (extra != null) {
    for (final e in extra.entries) {
      if (e.value.isFinite) amounts[e.key] = e.value * factor;
    }
  }
  // Vitamin D judgement is EFSA-equal D2+D3 (1µg D2 = 1µg D3).
  // Legacy vitaminD100 (unspecified form) counts into the same
  // total; split D2/D3 entries add on top of it. The split is
  // kept in amounts['vitaminD2'/'vitaminD3'] for display and the
  // potency-estimate row only.
  final dSplit = (amounts['vitaminD2'] ?? 0) + (amounts['vitaminD3'] ?? 0);
  if (dSplit > 0) {
    amounts['vitaminD'] = (amounts['vitaminD'] ?? 0) + dSplit;
  }
  // Water (feedback 8): a liquid logged in ml/L counts in full as
  // drinking water and therefore total water. This was the bug:
  // 'water' was never put into amounts and the home chip only
  // summed quick-water entries, so water added to breakfast moved
  // neither number. Solid food water is an estimate, kept
  // separate (see budgetEstimatesFromIntakes 'water').
  final liquidMl = liquidMlOfIntake(intake);
  if (liquidMl != null) amounts['water'] = liquidMl;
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
  'vitaminD': '维生素D（D2+D3等值）',
  'vitaminD2': '维生素D2',
  'vitaminD3': '维生素D3',
  'vitaminK2': '维生素K2',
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
    // Food water estimate (feedback 8): solid food moisture by
    // category, estimate-only, never mixed into measured 'water'.
    // Liquids logged in ml/L are measured (adapter amounts), so
    // they are excluded here to avoid double counting.
    if (liquidMlOfIntake(i) == null) {
      final ratio = _foodWaterRatio(name);
      if (ratio != null) add('water', i.amount * ratio);
    }
    // Label-absent vitamins/minerals by food category (feedback
    // 11): typical per-100g values, estimate-only. Only when the
    // label/extra map does not already report the nutrient.
    for (final e in _categoryMicroEstimates(name).entries) {
      if (_reported(i, e.key)) continue;
      add(e.key, e.value * factor);
    }
    // NOT estimated (no reliable proxy, would be inventing numbers):
    // contaminants (methylmercury, cadmium, inorganic arsenic, lead,
    // acrylamide, PAH, nitrite, sulfite), vitamin K1/K2, folate,
    // iodine, selenium, caffeine, alcohol — panel notes this.
  }
  return {
    for (final id in totals.keys) id: BudgetEstimate(totals[id]!, counts[id]!),
  };
}

/// --- Water / D2-D3 / K2 helpers (2026-12-20 A-block) ---------------

/// Millilitres when [intake] was logged as a liquid (unit ml or l;
/// stored amount is already ml for litre entries, see
/// portion_unit storedBaseUnit, but a raw 'l' unit is handled too).
/// Null for solid (g/serving/oz) entries.
double? liquidMlOfIntake(IntakeEntity intake) {
  final unit = intake.unit.split('#').first.trim().toLowerCase();
  if (!intake.amount.isFinite) return null;
  return switch (unit) {
    'ml' => intake.amount,
    'l' => intake.amount * 1000,
    _ => null,
  };
}

/// Measured drinking water from meal liquids, for the home top
/// chip: quick-water entries + liquids logged in meals, so adding
/// water to breakfast moves the top number and the diary total
/// together (feedback 8).
double mealLiquidWaterMl(List<IntakeEntity> intakes) =>
    intakes.fold(0.0, (sum, i) => sum + (liquidMlOfIntake(i) ?? 0));

/// Typical moisture fraction of a solid food by category name.
/// Null = unknown category, no estimate invented.
double? _foodWaterRatio(String name) {
  bool has(List<String> ks) => ks.any(name.contains);
  if (has(['牛奶', '酸奶', 'milk', 'yogurt', 'yoghurt', '豆浆', 'soy milk'])) {
    return 0.87;
  }
  if (has([
    '西瓜',
    '黄瓜',
    '番茄',
    'tomate',
    'tomato',
    '生菜',
    '菠菜',
    '蔬菜',
    'vegetable',
    '水果',
    'fruit',
    '蓝莓',
    '苹果',
    '橙',
    '梨',
    '桃',
    '葡萄',
    '草莓',
    '芹菜',
    '冬瓜',
    '白菜',
    '萝卜',
  ])) {
    return 0.90;
  }
  if (has(['鸡蛋', 'egg', '豆腐', 'tofu'])) return 0.75;
  if (has([
    '鸡胸',
    '鸡肉',
    '牛肉',
    '猪肉',
    '鱼',
    '虾',
    'chicken',
    'beef',
    'pork',
    'fish',
    'shrimp',
    '肉',
  ])) {
    return 0.70;
  }
  if (has(['米饭', '粥', '面条', '土豆', '红薯', 'rice', 'noodle', 'potato'])) {
    return 0.65;
  }
  if (has(['奶酪', '芝士', 'cheese'])) return 0.40;
  if (has(['面包', '吐司', '法棍', 'bread', 'toast'])) return 0.35;
  if (has([
    '燕麦',
    '麦片',
    '饼干',
    '坚果',
    '杏仁',
    'oat',
    'biscuit',
    'nut',
    'almond',
    '奇亚',
    'chia',
    '黄油',
    'butter',
    '油',
    'oil',
  ])) {
    return 0.05;
  }
  return null;
}

bool _reported(IntakeEntity i, String id) {
  final n = i.meal.nutriments;
  if (n.extraNutrients100?.containsKey(id) ?? false) return true;
  return switch (id) {
    'vitaminB6' => n.vitaminB6100 != null,
    'vitaminB12' => n.vitaminB12100 != null,
    'vitaminC' => n.vitaminC100 != null,
    'niacinNE' => n.niacin100 != null,
    'calcium' => n.calcium100 != null,
    'magnesium' => n.magnesium100 != null,
    'potassium' => n.potassium100 != null,
    'iron' => n.iron100 != null,
    'zinc' => n.zinc100 != null,
    'phosphorus' => n.phosphorus100 != null,
    _ => false,
  };
}

/// Typical per-100g vitamin/mineral content by food category for
/// nutrients labels usually omit (milk B2/B12 is feedback 11).
/// Crude category averages in canonical units; estimate-only.
/// Deliberately absent: iodine, selenium, caffeine, alcohol,
/// contaminants, K1/K2, folate (no reliable category proxy).
Map<String, double> _categoryMicroEstimates(String name) {
  bool has(List<String> ks) => ks.any(name.contains);
  if (has(['牛奶', 'milk', '酸奶', 'yogurt', 'yoghurt'])) {
    return const {
      'vitaminB2': 0.18,
      'vitaminB12': 0.45,
      'vitaminB1': 0.04,
      'vitaminB6': 0.04,
      'pantothenicAcid': 0.35,
      'biotin': 2.0,
      'choline': 15,
      'calcium': 115,
      'phosphorus': 95,
      'potassium': 150,
      'magnesium': 11,
      'zinc': 0.4,
    };
  }
  if (has(['鸡蛋', 'egg'])) {
    return const {
      'vitaminB2': 0.46,
      'vitaminB12': 1.1,
      'vitaminB1': 0.04,
      'vitaminB6': 0.17,
      'pantothenicAcid': 1.5,
      'biotin': 20,
      'choline': 294,
      'vitaminE': 1.05,
      'iron': 1.8,
      'zinc': 1.3,
      'phosphorus': 198,
      'potassium': 138,
    };
  }
  if (has(['沙丁鱼', 'sardine', '鲭鱼', 'mackerel', '三文鱼', 'salmon', '鱼', 'fish'])) {
    return const {
      'vitaminB12': 8.0,
      'vitaminB6': 0.5,
      'vitaminB2': 0.2,
      'niacinNE': 8.0,
      'vitaminE': 1.5,
      'phosphorus': 250,
      'potassium': 350,
      'magnesium': 30,
      'iron': 1.0,
      'zinc': 1.0,
      'calcium': 60,
    };
  }
  if (has(['牛肉', '猪肉', '鸡肉', '鸡胸', 'beef', 'pork', 'chicken', '肉'])) {
    return const {
      'vitaminB12': 2.0,
      'vitaminB6': 0.5,
      'vitaminB1': 0.2,
      'vitaminB2': 0.2,
      'niacinNE': 6.0,
      'choline': 80,
      'iron': 2.0,
      'zinc': 4.0,
      'phosphorus': 200,
      'potassium': 320,
      'magnesium': 22,
    };
  }
  if (has([
    '菠菜',
    '蔬菜',
    'vegetable',
    '番茄',
    'tomato',
    'tomate',
    '白菜',
    '芹菜',
    '生菜',
  ])) {
    return const {
      'vitaminC': 25,
      'vitaminB2': 0.15,
      'vitaminB6': 0.15,
      'magnesium': 40,
      'potassium': 350,
      'calcium': 80,
      'iron': 1.5,
      'manganese': 0.4,
    };
  }
  if (has(['水果', 'fruit', '蓝莓', '苹果', '橙', '梨', '桃', '葡萄', '草莓', '西瓜'])) {
    return const {
      'vitaminC': 30,
      'vitaminB6': 0.08,
      'potassium': 180,
      'magnesium': 12,
      'manganese': 0.15,
    };
  }
  if (has(['燕麦', '全麦', 'oat', 'whole', '豆', 'bean', '豆腐', 'tofu'])) {
    return const {
      'vitaminB1': 0.3,
      'vitaminB2': 0.15,
      'vitaminB6': 0.2,
      'niacinNE': 2.0,
      'magnesium': 90,
      'iron': 3.0,
      'zinc': 2.0,
      'manganese': 1.5,
      'copper': 0.4,
      'phosphorus': 300,
      'potassium': 350,
    };
  }
  if (has(['杏仁', '坚果', 'almond', 'nut', '奇亚', 'chia'])) {
    return const {
      'vitaminE': 15,
      'vitaminB2': 0.8,
      'magnesium': 220,
      'calcium': 200,
      'iron': 3.0,
      'zinc': 3.0,
      'copper': 1.0,
      'manganese': 2.0,
      'potassium': 650,
      'phosphorus': 450,
    };
  }
  if (has(['奶酪', '芝士', 'cheese'])) {
    return const {
      'vitaminB2': 0.35,
      'vitaminB12': 1.5,
      'vitaminE': 0.6,
      'calcium': 700,
      'phosphorus': 500,
      'zinc': 3.0,
      'magnesium': 25,
      'potassium': 100,
    };
  }
  return const {};
}

/// Split vitamin D / K2 totals over [intakes] for panel display.
/// D2/D3 come from extraNutrients100; legacy vitaminD100 is the
/// unspecified-form remainder. Judgement uses EFSA-equal sum
/// (adapter amounts['vitaminD']); [potencyEstimateUg] discounts
/// D2 by 0.55 (midpoint of the 0.5-0.6 research range GY cited)
/// for the estimate row ONLY and never affects the verdict.
class VitaminSplitTotals {
  final double d2Ug;
  final double d3Ug;
  final double dUnspecifiedUg;
  final double k2Ug;
  const VitaminSplitTotals({
    required this.d2Ug,
    required this.d3Ug,
    required this.dUnspecifiedUg,
    required this.k2Ug,
  });
  double get dTotalEfsaUg => d2Ug + d3Ug + dUnspecifiedUg;
  double get potencyEstimateUg => d2Ug * 0.55 + d3Ug + dUnspecifiedUg;
  bool get hasAny => dTotalEfsaUg > 0 || k2Ug > 0;
}

VitaminSplitTotals vitaminSplitTotals(List<IntakeEntity> intakes) {
  var d2 = 0.0, d3 = 0.0, unspecified = 0.0, k2 = 0.0;
  for (final i in intakes) {
    final factor = i.amount / 100.0;
    final n = i.meal.nutriments;
    final extra = n.extraNutrients100 ?? const <String, double>{};
    d2 += (extra['vitaminD2'] ?? 0) * factor;
    d3 += (extra['vitaminD3'] ?? 0) * factor;
    k2 += (extra['vitaminK2'] ?? 0) * factor;
    if (n.vitaminD100 != null && n.vitaminD100!.isFinite) {
      unspecified += n.vitaminD100! * factor;
    }
  }
  return VitaminSplitTotals(
    d2Ug: d2,
    d3Ug: d3,
    dUnspecifiedUg: unspecified,
    k2Ug: k2,
  );
}
