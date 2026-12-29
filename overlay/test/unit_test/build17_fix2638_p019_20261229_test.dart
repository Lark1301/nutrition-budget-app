import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/insights/borrowed_logic.dart';

// Row19 residual (fix26.38): catalog plant milks logged by ml.
// Gram-based catalog liquids logged in ml get the whole entry marked
// estimated (density ~1, mealWithAllNutrientsEstimated incl. 'water'),
// so measured water is excluded AND the solid-moisture estimate was
// skipped for liquids — total water vanished (Workers 豆浆/椰奶
// unknown, no contribution). The estimate layer must carry
// liquidMl x beverageWaterRatio for such entries: 豆浆 94, 椰奶 90.
IntakeEntity catalogIntake(
  String name,
  String? brands,
  double amount,
  String unit, {
  bool wholeEntryEstimated = false,
}) => IntakeEntity(
  id: '$name$unit',
  unit: unit,
  amount: amount,
  type: IntakeTypeEntity.breakfast,
  dateTime: DateTime(2027, 2, 15, 8),
  meal: MealEntity(
    code: null,
    name: name,
    brands: brands,
    url: null,
    mealQuantity: '100',
    mealUnit: 'g',
    servingQuantity: null,
    servingUnit: null,
    servingSize: '',
    nutriments: MealNutrimentsEntity(
      energyKcal100: 54,
      carbohydrates100: 6.28,
      fat100: 1.75,
      proteins100: 3.27,
      sugars100: null,
      saturatedFat100: null,
      fiber100: null,
      estimatedNutrientIds: wholeEntryEstimated ? estimableNutrientIds : null,
    ),
    source: MealSourceEntity.custom,
  ),
);

void main() {
  test('catalog soy milk by ml: water estimate 94, not vanished', () {
    final i = catalogIntake(
      '豆浆',
      '本地食物库·bebida de soja（估算）',
      100,
      'ml',
      wholeEntryEstimated: true,
    );
    expect(
      budgetRecordFromIntake(i).amounts.containsKey('water'),
      isFalse,
      reason: 'density estimate never measured',
    );
    final est = budgetEstimatesFromIntakes([i])['water'];
    expect(est, isNotNull);
    expect(est!.total, closeTo(94, 0.001));
    expect(est.details.single.value, closeTo(94, 0.001));
  });
  test('catalog coconut milk by ml: water estimate 90', () {
    final i = catalogIntake(
      'Coconut Milk',
      'Freshona',
      100,
      'ml',
      wholeEntryEstimated: true,
    );
    final est = budgetEstimatesFromIntakes([i])['water'];
    expect(est, isNotNull);
    expect(est!.total, closeTo(90, 0.001));
  });
  test('all plant milks ratio, zh/en/es, before generic milk', () {
    expect(beverageWaterRatio('豆浆'), 0.94);
    expect(beverageWaterRatio('bebida de soja'), 0.94);
    expect(beverageWaterRatio('椰奶'), 0.90);
    expect(beverageWaterRatio('leche de coco'), 0.90);
    expect(beverageWaterRatio('燕麦奶'), 0.90);
    expect(beverageWaterRatio('bebida de avena'), 0.90);
    expect(beverageWaterRatio('杏仁奶'), 0.95);
    expect(beverageWaterRatio('almond milk'), 0.95);
    expect(beverageWaterRatio('bebida de almendras'), 0.95);
    expect(beverageWaterRatio('牛奶'), 0.87);
    expect(beverageWaterRatio('酱油'), isNot(0.94));
  });
  test('plant milks logged by g: moisture estimate aligned 94/90', () {
    final soy = catalogIntake('豆浆', '本地食物库·bebida de soja（估算）', 100, 'g');
    final coco = catalogIntake('Coconut Milk', 'Freshona', 100, 'g');
    expect(
      budgetEstimatesFromIntakes([soy])['water']!.total,
      closeTo(94, 0.001),
    );
    expect(
      budgetEstimatesFromIntakes([coco])['water']!.total,
      closeTo(90, 0.001),
    );
  });
  test('declared water value not double counted with liquid estimate', () {
    final i = IntakeEntity(
      id: 'declared-water',
      unit: 'ml',
      amount: 100,
      type: IntakeTypeEntity.breakfast,
      dateTime: DateTime(2027, 2, 15, 8),
      meal: MealEntity(
        code: null,
        name: '豆浆',
        url: null,
        mealQuantity: '100',
        mealUnit: 'g',
        servingQuantity: null,
        servingUnit: null,
        servingSize: '',
        nutriments: MealNutrimentsEntity(
          energyKcal100: 54,
          carbohydrates100: 6,
          fat100: 2,
          proteins100: 3,
          sugars100: null,
          saturatedFat100: null,
          fiber100: null,
          extraNutrients100: const {'water': 90},
          estimatedNutrientIds: const ['water'],
        ),
        source: MealSourceEntity.custom,
      ),
    );
    expect(budgetEstimatesFromIntakes([i])['water']!.total, closeTo(90, 0.001));
  });
  test('BUILD fix26.38 three places', () {
    for (final p in [
      'lib/core/utils/app_const.dart',
      'lib/features/diary/presentation/widgets/panel_compute_cache.dart',
      'web/index.html',
    ]) {
      expect(File(p).readAsStringSync(), contains('20261227-17.fix26.38'));
    }
  });
}
