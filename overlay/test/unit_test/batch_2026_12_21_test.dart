import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/meal_detail/util/meal_quantity_converter.dart';

IntakeEntity _intake(
  String name,
  MealNutrimentsEntity n, {
  double amount = 100,
  String unit = 'g',
  IntakeTypeEntity type = IntakeTypeEntity.breakfast,
}) {
  return IntakeEntity(
    id: 't-$name',
    unit: unit,
    amount: amount,
    type: type,
    dateTime: DateTime(2026, 12, 21, 8),
    meal: MealEntity(
      code: null,
      name: name,
      url: null,
      mealQuantity: null,
      mealUnit: unit,
      servingQuantity: null,
      servingUnit: null,
      servingSize: null,
      source: MealSourceEntity.custom,
      nutriments: n,
    ),
  );
}

MealEntity _meal(String name, MealNutrimentsEntity n) => MealEntity(
  code: null,
  name: name,
  url: null,
  mealQuantity: null,
  mealUnit: 'g',
  servingQuantity: null,
  servingUnit: null,
  servingSize: null,
  source: MealSourceEntity.off,
  nutriments: n,
);

void main() {
  group('local library search aliases (feedback 29)', () {
    test('huevo crudo / huevos crudo / huevos / crude all find egg', () {
      for (final q in ['huevo crudo', 'huevos crudo', 'huevos', 'huevo']) {
        final results = searchLocalFoodLibrary(q);
        expect(results, isNotEmpty, reason: q);
        expect(results.first.name, contains('鸡蛋'), reason: q);
      }
      // One-letter typo still surfaces the egg.
      expect(
        searchLocalFoodLibrary('huevos crude').map((m) => m.name),
        contains(contains('鸡蛋')),
      );
    });

    test('Chinese and English names match too', () {
      expect(searchLocalFoodLibrary('鸡蛋').first.name, contains('鸡蛋'));
      expect(searchLocalFoodLibrary('spinach').first.name, contains('菠菜'));
      expect(searchLocalFoodLibrary('espinaca').first.name, contains('菠菜'));
    });

    test('library values are declared estimates, never measured', () {
      final egg = searchLocalFoodLibrary('huevo crudo').first;
      expect(egg.nutriments.energyKcal100, greaterThan(100));
      expect(
        egg.nutriments.estimatedNutrientIds,
        containsAll(['energy', 'protein', 'potassium']),
      );
      final record = budgetRecordFromIntake(
        _intake(egg.name!, egg.nutriments, amount: 50),
      );
      expect(record.amounts.containsKey('protein'), isFalse);
      final estimates = budgetEstimatesFromIntakes([
        _intake(egg.name!, egg.nutriments, amount: 50),
      ]);
      expect(estimates['protein']!.total, greaterThan(0));
    });
  });

  group('empty entries (feedback 30)', () {
    const empty = MealNutrimentsEntity(
      energyKcal100: 0,
      carbohydrates100: 0,
      fat100: 0,
      proteins100: 0,
      sugars100: 0,
      saturatedFat100: 0,
      fiber100: 0,
    );
    const full = MealNutrimentsEntity(
      energyKcal100: 143,
      carbohydrates100: 0.7,
      fat100: 9.5,
      proteins100: 12.6,
      sugars100: 0.4,
      saturatedFat100: 3.1,
      fiber100: 0,
    );

    test('all-zero detected, complete not', () {
      expect(mealHasNoNutritionData(_meal('Huevos', empty)), isTrue);
      expect(mealHasNoNutritionData(_meal('鸡蛋', full)), isFalse);
    });

    test('complete entries rank before empty ones, stable', () {
      final ranked = rankCompleteMealsFirst([
        _meal('Huevos', empty),
        _meal('鸡蛋', full),
        _meal('Otro', empty),
      ]);
      expect(ranked.map((m) => m.name), ['鸡蛋', 'Huevos', 'Otro']);
    });
  });

  group('eggs by piece (feedback 31)', () {
    test('whole-egg detection excludes white/yolk/noodles', () {
      expect(isWholeEggFoodName('鸡蛋（生）'), isTrue);
      expect(isWholeEggFoodName('Huevos'), isTrue);
      expect(isWholeEggFoodName('huevo cocido'), isTrue);
      expect(isWholeEggFoodName('蛋清'), isFalse);
      expect(isWholeEggFoodName('鸡蛋面条'), isFalse);
      expect(isWholeEggFoodName('egg white'), isFalse);
    });

    test('library egg defaults to 1 piece = 50g serving', () {
      final egg = searchLocalFoodLibrary('huevo crudo').first;
      expect(egg.servingQuantity, eggPieceGrams);
      expect(egg.servingSize, contains('颗'));
      expect(convertQuantityToBaseUnit(2, 'serving', egg), 100);
      expect(convertQuantityToBaseUnit(80, 'g', egg), 80);
    });

    test('egg without serving data: serving counts pieces', () {
      const n = MealNutrimentsEntity(
        energyKcal100: 143,
        carbohydrates100: 0.7,
        fat100: 9.5,
        proteins100: 12.6,
        sugars100: 0.4,
        saturatedFat100: 3.1,
        fiber100: 0,
      );
      final egg = _meal('Huevos', n);
      expect(convertQuantityToBaseUnit(1, 'serving', egg), 50);
      expect(convertQuantityToBaseUnit(3, 'serving', egg), 150);
      // Grams stay grams: existing gram records keep their meaning.
      expect(convertQuantityToBaseUnit(1, 'g', egg), 1);
    });
  });

  group('measured source detail (feedback 32)', () {
    const milk = MealNutrimentsEntity(
      energyKcal100: 46,
      proteins100: 3.2,
      fat100: 1.6,
      carbohydrates100: 4.7,
      sugars100: 4.7,
      saturatedFat100: 1.1,
      fiber100: 0,
      potassium100: 150,
      calcium100: 120,
      estimatedNutrientIds: ['potassium'],
    );
    const bread = MealNutrimentsEntity(
      energyKcal100: 247,
      proteins100: 11.4,
      fat100: 3,
      carbohydrates100: 41,
      sugars100: 3,
      saturatedFat100: 0.6,
      fiber100: 6,
      calcium100: 30,
      salt100: 1.0,
    );

    test('detail sum equals measured total, estimates excluded', () {
      final intakes = [
        _intake('牛奶', milk, amount: 500, unit: 'ml'),
        _intake('全麦面包', bread, amount: 80),
      ];
      final calcium = budgetMeasuredDetailsFromIntakes(
        intakes,
        'calcium',
        SourceScope.allSources,
      );
      // 500ml x 120mg/100ml + 80g x 30mg/100g = 600 + 24.
      expect(calcium.total, closeTo(624, 1e-9));
      expect(
        calcium.details.fold(0.0, (s, d) => s + d.value),
        closeTo(calcium.total, 1e-9),
      );
      expect(calcium.details.first.sourceLabel, '标签实测');
      expect(calcium.details.first.basisLabel, contains('每100ml 120mg'));
      // Potassium is declared estimated on the milk: not measured.
      final potassium = budgetMeasuredDetailsFromIntakes(
        intakes,
        'potassium',
        SourceScope.allSources,
      );
      expect(potassium.details, isEmpty);
      expect(potassium.total, 0);
    });

    test('sodium detail converts from salt, scope filters', () {
      final intakes = [
        _intake('全麦面包', bread, amount: 80),
        _intake(
          '钙片',
          const MealNutrimentsEntity(
            energyKcal100: 0,
            carbohydrates100: 0,
            fat100: 0,
            proteins100: 0,
            sugars100: 0,
            saturatedFat100: 0,
            fiber100: 0,
            calcium100: 20000,
          ),
          amount: 1,
          type: IntakeTypeEntity.supplement,
        ),
      ];
      final sodium = budgetMeasuredDetailsFromIntakes(
        intakes,
        'sodium',
        SourceScope.allSources,
      );
      // 80g x 1.0g salt/100g = 0.8g salt = 320mg sodium.
      expect(sodium.total, closeTo(320, 1e-9));
      expect(sodium.details.single.basisLabel, contains('换算钠'));
      final foodCalcium = budgetMeasuredDetailsFromIntakes(
        intakes,
        'calcium',
        SourceScope.foodOnly,
      );
      expect(foodCalcium.total, closeTo(24, 1e-9));
      final supplementCalcium = budgetMeasuredDetailsFromIntakes(
        intakes,
        'calcium',
        SourceScope.supplementOnly,
      );
      expect(supplementCalcium.total, closeTo(200, 1e-9));
    });

    test('water detail uses water ratio plus quick water', () {
      final intakes = [_intake('牛奶', milk, amount: 500, unit: 'ml')];
      final water = budgetMeasuredDetailsFromIntakes(
        intakes,
        'water',
        SourceScope.allSources,
        quickWaterMl: 350,
      );
      expect(water.total, closeTo(785, 1e-9));
      expect(water.details.map((d) => d.foodName), contains('快速饮水'));
    });
  });
}
