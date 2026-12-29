// fix26.21 row7: paste salt/sodium retention + readable CSV columns.
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_groups_form.dart';
import 'package:opennutritracker/features/insights/borrowed_logic.dart';

void main() {
  group('fix26.21 row7 paste + readable CSV', () {
    test('paste pipe line keeps both salt and sodium originals', () {
      final parsed =
          parseNutritionLabelPaste('QA-fix2621-paste | sal 1g | sodio 500mg');
      expect(parsed.salt100, 1.0, reason: 'salt lost in paste parse');
      expect(parsed.sodiumMg100, 500, reason: 'sodium lost in paste parse');
      final n = parsed.toNutriments();
      expect(n.salt100, 1.0);
      expect(n.sodium100, 500);
    });

    test('paste -> form -> save -> reopen keeps both + basis', () {
      final parsed =
          parseNutritionLabelPaste('QA | sal 1g | sodio 500mg');
      final controllers = createNutrientControllers(null);
      fillNutrientControllers(controllers, parsed.toNutriments());
      expect(controllers['salt']!.text, isNotEmpty);
      expect(controllers['sodium']!.text, isNotEmpty);
      final saved = nutrimentsFromNutrientValues(
        readNutrientControllers(controllers),
        saltSodiumBasis: 'salt',
      );
      expect(saved.salt100, 1.0);
      expect(saved.sodium100, 500);
      expect(saved.saltSodiumBasis, 'salt');
      // reopen: refill from saved entity, read back unchanged
      fillNutrientControllers(controllers, saved);
      final reopened = nutrimentsFromNutrientValues(
        readNutrientControllers(controllers),
        saltSodiumBasis: saved.saltSodiumBasis,
      );
      expect(reopened.salt100, 1.0);
      expect(reopened.sodium100, 500);
      expect(reopened.saltSodiumBasis, 'salt');
      disposeNutrientControllers(controllers);
    });

    test('copyable insights CSV carries salt/sodium/basis columns', () {
      final intake = IntakeEntity(
        id: 'qa2621',
        unit: 'g',
        amount: 100,
        type: IntakeTypeEntity.breakfast,
        dateTime: DateTime(2026, 12, 29),
        meal: MealEntity(
          code: null,
          name: 'QA2621',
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
          nutriments: MealNutrimentsEntity(
            energyKcal100: 100,
            carbohydrates100: null,
            fat100: null,
            proteins100: null,
            sugars100: null,
            saturatedFat100: null,
            fiber100: null,
            sodium100: 500,
            salt100: 1.0,
            saltSodiumBasis: 'salt',
          ),
        ),
      );
      final csv = intakesToCsv([intake]);
      final header = csv.split('\n').first.split(',');
      expect(header, contains('salt_per_100g'));
      expect(header, contains('sodium_per_100g'));
      expect(header, contains('salt_sodium_basis'));
      final row = csv.split('\n')[1].split(',');
      expect(row[header.indexOf('salt_per_100g')], '1.00');
      expect(row[header.indexOf('sodium_per_100g')], '500.00');
      expect(row[header.indexOf('salt_sodium_basis')], 'salt');
    });
  });
}
