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
///  * Sodium falls back to EU label salt via [SaltSodium]
///    (salt = sodium x 2.5) when only salt is reported.
///  * OpenNutriTracker has no supplement flag yet, so every record
///    is [IntakeSource.food]; supplement-scope budgets therefore
///    accumulate nothing until a supplement entry point exists.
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
  put('salt', n.salt100);

  final sodiumMg = SaltSodium.resolveSodiumMg(
    sodiumMg: n.sodium100 == null ? null : n.sodium100! * factor,
    saltG: n.salt100 == null ? null : n.salt100! * factor,
  );
  if (sodiumMg != null && sodiumMg.isFinite) amounts['sodium'] = sodiumMg;

  return IntakeRecord(date: intake.dateTime, amounts: amounts);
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
  'water': '水',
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
  BudgetStatus.ok => '在预算内',
  BudgetStatus.warning => '接近上限',
  BudgetStatus.over =>
    r.upperStrength == BudgetStrength.official ? '超上限' : '超参考值',
  BudgetStatus.belowTarget => '未达推荐量',
  BudgetStatus.notSet => '上限计入总量判定',
  BudgetStatus.noUpperLimitSafe => '无上限（安全）',
  BudgetStatus.lowerIsBetter =>
    r.exposureTier == null ? '越低越好' : '越低越好 · 提示档位${r.exposureTier}/4',
  BudgetStatus.incompleteData => '数据不完整',
};
