// fix26.25 row11 P1-A13/A14 supplement/fortified full branches.
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/data/dbo/intake_dbo.dart';
import 'package:opennutritracker/core/utils/csv_data_exporter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_groups_form.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';

IntakeEntity _intake(
  String name, {
  double amount = 100,
  IntakeTypeEntity type = IntakeTypeEntity.breakfast,
  MealNutrimentsEntity? nutriments,
}) => IntakeEntity(
  id: 'x$name',
  unit: 'g',
  amount: amount,
  type: type,
  dateTime: DateTime(2027, 1, 6, 12),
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
    nutriments: nutriments ?? const MealNutrimentsEntity(energyKcal100: 100, carbohydrates100: 10, fat100: 1, proteins100: 5, sugars100: 1, saturatedFat100: 0.5, fiber100: 1),
  ),
);

MealNutrimentsEntity _mg(double total, {double? fortified}) =>
    MealNutrimentsEntity(
      energyKcal100: 100,
      carbohydrates100: 10,
      fat100: 1,
      proteins100: 5,
      sugars100: 1,
      saturatedFat100: 0.5,
      fiber100: 1,
      magnesium100: total,
      extraNutrients100: fortified == null
          ? null
          : {'fortifiedAmount:magnesium': fortified},
    );

double _scoped(List<IntakeEntity> intakes, SourceScope scope) =>
    budgetRecordsFromIntakes(intakes)
        .where(
          (r) => switch (scope) {
            SourceScope.allSources => true,
            SourceScope.foodOnly => r.source != IntakeSource.supplement,
            SourceScope.supplementOnly =>
              r.source == IntakeSource.supplement,
            SourceScope.supplementAndFortified =>
              r.source != IntakeSource.food,
          },
        )
        .fold(0.0, (a, r) => a + (r.amounts['magnesium'] ?? 0));

void main() {
  test('magnesium multi-case: natural/supplement/fortified counted once', () {
    final intakes = [
      _intake('天然食物', nutriments: _mg(320)),
      _intake(
        '镁片',
        type: IntakeTypeEntity.supplement,
        nutriments: _mg(200),
      ),
      _intake('强化谷物', nutriments: _mg(60)),
      // Plain food whose label declares 250 of its 300mg fortified.
      _intake('谷物棒', nutriments: _mg(300, fortified: 250)),
    ];
    // All sources: 320+200+60+300, fortified part never double.
    expect(_scoped(intakes, SourceScope.allSources), 880);
    // Supplement+fortified cap scope: 200 + 60 + 250.
    expect(_scoped(intakes, SourceScope.supplementAndFortified), 510);
    // Food side (non-supplement): 320+60+300.
    expect(_scoped(intakes, SourceScope.foodOnly), 680);
    expect(_scoped(intakes, SourceScope.supplementOnly), 200);
  });

  test('fortified part clamps to total, scales with portion', () {
    final over = [_intake('谷物棒', nutriments: _mg(100, fortified: 250))];
    expect(_scoped(over, SourceScope.allSources), 100);
    expect(_scoped(over, SourceScope.supplementAndFortified), 100);
    final half = [
      _intake('谷物棒', amount: 50, nutriments: _mg(300, fortified: 250)),
    ];
    expect(_scoped(half, SourceScope.allSources), 150);
    expect(_scoped(half, SourceScope.supplementAndFortified), 125);
  });

  test('measured details match judged scope incl. fortified part', () {
    final intakes = [
      _intake('天然食物', nutriments: _mg(320)),
      _intake('谷物棒', nutriments: _mg(300, fortified: 250)),
    ];
    final cap = budgetMeasuredDetailsFromIntakes(
      intakes,
      'magnesium',
      SourceScope.supplementAndFortified,
    );
    expect(cap.total, 250);
    expect(cap.details.single.basisLabel, contains('强化'));
    final all = budgetMeasuredDetailsFromIntakes(
      intakes,
      'magnesium',
      SourceScope.allSources,
    );
    expect(all.total, 620);
  });

  test('manual form has independent fortified-amount field round-trip', () {
    final controllers = createNutrientControllers(null);
    addTearDown(() => disposeNutrientControllers(controllers));
    expect(controllers.containsKey('fortifiedAmount:magnesium'), isTrue);
    controllers['magnesium']!.text = '300';
    controllers['fortifiedAmount:magnesium']!.text = '250';
    final values = readNutrientControllers(controllers);
    final built = nutrimentsFromNutrientValues(values);
    expect(built.magnesium100, 300);
    expect(built.extraNutrients100?['fortifiedAmount:magnesium'], 250);
    // Reopen: field refills, resave keeps it.
    fillNutrientControllers(controllers, built);
    expect(controllers['fortifiedAmount:magnesium']!.text, '250.0');
    final rebuilt = nutrimentsFromNutrientValues(
      readNutrientControllers(controllers),
      base: built,
    );
    expect(rebuilt.extraNutrients100?['fortifiedAmount:magnesium'], 250);
    // Clearing the field clears the declaration (no stale part).
    controllers['fortifiedAmount:magnesium']!.text = '';
    final cleared = nutrimentsFromNutrientValues(
      readNutrientControllers(controllers),
      base: built,
    );
    expect(
      cleared.extraNutrients100?.containsKey('fortifiedAmount:magnesium') ??
          false,
      isFalse,
    );
  });

  test('paste and CSV keep fortified declaration', () {
    final parsed = parseNutritionLabelPaste(
      '{"name":"bar","per100":{"energyKcal":100,"magnesium":300,'
      '"fortifiedAmount:magnesium":250}}',
    );
    expect(parsed.extraNutrients100['fortifiedAmount:magnesium'], 250);
    final intake = _intake('谷物棒', nutriments: _mg(300, fortified: 250));
    final csv = CsvDataExporter.intakesToCsv([IntakeDBO.fromIntakeEntity(intake)]);
    expect(csv, contains('fortifiedAmount:magnesium'));
    final back = CsvDataExporter.parseIntakesFromCsv(csv);
    expect(
      back.single.meal.nutriments.extraNutrients100?['fortifiedAmount:magnesium'],
      250,
    );
  });
}
