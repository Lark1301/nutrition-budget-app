import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/data/dto/off/off_product_nutriments_dto.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';

IntakeEntity intake(MealNutrimentsEntity nutriments, {double amount = 200}) {
  return IntakeEntity(
    id: 'test',
    unit: 'g',
    amount: amount,
    type: IntakeTypeEntity.breakfast,
    dateTime: DateTime(2026, 12, 19, 8),
    meal: MealEntity(
      code: 'x',
      name: 'test food',
      url: null,
      mealQuantity: null,
      mealUnit: 'g',
      servingQuantity: null,
      servingUnit: null,
      servingSize: null,
      source: MealSourceEntity.off,
      nutriments: nutriments,
    ),
  );
}

MealNutrimentsEntity nutriments({
  double? sodium100,
  double? salt100,
  double? sugars100,
  double? vitaminA100,
  double? cholesterol100,
}) {
  return MealNutrimentsEntity(
    energyKcal100: 200,
    carbohydrates100: 20,
    fat100: 10,
    proteins100: 5,
    sugars100: sugars100,
    saturatedFat100: 3,
    fiber100: 2,
    sodium100: sodium100,
    salt100: salt100,
    vitaminA100: vitaminA100,
    cholesterol100: cholesterol100,
  );
}

void main() {
  group('budgetRecordFromIntake', () {
    test('scales per-100g values by amount', () {
      final r = budgetRecordFromIntake(intake(nutriments(sodium100: 400)));
      expect(r.amounts['energy'], 400);
      expect(r.amounts['protein'], 10);
      expect(r.amounts['sodium'], 800);
      expect(r.source, IntakeSource.food);
    });

    test('derives sodium from EU label salt when sodium missing', () {
      // 200g at 1.25g salt/100g = 2.5g salt = 1000mg sodium.
      final r = budgetRecordFromIntake(intake(nutriments(salt100: 1.25)));
      expect(r.amounts['salt'], 2.5);
      expect(r.amounts['sodium'], closeTo(1000, 1e-9));
    });

    test('prefers reported sodium over salt conversion', () {
      final r = budgetRecordFromIntake(
        intake(nutriments(sodium100: 400, salt100: 9)),
      );
      expect(r.amounts['sodium'], 800);
    });

    test('missing nutrients stay absent, never zero', () {
      final r = budgetRecordFromIntake(intake(nutriments()));
      expect(r.amounts.containsKey('sodium'), isFalse);
      expect(r.amounts.containsKey('calcium'), isFalse);
    });

    test('total sugars are not mapped to added sugars', () {
      final r = budgetRecordFromIntake(intake(nutriments(sugars100: 12)));
      expect(r.amounts.containsKey('addedSugars'), isFalse);
    });

    test('vitamin A RAE is not mapped to preformed vitamin A', () {
      final r = budgetRecordFromIntake(intake(nutriments(vitaminA100: 800)));
      expect(r.amounts.containsKey('vitaminAPreformed'), isFalse);
    });
  });

  group('OFF salt_100g DTO', () {
    test('parses salt_100g and entity carries it in grams', () {
      final dto = OFFProductNutrimentsDTO.fromJson({
        'energy-kcal_100g': 200,
        'carbohydrates_100g': 20,
        'fat_100g': 10,
        'proteins_100g': 5,
        'sugars_100g': 2,
        'saturated-fat_100g': 3,
        'fiber_100g': 2,
        'salt_100g': 1.25,
      });
      expect(dto.salt_100g, 1.25);
      final entity = MealNutrimentsEntity.fromOffNutriments(dto);
      expect(entity.salt100, 1.25);
      expect(entity.sodium100, isNull);
    });
  });

  group('engine integration through adapter', () {
    test('daily sodium budget verdict from adapted records', () {
      // 200g at 1500mg sodium/100g = 3000mg > 2000mg daily cap.
      final records = budgetRecordsFromIntakes([
        intake(nutriments(sodium100: 1500)),
      ]);
      final levels = BudgetEngine.evaluateDay(
        defaultDailyLevelDefinitions,
        records,
        DateTime(2026, 12, 19),
        bodyWeightKg: 70,
      );
      final sodium = levels
          .expand((l) => l.nutrients)
          .firstWhere((n) => n.nutrientId == 'sodium');
      expect(sodium.status, BudgetStatus.over);
      expect(sodium.pureUpperLimit, isTrue);
      expect(budgetStatusLabelZh(sodium), '超上限');
    });

    test('lower-is-better label never says safe', () {
      final levels = BudgetEngine.evaluateDay(
        defaultDailyLevelDefinitions,
        budgetRecordsFromIntakes([intake(nutriments(cholesterol100: 50))]),
        DateTime(2026, 12, 19),
        bodyWeightKg: 70,
      );
      final cholesterol = levels
          .expand((l) => l.nutrients)
          .firstWhere((n) => n.nutrientId == 'cholesterol');
      expect(cholesterol.upperLimitKind, UpperLimitKind.lowerIsBetter);
      expect(budgetStatusLabelZh(cholesterol), contains('越低越好'));
      expect(budgetStatusLabelZh(cholesterol), isNot(contains('安全')));
    });
  });

  group('budgetEstimatesFromIntakes', () {
    test('added sugars estimated from total sugars, separate from measured', () {
      final est = budgetEstimatesFromIntakes([intake(nutriments(sugars100: 10))]);
      // unknown type ratio 0.5, 200g -> 10g estimated
      expect(est['addedSugars']!.total, closeTo(10, 1e-9));
      expect(est['addedSugars']!.records, 1);
      // measured record still has no addedSugars
      expect(budgetRecordFromIntake(intake(nutriments(sugars100: 10)))
          .amounts.containsKey('addedSugars'), isFalse);
    });
    test('saturated fat estimated only when label omits it', () {
      final withSat = budgetEstimatesFromIntakes([intake(nutriments())]);
      expect(withSat.containsKey('saturatedFat'), isFalse);
    });
  });
}
