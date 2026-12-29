// fix26.39 row20 P1-M08/M09/M10/A26 phosphorus/copper/DHA:
// every import entry counts copperMg, T1 phosphate-additive
// placeholder judges total phosphorus only, copper ADI, DHA
// independent amount (per-source EPA/DHA<0.3 screening, supplement
// DHA separate, food DHA never in the专项), A26 no-weight /
// no-plan entries never borrow example values.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/data/dbo/intake_dbo.dart';
import 'package:opennutritracker/core/data/dbo/intake_type_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_dbo.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/domain/entity/recipe_ingredient_entity.dart';
import 'package:opennutritracker/core/domain/usecase/compute_recipe_nutrition_usecase.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/csv_data_exporter.dart';
import 'package:opennutritracker/core/utils/json_meal_importer.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';
import 'package:opennutritracker/features/settings/domain/competitor_csv_import.dart';
import 'package:opennutritracker/features/settings/domain/custom_food_text_import.dart';

MealEntity _meal(
  String name, {
  Map<String, double> extra = const {},
  double? phosphorus100,
  List<String>? estimated,
}) => MealEntity(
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
    phosphorus100: phosphorus100,
    extraNutrients100: extra.isEmpty ? null : extra,
    estimatedNutrientIds: estimated,
  ),
);

IntakeEntity _intake(
  MealEntity m, {
  IntakeTypeEntity type = IntakeTypeEntity.snack,
  double amount = 100,
}) => IntakeEntity(
  id: 'x-${m.name}-$type',
  unit: 'g',
  amount: amount,
  type: type,
  dateTime: DateTime(2026, 12, 30, 12),
  meal: m,
);

NutrientResult _row(
  List<LevelResult> levels,
  String ruleKeyPrefix,
) => levels
    .expand((l) => l.nutrients)
    .firstWhere((r) => r.ruleKey.startsWith(ruleKeyPrefix));

void main() {
  test('BUILD fix26.39 three places', () {
    expect(AppConst.buildTag, '20261227-17.fix26.39');
    for (final p in const [
      'lib/core/utils/app_const.dart',
      'lib/features/diary/presentation/widgets/panel_compute_cache.dart',
      'web/index.html',
    ]) {
      expect(File(p).readAsStringSync(), contains('20261227-17.fix26.39'));
    }
  });

  test('paste text and paste JSON count copper/DHA/EPA/phosphorus', () {
    final text = parseNutritionLabelPaste(
      '铜 1.2mg 磷 800mg DHA 500mg EPA 100mg',
    );
    expect(text.extraNutrients100['copper'], closeTo(1.2, 0.001));
    expect(text.extraNutrients100['dha'], 500);
    expect(text.extraNutrients100['epa'], 100);
    expect(text.phosphorusMg100, 800);
    final glued = parseNutritionLabelPaste('copperMg: 1.2 dhaMg: 500');
    expect(glued.extraNutrients100['copper'], closeTo(1.2, 0.001));
    expect(glued.extraNutrients100['dha'], 500);
    final json = parseNutritionLabelPaste(
      '{"name":"s","per100":{"energyKcal":10,"copperMg":1.2,'
      '"dhaMg":500,"epaMg":100,"phosphorusMg":800}}',
    );
    expect(json.extraNutrients100['copper'], closeTo(1.2, 0.001));
    expect(json.extraNutrients100['dha'], 500);
    expect(json.extraNutrients100['epa'], 100);
    expect(json.phosphorusMg100, 800);
  });

  test('settings JSON import counts copperMg and supplement DHA', () {
    final j = JsonMealImporter.parse(
      '[{"name":"fish oil","kcal":10,"protein":0,"carbs":0,"fat":0,'
      '"amount":50,"mealType":"supplement","copperMg":0.6,'
      '"dhaMg":250,"epaMg":50,"phosphorusMg":400}]',
    );
    final rec = budgetRecordFromIntake(j.intakes.single);
    expect(rec.amounts['copper'], closeTo(0.6, 0.001));
    expect(rec.amounts['phosphorus'], 400);
    // EPA/DHA = 0.2 < 0.3: supplement DHA专项 counts the DHA.
    expect(rec.amounts['supplementalDha'], 250);
  });

  test('custom-food JSON and line format count copper/DHA/EPA', () {
    final json = parseCustomFoodText(
      '[{"name":"s","kcal":10,"copperMg":1.2,"dhaMg":500,'
      '"epaMg":100,"phosphorusMg":800}]',
    ).meals.single;
    expect(json.nutriments.extraNutrients100?['copper'], closeTo(1.2, 0.001));
    expect(json.nutriments.extraNutrients100?['dha'], 500);
    expect(json.nutriments.extraNutrients100?['epa'], 100);
    expect(json.nutriments.phosphorus100, 800);

    final line = parseCustomFoodText(
      'Food: 10 kcal | copper 1.2mg | DHA 500mg | EPA 100mg | '
      'phosphorus 800mg',
    ).meals.single;
    expect(line.nutriments.extraNutrients100?['copper'], closeTo(1.2, 0.001));
    expect(line.nutriments.extraNutrients100?['dha'], 500);
    expect(line.nutriments.extraNutrients100?['epa'], 100);
    expect(line.nutriments.phosphorus100, 800);

    final zh = parseCustomFoodText(
      '食物: 10 kcal | 铜 1.2mg | 磷 800mg',
    ).meals.single;
    expect(zh.nutriments.extraNutrients100?['copper'], closeTo(1.2, 0.001));
    expect(zh.nutriments.phosphorus100, 800);
  });

  test('competitor CSV counts copper/DHA/phosphorus all header forms', () {
    final a = parseCompetitorCsv(
      'Date,Meal,Calories,Copper (mg),DHA (mg),EPA (mg),'
      'Phosphorus (mg)\n2026-12-30,Snack,10,1.2,500,100,800\n',
    ).entries.single;
    expect(a.nutriments.extraNutrients100?['copper'], closeTo(1.2, 0.001));
    expect(a.nutriments.extraNutrients100?['dha'], 500);
    expect(a.nutriments.extraNutrients100?['epa'], 100);
    expect(a.nutriments.phosphorus100, 800);

    // AI-export glued-unit headers, same convention as copperMg.
    final b = parseCompetitorCsv(
      'Date,Meal,Calories,copperMg,dhaMg,epaMg,phosphorusMg\n'
      '2026-12-30,Snack,10,1.2,500,100,800\n',
    ).entries.single;
    expect(b.nutriments.extraNutrients100?['copper'], closeTo(1.2, 0.001));
    expect(b.nutriments.extraNutrients100?['dha'], 500);
    expect(b.nutriments.extraNutrients100?['epa'], 100);
    expect(b.nutriments.phosphorus100, 800);

    final g = parseCompetitorCsv(
      'Date,Meal,Calories,Copper (g)\n2026-12-30,Snack,10,0.0012\n',
    ).entries.single;
    expect(g.nutriments.extraNutrients100?['copper'], closeTo(1.2, 0.001));
  });

  test('CSV export round-trip keeps copper/DHA/EPA/phosphorus', () {
    final meal = _meal(
      '【补剂】fish oil',
      extra: const {'copper': 1.2, 'dha': 500, 'epa': 100},
      phosphorus100: 800,
    );
    final dbo = IntakeDBO(
      id: 'rt-1',
      unit: 'g',
      amount: 100,
      type: IntakeTypeDBO.supplement,
      meal: MealDBO.fromMealEntity(meal),
      dateTime: DateTime.utc(2026, 12, 30, 12),
    );
    final back = CsvDataExporter.parseIntakesFromCsv(
      CsvDataExporter.intakesToCsv([dbo]),
    ).single;
    expect(back.meal.nutriments.phosphorus100, 800);
    expect(back.meal.nutriments.extraNutrients100?['copper'], 1.2);
    expect(back.meal.nutriments.extraNutrients100?['dha'], 500);
    expect(back.meal.nutriments.extraNutrients100?['epa'], 100);
  });

  test('manual form / quick-add catalog counts copper/DHA/phosphorus', () {
    // Quick-add and the manual form both read through
    // nutrimentsFromNutrientValues over the same catalog.
    final n = nutrimentsFromNutrientValues(const {
      'energy': 10,
      'copper': 1.2,
      'dha': 500,
      'epa': 100,
      'phosphorus': 800,
    });
    final rec = budgetRecordFromIntake(
      _intake(
        MealEntity(
          code: null,
          name: 'x',
          brands: null,
          url: null,
          mealQuantity: '100',
          mealUnit: 'g',
          servingQuantity: null,
          servingUnit: null,
          servingSize: null,
          source: MealSourceEntity.custom,
          nutriments: n,
        ),
        type: IntakeTypeEntity.supplement,
      ),
    );
    expect(rec.amounts['copper'], closeTo(1.2, 0.001));
    expect(rec.amounts['phosphorus'], 800);
    expect(rec.amounts['supplementalDha'], 500);
  });

  test('recipe aggregation keeps copper/DHA/EPA/phosphorus', () {
    final result = ComputeRecipeNutritionUseCase().compute([
      RecipeIngredientEntity(
        snapshotMeal: _meal(
          'a',
          extra: const {'copper': 2.4, 'dha': 1000, 'epa': 200},
          phosphorus100: 1600,
        ),
        amount: 50,
        unit: 'g',
        convertedAmountG: 50,
      ),
      RecipeIngredientEntity(
        snapshotMeal: _meal('b'),
        amount: 50,
        unit: 'g',
        convertedAmountG: 50,
      ),
    ]);
    expect(result.perHundredG.extraNutrients100?['copper'], closeTo(1.2, 0.001));
    expect(result.perHundredG.extraNutrients100?['dha'], 500);
    expect(result.perHundredG.extraNutrients100?['epa'], 100);
    expect(result.perHundredG.phosphorus100, 800);
  });

  test('DHA专项 screening: ratio, pending, food, pure-DHA', () {
    IntakeEntity supp(Map<String, double> extra) =>
        _intake(_meal('s', extra: extra), type: IntakeTypeEntity.supplement);
    // EPA/DHA 0.2 < 0.3 counts; exactly 0.3 does not (strict).
    expect(
      budgetRecordFromIntake(supp({'dha': 500, 'epa': 100}))
          .amounts['supplementalDha'],
      500,
    );
    expect(
      budgetRecordFromIntake(supp({'dha': 500, 'epa': 150}))
          .amounts['supplementalDha'],
      0,
    );
    // EPA unknown: 待核 mark, no counted amount.
    final pending = budgetRecordFromIntake(supp({'dha': 500}));
    expect(pending.amounts.containsKey('supplementalDha'), isFalse);
    expect(pending.unknownNutrientIds, contains('supplementalDha'));
    // Food-source DHA never enters the专项, EPA+DHA adequacy does.
    final food = budgetRecordFromIntake(
      _intake(_meal('salmon', extra: const {'dha': 500, 'epa': 100})),
    );
    expect(food.amounts.containsKey('supplementalDha'), isFalse);
    expect(food.amounts['omega3EpaDha'], 600);
    // Pure-DHA declaration counts without EPA.
    expect(
      budgetRecordFromIntake(supp({'dha': 500, 'pureDha': 1}))
          .amounts['supplementalDha'],
      500,
    );
  });

  test('T1 placeholder judges total P only; copper ADI; A26 no weight', () {
    final day = DateTime(2026, 12, 30);
    final records = budgetRecordsFromIntakes([
      _intake(
        _meal('a', extra: const {'copper': 1.2}, phosphorus100: 800),
      ),
    ]);
    final withWeight = BudgetEngine.evaluateDay(
      defaultDailyLevelDefinitions,
      records,
      day,
      bodyWeightKg: 70,
    );
    final phosphates = _row(withWeight, 'phosphates-adi@');
    expect(phosphates.nutrientId, 'phosphorus');
    expect(phosphates.total, 800);
    expect(phosphates.upperBudget, 2800); // 40mg/kg x 70kg, total P
    expect(budgetNutrientNamesZh['phosphatesAdditives'],
        '磷酸盐添加剂（尚未评估）');
    final copper = _row(withWeight, 'copper-adi@');
    expect(copper.total, closeTo(1.2, 0.001));
    expect(copper.upperBudget, closeTo(4.9, 0.001)); // 0.07 x 70

    // A26: no weight -> per-kg rows pause, never borrow an example
    // weight; totals still accumulate, verdict is not ok/over.
    final noWeight = BudgetEngine.evaluateDay(
      defaultDailyLevelDefinitions,
      records,
      day,
    );
    for (final prefix in ['phosphates-adi@', 'copper-adi@']) {
      final r = _row(noWeight, prefix);
      expect(r.upperBudget, isNull, reason: prefix);
      expect(r.status, BudgetStatus.incompleteData, reason: prefix);
      expect(r.total, greaterThan(0), reason: prefix);
    }
    // A26 no plan: reference energy is the labelled 2000 fallback,
    // not personal, and percent rows still resolve.
    final anyRow = _row(noWeight, 'copper-adi@');
    expect(anyRow.referenceEnergyKcal, 2000);
    expect(anyRow.referenceEnergyIsPersonal, isFalse);
  });

  test('contribution details and warnings use the same amounts', () {
    final intakes = [
      _intake(
        _meal('【补剂】oil',
            extra: const {'copper': 6, 'dha': 1200, 'epa': 100},
            phosphorus100: 3000),
        type: IntakeTypeEntity.supplement,
      ),
    ];
    expect(
      budgetMeasuredDetailsFromIntakes(
        intakes,
        'copper',
        SourceScope.allSources,
      ).total,
      6,
    );
    expect(
      budgetMeasuredDetailsFromIntakes(
        intakes,
        'phosphorus',
        SourceScope.allSources,
      ).total,
      3000,
    );
    expect(
      budgetMeasuredDetailsFromIntakes(
        intakes,
        'supplementalDha',
        SourceScope.supplementAndFortified,
      ).total,
      1200,
    );
    // Candidate crossing copper ADI (4.9mg at 70kg) and the DHA
    //专项 safe level (1000mg) warns on both rows.
    final warnings = ulWarningsForCandidates(
      todayIntakes: const [],
      candidates: [
        (
          meal: _meal('【补剂】oil',
              extra: const {'copper': 6, 'dha': 1200, 'epa': 100}),
          grams: 100.0,
          isSupplement: true,
        ),
      ],
      day: DateTime(2026, 12, 30),
      bodyWeightKg: 70,
    );
    expect(warnings.any((w) => w.nutrientId == 'copper'), isTrue);
    expect(warnings.any((w) => w.nutrientId == 'supplementalDha'), isTrue);
    // 4.95mg crosses the 70kg ADI (4.9) but not the UL (5):
    // warns with weight, cannot warn without (no borrowed weight).
    final adiWarnings = ulWarningsForCandidates(
      todayIntakes: const [],
      candidates: [
        (
          meal: _meal('【补剂】oil', extra: const {'copper': 4.95}),
          grams: 100.0,
          isSupplement: true,
        ),
      ],
      day: DateTime(2026, 12, 30),
      bodyWeightKg: 70,
    );
    expect(adiWarnings.any((w) => w.nutrientId == 'copper'), isTrue);
    final noWeightWarnings = ulWarningsForCandidates(
      todayIntakes: const [],
      candidates: [
        (
          meal: _meal('【补剂】oil', extra: const {'copper': 4.95}),
          grams: 100.0,
          isSupplement: true,
        ),
      ],
      day: DateTime(2026, 12, 30),
    );
    expect(
      noWeightWarnings.any(
        (w) => w.nutrientId == 'copper' && w.state == UlWarningState.crosses,
      ),
      isFalse,
    );
  });

  test('estimated copperMg stays out of measured judgement', () {
    final meal = parseCustomFoodText(
      '[{"name":"s","kcal":10,"copperMg":1.2,'
      '"estimatedNutrients":["copperMg"]}]',
    ).meals.single;
    final rec = budgetRecordFromIntake(_intake(meal));
    expect(rec.amounts.containsKey('copper'), isFalse);
  });
}
