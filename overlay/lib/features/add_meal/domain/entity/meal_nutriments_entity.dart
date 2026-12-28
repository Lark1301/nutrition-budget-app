import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';
import 'package:opennutritracker/core/data/dbo/meal_nutriments_dbo.dart';
import 'package:opennutritracker/core/utils/extensions.dart';
import 'package:opennutritracker/features/add_meal/data/dto/fdc/fdc_const.dart';
import 'package:opennutritracker/features/add_meal/data/dto/fdc/fdc_food_nutriment_dto.dart';
import 'package:opennutritracker/features/add_meal/data/dto/off/off_product_nutriments_dto.dart';
import 'package:opennutritracker/features/add_meal/data/dto/sp/sp_food_dto.dart';

class MealNutrimentsEntity extends Equatable {
  final double? energyKcal100;

  final double? carbohydrates100;
  final double? fat100;
  final double? proteins100;
  final double? sugars100;
  final double? saturatedFat100;
  final double? fiber100;
  // #237: Extended lipid profile
  final double? monounsaturatedFat100;
  final double? polyunsaturatedFat100;
  final double? transFat100;
  final double? cholesterol100;
  // #237: Minerals (mg per 100g)
  final double? sodium100;
  final double? salt100; // g per 100g (EU label salt)
  final double? potassium100;
  final double? magnesium100;
  final double? calcium100;
  final double? iron100;
  final double? zinc100;
  final double? phosphorus100;
  // #237: Vitamins
  final double? vitaminA100; // µg RAE
  final double? vitaminC100; // mg
  final double? vitaminD100; // µg
  final double? vitaminB6100; // mg
  final double? vitaminB12100; // µg
  final double? niacin100; // mg (B3)
  // Mineral-water label fields (mg per 100g/ml; labels give mg/L,
  // per-100ml = mg/L / 10). No budget definition yet — stored and
  // accumulated by the adapter, never judged against an invented cap.
  final double? dryResidue100;
  final double? bicarbonate100;
  final double? chloride100;
  // Append-only (2026-12-20 A-block): budget nutrients without a
  // dedicated field, keyed by budget nutrientId (vitaminK2,
  // vitaminD2, vitaminD3, vitaminB2, vitaminK1, vitaminE, ...),
  // value per 100g/ml in the budget canonical unit
  // (NutrientUnits.canonical). Null on rows written by older
  // builds = unknown, never zero.
  final Map<String, double>? extraNutrients100;

  /// Append-only (2026-12-20): budget nutrientIds whose stored
  /// per-100 value is an ESTIMATE (user/AI declared), not a label
  /// measurement. Null/absent on older rows = all measured (the
  /// pre-existing behaviour, never re-judged retroactively).
  /// Estimated values stay out of measured totals and status
  /// judgement; the budget adapter routes them to the estimate
  /// totals with a per-record source detail instead.
  final List<String>? estimatedNutrientIds;

  /// Append-only (P1-01): for a label that printed BOTH salt and
  /// sodium and the two disagree beyond rounding, which printed
  /// value the user chose to count by — 'salt' or 'sodium'
  /// (SaltSodium.basisSalt / basisSodium). Both printed values
  /// stay stored untouched; this only steers the counting
  /// resolution. Null = no choice recorded (single-sided label,
  /// agreeing pair, or a database row nobody was prompted on):
  /// resolution then prefers sodium, as before.
  final String? saltSodiumBasis;

  bool isEstimated(String nutrientId) =>
      estimatedNutrientIds?.contains(nutrientId) ?? false;

  double? get energyPerUnit => _getValuePerUnit(energyKcal100);

  double? get carbohydratesPerUnit => _getValuePerUnit(carbohydrates100);

  double? get fatPerUnit => _getValuePerUnit(fat100);

  double? get proteinsPerUnit => _getValuePerUnit(proteins100);

  /// Returns true when at least one of the extended micronutrient fields
  /// (lipid profile / minerals / vitamins from #237) has a value.
  bool get hasMicronutrientData =>
      monounsaturatedFat100 != null ||
      polyunsaturatedFat100 != null ||
      transFat100 != null ||
      cholesterol100 != null ||
      sodium100 != null ||
      salt100 != null ||
      potassium100 != null ||
      magnesium100 != null ||
      calcium100 != null ||
      iron100 != null ||
      zinc100 != null ||
      phosphorus100 != null ||
      vitaminA100 != null ||
      vitaminC100 != null ||
      vitaminD100 != null ||
      vitaminB6100 != null ||
      vitaminB12100 != null ||
      niacin100 != null ||
      dryResidue100 != null ||
      bicarbonate100 != null ||
      chloride100 != null ||
      (extraNutrients100 != null && extraNutrients100!.isNotEmpty);

  const MealNutrimentsEntity({
    required this.energyKcal100,
    required this.carbohydrates100,
    required this.fat100,
    required this.proteins100,
    required this.sugars100,
    required this.saturatedFat100,
    required this.fiber100,
    this.monounsaturatedFat100,
    this.polyunsaturatedFat100,
    this.transFat100,
    this.cholesterol100,
    this.sodium100,
    this.salt100,
    this.potassium100,
    this.magnesium100,
    this.calcium100,
    this.iron100,
    this.zinc100,
    this.phosphorus100,
    this.vitaminA100,
    this.vitaminC100,
    this.vitaminD100,
    this.vitaminB6100,
    this.vitaminB12100,
    this.niacin100,
    this.dryResidue100,
    this.bicarbonate100,
    this.chloride100,
    this.extraNutrients100,
    this.estimatedNutrientIds,
    this.saltSodiumBasis,
  });

  /// Copy with selected fields replaced. [extraNutrients100] uses a
  /// sentinel so callers can explicitly clear it back to null.
  MealNutrimentsEntity copyWith({
    double? energyKcal100,
    double? carbohydrates100,
    double? fat100,
    double? proteins100,
    double? sugars100,
    double? saturatedFat100,
    double? fiber100,
    Object? extraNutrients100 = _unset,
    Object? estimatedNutrientIds = _unset,
    Object? saltSodiumBasis = _unset,
  }) {
    return MealNutrimentsEntity(
      energyKcal100: energyKcal100 ?? this.energyKcal100,
      carbohydrates100: carbohydrates100 ?? this.carbohydrates100,
      fat100: fat100 ?? this.fat100,
      proteins100: proteins100 ?? this.proteins100,
      sugars100: sugars100 ?? this.sugars100,
      saturatedFat100: saturatedFat100 ?? this.saturatedFat100,
      fiber100: fiber100 ?? this.fiber100,
      monounsaturatedFat100: monounsaturatedFat100,
      polyunsaturatedFat100: polyunsaturatedFat100,
      transFat100: transFat100,
      cholesterol100: cholesterol100,
      sodium100: sodium100,
      salt100: salt100,
      potassium100: potassium100,
      magnesium100: magnesium100,
      calcium100: calcium100,
      iron100: iron100,
      zinc100: zinc100,
      phosphorus100: phosphorus100,
      vitaminA100: vitaminA100,
      vitaminC100: vitaminC100,
      vitaminD100: vitaminD100,
      vitaminB6100: vitaminB6100,
      vitaminB12100: vitaminB12100,
      niacin100: niacin100,
      dryResidue100: dryResidue100,
      bicarbonate100: bicarbonate100,
      chloride100: chloride100,
      // fix26.1: normalize at the boundary — callers building
      // {...extra, 'drainedBasis': 1} produce Map<String,num>,
      // whose cast to Map<String,double> red-screened paste.
      extraNutrients100: identical(extraNutrients100, _unset)
          ? this.extraNutrients100
          : extraNutrients100 == null
          ? null
          : {
              for (final e in (extraNutrients100 as Map).entries)
                if (e.key is String && e.value is num && e.value.isFinite)
                  e.key as String: (e.value as num).toDouble(),
            },
      estimatedNutrientIds: identical(estimatedNutrientIds, _unset)
          ? this.estimatedNutrientIds
          : estimatedNutrientIds as List<String>?,
      saltSodiumBasis: identical(saltSodiumBasis, _unset)
          ? this.saltSodiumBasis
          : saltSodiumBasis as String?,
    );
  }

  static const Object _unset = Object();

  /// JSON round-trip for the append-only extra map plus the fields
  /// other layers already serialise via the DBO. Unknown/absent
  /// keys stay absent (null), never zero.
  Map<String, dynamic> extraNutrientsToJson() => {
    if (extraNutrients100 != null) 'extraNutrients100': extraNutrients100,
    if (estimatedNutrientIds != null)
      'estimatedNutrientIds': estimatedNutrientIds,
    if (saltSodiumBasis != null) 'saltSodiumBasis': saltSodiumBasis,
  };

  static String? saltSodiumBasisFromJson(Map<String, dynamic> json) {
    final raw = json['saltSodiumBasis'];
    return (raw == 'salt' || raw == 'sodium') ? raw as String : null;
  }

  static List<String>? estimatedNutrientIdsFromJson(Map<String, dynamic> json) {
    final raw = json['estimatedNutrientIds'];
    if (raw is! List) return null;
    final out = <String>[
      for (final v in raw)
        if (v is String && v.isNotEmpty) v,
    ];
    return out.isEmpty ? null : out;
  }

  static Map<String, double>? extraNutrientsFromJson(
    Map<String, dynamic> json,
  ) {
    final raw = json['extraNutrients100'];
    if (raw is! Map) return null;
    final out = <String, double>{};
    raw.forEach((k, v) {
      if (k is String && v is num && v.isFinite) out[k] = v.toDouble();
    });
    return out.isEmpty ? null : out;
  }

  factory MealNutrimentsEntity.empty() => const MealNutrimentsEntity(
    energyKcal100: null,
    carbohydrates100: null,
    fat100: null,
    proteins100: null,
    sugars100: null,
    saturatedFat100: null,
    fiber100: null,
  );

  /// Stored values that are NaN or infinite read back as null ("unknown").
  /// A custom meal saved with a base quantity of 0 was stored that way
  /// (#1254); read through unchanged, one such row turned every total it
  /// fed into NaN and threw in the widgets that round those totals.
  factory MealNutrimentsEntity.fromMealNutrimentsDBO(
    MealNutrimentsDBO nutriments,
  ) {
    double? finite(double? value) =>
        value != null && value.isFinite ? value : null;
    return MealNutrimentsEntity(
      energyKcal100: finite(nutriments.energyKcal100),
      carbohydrates100: finite(nutriments.carbohydrates100),
      fat100: finite(nutriments.fat100),
      proteins100: finite(nutriments.proteins100),
      sugars100: finite(nutriments.sugars100),
      saturatedFat100: finite(nutriments.saturatedFat100),
      fiber100: finite(nutriments.fiber100),
      monounsaturatedFat100: finite(nutriments.monounsaturatedFat100),
      polyunsaturatedFat100: finite(nutriments.polyunsaturatedFat100),
      transFat100: finite(nutriments.transFat100),
      cholesterol100: finite(nutriments.cholesterol100),
      sodium100: finite(nutriments.sodium100),
      salt100: finite(nutriments.salt100),
      potassium100: finite(nutriments.potassium100),
      magnesium100: finite(nutriments.magnesium100),
      calcium100: finite(nutriments.calcium100),
      iron100: finite(nutriments.iron100),
      zinc100: finite(nutriments.zinc100),
      phosphorus100: finite(nutriments.phosphorus100),
      vitaminA100: finite(nutriments.vitaminA100),
      vitaminC100: finite(nutriments.vitaminC100),
      vitaminD100: finite(nutriments.vitaminD100),
      vitaminB6100: finite(nutriments.vitaminB6100),
      vitaminB12100: finite(nutriments.vitaminB12100),
      niacin100: finite(nutriments.niacin100),
      dryResidue100: finite(nutriments.dryResidue100),
      bicarbonate100: finite(nutriments.bicarbonate100),
      chloride100: finite(nutriments.chloride100),
      extraNutrients100: nutriments.extraNutrients100 == null
          ? null
          : {
              for (final e in nutriments.extraNutrients100!.entries)
                if (e.value.isFinite) e.key: e.value,
            },
      estimatedNutrientIds:
          (nutriments.estimatedNutrientIds == null ||
              nutriments.estimatedNutrientIds!.isEmpty)
          ? null
          : List<String>.of(nutriments.estimatedNutrientIds!),
      saltSodiumBasis:
          (nutriments.saltSodiumBasis == 'salt' ||
              nutriments.saltSodiumBasis == 'sodium')
          ? nutriments.saltSodiumBasis
          : null,
    );
  }

  factory MealNutrimentsEntity.fromOffNutriments(
    OFFProductNutrimentsDTO? offNutriments,
  ) {
    if (offNutriments == null) return MealNutrimentsEntity.empty();

    // 1. OFF product nutriments can either be String, int, double or null
    // 2. Extension function asDoubleOrNull does not work on a dynamic data
    // type, so cast to it Object?
    return MealNutrimentsEntity(
      energyKcal100: (offNutriments.energy_kcal_100g as Object?)
          .asDoubleOrNull(),
      carbohydrates100: (offNutriments.carbohydrates_100g as Object?)
          .asDoubleOrNull(),
      fat100: (offNutriments.fat_100g as Object?).asDoubleOrNull(),
      proteins100: (offNutriments.proteins_100g as Object?).asDoubleOrNull(),
      sugars100: (offNutriments.sugars_100g as Object?).asDoubleOrNull(),
      saturatedFat100: (offNutriments.saturated_fat_100g as Object?)
          .asDoubleOrNull(),
      fiber100: (offNutriments.fiber_100g as Object?).asDoubleOrNull(),
      // #237: Extended lipid profile. These three are grams either way, so
      // they pass through like the macros above.
      monounsaturatedFat100: (offNutriments.monounsaturated_fat_100g as Object?)
          .asDoubleOrNull(),
      polyunsaturatedFat100: (offNutriments.polyunsaturated_fat_100g as Object?)
          .asDoubleOrNull(),
      transFat100: (offNutriments.trans_fat_100g as Object?).asDoubleOrNull(),
      cholesterol100: _gToMg(
        (offNutriments.cholesterol_100g as Object?).asDoubleOrNull(),
      ),
      // #237: Minerals
      sodium100: _gToMg(
        (offNutriments.sodium_100g as Object?).asDoubleOrNull(),
      ),
      // Salt stays in grams (label unit); sodium derivation
      // (salt / 2.5) happens in the budget adapter via SaltSodium.
      salt100: (offNutriments.salt_100g as Object?).asDoubleOrNull(),
      potassium100: _gToMg(
        (offNutriments.potassium_100g as Object?).asDoubleOrNull(),
      ),
      magnesium100: _gToMg(
        (offNutriments.magnesium_100g as Object?).asDoubleOrNull(),
      ),
      calcium100: _gToMg(
        (offNutriments.calcium_100g as Object?).asDoubleOrNull(),
      ),
      iron100: _gToMg((offNutriments.iron_100g as Object?).asDoubleOrNull()),
      zinc100: _gToMg((offNutriments.zinc_100g as Object?).asDoubleOrNull()),
      phosphorus100: _gToMg(
        (offNutriments.phosphorus_100g as Object?).asDoubleOrNull(),
      ),
      // #237: Vitamins
      vitaminA100: _gToUg(
        (offNutriments.vitamin_a_100g as Object?).asDoubleOrNull(),
      ),
      vitaminC100: _gToMg(
        (offNutriments.vitamin_c_100g as Object?).asDoubleOrNull(),
      ),
      vitaminD100: _gToUg(
        (offNutriments.vitamin_d_100g as Object?).asDoubleOrNull(),
      ),
      vitaminB6100: _gToMg(
        (offNutriments.vitamin_b6_100g as Object?).asDoubleOrNull(),
      ),
      vitaminB12100: _gToUg(
        (offNutriments.vitamin_b12_100g as Object?).asDoubleOrNull(),
      ),
      niacin100: _gToMg(
        (offNutriments.niacin_100g as Object?).asDoubleOrNull(),
      ),
      // Alcohol (BUILD-13): OFF alcohol_100g is % vol; canonical
      // slot is g/100ml = %vol x 0.789 (ethanol density). Absent
      // stays absent (unknown), never zero.
      extraNutrients100: () {
        final pctVol = (offNutriments.alcohol_100g as Object?).asDoubleOrNull();
        if (pctVol == null || !pctVol.isFinite || pctVol <= 0) {
          return null;
        }
        return {'alcohol': pctVol * 0.789};
      }(),
    );
  }

  /// Open Food Facts normalises every `<nutrient>_100g` field to grams, while
  /// this entity carries each micronutrient in the unit the app displays it
  /// in: milligrams for the minerals, micrograms for vitamins A, D and B12.
  /// The field comments above are the reference for which is which.
  ///
  /// Without these two conversions a product's 2.1 mg of iron was stored as
  /// 0.0021 and its 5 µg of vitamin D as 0.000005, which is why vitamin D
  /// read `0.00µg` everywhere and why an OFF food contributed essentially
  /// nothing to the daily micronutrient panel (#716).
  ///
  /// The other two sources need no conversion: the Supabase view already
  /// pivots into the app's units, and FDC publishes these nutrients in mg and
  /// µg natively.
  static double? _gToMg(double? grams) => grams == null ? null : grams * 1000;

  static double? _gToUg(double? grams) =>
      grams == null ? null : grams * 1000000;

  /// Nutrients from the Supabase `food_summary` view. The view already
  /// pivots the canonical per-100g nutrient rows into flat columns in the
  /// app's units, so this is a straight field-for-field copy.
  factory MealNutrimentsEntity.fromSpFoodSummary(SpFoodDTO food) {
    return MealNutrimentsEntity(
      energyKcal100: food.energyKcal100,
      carbohydrates100: food.carbohydrates100,
      fat100: food.fat100,
      proteins100: food.proteins100,
      sugars100: food.sugars100,
      saturatedFat100: food.saturatedFat100,
      fiber100: food.fiber100,
      monounsaturatedFat100: food.monounsaturatedFat100,
      polyunsaturatedFat100: food.polyunsaturatedFat100,
      transFat100: food.transFat100,
      cholesterol100: food.cholesterol100,
      sodium100: food.sodium100,
      potassium100: food.potassium100,
      magnesium100: food.magnesium100,
      calcium100: food.calcium100,
      iron100: food.iron100,
      zinc100: food.zinc100,
      phosphorus100: food.phosphorus100,
      vitaminA100: food.vitaminA100,
      vitaminC100: food.vitaminC100,
      vitaminD100: food.vitaminD100,
      vitaminB6100: food.vitaminB6100,
      vitaminB12100: food.vitaminB12100,
      niacin100: food.niacin100,
    );
  }

  factory MealNutrimentsEntity.fromFDCNutriments(
    List<FDCFoodNutrimentDTO> fdcNutriment,
  ) {
    double? fdcAmount(int nutrientId) => fdcNutriment
        .firstWhereOrNull((nutriment) => nutriment.nutrientId == nutrientId)
        ?.amount;

    // FDC Food nutriments can have different values for Energy [Energy,
    // Energy (Atwater General Factors), Energy (Atwater Specific Factors)].
    // Prefer the most-precise Atwater value; fall back to raw total last.
    final energyTotal =
        fdcAmount(FDCConst.fdcKcalAtwaterSpecificId) ??
        fdcAmount(FDCConst.fdcKcalAtwaterGeneralId) ??
        fdcAmount(FDCConst.fdcTotalKcalId);

    return MealNutrimentsEntity(
      energyKcal100: energyTotal,
      carbohydrates100: fdcAmount(FDCConst.fdcTotalCarbsId),
      fat100: fdcAmount(FDCConst.fdcTotalFatId),
      proteins100: fdcAmount(FDCConst.fdcTotalProteinsId),
      sugars100: fdcAmount(FDCConst.fdcTotalSugarId),
      saturatedFat100: fdcAmount(FDCConst.fdcTotalSaturatedFatId),
      fiber100: fdcAmount(FDCConst.fdcTotalDietaryFiberId),
      // #237: Extended lipid profile
      monounsaturatedFat100: fdcAmount(FDCConst.fdcMonounsaturatedFatId),
      polyunsaturatedFat100: fdcAmount(FDCConst.fdcPolyunsaturatedFatId),
      transFat100: fdcAmount(FDCConst.fdcTransFatId),
      cholesterol100: fdcAmount(FDCConst.fdcCholesterolId),
      // #237: Minerals
      sodium100: fdcAmount(FDCConst.fdcSodiumId),
      potassium100: fdcAmount(FDCConst.fdcPotassiumId),
      magnesium100: fdcAmount(FDCConst.fdcMagnesiumId),
      calcium100: fdcAmount(FDCConst.fdcCalciumId),
      iron100: fdcAmount(FDCConst.fdcIronId),
      zinc100: fdcAmount(FDCConst.fdcZincId),
      phosphorus100: fdcAmount(FDCConst.fdcPhosphorusId),
      // #237: Vitamins
      vitaminA100: fdcAmount(FDCConst.fdcVitaminAId),
      vitaminC100: fdcAmount(FDCConst.fdcVitaminCId),
      vitaminD100: fdcAmount(FDCConst.fdcVitaminDId),
      vitaminB6100: fdcAmount(FDCConst.fdcVitaminB6Id),
      vitaminB12100: fdcAmount(FDCConst.fdcVitaminB12Id),
      niacin100: fdcAmount(FDCConst.fdcNiacinId),
      // Alcohol (BUILD-13): FDC publishes ethyl alcohol in g/100g,
      // the canonical slot directly.
      extraNutrients100: () {
        final alcohol = fdcAmount(FDCConst.fdcAlcoholId);
        if (alcohol == null || !alcohol.isFinite || alcohol <= 0) {
          return null;
        }
        return {'alcohol': alcohol};
      }(),
    );
  }

  static double? _getValuePerUnit(double? valuePer100) {
    if (valuePer100 != null) {
      return valuePer100 / 100;
    } else {
      return null;
    }
  }

  @override
  List<Object?> get props => [
    energyKcal100,
    carbohydrates100,
    fat100,
    proteins100,
  ];
}

/// Outcome of running the three physical-plausibility checks against a
/// [MealNutrimentsEntity] parsed from a remote source (FDC via Supabase, OFF,
/// or the direct FDC API). When [isConsistent] is false, [failureReason]
/// names the first rule that tripped — that is the value to attach to a
/// Sentry breadcrumb so we can spot systematic upstream problems.
///
/// The rules come from issue #222 and are deliberately conservative: they
/// only fire on data that is physically impossible on a 100g basis, so a
/// borderline-noisy-but-plausible item is left alone.
class NutrimentsValidationResult {
  final bool isConsistent;
  final String? failureReason;

  const NutrimentsValidationResult.ok()
    : isConsistent = true,
      failureReason = null;

  const NutrimentsValidationResult.failed(this.failureReason)
    : isConsistent = false;
}

/// Tolerance applied to weight-summation and subset-of comparisons. Source
/// data is typically rounded to 0.1g or 1g, and the per-nutrient values do
/// not always sum exactly; a small slack keeps us from dropping items that
/// are merely noisy rather than corrupt.
const double _nutrimentsValidationToleranceG = 1.0;

/// Returns true when [nutriments] passes the three physical-plausibility
/// rules from issue #222:
///
///   1. `sugars100 <= carbohydrates100` (sugars are a subset of carbs)
///   2. `saturatedFat100 <= fat100` (sat fat is a subset of total fat)
///   3. `carbohydrates100 + fat100 + proteins100 <= 100g` (per-100g basis)
///
/// A null on either side of a comparison skips the rule (we cannot prove a
/// violation without both values). A small tolerance absorbs rounding from
/// the source.
///
/// Convenience wrapper around [validateNutriments] for callers that only
/// need the pass/fail bit.
bool isNutrimentsConsistent(MealNutrimentsEntity nutriments) =>
    validateNutriments(nutriments).isConsistent;

/// Full validation result. Use this when you need the failing rule name —
/// for example, to log a Sentry breadcrumb at the call site that dropped the
/// item from search results.
NutrimentsValidationResult validateNutriments(MealNutrimentsEntity nutriments) {
  final sugars = nutriments.sugars100;
  final carbs = nutriments.carbohydrates100;
  if (sugars != null &&
      carbs != null &&
      sugars > carbs + _nutrimentsValidationToleranceG) {
    return const NutrimentsValidationResult.failed('sugars_exceed_carbs');
  }

  final satFat = nutriments.saturatedFat100;
  final fat = nutriments.fat100;
  if (satFat != null &&
      fat != null &&
      satFat > fat + _nutrimentsValidationToleranceG) {
    return const NutrimentsValidationResult.failed(
      'saturated_fat_exceeds_total_fat',
    );
  }

  // Per-100g basis: the weight-bearing macros (carbs + fat + protein) cannot
  // sum to more than 100g. Fibre is intentionally excluded because it is
  // typically already inside the carbohydrate total in both FDC and OFF
  // accounting, so adding it would double-count. Micronutrients are in
  // mg/µg so they do not enter the sum.
  final protein = nutriments.proteins100;
  final macroSum = (carbs ?? 0) + (fat ?? 0) + (protein ?? 0);
  if (macroSum > 100 + _nutrimentsValidationToleranceG) {
    return const NutrimentsValidationResult.failed('macros_exceed_100g');
  }

  return const NutrimentsValidationResult.ok();
}

/// Maximum relative gap between declared and Atwater-computed energy before a
/// product is treated as data-incoherent for ranking. Deliberately generous:
/// across a sample of ~700 Open Food Facts products the legitimate noise floor
/// (energy/macro rounding, food-specific Atwater factors, the EU/US fibre-in-
/// carbs convention) reaches ~10-15%, while genuine data errors are gross
/// (77% to >20000%). 25% sits in the empty gap between the two, so it demotes
/// real errors without penalising correctly-entered data.
const double atwaterEnergyTolerance = 0.25;

/// Relative difference between the declared energy and the energy implied by
/// the macros via the general Atwater factors (carbs 4, protein 4, fat 9
/// kcal/g). Fibre is not added separately for the same reason the macro-sum
/// check omits it — it is already inside the carbohydrate total here.
///
/// Returns null when there is nothing to judge (no declared kcal, or none of
/// the three macros present); callers should treat null as "no opinion" rather
/// than as inconsistent, so products with sparse data are ranked on the other
/// signals instead of being penalised.
double? atwaterEnergyRelativeError(MealNutrimentsEntity nutriments) {
  final energy = nutriments.energyKcal100;
  if (energy == null || energy <= 0) return null;
  final carbs = nutriments.carbohydrates100;
  final fat = nutriments.fat100;
  final protein = nutriments.proteins100;
  if (carbs == null && fat == null && protein == null) return null;

  // BUILD-13: alcohol (7 kcal/g) and fibre (2 kcal/g, netted out
  // of carbs) count too — wine/beer and high-fibre foods used to
  // read as energy-incoherent and get demoted/flagged.
  final fibre = nutriments.fiber100 ?? 0;
  final alcohol = nutriments.extraNutrients100?['alcohol'] ?? 0;
  final netCarbs = (carbs ?? 0) - fibre;
  final computed =
      4 * (netCarbs > 0 ? netCarbs : 0) +
      2 * fibre +
      4 * (protein ?? 0) +
      9 * (fat ?? 0) +
      7 * alcohol;
  return (energy - computed).abs() / energy;
}

/// True when a product's declared energy is coherent with its macros (within
/// [atwaterEnergyTolerance]) or cannot be judged. False only for products that
/// are computable AND diverge beyond the tolerance — the gross-error outliers.
bool isAtwaterConsistent(MealNutrimentsEntity nutriments) {
  final error = atwaterEnergyRelativeError(nutriments);
  return error == null || error <= atwaterEnergyTolerance;
}
