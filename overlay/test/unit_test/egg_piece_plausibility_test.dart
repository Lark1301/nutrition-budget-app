import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/nutrient_plausibility.dart';
import 'package:opennutritracker/features/add_meal/util/portion_unit.dart';
import 'package:opennutritracker/features/meal_detail/util/meal_quantity_converter.dart';

MealEntity _egg({double? servingQuantity}) => MealEntity(
  code: '8437000261452',
  name: 'Huevos',
  url: null,
  mealQuantity: '100',
  mealUnit: 'g',
  servingQuantity: servingQuantity,
  servingUnit: 'g',
  servingSize: null,
  source: MealSourceEntity.off,
  nutriments: const MealNutrimentsEntity(
    energyKcal100: 143,
    carbohydrates100: 0.7,
    fat100: 9.5,
    proteins100: 12.6,
    sugars100: 0.4,
    saturatedFat100: 3.1,
    fiber100: 0,
  ),
);

void main() {
  group('all eggs by the piece (2026-12-22)', () {
    test('scanned egg with serving data: 2 pieces = 100 g', () {
      expect(convertQuantityToBaseUnit(2, 'piece', _egg(servingQuantity: 53)), 100);
    });
    test('egg without serving data: 1 piece = 50 g', () {
      expect(convertQuantityToBaseUnit(1, 'piece', _egg()), 50);
    });
    test('grams unchanged', () {
      expect(convertQuantityToBaseUnit(120, 'g', _egg()), 120);
    });
    test('piece stored as grams', () {
      expect(storedBaseUnit('piece'), 'g');
    });
  });

  group('impossible per-100g values (2026-12-22)', () {
    test('fat 156.3 g/100g flagged', () {
      const n = MealNutrimentsEntity(energyKcal100: 143, carbohydrates100: 0.7, fat100: 156.3, proteins100: 12.6, sugars100: 0.4, saturatedFat100: 3.1, fiber100: 0);
      final v = impossiblePer100Violations(n);
      expect(v.length, 1);
      expect(v.first, contains('脂肪'));
      expect(v.first, contains('不可能值'));
    });
    test('normal egg values not flagged', () {
      expect(impossiblePer100Violations(_egg().nutriments), isEmpty);
    });
    test('exactly 100 g is allowed (pure fat/sugar)', () {
      expect(isImpossiblePer100(100, 'g'), isFalse);
      expect(isImpossiblePer100(100.1, 'g'), isTrue);
    });
    test('mg and µg thresholds are 100 g equivalents', () {
      expect(isImpossiblePer100(100000, 'mg'), isFalse);
      expect(isImpossiblePer100(100001, 'mg'), isTrue);
      expect(isImpossiblePer100(100000001, 'µg'), isTrue);
      expect(isImpossiblePer100(7150, 'mg'), isFalse);
    });
    test('extra nutrients checked in canonical unit', () {
      const n = MealNutrimentsEntity(
        energyKcal100: 100, carbohydrates100: 10, fat100: 1, proteins100: 1,
        sugars100: 1, saturatedFat100: 0, fiber100: 0,
        extraNutrients100: {'addedSugars': 120, 'vitaminK2': 30},
      );
      final v = impossiblePer100Violations(n);
      expect(v.length, 1);
      expect(v.first, contains('添加糖'));
    });
  });
}
