import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';

MealEntity _meal(String n) => MealEntity(
  code: null, name: n, brands: null, url: null, mealQuantity: '100',
  mealUnit: 'g', servingQuantity: null, servingUnit: null,
  servingSize: null, source: MealSourceEntity.custom,
  nutriments: MealNutrimentsEntity(
    energyKcal100: 10, carbohydrates100: 0, fat100: 0, proteins100: 0,
    sugars100: 0, saturatedFat100: 0, fiber100: 0,
    extraNutrients100: {'caffeine': 120},
  ),
);

void main() {
  test('BUILD fix26.31', () =>
      expect(AppConst.buildTag, '20261227-17.fix26.31'));

  for (final type in [
    IntakeTypeEntity.breakfast, IntakeTypeEntity.lunch,
    IntakeTypeEntity.dinner, IntakeTypeEntity.snack,
  ]) {
    test('same $type 120+120 warns cumulative 240', () {
      final warnings = ulWarningsForCandidates(
        todayIntakes: [
          IntakeEntity(id: 'old', unit: 'g', amount: 100, type: type,
              dateTime: DateTime(2026, 12, 29, 8), meal: _meal('old')),
        ],
        candidates: [(meal: _meal('cand'), grams: 100.0, isSupplement: false)],
        candidateType: type,
        day: DateTime(2026, 12, 29),
      );
      final w = warnings.firstWhere(
          (w) => w.state == UlWarningState.caffeineSingleDose);
      expect(w.caffeineMealCumulative, 240);
      expect(w.text(const Locale('zh'), isSupplement: false), contains('240'));
    });
  }

  test('different meal does not accumulate', () {
    final warnings = ulWarningsForCandidates(
      todayIntakes: [
        IntakeEntity(id: 'old', unit: 'g', amount: 100,
            type: IntakeTypeEntity.breakfast,
            dateTime: DateTime(2026, 12, 29, 8), meal: _meal('old')),
      ],
      candidates: [(meal: _meal('cand'), grams: 100.0, isSupplement: false)],
      candidateType: IntakeTypeEntity.lunch,
      day: DateTime(2026, 12, 29),
    );
    expect(warnings.any((w) => w.state == UlWarningState.caffeineSingleDose),
        isFalse);
  });
}
