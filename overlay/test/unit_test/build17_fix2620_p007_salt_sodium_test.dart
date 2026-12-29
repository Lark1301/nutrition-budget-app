// fix26.20 row7 P1-A11 conflict: salt/sodium dual-label branches.
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/data/dbo/intake_dbo.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/csv_data_exporter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';

MealNutrimentsEntity _n({String? basis}) => MealNutrimentsEntity(
      energyKcal100: 100,
      carbohydrates100: null,
      fat100: null,
      proteins100: null,
      sugars100: null,
      saturatedFat100: null,
      fiber100: null,
      sodium100: 500,
      salt100: 1.0, // -> 400mg, conflicts with printed 500mg
      saltSodiumBasis: basis,
    );

IntakeEntity _intake(String? basis) => IntakeEntity(
      id: 'qa2620',
      unit: 'g',
      amount: 100,
      type: IntakeTypeEntity.breakfast,
      dateTime: DateTime(2026, 12, 29),
      meal: MealEntity(
        code: null,
        name: 'QA2620',
        brands: null,
        thumbnailImageUrl: null,
        mainImageUrl: null,
        url: null,
        mealQuantity: '100',
        mealUnit: 'g',
        servingQuantity: null,
        servingUnit: null,
        servingSize: null,
        source: MealSourceEntity.custom,
        nutriments: _n(basis: basis),
      ),
    );

void main() {
  group('fix26.20 row7 salt/sodium conflict', () {
    test('conflict detection tolerance', () {
      expect(SaltSodium.hasConflict(sodiumMg: 500, saltG: 1.0), isTrue);
      expect(SaltSodium.hasConflict(sodiumMg: 400, saltG: 1.0), isFalse);
      // label rounding: salt 1.0g -> 400, sodium 420 within tolerance
      expect(SaltSodium.hasConflict(sodiumMg: 420, saltG: 1.0), isFalse);
      expect(SaltSodium.hasConflict(sodiumMg: null, saltG: 1.0), isFalse);
      expect(SaltSodium.hasConflict(sodiumMg: 500, saltG: null), isFalse);
    });

    test('counting follows choice, never both', () {
      expect(
          SaltSodium.resolveSodiumMg(
              sodiumMg: 500, saltG: 1.0, basis: 'salt'),
          400);
      expect(
          SaltSodium.resolveSodiumMg(
              sodiumMg: 500, saltG: 1.0, basis: 'sodium'),
          500);
      // unresolved old record: sodium default, single count
      expect(SaltSodium.resolveSodiumMg(sodiumMg: 500, saltG: 1.0), 500);
      expect(SaltSodium.resolveSodiumMg(saltG: 1.0), 400);
      expect(SaltSodium.resolveSodiumMg(), isNull);
    });

    test('contribution note names both originals and choice state', () {
      String note(String? basis) => budgetMeasuredDetailsFromIntakes(
              [_intake(basis)], 'sodium', SourceScope.allSources)
          .details
          .single
          .basisLabel;
      expect(note('salt'), contains('按所选盐计'));
      expect(note('salt'), contains('盐原值 1.0g'));
      expect(note('sodium'), contains('按所选钠计'));
      expect(note(null), contains('尚未选择，暂按钠原值计'));
      expect(note(null), contains('钠 500mg'));
    });

    test('invalid/empty basis is unresolved everywhere', () {
      // CSV import of a third-party/old file with a junk basis cell
      // must not bypass the edit prompt or corrupt the formula note.
      final csv = CsvDataExporter.intakesToCsv(
          [IntakeDBO.fromIntakeEntity(_intake(''))]);
      final back = CsvDataExporter.parseIntakesFromCsv(csv).single;
      expect(back.meal.nutriments.saltSodiumBasis, isNull);
      final junk = csv.replaceAll('salt_sodium_basis', 'salt_sodium_basis');
      expect(junk, contains('salt_sodium_basis'));
      // contribution formula for empty basis counts sodium, says so
      final note = budgetMeasuredDetailsFromIntakes(
              [_intake('')], 'sodium', SourceScope.allSources)
          .details
          .single
          .basisLabel;
      expect(note, contains('尚未选择，暂按钠原值计'));
      expect(note, contains('钠 500mg'));
      expect(note, isNot(contains('÷ 2.5 换算钠 500mg')));
    });

    test('CSV export traceability: both originals + basis round-trip', () {
      for (final basis in ['salt', 'sodium', null]) {
        final csv = CsvDataExporter.intakesToCsv(
            [IntakeDBO.fromIntakeEntity(_intake(basis))]);
        expect(csv, contains('salt_sodium_basis'));
        final back = CsvDataExporter.parseIntakesFromCsv(csv).single;
        expect(back.meal.nutriments.salt100, 1.0);
        expect(back.meal.nutriments.sodium100, 500);
        expect(back.meal.nutriments.saltSodiumBasis, basis);
      }
    });

    test('form construction prunes stale basis when pair agrees', () {
      final agreed = nutrimentsFromNutrientValues(
        {'salt': 1.0, 'sodium': 400},
        saltSodiumBasis: 'salt',
      );
      expect(agreed.saltSodiumBasis, isNull);
      final conflict = nutrimentsFromNutrientValues(
        {'salt': 1.0, 'sodium': 500},
        saltSodiumBasis: 'salt',
      );
      expect(conflict.saltSodiumBasis, 'salt');
      expect(conflict.salt100, 1.0);
      expect(conflict.sodium100, 500);
    });
  });
}
