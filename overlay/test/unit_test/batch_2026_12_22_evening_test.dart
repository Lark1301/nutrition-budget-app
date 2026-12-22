import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/food_library.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_groups_form.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_info.dart';

IntakeEntity _intake(String name, MealNutrimentsEntity n) => IntakeEntity(
  id: 't-$name',
  unit: 'g',
  amount: 100,
  type: IntakeTypeEntity.breakfast,
  dateTime: DateTime(2026, 12, 22, 8),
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
    nutriments: n,
  ),
);

NutrientResult _result({
  String id = 'calcium',
  double total = 0,
  double? lower = 1000,
  double? upper,
  BudgetStrength? upperStrength,
  BudgetStatus status = BudgetStatus.belowTarget,
  UpperLimitKind kind = UpperLimitKind.bounded,
}) => NutrientResult(
  nutrientId: id,
  total: total,
  lowerBudget: lower,
  upperBudget: upper,
  lowerStrength: BudgetStrength.official,
  upperStrength: upperStrength,
  scope: SourceScope.allSources,
  pureUpperLimit: false,
  upperLimitKind: kind,
  referencePointBudget: null,
  status: status,
  missingRecords: 0,
  note: null,
);

void main() {
  group('keyword matching (2026-12-22)', () {
    test('全麦小面包 matches 全麦面包, 冷冻蓝莓 matches 蓝莓', () {
      expect(matchFoodLibrary('Lidl 全麦小面包')?.nameZh, '全麦面包');
      expect(matchFoodLibrary('冷冻蓝莓（250g装）')?.nameZh, '蓝莓');
    });
  });

  group('missing only when truly uncovered', () {
    test('estimate-covered record is not missing', () {
      final intakes = [
        _intake('冷冻蓝莓（250g装）', const MealNutrimentsEntity(energyKcal100: null, carbohydrates100: null, fat100: null, proteins100: null, sugars100: null, saturatedFat100: null, fiber100: null)),
      ];
      expect(
        budgetMissingDetailsFromIntakes(
          intakes,
          'vitaminB1',
          SourceScope.allSources,
        ),
        isEmpty,
      );
    });
    test('unmatched record is listed by name', () {
      final intakes = [_intake('神秘食物xyz', const MealNutrimentsEntity(energyKcal100: null, carbohydrates100: null, fat100: null, proteins100: null, sugars100: null, saturatedFat100: null, fiber100: null))];
      final missing = budgetMissingDetailsFromIntakes(
        intakes,
        'vitaminB1',
        SourceScope.allSources,
      );
      expect(missing.length, 1);
      expect(missing.first, contains('神秘食物xyz'));
    });
    test('never-estimated nutrient stays missing', () {
      final intakes = [_intake('菠菜', const MealNutrimentsEntity(energyKcal100: null, carbohydrates100: null, fat100: null, proteins100: null, sugars100: null, saturatedFat100: null, fiber100: null))];
      expect(
        budgetMissingDetailsFromIntakes(
          intakes,
          'selenium',
          SourceScope.allSources,
        ).length,
        1,
      );
    });
  });

  group('one colour one meaning', () {
    test('lower bands grey-blue / teal / green', () {
      expect(nutrientBarColor(_result(total: 250)), NutrientBarColors.farFromTarget);
      expect(nutrientBarColor(_result(total: 700)), NutrientBarColors.nearTarget);
      expect(nutrientBarColor(_result(total: 1000)), NutrientBarColors.reached);
    });
    test('alcohol any amount red, none green', () {
      expect(
        nutrientBarColor(_result(id: 'alcohol', total: 10, lower: null, kind: UpperLimitKind.lowerIsBetter, status: BudgetStatus.lowerIsBetter)),
        NutrientBarColors.alarm,
      );
      expect(
        nutrientBarColor(_result(id: 'alcohol', total: 0, lower: null, kind: UpperLimitKind.lowerIsBetter, status: BudgetStatus.lowerIsBetter)),
        NutrientBarColors.reached,
      );
    });
    test('protein soft cap deep orange, official over red', () {
      expect(
        nutrientBarColor(_result(id: 'protein', total: 200, upper: 116, upperStrength: BudgetStrength.softLimit, status: BudgetStatus.over)),
        NutrientBarColors.softCap,
      );
      expect(
        nutrientBarColor(_result(total: 3000, upper: 2500, upperStrength: BudgetStrength.official, status: BudgetStatus.over)),
        NutrientBarColors.alarm,
      );
    });
    test('no-upper-limit safe green', () {
      expect(
        nutrientBarColor(_result(id: 'vitaminB1', total: 5, lower: null, kind: UpperLimitKind.noUpperLimitSafe, status: BudgetStatus.noUpperLimitSafe)),
        NutrientBarColors.reached,
      );
    });
  });

  group('unit choice conversion', () {
    test('mg entry converts to canonical g', () {
      final controllers = createNutrientControllers(null);
      controllers['fat']!.text = '475.5';
      nutrientEntryUnits['fat'] = 'mg';
      final values = readNutrientControllers(controllers);
      expect(values['fat'], closeTo(0.4755, 1e-9));
      disposeNutrientControllers(controllers);
    });
    test('µg entry converts to canonical mg; l to ml', () {
      final controllers = createNutrientControllers(null);
      controllers['sodium']!.text = '2000000';
      nutrientEntryUnits['sodium'] = 'µg';
      controllers['water']!.text = '1.5';
      nutrientEntryUnits['water'] = 'l';
      final values = readNutrientControllers(controllers);
      expect(values['sodium'], closeTo(2000, 1e-9));
      expect(values['water'], closeTo(1500, 1e-9));
      disposeNutrientControllers(controllers);
    });
    test('selectable units by canonical unit', () {
      expect(selectableUnitsFor('g'), ['g', 'mg', 'µg']);
      expect(selectableUnitsFor('mL'), ['ml', 'l']);
      expect(selectableUnitsFor('kcal'), ['kcal', 'kJ']);
    });
  });

  group('egg piece scope', () {
    test('chicken egg by piece, other eggs by weight', () {
      expect(isWholeEggFoodName('鸡蛋'), isTrue);
      expect(isWholeEggFoodName('Huevos'), isTrue);
      expect(isWholeEggFoodName('鹅蛋'), isFalse);
      expect(isWholeEggFoodName('鸭蛋'), isFalse);
      expect(isWholeEggFoodName('鹌鹑蛋'), isFalse);
    });
  });

  group('nutrient info coverage', () {
    test('48 entries, aliases resolve, headline concise', () {
      expect(nutrientInfoById.length, 48);
      expect(nutrientInfoFor('vitaminAPreformed'), isNotNull);
      expect(nutrientInfoFor('folateDFE'), isNotNull);
      expect(nutrientInfoFor('alcohol')!.detailText, contains('来源：'));
      for (final info in nutrientInfoById.values) {
        expect(info.headline.length, lessThanOrEqualTo(40));
        expect(info.reference, isNotEmpty);
      }
    });
  });
}
