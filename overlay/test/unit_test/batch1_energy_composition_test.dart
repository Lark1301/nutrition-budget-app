import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/trends/presentation/bloc/trends_live_totals.dart';

// Batch 1 (GY 2026-12-25): trends stacked energy-composition bars.
// Conversion 4/4/9/7 kcal/g; missing day = no entry, never zero.
IntakeEntity _intake({
  required DateTime at,
  double amount = 100,
  double? protein100,
  double? carbs100,
  double? fat100,
  double? alcohol100,
}) => IntakeEntity(
  id: 'x${at.microsecondsSinceEpoch}',
  unit: 'g',
  amount: amount,
  type: IntakeTypeEntity.lunch,
  dateTime: at,
  meal: MealEntity(
    code: null,
    name: 'test',
    brands: null,
    url: null,
    mealQuantity: null,
    mealUnit: 'g',
    servingQuantity: null,
    servingUnit: 'g',
    servingSize: '',
    nutriments: MealNutrimentsEntity(
      energyKcal100: null,
      carbohydrates100: carbs100,
      fat100: fat100,
      proteins100: protein100,
      sugars100: null,
      saturatedFat100: null,
      fiber100: null,
      extraNutrients100: alcohol100 == null
          ? null
          : {'alcohol': alcohol100},
    ),
    source: MealSourceEntity.custom,
  ),
);

void main() {
  group('dailyEnergyComposition', () {
    test('converts grams at 4/4/9/7 and sums within a day', () {
      final out = dailyEnergyComposition(
        intakes: [
          // 200 g: protein 20 g, carbs 40 g, fat 10 g, alcohol 8 g
          _intake(
            at: DateTime(2026, 12, 24, 12),
            amount: 200,
            protein100: 10,
            carbs100: 20,
            fat100: 5,
            alcohol100: 4,
          ),
          // 100 g more protein 10 g the same day
          _intake(at: DateTime(2026, 12, 24, 19), protein100: 10),
        ],
        dayStartOffsetMinutes: 0,
      );
      final day = out[DateTime(2026, 12, 24)]!;
      expect(day.proteinKcal, 30 * 4);
      expect(day.carbsKcal, 40 * 4);
      expect(day.fatKcal, 10 * 9);
      expect(day.alcoholKcal, 8 * 7);
    });

    test('missing day has no entry; recorded zero-macro day is present', () {
      final out = dailyEnergyComposition(
        intakes: [_intake(at: DateTime(2026, 12, 24, 9))],
        dayStartOffsetMinutes: 0,
      );
      expect(out.containsKey(DateTime(2026, 12, 23)), isFalse);
      final day = out[DateTime(2026, 12, 24)]!;
      expect(day.proteinKcal + day.carbsKcal + day.fatKcal, 0);
      expect(day.alcoholKcal, 0);
    });

    test('negative / non-finite macro grams never stack negative', () {
      final out = dailyEnergyComposition(
        intakes: [
          _intake(
            at: DateTime(2026, 12, 24, 9),
            protein100: -5,
            fat100: double.nan,
          ),
        ],
        dayStartOffsetMinutes: 0,
      );
      final day = out[DateTime(2026, 12, 24)]!;
      expect(day.proteinKcal, 0);
      expect(day.fatKcal, 0);
    });
  });
}
