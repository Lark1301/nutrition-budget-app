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
      // fix26.82: Ciqual 2025 milk values (B12 0.16 µg, calcium 119 mg
      // per 100 g) replace the USDA ones (0.45 / 113).
      expect(est['vitaminB12']!.total, closeTo(0.16 * 5, 0.01));
      expect(est['calcium']!.total, closeTo(119 * 5, 1));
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

  group('estimate source details (2026-12-20)', () {
    test('library estimate carries food, matched entry, source, basis', () {
      final est = budgetEstimatesFromIntakes([
        _intake('菠菜（生）',
            const MealNutrimentsEntity(energyKcal100: 23, proteins100: 2.9, fat100: 0.4, carbohydrates100: 3.6, sugars100: 0.4, saturatedFat100: 0.1, fiber100: 2.2)),
      ]);
      final vitC = est['vitaminC']!;
      expect(vitC.details, isNotEmpty);
      final d = vitC.details.first;
      expect(d.foodName, '菠菜（生）');
      expect(d.amountLabel, '100g');
      expect(d.sourceLabel, contains('USDA'));
      expect(d.basisLabel, contains('每100g'));
      expect(d.value, closeTo(vitC.total, 0.001));
    });

    test('details sum to total and are sorted descending', () {
      final est = budgetEstimatesFromIntakes([
        _intake('菠菜（生）',
            const MealNutrimentsEntity(energyKcal100: 23, proteins100: 2.9, fat100: 0.4, carbohydrates100: 3.6, sugars100: 0.4, saturatedFat100: 0.1, fiber100: 2.2), amount: 50),
        _intake('全脂牛奶',
            const MealNutrimentsEntity(energyKcal100: 61, proteins100: 3.15, fat100: 3.25, carbohydrates100: 4.8, sugars100: 4.8, saturatedFat100: 1.9, fiber100: 0),
            amount: 500),
      ]);
      for (final e in est.values) {
        final sum = e.details.fold<double>(0, (a, d) => a + d.value);
        expect(sum, closeTo(e.total, 0.001));
        for (var i = 1; i < e.details.length; i++) {
          expect(e.details[i - 1].value, greaterThanOrEqualTo(e.details[i].value));
        }
      }
    });

    test('spice estimate labelled spice table', () {
      final est = budgetEstimatesFromIntakes([
        _intake('黑胡椒粉', const MealNutrimentsEntity(energyKcal100: 251, proteins100: 10, fat100: 3, carbohydrates100: 64, sugars100: 0.6, saturatedFat100: 1.4, fiber100: 25),
            amount: 2),
      ]);
      final k1 = est['vitaminK1'];
      expect(k1, isNotNull);
      expect(k1!.details.first.sourceLabel, contains('香料表'));
    });

    test('added sugar estimate labelled category ratio', () {
      final est = budgetEstimatesFromIntakes([
        _intake('可乐', const MealNutrimentsEntity(energyKcal100: 42, proteins100: 0, fat100: 0, carbohydrates100: 10.6, sugars100: 10.6, saturatedFat100: 0, fiber100: 0),
            amount: 330),
      ]);
      final d = est['addedSugars']!.details.first;
      expect(d.sourceLabel, '类别比例');
      expect(d.basisLabel, contains('总糖'));
    });
  });
}
