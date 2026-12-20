import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/barcode_validator.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/food_library.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';

IntakeEntity _intake(String name, MealNutrimentsEntity n, {double amount = 100}) {
  return IntakeEntity(
    id: 't',
    unit: 'g',
    amount: amount,
    type: IntakeTypeEntity.breakfast,
    dateTime: DateTime(2026, 12, 20, 8),
    meal: MealEntity(
      code: null,
      name: name,
      url: null,
      mealQuantity: null,
      mealUnit: 'g',
      servingQuantity: null,
      servingUnit: null,
      servingSize: null,
      source: MealSourceEntity.custom,
      nutriments: n,
    ),
  );
}

void main() {
  group('food library phase A', () {
    test('has 300-500 entries with trilingual names', () {
      expect(foodLibraryPhaseA.length, inInclusiveRange(300, 500));
      for (final e in foodLibraryPhaseA) {
        expect(e.nameZh, isNotEmpty);
        expect(e.nameEs, isNotEmpty);
        expect(e.nameEn, isNotEmpty);
        expect(e.nutrientsPer100g.length, greaterThanOrEqualTo(5));
      }
    });

    test('never estimates excluded nutrients', () {
      const excluded = {
        'selenium', 'iodine', 'folateDFE', 'caffeine', 'alcohol',
        'vitaminK2', 'addedSugars', 'methylmercury', 'cadmium',
        'inorganicArsenic', 'lead', 'acrylamide',
        'polycyclicAromaticHydrocarbons', 'nitrite', 'sulfite',
      };
      for (final e in foodLibraryPhaseA) {
        expect(e.nutrientsPer100g.keys.toSet().intersection(excluded), isEmpty,
            reason: e.nameZh);
      }
    });

    test('matches zh/es/en and raw vs cooked state', () {
      expect(matchFoodLibrary('菠菜（生）')?.nutrientsPer100g['vitaminC'], 28.1);
      expect(matchFoodLibrary('espinaca cocida')?.nameZh, '菠菜（熟）');
      expect(matchFoodLibrary('spinach, raw')?.nameZh, '菠菜（生）');
      expect(matchFoodLibrary('不存在的食物xyz'), isNull);
    });

    test('library fills missing micros as estimate only', () {
      // Milk label with macros only: B2/B12/calcium from library.
      final est = budgetEstimatesFromIntakes([
        _intake(
          '全脂牛奶',
          const MealNutrimentsEntity(
            energyKcal100: 61,
            proteins100: 3.15,
            fat100: 3.25,
            carbohydrates100: 4.8,
            sugars100: 4.8,
            saturatedFat100: 1.9,
            fiber100: 0,
          ),
          amount: 500,
        ),
      ]);
      expect(est['vitaminB12']!.total, closeTo(0.45 * 5, 0.01));
      expect(est['calcium']!.total, closeTo(113 * 5, 1));
      // Reported protein is measured, never re-estimated.
      expect(est.containsKey('protein'), isFalse);
    });

    test('label value wins over library', () {
      final est = budgetEstimatesFromIntakes([
        _intake(
          '菠菜（生）',
          const MealNutrimentsEntity(
            energyKcal100: 23,
            carbohydrates100: 3.6,
            fat100: 0.4,
            proteins100: 2.9,
            sugars100: 0.4,
            saturatedFat100: 0.1,
            fiber100: 2.2,
            vitaminC100: 10,
          ),
        ),
      ]);
      expect(est.containsKey('vitaminC'), isFalse);
    });
  });

  group('alphanumeric barcode (feedback 22)', () {
    test('accepts FNSKU and numeric EAN, rejects junk', () {
      expect(isBarcodeFormatValid('X001CH8WAX'), isTrue);
      expect(isBarcodeFormatValid('5056128126660'), isTrue);
      expect(isBarcodeFormatValid('8411477916121'), isTrue);
      expect(isBarcodeFormatValid('ab'), isFalse);
      expect(isBarcodeFormatValid('X001 CH8WAX'), isFalse);
    });
  });
}
