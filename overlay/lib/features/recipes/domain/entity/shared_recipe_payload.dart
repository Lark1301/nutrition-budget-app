import 'dart:convert';

import 'package:opennutritracker/core/utils/share_payload_codec.dart';

import 'package:opennutritracker/core/domain/entity/recipe_entity.dart';
import 'package:opennutritracker/core/domain/entity/recipe_ingredient_entity.dart';
import 'package:opennutritracker/core/utils/id_generator.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';

class SharedRecipeParseException implements Exception {
  final String message;
  SharedRecipeParseException(this.message);

  @override
  String toString() => 'SharedRecipeParseException: $message';
}

/// Compact a number for the wire without losing small quantities:
/// whole numbers become ints, everything else is rounded to 6 decimal
/// places (enough for µg-scale values such as 0.004 or 12.345678),
/// and a non-zero value too small for 6 places is kept as-is rather
/// than rounded to 0. The previous 1-decimal rounding turned e.g.
/// vitamin B12 0.89 µg into 0.9 and trans fat 0.04 g into 0.
num? sharedCompactNumber(double? v) {
  if (v == null || !v.isFinite) return null;
  if (v == v.truncateToDouble()) return v.toInt();
  final rounded = double.parse(v.toStringAsFixed(6));
  return rounded == 0 ? v : rounded;
}

double? _toDouble(dynamic v) => (v as num?)?.toDouble();

/// Extended (non-macro) nutrient fields carried by share payloads, in
/// wire order. Append-only: new fields go at the end so payloads
/// written by older builds (shorter lists) still parse, with the
/// missing tail reading as null ("unknown", never zero).
List<double?> _extendedValues(MealNutrimentsEntity n) => [
  n.monounsaturatedFat100,
  n.polyunsaturatedFat100,
  n.transFat100,
  n.cholesterol100,
  n.sodium100,
  n.salt100,
  n.potassium100,
  n.magnesium100,
  n.calcium100,
  n.iron100,
  n.zinc100,
  n.phosphorus100,
  n.vitaminA100,
  n.vitaminC100,
  n.vitaminD100,
  n.vitaminB6100,
  n.vitaminB12100,
  n.niacin100,
  n.dryResidue100,
  n.bicarbonate100,
  n.chloride100,
];

/// Wire form of everything beyond the 7 macro fields:
///   [ [extended fields in _extendedValues order],
///     extraNutrients100 map or null,
///     estimatedNutrientIds list or null ]
/// Null when the meal carries none of it, so macro-only shares stay
/// exactly as small as before. Older readers ignore this trailing
/// element and degrade to macro-only instead of rejecting the code.
List<dynamic>? sharedNutrimentsExtensionArray(MealNutrimentsEntity n) {
  final extended = _extendedValues(n);
  final extra = n.extraNutrients100;
  final estimated = n.estimatedNutrientIds;
  final hasExtra = extra != null && extra.isNotEmpty;
  final hasEstimated = estimated != null && estimated.isNotEmpty;
  if (!hasExtra && !hasEstimated && extended.every((v) => v == null)) {
    return null;
  }
  return [
    extended.map(sharedCompactNumber).toList(),
    hasExtra
        ? {
            for (final e in extra.entries)
              if (e.value.isFinite) e.key: sharedCompactNumber(e.value),
          }
        : null,
    hasEstimated ? List<String>.of(estimated) : null,
  ];
}

/// Rebuild a [MealNutrimentsEntity] from the 7 macro values (wire
/// order: kcal, carbs, fat, protein, sugars, saturated fat, fibre)
/// plus an optional [sharedNutrimentsExtensionArray] element.
/// Malformed extension content is ignored field by field rather than
/// failing the whole import.
MealNutrimentsEntity sharedNutrimentsFromArrays(
  List<dynamic> macros,
  Object? extension,
) {
  double? macroAt(int i) => macros.length > i ? _toDouble(macros[i]) : null;
  var extended = const <dynamic>[];
  Map<String, double>? extra;
  List<String>? estimated;
  if (extension is List && extension.isNotEmpty) {
    if (extension[0] is List) extended = extension[0] as List<dynamic>;
    if (extension.length > 1 && extension[1] is Map) {
      final parsed = <String, double>{};
      (extension[1] as Map).forEach((k, v) {
        if (k is String && v is num && v.isFinite) {
          parsed[k] = v.toDouble();
        }
      });
      if (parsed.isNotEmpty) extra = parsed;
    }
    if (extension.length > 2 && extension[2] is List) {
      final parsed = <String>[
        for (final v in extension[2] as List<dynamic>)
          if (v is String && v.isNotEmpty) v,
      ];
      if (parsed.isNotEmpty) estimated = parsed;
    }
  }
  double? extAt(int i) => extended.length > i ? _toDouble(extended[i]) : null;
  return MealNutrimentsEntity(
    energyKcal100: macroAt(0),
    carbohydrates100: macroAt(1),
    fat100: macroAt(2),
    proteins100: macroAt(3),
    sugars100: macroAt(4),
    saturatedFat100: macroAt(5),
    fiber100: macroAt(6),
    monounsaturatedFat100: extAt(0),
    polyunsaturatedFat100: extAt(1),
    transFat100: extAt(2),
    cholesterol100: extAt(3),
    sodium100: extAt(4),
    salt100: extAt(5),
    potassium100: extAt(6),
    magnesium100: extAt(7),
    calcium100: extAt(8),
    iron100: extAt(9),
    zinc100: extAt(10),
    phosphorus100: extAt(11),
    vitaminA100: extAt(12),
    vitaminC100: extAt(13),
    vitaminD100: extAt(14),
    vitaminB6100: extAt(15),
    vitaminB12100: extAt(16),
    niacin100: extAt(17),
    dryResidue100: extAt(18),
    bicarbonate100: extAt(19),
    chloride100: extAt(20),
    extraNutrients100: extra,
    estimatedNutrientIds: estimated,
  );
}

/// The 7 macro values in wire order, compacted.
List<dynamic> sharedMacroArray(MealNutrimentsEntity n) => [
  sharedCompactNumber(n.energyKcal100),
  sharedCompactNumber(n.carbohydrates100),
  sharedCompactNumber(n.fat100),
  sharedCompactNumber(n.proteins100),
  sharedCompactNumber(n.sugars100),
  sharedCompactNumber(n.saturatedFat100),
  sharedCompactNumber(n.fiber100),
];

/// [primary] wins field by field; [fallback] only fills gaps. Used
/// when a shared OFF snapshot (what the sender actually logged,
/// including local corrections and estimate marks) is merged over
/// the freshly fetched product record.
MealNutrimentsEntity mergeSharedNutriments(
  MealNutrimentsEntity primary,
  MealNutrimentsEntity fallback,
) {
  final extra = <String, double>{
    ...?fallback.extraNutrients100,
    ...?primary.extraNutrients100,
  };
  return MealNutrimentsEntity(
    energyKcal100: primary.energyKcal100 ?? fallback.energyKcal100,
    carbohydrates100: primary.carbohydrates100 ?? fallback.carbohydrates100,
    fat100: primary.fat100 ?? fallback.fat100,
    proteins100: primary.proteins100 ?? fallback.proteins100,
    sugars100: primary.sugars100 ?? fallback.sugars100,
    saturatedFat100: primary.saturatedFat100 ?? fallback.saturatedFat100,
    fiber100: primary.fiber100 ?? fallback.fiber100,
    monounsaturatedFat100:
        primary.monounsaturatedFat100 ?? fallback.monounsaturatedFat100,
    polyunsaturatedFat100:
        primary.polyunsaturatedFat100 ?? fallback.polyunsaturatedFat100,
    transFat100: primary.transFat100 ?? fallback.transFat100,
    cholesterol100: primary.cholesterol100 ?? fallback.cholesterol100,
    sodium100: primary.sodium100 ?? fallback.sodium100,
    salt100: primary.salt100 ?? fallback.salt100,
    potassium100: primary.potassium100 ?? fallback.potassium100,
    magnesium100: primary.magnesium100 ?? fallback.magnesium100,
    calcium100: primary.calcium100 ?? fallback.calcium100,
    iron100: primary.iron100 ?? fallback.iron100,
    zinc100: primary.zinc100 ?? fallback.zinc100,
    phosphorus100: primary.phosphorus100 ?? fallback.phosphorus100,
    vitaminA100: primary.vitaminA100 ?? fallback.vitaminA100,
    vitaminC100: primary.vitaminC100 ?? fallback.vitaminC100,
    vitaminD100: primary.vitaminD100 ?? fallback.vitaminD100,
    vitaminB6100: primary.vitaminB6100 ?? fallback.vitaminB6100,
    vitaminB12100: primary.vitaminB12100 ?? fallback.vitaminB12100,
    niacin100: primary.niacin100 ?? fallback.niacin100,
    dryResidue100: primary.dryResidue100 ?? fallback.dryResidue100,
    bicarbonate100: primary.bicarbonate100 ?? fallback.bicarbonate100,
    chloride100: primary.chloride100 ?? fallback.chloride100,
    extraNutrients100: extra.isEmpty ? null : extra,
    estimatedNutrientIds:
        primary.estimatedNutrientIds ?? fallback.estimatedNutrientIds,
  );
}

/// Compact array form of one recipe ingredient. Field order:
///   [name, brands, amount, unit, convertedG,
///    kcal/100, carbs/100, fat/100, protein/100,
///    sugars/100, satFat/100, fiber/100, thumbUrl,
///    nutriments extension (see [sharedNutrimentsExtensionArray])]
///
/// The extension element was appended without a version bump:
/// readers take elements by index and ignore any past the ones they
/// know, so older builds still read these payloads (macro-only) and
/// payloads from before it simply end at thumbUrl.
class SharedRecipeIngredient {
  final String? name;
  final String? brands;
  final double amount;
  final String unit;
  final double convertedAmountG;
  final MealNutrimentsEntity nutriments;
  final String? thumbnailImageUrl;

  const SharedRecipeIngredient({
    required this.name,
    required this.brands,
    required this.amount,
    required this.unit,
    required this.convertedAmountG,
    required this.nutriments,
    required this.thumbnailImageUrl,
  });

  double? get energyKcal100 => nutriments.energyKcal100;
  double? get carbohydrates100 => nutriments.carbohydrates100;
  double? get fat100 => nutriments.fat100;
  double? get proteins100 => nutriments.proteins100;
  double? get sugars100 => nutriments.sugars100;
  double? get saturatedFat100 => nutriments.saturatedFat100;
  double? get fiber100 => nutriments.fiber100;

  factory SharedRecipeIngredient.fromIngredient(RecipeIngredientEntity i) {
    return SharedRecipeIngredient(
      name: i.snapshotMeal.name,
      brands: i.snapshotMeal.brands,
      amount: i.amount,
      unit: i.unit,
      convertedAmountG: i.convertedAmountG,
      nutriments: i.snapshotMeal.nutriments,
      thumbnailImageUrl: i.snapshotMeal.thumbnailImageUrl,
    );
  }

  factory SharedRecipeIngredient.fromArray(List<dynamic> a) {
    String? atStr(int i) => a.length > i ? a[i] as String? : null;
    return SharedRecipeIngredient(
      name: a[0] as String?,
      brands: a[1] as String?,
      amount: (a[2] as num?)?.toDouble() ?? 0.0,
      unit: (a[3] as String?) ?? 'g',
      convertedAmountG: (a[4] as num?)?.toDouble() ?? 0.0,
      nutriments: sharedNutrimentsFromArrays(
        a.length > 5 ? a.sublist(5) : const [],
        a.length > 13 ? a[13] : null,
      ),
      thumbnailImageUrl: atStr(12),
    );
  }

  List<dynamic> toArray() => [
    name,
    brands,
    sharedCompactNumber(amount),
    unit,
    sharedCompactNumber(convertedAmountG),
    ...sharedMacroArray(nutriments),
    thumbnailImageUrl,
    sharedNutrimentsExtensionArray(nutriments),
  ];

  RecipeIngredientEntity toIngredient() {
    return RecipeIngredientEntity(
      snapshotMeal: MealEntity(
        code: IdGenerator.getUniqueID(),
        name: name,
        brands: brands,
        thumbnailImageUrl: thumbnailImageUrl,
        mainImageUrl: null,
        url: null,
        mealQuantity: null,
        mealUnit: null,
        servingQuantity: null,
        servingUnit: null,
        servingSize: null,
        nutriments: nutriments,
        source: MealSourceEntity.custom,
      ),
      amount: amount,
      unit: unit,
      convertedAmountG: convertedAmountG,
    );
  }
}

/// Wire format (top-level array — compact, version-stamped):
///   [version, name, description, servingsCount, totalWeightG,
///    [aggregated kcal, c, f, p, sg, sf, fb, nutriments extension],
///    [ingredients...],
///    totalWeightOverridden]
///
/// `totalWeightOverridden` (`1` when the sender typed the total weight in,
/// `0` when it is the ingredient sum) was appended in place, without a
/// version bump (#1194): readers take elements by index and ignore any past
/// the ones they know, so older app versions still read these payloads, and
/// bumping the version would have made them reject every new share. Payloads
/// from before it end at the ingredients; see [totalWeightOverridden] for how
/// those are read. The aggregated nutriments extension (audit
/// 2026-12-22 §13) rides the same append-only rule inside the
/// aggregated array.
class SharedRecipePayload {
  static const int _currentVersion = 1;

  // Cap the post-decompression payload size to make zip-bomb-style QR
  // codes a clean parse failure rather than an OOM. 64 KiB comfortably
  // covers the largest legitimate recipe share (a recipe with many
  // ingredients including embedded snapshots) while staying well below
  // memory pressure on any device the app targets.
  static const int _kMaxDecompressedBytes = 64 * 1024;

  final int version;
  final String name;
  final String? description;
  final int? servingsCount;
  final double totalWeightG;
  final MealNutrimentsEntity aggregatedNutriments;
  final List<SharedRecipeIngredient> ingredients;
  // The sender's own answer to [totalWeightOverridden]; null when the
  // payload predates the field.
  final bool? totalWeightOverrideFlag;

  const SharedRecipePayload({
    required this.version,
    required this.name,
    required this.description,
    required this.servingsCount,
    required this.totalWeightG,
    required this.aggregatedNutriments,
    required this.ingredients,
    this.totalWeightOverrideFlag,
  });

  double? get energyKcal100 => aggregatedNutriments.energyKcal100;
  double? get carbohydrates100 => aggregatedNutriments.carbohydrates100;
  double? get fat100 => aggregatedNutriments.fat100;
  double? get proteins100 => aggregatedNutriments.proteins100;
  double? get sugars100 => aggregatedNutriments.sugars100;
  double? get saturatedFat100 => aggregatedNutriments.saturatedFat100;
  double? get fiber100 => aggregatedNutriments.fiber100;

  factory SharedRecipePayload.fromRecipe(RecipeEntity recipe) {
    return SharedRecipePayload(
      version: _currentVersion,
      name: recipe.name,
      description: recipe.description,
      servingsCount: recipe.servingsCount,
      totalWeightG: recipe.totalWeightG,
      aggregatedNutriments: recipe.aggregatedNutrimentsPer100,
      ingredients: recipe.ingredients
          .map(SharedRecipeIngredient.fromIngredient)
          .toList(),
      // Nothing is rounded yet, so this can be exact: a total nobody typed
      // was stored as this same sum by ComputeRecipeNutritionUseCase.
      totalWeightOverrideFlag:
          recipe.totalWeightG !=
          recipe.ingredients.fold<double>(
            0,
            (sum, i) => sum + i.convertedAmountG,
          ),
    );
  }

  factory SharedRecipePayload.fromJsonString(String input) {
    try {
      String jsonString;
      try {
        final decompressed = decodeSharePayloadBytes(input);
        if (decompressed.length > _kMaxDecompressedBytes) {
          throw SharedRecipeParseException(
            'Payload too large to decode (>$_kMaxDecompressedBytes bytes)',
          );
        }
        jsonString = utf8.decode(decompressed);
      } on SharedRecipeParseException {
        // Size violations are real errors, not malformed input — don't
        // fall back to treating the raw input as JSON.
        rethrow;
      } catch (_) {
        jsonString = input;
      }

      final decoded = jsonDecode(jsonString);
      if (decoded is! List) {
        throw SharedRecipeParseException('Invalid payload format');
      }
      return SharedRecipePayload.fromJsonArray(decoded);
    } on SharedRecipeParseException {
      rethrow;
    } catch (e) {
      throw SharedRecipeParseException('Failed to parse payload: $e');
    }
  }

  /// Parse the inner array form (without base64+gzip outer encoding). Used
  /// when this payload is nested inside a SharedMealPayload.
  factory SharedRecipePayload.fromJsonArray(List<dynamic> decoded) {
    final version = decoded[0] as int;
    if (version != _currentVersion) {
      throw SharedRecipeParseException('Unsupported version: $version');
    }

    final aggregated = decoded[5] as List<dynamic>;
    final rawIngredients = decoded[6] as List<dynamic>;
    final rawOverride = decoded.length > 7 ? decoded[7] : null;

    return SharedRecipePayload(
      version: version,
      name: decoded[1] as String,
      description: decoded[2] as String?,
      servingsCount: (decoded[3] as num?)?.toInt(),
      totalWeightG: (decoded[4] as num).toDouble(),
      aggregatedNutriments: sharedNutrimentsFromArrays(
        aggregated,
        aggregated.length > 7 ? aggregated[7] : null,
      ),
      ingredients: rawIngredients
          .map((e) => SharedRecipeIngredient.fromArray(e as List<dynamic>))
          .toList(),
      totalWeightOverrideFlag: rawOverride is num ? rawOverride != 0 : null,
    );
  }

  /// Inner array form (no base64+gzip). Used when nesting inside a
  /// SharedMealPayload.
  List<dynamic> toJsonArray() {
    return [
      version,
      name,
      description,
      servingsCount,
      sharedCompactNumber(totalWeightG),
      [
        ...sharedMacroArray(aggregatedNutriments),
        sharedNutrimentsExtensionArray(aggregatedNutriments),
      ],
      ingredients.map((i) => i.toArray()).toList(),
      if (totalWeightOverrideFlag != null) totalWeightOverrideFlag! ? 1 : 0,
    ];
  }

  String toJsonString() {
    final json = jsonEncode(toJsonArray());
    return encodeSharePayloadJson(json);
  }

  /// Whether the sender typed the total weight in rather than leaving it as
  /// the ingredient sum; saving without saying so would replace it with the
  /// sum. Current senders state it in the payload (#1194). For a payload
  /// from before that, it is read off the numbers: an untouched total *is*
  /// the ingredient sum, up to the rounding slack of the old 1-decimal
  /// wire format (0.05 g per value; current senders round far tighter,
  /// so the slack stays conservative), so anything further apart was
  /// entered by hand. A hand-entered total inside that slack (299.9 g
  /// against a 300 g sum) can't be told apart from rounding and is lost.
  bool get totalWeightOverridden {
    final flag = totalWeightOverrideFlag;
    if (flag != null) return flag;
    final ingredientSumG = ingredients.fold<double>(
      0,
      (sum, i) => sum + i.convertedAmountG,
    );
    final roundingSlackG = 0.05 * (ingredients.length + 1);
    return (totalWeightG - ingredientSumG).abs() > roundingSlackG;
  }

  /// Builds a fresh RecipeEntity from this payload. Caller is responsible
  /// for persisting via SaveRecipeUseCase, which re-aggregates nutrition
  /// from the ingredients (the aggregated values in the payload are
  /// transmitted for display purposes during the import-confirm step but
  /// are recomputed on save) — passing [totalWeightOverridden], or a
  /// hand-entered total weight is recomputed away too. Ingredient
  /// snapshots carry the full nutriments, so the recompute keeps the
  /// micronutrients the ingredients themselves carry.
  RecipeEntity toRecipeEntity() {
    final now = DateTime.now();
    return RecipeEntity(
      id: IdGenerator.getUniqueID(),
      name: name,
      description: description,
      ingredients: ingredients.map((i) => i.toIngredient()).toList(),
      totalWeightG: totalWeightG,
      aggregatedNutrimentsPer100: aggregatedNutriments,
      createdAt: now,
      updatedAt: now,
      servingsCount: servingsCount,
    );
  }
}
