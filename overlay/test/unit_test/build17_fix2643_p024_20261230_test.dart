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
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';
import 'package:opennutritracker/features/settings/domain/competitor_csv_import.dart';
import 'package:opennutritracker/features/settings/domain/custom_food_text_import.dart';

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
  test('BUILD fix26.43 three places', () {
    expect(AppConst.buildTag, '20261227-17.fix26.43');
    expect(
      File(
        'lib/features/diary/presentation/widgets/panel_compute_cache.dart',
      ).readAsStringSync(),
      contains('20261227-17.fix26.43'),
    );
    expect(
      File('web/index.html').readAsStringSync(),
      contains('20261227-17.fix26.43'),
    );
  });

  test('sulfite track: no quota/bar/percent in every data state', () {
    // No records.
    final empty = _weekly('sulfite', const []);
    final h0 = budgetHeadlineZh(empty, weekly: true, percentLabelBase: '占');
    expect(h0.amountText, contains('无数值额度'));
    expect(h0.showBar, isFalse);
    expect(h0.percentValue, isNull);
    // Unknown (record without sulfite).
    final unknown = _weekly('sulfite', [
      IntakeRecord(date: DateTime(2026, 12, 30), amounts: {'sodium': 10}),
    ]);
    final h1 = budgetHeadlineZh(unknown, weekly: true, percentLabelBase: '占');
    expect(h1.amountText, contains('未知'));
    expect(h1.amountText, contains('无数值额度'));
    expect(h1.showBar, isFalse);
    expect(h1.percentValue, isNull);
    // Known 10mg + explicit 0 day.
    final known = _weekly('sulfite', [
      IntakeRecord(date: DateTime(2026, 12, 29), amounts: {'sulfite': 10}),
      IntakeRecord(date: DateTime(2026, 12, 30), amounts: {'sulfite': 0}),
    ]);
    expect(known.upperBudget, isNull);
    expect(known.lowerBudget, isNull);
    final h2 = budgetHeadlineZh(known, weekly: true, percentLabelBase: '占');
    expect(h2.amountText, contains('无数值额度'));
    expect(h2.amountText, contains('最高日'));
    expect(h2.showBar, isFalse);
    expect(h2.percentValue, isNull);
    expect(budgetWeeklyBoundLabelZh(known), '');
    // Estimate-only sulfite: secondary labelled, still no bar/percent.
    final est = budgetEstimatesFromIntakes([
      _intake(name: 'wine', extra: {'sulfite': 20}, estimated: ['sulfite']),
    ]);
    final h3 = budgetHeadlineZh(
      unknown,
      weekly: true,
      percentLabelBase: '占',
      estimate: est['sulfite'],
    );
    expect(h3.amountText, contains('含估算'));
    expect(h3.showBar, isFalse);
    expect(h3.percentValue, isNull);
  });

  test('nitrite peak: highest day judged, week sum never relaxes', () {
    // 5.0 one day (over 4.9), zeros elsewhere: over despite avg < line.
    final peak = _weekly('nitrite', [
      for (var i = 0; i < 7; i++)
        IntakeRecord(
          date: DateTime(2026, 12, 24 + i),
          amounts: {'nitrite': i == 0 ? 5.0 : 0.0},
        ),
    ]);
    expect(peak.upperBudget, closeTo(4.9, 1e-9));
    expect(peak.highestDayTotal, 5.0);
    expect(peak.status, BudgetStatus.over);
    final h = budgetHeadlineZh(peak, weekly: true, percentLabelBase: '占');
    expect(h.amountText, contains('最高日高于当日参考'));
    expect(h.percentLabel, '最高日占当日参考');
    // 4.9 exactly: not over. 3.5 x7 (week sum 24.5): not over, no warning
    // colour from the week sum.
    final exact = _weekly('nitrite', [
      IntakeRecord(date: DateTime(2026, 12, 30), amounts: {'nitrite': 4.9}),
    ]);
    expect(exact.status, isNot(BudgetStatus.over));
    final flat = _weekly('nitrite', [
      for (var i = 0; i < 7; i++)
        IntakeRecord(
          date: DateTime(2026, 12, 24 + i),
          amounts: {'nitrite': 3.5},
        ),
    ]);
    expect(flat.status, isNot(BudgetStatus.over));
    expect(
      nutrientAlarmState(flat, combinedTotal: flat.highestDayTotal),
      isNot(NutrientAlarmState.warning),
    );
    expect(
      nutrientAlarmState(flat, combinedTotal: flat.highestDayTotal),
      isNot(NutrientAlarmState.alarm),
    );
  });

  test('nitrite peak judgement is measured-only (estimate separate)', () {
    // Engine record carrying an estimated portion: judged peak must
    // exclude the estimate (GY measured-only), like every other row.
    final r = _weekly('nitrite', [
      IntakeRecord(
        date: DateTime(2026, 12, 30),
        amounts: {'nitrite': 6.0},
        estimatedAmounts: {'nitrite': 6.0},
      ),
    ]);
    expect(r.status, isNot(BudgetStatus.over));
    // Declared-estimate intake through the adapter + estimate layer:
    // headline secondary says 可能超过, main percent stays measured.
    final intakes = [
      _intake(name: 'ham', extra: {'nitrite': 3}, day: DateTime(2026, 12, 30)),
      _intake(
        name: 'sausage',
        extra: {'nitrite': 3},
        estimated: ['nitrite'],
        day: DateTime(2026, 12, 30),
      ),
    ];
    final result = _weekly('nitrite', budgetRecordsFromIntakes(intakes));
    expect(result.status, isNot(BudgetStatus.over));
    final est = budgetEstimatesFromIntakes(intakes);
    final h = budgetHeadlineZh(
      result,
      weekly: true,
      percentLabelBase: '占',
      estimate: est['nitrite'],
    );
    expect(h.amountText, contains('含估算可能超过上限'));
    expect(h.percentValue, contains('61'));
  });

  test('import counting: paste text/JSON, settings JSON, custom JSON/line', () {
    final text = parseNutritionLabelPaste('亚硫酸盐 10mg 亚硝酸盐 2mg 能量 100kcal');
    expect(text.extraNutrients100['sulfite'], 10);
    expect(text.extraNutrients100['nitrite'], 2);
    final textEs = parseNutritionLabelPaste(
      'sulfitos 10 mg nitrito 2 mg energía 100 kcal',
    );
    expect(textEs.extraNutrients100['sulfite'], 10);
    expect(textEs.extraNutrients100['nitrite'], 2);
    final json = parseNutritionLabelPaste(
      '{"name":"x","kcal":100,"sulfiteMg":10,"nitriteMg":2}',
    );
    expect(json.extraNutrients100['sulfite'], 10);
    expect(json.extraNutrients100['nitrite'], 2);
    final jsonEs = parseNutritionLabelPaste(
      '{"name":"x","kcal":100,"sulfito":10,"nitrito":2}',
    );
    expect(jsonEs.extraNutrients100['sulfite'], 10);
    expect(jsonEs.extraNutrients100['nitrite'], 2);
    // Settings JSON meal importer (portion totals, amount 50 -> per100 x2).
    final settings = JsonMealImporter.parse(
      '[{"name":"x","kcal":50,"protein":5,"carbs":5,"fat":2,'
      '"amount":50,"sulfiteMg":5,"nitriteMg":1}]',
    );
    expect(settings.errors, isEmpty);
    final sn = settings.intakes.single.meal.nutriments;
    expect(sn.extraNutrients100?['sulfite'], 10);
    expect(sn.extraNutrients100?['nitrite'], 2);
    // Custom food JSON + line format.
    final customJson = parseCustomFoodText(
      '[{"name":"x","kcal":100,"sulfite":10,"nitrite":2}]',
    );
    expect(
      customJson.meals.single.nutriments.extraNutrients100?['sulfite'],
      10,
    );
    expect(customJson.meals.single.nutriments.extraNutrients100?['nitrite'], 2);
    final line = parseCustomFoodText('火腿: 100 kcal | 亚硫酸盐 10mg | 亚硝酸盐 2mg');
    expect(line.meals.single.nutriments.extraNutrients100?['sulfite'], 10);
    expect(line.meals.single.nutriments.extraNutrients100?['nitrite'], 2);
    final lineEn = parseCustomFoodText(
      'Ham: 100 kcal | sulfite 10 | nitrite 2',
    );
    expect(lineEn.meals.single.nutriments.extraNutrients100?['sulfite'], 10);
    expect(lineEn.meals.single.nutriments.extraNutrients100?['nitrite'], 2);
  });

  test('import counting: competitor CSV, custom CSV, CSV roundtrip', () {
    final comp = parseCompetitorCsv(
      'Date,Meal,Calories,Sulfite (mg),Nitrite (mg)\n'
      '2026-12-30,Snack,10,10,2\n',
    );
    expect(comp.droppedColumns, isEmpty);
    expect(comp.entries.single.nutriments.extraNutrients100?['sulfite'], 10);
    expect(comp.entries.single.nutriments.extraNutrients100?['nitrite'], 2);
    final compEs = parseCompetitorCsv(
      'Date,Meal,Calories,亚硫酸盐 (mg),亚硝酸盐 (mg)\n'
      '2026-12-30,Snack,10,10,2\n',
    );
    expect(compEs.entries.single.nutriments.extraNutrients100?['sulfite'], 10);
    expect(compEs.entries.single.nutriments.extraNutrients100?['nitrite'], 2);
    final csv = CsvMealImporter.parse(
      'name,kcal_per_100g,sulfite_mg_per_100g,nitrite_mg_per_100g\n'
      'Ham,100,10,2\n',
    );
    expect(csv.errors, isEmpty);
    expect(csv.meals.single.nutriments.extraNutrients100?['sulfite'], 10);
    expect(csv.meals.single.nutriments.extraNutrients100?['nitrite'], 2);
    // Zip CSV roundtrip keeps both via extra JSON.
    final intake = _intake(name: 'ham', extra: {'sulfite': 10, 'nitrite': 2});
    final exported = CsvDataExporter.intakesToCsv([
      IntakeDBO.fromIntakeEntity(intake),
    ]);
    final back = CsvDataExporter.parseIntakesFromCsv(exported).single;
    expect(back.meal.nutriments.extraNutrients100?['sulfite'], 10);
    expect(back.meal.nutriments.extraNutrients100?['nitrite'], 2);
  });

  test('manual quick catalog + recipe import counting', () {
    final nutriments = nutrimentsFromNutrientValues({
      'energy': 100,
      'sulfite': 10,
      'nitrite': 2,
    });
    expect(nutriments.extraNutrients100?['sulfite'], 10);
    expect(nutriments.extraNutrients100?['nitrite'], 2);
    final recipeJson = JsonRecipeImporter.parse(
      '{"name":"r","ingredients":[{"name":"ham","amount":100,'
      '"unit":"g","kcalPer100":100,"sulfiteMgPer100":10,'
      '"nitriteMgPer100":2}]}',
    );
    expect(recipeJson.errors, isEmpty);
    final agg = recipeJson.recipes.single.recipe.aggregatedNutrimentsPer100;
    expect(agg.extraNutrients100?['sulfite'], closeTo(10, 1e-9));
    expect(agg.extraNutrients100?['nitrite'], closeTo(2, 1e-9));
    final recipeCsv = CsvRecipeImporter.parse(
      'recipe_name,ingredient_name,ingredient_amount,ingredient_unit,'
      'ingredient_kcal_100,ingredient_sulfite_mg_100,'
      'ingredient_nitrite_mg_100\nr,ham,100,g,100,10,2\n',
    );
    expect(recipeCsv.errors, isEmpty);
    final agg2 = recipeCsv.recipes.single.recipe.aggregatedNutrimentsPer100;
    expect(agg2.extraNutrients100?['sulfite'], closeTo(10, 1e-9));
    expect(agg2.extraNutrients100?['nitrite'], closeTo(2, 1e-9));
  });

  test('contribution + warning: sulfite silent, nitrite warns', () {
    final intakes = [
      _intake(name: 'wine', extra: {'sulfite': 10, 'nitrite': 3}),
      _intake(name: 'ham', extra: {'sulfite': 5, 'nitrite': 1}),
    ];
    final measured = budgetMeasuredDetailsFromIntakes(
      intakes,
      'sulfite',
      SourceScope.allSources,
    );
    expect(measured.total, 15);
    expect(measured.details.length, 2);
    // Candidate crossing nitrite daily reference warns; sulfite never.
    final candidate = _intake(
      name: 'sausage',
      extra: {'sulfite': 500, 'nitrite': 3},
    ).meal;
    final warnings = ulWarningsForCandidate(
      todayIntakes: intakes,
      candidate: candidate,
      candidateGrams: 100,
      candidateIsSupplement: false,
      day: DateTime(2026, 12, 30),
      bodyWeightKg: 70,
    );
    expect(warnings.where((w) => w.nutrientId == 'sulfite'), isEmpty);
    expect(warnings.where((w) => w.nutrientId == 'nitrite'), isNotEmpty);
  });
}
