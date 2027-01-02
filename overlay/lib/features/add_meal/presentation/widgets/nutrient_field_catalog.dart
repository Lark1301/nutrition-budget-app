import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';

/// The full nutrient entry catalog, aligned with the 1–7 level budget
/// definitions (`NutrientUnits.canonical` in budget_engine.dart) plus the
/// split forms the budget tracks separately (vitamin K1/K2, D2/D3, the
/// niacin forms) and the label fields the app already stored (sugars,
/// mono/polyunsaturated fat, dry residue…).
///
/// Every field is keyed by its budget nutrientId. Fields that already
/// have a dedicated slot on [MealNutrimentsEntity] read/write that slot;
/// everything else reads/writes `extraNutrients100` under the same id
/// (per-100 g/ml, canonical unit below). Nothing is invented: a field
/// left blank stays unknown, never zero.
enum NutrientFieldGroup { macro, mineral, vitamin, other }

/// Folate DFE arithmetic (BUILD-14 double-count guard).
/// Storage keeps `folateDFE` as the FOOD folate part only; the
/// budget adapter synthesises the judged total as
/// food + 1.7 x synthetic folic acid. Labels, however, print
/// the TOTAL ("680 µg DFE (400 µg folic acid)"), and the form's
/// parent field shows that total — so every entry path that
/// receives a total alongside the synthetic part must deduct
/// before storing, or the synthetic part is counted twice
/// (680 stored as food + 1.7x400 again = 1360 judged).
double folateDfeTotal(
  double foodPart,
  double synthetic, {
  double fortified5Mthf = 0,
  double supplement5Mthf = 0,
}) => foodPart + 1.7 * (synthetic + fortified5Mthf + supplement5Mthf);

/// Food part implied by a printed DFE [total] and its synthetic
/// folic-acid part, floored at 0 (a total smaller than
/// 1.7 x synthetic cannot contain it; the excess is label
/// rounding / a different basis, never negative food folate).
double folateFoodPartFromDfeTotal(
  double total,
  double synthetic, {
  double fortified5Mthf = 0,
  double supplement5Mthf = 0,
}) {
  final food = total - 1.7 * (synthetic + fortified5Mthf + supplement5Mthf);
  return food > 0 ? food : 0;
}

extension NutrientFieldGroupLabel on NutrientFieldGroup {
  String get labelZh => switch (this) {
    NutrientFieldGroup.macro => '宏量与能量',
    NutrientFieldGroup.mineral => '矿物质',
    NutrientFieldGroup.vitamin => '维生素',
    NutrientFieldGroup.other => '其他（咖啡因/酒精/污染物等）',
  };
}

class NutrientFieldDef {
  /// Budget nutrientId, e.g. 'vitaminK2'.
  final String id;
  final String labelZh;

  /// Canonical unit the value is entered/stored in.
  final String unit;
  final NutrientFieldGroup group;

  const NutrientFieldDef(this.id, this.labelZh, this.unit, this.group);

  String get fieldLabel => '$labelZh ($unit)';
}

/// fix23: ids entered as detection-limit intervals ("<X") in
/// the current form read; consumed by nutrimentsFromNutrientValues.
final nutrientLodIds = <String>{};

/// fix24: subset of [nutrientLodIds] printed "<X" (open upper
/// endpoint); "≤X" is closed. Stored as extra['lodOpen:<id>']=1.
final nutrientLodOpenIds = <String>{};

const nutrientFieldCatalog = <NutrientFieldDef>[
  // ---- 宏量与能量 ----
  NutrientFieldDef('energy', '能量', 'kcal', NutrientFieldGroup.macro),
  NutrientFieldDef('protein', '蛋白质', 'g', NutrientFieldGroup.macro),
  NutrientFieldDef('fat', '脂肪（总）', 'g', NutrientFieldGroup.macro),
  NutrientFieldDef('saturatedFat', '饱和脂肪', 'g', NutrientFieldGroup.macro),
  NutrientFieldDef(
    'monounsaturatedFat',
    '单不饱和脂肪',
    'g',
    NutrientFieldGroup.macro,
  ),
  NutrientFieldDef(
    'polyunsaturatedFat',
    '多不饱和脂肪',
    'g',
    NutrientFieldGroup.macro,
  ),
  NutrientFieldDef('transFat', '反式脂肪', 'g', NutrientFieldGroup.macro),
  NutrientFieldDef('carbohydrates', '碳水化合物', 'g', NutrientFieldGroup.macro),
  NutrientFieldDef('sugars', '糖（总）', 'g', NutrientFieldGroup.macro),
  NutrientFieldDef('addedSugars', '添加糖', 'g', NutrientFieldGroup.macro),
  // fix26.78 (row10): reported free sugars are their own storage
  // field — free ⊇ added, so storing a printed free-sugars value
  // as addedSugars would mislabel it; the adapter folds both
  // (max, never sum) into the known free-sugars floor.
  NutrientFieldDef('freeSugars', '游离糖（已报）', 'g', NutrientFieldGroup.macro),
  NutrientFieldDef('fibre', '膳食纤维', 'g', NutrientFieldGroup.macro),
  NutrientFieldDef('linoleicAcid', '亚油酸 (LA)', 'g', NutrientFieldGroup.macro),
  NutrientFieldDef(
    'alphaLinolenicAcid',
    'α-亚麻酸 (ALA)',
    'g',
    NutrientFieldGroup.macro,
  ),
  NutrientFieldDef(
    'omega3EpaDha',
    'Omega-3 EPA+DHA',
    'mg',
    NutrientFieldGroup.macro,
  ),
  NutrientFieldDef('cholesterol', '胆固醇', 'mg', NutrientFieldGroup.macro),
  NutrientFieldDef('water', '水', 'mL', NutrientFieldGroup.macro),
  // ---- 矿物质 ----
  // Salt first: packaging labels print sal, sodium is derived.
  NutrientFieldDef('salt', '盐', 'g', NutrientFieldGroup.mineral),
  NutrientFieldDef('sodium', '钠', 'mg', NutrientFieldGroup.mineral),
  NutrientFieldDef('potassium', '钾', 'mg', NutrientFieldGroup.mineral),
  NutrientFieldDef('calcium', '钙', 'mg', NutrientFieldGroup.mineral),
  NutrientFieldDef('magnesium', '镁', 'mg', NutrientFieldGroup.mineral),
  NutrientFieldDef('iron', '铁', 'mg', NutrientFieldGroup.mineral),
  NutrientFieldDef('zinc', '锌', 'mg', NutrientFieldGroup.mineral),
  NutrientFieldDef('phytate', '植酸', 'mg', NutrientFieldGroup.mineral),
  NutrientFieldDef('copper', '铜', 'mg', NutrientFieldGroup.mineral),
  NutrientFieldDef('manganese', '锰', 'mg', NutrientFieldGroup.mineral),
  NutrientFieldDef('molybdenum', '钼', 'µg', NutrientFieldGroup.mineral),
  NutrientFieldDef('phosphorus', '磷', 'mg', NutrientFieldGroup.mineral),
  NutrientFieldDef('iodine', '碘', 'µg', NutrientFieldGroup.mineral),
  NutrientFieldDef('selenium', '硒', 'µg', NutrientFieldGroup.mineral),
  NutrientFieldDef('fluoride', '氟', 'mg', NutrientFieldGroup.mineral),
  NutrientFieldDef('chromium', '铬', 'µg', NutrientFieldGroup.mineral),
  NutrientFieldDef('chloride', '氯化物', 'mg', NutrientFieldGroup.mineral),
  NutrientFieldDef('dryResidue', '干残渣', 'mg', NutrientFieldGroup.mineral),
  NutrientFieldDef('bicarbonate', '碳酸氢盐', 'mg', NutrientFieldGroup.mineral),
  // ---- 维生素 ----
  NutrientFieldDef(
    'vitaminAPreformed',
    '维生素A（预formed/视黄醇）',
    'µg RE',
    NutrientFieldGroup.vitamin,
  ),
  NutrientFieldDef('carotenoids', '类胡萝卜素', 'µg', NutrientFieldGroup.vitamin),
  NutrientFieldDef('betaCarotene', 'β-胡萝卜素', 'µg', NutrientFieldGroup.vitamin),
  NutrientFieldDef(
    'otherProvitaminA',
    '其他维A原（α-胡萝卜素/β-隐黄质）',
    'µg',
    NutrientFieldGroup.vitamin,
  ),
  NutrientFieldDef(
    'folate5MthfSupplement',
    '5-MTHF（补剂）',
    'µg',
    NutrientFieldGroup.vitamin,
  ),
  NutrientFieldDef(
    'folate5MthfFortified',
    '5-MTHF（强化）',
    'µg',
    NutrientFieldGroup.vitamin,
  ),
  NutrientFieldDef('dha', 'DHA', 'mg', NutrientFieldGroup.other),
  NutrientFieldDef('epa', 'EPA', 'mg', NutrientFieldGroup.other),
  NutrientFieldDef(
    'vitaminEFreeAlpha',
    '维E游离α-生育酚',
    'mg',
    NutrientFieldGroup.vitamin,
  ),
  NutrientFieldDef('vitaminC', '维生素C', 'mg', NutrientFieldGroup.vitamin),
  NutrientFieldDef(
    'vitaminD',
    '维生素D（总，未分D2/D3）',
    'µg',
    NutrientFieldGroup.vitamin,
  ),
  NutrientFieldDef('vitaminD2', '维生素D2', 'µg', NutrientFieldGroup.vitamin),
  NutrientFieldDef('vitaminD3', '维生素D3', 'µg', NutrientFieldGroup.vitamin),
  NutrientFieldDef('vitaminE', '维生素E', 'mg', NutrientFieldGroup.vitamin),
  NutrientFieldDef('vitaminK1', '维生素K1（叶绿醌）', 'µg', NutrientFieldGroup.vitamin),
  NutrientFieldDef(
    'vitaminK2',
    '维生素K2（甲基萘醌）',
    'µg',
    NutrientFieldGroup.vitamin,
  ),
  NutrientFieldDef('vitaminB1', '维生素B1（硫胺素）', 'mg', NutrientFieldGroup.vitamin),
  NutrientFieldDef('vitaminB2', '维生素B2（核黄素）', 'mg', NutrientFieldGroup.vitamin),
  NutrientFieldDef('vitaminB6', '维生素B6', 'mg', NutrientFieldGroup.vitamin),
  NutrientFieldDef('vitaminB12', '维生素B12', 'µg', NutrientFieldGroup.vitamin),
  NutrientFieldDef(
    'niacinNE',
    '烟酸当量 (NE)',
    'mg NE',
    NutrientFieldGroup.vitamin,
  ),
  NutrientFieldDef('nicotinamide', '烟酰胺', 'mg', NutrientFieldGroup.vitamin),
  NutrientFieldDef('nicotinicAcid', '烟酸', 'mg', NutrientFieldGroup.vitamin),
  NutrientFieldDef(
    'pantothenicAcid',
    '泛酸（维生素B5）',
    'mg',
    NutrientFieldGroup.vitamin,
  ),
  NutrientFieldDef('biotin', '生物素（维生素B7）', 'µg', NutrientFieldGroup.vitamin),
  NutrientFieldDef(
    'folateDFE',
    '叶酸总量 (DFE，含合成×1.7，子项填合成)',
    'µg DFE',
    NutrientFieldGroup.vitamin,
  ),
  NutrientFieldDef(
    'folicAcidSynthetic',
    '合成叶酸（强化/补剂）',
    'µg',
    NutrientFieldGroup.vitamin,
  ),
  NutrientFieldDef('choline', '胆碱', 'mg', NutrientFieldGroup.vitamin),
  // ---- 其他 ----
  NutrientFieldDef('caffeine', '咖啡因', 'mg', NutrientFieldGroup.other),
  NutrientFieldDef('alcohol', '酒精', 'g', NutrientFieldGroup.other),
  NutrientFieldDef('methylmercury', '甲基汞', 'µg', NutrientFieldGroup.other),
  NutrientFieldDef('cadmium', '镉', 'µg', NutrientFieldGroup.other),
  NutrientFieldDef('inorganicArsenic', '无机砷', 'µg', NutrientFieldGroup.other),
  NutrientFieldDef('lead', '铅', 'µg', NutrientFieldGroup.other),
  NutrientFieldDef('acrylamide', '丙烯酰胺', 'µg', NutrientFieldGroup.other),
  NutrientFieldDef(
    'polycyclicAromaticHydrocarbons',
    '多环芳烃 (PAH)',
    'µg',
    NutrientFieldGroup.other,
  ),
  NutrientFieldDef('nitrite', '亚硝酸盐', 'mg', NutrientFieldGroup.other),
  NutrientFieldDef('sulfite', '亚硫酸盐', 'mg', NutrientFieldGroup.other),
];

/// fix26.25 (row11): nutrients whose label may declare how much of
/// the total came from fortification. Stored as
/// extra['fortifiedAmount:<id>'] (per-100, canonical unit, part of
/// the total — never added on top); the budget adapter splits it
/// into a fortified-source record so supplement+fortified caps
/// count it once and all-source totals never double-count.
const fortifiedAmountNutrientIds = <String>[
  'magnesium',
  'calcium',
  'iron',
  'zinc',
  'copper',
  'manganese',
  'iodine',
  'selenium',
  'phosphorus',
  'vitaminAPreformed',
  'vitaminC',
  'vitaminD',
  'vitaminE',
  'vitaminK1',
  'vitaminB6',
  'vitaminB12',
  'nicotinamide',
  'nicotinicAcid',
];

/// Ids with a dedicated [MealNutrimentsEntity] slot. Everything else in
/// the catalog lives in `extraNutrients100`.
const legacyNutrientFieldIds = <String>{
  'energy',
  'protein',
  'fat',
  'saturatedFat',
  'monounsaturatedFat',
  'polyunsaturatedFat',
  'transFat',
  'carbohydrates',
  'sugars',
  'fibre',
  'cholesterol',
  'sodium',
  'salt',
  'potassium',
  'calcium',
  'magnesium',
  'iron',
  'zinc',
  'phosphorus',
  'chloride',
  'dryResidue',
  'bicarbonate',
  'vitaminAPreformed',
  'vitaminC',
  'vitaminD',
  'vitaminB6',
  'vitaminB12',
  'niacinNE',
};

/// All catalog values held by [n], keyed by nutrientId (null = unknown).
/// Legacy slots win over a stale duplicate in `extraNutrients100`.
Map<String, double?> nutrientValuesFromEntity(MealNutrimentsEntity n) {
  final values = <String, double?>{
    for (final def in nutrientFieldCatalog) def.id: null,
  };
  final extra = n.extraNutrients100;
  if (extra != null) {
    for (final entry in extra.entries) {
      if (values.containsKey(entry.key)) values[entry.key] = entry.value;
    }
  }
  values['energy'] = n.energyKcal100;
  values['protein'] = n.proteins100;
  values['fat'] = n.fat100;
  values['saturatedFat'] = n.saturatedFat100;
  values['monounsaturatedFat'] = n.monounsaturatedFat100;
  values['polyunsaturatedFat'] = n.polyunsaturatedFat100;
  values['transFat'] = n.transFat100;
  values['carbohydrates'] = n.carbohydrates100;
  values['sugars'] = n.sugars100;
  values['fibre'] = n.fiber100;
  values['cholesterol'] = n.cholesterol100;
  values['sodium'] = n.sodium100;
  values['salt'] = n.salt100;
  values['potassium'] = n.potassium100;
  values['calcium'] = n.calcium100;
  values['magnesium'] = n.magnesium100;
  values['iron'] = n.iron100;
  values['zinc'] = n.zinc100;
  values['phosphorus'] = n.phosphorus100;
  values['chloride'] = n.chloride100;
  values['dryResidue'] = n.dryResidue100;
  values['bicarbonate'] = n.bicarbonate100;
  // fix26.29: explicit preformed marker wins over the legacy
  // slot, which may hold bare total RAE (OFF/FDC) — the form
  // must not show/save RAE as preformed.
  values['vitaminAPreformed'] =
      n.extraNutrients100?['vitaminAPreformed'] ?? n.vitaminA100;
  values['vitaminC'] = n.vitaminC100;
  values['vitaminD'] = n.vitaminD100;
  values['vitaminB6'] = n.vitaminB6100;
  values['vitaminB12'] = n.vitaminB12100;
  values['niacinNE'] = n.niacin100;
  return values;
}

/// Build an entity from catalog [values] (per-100, canonical units).
/// Non-legacy ids go to `extraNutrients100`; ids not in the catalog but
/// present in [base]'s extra map are preserved, so a form that does not
/// show some future nutrient never wipes it. When D2/D3 are given but
/// the generic vitamin D total is not, the total is their sum (EFSA
/// counts D2 and D3 equally), keeping legacy displays correct.
MealNutrimentsEntity nutrimentsFromNutrientValues(
  Map<String, double?> values, {
  MealNutrimentsEntity? base,

  /// Declared-estimate nutrientIds. Null preserves [base]'s marks
  /// (partial forms); an explicit set replaces them. Marks whose
  /// value ends up unknown are pruned.
  Set<String>? estimatedIds,

  /// fix23 detection-limit ids: value stored is the interval
  /// upper bound; extra['lod:<id>'] records the interval width
  /// (per-100) so totals can show the range. Null = use the
  /// form-global [nutrientLodIds] populated on read.
  Set<String>? lodIds,
  Set<String>? lodOpenIds,

  /// P1-01 salt/sodium counting basis ('salt' / 'sodium') chosen
  /// for a conflicting printed pair. Null preserves [base]'s
  /// choice; the stored basis is pruned unless both printed
  /// values are present and still conflict, so a corrected or
  /// single-sided label never carries a stale choice.
  String? saltSodiumBasis,
}) {
  double? v(String id) => values[id];
  final extra = <String, double>{...?base?.extraNutrients100};
  for (final def in nutrientFieldCatalog) {
    if (legacyNutrientFieldIds.contains(def.id)) continue;
    final value = values[def.id];
    if (value == null) {
      // A catalog field the caller explicitly holds as unknown clears
      // the extra slot only when the caller supplied the key at all;
      // absent keys keep the base value (partial forms).
      if (values.containsKey(def.id)) extra.remove(def.id);
    } else {
      extra[def.id] = value;
    }
  }
  // Legacy ids must not linger as duplicates in the extra map.
  extra.removeWhere((id, _) => legacyNutrientFieldIds.contains(id));
  // fix26.25: fortified-part declarations supplied in [values]
  // under 'fortifiedAmount:<id>' replace the base declaration;
  // blank/zero clears it, absent keys keep the base (partial
  // forms / paste merges). The part is of the total, stored
  // as declared; the adapter clamps it to the counted total.
  for (final e in values.entries) {
    if (!e.key.startsWith('fortifiedAmount:')) continue;
    final part = e.value;
    if (part == null || !part.isFinite || part <= 0) {
      extra.remove(e.key);
    } else {
      extra[e.key] = part;
    }
  }
  // fix23/24 LOD markers (not catalog ids, survive the prune
  // above). A field the caller holds that is no longer LOD
  // spelling loses its stale markers; absent keys (partial
  // forms) keep the base markers.
  final effectiveLodIds = lodIds ?? nutrientLodIds;
  final effectiveLodOpenIds = lodOpenIds ?? nutrientLodOpenIds;
  for (final def in nutrientFieldCatalog) {
    if (!values.containsKey(def.id)) continue;
    if (!effectiveLodIds.contains(def.id)) {
      extra.remove('lod:${def.id}');
      extra.remove('lodOpen:${def.id}');
    }
  }
  for (final id in effectiveLodIds) {
    final value = values[id];
    if (value != null && value > 0) {
      extra['lod:$id'] = value;
      if (effectiveLodOpenIds.contains(id)) {
        extra['lodOpen:$id'] = 1;
      } else {
        extra.remove('lodOpen:$id');
      }
    }
  }

  // vitaminD storage = unspecified remainder only; D2/D3 live in
  // extra and the adapter sums them once (parent auto-sum in form).
  var vitaminD = v('vitaminD');
  // Salt and sodium are stored exactly as printed/entered
  // (P1-01): the twin is never synthesised into storage, so a
  // salt-only label stays salt-only (sodium unknown as printed,
  // derived only at counting/display time via SaltSodium) and a
  // conflicting pair keeps both original values for the user to
  // verify and choose between.
  final salt = v('salt');
  final sodium = v('sodium');

  return MealNutrimentsEntity(
    energyKcal100: v('energy'),
    carbohydrates100: v('carbohydrates'),
    fat100: v('fat'),
    proteins100: v('protein'),
    sugars100: v('sugars'),
    saturatedFat100: v('saturatedFat'),
    fiber100: v('fibre'),
    monounsaturatedFat100: v('monounsaturatedFat'),
    polyunsaturatedFat100: v('polyunsaturatedFat'),
    transFat100: v('transFat'),
    cholesterol100: v('cholesterol'),
    sodium100: sodium,
    salt100: salt,
    potassium100: v('potassium'),
    magnesium100: v('magnesium'),
    calcium100: v('calcium'),
    iron100: v('iron'),
    zinc100: v('zinc'),
    phosphorus100: v('phosphorus'),
    vitaminA100: v('vitaminAPreformed'),
    vitaminC100: v('vitaminC'),
    vitaminD100: vitaminD,
    vitaminB6100: v('vitaminB6'),
    vitaminB12100: v('vitaminB12'),
    niacin100: v('niacinNE'),
    dryResidue100: v('dryResidue'),
    bicarbonate100: v('bicarbonate'),
    chloride100: v('chloride'),
    extraNutrients100: extra.isEmpty ? null : extra,
    saltSodiumBasis: () {
      final basis = saltSodiumBasis ?? base?.saltSodiumBasis;
      if (basis != SaltSodium.basisSalt && basis != SaltSodium.basisSodium) {
        return null;
      }
      return SaltSodium.hasConflict(sodiumMg: sodium, saltG: salt)
          ? basis
          : null;
    }(),
    estimatedNutrientIds: () {
      final marks = normalizeEstimatedNutrientIds(
        estimatedIds ?? base?.estimatedNutrientIds ?? const <String>[],
      );
      double? finalValue(String id) => switch (id) {
        'salt' => salt,
        'sodium' => sodium,
        'vitaminD' => vitaminD,
        _ => extra[id] ?? values[id],
      };
      final kept = [
        for (final def in nutrientFieldCatalog)
          if (marks.contains(def.id) && finalValue(def.id) != null) def.id,
      ];
      return kept.isEmpty ? null : kept;
    }(),
  );
}

/// JSON/import key aliases -> budget nutrientId, for declaring
/// estimated values (`estimatedNutrients: ["potassiumMg", ...]`).
const estimatedNutrientIdAliases = <String, String>{
  'energyKcal': 'energy',
  'kcal': 'energy',
  'proteins': 'protein',
  'carbs': 'carbohydrates',
  'fiber': 'fibre',
  'sodiumMg': 'sodium',
  'potassiumMg': 'potassium',
  'calciumMg': 'calcium',
  'magnesiumMg': 'magnesium',
  'phosphorusMg': 'phosphorus',
  'ironMg': 'iron',
  'zincMg': 'zinc',
  'cholesterolMg': 'cholesterol',
  'vitaminCMg': 'vitaminC',
  'vitaminDUg': 'vitaminD',
  'vitaminD2Ug': 'vitaminD2',
  'vitaminD3Ug': 'vitaminD3',
  'vitaminK1Ug': 'vitaminK1',
  'vitaminK2Ug': 'vitaminK2',
  'dryResidueMg': 'dryResidue',
  'bicarbonateMg': 'bicarbonate',
  'chlorideMg': 'chloride',
};

/// Normalise declared estimated ids/aliases to catalog nutrientIds.
/// Unknown ids are dropped (never invent a nutrient row).
Set<String> normalizeEstimatedNutrientIds(Iterable<Object?> raw) {
  final catalogIds = {for (final def in nutrientFieldCatalog) def.id};
  final out = <String>{};
  for (final v in raw) {
    if (v is! String) continue;
    var id = estimatedNutrientIdAliases[v.trim()] ?? v.trim();
    if (!catalogIds.contains(id)) {
      // fix26: canonical suffix keys (caffeineMg, vitaminK2Ug...)
      final norm = id.replaceAll('µ', 'u').replaceAll('μ', 'u');
      for (final suf in const ['Mcg', 'Mg', 'Ug', 'Ml', 'G']) {
        if (norm.endsWith(suf)) {
          final base = norm.substring(0, norm.length - suf.length);
          final hit = catalogIds.where(
            (c) => c.toLowerCase() == base.toLowerCase(),
          );
          if (hit.isNotEmpty) id = hit.first;
          break;
        }
      }
    }
    if (catalogIds.contains(id)) out.add(id);
  }
  return out;
}
