import 'dart:convert';

import 'package:opennutritracker/core/utils/share_payload_codec.dart';

import 'package:opennutritracker/core/data/repository/recipe_repository.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/id_generator.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/recipes/domain/entity/shared_recipe_payload.dart';

class SharedMealParseException implements Exception {
  final String message;
  SharedMealParseException(this.message);
}

/// The base unit ('g' or 'ml') a shared amount is stored in, derived from
/// the unit it was entered in: an intake entered in oz is stored in grams.
/// Null when the entry unit does not say, such as a serving.
String? sharedBaseUnitOf(String unit) {
  switch (unit) {
    case 'g' || 'oz':
      return 'g';
    case 'ml' || 'fl oz' || 'fl.oz':
      return 'ml';
    default:
      return null;
  }
}

/// Meal type on the wire is the enum name ('breakfast', 'supplement',
/// …) so reordering the enum can never silently remap a share code.
/// Null/absent (payloads from before meal types were carried) means
/// "land in whichever meal the receiver picked", the old behaviour.
IntakeTypeEntity? _intakeTypeFromWire(Object? raw) {
  if (raw is! String) return null;
  for (final type in IntakeTypeEntity.values) {
    if (type.name == raw) return type;
  }
  return null;
}

// OFF ref field order: [barcode, amount, unit, mealType, snapshot]
//
// `mealType` and `snapshot` were appended (audit 2026-12-22 §13)
// without a version bump: older readers take elements by index and
// ignore the tail, degrading to barcode-only. The snapshot is the
// full SharedMealItem array of what the sender actually logged, so
// local corrections, micronutrients, extra nutrients and estimate
// marks survive even though the receiver re-fetches the product;
// when the fetch fails the snapshot alone still imports.
class SharedMealOffRef {
  final String barcode;
  final double amount;
  final String unit;
  final IntakeTypeEntity? intakeType;
  final SharedMealItem? snapshot;

  const SharedMealOffRef({
    required this.barcode,
    required this.amount,
    required this.unit,
    this.intakeType,
    this.snapshot,
  });

  factory SharedMealOffRef.fromIntakeEntity(IntakeEntity intake) {
    return SharedMealOffRef(
      barcode: intake.meal.code!,
      amount: intake.amount,
      unit: intake.unit,
      intakeType: intake.type,
      snapshot: SharedMealItem.fromIntakeEntity(intake),
    );
  }

  factory SharedMealOffRef.fromArray(List<dynamic> a) {
    return SharedMealOffRef(
      barcode: a[0] as String,
      amount: (a[1] as num).toDouble(),
      unit: (a[2] as String?) ?? 'g',
      intakeType: a.length > 3 ? _intakeTypeFromWire(a[3]) : null,
      snapshot: a.length > 4 && a[4] is List
          ? SharedMealItem.fromArray(a[4] as List<dynamic>)
          : null,
    );
  }

  List<dynamic> toArray() => [
    barcode,
    sharedCompactNumber(amount),
    unit,
    intakeType?.name,
    snapshot?.toArray(),
  ];
}

// Array field order: [name, brands, unit, amount, ec, cb, ft, pr, sg, sf, fb,
//                     thumbUrl, imgUrl, source, code, mealType,
//                     nutriments extension]
//
// `source` is 'custom', 'fdc' or 'off' — added in v2 (off snapshots
// nested in an offRef carry it too). Null/absent means 'custom' so
// v1 payloads still parse correctly. `code` (added in v2) lets cached FDC
// items round-trip with their fdcId so the receiver can dedupe future
// searches against the same id. `mealType` and the nutriments
// extension (extended fields + extra map + estimate marks, see
// sharedNutrimentsExtensionArray) were appended without a version
// bump (audit 2026-12-22 §13): older readers ignore the tail and
// degrade to the 7 macros in the receiver's chosen meal, while
// v1/v2 payloads without the tail still parse here.
class SharedMealItem {
  final String? name;
  final String? brands;
  final String unit;
  final double amount;
  final MealNutrimentsEntity nutriments;
  final String? thumbnailImageUrl;
  final String? mainImageUrl;
  final MealSourceEntity source;
  final String? code;
  final IntakeTypeEntity? intakeType;

  const SharedMealItem({
    required this.name,
    required this.brands,
    required this.unit,
    required this.amount,
    required this.nutriments,
    required this.thumbnailImageUrl,
    required this.mainImageUrl,
    required this.source,
    required this.code,
    this.intakeType,
  });

  double? get energyKcal100 => nutriments.energyKcal100;
  double? get carbohydrates100 => nutriments.carbohydrates100;
  double? get fat100 => nutriments.fat100;
  double? get proteins100 => nutriments.proteins100;
  double? get sugars100 => nutriments.sugars100;
  double? get saturatedFat100 => nutriments.saturatedFat100;
  double? get fiber100 => nutriments.fiber100;

  /// [sourceOverride] normalises sources that must not round-trip
  /// as-is in the items bucket (a recipe fallback or a codeless OFF
  /// row becomes a custom snapshot, as before); OFF snapshots nested
  /// in an offRef keep their real source and barcode.
  factory SharedMealItem.fromIntakeEntity(
    IntakeEntity intake, {
    MealSourceEntity? sourceOverride,
  }) {
    return SharedMealItem(
      name: intake.meal.name,
      brands: intake.meal.brands,
      unit: intake.unit,
      amount: intake.amount,
      nutriments: intake.meal.nutriments,
      thumbnailImageUrl: intake.meal.thumbnailImageUrl,
      mainImageUrl: intake.meal.mainImageUrl,
      source: sourceOverride ?? intake.meal.source,
      code: intake.meal.code,
      intakeType: intake.type,
    );
  }

  factory SharedMealItem.fromArray(List<dynamic> a) {
    String? atStr(int i) => a.length > i ? a[i] as String? : null;
    final source = switch (atStr(13)) {
      'fdc' => MealSourceEntity.fdc,
      'off' => MealSourceEntity.off,
      _ => MealSourceEntity.custom,
    };
    return SharedMealItem(
      name: a[0] as String?,
      brands: a[1] as String?,
      unit: (a[2] as String?) ?? 'g',
      amount: (a[3] as num?)?.toDouble() ?? 100.0,
      nutriments: sharedNutrimentsFromArrays(
        a.length > 4 ? a.sublist(4) : const [],
        a.length > 16 ? a[16] : null,
      ),
      thumbnailImageUrl: atStr(11),
      mainImageUrl: atStr(12),
      source: source,
      code: atStr(14),
      intakeType: a.length > 15 ? _intakeTypeFromWire(a[15]) : null,
    );
  }

  List<dynamic> toArray() {
    return [
      name,
      brands,
      unit,
      sharedCompactNumber(amount),
      ...sharedMacroArray(nutriments),
      thumbnailImageUrl,
      mainImageUrl,
      switch (source) {
        MealSourceEntity.fdc => 'fdc',
        MealSourceEntity.off => 'off',
        _ => 'custom',
      },
      code,
      intakeType?.name,
      sharedNutrimentsExtensionArray(nutriments),
    ];
  }

  MealEntity toMealEntity() {
    return MealEntity(
      // FDC/OFF items keep their original code so the receiver's cache can
      // dedupe future searches; custom items get a fresh UUID since they're
      // a new entry in the receiver's library.
      code:
          (source == MealSourceEntity.fdc || source == MealSourceEntity.off) &&
              code != null
          ? code
          : IdGenerator.getUniqueID(),
      name: name,
      brands: brands,
      thumbnailImageUrl: thumbnailImageUrl,
      mainImageUrl: mainImageUrl,
      url: null,
      mealQuantity: null,
      // The payload carries no meal unit, but the entry unit implies it, so
      // the amount reads as grams or millilitres (or oz / fl.oz for imperial
      // users) instead of the generic g/ml.
      mealUnit: sharedBaseUnitOf(unit),
      servingQuantity: null,
      servingUnit: null,
      servingSize: null,
      nutriments: nutriments,
      source: source,
    );
  }
}

/// Merge a shared OFF [snapshot] over the freshly [fetched] product:
/// the snapshot is what the sender logged (local corrections, extra
/// nutrients, estimate marks), so it wins wherever it has a value;
/// the fetched record only fills gaps and keeps its serving data.
MealEntity mergeSharedOffSnapshot(MealEntity fetched, SharedMealItem snapshot) {
  String? prefer(String? snapshotValue, String? fetchedValue) =>
      snapshotValue != null && snapshotValue.trim().isNotEmpty
      ? snapshotValue
      : fetchedValue;
  return MealEntity(
    code: fetched.code ?? snapshot.code,
    name: prefer(snapshot.name, fetched.name),
    brands: prefer(snapshot.brands, fetched.brands),
    thumbnailImageUrl: prefer(
      snapshot.thumbnailImageUrl,
      fetched.thumbnailImageUrl,
    ),
    mainImageUrl: prefer(snapshot.mainImageUrl, fetched.mainImageUrl),
    url: fetched.url,
    mealQuantity: fetched.mealQuantity,
    mealUnit: fetched.mealUnit ?? sharedBaseUnitOf(snapshot.unit),
    servingQuantity: fetched.servingQuantity,
    servingUnit: fetched.servingUnit,
    servingSize: fetched.servingSize,
    nutriments: mergeSharedNutriments(snapshot.nutriments, fetched.nutriments),
    source: fetched.source,
    backendSource: fetched.backendSource,
    machineTranslatedName: fetched.machineTranslatedName,
    servingSizeIsLocalized: fetched.servingSizeIsLocalized,
    portions: fetched.portions,
    portionsUnavailable: fetched.portionsUnavailable,
    localImagePath: fetched.localImagePath,
    detailed: fetched.detailed,
  );
}

// One recipe embedded inside a meal share. Carries the full SharedRecipePayload
// (so the receiver gets the ingredient breakdown) plus the amount, unit
// and meal type from the original intake.
// Array field order: [amount, unit, recipe, mealType] — mealType
// appended without a version bump, absent in older payloads.
class SharedMealRecipeItem {
  final SharedRecipePayload recipe;
  final double amount;
  final String unit;
  final IntakeTypeEntity? intakeType;

  const SharedMealRecipeItem({
    required this.recipe,
    required this.amount,
    required this.unit,
    this.intakeType,
  });

  factory SharedMealRecipeItem.fromArray(List<dynamic> a) {
    return SharedMealRecipeItem(
      amount: (a[0] as num).toDouble(),
      unit: (a[1] as String?) ?? 'g',
      recipe: SharedRecipePayload.fromJsonArray(a[2] as List<dynamic>),
      intakeType: a.length > 3 ? _intakeTypeFromWire(a[3]) : null,
    );
  }

  List<dynamic> toArray() => [
    sharedCompactNumber(amount),
    unit,
    recipe.toJsonArray(),
    intakeType?.name,
  ];
}

class SharedMealPayload {
  // v1: [version, offRefs, items]                — no source on items, no recipes
  // v2: [version, offRefs, items, recipes]       — items carry source
  //                                                 ('custom'|'fdc'|'off'),
  //                                                 recipes are full embedded
  //                                                 recipe payloads.
  //                                                 Meal type + full
  //                                                 nutriments ride appended
  //                                                 array tails (see above),
  //                                                 so the version stays 2
  //                                                 and older builds degrade
  //                                                 instead of rejecting.
  static const int _currentVersion = 2;
  static const int _minSupportedVersion = 1;

  // Cap the post-decompression payload size to make zip-bomb-style QR
  // codes a clean parse failure rather than an OOM. 64 KiB comfortably
  // covers the largest legitimate share (a meal-share with several
  // embedded recipes) while staying well below memory pressure on any
  // device the app targets.
  static const int _kMaxDecompressedBytes = 64 * 1024;

  final int version;
  final List<SharedMealOffRef> offRefs;
  final List<SharedMealItem> items;
  final List<SharedMealRecipeItem> recipes;

  int get totalCount => offRefs.length + items.length + recipes.length;

  const SharedMealPayload({
    required this.version,
    required this.offRefs,
    required this.items,
    required this.recipes,
  });

  /// Build a payload from a list of diary intakes. Each intake routes by
  /// `meal.source`:
  ///   - off + code      → offRef (barcode + full snapshot; receiver
  ///                       fetches, merges the snapshot over it, and
  ///                       falls back to the snapshot when offline)
  ///   - fdc             → SharedMealItem with source='fdc' (snapshot;
  ///                       receiver caches in RemoteSearchCacheDataSource)
  ///   - recipe + code   → recipes bucket (full embedded recipe via
  ///                       [recipeRepository] lookup; receiver saves to
  ///                       RecipeRepository). Falls back to a custom
  ///                       SharedMealItem when the repository or recipe
  ///                       isn't found.
  ///   - custom / other  → SharedMealItem with source='custom' (saved to
  ///                       CustomMealDataSource on receive)
  ///
  /// Every entry carries its meal type and full nutriments (extended
  /// fields, extra map, estimate marks), so a whole-day or supplement
  /// share lands each entry in its own meal with its micronutrients.
  factory SharedMealPayload.fromIntakeList(
    List<IntakeEntity> intakes, {
    RecipeRepository? recipeRepository,
  }) {
    final offRefs = <SharedMealOffRef>[];
    final items = <SharedMealItem>[];
    final recipes = <SharedMealRecipeItem>[];

    for (final intake in intakes) {
      final meal = intake.meal;
      if (meal.source == MealSourceEntity.off && meal.code != null) {
        offRefs.add(SharedMealOffRef.fromIntakeEntity(intake));
      } else if (meal.source == MealSourceEntity.recipe &&
          meal.code != null &&
          recipeRepository != null) {
        final recipe = recipeRepository.getRecipeById(meal.code!);
        if (recipe != null) {
          recipes.add(
            SharedMealRecipeItem(
              recipe: SharedRecipePayload.fromRecipe(recipe),
              amount: intake.amount,
              unit: intake.unit,
              intakeType: intake.type,
            ),
          );
          continue;
        }
        // Recipe template gone: degrade to a custom snapshot from the intake.
        items.add(
          SharedMealItem.fromIntakeEntity(
            intake,
            sourceOverride: MealSourceEntity.custom,
          ),
        );
      } else {
        items.add(
          SharedMealItem.fromIntakeEntity(
            intake,
            sourceOverride: meal.source == MealSourceEntity.fdc
                ? MealSourceEntity.fdc
                : MealSourceEntity.custom,
          ),
        );
      }
    }

    return SharedMealPayload(
      version: _currentVersion,
      offRefs: offRefs,
      items: items,
      recipes: recipes,
    );
  }

  factory SharedMealPayload.fromJsonString(String input) {
    try {
      String jsonString;
      try {
        final decompressed = decodeSharePayloadBytes(input);
        if (decompressed.length > _kMaxDecompressedBytes) {
          throw SharedMealParseException(
            'Payload too large to decode (>$_kMaxDecompressedBytes bytes)',
          );
        }
        jsonString = utf8.decode(decompressed);
      } on SharedMealParseException {
        // Size violations are real errors, not malformed input — don't
        // fall back to treating the raw input as JSON.
        rethrow;
      } catch (_) {
        jsonString = input;
      }

      final decoded = jsonDecode(jsonString);
      if (decoded is! List) {
        throw SharedMealParseException('Invalid payload format');
      }

      final version = decoded[0] as int;
      if (version < _minSupportedVersion || version > _currentVersion) {
        throw SharedMealParseException('Unsupported payload version: $version');
      }

      final rawOffRefs = decoded[1] as List<dynamic>;
      final rawItems = decoded[2] as List<dynamic>;
      // recipes bucket is v2+; older payloads simply don't have it.
      final rawRecipes = decoded.length > 3
          ? decoded[3] as List<dynamic>
          : const [];

      return SharedMealPayload(
        version: version,
        offRefs: rawOffRefs
            .map((e) => SharedMealOffRef.fromArray(e as List<dynamic>))
            .toList(),
        items: rawItems
            .map((e) => SharedMealItem.fromArray(e as List<dynamic>))
            .toList(),
        recipes: rawRecipes
            .map((e) => SharedMealRecipeItem.fromArray(e as List<dynamic>))
            .toList(),
      );
    } on SharedMealParseException {
      rethrow;
    } catch (e) {
      throw SharedMealParseException('Failed to parse payload: $e');
    }
  }

  String toJsonString() {
    final json = jsonEncode([
      version,
      offRefs.map((r) => r.toArray()).toList(),
      items.map((i) => i.toArray()).toList(),
      recipes.map((r) => r.toArray()).toList(),
    ]);
    return encodeSharePayloadJson(json);
  }

  List<MealEntity> toMealEntities() =>
      items.map((i) => i.toMealEntity()).toList();
}
