// fix19: vitamin D IU save round-trip (edit screen raw-text
// bypass stored 10000 IU as 10000 µg -> parent 10250) and
// weekly-cumulative candidate warning prior-week load race.
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_groups_form.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';

MealEntity _meal({Map<String, double>? extra, List<String>? estimatedIds}) =>
    MealEntity(
      code: null,
      name: 'test',
      brands: null,
      url: null,
      mealQuantity: '100',
      mealUnit: 'g',
      servingQuantity: null,
      servingUnit: null,
      servingSize: null,
      source: MealSourceEntity.custom,
      nutriments: MealNutrimentsEntity(
        energyKcal100: 100,
        carbohydrates100: 10,
        fat100: 1,
        proteins100: 5,
        sugars100: 1,
        saturatedFat100: 0.5,
        fiber100: 1,
        extraNutrients100: extra,
        estimatedNutrientIds: estimatedIds,
      ),
    );

void main() {
  group('vitamin D IU canonical storage', () {
    test('10000 IU D3 reads back 250 µg, parent counted once', () {
      final controllers = createNutrientControllers(null);
      nutrientEntryUnits['vitaminD3'] = 'IU';
      controllers['vitaminD3']!.text = '10000';
      controllers['vitaminD']!.text = '250';
      final values = readNutrientControllers(controllers);
      expect(values['vitaminD3'], closeTo(250, 0.001));
      // Parent total == split -> remainder null, never 250+10000.
      expect(values['vitaminD'], isNull);
      disposeNutrientControllers(controllers);
    });

    test('400 IU = 10 µg; D2 IU + D3 µg mix sums once', () {
      expect(
        nutrientEntryToCanonical('vitaminD3', 400, 'IU', 'µg'),
        closeTo(10, 0.001),
      );
      final controllers = createNutrientControllers(null);
      nutrientEntryUnits['vitaminD2'] = 'IU';
      controllers['vitaminD2']!.text = '200'; // 5 µg
      controllers['vitaminD3']!.text = '15'; // µg
      controllers['vitaminD']!.text = '20';
      final values = readNutrientControllers(controllers);
      expect(values['vitaminD2'], closeTo(5, 0.001));
      expect(values['vitaminD3'], closeTo(15, 0.001));
      expect(values['vitaminD'], isNull);
      disposeNutrientControllers(controllers);
    });

    test('vitamin A preformed IU converts 0.3 µg RE', () {
      expect(
        nutrientEntryToCanonical('vitaminAPreformed', 1000, 'IU', 'µg RE'),
        closeTo(300, 0.001),
      );
    });

    test('edit screen converts entry units before save (source guard)', () {
      final src = File(
        'lib/features/edit_meal/presentation/edit_meal_screen.dart',
      ).readAsStringSync();
      expect(src, contains('nutrientEntryToCanonical'));
      expect(src, contains('nutrientEntryUnits[id]'));
    });
  });

  group('weekly candidate warning', () {
    test('85 measured prior + 8 estimated candidate warns with split', () {
      final day = DateTime(2026, 12, 28);
      final warnings = ulWarningsForCandidate(
        todayIntakes: const [],
        candidate: _meal(
          extra: {'methylmercury': 8},
          estimatedIds: ['methylmercury'],
        ),
        candidateGrams: 100,
        candidateIsSupplement: false,
        priorWeekIntakes: [
          IntakeEntity(
            id: 'p1',
            unit: 'g',
            amount: 100,
            type: IntakeTypeEntity.lunch,
            meal: _meal(extra: {'methylmercury': 85}),
            dateTime: day.subtract(const Duration(days: 1)),
          ),
        ],
        day: day,
        bodyWeightKg: 70,
      );
      final w = warnings.firstWhere((w) => w.nutrientId == 'methylmercury');
      expect(w.measuredTotal, closeTo(85, 0.001));
      expect(w.estimateTotal, closeTo(8, 0.001));
      expect(
        w.text(const Locale('zh'), isSupplement: false),
        contains('实测85.0+估算8.0'),
      );
    });

    test('prior week loads with the day, not beside (source guard)', () {
      final src = File(
        'lib/features/add_meal/presentation/widgets/ul_warning_lines.dart',
      ).readAsStringSync();
      expect(src, contains('final priorWeek = await loadUlPriorWeekIntakes'));
      expect(src, isNot(contains('loadUlPriorWeekIntakes(day).then')));
    });
  });

  test('BUILD stamp is fix19', () {
    expect(AppConst.buildTag, '20261227-17.fix22');
  });
}
