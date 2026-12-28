import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';

void main() {
  group('nutrient field catalog', () {
    test('covers every budget nutrientId with its canonical unit', () {
      final byId = {for (final def in nutrientFieldCatalog) def.id: def};
      // Derived rows (adapter-synthesised, no entry field):
      // supplementalDha from dha/epa, vitaminATotalRE from
      // preformed + beta-carotene/6 (fix24).
      const derived = {'supplementalDha', 'vitaminATotalRE'};
      for (final entry in NutrientUnits.canonical.entries) {
        if (derived.contains(entry.key)) continue;
        expect(byId, contains(entry.key), reason: entry.key);
        expect(byId[entry.key]!.unit, entry.value, reason: entry.key);
      }
    });

    test('K1/K2 and D2/D3 are separate fields; groups are populated', () {
      final ids = nutrientFieldCatalog.map((def) => def.id).toSet();
      expect(ids, containsAll(['vitaminK1', 'vitaminK2']));
      expect(ids, containsAll(['vitaminD2', 'vitaminD3', 'vitaminD']));
      for (final group in NutrientFieldGroup.values) {
        expect(
          nutrientFieldCatalog.where((def) => def.group == group),
          isNotEmpty,
          reason: group.name,
        );
      }
      // No duplicate ids.
      expect(ids.length, nutrientFieldCatalog.length);
    });

    test('legacy fields use entity slots, the rest extraNutrients100', () {
      final entity = nutrimentsFromNutrientValues({
        'energy': 100,
        'protein': 10,
        'sodium': 400,
        'vitaminK2': 200,
        'vitaminD3': 50,
        'vitaminB1': 1.1,
        'iodine': 150,
      });
      expect(entity.energyKcal100, 100);
      expect(entity.proteins100, 10);
      expect(entity.sodium100, 400);
      // P1-01: the printed label value is kept as-is; salt is derived
      // for display/counting only, never synthesized into storage.
      expect(entity.salt100, isNull);
      expect(entity.extraNutrients100, {
        'vitaminK2': 200.0,
        'vitaminD3': 50.0,
        'vitaminB1': 1.1,
        'iodine': 150.0,
      });
      // vitaminD storage = unspecified remainder only; D3 counted
      // once by the adapter (parent auto-sum, no double count).
      expect(entity.vitaminD100, isNull);
    });

    test('round trip preserves legacy and extra values', () {
      const original = MealNutrimentsEntity(
        energyKcal100: 65,
        carbohydrates100: 4.8,
        fat100: 3.6,
        proteins100: 3.2,
        sugars100: 4.8,
        saturatedFat100: 2.3,
        fiber100: 0,
        calcium100: 120,
        vitaminD100: 1.5,
        extraNutrients100: {'vitaminK2': 200, 'vitaminB2': 0.18},
      );
      final values = nutrientValuesFromEntity(original);
      expect(values['calcium'], 120);
      expect(values['vitaminK2'], 200);
      final rebuilt = nutrimentsFromNutrientValues(values, base: original);
      expect(rebuilt.calcium100, 120);
      expect(rebuilt.vitaminD100, 1.5);
      expect(rebuilt.extraNutrients100?['vitaminK2'], 200);
      expect(rebuilt.extraNutrients100?['vitaminB2'], 0.18);
    });

    test('blank catalog field clears extra, absent key preserves base', () {
      const base = MealNutrimentsEntity(
        energyKcal100: 0,
        carbohydrates100: 0,
        fat100: 0,
        proteins100: 0,
        sugars100: null,
        saturatedFat100: null,
        fiber100: null,
        extraNutrients100: {'vitaminK2': 200, 'futureNutrient': 7},
      );
      final cleared = nutrimentsFromNutrientValues({
        'vitaminK2': null,
      }, base: base);
      expect(cleared.extraNutrients100, {'futureNutrient': 7.0});
      final untouched = nutrimentsFromNutrientValues({}, base: base);
      expect(untouched.extraNutrients100?['vitaminK2'], 200);
    });
  });
}
