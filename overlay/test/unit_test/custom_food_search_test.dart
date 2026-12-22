import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';

MealEntity _meal({
  required String name,
  String? code,
  String? brands,
  MealSourceEntity source = MealSourceEntity.custom,
  double? fat,
}) => MealEntity(
  code: code,
  name: name,
  brands: brands,
  url: null,
  mealQuantity: '100',
  mealUnit: 'g',
  servingQuantity: null,
  servingUnit: null,
  servingSize: null,
  nutriments: MealNutrimentsEntity(
    energyKcal100: 143,
    carbohydrates100: 0.72,
    fat100: fat,
    proteins100: 12.56,
    sugars100: null,
    saturatedFat100: null,
    fiber100: null,
  ),
  source: source,
);

void main() {
  // GY 2026-12-22: manually supplemented egg named "Huevos" (el granjero)
  // did not appear when searching 鸡蛋 — not lost, just unmatched.
  test('custom Huevos answers a 鸡蛋 search via library aliases', () {
    final huevos = _meal(
      name: 'Huevos',
      code: '8437000261452',
      brands: 'el granjero',
      fat: 9.51,
    );
    expect(mealMatchesFoodQuery(huevos, '鸡蛋'), isTrue);
    expect(mealMatchesFoodQuery(huevos, 'huevos'), isTrue);
    expect(mealMatchesFoodQuery(huevos, '牛奶'), isFalse);
  });

  test('own custom food ranks above library and remote results', () {
    final huevos = _meal(name: 'Huevos', code: '8437000261452', fat: 9.51);
    final library = searchLocalFoodLibrary('鸡蛋');
    expect(library, isNotEmpty);
    final remote = _meal(
      name: '鸡蛋',
      code: '999',
      source: MealSourceEntity.off,
      fat: 10,
    );
    final merged = ownMealsFirst(
      candidates: [remote, huevos],
      library: library,
    );
    expect(merged.first.name, 'Huevos');
    // Library entries follow, remote last; no duplicates.
    expect(merged.where((m) => m.name == 'Huevos').length, 1);
    expect(merged.last.name, '鸡蛋');
  });
}
