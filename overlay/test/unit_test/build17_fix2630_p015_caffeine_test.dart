// fix26.30 row15 P1-A21 caffeine: every import entry counts
// caffeineMg, same-meal cumulative wording states the cumulative
// (not the portion alone), day 400 / single 200, fluoride safe
// level, soft-reference switch gates soft rows only.
import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/json_meal_importer.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';
import 'package:opennutritracker/features/settings/domain/competitor_csv_import.dart';
import 'package:opennutritracker/features/settings/domain/custom_food_text_import.dart';

MealEntity _meal(String name, Map<String, double> extra) => MealEntity(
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
  nutriments: MealNutrimentsEntity(
    energyKcal100: 10,
    carbohydrates100: 0,
    fat100: 0,
    proteins100: 0,
    sugars100: 0,
    saturatedFat100: 0,
    fiber100: 0,
    extraNutrients100: extra,
  ),
);

IntakeEntity _intake(MealEntity m, IntakeTypeEntity t) => IntakeEntity(
  id: 'x-${m.name}',
  unit: 'g',
  amount: 100,
  type: t,
  dateTime: DateTime(2026, 12, 29, 12),
  meal: m,
);

void main() {
  test('BUILD stamp fix26.30', () {
    expect(AppConst.buildTag, '20261227-17.fix26.30');
  });

  test('all import entries count caffeine', () {
    // Paste text + paste JSON.
    expect(
      parseNutritionLabelPaste('Cafeína 120 mg').extraNutrients100['caffeine'],
      120,
    );
    expect(
      parseNutritionLabelPaste(
        '{"name":"c","per100":{"energyKcal":10,"caffeineMg":120}}',
      ).extraNutrients100['caffeine'],
      120,
    );
    // Settings JSON import, portion total back-projected.
    final j = JsonMealImporter.parse(
      '[{"name":"c","kcal":10,"protein":0,"carbs":0,"fat":0,'
      '"amount":50,"caffeineMg":60}]',
    );
    expect(budgetRecordFromIntake(j.intakes.single).amounts['caffeine'], 60);
    // Custom-food JSON + line format.
    expect(
      parseCustomFoodText(
        '[{"name":"c","kcal":10,"caffeineMg":120}]',
      ).meals.single.nutriments.extraNutrients100?['caffeine'],
      120,
    );
    expect(
      parseCustomFoodText(
        'Coffee: 10 kcal | caffeine 120mg',
      ).meals.single.nutriments.extraNutrients100?['caffeine'],
      120,
    );
    expect(
      parseCustomFoodText(
        '咖啡: 10 kcal | 咖啡因 120mg',
      ).meals.single.nutriments.extraNutrients100?['caffeine'],
      120,
    );
    // Competitor CSV, mg and g headers.
    expect(
      parseCompetitorCsv(
        'Date,Meal,Calories,Caffeine (mg)\n2026-12-29,Snack,10,120\n',
      ).entries.single.nutriments.extraNutrients100?['caffeine'],
      120,
    );
    expect(
      parseCompetitorCsv(
        'Date,Meal,Calories,Caffeine (g)\n2026-12-29,Snack,10,0.12\n',
      ).entries.single.nutriments.extraNutrients100?['caffeine'],
      closeTo(120, 0.001),
    );
  });

  test('same-meal cumulative wording states cumulative 240', () {
    final warnings = ulWarningsForCandidates(
      todayIntakes: [_intake(_meal('old', {'caffeine': 120}), IntakeTypeEntity.snack)],
      candidates: [
        (meal: _meal('cand', {'caffeine': 120}), grams: 100.0, isSupplement: false),
      ],
      day: DateTime(2026, 12, 29),
    );
    final w = warnings.firstWhere(
      (w) => w.state == UlWarningState.caffeineSingleDose,
    );
    final zh = w.text(const Locale('zh'), isSupplement: false);
    expect(zh, contains('240'));
    expect(zh, isNot(contains('本份咖啡因约 120 mg，高于')));
    expect(
      w.text(const Locale('es'), isSupplement: false),
      contains('240'),
    );
    expect(
      w.text(const Locale('en'), isSupplement: false),
      contains('240'),
    );
  });

  test('single 230 warns, day 450 crosses 400', () {
    final single = ulWarningsForCandidates(
      todayIntakes: const [],
      candidates: [
        (meal: _meal('big', {'caffeine': 230}), grams: 100.0, isSupplement: false),
      ],
      day: DateTime(2026, 12, 29),
    );
    expect(
      single.any((w) => w.state == UlWarningState.caffeineSingleDose),
      isTrue,
    );
    final day = ulWarningsForCandidates(
      todayIntakes: [_intake(_meal('a', {'caffeine': 300}), IntakeTypeEntity.breakfast)],
      candidates: [
        (meal: _meal('b', {'caffeine': 150}), grams: 100.0, isSupplement: false),
      ],
      day: DateTime(2026, 12, 29),
    );
    expect(
      day.firstWhere((w) => w.nutrientId == 'caffeine').state,
      UlWarningState.crosses,
    );
  });

  test('fluoride safe level wording, not UL', () {
    final warnings = ulWarningsForCandidates(
      todayIntakes: [_intake(_meal('tea', {'fluoride': 3}), IntakeTypeEntity.snack)],
      candidates: [
        (meal: _meal('tea2', {'fluoride': 1}), grams: 100.0, isSupplement: false),
      ],
      day: DateTime(2026, 12, 29),
    );
    final w = warnings.firstWhere((w) => w.nutrientId == 'fluoride');
    expect(w.text(const Locale('zh'), isSupplement: false), contains('安全'));
  });
}
