import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/utils/calc/fix23_rules.dart';
import 'package:opennutritracker/core/utils/calc/fix24_rules.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/food_library.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/add_meal/util/per_dose.dart';

/// Adapter from OpenNutriTracker's [IntakeEntity] to the budget
/// engine's [IntakeRecord] (1-to-7 level nutrition budget, GY's
/// framework). Pure function, unit-tested.
///
/// Honesty rules, mirroring the engine's missing != zero semantics:
///  * A nutrient the meal does not report stays absent from
///    [IntakeRecord.amounts] (unknown), never 0.
///  * Free sugars, single caliber (BUILD-17): the engine's
///    `addedSugars` row IS the known free-sugars lower bound —
///    reported added sugars and reported free sugars (own storage
///    key `freeSugars`, fix26.78) count in full, juice/honey/syrup
///    total sugars count in full, all on one record take the max, and
///    a not-fully-known record carries the floor plus an unknown
///    mark. Ratio estimates stay in the estimate layer, labelled
///    separately, never summed into the floor headline.
///  * `vitaminA100` from OFF/FDC is µg RAE (preformed + carotenoid
///    conversion), not preformed only, so it is NOT mapped to
///    `vitaminAPreformed` (whose cap counts preformed only). But the
///    entry form/parser field labelled 维生素A（预formed/视黄醇）
///    stores into that same legacy slot, and those entries are
///    custom-source; an explicitly filled preformed value (custom
///    source, or extra['vitaminAPreformed']) DOES enter measured
///    judgement (audit 2026-12-22 §6).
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
/// Explicitly declared preformed vitamin A per 100, or null when the
/// record only carries total RAE. Extra['vitaminAPreformed'] is the
/// explicit marker (food library, edit-form stamp); otherwise a
/// custom-source entry's vitaminA100 came from the form/parser field
/// labelled preformed/retinol, while OFF/FDC/unknown vitaminA100 is
/// RAE and stays out of the preformed judgement.
double? _explicitPreformedPer100(IntakeEntity intake) {
  final n = intake.meal.nutriments;
  final extra = n.extraNutrients100?['vitaminAPreformed'];
  if (extra != null && extra.isFinite) return extra;
  // GY 2026-12-24 residual: an OFF/FDC product edited in simple
  // mode becomes source=custom while its vitaminA100 is still
  // total RAE; the edit stamps extra['vitaminATotalRAE'] so the
  // custom-source heuristic below cannot judge RAE as preformed.
  if (n.extraNutrients100?.containsKey('vitaminATotalRAE') ?? false) {
    return null;
  }
  if (intake.meal.source == MealSourceEntity.custom &&
      n.vitaminA100 != null &&
      n.vitaminA100!.isFinite) {
    return n.vitaminA100;
  }
  return null;
}

/// Known free-sugars floor for one record: (grams, fullyKnown).
/// Shared by the engine record and [freeSugarsLowerBoundFromIntakes]
/// so the row, the diary and the warning can never disagree.
(double, bool) freeSugarFloorOfIntake(IntakeEntity i) {
  final factor = i.amount / 100.0;
  if (!factor.isFinite || factor <= 0) return (0, true);
  final n = i.meal.nutriments;
  final name = '${i.meal.name ?? ''} ${i.meal.brands ?? ''}';
  final explicitCategory = _isExplicitFreeSugarCategory(name);
  final addedPer100 = n.isEstimated('addedSugars')
      ? null
      : n.extraNutrients100?['addedSugars'];
  // fix26.78 (row10): a printed free-sugars value is the record's
  // free sugars outright (free ⊇ added) — it raises the floor to
  // at least itself and fully determines the record, but is never
  // summed with the added part it already contains.
  final freePer100 = n.isEstimated('freeSugars')
      ? null
      : n.extraNutrients100?['freeSugars'];
  final sugarsPer100 = n.isEstimated('sugars') ? null : n.sugars100;
  final added = (addedPer100 != null && addedPer100.isFinite)
      ? addedPer100 * factor
      : null;
  final free = (freePer100 != null && freePer100.isFinite)
      ? freePer100 * factor
      : null;
  final totalSugars = (sugarsPer100 != null && sugarsPer100.isFinite)
      ? sugarsPer100 * factor
      : null;
  double maxOf(Iterable<double?> values) =>
      values.whereType<double>().fold(0.0, (a, b) => b > a ? b : a);
  if (explicitCategory && totalSugars != null) {
    return (maxOf([totalSugars, added, free]), true);
  }
  if (free != null) return (maxOf([free, added]), true);
  if (added != null && !explicitCategory) return (added, true);
  if (totalSugars != null && totalSugars == 0 && added == null) {
    return (0, true);
  }
  if (added != null) return (added, false);
  return (0, false);
}

IntakeRecord budgetRecordFromIntake(
  IntakeEntity intake, {

  /// Day total of supplement 5-MTHF (µg) deciding the folate
  /// k tier (fix24). Null = this record alone (candidate path).
  double? daySupplement5MthfTotal,
}) {
  final n = intake.meal.nutriments;
  final factor = intake.amount / 100.0;
  final amounts = <String, double>{};
  final mealLabel = '${intake.meal.name ?? ''} ${intake.meal.brands ?? ''}';

  void put(String id, double? per100) {
    // Declared estimates never enter measured totals / judgement;
    // budgetEstimatesFromIntakes routes them to estimate totals.
    if (n.isEstimated(id)) return;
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
      if (n.isEstimated(e.key)) continue;
      // Salt is display-only (sodium canonical, resolved below) and
      // preformed vitamin A is resolved explicitly below so the
      // legacy RAE slot can never double it.
      if (e.key == 'salt' ||
          e.key == 'vitaminAPreformed' ||
          e.key == 'addedSugars' ||
          e.key == 'freeSugars' ||
          // Storage markers, not nutrients (fix23/24).
          e.key.startsWith('lod:') ||
          e.key.startsWith('lodOpen:') ||
          e.key.startsWith('fortifiedAmount:') ||
          e.key.startsWith('drainedBasis') ||
          e.key == caffeineEventExtraKey) {
        continue;
      }
      if (e.value.isFinite) amounts[e.key] = e.value * factor;
    }
  }
  // Explicit preformed vitamin A enters measured judgement; bare
  // RAE (OFF/FDC vitaminA100) does not (see _explicitPreformedPer100).
  if (!n.isEstimated('vitaminAPreformed')) {
    final preformed = _explicitPreformedPer100(intake);
    if (preformed != null) {
      amounts['vitaminAPreformed'] = preformed * factor;
    }
  }
  // Vitamin D judgement is EFSA-equal D2+D3 (1µg D2 = 1µg D3).
  // Canonical storage: vitaminD100 is the unspecified remainder
  // only (form read deducts the split from the parent total;
  // paste/import normalize a declared total the same way), so
  // judgement = remainder + D2 + D3, counted once. fix26.27
  // removed the fix25 max(total, split), which dropped a
  // remainder smaller than the split (10 + 20 + 30 judged 50,
  // not 60) and disagreed with vitaminSplitTotals.
  final dSplit = (amounts['vitaminD2'] ?? 0) + (amounts['vitaminD3'] ?? 0);
  if (dSplit > 0) {
    amounts['vitaminD'] = (amounts['vitaminD'] ?? 0) + dSplit;
  }
  // fix24 synthesis (Astra): folate T4/T2, beta-carotene T4,
  // supplemental DHA screening, vitamin E free-alpha UL.
  // Stored folateDFE is the FOOD folate part N; F = synthetic
  // folic acid, G = fortified 5-MTHF, S = supplement 5-MTHF.
  // T4 DFE = N + 1.7F + 1.7G + kS (k by DAY total S: <400
  // k1.7, >=400 k2.0 whole group); T2 occupancy = F+G+S,
  // natural never occupies. Measured only: estimated parts
  // were already kept out of amounts above.
  var source = intakeSourceOf(intake);
  final unknownIds = <String>{};
  final folateParts = folateRecordParts(
    natural: amounts['folateDFE'],
    folicAcid: amounts['folicAcidSynthetic'],
    fortified5Mthf: amounts['folate5MthfFortified'],
    supplement5Mthf: amounts['folate5MthfSupplement'],
    daySupplement5MthfTotal:
        daySupplement5MthfTotal ?? amounts['folate5MthfSupplement'] ?? 0,
  );
  if (folateParts.dfe != null) amounts['folateDFE'] = folateParts.dfe!;
  if (folateParts.dfePartial) unknownIds.add('folateDFE');
  if (folateParts.ulOccupancy != null) {
    amounts['folicAcidSynthetic'] = folateParts.ulOccupancy!;
    // Synthetic/fortified parts imply fortified-or-supplement
    // source even without a 【强化】 label, else the T2 scope
    // filter would silently drop the occupancy.
    if (source == IntakeSource.food) source = IntakeSource.fortifiedFood;
  }
  // fix26.28 niacin form: supplement/fortified NE not accounted
  // for by an explicit nicotinamide/nicotinic-acid split is
  // 待核 on BOTH form rows (daily/weekly/detail same caliber),
  // never conservatively counted as nicotinic acid. Ordinary
  // food NE never enters the form caps or 待核.
  if (source != IntakeSource.food) {
    final ne = amounts['niacinNE'] ?? 0;
    final split =
        (amounts['nicotinamide'] ?? 0) + (amounts['nicotinicAcid'] ?? 0);
    if (ne - split > 0) {
      unknownIds.add('nicotinicAcid');
      unknownIds.add('nicotinamide');
    }
  }
  // Beta-carotene: 6µg = 1µg RE into T4 total activity only;
  // the T2 preformed row never sees it.
  final preformedA = amounts['vitaminAPreformed'];
  final betaCarotene = amounts['betaCarotene'];
  final otherProvitaminA = amounts['otherProvitaminA'];
  if (preformedA != null || betaCarotene != null || otherProvitaminA != null) {
    amounts['vitaminATotalRE'] =
        (preformedA ?? 0) +
        betaCaroteneReContribution(betaCarotene) +
        otherProvitaminAReContribution(otherProvitaminA);
    if (preformedA == null || betaCarotene == null) {
      unknownIds.add('vitaminATotalRE');
    }
  }
  // Supplemental DHA专项： per-source EPA/DHA < 0.3 screening;
  // EPA unknown = 待核 (unknown mark, no counted amount).
  final dhaResult = supplementalDhaForRecord(
    dhaMg: amounts['dha'],
    epaMg: amounts['epa'],
    supplementOrFortified: source != IntakeSource.food,
  );
  if (dhaResult.countedMg != null) {
    amounts['supplementalDha'] = dhaResult.countedMg!;
  }
  if (dhaResult.pending) unknownIds.add('supplementalDha');
  // fix26: omega3EpaDha synthesis from dha+epa (single-known =
  // known floor + unknown mark); pure-DHA declaration counts.
  if (!amounts.containsKey('omega3EpaDha') &&
      (amounts['dha'] != null || amounts['epa'] != null)) {
    amounts['omega3EpaDha'] = (amounts['dha'] ?? 0) + (amounts['epa'] ?? 0);
    if (amounts['dha'] == null || amounts['epa'] == null) {
      unknownIds.add('omega3EpaDha');
    }
  }
  if ((n.extraNutrients100?['pureDha'] ?? 0) > 0 &&
      amounts['dha'] != null &&
      source != IntakeSource.food) {
    amounts['supplementalDha'] = amounts['dha']!;
    unknownIds.remove('supplementalDha');
  }
  // Vitamin E UL judges free alpha; supplement/fortified
  // total without the free-alpha split is 待核， not known.
  final vitE = vitaminEFreeAlphaAmount(
    totalVitaminE: amounts['vitaminE'],
    freeAlpha: amounts['vitaminEFreeAlpha'],
    supplementOrFortified: source != IntakeSource.food,
  );
  if (vitE != null) {
    amounts['vitaminE'] = vitE;
  } else if (amounts.containsKey('vitaminE')) {
    amounts.remove('vitaminE');
    unknownIds.add('vitaminE');
  }
  // Water (feedback 8 + 17): a liquid logged in ml/L counts toward
  // TOTAL water by its water-content ratio, not by volume: pure
  // water 100%, milk 87% (500 ml milk = 435 ml water; + 350 ml
  // water = 785 ml total, not 850). The liquid VOLUME (drinking
  // amount) is tracked separately for display
  // (beverageWaterTotals); amounts['water'] is always the
  // water-content contribution. Solid food water stays an
  // estimate, kept separate (budgetEstimatesFromIntakes 'water').
  final liquidMl = liquidMlOfIntake(intake);
  if (liquidMl != null && !n.isEstimated('water')) {
    amounts['water'] = liquidMl * beverageWaterRatio(mealLabel);
  }
  // No 'salt' amount: sodium below is canonical, salt = sodium x 2.5
  // is display-only (see budgetAmountLabelZh / budgetBoundLabelZh).

  // Salt/sodium are one quantity: an estimate mark on either twin
  // keeps the whole quantity out of measured judgement (the
  // unmarked twin used to slip in as measured; audit §12).
  final saltSodiumEstimated = n.isEstimated('salt') || n.isEstimated('sodium');
  final sodiumMg = SaltSodium.resolveSodiumMg(
    sodiumMg: (n.sodium100 == null || saltSodiumEstimated)
        ? null
        : n.sodium100! * factor,
    saltG: (n.salt100 == null || saltSodiumEstimated)
        ? null
        : n.salt100! * factor,
    // P1-01: a conflicting printed pair counts by the value the
    // user chose; both originals stay stored, counted once.
    basis: n.saltSodiumBasis,
  );
  if (sodiumMg != null && sodiumMg.isFinite) amounts['sodium'] = sodiumMg;

  // Free-sugars known floor (single caliber, see header): the
  // floor accumulates as measured; a not-fully-known record also
  // counts missing so the row reads 至少Xg，另有N项未知.
  final (freeFloor, freeFullyKnown) = freeSugarFloorOfIntake(intake);
  if (freeFullyKnown || freeFloor > 0) {
    amounts['addedSugars'] = freeFloor;
  }
  if (!freeFullyKnown) unknownIds.add('addedSugars');

  return IntakeRecord(
    date: intake.dateTime,
    amounts: amounts,
    source: source,
    unknownNutrientIds: unknownIds,
  );
}

List<IntakeRecord> budgetRecordsFromIntakes(List<IntakeEntity> intakes) {
  // fix24: the folate k tier is decided by the DAY total of
  // supplement 5-MTHF, so totals are computed before records.
  final dayS = <DateTime, double>{};
  for (final i in intakes) {
    final n = i.meal.nutriments;
    if (n.isEstimated('folate5MthfSupplement')) continue;
    final per100 = n.extraNutrients100?['folate5MthfSupplement'];
    if (per100 == null || !per100.isFinite) continue;
    final day = DateTime(i.dateTime.year, i.dateTime.month, i.dateTime.day);
    dayS[day] = (dayS[day] ?? 0) + per100 * i.amount / 100;
  }
  final records = <IntakeRecord>[];
  for (final i in intakes) {
    final record = budgetRecordFromIntake(
      i,
      daySupplement5MthfTotal:
          dayS[DateTime(i.dateTime.year, i.dateTime.month, i.dateTime.day)],
    );
    records.add(record);
    // fix25 independent fortification amount: extra keys
    // fortifiedAmount:<id> (per-100) declare how much of the
    // total came from fortification. Split that part into a
    // fortified-source record and subtract it from the main
    // record, so supplement+fortified caps count it once and
    // all-source totals never double-count.
    final extra = i.meal.nutriments.extraNutrients100;
    if (extra == null) continue;
    final fortifiedAmounts = <String, double>{};
    for (final e in extra.entries) {
      if (!e.key.startsWith('fortifiedAmount:')) continue;
      final id = e.key.substring('fortifiedAmount:'.length);
      if (i.meal.nutriments.isEstimated(id)) continue;
      final total = record.amounts[id];
      if (total == null) continue;
      final part = e.value * i.amount / 100;
      if (!part.isFinite || part <= 0) continue;
      final counted = part > total ? total : part;
      fortifiedAmounts[id] = counted;
      record.amounts[id] = total - counted;
    }
    if (fortifiedAmounts.isNotEmpty) {
      records.add(
        IntakeRecord(
          date: i.dateTime,
          amounts: fortifiedAmounts,
          source: IntakeSource.fortifiedFood,
          unknownNutrientIds: const {},
        ),
      );
    }
  }
  return records;
}

/// fix24 meal-event id stamped at log time, null on old
/// records (grouping then falls back to IntakeType).
double? caffeineEventIdOfIntake(IntakeEntity intake) =>
    intake.meal.nutriments.extraNutrients100?[caffeineEventExtraKey];

/// Chinese display names for engine nutrient ids (panel is GY's
/// framework; upstream l10n has no keys for most of these yet).
const Map<String, String> budgetNutrientNamesZh = {
  'energy': '总能量',
  'protein': '蛋白质',
  'fat': '总脂肪',
  'saturatedFat': '饱和脂肪',
  'monounsaturatedFat': '单不饱和脂肪',
  'polyunsaturatedFat': '多不饱和脂肪',
  'transFat': '反式脂肪',
  'carbohydrates': '碳水',
  'sugars': '总糖',
  'addedSugars': '游离糖（已知下界）',
  'freeSugars': '游离糖（已报）',
  'supplementalDha': '补充DHA专项（安全水平，非UL）',
  'vitaminATotalRE': '维生素A总活性（预制+β-胡萝卜素/6）',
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
  'phosphatesAdditives': '磷酸盐添加剂（尚未评估）',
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
  'folicAcidSynthetic': '合成叶酸+5-MTHF（T2占用）',
  'choline': '胆碱',
  'iodine': '碘',
  'selenium': '硒',
  'fluoride': '氟',
  'chromium': '铬',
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
String budgetStatusLabelZh(NutrientResult r) => r.deferred
    ? '尚未评估'
    // P1-07: soft reference with the switch off is view-only —
    // never 未超线/超参考值 wording, which would read as a verdict
    // the user did not opt into. Data states keep their labels.
    : (r.softReference &&
          !r.softReferenceOn &&
          r.status != BudgetStatus.noRecords &&
          r.status != BudgetStatus.notApplicable)
    ? '软参考（未开启判定）'
    : switch (r.status) {
        // A range (total fat / carbohydrate / energy) is not a cap, and a
        // reference cap (saturated fat / added sugar) is not a hard limit:
        // wording must keep the three apart.
        BudgetStatus.ok =>
          r.pureUpperLimit && r.upperStrength == BudgetStrength.reference
              ? '未超参考上限（越低越好）'
              : (r.lowerBudget != null &&
                    r.upperBudget != null &&
                    !r.pureUpperLimit)
              ? '在区间内'
              : '未超线',
        BudgetStatus.warning =>
          r.upperStrength == BudgetStrength.official ? '接近上限' : '接近参考上限',
        BudgetStatus.over =>
          // fix26: strict-bound equality is 恰达, not 超/高于.
          (r.upperComparator == BudgetComparator.lt &&
                  r.upperBudget != null &&
                  ((r.dailyRuleInWeekly
                                  ? (r.highestDayTotal ?? r.total)
                                  : r.total) -
                              r.upperBudget!)
                          .abs() <=
                      1e-9)
              ? '恰达参考上限，不满足严格上限'
              : r.upperStrength == BudgetStrength.official
              ? '超上限'
              : '超参考值',
        BudgetStatus.belowTarget =>
          (r.lowerBudget != null && r.upperBudget != null) ? '低于区间下限' : '未达推荐量',
        BudgetStatus.notSet => '上限计入总量判定',
        BudgetStatus.noUpperLimitSafe => '无上限（安全）',
        BudgetStatus.lowerIsBetter =>
          r.exposureTier == null ? '越低越好' : '越低越好 · 提示档位${r.exposureTier}/4',
        BudgetStatus.incompleteData => '数据不完整',
        BudgetStatus.noRecords =>
          r.windowDays > 1 ? '近7天无记录，暂无法评估' : '当日无记录，暂无法评估',
        BudgetStatus.notApplicable => '不适用（本窗口无此来源记录）',
      };

/// --- Amount / bound display labels -----------------------------------
/// Full-window basis (2026-12-20): converted bounds already use the
/// full day's reference energy in the engine; these labels say so
/// and keep range vs reference-cap vs hard-cap wording apart.
/// Energy is shown as kcal/kJ only. Sodium is canonical; salt
/// (sodium x 2.5) is a display conversion, never accumulated twice.
/// Water is stored in mL but shown in L.
String _fmtBudgetNum(double v) {
  if (v >= 100 && v == v.roundToDouble()) return v.toStringAsFixed(0);
  // fix26.23 (row9 M01): display must not round across an integer
  // line — 1999.96mg under the strict <2000 bound must not read
  // 2000.0mg. Add decimals until the shown value stays on the
  // same side of the nearest integer as the raw value.
  for (var d = 1; d <= 6; d++) {
    final s = v.toStringAsFixed(d);
    final shown = double.parse(s);
    if (v == v.roundToDouble() ||
        (shown - v.roundToDouble()).sign == (v - v.roundToDouble()).sign ||
        shown == v) {
      return s;
    }
  }
  return v.toStringAsFixed(6);
}

/// Percent text with boundary-honest rounding (M01): 99.98% must
/// not read 100% beside a strict bound, and a small nonzero share
/// must not read 0%. Judgement always uses raw precision.
String budgetPercentText(double fraction) {
  final pct = fraction * 100;
  if (pct > 0 && pct < 0.5) return '<1%';
  if ((pct >= 99 && pct < 100) || (pct > 100 && pct <= 101)) {
    // fix26.23 (row9 M01): never round across 100% — 99.999%
    // (under a strict bound) truncates to 99.99%, 100.004% (over)
    // ceilings to 100.01%; exact 100% stays 100.00%.
    final scaled = pct * 100;
    final adjusted = pct < 100
        ? (scaled + 1e-9).floorToDouble() / 100
        : pct > 100
        ? (scaled - 1e-9).ceilToDouble() / 100
        : pct;
    return '${adjusted.toStringAsFixed(2)}%';
  }
  return '${pct.toStringAsFixed(0)}%';
}

/// Energy plan line with unified display rounding (Astra C-5):
/// displayed 已记/计划 are rounded first and 还差/超出 is their
/// difference (3301-2720=581, never 580 from raw subtraction);
/// 约 marks that the raw values carried decimals. Judgement
/// still uses raw precision.
String energyPlanLineZh(
  double totalKcal,
  double planKcal, {
  bool useKj = false,
}) {
  // Display-only conversion (fix16): storage/judgement stay kcal;
  // shown values convert first, 还差/超出 is their difference, so
  // switching back to kcal shows the original figures (no drift).
  final factor = useKj ? 4.184 : 1.0;
  final shownTotal = (totalKcal * factor).round();
  final shownPlan = (planKcal * factor).round();
  final diff = int.parse(
    diffDisplayText(shownPlan.toDouble(), shownTotal.toDouble()),
  );
  final approx =
      (totalKcal * factor != shownTotal || planKcal * factor != shownPlan)
      ? '约'
      : '';
  return '已记 $shownTotal · 计划 $shownPlan · '
      '${diff >= 0 ? '还差 $approx$diff' : '超出 $approx${-diff}'} '
      '${useKj ? 'kJ' : 'kcal'}';
}

/// Missing note, split-aware when the caller supplies the split
/// (P1-08): estimate-covered records are not lumped with truly
/// unknown ones. Without a split the legacy combined count shows.
String _missingNoteZh(NutrientResult r, [BudgetMissingSplit? split]) {
  if (split != null) {
    if (r.nutrientId == 'addedSugars') {
      return split.unknownRecords <= 0
          ? ''
          : '（另有${split.unknownRecords}项组成未知，实际可能更高）';
    }
    final parts = <String>[
      if (split.estimatedRecords > 0) '${split.estimatedRecords}项估算覆盖',
      if (split.unknownRecords > 0) '${split.unknownRecords}项真未知',
    ];
    if (parts.isEmpty) return '';
    final tail = split.unknownRecords > 0 ? '，实际可能更高' : '，非实测';
    return '（另有${parts.join('、')}$tail）';
  }
  return r.missingRecords <= 0
      ? ''
      : r.nutrientId == 'addedSugars'
      ? '（另有${r.missingRecords}项组成未知，实际可能更高）'
      : '（另有${r.missingRecords}项未报此项）';
}

String _noRecordsLabelZh(NutrientResult r) =>
    r.windowDays > 1 ? '近7天无记录，暂无法评估' : '当日无记录，暂无法评估';

String _notApplicableLabelZh(NutrientResult r) =>
    '不适用（本窗口无${budgetScopeLabelZh(r.scope)}记录）';

String _fmtRawNum(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

/// [value] in the nutrient's canonical unit, formatted with unit.
String _withUnit(
  String nutrientId,
  double value, {
  bool useKj = false,
}) => switch (nutrientId) {
  'energy' =>
    useKj
        ? '${(value * 4.184).round()} kJ（${_fmtBudgetNum(value)} kcal）'
        : '${_fmtBudgetNum(value)} kcal（${(value * 4.184).round()} kJ）',
  'sodium' =>
    '${_fmtBudgetNum(value)}mg（≈盐${_fmtBudgetNum(SaltSodium.saltGFromSodiumMg(value))}g）',
  'water' => '${(value / 1000).toStringAsFixed(2)}L',
  _ => '${_fmtBudgetNum(value)}${NutrientUnits.canonical[nutrientId] ?? ''}',
};

/// Accumulated total with unit, e.g. `800mg（≈盐2.0g）`,
/// `400 kcal（1674 kJ）`, `20.0g`.
String budgetAmountLabelZh(
  NutrientResult r, {
  BudgetMissingSplit? missingSplit,
  double lodIntervalWidth = 0,
  bool lodUpperOpen = false,
}) =>
    lodIntervalWidth > 0 &&
        r.dataState != BudgetDataState.noRecords &&
        r.dataState != BudgetDataState.notApplicable
    // fix26.6: interval IS the amount: [measured, measured+width).
    ? lodTotalIntervalText(
            r.total - lodIntervalWidth,
            lodIntervalWidth,
            NutrientUnits.canonical[r.nutrientId] ?? '',
            upperOpen: lodUpperOpen,
          ) +
          _missingNoteZh(r, missingSplit)
    : switch (r.dataState) {
        BudgetDataState.noRecords => _noRecordsLabelZh(r),
        BudgetDataState.notApplicable => _notApplicableLabelZh(r),
        // Free-sugar lower bound always shows its number, even 0g.
        BudgetDataState.unknown =>
          r.nutrientId == 'addedSugars'
              ? '至少 ${_withUnit(r.nutrientId, 0)}${_missingNoteZh(r, missingSplit)}'
              : '未知${_missingNoteZh(r, missingSplit)}',
        BudgetDataState.partialKnown =>
          knownAtLeastText(_withUnit(r.nutrientId, r.total)) +
              _missingNoteZh(r, missingSplit),
        BudgetDataState.explicitZero || BudgetDataState.known =>
          '${r.nutrientId == 'addedSugars' ? '至少 ' : ''}'
              '${_withUnit(r.nutrientId, r.total)}',
      };

/// Weekly row amount (BUILD-17): daily-derived rows read
/// 有效日均 X · 最高日 Y（M月D日）· 覆盖 N/7天 against the DAILY
/// bound; weekly-cumulative rows (methylmercury/cadmium) keep the
/// week total. Unknown (no valid day / all missing) never shows
/// a 0 average or 0%.
String budgetWeeklyAmountLabelZh(
  NutrientResult r, {
  BudgetMissingSplit? missingSplit,
  double lodIntervalWidth = 0,
  bool lodUpperOpen = false,

  /// fix26.42 (row23): LOD width on the highest day itself; null
  /// falls back to the window width capped at the highest total
  /// (exact for the single-valid-day construction).
  double? lodHighestDayWidth,
}) {
  if (r.isNoRecords) return _noRecordsLabelZh(r);
  if (r.isNotApplicable) return _notApplicableLabelZh(r);
  // 覆盖 = days with a reported value (explicit zero counts),
  // not recorded days and not complete days; say so on the row.
  // R043: recorded days and valid-value days are different
  // denominators — a week with records on 7 days but energy known
  // on only 2 must not read 覆盖7/7 beside a diluted average.
  final coverage = r.recordedDays > r.validDays
      ? '记录${r.recordedDays}/7天 · 有效值${r.validDays}/7天（日均按有效${r.validDays}天，未知不算0）'
      : '覆盖（有有效值）${r.validDays}/7天';
  if (r.weeklyCumulative) {
    final amt = budgetAmountLabelZh(
      r,
      missingSplit: missingSplit,
      lodIntervalWidth: lodIntervalWidth,
      lodUpperOpen: lodUpperOpen,
    );
    return lodIntervalWidth > 0
        ? '周累计 $amt · $coverage'
        : '$amt（周累计 · $coverage）';
  }
  final avg = r.dailyAverage;
  if (avg == null || r.isUnknown) {
    return r.nutrientId == 'addedSugars'
        ? '至少 ${_withUnit(r.nutrientId, 0)}（周下界${_missingNoteZh(r, missingSplit)} · $coverage）'
        : '未知${_missingNoteZh(r, missingSplit)} · $coverage';
  }
  final highest = r.highestDayTotal;
  final day = r.highestDay;
  final days = r.validDays == 0 ? 1 : r.validDays;
  return '${r.nutrientId == 'addedSugars' ? '至少 ' : ''}'
      '日均 ${lodIntervalWidth > 0 ? lodTotalIntervalText(avg - lodIntervalWidth / days, lodIntervalWidth / days, NutrientUnits.canonical[r.nutrientId] ?? '', upperOpen: lodUpperOpen) : _withUnit(r.nutrientId, avg)}'
      '${highest != null && day != null ? ' · 最高日 ${day.month}月${day.day}日 ${lodIntervalWidth > 0 ? lodTotalIntervalText(highest - (lodHighestDayWidth ?? lodIntervalWidth).clamp(0, highest), (lodHighestDayWidth ?? lodIntervalWidth).clamp(0, highest), NutrientUnits.canonical[r.nutrientId] ?? '', upperOpen: lodUpperOpen) : _withUnit(r.nutrientId, highest)}' : ''}'
      ' · $coverage'
      '${_missingNoteZh(r, missingSplit)}';
}

/// Weekly bound label on the daily caliber: weekly bound / 7,
/// comparator preserved (sodium stays strict <2000mg/天）.
String budgetWeeklyBoundLabelZh(NutrientResult r) {
  if (r.weeklyCumulative || r.dailyRuleInWeekly) {
    return budgetBoundLabelZh(r);
  }
  final daily = NutrientResult(
    nutrientId: r.nutrientId,
    total: r.dailyAverage ?? 0,
    lowerBudget: r.lowerBudget == null ? null : r.lowerBudget! / 7,
    upperBudget: r.upperBudget == null ? null : r.upperBudget! / 7,
    lowerStrength: r.lowerStrength,
    upperStrength: r.upperStrength,
    lowerBasis: r.lowerBasis,
    upperBasis: r.upperBasis,
    lowerRawAmount: r.lowerRawAmount,
    upperRawAmount: r.upperRawAmount,
    scope: r.scope,
    pureUpperLimit: r.pureUpperLimit,
    upperLimitKind: r.upperLimitKind,
    referencePointBudget: r.referencePointBudget == null
        ? null
        : r.referencePointBudget! / 7,
    status: r.status,
    missingRecords: r.missingRecords,
    note: r.note,
    referenceEnergyKcal: r.referenceEnergyKcal,
    referenceEnergyIsPersonal: r.referenceEnergyIsPersonal,
    estimatedTotal: r.estimatedTotal / 7,
    ruleKey: r.ruleKey,
    deferred: r.deferred,
    upperComparator: r.upperComparator,
    windowDays: 1,
    softReference: r.softReference,
    softReferenceOn: r.softReferenceOn,
  );
  if (daily.lowerBudget != null && daily.lowerBudget == daily.upperBudget) {
    final kind = r.nutrientId == 'energy' ? '计划' : '界限';
    return '$kind ${_withUnit(r.nutrientId, daily.lowerBudget!)}/天';
  }
  final label = budgetBoundLabelZh(daily);
  return label.isEmpty ? '' : '$label/天';
}

/// [value] for [nutrientId] formatted exactly like
/// [budgetAmountLabelZh] (same unit conversions), for the panel's
/// measured+estimate combined headline: the amount shown must be
/// the same total the headline percentage is computed from (GY
/// 2026-12-26: 添加糖 measured 0.0 beside a combined 79% read as a
/// bug — amount and percent now share one source).
String budgetAmountLabelForValueZh(String nutrientId, double value) =>
    _withUnit(nutrientId, value);

/// Basis suffix for the bound label shown above each nutrient bar.
/// GY 2026-12-26 (audit-20261226-6 §八): the TDEE-conversion wording
/// is deleted from above the bar to de-duplicate — it stays in the
/// row's 明细说明 note (budget_engine notes, e.g. 按个人TDEE换算，
/// 资料缺失回退2000 kcal) and in the panel's folded 计算说明
/// ([personalEnergyBasisLabelZh]), so no basis information is lost.
String _basisSuffix(NutrientResult r, BudgetBasis? basis, double? raw) =>
    switch (basis) {
      BudgetBasis.percentOfEnergy when raw != null => '（${_fmtRawNum(raw)}%能量）',
      BudgetBasis.perMegajoule when raw != null => '（${_fmtRawNum(raw)}mg/MJ）',
      BudgetBasis.perKgBodyWeight when raw != null =>
        '（${_fmtRawNum(raw)}${NutrientUnits.canonical[r.nutrientId] ?? ''}/kg体重'
            '${r.weeklyCumulative ? '/周' : '/日'}）',
      _ => '',
    };

/// Institution / population / period of an external soft
/// reference (P1-07), shown on the bound label whenever the row
/// is visible, on or off. Amounts are the IOM all-source ULs;
/// the vitamin C row counts all sources (fix14), matching the
/// all-source figure (R050: wording must not say supplement-only).
String _softReferenceSourceZh(NutrientResult r) => switch (r.nutrientId) {
  'vitaminC' => 'IOM 19+岁UL 2000mg/日（全来源；本行计全来源）',
  'choline' => 'IOM 19+岁UL 3500mg/日（全来源）',
  'phosphorus' => 'IOM 19+岁UL 4000mg/日（全来源）',
  _ => '外部机构参考',
};

/// Bound label, e.g. total fat `区间 44.4g–77.8g（20–35%能量）`,
/// saturated fat `参考上限 22.2g（≤10%能量，非硬上限）`,
/// sodium `上限 2000mg（≈盐5.0g）`. Empty when no numeric bound.
/// No TDEE-conversion wording here (above the bar); see
/// [_basisSuffix] for where that explanation is kept.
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
          '${_fmtRawNum(r.upperRawAmount!)}%能量）';
    }
    // Calcium single effective reference (P1-03): the floor that
    // judges is EFSA adult PRI 950mg/day (IOM older-adult RDA
    // 1200mg from 65, per the definition override); a personal
    // goal such as 1000mg is reference-only, never a second
    // denominator on this row.
    if (r.nutrientId == 'calcium') {
      final source = lower == 1200
          ? '下限为IOM老年人RDA（65岁以上，生效参考）'
          : '下限为EFSA成人PRI（生效参考）';
      return '区间 $range（$source；个人目标如1000mg只作参考，不双判定）';
    }
    // fix14: iron/manganese upper is an EFSA safe level, not a
    // UL — the main row must say so, not plain 区间.
    return r.upperStrength == BudgetStrength.reference
        ? '参考区间 $range（非硬上限）'
        : r.upperStrength == BudgetStrength.safeLevel
        ? '区间 $range（上限为安全水平，非硬上限/非UL）'
        : '区间 $range';
  }
  if (upper != null) {
    // Sodium bound: the salt twin carries the same comparator,
    // not an approximation of the line — strict <2000mg is
    // <盐5.0g, never ≈盐5.0g (equality misread, 17残项). The
    // accumulated-amount label keeps ≈ for the conversion.
    final amount = r.nutrientId == 'sodium'
        ? '${_fmtBudgetNum(upper)}mg'
              '（${r.upperComparator == BudgetComparator.lt ? '<' : '≤'}'
              '盐${_fmtBudgetNum(SaltSodium.saltGFromSodiumMg(upper))}g）'
        : _withUnit(r.nutrientId, upper);
    // Niacin-form UL (17残项9): a bare "占上限524%" reads as total
    // niacin over a general cap. State the denominator inline:
    // supplement+fortified nicotinic-acid form only; ordinary-food
    // NE is not counted and unspecified NE stays 待核, outside
    // this ratio (see niacinFormAssessmentFromIntakes).
    if (r.nutrientId == 'nicotinicAcid') {
      return '上限 $amount（EFSA UL，只计补剂+强化食品中的烟酸形式；'
          '普通食物NE不计，未分型NE待核、不计入此比例）';
    }
    final suffix = _basisSuffix(r, r.upperBasis, r.upperRawAmount);
    return switch (r.upperStrength) {
      BudgetStrength.official =>
        r.upperComparator == BudgetComparator.lt
            ? '上限 <$amount$suffix（严格小于）'
            : '上限 $amount$suffix',
      BudgetStrength.safeLevel => '安全水平 $amount$suffix（非硬上限）',
      BudgetStrength.reference =>
        '参考上限 $amount'
            '${r.upperBasis == BudgetBasis.percentOfEnergy && r.upperRawAmount != null ? '（${r.upperComparator == BudgetComparator.lt ? '<' : '≤'}${_fmtRawNum(r.upperRawAmount!)}%能量，非硬上限）' : '$suffix（非硬上限）'}',
      BudgetStrength.softLimit =>
        r.softReference
            // P1-07: external soft reference labels its institution,
            // population and period, plus the switch state — off
            // (default) it must not read as a judging cap, on it
            // judges as a soft cap, never an EFSA hard limit.
            ? '软参考 $amount$suffix（${_softReferenceSourceZh(r)}；'
                  '${r.softReferenceOn ? '已开启判定，非EFSA硬上限' : '默认关，未开启不判定'}）'
            : '软上限 $amount$suffix（非EFSA硬上限）',
      null =>
        r.upperComparator == BudgetComparator.lt
            ? '上限 <$amount$suffix（严格小于）'
            : '上限 $amount$suffix',
    };
  }
  if (lower != null) {
    // Fibre dual denominator (17残项3): the effective reference in
    // this table is the EFSA adult AI 25g/day (weekly 175/7). A
    // diary personal target (e.g. 38g) is reference-only and must
    // not act as a second judging denominator on this row.
    if (r.nutrientId == 'fibre') {
      return '推荐量 ${_withUnit(r.nutrientId, lower)}'
          '（EFSA成人AI，生效参考；个人目标如30g/38g只作参考，不双判定）';
    }
    return '推荐量 ${_withUnit(r.nutrientId, lower)}'
        '${_basisSuffix(r, r.lowerBasis, r.lowerRawAmount)}';
  }
  return '';
}

/// fix26.66 plain number for the right-end fraction: one unit
/// suffix for the pair, no salt/dual-unit parentheticals (those
/// stay in amountText/subfold). Energy follows display unit.
String _plainNum(String nutrientId, double v, {bool useKj = false}) =>
    switch (nutrientId) {
      'energy' => useKj ? '${(v * 4.184).round()}' : _fmtBudgetNum(v),
      'water' => (v / 1000).toStringAsFixed(2),
      _ => _fmtBudgetNum(v),
    };

String _plainUnit(String nutrientId, {bool useKj = false}) =>
    switch (nutrientId) {
      'energy' => useKj ? ' kJ' : ' kcal',
      'water' => 'L',
      'sodium' => 'mg',
      _ => NutrientUnits.canonical[nutrientId] ?? '',
    };

String budgetFractionTextZh(
  NutrientResult r,
  double numerator,
  double denominator, {
  bool useKj = false,
  double lodWidth = 0,
  bool lodUpperOpen = false,
}) {
  final unit = _plainUnit(r.nutrientId, useKj: useKj);
  final num = lodWidth > 0
      ? lodTotalIntervalText(
          numerator - lodWidth,
          lodWidth,
          unit.trim(),
          upperOpen: lodUpperOpen,
        )
      : '${_plainNum(r.nutrientId, numerator, useKj: useKj)}$unit';
  return '$num / ${_plainNum(r.nutrientId, denominator, useKj: useKj)}$unit';
}

/// One row's headline: amount text, percent and bar fractions all
/// derived from the SAME group of numbers (Astra N04/E-7).
/// Known is the main caliber; estimate-inclusive is a labelled
/// secondary caliber with its own average / highest day /
/// coverage / percent — the two never mix in one figure.
/// No-record, not-applicable and unknown rows carry no percent
/// and no bar; explicit zero shows 0 with 0%.
class BudgetHeadline {
  final String amountText;

  /// fix26.66: structured fraction for the bar's right end,
  /// generated from the same numerator/denominator as
  /// [percentValue] and the bar fractions (Astra N04). Null on
  /// unknown/no-record/not-applicable rows (no invented number);
  /// amountText keeps the full prose for the caliber subfold.
  final String? fractionText;
  final String? percentLabel;
  final String? percentValue;

  /// fix26.71: weekly valid-day-average rows carry the highest
  /// day as a short right-end line, so a today value above the
  /// weekly average does not read as a contradiction (GY
  /// 2027-01-01 sodium question). Null elsewhere.
  final String? highestDayText;
  final double measuredFraction;
  final double estimateFraction;
  final bool showBar;
  const BudgetHeadline({
    required this.amountText,
    this.fractionText,
    this.percentLabel,
    this.percentValue,
    this.highestDayText,
    this.measuredFraction = 0,
    this.estimateFraction = 0,
    this.showBar = true,
  });
}

BudgetHeadline budgetHeadlineZh(
  NutrientResult r, {
  required bool weekly,
  BudgetEstimate? estimate,
  required String percentLabelBase,
  BudgetMissingSplit? missingSplit,
  bool useKj = false,

  /// fix23 LOD interval width included in r.total at upper
  /// bound; range shown, judgement at upper (pending Astra).
  double lodIntervalWidth = 0,
  bool lodUpperOpen = false,
  double? lodHighestDayWidth,
}) {
  final state = r.dataState;
  // fix26.43 (row24): sulfite's no-quota wording rides every data
  // state, including empty/not-applicable weeks — the track must
  // never read as a quota row waiting for data.
  final sulfiteSuffix = r.nutrientId == 'sulfite' ? '；无数值额度（EFSA撤回临时ADI）' : '';
  if (state == BudgetDataState.noRecords) {
    return BudgetHeadline(
      amountText: '${_noRecordsLabelZh(r)}$sulfiteSuffix',
      showBar: false,
    );
  }
  if (state == BudgetDataState.notApplicable) {
    return BudgetHeadline(
      amountText: '${_notApplicableLabelZh(r)}$sulfiteSuffix',
      showBar: false,
    );
  }
  final bound = r.upperBudget ?? r.lowerBudget;
  final dailyBound = (weekly && !r.weeklyCumulative && !r.dailyRuleInWeekly)
      ? (bound == null ? null : bound / 7)
      : bound;
  final boundLabel = weekly
      ? budgetWeeklyBoundLabelZh(r)
      : budgetBoundLabelZh(r);
  final boundSuffix = boundLabel.isEmpty ? '' : ' / $boundLabel';
  final deferredSuffix = r.deferred ? ' · 尚未评估' : '';
  final estimateTotal = estimate?.total ?? 0;
  final estimatePerDay = estimate?.perDayTotals ?? const <DateTime, double>{};

  // Combined (known+estimate) per-day totals and their coverage:
  // days with a known value OR an estimate (N04 fixed input:
  // known 0/100 + estimate-only 80 -> known mean 50 over 2 days,
  // combined mean 60 over 3 days).
  final combinedPerDay = <DateTime, double>{...r.perDayTotals};
  estimatePerDay.forEach((day, v) {
    combinedPerDay[day] = (combinedPerDay[day] ?? 0) + v;
  });
  final unionDays = combinedPerDay.length;
  DateTime? combinedHighestDay;
  double? combinedHighest;
  final combinedDays = combinedPerDay.keys.toList()..sort();
  for (final day in combinedDays) {
    final v = combinedPerDay[day]!;
    if (combinedHighest == null || v > combinedHighest) {
      combinedHighest = v;
      combinedHighestDay = day;
    }
  }

  // Numerator for a caliber total/average/highest, by row kind.
  double numerator({required bool combined}) {
    if (r.dailyRuleInWeekly) {
      return combined ? (combinedHighest ?? 0) : (r.highestDayTotal ?? 0);
    }
    if (!weekly || r.weeklyCumulative) {
      return combined ? r.total + estimateTotal : r.total;
    }
    if (combined) {
      return unionDays == 0 ? 0 : (r.total + estimateTotal) / unionDays;
    }
    return r.dailyAverage ?? 0;
  }

  String secondaryText() {
    if (estimateTotal <= 0) return '';
    if (r.nutrientId == 'addedSugars') {
      // Estimate stays text-only for free sugars: it is not a
      // confirmed lower-bound amount, so it must not enter the
      // bar (striped segment) or the headline percent — a near-
      // full stripe beside a 0% known floor read as a contradiction
      // (17残项1). Bar fill and % are the known floor only.
      final combined = numerator(combined: true);
      final crossing = (dailyBound == null || dailyBound <= 0)
          ? BudgetEstimateCrossing.none
          : budgetEstimateCrossing(
              measuredTotal: numerator(combined: false),
              combinedTotal: combined,
              upper: dailyBound,
              comparator: r.upperComparator,
            );
      final note = switch (crossing) {
        BudgetEstimateCrossing.none => '',
        BudgetEstimateCrossing.mayExceed => '，含估算可能超过参考上限',
        BudgetEstimateCrossing.mayReachStrictLine => '，含估算恰达参考上限，不满足严格上限',
      };
      return '；估算另计${weekly ? '周合计' : ''}'
          '${_withUnit(r.nutrientId, estimateTotal)}'
          '（类别比例估算，非已确认游离糖，不混入下界；条形与%只计已知下界）$note';
    }
    final combined = numerator(combined: true);
    final pct = (dailyBound == null || dailyBound <= 0)
        ? ''
        : '，$percentLabelBase${budgetPercentText(combined / dailyBound)}';
    // P1-08: measured under the line but estimate-inclusive over
    // it is a 可能超过 state, said on the row — not buried under
    // 数据不完整/估算已补齐. Strict equality is 恰达不满足严格上限.
    final crossing = (r.upperBudget == null || dailyBound == null)
        ? BudgetEstimateCrossing.none
        : budgetEstimateCrossing(
            measuredTotal: numerator(combined: false),
            combinedTotal: combined,
            upper: dailyBound,
            comparator: r.upperComparator,
          );
    // fix26.42 (row23, GY 2026-12-29 06:04 claim): pollutant
    // estimate crossing gets the deep-orange advisory wording —
    // suggest avoiding further intake, never red, never 已超线
    // (judgement stays measured-only).
    final pollutantAdvisory =
        (r.nutrientId == 'methylmercury' || r.nutrientId == 'cadmium') &&
            crossing == BudgetEstimateCrossing.mayExceed
        ? '，建议避免继续摄入含该污染物的食物（估算口径，非实测超限）'
        : '';
    // fix26.45 (row25, GY 2026-12-29 adequacy claim): an estimate
    // that would reach a floor is labelled as such — it never
    // counts as met; the verdict/percent stay measured-only.
    final lowerDaily = r.lowerBudget == null
        ? null
        : (weekly && !r.weeklyCumulative && !r.dailyRuleInWeekly)
        ? r.lowerBudget! / 7
        : r.lowerBudget;
    final adequacyNote =
        (lowerDaily != null &&
            lowerDaily > 0 &&
            numerator(combined: false) < lowerDaily &&
            combined >= lowerDaily)
        ? '，含估算可能达标，估算不算达标（判定按实测）'
        : '';
    final crossingNote =
        switch (crossing) {
          BudgetEstimateCrossing.none => '',
          BudgetEstimateCrossing.mayExceed => '，含估算可能超过上限',
          BudgetEstimateCrossing.mayReachStrictLine => '，含估算恰达上限，不满足严格上限',
        } +
        pollutantAdvisory +
        adequacyNote;
    if (!weekly) {
      return '；含估算约${_withUnit(r.nutrientId, combined)}$pct$crossingNote';
    }
    if (r.weeklyCumulative) {
      // Estimate stays separate: measured total/percent above
      // never include it; combined only as 可能超过 advisory.
      return '；估算另计${_withUnit(r.nutrientId, estimateTotal)}'
          '（不计入实测总计与百分比；含估算约${_withUnit(r.nutrientId, combined)}'
          '，覆盖（有有效值或估算）$unionDays/7天）$crossingNote';
    }
    final highest = combinedHighest;
    final day = combinedHighestDay;
    // fix26.61 (row24 residual): a daily-rule row's combined
    // numerator is the combined PEAK day, not a daily average —
    // labelling 6.5mg a 日均 misread the caliber (and the row
    // already headlines the measured peak percent).
    if (r.dailyRuleInWeekly) {
      return '；含估算最高日约${_withUnit(r.nutrientId, combined)}'
          '${day != null ? '（${day.month}月${day.day}日）' : ''}'
          ' · 覆盖（有有效值或估算）$unionDays/7天$pct$crossingNote';
    }
    return '；含估算日均约${_withUnit(r.nutrientId, combined)}'
        '${highest != null && day != null ? ' · 最高日 ${day.month}月${day.day}日 ${lodIntervalWidth > 0 ? lodTotalIntervalText(highest - (lodHighestDayWidth ?? lodIntervalWidth).clamp(0, highest), (lodHighestDayWidth ?? lodIntervalWidth).clamp(0, highest), NutrientUnits.canonical[r.nutrientId] ?? '', upperOpen: lodUpperOpen) : _withUnit(r.nutrientId, highest)}' : ''}'
        ' · 覆盖（有有效值或估算）$unionDays/7天$pct$crossingNote';
  }

  // fix24: LOD range in every data state (unknown rows used
  // to drop it — retest "检出限区间未显示"), scaled to the
  // same caliber as the main label (weekly valid-day average).
  String lodText() {
    if (lodIntervalWidth <= 0) return '';
    final unit = NutrientUnits.canonical[r.nutrientId] ?? '';
    if (weekly && !r.weeklyCumulative && !r.dailyRuleInWeekly) {
      final days = r.validDays == 0 ? 1 : r.validDays;
      return lodRangeText(
        r.dailyAverage ?? 0,
        lodIntervalWidth / days,
        unit,
        upperOpen: lodUpperOpen,
      );
    }
    return lodRangeText(
      r.total,
      lodIntervalWidth,
      unit,
      upperOpen: lodUpperOpen,
    );
  }

  // fix25 zinc phytate tier on the row itself (was only in the
  // expandable 明细说明； dual-site retest saw no tier text).
  String zincTierText() {
    if (r.nutrientId != 'zinc') return '';
    // fix26: scope caliber on the row itself.
    if (r.scope == SourceScope.supplementAndFortified) {
      return '；本行只计补剂+强化食品，普通食物锌不计入本行，'
          '计入各来源合计行判定PRI植酸档位与UL';
    }
    final note = r.note ?? '';
    if (!note.contains('植酸')) return '；各来源合计（含普通食物）';
    return '；$note（含普通食物）';
  }

  if (state == BudgetDataState.unknown) {
    final main = weekly
        ? budgetWeeklyAmountLabelZh(
            r,
            missingSplit: missingSplit,
            lodIntervalWidth: lodIntervalWidth,
            lodUpperOpen: lodUpperOpen,
            lodHighestDayWidth: lodHighestDayWidth,
          )
        : budgetAmountLabelZh(
            r,
            missingSplit: missingSplit,
            lodIntervalWidth: lodIntervalWidth,
            lodUpperOpen: lodUpperOpen,
          );
    final amount =
        '$main$boundSuffix$deferredSuffix${secondaryText()}${lodIntervalWidth > 0 ? lodIntervalNoteText() : lodText()}${zincTierText()}'
        '${r.nutrientId == 'sulfite' && bound == null ? '；无数值额度（EFSA撤回临时ADI）' : ''}';
    // Unknown measured + estimate: the only percent is the
    // estimate-inclusive one, labelled as such (copper case).
    if (estimateTotal > 0 &&
        r.nutrientId != 'addedSugars' &&
        dailyBound != null &&
        dailyBound > 0) {
      final combined = numerator(combined: true);
      return BudgetHeadline(
        amountText: amount,
        fractionText: budgetFractionTextZh(
          r,
          combined,
          dailyBound,
          useKj: useKj,
        ),
        percentLabel: '含估算$percentLabelBase',
        percentValue: budgetPercentText(combined / dailyBound),
        estimateFraction: combined / dailyBound,
      );
    }
    return BudgetHeadline(amountText: amount, showBar: false);
  }

  // Known / partial-known / explicit-zero.
  final isEnergyPlan =
      r.nutrientId == 'energy' &&
      r.lowerBudget != null &&
      r.lowerBudget == r.upperBudget;
  var main = isEnergyPlan
      ? (weekly
            ? '日均${energyPlanLineZh(r.dailyAverage ?? 0, r.lowerBudget! / 7, useKj: useKj)}'
                  '${r.highestDayTotal != null && r.highestDay != null ? ' · 最高日 ${r.highestDay!.month}月${r.highestDay!.day}日 ${useKj ? (r.highestDayTotal! * 4.184).round() : _fmtBudgetNum(r.highestDayTotal!)} ${useKj ? 'kJ' : 'kcal'}' : ''}'
                  '${r.recordedDays > r.validDays ? ' · 记录${r.recordedDays}/7天 · 有效能量${r.validDays}/7天（日均按有效${r.validDays}天，未知不算0）' : ' · 覆盖（有有效值）${r.validDays}/7天'}'
            : energyPlanLineZh(r.total, r.lowerBudget!, useKj: useKj))
      : weekly
      ? budgetWeeklyAmountLabelZh(
          r,
          missingSplit: missingSplit,
          lodIntervalWidth: lodIntervalWidth,
          lodUpperOpen: lodUpperOpen,
          lodHighestDayWidth: lodHighestDayWidth,
        )
      : budgetAmountLabelZh(
          r,
          missingSplit: missingSplit,
          lodIntervalWidth: lodIntervalWidth,
          lodUpperOpen: lodUpperOpen,
        );
  final hasSecondary = estimateTotal > 0 && r.nutrientId != 'addedSugars';
  if (hasSecondary && !isEnergyPlan) {
    // Main caliber is explicitly the known one (water: 已知0.90L).
    if (weekly && !r.weeklyCumulative) {
      main = main.replaceFirst('日均', '已知日均');
      if (!main.contains('已知日均')) main = '已知$main';
    } else if (state == BudgetDataState.known ||
        state == BudgetDataState.explicitZero) {
      main = '已知$main';
    }
  }
  var amount = isEnergyPlan
      ? '$main${secondaryText()}'
      : '$main$boundSuffix$deferredSuffix${secondaryText()}';
  if (r.nutrientId == 'nitrite' &&
      bound != null &&
      numerator(combined: false) > bound) {
    amount += weekly ? '；最高日高于当日参考' : '；高于当日参考';
  }
  // Main already headlines the [lower, upper) interval; do not
  // append the same interval a second time in other wording.
  amount += lodIntervalWidth > 0 ? lodIntervalNoteText() : lodText();
  amount += zincTierText();
  if (r.nutrientId == 'supplementalDha' && r.missingRecords > 0) {
    amount += '；DHA已记录但EPA未知待核，填EPA或声明纯DHA后计入专项';
  }
  if (r.nutrientId == 'vitaminK2' && r.total == 0 && r.missingRecords > 0) {
    amount += '；已知0.0（显式0），另有未知项未计';
  }
  if (r.nutrientId == 'sulfite' && bound == null) {
    // Withdrawn ADI: no numeric quota, no percent, no bar (M16);
    // the source note stays in 明细说明 / official info.
    return BudgetHeadline(
      amountText: '$amount；无数值额度（EFSA撤回临时ADI）',
      showBar: false,
    );
  }
  if (dailyBound == null || dailyBound <= 0) {
    // Only alcohol/cholesterol scale against a labelled display
    // reference; other no-bound rows (deferred phosphorus/copper/
    // DHA, chloride, ...) get no bar rather than a full-width one.
    return BudgetHeadline(
      amountText: amount,
      fractionText:
          '${_plainNum(r.nutrientId, r.total, useKj: useKj)}'
          '${_plainUnit(r.nutrientId, useKj: useKj)}',
      showBar: r.nutrientId == 'alcohol' || r.nutrientId == 'cholesterol',
    );
  }
  final knownNumerator = numerator(combined: false);
  final combinedNumerator = numerator(combined: true);
  final percentLabel = isEnergyPlan
      ? '占计划'
      : r.dailyRuleInWeekly
      ? '最高日占当日参考'
      : lodIntervalWidth > 0
      ? '区间上界$percentLabelBase'
      : state == BudgetDataState.partialKnown
      ? '${hasSecondary ? knownAtLeastPrefix() : '至少'}$percentLabelBase'
      : hasSecondary
      ? '已知$percentLabelBase'
      : (weekly && r.weeklyCumulative)
      ? '${knownAtLeastPrefix()}$percentLabelBase'
      : percentLabelBase;
  // fix26.71: a weekly valid-day-average percent keeps its
  // 有效日均 qualifier at every coverage (validDays=7 used to
  // drop it, reading as today's caliber — GY sodium question).
  final qualifiedPercentLabel =
      (weekly && !r.weeklyCumulative && !r.dailyRuleInWeekly && !isEnergyPlan)
      ? '有效日均·$percentLabel'
      : percentLabel;
  final lodNumeratorWidth = lodIntervalWidth <= 0
      ? 0.0
      : r.dailyRuleInWeekly
      ? (lodHighestDayWidth ?? lodIntervalWidth)
      : (weekly && !r.weeklyCumulative)
      ? lodIntervalWidth / (r.validDays == 0 ? 1 : r.validDays)
      : lodIntervalWidth;
  return BudgetHeadline(
    amountText: amount,
    fractionText: budgetFractionTextZh(
      r,
      knownNumerator,
      dailyBound,
      useKj: useKj,
      lodWidth: lodNumeratorWidth.clamp(0, knownNumerator).toDouble(),
      lodUpperOpen: lodUpperOpen,
    ),
    percentLabel: qualifiedPercentLabel,
    percentValue: budgetPercentText(knownNumerator / dailyBound),
    highestDayText:
        (weekly &&
            !r.weeklyCumulative &&
            !r.dailyRuleInWeekly &&
            r.highestDayTotal != null &&
            r.highestDay != null)
        ? '最高日 ${r.highestDay!.month}月${r.highestDay!.day}日 '
              '${_plainNum(r.nutrientId, r.highestDayTotal!, useKj: useKj)}'
              '${_plainUnit(r.nutrientId, useKj: useKj)}'
        : null,
    measuredFraction: knownNumerator / dailyBound,
    // Striped estimate segment only where the estimate is part of
    // the labelled secondary caliber (hasSecondary). Free sugars
    // are excluded: their estimate is text-only (see secondaryText)
    // so the stripe can never contradict the known-floor percent.
    // Unknown rows never reach here with a bar (handled above).
    estimateFraction: hasSecondary
        ? ((combinedNumerator - knownNumerator) / dailyBound)
              .clamp(0.0, double.infinity)
              .toDouble()
        : 0,
  );
}

/// Panel sentence for the personal-energy basis, with formula and
/// activity-factor sources stated (task requirement). Null
/// estimate = profile incomplete: the fallback is labelled, never
/// presented as personal.
String personalEnergyBasisLabelZh(
  PersonalEnergyEstimate? e, {
  double? planKcal,
  bool planFromSelectedDay = false,
  bool useKj = false,
}) {
  // Display-only unit (fix16): values convert, basis unchanged.
  String v(double kcal) =>
      '${(useKj ? kcal * 4.184 : kcal).toStringAsFixed(0)} '
      '${useKj ? 'kJ' : 'kcal'}';
  if (planKcal != null && planKcal.isFinite && planKcal > 0) {
    return '分母为${planFromSelectedDay ? '所选日计划' : '计划'}'
        '${v(planKcal)}（与日记页顶同一计划）：'
        '总能量行、饱和脂肪/游离糖等能量百分比项都按此计划换算；'
        '${e == null ? '维持消耗未知（资料不完整）' : '维持消耗估算约${v(e.tdeeKcal)}'}'
        '只作参考，不作分母；参考值非硬上限。';
  }
  if (e == null) {
    return '用户资料不完整（年龄/性别/体重/身高/活动量缺一不可），'
        '总能量与能量百分比项按全天参考${v(2000)}换算（回退值，非个人目标）；'
        '参考值非硬上限。';
  }
  final formula = e.sex == BudgetSex.male
      ? '男 BMR=10×体重kg+6.25×身高cm−5×年龄+5'
      : '女 BMR=10×体重kg+6.25×身高cm−5×年龄−161';
  return '总能量按个人TDEE约${v(e.tdeeKcal)}'
      '（Mifflin-St Jeor 1990：$formula，BMR约${v(e.bmrKcal)}；'
      '活动系数×${e.activity.factor}「${e.activity.labelZh}」档，'
      'IOM 2005 PAL分档代表值，与资料中的活动量档位一致）；'
      '能量百分比项（总脂肪20–35%、饱和脂肪≤10%等）按此TDEE换算，'
      '参考值非硬上限。';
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
/// One contributing record behind an estimate total, so the panel
/// can show GY exactly where each estimated number came from
/// (2026-12-20: 估算来源可查, for verification).
class BudgetEstimateDetail {
  /// Logged food name (as entered).
  final String foodName;

  /// Logged amount + unit, e.g. `100g` / `500ml`.
  final String amountLabel;

  /// Matched food-library entry (Chinese name), when the library
  /// supplied the value; null for ratio/category/spice sources.
  final String? matchedEntry;

  /// Data source label: 食物库·Ciqual 2025（合成）/ 食物库·USDA
  /// SR Legacy / 香料表·USDA典型值 /
  /// 具体食物表·USDA典型值 / 类别比例 / 类别典型值 / 含水比例.
  final String sourceLabel;

  /// How the value was derived, e.g. `每100g 28.1mg × 100g` or
  /// `总糖 10.0g × 0.95`. Canonical unit included by caller values.
  final String basisLabel;

  /// Estimated amount for this record, canonical unit.
  final double value;

  /// Calendar day of the record, for weekly dual-caliber averages
  /// (known days vs known-or-estimate days, N04). Null only for
  /// hand-built details.
  final DateTime? day;

  /// fix26.7: value is LOD upper bound; display [0,value), never point.
  final bool lodUpperBound;
  const BudgetEstimateDetail({
    required this.foodName,
    required this.amountLabel,
    required this.sourceLabel,
    required this.basisLabel,
    required this.value,
    this.matchedEntry,
    this.day,
    this.lodUpperBound = false,
  });
}

class BudgetEstimate {
  final double total;
  final int records;

  /// Per-record breakdown, largest first; sums to [total].
  final List<BudgetEstimateDetail> details;
  const BudgetEstimate(this.total, this.records, [this.details = const []]);

  /// Estimate total per calendar day (details without a day are
  /// skipped; engine/adapter details always carry one).
  Map<DateTime, double> get perDayTotals {
    final out = <DateTime, double>{};
    for (final d in details) {
      final day = d.day;
      if (day == null) continue;
      final key = DateTime(day.year, day.month, day.day);
      out[key] = (out[key] ?? 0) + d.value;
    }
    return out;
  }
}

/// Which source an intake counts as. GY scheme 2026-12-20: text
/// entry marks source in the name — 【补剂】/补充剂/supplement for
/// supplements, 【强化】 for fortified foods; default food.
/// Entries logged in the diary's supplement section count 100%
/// supplement-side by type, so the visible name stays clean.
/// BUILD-15: a plain 强化/fortified in the name or brand also
/// counts as fortified (e.g. 强化谷物 logged without the bracket
/// marker used to fall through to plain food and escape the
/// magnesium / niacin / synthetic-folate supplement+fortified
/// caps). Supplement markers still win over fortified markers.
IntakeSource intakeSourceOf(IntakeEntity intake) {
  final label = '${intake.meal.name ?? ''} ${intake.meal.brands ?? ''}';
  final lower = label.toLowerCase();
  return intake.type.name == 'supplement' ||
          label.contains('【补剂】') ||
          label.contains('补充剂') ||
          lower.contains('supplement')
      ? IntakeSource.supplement
      : label.contains('强化') || lower.contains('fortified')
      ? IntakeSource.fortifiedFood
      : IntakeSource.food;
}

bool _scopeIncludes(SourceScope scope, IntakeSource source) => switch (scope) {
  SourceScope.allSources => true,
  SourceScope.foodOnly => source != IntakeSource.supplement,
  SourceScope.supplementOnly => source == IntakeSource.supplement,
  SourceScope.supplementAndFortified =>
    source == IntakeSource.supplement || source == IntakeSource.fortifiedFood,
};

/// fix26.59 (row13 residual): F/G/S fields themselves imply
/// supplement/fortified source for T2 occupancy, even when the
/// intake is logged as an ordinary meal without a source label.
/// Measured records already promote source on occupancy; declared
/// estimates must mirror that per-nutrient, without promoting the
/// whole intake (other nutrients must not leak into scoped rows).
bool _hasDeclaredSyntheticFolateEstimate(IntakeEntity intake) {
  final n = intake.meal.nutriments;
  for (final id in const [
    'folicAcidSynthetic',
    'folate5MthfFortified',
    'folate5MthfSupplement',
  ]) {
    final v = n.extraNutrients100?[id];
    if (n.isEstimated(id) && v != null && v.isFinite) return true;
  }
  return false;
}

bool _syntheticFolateEstimateInScope(
  SourceScope scope,
  IntakeEntity intake,
  String nutrientId,
) =>
    scope == SourceScope.supplementAndFortified &&
    nutrientId == 'folicAcidSynthetic' &&
    _hasDeclaredSyntheticFolateEstimate(intake);

/// Measured per-record breakdown for one nutrient (feedback 32,
/// GY 2026-12-21): the measured total expands exactly like the
/// estimate total. Mirrors [budgetRecordFromIntake] amount-for-
/// amount (scope filter, declared estimates excluded, salt->sodium
/// canonical, vitamin D2+D3 added into vitaminD, liquids counted
/// toward water by water ratio), so the detail sum equals the
/// measured total the engine judged. [quickWaterMl] is the home
/// quick-water total in the same window (water row only).
BudgetEstimate budgetMeasuredDetailsFromIntakes(
  List<IntakeEntity> intakes,
  String nutrientId,
  SourceScope scope, {
  double quickWaterMl = 0,
}) {
  final details = <BudgetEstimateDetail>[];
  String fmtN(double v) =>
      v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
  final unit = NutrientUnits.canonical[nutrientId] ?? '';
  for (final i in intakes) {
    final record = budgetRecordFromIntake(i);
    final totalValue = record.amounts[nutrientId];
    if (totalValue == null || !totalValue.isFinite) continue;
    // fix26.25 (row11): mirror the fortified split the engine
    // judged (budgetRecordsFromIntakes): the declared fortified
    // part counts as fortified source, the remainder keeps the
    // intake's own source. Without this the detail sum for a
    // supplement+fortified row missed the fortified part of a
    // plain food entirely (detail 0 vs judged 250).
    var fortifiedPart = 0.0;
    final declaredPart =
        i.meal.nutriments.extraNutrients100?['fortifiedAmount:$nutrientId'];
    if (declaredPart != null &&
        declaredPart.isFinite &&
        declaredPart > 0 &&
        !i.meal.nutriments.isEstimated(nutrientId)) {
      final part = declaredPart * i.amount / 100;
      fortifiedPart = part > totalValue ? totalValue : part;
    }
    final mainPart = totalValue - fortifiedPart;
    final value =
        ((_scopeIncludes(scope, intakeSourceOf(i)) ||
                (nutrientId == 'folicAcidSynthetic' &&
                    _scopeIncludes(scope, record.source)))
            ? mainPart
            : 0.0) +
        (_scopeIncludes(scope, IntakeSource.fortifiedFood)
            ? fortifiedPart
            : 0.0);
    if (value <= 0) continue;
    final n = i.meal.nutriments;
    final rawAmountUnit = i.unit.split('#').first.trim();
    final doseUnit = perDoseUnitOf(i.meal);
    final amountUnit = doseUnit ?? rawAmountUnit;
    final per100Prefix = doseUnit != null ? '每$doseUnit' : '每100$amountUnit';
    // Same liquid rule as home/diary rows (audit item six): milk
    // reads ml here and there, gram-based with the estimate label.
    final amountLabel = intakeAmountLabel(
      amount: i.amount,
      storedUnit: i.unit,
      mealUnit: i.meal.mealUnit,
      servingUnit: i.meal.servingUnit,
      servingSize: i.meal.servingSize,
      name: i.meal.name,
      brands: i.meal.brands,
    );
    final lodUpper =
        n.extraNutrients100?.containsKey('lod:$nutrientId') ?? false;
    // fix26.42 (row23): closed ≤X must not read as open <X.
    final lodOpen = lodUpperOpen(n.extraNutrients100, nutrientId);
    final String basis;
    if (lodUpper) {
      basis =
          '$per100Prefix ${lodOpen ? '<' : '≤'}${fmtN(_per100Value(n, nutrientId) ?? value)}$unit × $amountLabel = ${lodTotalIntervalText(0, value, unit, upperOpen: lodOpen)}（检出限区间）';
    } else if (nutrientId == 'water') {
      final ml = liquidMlOfIntake(i) ?? 0;
      final ratio = beverageWaterRatio(
        '${i.meal.name ?? ''} ${i.meal.brands ?? ''}',
      );
      basis =
          '液体 ${fmtN(ml)}ml × 含水比例 ${ratio.toStringAsFixed(2)}'
          ' = ${fmtN(value)}ml';
    } else if (nutrientId == 'sodium' &&
        n.salt100 != null &&
        (n.sodium100 == null ||
            n.saltSodiumBasis == SaltSodium.basisSalt ||
            SaltSodium.hasConflict(sodiumMg: n.sodium100, saltG: n.salt100) ||
            n.isEstimated('sodium') ||
            n.isEstimated('salt'))) {
      // R038: every conflict state names both printed originals
      // and which one counted — chosen salt, chosen sodium, or
      // an old record with no choice yet (sodium counted by
      // default, pending the user's check in the edit form).
      final chosenBasis = SaltSodium.normalizeBasis(n.saltSodiumBasis);
      final conflict =
          n.sodium100 != null &&
          SaltSodium.hasConflict(sodiumMg: n.sodium100, saltG: n.salt100);
      final conflictNote = !conflict
          ? ''
          : chosenBasis == SaltSodium.basisSalt
          ? '（盐/钠标签不一致：盐原值 ${fmtN(n.salt100!)}g、钠原值 ${fmtN(n.sodium100!)}mg/$per100Prefix，按所选盐计，钠原值保留不计；编辑可改选）'
          : chosenBasis == SaltSodium.basisSodium
          ? '（盐/钠标签不一致：盐原值 ${fmtN(n.salt100!)}g、钠原值 ${fmtN(n.sodium100!)}mg/$per100Prefix，按所选钠计，盐原值保留不计；编辑可改选）'
          : '（盐/钠标签不一致：盐原值 ${fmtN(n.salt100!)}g、钠原值 ${fmtN(n.sodium100!)}mg/$per100Prefix，尚未选择，暂按钠原值计；编辑时请核对选择）';
      basis = chosenBasis == SaltSodium.basisSodium && conflict
          ? '$per100Prefix 钠 ${fmtN(n.sodium100!)}mg × $amountLabel'
                ' = ${fmtN(value)}mg$conflictNote'
          : conflict && chosenBasis == null
          ? '$per100Prefix 钠 ${fmtN(n.sodium100!)}mg × $amountLabel'
                ' = ${fmtN(value)}mg$conflictNote'
          : '$per100Prefix 盐 ${fmtN(n.salt100!)}g × $amountLabel'
                ' ÷ 2.5 换算钠 ${fmtN(value)}mg$conflictNote';
    } else if (nutrientId == 'addedSugars') {
      basis =
          '游离糖已知下界（已报游离糖/添加糖全计，果汁/蜂蜜/糖浆全糖全计，取较大者）'
          ' = ${fmtN(value)}g';
    } else if (nutrientId == 'vitaminD') {
      final parts = <String>[
        if (n.vitaminD100 != null && !n.isEstimated('vitaminD'))
          '未分型 ${fmtN(n.vitaminD100!)}µg/$per100Prefix',
        if ((n.extraNutrients100?['vitaminD2'] ?? 0) > 0 &&
            !n.isEstimated('vitaminD2'))
          'D2 ${fmtN(n.extraNutrients100!['vitaminD2']!)}µg/$per100Prefix',
        if ((n.extraNutrients100?['vitaminD3'] ?? 0) > 0 &&
            !n.isEstimated('vitaminD3'))
          'D3 ${fmtN(n.extraNutrients100!['vitaminD3']!)}µg/$per100Prefix',
      ];
      basis = '${parts.join(' + ')} × $amountLabel';
    } else {
      final per100 = _per100Value(n, nutrientId);
      basis = per100 == null
          ? '标签值 × $amountLabel'
          : '$per100Prefix ${fmtN(per100)}$unit × $amountLabel';
    }
    final basisWithFortified = fortifiedPart > 0
        ? '$basis（其中强化量 ${fmtN(fortifiedPart)}$unit，按强化来源计，只算一次）'
        : basis;
    details.add(
      BudgetEstimateDetail(
        foodName: (i.meal.name ?? '').trim().isEmpty
            ? '（未命名食物）'
            : i.meal.name!.trim(),
        amountLabel: amountLabel,
        sourceLabel: '标签实测',
        basisLabel: basisWithFortified,
        value: value,
        day: i.dateTime,
        lodUpperBound: lodUpper,
      ),
    );
  }
  if (nutrientId == 'water' && quickWaterMl > 0) {
    details.add(
      BudgetEstimateDetail(
        foodName: '快速饮水',
        amountLabel: '${fmtN(quickWaterMl)}ml',
        sourceLabel: '标签实测',
        basisLabel: '纯水 ${fmtN(quickWaterMl)}ml × 含水比例 1.00',
        value: quickWaterMl,
      ),
    );
  }
  details.sort((a, b) => b.value.compareTo(a.value));
  final total = details.fold(0.0, (sum, d) => sum + d.value);
  return BudgetEstimate(total, details.length, details);
}

/// Spice names served by the hand spice table (vs specific-food
/// vitamin C values), for source labelling only.
bool _isSpiceName(String name) => [
  '欧芹',
  'parsley',
  '胡椒',
  'pepper',
  '辣椒粉',
  'chili powder',
  'paprika',
  '红椒粉',
  '姜黄',
  'turmeric',
  '肉桂',
  'cinnamon',
  '孜然',
  'cumin',
  '咖喱粉',
  'curry powder',
  '迷迭香',
  'rosemary',
  '百里香',
  'thyme',
  '牛至',
  'oregano',
  '罗勒',
  'basil',
  '九层塔',
  '月桂叶',
  'bay leaf',
  '香叶',
  '八角',
  'star anise',
  '大料',
  '香料',
  '五香粉',
  '十三香',
  '花椒',
  '调味粉',
  'spice',
  'seasoning',
].any(name.contains);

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
    '橙汁',
    '苹果汁',
    '葡萄汁',
    '西柚汁',
    '柠檬汁',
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

/// nutrientId -> estimate over [intakes] (already window-filtered),
/// filtered to [scope] exactly like the measured detail (feedback
/// 34): a supplement-side row must never include food estimates
/// (spinach/chickpea vitamin C in the supplement row), and a
/// food-side row must never include supplement estimates (Centrum
/// in the non-supplement row). Detail sum = row estimate total.
Map<String, BudgetEstimate> budgetEstimatesFromIntakes(
  List<IntakeEntity> intakes, {
  SourceScope scope = SourceScope.allSources,
}) {
  final totals = <String, double>{};
  final counts = <String, int>{};
  final details = <String, List<BudgetEstimateDetail>>{};
  void add(
    String id,
    double v, {
    required IntakeEntity intake,
    required String sourceLabel,
    required String basisLabel,
    String? matchedEntry,
  }) {
    if (!_scopeIncludes(scope, intakeSourceOf(intake)) &&
        !_syntheticFolateEstimateInScope(scope, intake, id)) {
      return;
    }
    totals[id] = (totals[id] ?? 0) + v;
    counts[id] = (counts[id] ?? 0) + 1;
    (details[id] ??= []).add(
      BudgetEstimateDetail(
        foodName: (intake.meal.name ?? '').trim().isEmpty
            ? '（未命名食物）'
            : intake.meal.name!.trim(),
        amountLabel: intakeAmountLabel(
          amount: intake.amount,
          storedUnit: intake.unit,
          mealUnit: intake.meal.mealUnit,
          servingUnit: intake.meal.servingUnit,
          servingSize: intake.meal.servingSize,
          name: intake.meal.name,
          brands: intake.meal.brands,
        ),
        sourceLabel: sourceLabel,
        basisLabel: basisLabel,
        value: v,
        matchedEntry: matchedEntry,
        day: intake.dateTime,
      ),
    );
  }

  String fmtN(double v) =>
      v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
  String unitOf(String id) => NutrientUnits.canonical[id] ?? '';

  for (final i in intakes) {
    // Scope filtering happens per estimate in add() so a pure
    // declared-estimate F/G/S ordinary meal can contribute only
    // its T2 occupancy estimate to supplement+fortified scope.
    final n = i.meal.nutriments;
    final factor = i.amount / 100.0;
    final name = '${i.meal.name ?? ''} ${i.meal.brands ?? ''}'.toLowerCase();
    final library = matchFoodLibrary(name);
    bool has(List<String> ks) => ks.any(name.contains);
    // Declared estimates (user/AI marked on the food entry): the
    // stored value itself is the estimate. It replaces any
    // library/category auto-estimate for the same nutrient
    // (_reported treats marked ids as reported), so a nutrient is
    // never counted twice for one food.
    final markedIds = n.estimatedNutrientIds ?? const <String>[];
    var saltSodiumEstimateAdded = false;
    var sugarEstimateAdded = false;
    for (final id in markedIds) {
      if (id == 'vitaminD2' || id == 'vitaminD3') continue;
      // fix26.78 (row10): declared-estimate added/free sugars feed
      // the one free-sugars row estimate by max, never summed and
      // never under a separate freeSugars estimate id.
      if (id == 'addedSugars' || id == 'freeSugars') {
        if (sugarEstimateAdded) continue;
        sugarEstimateAdded = true;
        final candidates = <double>[
          if (n.isEstimated('addedSugars') &&
              n.extraNutrients100?['addedSugars'] != null)
            n.extraNutrients100!['addedSugars']!,
          if (n.isEstimated('freeSugars') &&
              n.extraNutrients100?['freeSugars'] != null)
            n.extraNutrients100!['freeSugars']!,
        ].where((v) => v.isFinite).toList();
        if (candidates.isEmpty) continue;
        final per100 = candidates.reduce((a, b) => b > a ? b : a);
        add(
          'addedSugars',
          per100 * factor,
          intake: i,
          sourceLabel: '用户/AI标注估算',
          basisLabel: '每100g ${fmtN(per100)}g × ${fmtN(i.amount)}g',
        );
        continue;
      }
      // Salt/sodium are one quantity: a mark on either twin yields
      // exactly one sodium estimate (previously salt-only marked
      // with a stored sodium value produced no estimate at all,
      // while the sodium slipped into measured; audit §12).
      if (id == 'salt' || id == 'sodium') {
        if (saltSodiumEstimateAdded) continue;
        saltSodiumEstimateAdded = true;
        final sodiumPer100 = SaltSodium.resolveSodiumMg(
          sodiumMg: n.sodium100,
          saltG: n.salt100,
          basis: n.saltSodiumBasis,
        );
        if (sodiumPer100 == null || !sodiumPer100.isFinite) continue;
        final countedFromSalt =
            n.salt100 != null &&
            (n.sodium100 == null || n.saltSodiumBasis == SaltSodium.basisSalt);
        add(
          'sodium',
          sodiumPer100 * factor,
          intake: i,
          sourceLabel: '用户/AI标注估算',
          basisLabel: countedFromSalt
              ? '每100g 盐${fmtN(n.salt100!)}g × ${fmtN(i.amount)}g（钠=盐÷2.5）'
              : '每100g ${fmtN(sodiumPer100)}mg × ${fmtN(i.amount)}g',
        );
        continue;
      }
      final per100 = _per100Value(n, id);
      if (per100 == null || !per100.isFinite) continue;
      add(
        id,
        per100 * factor,
        intake: i,
        sourceLabel: '用户/AI标注估算',
        basisLabel: '每100g ${fmtN(per100)}${unitOf(id)} × ${fmtN(i.amount)}g',
      );
    }
    // Marked D2/D3 feed the vitamin D estimate total (EFSA-equal),
    // mirroring the measured D2+D3 judgement sum.
    final double markedD =
        ((n.isEstimated('vitaminD2')
            ? (n.extraNutrients100?['vitaminD2'] ?? 0)
            : 0) +
        (n.isEstimated('vitaminD3')
            ? (n.extraNutrients100?['vitaminD3'] ?? 0)
            : 0));
    // Storage vitaminD is the unspecified remainder, so marked
    // D2/D3 are separate from a marked remainder and always add.
    if (markedD > 0) {
      add(
        'vitaminD',
        markedD * factor,
        intake: i,
        sourceLabel: '用户/AI标注估算',
        basisLabel: '每100g D2+D3 ${fmtN(markedD)}µg × ${fmtN(i.amount)}g',
      );
    }
    // Marked-estimate synthetic folate also feeds the DFE estimate
    // at 1.7x (DFE = food folate + 1.7 x synthetic, BUILD-13),
    // mirroring the measured synthesis. A measured synthetic value
    // already entered measured DFE, so only the marked case adds
    // here; a marked food-folate value entered via markedIds above.
    if (n.isEstimated('folicAcidSynthetic')) {
      final syntheticPer100 = n.extraNutrients100?['folicAcidSynthetic'];
      if (syntheticPer100 != null && syntheticPer100.isFinite) {
        add(
          'folateDFE',
          1.7 * syntheticPer100 * factor,
          intake: i,
          sourceLabel: '用户/AI标注估算',
          basisLabel:
              '合成叶酸每100g ${fmtN(syntheticPer100)}µg × 1.7 × ${fmtN(i.amount)}g',
        );
      }
    }
    // fix26.28: marked-estimate 5-MTHF (fortified/supplement)
    // feeds DFE estimate at 1.7x and T2 occupancy estimate at
    // 1x, mirroring measured synthesis; measured G/S already
    // entered measured DFE/occupancy, so only marked adds here.
    for (final id in const ['folate5MthfFortified', 'folate5MthfSupplement']) {
      if (!n.isEstimated(id)) continue;
      final per100 = n.extraNutrients100?[id];
      if (per100 == null || !per100.isFinite) continue;
      add(
        'folateDFE',
        1.7 * per100 * factor,
        intake: i,
        sourceLabel: '用户/AI标注估算',
        basisLabel: '5-MTHF每100g ${fmtN(per100)}µg × 1.7 × ${fmtN(i.amount)}g',
      );
      add(
        'folicAcidSynthetic',
        per100 * factor,
        intake: i,
        sourceLabel: '用户/AI标注估算',
        basisLabel: '5-MTHF每100g ${fmtN(per100)}µg × ${fmtN(i.amount)}g',
      );
    }
    // fix26.29: marked-estimate preformed / beta-carotene /
    // other provitamin A feed the total-activity RE estimate
    // (preformed + beta/6 + other/12), mirroring measured
    // synthesis; measured parts already entered measured total.
    final estPreformed = n.isEstimated('vitaminAPreformed')
        ? (n.extraNutrients100?['vitaminAPreformed'] ?? n.vitaminA100)
        : null;
    final estBeta = n.isEstimated('betaCarotene')
        ? (n.extraNutrients100?['betaCarotene'])
        : null;
    final estOther = n.isEstimated('otherProvitaminA')
        ? (n.extraNutrients100?['otherProvitaminA'])
        : null;
    if (estPreformed != null || estBeta != null || estOther != null) {
      add(
        'vitaminATotalRE',
        ((estPreformed ?? 0) +
                betaCaroteneReContribution(estBeta) +
                otherProvitaminAReContribution(estOther)) *
            factor,
        intake: i,
        sourceLabel: '用户/AI标注估算',
        basisLabel: '预制+β-胡萝卜素/6+其他维A原/12 × ${fmtN(i.amount)}g',
      );
    }
    // Added sugars from total sugars (no source distinguishes them).
    // Every ratio/category estimate below first checks _reported:
    // a label-reported (or declared-estimate) value must never get
    // a second estimate stacked on it (audit 2026-12-22 §6).
    if (!_reported(i, 'addedSugars') &&
        !_isExplicitFreeSugarCategory(name) &&
        n.sugars100 != null &&
        n.sugars100!.isFinite) {
      final ratio = _addedSugarRatio(name);
      add(
        'addedSugars',
        n.sugars100! * factor * ratio,
        intake: i,
        sourceLabel: '类别比例',
        basisLabel: '总糖 ${fmtN(n.sugars100! * factor)}g × $ratio',
      );
    }
    // Saturated / trans fat from total fat when label omits them.
    if (n.fat100 != null && n.fat100!.isFinite) {
      if (!_reported(i, 'saturatedFat') &&
          !(library?.nutrientsPer100g.containsKey('saturatedFat') ?? false)) {
        final ratio = _saturatedFatRatio(name);
        add(
          'saturatedFat',
          n.fat100! * factor * ratio,
          intake: i,
          sourceLabel: '类别比例',
          basisLabel: '总脂肪 ${fmtN(n.fat100! * factor)}g × $ratio',
        );
      }
      if (!_reported(i, 'transFat') &&
          !(library?.nutrientsPer100g.containsKey('transFat') ?? false)) {
        final r = has(['饼干', '蛋糕', '油炸', 'biscuit', 'cake', 'fried'])
            ? 0.02
            : 0.005;
        add(
          'transFat',
          n.fat100! * factor * r,
          intake: i,
          sourceLabel: '类别比例',
          basisLabel: '总脂肪 ${fmtN(n.fat100! * factor)}g × $r',
        );
      }
    }
    // Preformed vitamin A from total RAE: animal foods mostly
    // preformed, plant foods mostly carotenoid (not counted). Only
    // for bare RAE — an explicitly declared preformed value is
    // already measured (or a declared estimate) and _reported
    // covers it, so no ratio estimate is stacked on it.
    if (!_reported(i, 'vitaminAPreformed') &&
        n.vitaminA100 != null &&
        n.vitaminA100!.isFinite &&
        !(library?.nutrientsPer100g.containsKey('vitaminAPreformed') ??
            false)) {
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
      add(
        'vitaminAPreformed',
        n.vitaminA100! * factor * r,
        intake: i,
        sourceLabel: '类别比例',
        basisLabel: '维A总量(RAE) ${fmtN(n.vitaminA100! * factor)}µg × $r',
      );
    }
    // Cholesterol typical per-100g by type when label omits it;
    // plant foods ~0. Crude, labelled estimate.
    if (!_reported(i, 'cholesterol') &&
        !(library?.nutrientsPer100g.containsKey('cholesterol') ?? false)) {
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
      if (per100 != null) {
        add(
          'cholesterol',
          per100 * factor,
          intake: i,
          sourceLabel: '类别典型值',
          basisLabel: '每100g ${fmtN(per100)}mg × ${fmtN(i.amount)}g',
        );
      }
    }
    // Fibre from carbohydrates when omitted.
    if (!_reported(i, 'fibre') &&
        !(library?.nutrientsPer100g.containsKey('fibre') ?? false) &&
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
      add(
        'fibre',
        n.carbohydrates100! * factor * r,
        intake: i,
        sourceLabel: '类别比例',
        basisLabel: '碳水 ${fmtN(n.carbohydrates100! * factor)}g × $r',
      );
    }
    // Omega-3 EPA+DHA typical per-100g for oily fish (no field).
    if (!_reported(i, 'omega3EpaDha') &&
        !(library?.nutrientsPer100g.containsKey('omega3EpaDha') ?? false) &&
        has(['沙丁鱼', 'sardine'])) {
      add(
        'omega3EpaDha',
        1900 * factor,
        intake: i,
        sourceLabel: '类别典型值',
        basisLabel: '每100g 1900mg × ${fmtN(i.amount)}g',
      );
    } else if (!_reported(i, 'omega3EpaDha') &&
        !(library?.nutrientsPer100g.containsKey('omega3EpaDha') ?? false) &&
        has(['鲭鱼', 'mackerel', 'caballa'])) {
      add(
        'omega3EpaDha',
        1060 * factor,
        intake: i,
        sourceLabel: '类别典型值',
        basisLabel: '每100g 1060mg × ${fmtN(i.amount)}g',
      );
    } else if (!_reported(i, 'omega3EpaDha') &&
        !(library?.nutrientsPer100g.containsKey('omega3EpaDha') ?? false) &&
        has(['三文鱼', 'salmon'])) {
      add(
        'omega3EpaDha',
        1500 * factor,
        intake: i,
        sourceLabel: '类别典型值',
        basisLabel: '每100g 1500mg × ${fmtN(i.amount)}g',
      );
    }
    // Food water estimate (feedback 8): solid food moisture by
    // category, estimate-only, never mixed into measured 'water'.
    // Liquids logged in ml/L are measured (adapter amounts), so
    // they are excluded here to avoid double counting; a reported
    // water value (extra['water'], e.g. egg 76.15g) likewise must
    // not get a category moisture estimate stacked on it.
    // fix26.38 row19: a gram-based catalog liquid logged by ml is
    // marked whole-entry estimated (density ~1), water included, so
    // measured water is excluded above — and the solid-moisture
    // estimate below skips liquids, so total water vanished
    // entirely （目录豆浆/椰奶 unknown, no contribution). Carry it in
    // the estimate layer at the beverage ratio （豆浆 94, 椰奶 90);
    // a declared water value already entered via the marked loop.
    final liquidMl = liquidMlOfIntake(i);
    if (liquidMl != null &&
        n.isEstimated('water') &&
        _per100Value(n, 'water') == null) {
      final ratio = beverageWaterRatio(name);
      if (ratio > 0) {
        add(
          'water',
          liquidMl * ratio,
          intake: i,
          sourceLabel: '含水比例',
          basisLabel:
              '液体 ${fmtN(liquidMl)}ml × 含水比例 ${ratio.toStringAsFixed(2)}'
              '（密度≈1估算）',
        );
      }
    }
    if (liquidMlOfIntake(i) == null && !_reported(i, 'water')) {
      final ratio = _foodWaterRatio(name);
      if (ratio != null) {
        add(
          'water',
          i.amount * ratio,
          intake: i,
          sourceLabel: '含水比例',
          basisLabel:
              '${fmtN(i.amount)}g × 含水${(ratio * 100).toStringAsFixed(0)}%',
        );
      }
    }
    // Label-absent vitamins/minerals (feedback 11 + B-block):
    // specific-food typical values override the category average
    // per nutrient (spinach vitamin C 28.1 mg/100g, not the
    // generic vegetable 25); spices estimate automatically so the
    // user never hand-fills pepper/parsley. Estimate-only, and
    // only when the label/extra map does not already report the
    // nutrient.
    // Food library phase A (2026-12-20): a matched specific food
    // (387 entries, Ciqual 2025 / USDA SR Legacy per nutrient)
    // overrides category and
    // hand-table values per nutrient; still estimate-only and
    // only for nutrients the record does not report.
    final categoryMicro = _categoryMicroEstimates(name);
    final specificMicro = _specificFoodMicroEstimates(name);
    final micro = <String, double>{
      ...categoryMicro,
      ...?library?.nutrientsPer100g,
      // Hand-curated specific/spice values win over the library:
      // dried parsley (122) must not be overridden by the fresh
      // parsley library entry (133) via the bare 欧芹 alias.
      ...specificMicro,
    };
    for (final e in micro.entries) {
      if (_reported(i, e.key)) continue;
      // Winning layer per nutrient, for the source breakdown:
      // specific/spice table > food library > category average.
      final fromSpecific = specificMicro.containsKey(e.key);
      final fromLibrary =
          !fromSpecific &&
          (library?.nutrientsPer100g.containsKey(e.key) ?? false);
      add(
        e.key,
        e.value * factor,
        intake: i,
        sourceLabel: fromSpecific
            ? (_isSpiceName(name) ? '香料表·USDA典型值' : '具体食物表·USDA典型值')
            : fromLibrary
            ? switch (library!.sourceOf(e.key)) {
                NutrientSource.ciqual2025 => '食物库·Ciqual 2025',
                NutrientSource.ciqualDerived => '食物库·Ciqual 2025（合成）',
                NutrientSource.usdaSrLegacy => '食物库·USDA SR Legacy',
              }
            : '类别典型值',
        basisLabel:
            '每100g ${fmtN(e.value)}${unitOf(e.key)} × ${fmtN(i.amount)}g',
        matchedEntry: fromLibrary
            ? library!.sourceOf(e.key) == NutrientSource.usdaSrLegacy
                  ? '${library.nameZh}（${library.usdaDescription}）'
                  : '${library.nameZh}（Ciqual #${library.ciqualCode} '
                        '${library.ciqualNameFr}）'
            : null,
      );
    }
    // NOT estimated (no reliable proxy, would be inventing numbers):
    // contaminants (methylmercury, cadmium, inorganic arsenic, lead,
    // acrylamide, PAH, nitrite, sulfite), vitamin K2, folate,
    // iodine, selenium, caffeine, alcohol — panel notes this.
    // Vitamin K1 is estimated ONLY from the spice table below
    // (parsley/pepper typical values are well documented and the
    // amounts are grams); general foods still get no K1 estimate.
  }
  return {
    for (final id in totals.keys)
      id: BudgetEstimate(
        totals[id]!,
        counts[id]!,
        (details[id] ?? [])..sort((a, b) => b.value.compareTo(a.value)),
      ),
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

/// Water-content ratio of a beverage by name (feedback 17):
/// non-water drinks count toward total water by their typical
/// moisture fraction, pure water counts 100%. Milk 0.87 is GY's
/// figure (USDA whole milk ~87-88% water); the rest are typical
/// USDA moisture values for the category. An unrecognised liquid
/// defaults to 1.0 (preserves the pre-feedback-17 behaviour for
/// plainly-logged water) — the panel wording says so.
double beverageWaterRatio(String name) {
  final n = name.toLowerCase();
  bool has(List<String> ks) => ks.any(n.contains);
  // R042: cooking oil is not water. An ml-logged oil used to fall
  // through to the unrecognised-liquid default 1.0 and move the
  // drinking chip millilitre for millilitre. Oils/fats count 0;
  // honey/syrup are mostly sugar, vinegar mostly water.
  // Bare 油 / oil / fat names (f21油, 油, 黄油, butter) count 0 too;
  // 酱油/蚝油 (sauces), 油条/油菜/牛油果 are not cooking oil.
  final sauceOrVeg = has([
    '酱油',
    '蚝油',
    '油条',
    '油菜',
    '油麦菜',
    '牛油果',
    'soy sauce',
    'avocado',
  ]);
  if (!sauceOrVeg &&
      (has([
            '橄榄油',
            '菜籽油',
            '花生油',
            '葵花籽油',
            '玉米油',
            '大豆油',
            '芝麻油',
            '椰子油',
            '食用油',
            '色拉油',
            '调和油',
            '黄油',
            '奶油',
            '猪油',
            '牛油',
            '羊油',
            '鱼油',
            '油脂',
            'olive oil',
            'sunflower oil',
            'canola oil',
            'corn oil',
            'soybean oil',
            'peanut oil',
            'sesame oil',
            'coconut oil',
            'vegetable oil',
            'cooking oil',
            'aceite',
            'butter',
            'mantequilla',
            'lard',
            'ghee',
          ]) ||
          n.trim().endsWith('油') ||
          n.contains('油 ') ||
          n.trim() == 'oil' ||
          n.trim().endsWith(' oil')))
    return 0;
  if (has(['蜂蜜', 'honey', '糖浆', 'syrup', 'miel'])) return 0.17;
  if (has(['醋', 'vinegar', 'vinagre'])) return 0.95;
  // Order matters: 奶茶 before 茶/奶, 西瓜汁 before 西瓜-as-solid,
  // and plain 水/water last so e.g. watermelon never reads as water.
  if (has(['奶茶', 'milk tea', 'bubble tea'])) return 0.85;
  // Specific milks before generic milk: 'soy milk'/'coconut milk'
  // contain 'milk' and used to fall into the 0.87 dairy branch
  // (fix26.37 row19).
  if (has(['豆浆', 'soy milk', 'soymilk', 'bebida de soja'])) return 0.94;
  if (has(['杏仁奶', 'almond milk', 'bebida de almendras'])) return 0.95;
  if (has([
    '椰奶',
    'coconut milk',
    'leche de coco',
    'bebida de coco',
    '燕麦奶',
    'oat milk',
    'bebida de avena',
  ]))
    return 0.90;
  if (has(['酸奶', 'yogurt', 'yoghurt'])) return 0.85;
  if (has(['牛奶', '鲜奶', 'milk', 'leche'])) return 0.87;
  if (has(['果汁', '橙汁', '苹果汁', '葡萄汁', '西柚汁', '柠檬汁', 'juice', 'zumo']))
    return 0.88;
  if (has(['可乐', '汽水', 'cola', 'soda', '雪碧', 'sprite'])) return 0.90;
  if (has(['运动饮料', 'sports drink'])) return 0.94;
  if (has(['啤酒', 'beer', 'cerveza'])) return 0.93;
  if (has(['葡萄酒', '红酒', '白葡萄酒', 'wine', 'vino'])) return 0.87;
  if (has(['白酒', '威士忌', '伏特加', 'whisky', 'whiskey', 'vodka'])) {
    return 0.60;
  }
  if (has(['咖啡', 'coffee', '茶', 'tea'])) return 0.99;
  if (has(['汤', 'soup', 'broth'])) return 0.92;
  // Pure water (and anything unrecognised): 100%.
  return 1.0;
}

/// Drinking amount vs total-water contribution of meal liquids,
/// kept apart for display (feedback 17): [liquidVolumeMl] is how
/// much was drunk (milk 500 + water 350 = 850 ml), [waterContentMl]
/// is what counts toward total water (500x0.87 + 350 = 785 ml).
class BeverageWaterTotals {
  final double liquidVolumeMl;
  final double waterContentMl;
  const BeverageWaterTotals(this.liquidVolumeMl, this.waterContentMl);
}

BeverageWaterTotals beverageWaterTotals(List<IntakeEntity> intakes) {
  var volume = 0.0;
  var content = 0.0;
  for (final i in intakes) {
    final ml = liquidMlOfIntake(i);
    if (ml == null) continue;
    final ratio = beverageWaterRatio(
      '${i.meal.name ?? ''} ${i.meal.brands ?? ''}',
    );
    // Oil (ratio 0) is neither drinking volume nor water (R042).
    if (ratio <= 0) continue;
    volume += ml;
    content += ml * ratio;
  }
  return BeverageWaterTotals(volume, content);
}

/// Water-content contribution of meal liquids, for the home top
/// chip: quick-water entries (pure water, 100%) + liquids logged
/// in meals at their water ratio, so the top number and the diary
/// total-water row move together (feedback 8 + 17: milk 500 ml
/// moves both by 435, not 500).
double mealLiquidWaterMl(List<IntakeEntity> intakes) =>
    beverageWaterTotals(intakes).waterContentMl;

/// Typical moisture fraction of a solid food by category name.
/// Null = unknown category, no estimate invented.
double? _foodWaterRatio(String name) {
  bool has(List<String> ks) => ks.any(name.contains);
  // Plant milks before generic milk, same ratios as
  // beverageWaterRatio (fix26.38 row19): a gram-logged catalog
  // 豆浆/椰奶 must read 94/90, not dairy 87.
  if (has(['豆浆', 'soy milk', 'soymilk', 'bebida de soja'])) return 0.94;
  if (has(['杏仁奶', 'almond milk', 'bebida de almendras'])) return 0.95;
  if (has([
    '椰奶',
    'coconut milk',
    'leche de coco',
    'bebida de coco',
    '燕麦奶',
    'oat milk',
    'bebida de avena',
  ]))
    return 0.90;
  if (has(['牛奶', '酸奶', 'milk', 'yogurt', 'yoghurt'])) {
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
  if (has(['香料', '胡椒粉', '辣椒粉', '咖喱粉', '孜然', '肉桂', '姜黄', 'spice'])) {
    return 0.10; // dried spices ~10% moisture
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

/// Stored per-100 value for a budget nutrientId (legacy slot or
/// extra map), canonical unit. Null = unknown.
double? _per100Value(MealNutrimentsEntity n, String id) {
  final extra = n.extraNutrients100;
  return switch (id) {
    'energy' => n.energyKcal100,
    'protein' => n.proteins100,
    'fat' => n.fat100,
    'saturatedFat' => n.saturatedFat100,
    'monounsaturatedFat' => n.monounsaturatedFat100,
    'polyunsaturatedFat' => n.polyunsaturatedFat100,
    'transFat' => n.transFat100,
    'cholesterol' => n.cholesterol100,
    'carbohydrates' => n.carbohydrates100,
    'sugars' => n.sugars100,
    'fibre' => n.fiber100,
    'sodium' => n.sodium100,
    'salt' => n.salt100,
    'potassium' => n.potassium100,
    'magnesium' => n.magnesium100,
    'calcium' => n.calcium100,
    'iron' => n.iron100,
    'zinc' => n.zinc100,
    'phosphorus' => n.phosphorus100,
    // Explicit preformed marker wins; the legacy slot is the mirror
    // (or bare RAE for OFF/FDC, used only for the ratio estimate).
    'vitaminAPreformed' => extra?['vitaminAPreformed'] ?? n.vitaminA100,
    'vitaminC' => n.vitaminC100,
    'vitaminD' => n.vitaminD100,
    'vitaminB6' => n.vitaminB6100,
    'vitaminB12' => n.vitaminB12100,
    'niacinNE' => n.niacin100,
    'dryResidue' => n.dryResidue100,
    'bicarbonate' => n.bicarbonate100,
    'chloride' => n.chloride100,
    _ => extra?[id],
  };
}

bool _reported(IntakeEntity i, String id) {
  final n = i.meal.nutriments;
  // A declared estimate already supplies this nutrient: no
  // library/category auto-estimate on top (no double counting).
  if (n.isEstimated(id)) return true;
  if (n.extraNutrients100?.containsKey(id) ?? false) return true;
  // Parent nutrients are also reported when only a split form is:
  // D3 alone must not get a library total-vitamin-D estimate
  // stacked on it, likewise nicotinamide/nicotinic acid for NE
  // (audit 2026-12-22 §6). Declared-estimate split forms count too.
  if (id == 'vitaminD' &&
      (n.isEstimated('vitaminD2') ||
          n.isEstimated('vitaminD3') ||
          (n.extraNutrients100?.containsKey('vitaminD2') ?? false) ||
          (n.extraNutrients100?.containsKey('vitaminD3') ?? false))) {
    return true;
  }
  // fix26.78 (row10): reported (or declared-estimate) free sugars
  // already supply the free-sugars row — no ratio estimate on top.
  if (id == 'addedSugars' &&
      (n.isEstimated('freeSugars') ||
          (n.extraNutrients100?.containsKey('freeSugars') ?? false))) {
    return true;
  }
  if (id == 'niacinNE' &&
      (n.isEstimated('nicotinamide') ||
          n.isEstimated('nicotinicAcid') ||
          (n.extraNutrients100?.containsKey('nicotinamide') ?? false) ||
          (n.extraNutrients100?.containsKey('nicotinicAcid') ?? false))) {
    return true;
  }
  // Explicit preformed vitamin A is reported; bare RAE is not, so
  // the RAE ratio estimate can still cover OFF/FDC records.
  if (id == 'vitaminAPreformed') {
    return _explicitPreformedPer100(i) != null;
  }
  return switch (id) {
    'energy' => n.energyKcal100 != null,
    'protein' => n.proteins100 != null,
    'fat' => n.fat100 != null,
    'saturatedFat' => n.saturatedFat100 != null,
    'transFat' => n.transFat100 != null,
    'cholesterol' => n.cholesterol100 != null,
    'carbohydrates' => n.carbohydrates100 != null,
    'fibre' => n.fiber100 != null,
    'sodium' => n.sodium100 != null || n.salt100 != null,
    'vitaminD' => n.vitaminD100 != null,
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

/// Specific-food typical per-100g values (B-block), overriding the
/// category averages above per nutrient. Two groups:
///
/// * Vitamin C for common vegetables/fruit (USDA FoodData Central,
///   raw): spinach 28.1 mg/100g is the anchor case — the generic
///   vegetable average (25) misstates specific foods both ways
///   (tomato 13.7, broccoli 89.2), so a named food uses its own
///   typical value and only unnamed category foods use the average.
/// * Spices (胡椒粉/欧芹/辣椒粉/姜黄/肉桂/孜然/咖喱粉/迷迭香/
///   百里香/牛至/罗勒/月桂叶/八角 + generic 香料 fallback): dried
///   USDA typical values, estimated automatically so gram-level
///   seasoning never needs hand-filling. This is also the ONLY
///   vitamin K1 estimate (parsley/pepper K1 is well documented);
///   folate/iodine/selenium etc. stay unestimated even here.
///
/// All estimate-only （估算另计）, never merged into measured totals,
/// and skipped per nutrient when the label already reports it.
Map<String, double> _specificFoodMicroEstimates(String name) {
  bool has(List<String> ks) => ks.any(name.contains);
  // --- Spices first: 姜黄 contains 姜, 辣椒粉 is not fresh 辣椒,
  // 欧芹干/罗勒干 (dried) differ ~8x from fresh. ---
  if (has(['欧芹干', '干欧芹', 'dried parsley', 'parsley flakes'])) {
    return const {
      'vitaminC': 122,
      'vitaminK1': 1359.5,
      'vitaminB2': 0.74,
      'vitaminE': 4.9,
      'calcium': 1140,
      'iron': 22.0,
      'magnesium': 422,
      'phosphorus': 222,
      'potassium': 2683,
      'zinc': 5.5,
      'manganese': 3.1,
    };
  }
  if (has(['欧芹', 'parsley'])) {
    // Fresh parsley.
    return const {
      'vitaminC': 133,
      'vitaminK1': 1640,
      'vitaminB2': 0.1,
      'vitaminE': 0.75,
      'calcium': 138,
      'iron': 6.2,
      'magnesium': 50,
      'phosphorus': 58,
      'potassium': 554,
      'zinc': 1.1,
      'manganese': 0.16,
    };
  }
  if (has(['白胡椒', 'white pepper'])) {
    return const {'calcium': 265, 'iron': 14.3, 'magnesium': 90, 'zinc': 1.0};
  }
  if (has(['胡椒粉', '黑胡椒', 'black pepper'])) {
    return const {
      'vitaminK1': 163.7,
      'vitaminB2': 0.24,
      'vitaminB6': 0.29,
      'niacinNE': 1.1,
      'vitaminE': 1.0,
      'calcium': 443,
      'iron': 9.7,
      'magnesium': 171,
      'phosphorus': 158,
      'potassium': 1329,
      'zinc': 1.2,
      'manganese': 6.3,
      'copper': 0.4,
    };
  }
  if (has(['辣椒粉', 'chili powder', 'paprika', '红椒粉'])) {
    return const {
      'vitaminC': 76.4,
      'vitaminK1': 105.7,
      'vitaminE': 2.4,
      'calcium': 330,
      'iron': 17.3,
      'magnesium': 152,
      'phosphorus': 281,
      'potassium': 1950,
      'zinc': 1.6,
      'manganese': 1.6,
    };
  }
  if (has(['姜黄', 'turmeric'])) {
    return const {
      'vitaminC': 25.9,
      'vitaminB6': 1.8,
      'calcium': 168,
      'iron': 41.4,
      'magnesium': 208,
      'phosphorus': 299,
      'potassium': 2080,
      'zinc': 4.4,
      'manganese': 7.8,
    };
  }
  if (has(['肉桂', 'cinnamon'])) {
    return const {
      'vitaminK1': 31.2,
      'vitaminE': 2.3,
      'calcium': 1002,
      'iron': 8.3,
      'magnesium': 60,
      'phosphorus': 64,
      'potassium': 431,
      'zinc': 1.8,
      'manganese': 17.5,
    };
  }
  if (has(['孜然', 'cumin'])) {
    return const {
      'vitaminB2': 0.33,
      'niacinNE': 4.6,
      'vitaminE': 3.3,
      'calcium': 931,
      'iron': 66.4,
      'magnesium': 366,
      'phosphorus': 499,
      'potassium': 1788,
      'zinc': 4.8,
      'manganese': 3.3,
    };
  }
  if (has(['咖喱粉', 'curry powder'])) {
    return const {
      'vitaminK1': 31.3,
      'vitaminE': 2.1,
      'calcium': 525,
      'iron': 19.1,
      'magnesium': 255,
      'phosphorus': 367,
      'potassium': 1543,
      'zinc': 1.7,
    };
  }
  if (has(['迷迭香', 'rosemary'])) {
    return const {
      'vitaminC': 61.2,
      'vitaminE': 1.9,
      'calcium': 1280,
      'iron': 29.3,
      'magnesium': 220,
      'potassium': 955,
      'zinc': 3.2,
      'manganese': 1.9,
    };
  }
  if (has(['百里香', 'thyme'])) {
    return const {
      'vitaminC': 50,
      'vitaminK1': 1714.5,
      'vitaminE': 7.5,
      'calcium': 1890,
      'iron': 123.6,
      'magnesium': 220,
      'potassium': 814,
      'zinc': 6.2,
      'manganese': 7.9,
    };
  }
  if (has(['牛至', 'oregano'])) {
    return const {
      'vitaminK1': 621.7,
      'vitaminE': 18.3,
      'vitaminB6': 1.04,
      'calcium': 1597,
      'iron': 36.8,
      'magnesium': 270,
      'potassium': 1260,
      'zinc': 4.3,
      'manganese': 4.4,
    };
  }
  if (has(['罗勒', 'basil', '九层塔'])) {
    // Fresh basil typical values; dried is ~8x denser, so a dried
    // entry underestimates — still estimate-only, never measured.
    return const {
      'vitaminC': 18,
      'vitaminK1': 414.8,
      'calcium': 177,
      'iron': 3.2,
      'magnesium': 64,
      'potassium': 295,
    };
  }
  if (has(['月桂叶', 'bay leaf', '香叶'])) {
    return const {
      'vitaminC': 46.5,
      'vitaminB6': 1.74,
      'calcium': 834,
      'iron': 43,
      'magnesium': 120,
      'potassium': 529,
    };
  }
  if (has(['八角', 'star anise', '大料'])) {
    return const {
      'vitaminC': 21,
      'calcium': 646,
      'iron': 36.9,
      'magnesium': 170,
      'potassium': 1441,
    };
  }
  if (has(['香料', '五香粉', '十三香', '花椒', '调味粉', 'spice', 'seasoning'])) {
    // Generic dried-spice average: better than hand-filling or
    // silently zero for gram-level seasoning.
    return const {
      'vitaminC': 20,
      'vitaminK1': 120,
      'vitaminE': 2,
      'calcium': 600,
      'iron': 20,
      'magnesium': 250,
      'phosphorus': 300,
      'potassium': 1600,
      'zinc': 2.5,
      'manganese': 3,
    };
  }
  // --- Vitamin C by specific vegetable/fruit (USDA raw). ---
  // 核桃 is a nut, not a peach; category estimate already covers it.
  if (has(['核桃', 'walnut'])) return const {};
  double? vitC;
  if (has(['菠菜', 'spinach', 'espinaca'])) {
    vitC = 28.1;
  } else if (has(['西兰花', 'broccoli'])) {
    vitC = 89.2;
  } else if (has(['花椰菜', '菜花', 'cauliflower'])) {
    vitC = 48.2;
  } else if (has(['红椒', '红甜椒', 'red pepper'])) {
    vitC = 127.7;
  } else if (has(['黄椒', 'yellow pepper'])) {
    vitC = 183.5;
  } else if (has(['青椒', '甜椒', 'bell pepper', 'green pepper'])) {
    vitC = 80.4;
  } else if (has(['苦瓜', 'bitter melon'])) {
    vitC = 84.0;
  } else if (has(['小白菜', '上海青', 'bok choy'])) {
    vitC = 45.0;
  } else if (has(['白菜', 'napa'])) {
    vitC = 27.0;
  } else if (has(['番茄', '西红柿', 'tomato', 'tomate'])) {
    vitC = 13.7;
  } else if (has(['黄瓜', 'cucumber'])) {
    vitC = 2.8;
  } else if (has(['胡萝卜', 'carrot'])) {
    vitC = 5.9;
  } else if (has(['芹菜', 'celery'])) {
    vitC = 3.1;
  } else if (has(['生菜', 'lettuce'])) {
    vitC = 9.2;
  } else if (has(['土豆', '马铃薯', 'potato'])) {
    vitC = 19.7;
  } else if (has(['红薯', '地瓜', 'sweet potato'])) {
    vitC = 2.4;
  } else if (has(['洋葱', 'onion'])) {
    vitC = 7.4;
  } else if (has(['大蒜', 'garlic'])) {
    vitC = 31.2;
  } else if (has(['生姜', '姜', 'ginger'])) {
    vitC = 5.0;
  } else if (has(['四季豆', '豆角', 'green bean'])) {
    vitC = 12.2;
  } else if (has(['豌豆', 'peas'])) {
    vitC = 40.0;
  } else if (has(['玉米', 'corn'])) {
    vitC = 6.8;
  } else if (has(['西葫芦', 'zucchini'])) {
    vitC = 17.9;
  } else if (has(['茄子', 'eggplant'])) {
    vitC = 2.2;
  } else if (has(['蘑菇', 'mushroom'])) {
    vitC = 2.1;
  } else if (has(['芦笋', 'asparagus'])) {
    vitC = 5.6;
  } else if (has(['秋葵', 'okra'])) {
    vitC = 23.0;
  } else if (has(['南瓜', 'pumpkin'])) {
    vitC = 9.0;
  } else if (has(['牛油果', 'avocado'])) {
    vitC = 10.0;
  } else if (has(['猕猴桃', '奇异果', 'kiwi'])) {
    vitC = 92.7;
  } else if (has(['柠檬', 'lemon'])) {
    vitC = 53.0;
  } else if (has(['西柚', 'grapefruit'])) {
    vitC = 31.2;
  } else if (has(['柚子', 'pomelo'])) {
    vitC = 61.0;
  } else if (has(['橙', 'orange', 'naranja'])) {
    vitC = 53.2;
  } else if (has(['芒果', 'mango'])) {
    vitC = 36.4;
  } else if (has(['菠萝', '凤梨', 'pineapple'])) {
    vitC = 47.8;
  } else if (has(['木瓜', 'papaya'])) {
    vitC = 60.9;
  } else if (has(['草莓', 'strawberry'])) {
    vitC = 58.8;
  } else if (has(['蓝莓', 'blueberry'])) {
    vitC = 9.7;
  } else if (has(['西瓜', 'watermelon'])) {
    vitC = 8.1;
  } else if (has(['苹果', 'apple'])) {
    vitC = 4.6;
  } else if (has(['香蕉', 'banana'])) {
    vitC = 8.7;
  } else if (has(['樱桃', 'cherry'])) {
    vitC = 7.0;
  } else if (has(['李子', 'plum'])) {
    vitC = 9.5;
  } else if (has(['梨', 'pear'])) {
    vitC = 4.3;
  } else if (has(['桃', 'peach'])) {
    vitC = 6.6;
  }
  return vitC == null ? const {} : {'vitaminC': vitC};
}

/// Explanatory note only (BUILD-15): research GY cited puts D2
/// potency around 0.5-0.6 (about 0.55) of D3, but no total in
/// this adapter is weighted by it any more — judgement and every
/// displayed sum are the EFSA-equal D2+D3+unspecified total.
/// The 0.55 figure survives only in this explanation text.
const String vitaminD2PotencyNoteZh =
    '研究提示维生素D2效力约为D3的0.5–0.6倍（约0.55），仅作说明；'
    '判定与合计按EFSA等值D2+D3计算，不做0.55折算。';

/// Split vitamin D / K2 totals over [intakes] for panel display.
/// D2/D3 come from extraNutrients100; legacy vitaminD100 is the
/// unspecified-form remainder. Judgement and display both use
/// the EFSA-equal sum (adapter amounts['vitaminD'] /
/// [VitaminSplitTotals.dTotalEfsaUg]); see
/// [vitaminD2PotencyNoteZh] for why no 0.55 weighting is applied.
class VitaminSplitTotals {
  final double d2Ug;
  final double d3Ug;
  final double dUnspecifiedUg;
  final double k2Ug;

  /// Any record actually carries vitamin K2 data (explicit 0
  /// counts). Without it K2 is unknown — never displayed 0.0
  /// (fix14 K2疑点）.
  final bool k2Known;
  const VitaminSplitTotals({
    required this.d2Ug,
    required this.d3Ug,
    required this.dUnspecifiedUg,
    required this.k2Ug,
    this.k2Known = false,
  });
  double get dTotalEfsaUg => d2Ug + d3Ug + dUnspecifiedUg;

  /// Deprecated alias kept so existing panel code compiles until
  /// it drops the old 效力估算 row: BUILD-15 removed the
  /// 0.55-weighted total, so this is now exactly the EFSA-equal
  /// total, never a discounted figure.
  @Deprecated('Use dTotalEfsaUg; 0.55 weighting removed in BUILD-15')
  double get potencyEstimateUg => dTotalEfsaUg;
  bool get hasAny => dTotalEfsaUg > 0 || k2Ug > 0;
}

VitaminSplitTotals vitaminSplitTotals(List<IntakeEntity> intakes) {
  var d2 = 0.0, d3 = 0.0, unspecified = 0.0, k2 = 0.0;
  var k2Known = false;
  for (final i in intakes) {
    final factor = i.amount / 100.0;
    final n = i.meal.nutriments;
    final extra = n.extraNutrients100 ?? const <String, double>{};
    if (!n.isEstimated('vitaminD2')) d2 += (extra['vitaminD2'] ?? 0) * factor;
    if (!n.isEstimated('vitaminD3')) d3 += (extra['vitaminD3'] ?? 0) * factor;
    if (!n.isEstimated('vitaminK2') && extra['vitaminK2'] != null) {
      k2Known = true;
      k2 += extra['vitaminK2']! * factor;
    }
    if (!n.isEstimated('vitaminD') &&
        n.vitaminD100 != null &&
        n.vitaminD100!.isFinite) {
      unspecified += n.vitaminD100! * factor;
    }
  }
  return VitaminSplitTotals(
    d2Ug: d2,
    d3Ug: d3,
    dUnspecifiedUg: unspecified,
    k2Ug: k2,
    k2Known: k2Known,
  );
}

/// --- Niacin form assessment (BUILD-15) ------------------------------
/// Unspecified niacin NE is NEVER conservatively counted as
/// nicotinic acid any more. The old warning layer assumed the
/// risky form for supplement/fortified NE-only entries, which
/// fired a 10 mg nicotinic-acid alarm on ordinary nicotinamide
/// multivitamins. New rule, implemented here at adapter level so
/// every warning/panel consumer shares it:
///  * NE with no (or only partial) nicotinamide/nicotinic-acid
///    split is reported as 待核 (form to check) and triggers no
///    cap warning by itself, however large it is;
///  * a warning is raised only for an explicitly declared form
///    over its own cap: nicotinic acid > 10 mg, nicotinamide
///    > 900 mg (strictly over, supplement+fortified scope, the
///    same scope as the engine's level-5 niacin caps).
/// Declared-estimate values count toward their explicit form but
/// set [NiacinFormAssessment.estimateInvolved]; an estimated NE
/// still only lands in the 待核 bucket. Adapter functions never
/// mutate the intake or its estimated-nutrient marks.
class NiacinFormAssessment {
  /// Explicitly declared nicotinic acid, mg (supplement+fortified).
  final double nicotinicAcidMg;

  /// Explicitly declared nicotinamide, mg (supplement+fortified).
  final double nicotinamideMg;

  /// NE not accounted for by an explicit split, mg: 待核 only.
  final double unspecifiedNeMg;

  /// Records contributing unspecified NE.
  final int unspecifiedRecords;

  /// A declared estimate participates in any figure above.
  final bool estimateInvolved;

  const NiacinFormAssessment({
    required this.nicotinicAcidMg,
    required this.nicotinamideMg,
    required this.unspecifiedNeMg,
    required this.unspecifiedRecords,
    required this.estimateInvolved,
  });

  static const double nicotinicAcidCapMg = 10;
  static const double nicotinamideCapMg = 900;

  bool get nicotinicAcidOverCap => nicotinicAcidMg > nicotinicAcidCapMg;
  bool get nicotinamideOverCap => nicotinamideMg > nicotinamideCapMg;

  /// True only for an explicitly declared form over its cap.
  /// Unspecified NE alone never warns.
  bool get hasCapWarning => nicotinicAcidOverCap || nicotinamideOverCap;

  bool get needsFormCheck => unspecifiedNeMg > 0;

  /// One-line Chinese summary; empty when there is nothing to say.
  String get labelZh {
    final parts = <String>[
      if (nicotinicAcidOverCap)
        '明确烟酸 ${_fmtBudgetNum(nicotinicAcidMg)}mg 已超10mg上限',
      if (nicotinamideOverCap)
        '明确烟酰胺 ${_fmtBudgetNum(nicotinamideMg)}mg 已超900mg上限',
      if (needsFormCheck)
        '烟酸形式待核：未分型NE ${_fmtBudgetNum(unspecifiedNeMg)}mg'
            '（不按烟酸保守计、不触发上限警告，请核对是烟酸还是烟酰胺）',
    ];
    return parts.join('；');
  }
}

NiacinFormAssessment niacinFormAssessmentFromIntakes(
  List<IntakeEntity> intakes,
) {
  var nicotinic = 0.0;
  var nicotinamide = 0.0;
  var unspecified = 0.0;
  var unspecifiedRecords = 0;
  var estimateInvolved = false;
  for (final i in intakes) {
    // Caps count supplement + fortified only (engine level 5);
    // ordinary food niacin never enters either cap or 待核.
    if (intakeSourceOf(i) == IntakeSource.food) continue;
    final factor = i.amount / 100.0;
    if (!factor.isFinite || factor <= 0) continue;
    final n = i.meal.nutriments;
    final extra = n.extraNutrients100 ?? const <String, double>{};
    double amountOf(String id, double? per100) {
      if (per100 == null || !per100.isFinite || per100 <= 0) return 0;
      if (n.isEstimated(id)) estimateInvolved = true;
      return per100 * factor;
    }

    final acid = amountOf('nicotinicAcid', extra['nicotinicAcid']);
    final amide = amountOf('nicotinamide', extra['nicotinamide']);
    nicotinic += acid;
    nicotinamide += amide;
    final ne = amountOf('niacinNE', n.niacin100);
    // Whatever NE the explicit split does not account for stays
    // unspecified: 待核, never assumed to be nicotinic acid.
    final rest = ne - acid - amide;
    if (rest > 0) {
      unspecified += rest;
      unspecifiedRecords++;
    }
  }
  return NiacinFormAssessment(
    nicotinicAcidMg: nicotinic,
    nicotinamideMg: nicotinamide,
    unspecifiedNeMg: unspecified,
    unspecifiedRecords: unspecifiedRecords,
    estimateInvolved: estimateInvolved,
  );
}

/// --- Free-sugars known lower bound (BUILD-15) -----------------------
/// WHO free sugars = added sugars + sugars naturally present in
/// honey, syrups, fruit juices and juice concentrates. The
/// adapter's addedSugars figure is a ratio estimate; this is the
/// complementary hard floor that needs no ratio guessing:
///  * an explicitly reported addedSugars value counts in full
///    (added is a subset of free), and an explicitly reported
///    freeSugars value (fix26.78) counts in full and fully
///    determines the record;
///  * for the explicit categories 果汁 / 蜂蜜 / 糖浆 (juice /
///    honey / syrup, incl. concentrates), ALL reported total
///    sugars are free sugars by definition, so they count in
///    full — no 0.95 ratio;
///  * several on one record: max(), never the sum (no double
///    count — free already contains its added part);
///  * declared-estimate sugars/added values are not "known", so
///    they contribute 0 to the floor and the record counts as
///    unknown instead;
///  * every other record whose free-sugar amount is not fully
///    determined counts in [FreeSugarsLowerBound.unknownRecords]
///    (total sugars present but category/addition unknown, or no
///    sugar data at all), so the label can honestly read
///    至少Xg，另有N项未知. A record with reported total sugars
///    of exactly 0 is fully known and not counted unknown.
class FreeSugarsLowerBound {
  /// Known free sugars, grams: the true total is at least this.
  final double knownGrams;

  /// Records that may add more free sugars on top of [knownGrams].
  final int unknownRecords;

  /// Records that contributed to [knownGrams].
  final int knownRecords;

  const FreeSugarsLowerBound({
    required this.knownGrams,
    required this.unknownRecords,
    required this.knownRecords,
  });

  String get labelZh =>
      '游离糖至少 ${_fmtRawNum(knownGrams)}g'
      '${unknownRecords > 0 ? '，另有$unknownRecords项未知（实际可能更高）' : ''}';
}

/// Categories whose intrinsic sugars are free sugars by the WHO
/// definition. Deliberately only the explicit ones; soda/candy
/// etc. still flow through the addedSugars ratio estimate and
/// count as unknown here unless addedSugars is reported.
bool _isExplicitFreeSugarCategory(String name) {
  final n = name.toLowerCase();
  return [
    '果汁',
    '橙汁',
    '苹果汁',
    '葡萄汁',
    '西柚汁',
    '柠檬汁',
    'juice',
    'zumo',
    '蜂蜜',
    'honey',
    'miel',
    '糖浆',
    'syrup',
    'jarabe',
    '浓缩果汁',
    'juice concentrate',
  ].any(n.contains);
}

FreeSugarsLowerBound freeSugarsLowerBoundFromIntakes(
  List<IntakeEntity> intakes,
) {
  var known = 0.0;
  var unknownRecords = 0;
  var knownRecords = 0;
  for (final i in intakes) {
    final factor = i.amount / 100.0;
    if (!factor.isFinite || factor <= 0) continue;
    final (contribution, fullyKnown) = freeSugarFloorOfIntake(i);
    if (contribution > 0) {
      known += contribution;
      knownRecords++;
    }
    if (!fullyKnown) unknownRecords++;
  }
  return FreeSugarsLowerBound(
    knownGrams: known,
    unknownRecords: unknownRecords,
    knownRecords: knownRecords,
  );
}

/// P1-08: missing records split into estimate-covered vs truly
/// unknown. The engine's `missingRecords` counts every record
/// that did not report a measured value, which lumps a declared
/// or auto estimate (a labelled number exists) together with a
/// record nothing is known about. The panel must say which:
/// 估算覆盖 N项 is not 真未知 N项， and only the truly unknown
/// remainder can still push the real total higher.
class BudgetMissingSplit {
  /// Records with no measured value but a declared/auto estimate.
  final int estimatedRecords;

  /// Records with neither a measured value nor any estimate
  /// (including a known floor whose remainder is unknown, e.g.
  /// free sugars). Only these are labelled 数据不完整/真未知.
  final int unknownRecords;

  /// Food name + amount labels of the truly unknown records, for
  /// the panel's expandable error-screening list.
  final List<String> unknownDetails;

  const BudgetMissingSplit({
    this.estimatedRecords = 0,
    this.unknownRecords = 0,
    this.unknownDetails = const [],
  });

  int get missingRecords => estimatedRecords + unknownRecords;
}

/// Estimate-inclusive crossing state (P1-08): measured total is
/// still under the line, but adding estimates crosses it. That is
/// 可能超过， never a definite 超上限 (judgement stays measured),
/// and strict-bound equality is 恰达不满足严格上限， not 高于.
enum BudgetEstimateCrossing { none, mayReachStrictLine, mayExceed }

BudgetEstimateCrossing budgetEstimateCrossing({
  required double measuredTotal,
  required double combinedTotal,
  required double upper,
  BudgetComparator comparator = BudgetComparator.lte,
}) {
  if (upper <= 0 || !upper.isFinite || !combinedTotal.isFinite) {
    return BudgetEstimateCrossing.none;
  }
  final strict = comparator == BudgetComparator.lt;
  bool overLine(double v) => strict ? v >= upper : v > upper;
  // Measured already over is a definite excess, not a "may".
  if (overLine(measuredTotal)) return BudgetEstimateCrossing.none;
  final eps = upper.abs() * 1e-9;
  if (combinedTotal > upper + eps) return BudgetEstimateCrossing.mayExceed;
  if (strict && (combinedTotal - upper).abs() <= eps) {
    return BudgetEstimateCrossing.mayReachStrictLine;
  }
  return BudgetEstimateCrossing.none;
}

String budgetEstimateCrossingLabelZh(
  BudgetEstimateCrossing crossing, {
  String? nutrientId,
}) => switch (crossing) {
  BudgetEstimateCrossing.none => '',
  // fix26.42 (row23): pollutant advisory, deep-orange only.
  BudgetEstimateCrossing.mayExceed =>
    '含估算可能超过上限（实测未超，判定按实测）'
        '${nutrientId == 'methylmercury' || nutrientId == 'cadmium' ? '；建议避免继续摄入含该污染物的食物' : ''}',
  BudgetEstimateCrossing.mayReachStrictLine => '含估算恰达上限，不满足严格上限（实测未达，判定按实测）',
};

/// fix26.42 (row23): scope-aware LOD interval width over
/// [intakes] for [nutrientId], mirroring the measured-detail
/// scope/fortified split. The panel previously summed every
/// intake's width into every row, so a food LOD leaked into the
/// supplement+fortified row (and vice versa). Declared-estimate
/// records are excluded (their interval rides the estimate
/// detail, not the measured headline). [day] restricts to one
/// calendar day (weekly highest-day interval).
double lodIntervalWidthFromIntakes(
  List<IntakeEntity> intakes,
  String nutrientId,
  SourceScope scope, {
  DateTime? day,
}) {
  var total = 0.0;
  for (final i in intakes) {
    if (day != null &&
        (i.dateTime.year != day.year ||
            i.dateTime.month != day.month ||
            i.dateTime.day != day.day)) {
      continue;
    }
    final per100 = i.meal.nutriments.extraNutrients100?['lod:$nutrientId'];
    if (per100 == null || per100 <= 0) continue;
    if (i.meal.nutriments.isEstimated(nutrientId)) continue;
    final record = budgetRecordFromIntake(i);
    final totalValue = record.amounts[nutrientId];
    if (totalValue == null || totalValue <= 0) continue;
    var fortifiedPart = 0.0;
    final declaredPart =
        i.meal.nutriments.extraNutrients100?['fortifiedAmount:$nutrientId'];
    if (declaredPart != null && declaredPart.isFinite && declaredPart > 0) {
      final part = declaredPart * i.amount / 100;
      fortifiedPart = part > totalValue ? totalValue : part;
    }
    final mainPart = totalValue - fortifiedPart;
    final inScopeValue =
        ((_scopeIncludes(scope, intakeSourceOf(i)) ||
                (nutrientId == 'folicAcidSynthetic' &&
                    _scopeIncludes(scope, record.source)))
            ? mainPart
            : 0.0) +
        (_scopeIncludes(scope, IntakeSource.fortifiedFood)
            ? fortifiedPart
            : 0.0);
    if (inScopeValue <= 0) continue;
    final fraction = (inScopeValue / totalValue).clamp(0.0, 1.0);
    total += per100 * i.amount / 100 * fraction;
  }
  return total;
}

/// fix26.42 (row23): open-end flag only from intakes that
/// actually contribute width in [scope] (see above).
bool lodUpperOpenFromIntakes(
  List<IntakeEntity> intakes,
  String nutrientId,
  SourceScope scope,
) {
  for (final i in intakes) {
    if (!lodUpperOpen(i.meal.nutriments.extraNutrients100, nutrientId)) {
      continue;
    }
    if (lodIntervalWidthFromIntakes([i], nutrientId, scope) > 0) {
      return true;
    }
  }
  return false;
}

bool _declaredEstimateFor(IntakeEntity i, String nutrientId) {
  final n = i.meal.nutriments;
  if (n.isEstimated(nutrientId)) return true;
  return switch (nutrientId) {
    // Salt/sodium are one quantity; a mark on either twin is a
    // declared sodium estimate.
    'sodium' => n.isEstimated('salt'),
    // fix26.78 (row10): a free-sugars estimate mark is a declared
    // estimate for the free-sugars row.
    'addedSugars' => n.isEstimated('freeSugars'),
    'vitaminD' => n.isEstimated('vitaminD2') || n.isEstimated('vitaminD3'),
    'folateDFE' =>
      n.isEstimated('folicAcidSynthetic') ||
          n.isEstimated('folate5MthfFortified') ||
          n.isEstimated('folate5MthfSupplement'),
    'folicAcidSynthetic' =>
      n.isEstimated('folate5MthfFortified') ||
          n.isEstimated('folate5MthfSupplement'),
    _ => false,
  };
}

/// Split missing records for every id in [nutrientIds] in one
/// pass over [intakes] (library/category/specific lookups are
/// per-record, not per-nutrient), filtered to [scope] exactly
/// like the measured/estimate details.
Map<String, BudgetMissingSplit> budgetMissingSplitsFromIntakes(
  List<IntakeEntity> intakes,
  SourceScope scope,
  Iterable<String> nutrientIds,
) {
  // Nutrients with no estimate layer at all: unreported = unknown.
  const neverEstimated = {
    'methylmercury',
    'cadmium',
    'inorganicArsenic',
    'lead',
    'acrylamide',
    'pah',
    'nitrite',
    'sulfite',
    'vitaminK2',
    'folate',
    'iodine',
    'selenium',
    'caffeine',
    'alcohol',
  };
  final ids = nutrientIds.toSet();
  final estimated = {for (final id in ids) id: 0};
  final unknownDetails = {for (final id in ids) id: <String>[]};
  for (final i in intakes) {
    final record = budgetRecordFromIntake(i);
    final name = '${i.meal.name ?? ''} ${i.meal.brands ?? ''}'.toLowerCase();
    final library = matchFoodLibrary(name);
    final category = _categoryMicroEstimates(name);
    final specific = _specificFoodMicroEstimates(name);
    final n = i.meal.nutriments;
    String label() {
      final unit = i.unit.split('#').first.trim();
      final amount = i.amount == i.amount.roundToDouble()
          ? i.amount.toStringAsFixed(0)
          : '${i.amount}';
      return '${(i.meal.name ?? '未命名食物').trim()} $amount$unit';
    }

    for (final id in ids) {
      if (!_scopeIncludes(scope, intakeSourceOf(i)) &&
          !_syntheticFolateEstimateInScope(scope, i, id) &&
          !(id == 'folicAcidSynthetic' &&
              _scopeIncludes(scope, record.source))) {
        continue;
      }
      // Known floor, unknown remainder (free sugars): truly
      // unknown even when a ratio estimate also exists — the
      // estimate is text-only and never confirms the remainder.
      if (record.unknownNutrientIds.contains(id)) {
        unknownDetails[id]!.add(label());
        continue;
      }
      final declared = _declaredEstimateFor(i, id);
      // Measured (incl. synthesized totals like DFE from synthetic
      // folate, sodium from salt) or reported via a split form:
      // not missing at all.
      if (!declared && (record.amounts.containsKey(id) || _reported(i, id))) {
        continue;
      }
      if (declared) {
        estimated[id] = estimated[id]! + 1;
        continue;
      }
      // Biotin: the 387-food library carries no biotin values at
      // all, so every record would read "missing" — that is a
      // library gap, not incomplete user data. Panel labels it
      // 食物库暂无估算； it is neither estimate-covered nor unknown.
      if (id == 'biotin') continue;
      var covered = false;
      if (!neverEstimated.contains(id)) {
        covered =
            (library?.nutrientsPer100g.containsKey(id) ?? false) ||
            category.containsKey(id) ||
            specific.containsKey(id);
        // Ratio estimates from a reported proxy.
        if (!covered) {
          covered = switch (id) {
            'addedSugars' => n.sugars100 != null,
            'saturatedFat' || 'transFat' => n.fat100 != null,
            'fibre' => n.carbohydrates100 != null,
            'vitaminAPreformed' => n.vitaminA100 != null,
            'cholesterol' => RegExp(
              r'蛋|egg|虾|蟹|肉|鸡|鱼|牛奶|奶酪|黄油|meat|chicken|fish|milk|cheese|butter|shrimp|crab|沙丁|鲭',
            ).hasMatch(name),
            'water' => true,
            _ => false,
          };
        }
      }
      if (covered) {
        estimated[id] = estimated[id]! + 1;
      } else {
        unknownDetails[id]!.add(label());
      }
    }
  }
  return {
    for (final id in ids)
      id: BudgetMissingSplit(
        estimatedRecords: estimated[id]!,
        unknownRecords: unknownDetails[id]!.length,
        unknownDetails: List.unmodifiable(unknownDetails[id]!),
      ),
  };
}

BudgetMissingSplit budgetMissingSplitFromIntakes(
  List<IntakeEntity> intakes,
  String nutrientId,
  SourceScope scope,
) => budgetMissingSplitsFromIntakes(intakes, scope, [nutrientId])[nutrientId]!;

/// Records truly missing [nutrientId] (GY 2026-12-22): not reported
/// on the label AND not covered by any estimate layer (declared,
/// food-library, specific-food, category or ratio estimate). Only
/// these are labelled 数据不完整 in the panel; estimate-covered
/// records no longer count as missing. Returns food name + amount
/// labels so the panel can expand the list for error screening.
/// This is the truly-unknown half of [budgetMissingSplitFromIntakes].
/// fix26.2: unknown-list entry wording — unknown (unreported)
/// is not explicit 0; explicit-0 records never enter this list.
String budgetMissingDetailLabelZh(String detail, String nutrientName) =>
    '· $detail $nutrientName未知（未标注，不按0计；明确0不会列入）';

List<String> budgetMissingDetailsFromIntakes(
  List<IntakeEntity> intakes,
  String nutrientId,
  SourceScope scope,
) => budgetMissingSplitFromIntakes(intakes, nutrientId, scope).unknownDetails;
