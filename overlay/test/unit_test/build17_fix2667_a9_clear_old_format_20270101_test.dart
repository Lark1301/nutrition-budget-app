// fix26.67 A9: clear the old split format, no compatibility.
// Old rows (dataVersion < 2) stored the vitamin D / folate DFE
// parent as the TOTAL alongside the split parts, so judgement
// (remainder + split) double-counted. GY ruled: clear it
// directly. repairMeal deducts the measured split once and
// stamps dataVersion 2; stamped rows are never touched again,
// so a canonical large remainder written after this build (and
// a backup carrying it) survives restore unchanged.
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/data/dbo/favourite_meal_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_nutriments_dbo.dart';
import 'package:opennutritracker/core/data/dbo/recipe_dbo.dart';
import 'package:opennutritracker/core/data/dbo/recipe_ingredient_dbo.dart';
import 'package:opennutritracker/core/utils/off_micronutrient_repair.dart';

MealDBO _meal({
  double? vitaminD100,
  Map<String, double>? extra,
  List<String>? estimated,
  int? dataVersion = 1,
  MealSourceDBO source = MealSourceDBO.custom,
}) => MealDBO(
  code: null,
  name: 'A9',
  brands: null,
  thumbnailImageUrl: null,
  mainImageUrl: null,
  url: null,
  mealQuantity: null,
  mealUnit: null,
  servingQuantity: null,
  servingUnit: null,
  servingSize: null,
  source: source,
  nutriments: MealNutrimentsDBO(
    energyKcal100: 100,
    carbohydrates100: 0,
    fat100: 0,
    proteins100: 0,
    sugars100: 0,
    saturatedFat100: 0,
    fiber100: 0,
    vitaminD100: vitaminD100,
    extraNutrients100: extra,
    estimatedNutrientIds: estimated,
  ),
  dataVersion: dataVersion,
);

void main() {
  group('fix26.67 A9 clear old split format', () {
    test('old vitamin D total 60 + D2 20 + D3 30 -> remainder 10', () {
      final fixed = OffMicronutrientRepair.repairMeal(
        _meal(vitaminD100: 60, extra: {'vitaminD2': 20, 'vitaminD3': 30}),
      );
      expect(fixed.nutriments.vitaminD100, 10);
      expect(fixed.nutriments.extraNutrients100?['vitaminD2'], 20);
      expect(fixed.nutriments.extraNutrients100?['vitaminD3'], 30);
      expect(fixed.dataVersion, 2);
      // Judged total is remainder + split = 60, counted once.
      expect(
        fixed.nutriments.vitaminD100! +
            fixed.nutriments.extraNutrients100!['vitaminD2']! +
            fixed.nutriments.extraNutrients100!['vitaminD3']!,
        60,
      );
    });

    test('canonical remainder below split is not deducted', () {
      final fixed = OffMicronutrientRepair.repairMeal(
        _meal(vitaminD100: 10, extra: {'vitaminD2': 20, 'vitaminD3': 30}),
      );
      expect(fixed.nutriments.vitaminD100, 10);
      // No deduction, no rewrite: the row is left exactly as-is.
      expect(fixed.dataVersion, 1);
    });

    test('stamped row with large remainder is identical (no rerun)', () {
      final meal = _meal(
        vitaminD100: 60,
        extra: {'vitaminD2': 20, 'vitaminD3': 30},
        dataVersion: 2,
      );
      expect(identical(OffMicronutrientRepair.repairMeal(meal), meal), isTrue);
    });

    test('old folate DFE total 680 + synthetic 400 -> food part 0', () {
      final fixed = OffMicronutrientRepair.repairMeal(
        _meal(extra: {'folateDFE': 680, 'folicAcidSynthetic': 400}),
      );
      expect(fixed.nutriments.extraNutrients100?['folateDFE'], 0);
      expect(fixed.nutriments.extraNutrients100?['folicAcidSynthetic'], 400);
      expect(fixed.dataVersion, 2);
    });

    test('folate food part below 1.7x parts is not deducted', () {
      final fixed = OffMicronutrientRepair.repairMeal(
        _meal(extra: {'folateDFE': 100, 'folicAcidSynthetic': 400}),
      );
      expect(fixed.nutriments.extraNutrients100?['folateDFE'], 100);
    });

    test('estimated split is not deducted from measured parent', () {
      final fixed = OffMicronutrientRepair.repairMeal(
        _meal(
          vitaminD100: 60,
          extra: {'vitaminD3': 30},
          estimated: ['vitaminD3'],
        ),
      );
      expect(fixed.nutriments.vitaminD100, 60);
      expect(fixed.dataVersion, 1);
    });

    test('pure split and no-split rows are left identical', () {
      final pureMeal = _meal(extra: {'vitaminD3': 50});
      expect(
        identical(OffMicronutrientRepair.repairMeal(pureMeal), pureMeal),
        isTrue,
      );
      final plainMeal = _meal();
      expect(
        identical(OffMicronutrientRepair.repairMeal(plainMeal), plainMeal),
        isTrue,
      );
    });

    test('unstamped OFF row scales micros then clears split', () {
      final fixed = OffMicronutrientRepair.repairMeal(
        _meal(
          vitaminD100: 0.00006, // 60 µg in OFF grams
          extra: {'vitaminD2': 20, 'vitaminD3': 30},
          dataVersion: null,
          source: MealSourceDBO.off,
        ),
      );
      expect(fixed.nutriments.vitaminD100, closeTo(10, 1e-9));
      expect(fixed.dataVersion, 2);
    });

    test('favourite and recipe ingredient rows clear the same way', () {
      final fav = OffMicronutrientRepair.repairFavourite(
        FavouriteMealDBO(
          meal: _meal(
            vitaminD100: 60,
            extra: {'vitaminD2': 20, 'vitaminD3': 30},
          ),
          addedAt: DateTime(2026, 12, 1),
        ),
      );
      expect(fav.meal.nutriments.vitaminD100, 10);

      final recipe = OffMicronutrientRepair.repairRecipe(
        RecipeDBO(
          id: 'r1',
          name: 'R',
          description: null,
          ingredients: [
            RecipeIngredientDBO(
              snapshotMeal: _meal(
                vitaminD100: 60,
                extra: {'vitaminD2': 20, 'vitaminD3': 30},
              ),
              amount: 100,
              unit: 'g',
              convertedAmountG: 100,
            ),
          ],
          totalWeightG: 100,
          aggregatedNutrimentsPer100: MealNutrimentsDBO(
            energyKcal100: 100,
            carbohydrates100: 0,
            fat100: 0,
            proteins100: 0,
            sugars100: 0,
            saturatedFat100: 0,
            fiber100: 0,
            vitaminD100: 60,
            extraNutrients100: {'vitaminD2': 20, 'vitaminD3': 30},
          ),
          createdAt: DateTime(2026, 12, 1),
          updatedAt: DateTime(2026, 12, 1),
          servingsCount: 1,
          tags: null,
          imagePath: null,
        ),
      );
      expect(recipe.ingredients.single.snapshotMeal.nutriments.vitaminD100, 10);
      // Aggregate recomputed from cleared ingredients: remainder
      // 10 with the split in extra, judged 60 once.
      expect(recipe.aggregatedNutrimentsPer100.vitaminD100, 10);
    });
  });
}
