import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/data/dbo/meal_nutriments_dbo.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/portion_unit.dart';
import 'package:opennutritracker/features/meal_detail/util/meal_quantity_converter.dart';

// Fix group A: supplement section, mineral-water fields, litre unit.
// Storage compatibility: new Hive fields are append-only nullable, so
// rows written before this change must read back unchanged.

MealEntity _meal(MealNutrimentsEntity nutriments, {String name = 'water'}) {
  return MealEntity(
    code: 'x',
    name: name,
    url: null,
    mealQuantity: null,
    mealUnit: 'ml',
    servingQuantity: null,
    servingUnit: null,
    servingSize: null,
    source: MealSourceEntity.custom,
    nutriments: nutriments,
  );
}

void main() {
  group('supplement intake type', () {
    test('counts 100% supplement-side without a name marker', () {
      final intake = IntakeEntity(
        id: 's1',
        unit: 'g',
        amount: 100,
        type: IntakeTypeEntity.supplement,
        dateTime: DateTime(2026, 12, 20, 9),
        meal: _meal(
          const MealNutrimentsEntity(
            energyKcal100: 0,
            carbohydrates100: null,
            fat100: null,
            proteins100: null,
            sugars100: null,
            saturatedFat100: null,
            fiber100: null,
            magnesium100: 200,
          ),
          name: 'magnesium tablet',
        ),
      );
      final record = budgetRecordFromIntake(intake);
      expect(record.source, IntakeSource.supplement);
      expect(record.amounts['magnesium'], 200);
      expect(record.amounts['energy'], 0);
    });
  });

  group('mineral-water fields', () {
    test('dry residue / bicarbonate / chloride accumulate per amount', () {
      // Label mg/L divided by 10 gives per-100ml; 1.5 L drunk.
      final intake = IntakeEntity(
        id: 'w1',
        unit: 'ml',
        amount: 1500,
        type: IntakeTypeEntity.snack,
        dateTime: DateTime(2026, 12, 20, 10),
        meal: _meal(
          const MealNutrimentsEntity(
            energyKcal100: 0,
            carbohydrates100: 0,
            fat100: 0,
            proteins100: 0,
            sugars100: null,
            saturatedFat100: null,
            fiber100: null,
            sodium100: 1.0, // 10 mg/L
            calcium100: 8.0, // 80 mg/L
            magnesium100: 2.6,
            potassium100: 0.1,
            dryResidue100: 32.0, // 320 mg/L
            bicarbonate100: 35.0,
            chloride100: 1.2,
          ),
        ),
      );
      final record = budgetRecordFromIntake(intake);
      expect(record.amounts['dryResidue'], closeTo(480, 1e-9));
      expect(record.amounts['bicarbonate'], closeTo(525, 1e-9));
      expect(record.amounts['chloride'], closeTo(18, 1e-9));
      expect(record.amounts['calcium'], closeTo(120, 1e-9));
      expect(record.amounts['sodium'], closeTo(15, 1e-9));
      // Sodium canonical: no separate salt accumulation.
      expect(record.amounts.containsKey('salt'), isFalse);
    });

    test('old nutriments JSON without the new fields reads as null', () {
      final dbo = MealNutrimentsDBO.fromJson(const {
        'energyKcal100': 0,
        'carbohydrates100': 0,
        'fat100': 0,
        'proteins100': 0,
        'sugars100': null,
        'saturatedFat100': null,
        'fiber100': null,
        'sodium100': 1.0,
      });
      expect(dbo.dryResidue100, isNull);
      expect(dbo.bicarbonate100, isNull);
      expect(dbo.chloride100, isNull);
      final entity = MealNutrimentsEntity.fromMealNutrimentsDBO(dbo);
      expect(entity.sodium100, 1.0);
      expect(entity.dryResidue100, isNull);
    });
  });

  group('litre unit', () {
    test('1 L converts to 1000 ml and stores as ml', () {
      final meal = _meal(MealNutrimentsEntity.empty());
      expect(convertQuantityToBaseUnit(1.5, 'l', meal), 1500);
      expect(convertQuantityToBaseUnit(250, 'ml', meal), 250);
      expect(convertQuantityToBaseUnit(250, 'g', meal), 250);
      expect(storedBaseUnit('l'), 'ml');
      expect(storedBaseUnit('ml'), 'ml');
      expect(storedBaseUnit('g'), 'g');
    });
  });
}
