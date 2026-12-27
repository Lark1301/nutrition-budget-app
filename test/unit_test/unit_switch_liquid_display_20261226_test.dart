import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/quantity_unit_converter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/trends/presentation/bloc/trends_live_totals.dart';

// GY 2026-12-26 batch A (audit items one/five/six): unit switching
// converts the number, liquids read ml everywhere, and the trends
// stacked-bar composition only contains recorded days.
void main() {
  group('unit switch conversion (canonical grams)', () {
    test('200 g -> 7.05 oz -> back within 1 g', () {
      final oz = convertQuantityBetweenUnits(200, 'g', 'oz')!;
      expect(formatQuantityForUnit(oz, 'oz'), '7.05');
      final back = convertQuantityBetweenUnits(
        double.parse(formatQuantityForUnit(oz, 'oz')),
        'oz',
        'g',
      )!;
      expect((back - 200).abs(), lessThanOrEqualTo(1));
      expect(formatQuantityForUnit(back, 'g'), '200');
    });

    test('250 ml -> 0.25 l -> 250 ml', () {
      final l = convertQuantityBetweenUnits(250, 'ml', 'l')!;
      expect(formatQuantityForUnit(l, 'l'), '0.25');
      expect(convertQuantityBetweenUnits(0.25, 'l', 'ml'), 250);
    });

    test('500 g -> 500 ml is a density estimate, g->oz is exact', () {
      expect(convertQuantityBetweenUnits(500, 'g', 'ml'), 500);
      expect(isDensityEstimateConversion('g', 'ml'), isTrue);
      expect(isDensityEstimateConversion('g', 'oz'), isFalse);
      expect(isDensityEstimateConversion('ml', 'l'), isFalse);
      expect(isDensityEstimateConversion('ml', 'fl.oz'), isFalse);
      expect(isDensityEstimateConversion('oz', 'ml'), isTrue);
    });

    test('serving/piece convert by gram weight, unknown stays null', () {
      expect(
        convertQuantityBetweenUnits(2, 'piece', 'g', pieceGrams: 50),
        100,
      );
      expect(
        convertQuantityBetweenUnits(100, 'g', 'serving', servingGrams: 30),
        closeTo(3.33, 0.01),
      );
      expect(convertQuantityBetweenUnits(1, 'serving', 'g'), isNull);
      expect(convertQuantityBetweenUnits(1, 'slice', 'g'), isNull);
    });
  });

  group('liquid display rule (one source for every surface)', () {
    test('gram-based milk reads ml with estimate label', () {
      final d = liquidAmountDisplay(
        storedUnit: 'g',
        mealUnit: 'g',
        name: '全脂牛奶',
      );
      expect(d?.unit, 'ml');
      expect(d?.densityEstimated, isTrue);
      expect(
        intakeAmountLabel(
          amount: 250,
          storedUnit: 'g',
          mealUnit: 'g',
          name: '全脂牛奶',
        ),
        '250ml（估算）',
      );
    });

    test('record already in ml reads ml, no estimate label', () {
      expect(
        intakeAmountLabel(
          amount: 250,
          storedUnit: 'ml',
          mealUnit: 'ml',
          name: '全脂牛奶',
        ),
        '250ml',
      );
    });

    test('exclusions and solids stay grams', () {
      for (final name in ['切达奶酪', '奶粉', '原味酸奶（全脂）', '鸡胸肉（生）']) {
        expect(
          liquidAmountDisplay(storedUnit: 'g', mealUnit: 'g', name: name),
          isNull,
          reason: name,
        );
        expect(
          intakeAmountLabel(
            amount: 100,
            storedUnit: 'g',
            mealUnit: 'g',
            name: name,
          ),
          '100g',
          reason: name,
        );
      }
    });
  });

  group('dailyEnergyComposition (stacked bars)', () {
    IntakeEntity intake(DateTime day, {Map<String, double>? extra}) =>
        IntakeEntity(
          id: 'x',
          unit: 'g',
          amount: 100,
          type: IntakeTypeEntity.breakfast,
          dateTime: day,
          meal: MealEntity(
            code: 'x',
            name: 'food',
            url: null,
            mealQuantity: null,
            mealUnit: 'g',
            servingQuantity: null,
            servingUnit: null,
            servingSize: null,
            source: MealSourceEntity.off,
            nutriments: MealNutrimentsEntity(
              energyKcal100: 170,
              carbohydrates100: 10,
              fat100: 10,
              proteins100: 10,
              sugars100: 0,
              saturatedFat100: 0,
              fiber100: 0,
              extraNutrients100: extra,
            ),
          ),
        );

    test('segments at 4/4/9/7, missing day absent (gap, not zero)', () {
      final byDay = dailyEnergyComposition(
        intakes: [
          intake(DateTime(2026, 12, 26, 8), extra: const {'alcohol': 10}),
        ],
        dayStartOffsetMinutes: 0,
      );
      final today = byDay[DateTime(2026, 12, 26)]!;
      expect(today.proteinKcal, 40);
      expect(today.carbsKcal, 40);
      expect(today.fatKcal, 90);
      expect(today.alcoholKcal, 70);
      expect(byDay.containsKey(DateTime(2026, 12, 25)), isFalse);
    });
  });
}
