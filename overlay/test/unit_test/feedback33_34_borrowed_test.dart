import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/insights/borrowed_logic.dart';

IntakeEntity _intake(
  String name, {
  double amount = 100,
  IntakeTypeEntity type = IntakeTypeEntity.breakfast,
  DateTime? date,
  MealNutrimentsEntity? nutriments,
}) {
  return IntakeEntity(
    id: 't-$name-${date?.day ?? 21}-$amount',
    unit: 'g',
    amount: amount,
    type: type,
    dateTime: date ?? DateTime(2026, 12, 21, 8),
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
      nutriments: nutriments ?? MealNutrimentsEntity.empty(),
    ),
  );
}

void main() {
  group('feedback 34 scope filtering', () {
    final spinach = _intake('菠菜');
    final chickpea = _intake('鹰嘴豆');
    final centrum = _intake(
      '善存',
      amount: 1,
      type: IntakeTypeEntity.supplement,
      nutriments: const MealNutrimentsEntity(
        energyKcal100: null,
        carbohydrates100: null,
        fat100: null,
        proteins100: null,
        sugars100: null,
        saturatedFat100: null,
        fiber100: null,
        vitaminC100: 6000,
      ),
    );
    final all = [spinach, chickpea, centrum];

    test('supplement vitC estimate excludes spinach/chickpea food', () {
      final est = budgetEstimatesFromIntakes(
        all,
        scope: SourceScope.supplementOnly,
      )['vitaminC'];
      // Centrum vitC is label-measured, so supplement estimate is
      // absent/zero — crucially no food estimate leaks in.
      expect(est?.total ?? 0, 0);
      expect(
        est?.details.map((d) => d.foodName) ?? const [],
        isNot(contains('菠菜')),
      );
    });

    test('food-side vitC estimate excludes supplement, detail sums', () {
      final est = budgetEstimatesFromIntakes(
        all,
        scope: SourceScope.foodOnly,
      )['vitaminC']!;
      expect(est.total, greaterThan(0));
      expect(est.details.map((d) => d.foodName), isNot(contains('善存')));
      final sum = est.details.fold(0.0, (a, d) => a + d.value);
      expect(sum, closeTo(est.total, 1e-9));
    });

    test('non-supplement level rows are foodOnly (vitC), totals rows kept', () {
      for (final defs in [
        defaultDailyLevelDefinitions,
        defaultWeeklyLevelDefinitions,
      ]) {
        for (final level in defs) {
          for (final row in level.nutrients) {
            expect(
              scopeMatchesLevelName(level.name, row.scope),
              isTrue,
              reason: '${level.name} ${row.nutrientId} ${row.scope}',
            );
            if (level.name.startsWith('非补剂') && row.nutrientId == 'vitaminC') {
              expect(row.scope, SourceScope.foodOnly);
            }
          }
        }
      }
    });

    test('measured food-side excludes Centrum, supplement-side includes', () {
      final food = budgetMeasuredDetailsFromIntakes(
        all,
        'vitaminC',
        SourceScope.foodOnly,
      );
      expect(food.details.map((d) => d.foodName), isNot(contains('善存')));
      final supp = budgetMeasuredDetailsFromIntakes(
        all,
        'vitaminC',
        SourceScope.supplementOnly,
      );
      expect(supp.total, closeTo(60, 1e-9)); // 6000mg/100g x 1g
    });
  });

  group('borrowed features logic', () {
    test('frequent foods ranked by count, latest preserved', () {
      final intakes = [
        _intake('牛奶', date: DateTime(2026, 12, 20)),
        _intake('牛奶', amount: 500, date: DateTime(2026, 12, 21)),
        _intake('面包', date: DateTime(2026, 12, 21)),
      ];
      final freq = frequentFoods(intakes);
      expect(freq.first.latest.meal.name, '牛奶');
      expect(freq.first.count, 2);
      expect(freq.first.latest.amount, 500);
    });

    test('trend: missing days null, measured only', () {
      final intakes = [
        _intake(
          '牛奶',
          date: DateTime(2026, 12, 21),
          nutriments: MealNutrimentsEntity.empty().copyWith(energyKcal100: 60),
        ),
      ];
      final trend = dailyTrend(
        intakes,
        'energy',
        days: 7,
        anchor: DateTime(2026, 12, 21),
      );
      expect(trend.length, 7);
      expect(trend.last, closeTo(60, 1e-9));
      expect(trend.first, isNull);
    });

    test('CSV separates estimated ids column', () {
      final csv = intakesToCsv([
        _intake(
          '牛奶',
          nutriments: MealNutrimentsEntity.empty().copyWith(
            energyKcal100: 60,
            estimatedNutrientIds: ['potassium'],
          ),
        ),
      ]);
      expect(csv, contains('estimated_nutrients'));
      expect(csv, contains('potassium'));
      expect(csv.split('\n').length, 2);
    });

    test('portion estimate marks all nutrients estimated', () {
      final meal = mealWithAllNutrientsEstimated(_intake('米饭').meal);
      expect(meal.nutriments.isEstimated('energy'), isTrue);
      expect(portionReferences.first.amount, 200);
    });

    test('correction report text carries fields', () {
      final text = correctionReportText(
        foodName: '菠菜',
        nutrient: '维生素C',
        currentValue: '28.1mg',
        suggestedValue: '30mg',
        source: 'USDA',
      );
      expect(text, contains('菠菜'));
      expect(text, contains('USDA'));
    });
  });
}
