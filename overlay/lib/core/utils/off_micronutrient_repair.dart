import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:logging/logging.dart';
import 'package:opennutritracker/core/data/dbo/favourite_meal_dbo.dart';
import 'package:opennutritracker/core/data/dbo/intake_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_nutriments_dbo.dart';
import 'package:opennutritracker/core/data/dbo/recipe_dbo.dart';
import 'package:opennutritracker/core/data/dbo/recipe_ingredient_dbo.dart';
import 'package:opennutritracker/core/domain/entity/recipe_ingredient_entity.dart';
import 'package:opennutritracker/core/domain/usecase/compute_recipe_nutrition_usecase.dart';
import 'package:opennutritracker/core/utils/hive_db_provider.dart';

final _log = Logger('OffMicronutrientRepair');

/// Brings Open Food Facts rows written before #775 into the app's units
/// (#1152).
///
/// Open Food Facts sends every `<nutrient>_100g` field in grams. Until #775,
/// `MealNutrimentsEntity.fromOffNutriments` copied those values through
/// unconverted, so every mineral was stored a thousand times too small and
/// vitamins A, D and B12 a million times too small — on the intake, on the
/// cached product, and on any recipe ingredient snapshotted from it. #775
/// fixed the mapping for new writes only.
///
/// The stored numbers cannot tell the two conventions apart on their own:
/// a 400 mg sodium food written as `0.4` looks exactly like a genuinely
/// low-sodium food. What tells them apart is [MealDBO.dataVersion]: a build
/// that carries #775 also carries this field and stamps every row it
/// writes, so an Open Food Facts row without it was written by the old
/// mapping. That holds because no build with #775 and without the stamp
/// ever shipped — the two land in the same release.
///
/// Every row is either fully repaired and stamped in one write, or not
/// touched at all, so a pass can stop anywhere (the app killed, a box that
/// fails to write) and the next pass picks up exactly the rows that are
/// still unstamped. Rows from any other source are never rewritten: the
/// Supabase view and FDC already deliver app units, and a custom meal holds
/// what the user typed.
///
/// Two shapes are knowingly left as they are. A recipe-sourced row — an
/// intake logged from a recipe, or a recipe picked off the builder's recent
/// tab as an ingredient of another recipe — holds the aggregate it was
/// snapshotted with, a blend of pre-#775 and correct ingredients that no
/// single factor applies to; rebuilding it from the recipe library would
/// replace what was logged with whatever the recipe is today, so #1152
/// keeps recipe rows untouched. And an Open Food Facts row whose
/// micronutrient a user re-typed in app units through the edit form on an
/// old build carries no trace of that edit, so it is scaled like the rest.
class OffMicronutrientRepair {
  // The same two factors #775 added to `fromOffNutriments`.
  static const _gToMg = 1000.0;
  static const _gToUg = 1000000.0;

  static final _computeRecipeNutrition = ComputeRecipeNutritionUseCase();

  /// True for an Open Food Facts row still holding the grams the API sent.
  static bool needsRepair(MealDBO meal) =>
      meal.source == MealSourceDBO.off &&
      (meal.dataVersion ?? 0) < MealDBO.dataVersionOffMicronutrientsInAppUnits;

  /// True for a row not yet cleared of the old split format
  /// (fix26.67 A9): parent stored as the printed total beside
  /// its split parts. The stamp is the only signal — the numbers
  /// alone cannot tell an old total from a canonical large
  /// remainder — so a pre-2 row whose parent can contain its
  /// measured split is cleared exactly once and stamped, and
  /// stamped rows are never touched again. A pre-2 row with no
  /// deduction to make needs no stamp: the predicate stays
  /// false for it, and any later value-changing write goes
  /// through `MealDBO.fromMealEntity`, which stamps current.
  static bool needsSplitClearing(MealDBO meal) =>
      (meal.dataVersion ?? 0) < MealDBO.dataVersionSplitRemainderCanonical;

  /// The same [meal] when it already carries the current stamp,
  /// otherwise a copy with (a) Open Food Facts grams scaled to
  /// app units when [needsRepair], (b) the old split format
  /// cleared — measured D2/D3 deducted from a vitamin D parent
  /// that can contain them, 1.7x the measured folate parts
  /// deducted from a folate DFE parent that can contain them,
  /// floored at 0 — and (c) [MealDBO.dataVersion] stamped
  /// current. A parent below its split is already a canonical
  /// remainder and keeps its value; an estimated split part is
  /// never deducted from a measured parent (judgement excludes
  /// it, so the parent total is already counted once). Macros,
  /// the three lipid fields and nulls pass through.
  static MealDBO repairMeal(MealDBO meal) {
    if (!needsSplitClearing(meal)) return meal;
    final scale = needsRepair(meal);
    final n = meal.nutriments;
    double? scaled(double? v, double f) =>
        v == null ? null : (scale ? v * f : v);

    final extra = n.extraNutrients100;
    final estimated = n.estimatedNutrientIds ?? const <String>[];
    double measuredExtra(String id) {
      if (estimated.contains(id)) return 0;
      final v = extra?[id];
      return (v != null && v.isFinite && v > 0) ? v : 0;
    }

    // Vitamin D: parent slot is the remainder; old rows stored
    // the total there beside D2/D3 in extra.
    var vitaminD100 = scaled(n.vitaminD100, _gToUg);
    final dSplit = measuredExtra('vitaminD2') + measuredExtra('vitaminD3');
    if (vitaminD100 != null && dSplit > 0 && vitaminD100 >= dSplit - 1e-9) {
      vitaminD100 = vitaminD100 - dSplit;
      if (vitaminD100 < 0) vitaminD100 = 0;
    }

    // Folate: extra folateDFE is the food part; old rows stored
    // the DFE total there beside the synthetic parts.
    Map<String, double>? newExtra = extra;
    final folateParent = extra?['folateDFE'];
    final folateParts =
        measuredExtra('folicAcidSynthetic') +
        measuredExtra('folate5MthfFortified') +
        measuredExtra('folate5MthfSupplement');
    var deducted = vitaminD100 != scaled(n.vitaminD100, _gToUg);
    if (folateParent != null &&
        folateParent.isFinite &&
        folateParts > 0 &&
        folateParent >= 1.7 * folateParts - 1e-9) {
      final food = folateParent - 1.7 * folateParts;
      newExtra = {...extra!, 'folateDFE': food > 0 ? food : 0};
      deducted = true;
    }
    // Nothing to scale and nothing to clear: leave the row
    // exactly as it is (no stamp, no write).
    if (!scale && !deducted) return meal;

    return MealDBO(
      code: meal.code,
      name: meal.name,
      brands: meal.brands,
      thumbnailImageUrl: meal.thumbnailImageUrl,
      mainImageUrl: meal.mainImageUrl,
      url: meal.url,
      mealQuantity: meal.mealQuantity,
      mealUnit: meal.mealUnit,
      servingQuantity: meal.servingQuantity,
      servingUnit: meal.servingUnit,
      servingSize: meal.servingSize,
      source: meal.source,
      nutriments: MealNutrimentsDBO(
        energyKcal100: n.energyKcal100,
        carbohydrates100: n.carbohydrates100,
        fat100: n.fat100,
        proteins100: n.proteins100,
        sugars100: n.sugars100,
        saturatedFat100: n.saturatedFat100,
        fiber100: n.fiber100,
        monounsaturatedFat100: n.monounsaturatedFat100,
        polyunsaturatedFat100: n.polyunsaturatedFat100,
        transFat100: n.transFat100,
        cholesterol100: scaled(n.cholesterol100, _gToMg),
        sodium100: scaled(n.sodium100, _gToMg),
        potassium100: scaled(n.potassium100, _gToMg),
        magnesium100: scaled(n.magnesium100, _gToMg),
        calcium100: scaled(n.calcium100, _gToMg),
        iron100: scaled(n.iron100, _gToMg),
        zinc100: scaled(n.zinc100, _gToMg),
        phosphorus100: scaled(n.phosphorus100, _gToMg),
        vitaminA100: scaled(n.vitaminA100, _gToUg),
        vitaminC100: scaled(n.vitaminC100, _gToMg),
        vitaminD100: vitaminD100,
        vitaminB6100: scaled(n.vitaminB6100, _gToMg),
        vitaminB12100: scaled(n.vitaminB12100, _gToUg),
        niacin100: scaled(n.niacin100, _gToMg),
        // Extension fields ride through untouched except the
        // folate parent cleared above (fix26.63/26.67).
        salt100: n.salt100,
        dryResidue100: n.dryResidue100,
        bicarbonate100: n.bicarbonate100,
        chloride100: n.chloride100,
        extraNutrients100: newExtra,
        estimatedNutrientIds: n.estimatedNutrientIds,
        saltSodiumBasis: n.saltSodiumBasis,
      ),
      localImagePath: meal.localImagePath,
      detailed: meal.detailed,
      backendSource: meal.backendSource,
      machineTranslatedName: meal.machineTranslatedName,
      dataVersion: MealDBO.currentDataVersion,
    );
  }

  /// The same [favourite] when its meal needs nothing, otherwise a
  /// copy carrying the repaired meal; [FavouriteMealDBO.addedAt]
  /// is kept. Shared by both import legs (zip bundle and full
  /// backup) so an unstamped OFF favourite is scaled identically
  /// whichever file it arrives in (fix26.63).
  static FavouriteMealDBO repairFavourite(FavouriteMealDBO favourite) {
    final meal = repairMeal(favourite.meal);
    if (identical(meal, favourite.meal)) return favourite;
    return FavouriteMealDBO(meal: meal, addedAt: favourite.addedAt);
  }

  /// The same [intake] when its meal needs nothing, otherwise a copy
  /// carrying the repaired meal. Amount, unit, type and date are kept.
  static IntakeDBO repairIntake(IntakeDBO intake) {
    final meal = repairMeal(intake.meal);
    if (identical(meal, intake.meal)) return intake;
    return IntakeDBO(
      id: intake.id,
      unit: intake.unit,
      amount: intake.amount,
      type: intake.type,
      meal: meal,
      dateTime: intake.dateTime,
    );
  }

  /// The same [recipe] when no ingredient needs repairing, otherwise a copy
  /// with those snapshots repaired and the per-100 g aggregate recomputed
  /// from the repaired list, the way `SaveRecipeUseCase` computes it. The
  /// stored total weight is passed back in as the override so a recipe
  /// whose weight the user had set by hand keeps it; for the others it
  /// equals the ingredient sum anyway. Timestamps are left alone — this is
  /// a repair, not an edit.
  static RecipeDBO repairRecipe(RecipeDBO recipe) {
    var changed = false;
    final ingredients = <RecipeIngredientDBO>[];
    for (final ingredient in recipe.ingredients) {
      final meal = repairMeal(ingredient.snapshotMeal);
      if (identical(meal, ingredient.snapshotMeal)) {
        ingredients.add(ingredient);
        continue;
      }
      changed = true;
      ingredients.add(
        RecipeIngredientDBO(
          snapshotMeal: meal,
          amount: ingredient.amount,
          unit: ingredient.unit,
          convertedAmountG: ingredient.convertedAmountG,
        ),
      );
    }
    if (!changed) return recipe;

    final aggregate = _computeRecipeNutrition.compute(
      ingredients.map(RecipeIngredientEntity.fromDBO).toList(),
      totalWeightOverride: recipe.totalWeightG,
    );
    return RecipeDBO(
      id: recipe.id,
      name: recipe.name,
      description: recipe.description,
      ingredients: ingredients,
      totalWeightG: recipe.totalWeightG,
      aggregatedNutrimentsPer100: MealNutrimentsDBO.fromProductNutrimentsEntity(
        aggregate.perHundredG,
      ),
      createdAt: recipe.createdAt,
      updatedAt: recipe.updatedAt,
      servingsCount: recipe.servingsCount,
      tags: recipe.tags,
      imagePath: recipe.imagePath,
    );
  }

  /// Repairs every row of [box] that needs it, in one write, and returns
  /// how many were rewritten. A box with nothing to repair is not written
  /// to at all, which is what makes a second pass free.
  static Future<int> repairIntakeBox(Box<IntakeDBO> box) =>
      _repairBox(box, repairIntake);

  /// Same as [repairIntakeBox] for a box of meals. Two boxes are typed for
  /// them: the remote-search cache, whose Open Food Facts entries are what a
  /// re-scan or a re-log of a known product reads instead of the network,
  /// and the saved-meals box.
  ///
  /// No shipped build writes an `off` row into the saved-meals box: the edit
  /// screen saves a meal for reuse only when its source is `custom` (the
  /// check sits in `EditMealScreen`, not in `EditMealBloc.saveCustomMeal`,
  /// which keeps whatever source it is handed), and the CSV, JSON and
  /// share-payload importers hard-code `custom` or `fdc`. That one
  /// screen-level check is all that keeps an Open Food Facts product out of
  /// a box whose type and data source accept any [MealDBO], so the pass
  /// covers the box anyway and the guarantee rests on the row's own stamp
  /// rather than on the check: a raw-gram row that did get there would be
  /// read by the barcode lookup ahead of the cache and logged through
  /// [MealDBO.fromMealEntity], which stamps the new intake current with
  /// whatever values it is given. On a box holding no such row this is one
  /// in-memory scan and no write.
  static Future<int> repairMealBox(Box<MealDBO> box) =>
      _repairBox(box, repairMeal);

  /// Same as [repairIntakeBox] for the favourites box (per
  /// profile; fix26.67 A9 scan covers it like every other
  /// store holding a [MealDBO]).
  static Future<int> repairFavouriteBox(Box<FavouriteMealDBO> box) =>
      _repairBox(box, repairFavourite);

  /// Same as [repairIntakeBox] for the recipe library.
  static Future<int> repairRecipeBox(Box<RecipeDBO> box) =>
      _repairBox(box, repairRecipe);

  static Future<int> _repairBox<T>(Box<T> box, T Function(T) repair) async {
    final repaired = <dynamic, T>{};
    for (final entry in box.toMap().entries) {
      final fixed = repair(entry.value);
      if (!identical(fixed, entry.value)) repaired[entry.key] = fixed;
    }
    if (repaired.isNotEmpty) {
      await box.putAll(repaired);
    }
    return repaired.length;
  }
}

/// Runs the repair over every store that holds a [MealDBO] the active
/// profile can read: its own intake log, and the three shared boxes — the
/// remote-search cache, the saved custom meals and the recipe library.
///
/// Those four are the only places a `MealDBO` is persisted. `IntakeDBO.meal`
/// and `RecipeIngredientDBO.snapshotMeal` are the two nested shapes, both
/// covered here; `TrackedDayDBO` keeps totals, not meals. The pasted-JSON,
/// sample-CSV and share-payload importers build every meal with source
/// `custom` (or `fdc`) and no micronutrients beyond fibre, sugars and
/// saturated fat, and the demo seeder writes `custom` rows through
/// [MealDBO.fromMealEntity], so none of them can produce a row this pass
/// would act on; the same goes for the saved-meals box today, which is
/// covered for the reason given on [OffMicronutrientRepair.repairMealBox].
/// The backup bundle carries no custom-meals file — its intakes, recipes
/// and favourites are repaired on the way in by `ImportDataUsecase`
/// (fix26.63: favourites too, matching the full-backup leg).
///
/// Called on every profile activation — startup and a profile switch —
/// like [ensureConfigInitialized], so each profile's box is repaired before
/// anything reads it. Idempotent: a box with no unstamped Open Food Facts
/// row costs one in-memory scan and no write.
Future<void> ensureOffMicronutrientsRepaired(HiveDBProvider db) async {
  final intakes = await OffMicronutrientRepair.repairIntakeBox(db.intakeBox);
  final cached = await OffMicronutrientRepair.repairMealBox(
    db.cachedOffMealBox,
  );
  final custom = await OffMicronutrientRepair.repairMealBox(db.customMealBox);
  final recipes = await OffMicronutrientRepair.repairRecipeBox(db.recipeBox);
  final favourites = await OffMicronutrientRepair.repairFavouriteBox(
    db.favouriteMealBox,
  );
  if (intakes + cached + custom + recipes + favourites > 0) {
    _log.info(
      'Repaired meal rows (OFF units #1152, old split format '
      'fix26.67 A9) on $intakes intakes, $cached cached products, '
      '$custom saved meals, $recipes recipes and $favourites '
      'favourites',
    );
  }
}
