import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/food_library.dart';
import 'package:opennutritracker/core/utils/calc/precision_display.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';

void main() {
  group('fix26.82 CIQUAL ingest invariants', () {
    test('387 entries, 339 Ciqual-matched, 48 USDA-only', () {
      expect(foodLibraryPhaseA.length, 387);
      expect(
        foodLibraryPhaseA.where((e) => e.ciqualCode != null).length,
        339,
      );
      expect(
        foodLibraryPhaseA.where((e) => e.ciqualCode == null).length,
        48,
      );
      // Supervision ruling: smoked paprika retains USDA (no same-code
      // flattening with plain paprika).
      final smoked = foodLibraryPhaseA.firstWhere((e) => e.nameZh == '烟熏甜椒粉');
      expect(smoked.ciqualCode, isNull);
      final winterMelon = foodLibraryPhaseA.firstWhere((e) => e.nameZh == '冬瓜');
      expect(winterMelon.ciqualCode, isNull);
    });

    test('per-nutrient source key set equals value key set', () {
      const redline = {
        'selenium', 'iodine', 'folateDFE', 'vitaminK2', 'alcohol',
        'caffeine', 'addedSugars', 'sugars', 'monounsaturatedFat',
        'polyunsaturatedFat', 'chloride', 'water',
      };
      for (final e in foodLibraryPhaseA) {
        expect(e.nutrientSources.keys.toSet(),
            e.nutrientsPer100g.keys.toSet(),
            reason: e.nameZh);
        expect(e.ciqualKeys.intersection(e.derivedKeys), isEmpty,
            reason: e.nameZh);
        expect(
          e.ciqualKeys.union(e.derivedKeys),
          everyElement(isIn(e.nutrientsPer100g.keys)),
          reason: e.nameZh,
        );
        if (e.ciqualCode == null) {
          expect(e.ciqualKeys, isEmpty, reason: e.nameZh);
          expect(e.derivedKeys, isEmpty, reason: e.nameZh);
        } else {
          expect(e.ciqualNameFr, isNotEmpty, reason: e.nameZh);
          expect(e.ciqualKeys.union(e.derivedKeys), isNotEmpty,
              reason: e.nameZh);
        }
        expect(e.nutrientsPer100g.keys.toSet().intersection(redline),
            isEmpty,
            reason: e.nameZh);
        for (final v in e.nutrientsPer100g.values) {
          expect(v.isFinite && v >= 0, isTrue, reason: e.nameZh);
        }
      }
    });

    test('spinach: Ciqual energy, derived carbs, USDA vitamin C', () {
      final spinach = matchFoodLibrary('菠菜（生）')!;
      expect(spinach.ciqualCode, '20059');
      expect(spinach.ciqualNameFr, 'Épinard, cru');
      expect(spinach.nutrientsPer100g['energy'], 33.3);
      expect(spinach.sourceOf('energy'), NutrientSource.ciqual2025);
      // carbohydrates = Glucides + Fibres (synthesised, labelled).
      expect(spinach.nutrientsPer100g['carbohydrates'], 5.66);
      expect(
          spinach.sourceOf('carbohydrates'), NutrientSource.ciqualDerived);
      // Ciqual has no choline column: USDA value kept and labelled.
      expect(spinach.nutrientsPer100g['choline'], 19.3);
      expect(spinach.sourceOf('choline'), NutrientSource.usdaSrLegacy);
    });

    test('estimate detail labels carry the per-nutrient source', () {
      final intake = IntakeEntity(
        id: 't',
        unit: 'g',
        amount: 100,
        type: IntakeTypeEntity.breakfast,
        dateTime: DateTime(2027, 1, 2, 8),
        meal: MealEntity(
          code: null,
          name: '菠菜（生）',
          url: null,
          mealQuantity: null,
          mealUnit: 'g',
          servingQuantity: null,
          servingUnit: null,
          servingSize: null,
          source: MealSourceEntity.custom,
          nutriments: const MealNutrimentsEntity(
            energyKcal100: 33,
            carbohydrates100: 5.7,
            fat100: 0.4,
            proteins100: 2.9,
            sugars100: null,
            saturatedFat100: null,
            fiber100: null,
          ),
        ),
      );
      final est = budgetEstimatesFromIntakes([intake]);
      final choline = est['choline']!.details.single;
      expect(choline.sourceLabel, '食物库·USDA SR Legacy');
      final fibre = est['fibre']!.details.single;
      expect(fibre.sourceLabel, '食物库·Ciqual 2025');
      expect(fibre.matchedEntry, contains('Ciqual #20059'));
    });

    test('paste: 0.014 is a decimal, 1,500 still thousands', () {
      final label = parseNutritionLabelPaste(
        '测试每100g：α-亚麻酸0.014g，钠1,500mg',
      );
      expect(label.extraNutrients100['alphaLinolenicAcid'], 0.014);
      expect(label.sodiumMg100, 1500);
    });

    test('attribution claims Ciqual 2025 with licence and DOI', () {
      final joined = foodDataAttributionLines.join('\n');
      expect(joined, contains('ANSES Ciqual 2025'));
      expect(joined, contains('Etalab 2.0'));
      expect(joined, contains('10.57745/RDMHWY'));
      expect(joined, isNot(contains('no Ciqual values')));
    });
  });
}
