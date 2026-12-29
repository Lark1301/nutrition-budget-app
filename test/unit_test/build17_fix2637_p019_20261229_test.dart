import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/nutrient_search.dart';
import 'package:opennutritracker/features/insights/borrowed_logic.dart';

IntakeEntity intake(String name, double amount, String unit, DateTime d,
        {double? energy}) =>
    IntakeEntity(
        id: '$name${d.day}',
        unit: unit,
        amount: amount,
        type: IntakeTypeEntity.breakfast,
        dateTime: d,
        meal: MealEntity(
            code: null,
            name: name,
            url: null,
            mealQuantity: '100',
            mealUnit: unit,
            servingQuantity: 100,
            servingUnit: unit,
            servingSize: '',
            nutriments: MealNutrimentsEntity(
                energyKcal100: energy,
                carbohydrates100: 10,
                fat100: 5,
                proteins100: 8,
                sugars100: null,
                saturatedFat100: null,
                fiber100: null),
            source: MealSourceEntity.custom));

void main() {
  test('beverage water ratio specific milks before generic milk', () {
    expect(beverageWaterRatio('soy milk'), 0.94);
    expect(beverageWaterRatio('coconut milk'), 0.90);
    expect(beverageWaterRatio('豆浆'), 0.94);
    expect(beverageWaterRatio('牛奶'), 0.87);
    expect(beverageWaterRatio('橄榄油'), 0);
  });
  test('daily trend respects day-start offset', () {
    // 02:00 on 29th belongs to logical 28th with 04:00 day start.
    final trend = dailyTrend(
        [intake('QA', 100, 'g', DateTime(2026, 12, 29, 2), energy: 100)],
        'energy',
        days: 2,
        anchor: DateTime(2026, 12, 29, 12),
        dayStartOffsetMinutes: 240);
    expect(trend, [100, null]);
  });
  test('whole egg choline density rank', () {
    final rows = libraryFoodsByNutrientDensity('choline');
    final egg = rows.indexWhere((r) => r.entry.nameZh == '鸡蛋（生）');
    expect(egg, 3); // 4th: coffee, yolk, beef liver, whole egg
    expect(rows[egg].per100Kcal, closeTo(205.5, 0.1));
    expect(rows[egg].per100g, 293.8);
  });
  test('csv water measured milk, egg moisture estimate separate', () {
    final csv = intakesToCsv([
      intake('牛奶', 500, 'ml', DateTime(2026, 12, 29, 8), energy: 60),
      intake('鸡蛋', 100, 'g', DateTime(2026, 12, 29, 9), energy: 143),
    ]);
    final lines = csv.split('\n');
    final header = lines.first.split(',');
    final waterIdx = header.indexOf('water');
    expect(lines[1].split(',')[waterIdx], '435.00');
    expect(lines[2].split(',')[waterIdx], '');
    expect(lines[2], contains('water=75.00'));
  });
  test('BUILD fix26.37 three places', () {
    for (final p in [
      'lib/core/utils/app_const.dart',
      'lib/features/diary/presentation/widgets/panel_compute_cache.dart',
      'web/index.html'
    ]) {
      expect(File(p).readAsStringSync(), contains('20261227-17.fix26.37'));
    }
  });
}
