import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/settings/domain/custom_food_text_import.dart';

IntakeEntity _intake(
  MealNutrimentsEntity nutriments, {
  String name = 'ZZ糖',
  double amount = 100,
}) => IntakeEntity(
  id: 'fix2678-$name-$amount',
  unit: 'g',
  amount: amount,
  type: IntakeTypeEntity.breakfast,
  dateTime: DateTime(2027, 1, 2, 12),
  meal: MealEntity(
    code: null,
    name: name,
    brands: null,
    url: null,
    mealQuantity: '100',
    mealUnit: 'g',
    servingQuantity: null,
    servingUnit: null,
    servingSize: null,
    source: MealSourceEntity.custom,
    nutriments: nutriments,
  ),
);

void main() {
  group('fix26.78 row10 reported free sugars paste mapping', () {
    test('Chinese free-sugars text is measured, not added-sugar alias', () {
      final parsed = parseNutritionLabelPaste(
        '名称：ZZ糖\n能量 200kcal\n糖 12g\n游离糖 10g\n添加糖 4g',
      );
      expect(parsed.sugars100, 12);
      expect(parsed.extraNutrients100['freeSugars'], 10);
      expect(parsed.extraNutrients100['addedSugars'], 4);

      final intake = _intake(parsed.toNutriments());
      final bound = freeSugarsLowerBoundFromIntakes([intake]);
      expect(bound.knownGrams, 10); // max(10, 4), never 14
      expect(bound.unknownRecords, 0);
      final record = budgetRecordFromIntake(intake);
      expect(record.amounts['addedSugars'], 10);
      expect(record.amounts.containsKey('freeSugars'), isFalse);
      expect(record.unknownNutrientIds.contains('addedSugars'), isFalse);
      expect(
        budgetEstimatesFromIntakes([intake]).containsKey('addedSugars'),
        isFalse,
      );
    });

    test('four-language text and JSON free-sugars keys parse', () {
      for (final text in [
        '遊離糖 10g',
        'free sugars 10g',
        'free sugar 10g',
        'azúcares libres 10g',
        'azúcar libre 10g',
      ]) {
        expect(
          parseNutritionLabelPaste(text).extraNutrients100['freeSugars'],
          10,
          reason: text,
        );
      }
      for (final json in [
        '{"name":"ZZ","per100":{"energyKcal":200,"sugars":12,"freeSugars":10}}',
        '{"name":"ZZ","per100":{"energyKcal":200,"sugars":12,"extra":{"freeSugars":10}}}',
        '{"name":"ZZ","per100":{"energyKcal":200,"sugars":12,"游离糖":10}}',
      ]) {
        expect(
          parseNutritionLabelPaste(json).extraNutrients100['freeSugars'],
          10,
          reason: json,
        );
      }
    });

    test('explicit category and reported free take max, fully known', () {
      final bound = freeSugarsLowerBoundFromIntakes([
        _intake(
          const MealNutrimentsEntity(
            energyKcal100: 50,
            carbohydrates100: 12,
            fat100: 0,
            proteins100: 0,
            sugars100: 12,
            saturatedFat100: 0,
            fiber100: 0,
            extraNutrients100: {'addedSugars': 4, 'freeSugars': 10},
          ),
          name: '橙汁',
        ),
      ]);
      expect(bound.knownGrams, 12);
      expect(bound.unknownRecords, 0);
    });

    test('declared-estimate free sugars stay estimate layer only', () {
      final parsed = parseNutritionLabelPaste(
        '{"name":"ZZ糖","per100":{"energyKcal":200,"sugars":12,'
        '"freeSugars":10},"estimatedNutrients":["freeSugars"]}',
      );
      final intake = _intake(parsed.toNutriments());
      expect(intake.meal.nutriments.isEstimated('freeSugars'), isTrue);
      expect(freeSugarsLowerBoundFromIntakes([intake]).knownGrams, 0);
      expect(freeSugarsLowerBoundFromIntakes([intake]).unknownRecords, 1);
      final estimates = budgetEstimatesFromIntakes([intake]);
      expect(estimates['addedSugars']!.total, 10);
      expect(estimates.containsKey('freeSugars'), isFalse);
    });

    test('line import keeps added/free apart from total sugar', () {
      final parsed = parseCustomFoodText(
        'ZZfood: 200 kcal | 糖 12g | 游离糖 10g | 添加糖 4g',
      );
      final meal = parsed.meals.single;
      expect(meal.nutriments.sugars100, 12);
      expect(meal.nutriments.extraNutrients100?['freeSugars'], 10);
      expect(meal.nutriments.extraNutrients100?['addedSugars'], 4);
      final onlyFree = parseCustomFoodText('ZZfood: 200 kcal | 游离糖 10g');
      expect(onlyFree.meals.single.nutriments.sugars100, isNull);
      expect(
        onlyFree.meals.single.nutriments.extraNutrients100?['freeSugars'],
        10,
      );
    });

    test('reported free zero is known zero, not unknown', () {
      final intake = _intake(
        const MealNutrimentsEntity(
          energyKcal100: 10,
          carbohydrates100: 5,
          fat100: 0,
          proteins100: 0,
          sugars100: 5,
          saturatedFat100: 0,
          fiber100: 0,
          extraNutrients100: {'freeSugars': 0},
        ),
        name: '牛奶',
      );
      final bound = freeSugarsLowerBoundFromIntakes([intake]);
      expect(bound.knownGrams, 0);
      expect(bound.unknownRecords, 0);
      expect(budgetRecordFromIntake(intake).amounts['addedSugars'], 0);
    });
  });
}
