import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/data/dbo/intake_dbo.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/csv_data_exporter.dart';
import 'package:opennutritracker/core/utils/csv_meal_importer.dart';
import 'package:opennutritracker/core/utils/csv_recipe_importer.dart';
import 'package:opennutritracker/core/utils/json_meal_importer.dart';
import 'package:opennutritracker/core/utils/json_recipe_importer.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';
import 'package:opennutritracker/features/settings/domain/competitor_csv_import.dart';
import 'package:opennutritracker/features/settings/domain/custom_food_text_import.dart';

// Row25 S10-3 K2 (supervision 2026-12-30): weekly K2 row, explicit
// 0.0 vs unknown, adequacy estimate never counts as met (GY
// 2026-12-29 06:04 claim on this row). Full-entry inventory:
// manual/quick catalog, paste text/JSON, settings JSON, custom
// JSON/line, competitor CSV, custom CSV, recipe CSV/JSON, zip CSV
// roundtrip, contribution detail, warning silence, estimate split.

IntakeEntity _intake({
  required String name,
  required Map<String, double> extra,
  List<String>? estimated,
  DateTime? day,
  double amount = 100,
}) => IntakeEntity(
  id: name,
  unit: 'g',
  amount: amount,
  type: IntakeTypeEntity.breakfast,
  dateTime: day ?? DateTime(2026, 12, 30, 8),
  meal: MealEntity(
    code: null,
    name: name,
    url: null,
    mealQuantity: '100',
    mealUnit: 'g',
    servingQuantity: 100,
    servingUnit: 'g',
    servingSize: '',
    nutriments: MealNutrimentsEntity(
      energyKcal100: 100,
      carbohydrates100: 10,
      fat100: 5,
      proteins100: 8,
      sugars100: null,
      saturatedFat100: null,
      fiber100: null,
      extraNutrients100: extra,
      estimatedNutrientIds: estimated,
    ),
    source: MealSourceEntity.custom,
  ),
);

NutrientResult _weekly(String id, List<IntakeRecord> records) {
  final levels = BudgetEngine.evaluateRolling7Days(
    defaultWeeklyLevelDefinitions,
    records,
    DateTime(2026, 12, 30),
    bodyWeightKg: 70,
  );
  return levels
      .expand((l) => l.nutrients)
      .firstWhere((n) => n.nutrientId == id);
}

void main() {
  test('BUILD fix26.45 three places', () {
    expect(AppConst.buildTag, '20261227-17.fix26.45');
    expect(
      File(
        'lib/features/diary/presentation/widgets/panel_compute_cache.dart',
      ).readAsStringSync(),
      contains('20261227-17.fix26.45'),
    );
    expect(
      File('web/index.html').readAsStringSync(),
      contains('20261227-17.fix26.45'),
    );
  });

  test('weekly K2 row: no invented bound, 0.0 vs unknown distinct', () {
    // Empty week: no records, never a fabricated 0.
    final empty = _weekly('vitaminK2', const []);
    expect(empty.status, BudgetStatus.noRecords);
    final h0 = budgetHeadlineZh(empty, weekly: true, percentLabelBase: '占');
    expect(h0.amountText, contains('无记录'));
    expect(h0.showBar, isFalse);
    expect(h0.percentValue, isNull);
    // Unknown only: record without K2 data.
    final unknown = _weekly('vitaminK2', [
      IntakeRecord(date: DateTime(2026, 12, 30), amounts: {'sodium': 10}),
    ]);
    expect(unknown.lowerBudget, isNull);
    expect(unknown.upperBudget, isNull);
    final h1 = budgetHeadlineZh(unknown, weekly: true, percentLabelBase: '占');
    expect(h1.amountText, contains('未知'));
    expect(h1.amountText, isNot(contains('0.0')));
    expect(h1.showBar, isFalse);
    expect(h1.percentValue, isNull);
    // Explicit 0.0 only: known zero, distinct from unknown.
    final zero = _weekly('vitaminK2', [
      IntakeRecord(date: DateTime(2026, 12, 30), amounts: {'vitaminK2': 0}),
    ]);
    final h2 = budgetHeadlineZh(zero, weekly: true, percentLabelBase: '占');
    expect(h2.amountText, contains('0'));
    expect(h2.amountText, isNot(contains('未知')));
    expect(h2.showBar, isFalse);
    expect(h2.percentValue, isNull);
    // Explicit 0 + unknown item: both stated, never merged.
    final mixed = _weekly('vitaminK2', [
      IntakeRecord(date: DateTime(2026, 12, 29), amounts: {'vitaminK2': 0}),
      IntakeRecord(date: DateTime(2026, 12, 30), amounts: {'sodium': 10}),
    ]);
    final h3 = budgetHeadlineZh(mixed, weekly: true, percentLabelBase: '占');
    expect(h3.amountText, contains('已知0.0（显式0）'));
    expect(h3.amountText, contains('未知'));
    // Known 100µg: listed, no bound invented, K1 row untouched.
    final known = _weekly('vitaminK2', [
      IntakeRecord(
        date: DateTime(2026, 12, 30),
        amounts: {'vitaminK2': 100, 'vitaminK1': 10},
      ),
    ]);
    expect(known.total, 100);
    expect(known.lowerBudget, isNull);
    expect(known.upperBudget, isNull);
    expect(budgetWeeklyBoundLabelZh(known), '');
    final k1 = _weekly('vitaminK1', [
      IntakeRecord(
        date: DateTime(2026, 12, 30),
        amounts: {'vitaminK2': 100, 'vitaminK1': 10},
      ),
    ]);
    expect(k1.total, 10, reason: 'K2 never merges into K1 AI verdict');
  });

  test('adequacy: estimate never counts as met (GY 2026-12-29 claim)', () {
    // K1 weekly lower 490µg: measured 400 + estimated portion 200
    // in the engine record must stay belowTarget, not met.
    final r = _weekly('vitaminK1', [
      for (var i = 0; i < 7; i++)
        IntakeRecord(
          date: DateTime(2026, 12, 24 + i),
          amounts: {'vitaminK1': i == 0 ? 600.0 : 0.0},
          estimatedAmounts: i == 0 ? {'vitaminK1': 200.0} : const {},
        ),
    ]);
    expect(r.lowerBudget, 490);
    expect(r.status, BudgetStatus.belowTarget);
    // Missing-record exception likewise measured-only: measured 400
    // + estimate 200 + one unknown record is incomplete, not met.
    final r2 = _weekly('vitaminK1', [
      for (var i = 0; i < 7; i++)
        IntakeRecord(
          date: DateTime(2026, 12, 24 + i),
          amounts: i == 1
              ? {'sodium': 10}
              : {'vitaminK1': i == 0 ? 600.0 : 0.0},
          estimatedAmounts: i == 0 ? {'vitaminK1': 200.0} : const {},
        ),
    ]);
    expect(r2.status, BudgetStatus.incompleteData);
    // Declared-estimate intake through adapter + estimate layer:
    // headline main percent measured-only, secondary labelled
    // estimate-not-met, never a met verdict.
    final intakes = [
      for (var i = 0; i < 7; i++)
        _intake(
          name: 'greens$i',
          extra: {'vitaminK1': i == 0 ? 400 : 0},
          day: DateTime(2026, 12, 24 + i),
        ),
      _intake(
        name: 'est-k1',
        extra: {'vitaminK1': 200},
        estimated: ['vitaminK1'],
        day: DateTime(2026, 12, 30),
      ),
    ];
    final result = _weekly('vitaminK1', budgetRecordsFromIntakes(intakes));
    // Estimate record has no measured K1: incomplete, never met.
    expect(result.status, BudgetStatus.incompleteData);
    final est = budgetEstimatesFromIntakes(intakes);
    final h = budgetHeadlineZh(
      result,
      weekly: true,
      percentLabelBase: '占推荐量',
      estimate: est['vitaminK1'],
    );
    expect(h.percentValue, contains('82'), reason: '400/490 measured only');
    expect(h.amountText, contains('含估算'));
    expect(h.amountText, contains('估算不算达标'));
  });

  test('K2 estimate split: declared estimate separate, never known 0', () {
    final intakes = [
      _intake(
        name: 'natto-est',
        extra: {'vitaminK2': 100},
        estimated: ['vitaminK2'],
      ),
    ];
    final record = budgetRecordsFromIntakes(intakes).single;
    expect(record.amounts.containsKey('vitaminK2'), isFalse);
    final est = budgetEstimatesFromIntakes(intakes);
    expect(est['vitaminK2']?.total, 100);
    final split = vitaminSplitTotals(intakes);
    expect(split.k2Known, isFalse);
    expect(split.k2Ug, 0);
    // Explicit 0 split: known.
    final zeroSplit = vitaminSplitTotals([
      _intake(name: 'zero', extra: {'vitaminK2': 0}),
    ]);
    expect(zeroSplit.k2Known, isTrue);
    expect(zeroSplit.k2Ug, 0);
    // Missing split: unknown.
    final missingSplit = budgetMissingSplitsFromIntakes(
      intakes,
      SourceScope.allSources,
      ['vitaminK2'],
    )['vitaminK2']!;
    expect(missingSplit.estimatedRecords, 1);
    expect(missingSplit.unknownRecords, 0);
  });

  test('import counting: paste text/JSON, settings JSON, custom JSON/line', () {
    final text = parseNutritionLabelPaste('维生素K2 100µg 能量 100kcal');
    expect(text.extraNutrients100['vitaminK2'], 100);
    final textEs = parseNutritionLabelPaste(
      'vitamina K2 100 µg energía 100 kcal',
    );
    expect(textEs.extraNutrients100['vitaminK2'], 100);
    final json = parseNutritionLabelPaste(
      '{"name":"x","kcal":100,"vitaminK2Ug":100}',
    );
    expect(json.extraNutrients100['vitaminK2'], 100);
    // Bare vitamin K never guessed into K2.
    final bare = parseNutritionLabelPaste('维生素K 100µg 能量 100kcal');
    expect(bare.extraNutrients100.containsKey('vitaminK2'), isFalse);
    // Settings JSON meal importer (portion totals, amount 50 -> per100 x2).
    final settings = JsonMealImporter.parse(
      '[{"name":"x","kcal":50,"protein":5,"carbs":5,"fat":2,'
      '"amount":50,"vitaminK2Ug":50}]',
    );
    expect(settings.errors, isEmpty);
    expect(
      settings.intakes.single.meal.nutriments.extraNutrients100?['vitaminK2'],
      100,
    );
    // Custom food JSON + line format (zh/en/es).
    final customJson = parseCustomFoodText(
      '[{"name":"x","kcal":100,"vitaminK2Ug":100}]',
    );
    expect(
      customJson.meals.single.nutriments.extraNutrients100?['vitaminK2'],
      100,
    );
    final line = parseCustomFoodText('纳豆: 100 kcal | 维生素K2 100µg');
    expect(line.meals.single.nutriments.extraNutrients100?['vitaminK2'], 100);
    final lineEn = parseCustomFoodText('Natto: 100 kcal | vitamin K2 100');
    expect(lineEn.meals.single.nutriments.extraNutrients100?['vitaminK2'], 100);
    final lineEs = parseCustomFoodText('Natto: 100 kcal | vitamina K2 100');
    expect(lineEs.meals.single.nutriments.extraNutrients100?['vitaminK2'], 100);
  });

  test('import counting: competitor CSV, custom CSV, CSV roundtrip', () {
    final comp = parseCompetitorCsv(
      'Date,Meal,Calories,Vitamin K2 (µg)\n'
      '2026-12-30,Snack,10,100\n',
    );
    expect(comp.droppedColumns, isEmpty);
    expect(comp.entries.single.nutriments.extraNutrients100?['vitaminK2'], 100);
    final compEs = parseCompetitorCsv(
      'Date,Meal,Calories,Vitamina K2 (µg)\n'
      '2026-12-30,Snack,10,100\n',
    );
    expect(compEs.droppedColumns, isEmpty);
    expect(
      compEs.entries.single.nutriments.extraNutrients100?['vitaminK2'],
      100,
    );
    final compZh = parseCompetitorCsv(
      'Date,Meal,Calories,维生素K2 (µg)\n'
      '2026-12-30,Snack,10,100\n',
    );
    expect(compZh.droppedColumns, isEmpty);
    expect(
      compZh.entries.single.nutriments.extraNutrients100?['vitaminK2'],
      100,
    );
    final csv = CsvMealImporter.parse(
      'name,kcal_per_100g,vitamin_k2_ug_per_100g\n'
      'Natto,100,100\n'
      'Zero,100,0\n',
    );
    expect(csv.errors, isEmpty);
    expect(csv.meals[0].nutriments.extraNutrients100?['vitaminK2'], 100);
    expect(
      csv.meals[1].nutriments.extraNutrients100?['vitaminK2'],
      0,
      reason: 'explicit 0 in CSV stays known zero, not unknown',
    );
    // Zip CSV roundtrip keeps K2 (incl. explicit 0) via extra JSON.
    final intake = _intake(name: 'natto', extra: {'vitaminK2': 100});
    final exported = CsvDataExporter.intakesToCsv([
      IntakeDBO.fromIntakeEntity(intake),
    ]);
    final back = CsvDataExporter.parseIntakesFromCsv(exported).single;
    expect(back.meal.nutriments.extraNutrients100?['vitaminK2'], 100);
  });

  test('manual quick catalog + recipe import counting', () {
    final nutriments = nutrimentsFromNutrientValues({
      'energy': 100,
      'vitaminK2': 100,
    });
    expect(nutriments.extraNutrients100?['vitaminK2'], 100);
    final recipeJson = JsonRecipeImporter.parse(
      '{"name":"r","ingredients":[{"name":"natto","amount":100,'
      '"unit":"g","kcalPer100":100,"vitaminK2UgPer100":100}]}',
    );
    expect(recipeJson.errors, isEmpty);
    final agg = recipeJson.recipes.single.recipe.aggregatedNutrimentsPer100;
    expect(agg.extraNutrients100?['vitaminK2'], closeTo(100, 1e-9));
    final recipeCsv = CsvRecipeImporter.parse(
      'recipe_name,ingredient_name,ingredient_amount,ingredient_unit,'
      'ingredient_kcal_100,ingredient_vitamin_k2_ug_100\n'
      'r,natto,100,g,100,100\n',
    );
    expect(recipeCsv.errors, isEmpty);
    final agg2 = recipeCsv.recipes.single.recipe.aggregatedNutrimentsPer100;
    expect(agg2.extraNutrients100?['vitaminK2'], closeTo(100, 1e-9));
  });

  test('contribution + warning: K2 listed, never warns (no bound)', () {
    final intakes = [
      _intake(name: 'natto', extra: {'vitaminK2': 100}),
      _intake(name: 'cheese', extra: {'vitaminK2': 50}),
    ];
    final measured = budgetMeasuredDetailsFromIntakes(
      intakes,
      'vitaminK2',
      SourceScope.allSources,
    );
    expect(measured.total, 150);
    expect(measured.details.length, 2);
    final candidate = _intake(name: 'mega', extra: {'vitaminK2': 10000}).meal;
    final warnings = ulWarningsForCandidate(
      todayIntakes: intakes,
      candidate: candidate,
      candidateGrams: 100,
      candidateIsSupplement: false,
      day: DateTime(2026, 12, 30),
      bodyWeightKg: 70,
    );
    expect(warnings.where((w) => w.nutrientId == 'vitaminK2'), isEmpty);
  });
}
