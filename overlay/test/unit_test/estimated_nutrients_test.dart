import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/data/dbo/meal_nutriments_dbo.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_groups_form.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/settings/domain/custom_food_text_import.dart';

IntakeEntity _intake(
  String name,
  MealNutrimentsEntity n, {
  double amount = 100,
  String unit = 'g',
}) {
  return IntakeEntity(
    id: 't',
    unit: unit,
    amount: amount,
    type: IntakeTypeEntity.breakfast,
    dateTime: DateTime(2026, 12, 20, 8),
    meal: MealEntity(
      code: null,
      name: name,
      url: null,
      mealQuantity: null,
      mealUnit: unit,
      servingQuantity: null,
      servingUnit: null,
      servingSize: null,
      source: MealSourceEntity.custom,
      nutriments: n,
    ),
  );
}

void main() {
  group('declared estimates (估算标记)', () {
    // GY case: semi-skimmed milk, potassium 150mg/100ml declared
    // estimated, calcium 120mg/100ml measured (GY correction).
    const milk = MealNutrimentsEntity(
      energyKcal100: 46,
      proteins100: 3.2,
      fat100: 1.6,
      carbohydrates100: 4.7,
      sugars100: 4.7,
      saturatedFat100: 1.1,
      fiber100: 0,
      potassium100: 150,
      calcium100: 120,
      estimatedNutrientIds: ['potassium'],
    );

    test('marked value leaves measured totals, calcium stays', () {
      final record = budgetRecordFromIntake(
        _intake('半脂牛奶', milk, amount: 500, unit: 'ml'),
      );
      expect(record.amounts.containsKey('potassium'), isFalse);
      expect(record.amounts['calcium'], closeTo(600, 0.01));
    });

    test('marked value enters estimate total with source detail', () {
      final est = budgetEstimatesFromIntakes([
        _intake('半脂牛奶', milk, amount: 500, unit: 'ml'),
      ]);
      final k = est['potassium']!;
      expect(k.total, closeTo(750, 0.01));
      // No library/category auto-estimate stacked on top.
      expect(k.records, 1);
      expect(k.details.single.sourceLabel, '用户/AI标注估算');
      expect(k.details.single.foodName, '半脂牛奶');
      expect(k.details.single.basisLabel, contains('150'));
      // Detail sums to total (invariant).
      expect(
        k.details.fold<double>(0, (s, d) => s + d.value),
        closeTo(k.total, 0.001),
      );
      // Measured calcium is not re-estimated.
      expect(est.containsKey('calcium'), isFalse);
    });

    test('status judgement uses measured only', () {
      final records = budgetRecordsFromIntakes([
        _intake('半脂牛奶', milk, amount: 500, unit: 'ml'),
      ]);
      final levels = BudgetEngine.evaluateDay(
        defaultDailyLevelDefinitions,
        records,
        DateTime(2026, 12, 20),
        bodyWeightKg: 70,
      );
      final k = levels
          .expand((l) => l.nutrients)
          .firstWhere((r) => r.nutrientId == 'potassium');
      expect(k.total, 0);
    });

    test('unmarked legacy entry stays measured (no retro re-judge)', () {
      const legacy = MealNutrimentsEntity(
        energyKcal100: 46,
        proteins100: 3.2,
        fat100: 1.6,
        carbohydrates100: 4.7,
        sugars100: 4.7,
        saturatedFat100: 1.1,
        fiber100: 0,
        potassium100: 150,
      );
      final record = budgetRecordFromIntake(
        _intake('半脂牛奶', legacy, amount: 500, unit: 'ml'),
      );
      expect(record.amounts['potassium'], closeTo(750, 0.01));
    });

    test('paste JSON estimatedNutrients declaration (aliases)', () {
      final parsed = parseNutritionLabelPaste(
        jsonEncode({
          'name': 'Leche semidesnatada',
          'unit': 'ml',
          'per100': {
            'energyKcal': 46,
            'protein': 3.2,
            'fat': 1.6,
            'carbohydrates': 4.7,
            'potassiumMg': 150,
            'calciumMg': 120,
            'extra': {'vitaminB2': 0.18},
          },
          'estimatedNutrients': ['potassiumMg', 'vitaminB2'],
        }),
      );
      expect(parsed.estimatedNutrientIds, {'potassium', 'vitaminB2'});
      final n = parsed.toNutriments();
      expect(n.estimatedNutrientIds, containsAll(['potassium', 'vitaminB2']));
      expect(n.estimatedNutrientIds, isNot(contains('calcium')));
      expect(n.potassium100, 150);
      expect(n.calcium100, 120);
    });

    test('AI prompt asks for estimatedNutrients declaration', () {
      expect(nutritionLabelAiPrompt('Gemini'), contains('estimatedNutrients'));
      expect(restaurantMealAiPrompt('Gemini'), contains('estimatedNutrients'));
    });

    test('custom food JSON import carries marks', () {
      final parsed = parseCustomFoodText(
        jsonEncode([
          {
            'name': '示例奶',
            'unit': 'ml',
            'kcal': 46,
            'protein': 3.2,
            'carbs': 4.7,
            'fat': 1.6,
            'potassiumMg': 150,
            'calciumMg': 120,
            'estimatedNutrients': ['potassiumMg'],
          },
        ]),
      );
      expect(parsed.errors, isEmpty);
      final n = parsed.meals.single.nutriments;
      expect(n.estimatedNutrientIds, ['potassium']);
      expect(n.calcium100, 120);
    });

    test('backup JSON round-trip keeps marks; old JSON reads null', () {
      final dbo = MealNutrimentsDBO.fromProductNutrimentsEntity(milk);
      final back = MealNutrimentsDBO.fromJson(
        jsonDecode(jsonEncode(dbo.toJson())) as Map<String, dynamic>,
      );
      expect(back.estimatedNutrientIds, ['potassium']);
      final entity = MealNutrimentsEntity.fromMealNutrimentsDBO(back);
      expect(entity.isEstimated('potassium'), isTrue);
      expect(entity.isEstimated('calcium'), isFalse);

      final oldJson = dbo.toJson()..remove('estimatedNutrientIds');
      final old = MealNutrimentsDBO.fromJson(oldJson);
      expect(old.estimatedNutrientIds, isNull);
    });

    test('form values: marks pruned when value cleared', () {
      final n = nutrimentsFromNutrientValues(
        {'potassium': null, 'calcium': 120},
        estimatedIds: {'potassium', 'calcium'},
      );
      expect(n.estimatedNutrientIds, ['calcium']);
      final cleared = nutrimentsFromNutrientValues({
        'calcium': 120,
      }, estimatedIds: const {});
      expect(cleared.estimatedNutrientIds, isNull);
    });

    testWidgets('form toggle marks potassium as estimated', (tester) async {
      final controllers = createNutrientControllers(milk);
      addTearDown(() => disposeNutrientControllers(controllers));
      Set<String> marks = {};
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: NutrientGroupsForm(
                controllers: controllers,
                excludeIds: {
                  for (final def in nutrientFieldCatalog)
                    if (def.id != 'potassium') def.id,
                },
                estimatedIds: const {},
                onEstimatedChanged: (ids) => marks = ids,
              ),
            ),
          ),
        ),
      );
      // Mineral group starts folded; open it, then tap 钾's chip.
      await tester.tap(find.text('矿物质'));
      await tester.pumpAndSettle();
      final row = find.ancestor(
        of: find.widgetWithText(TextFormField, '钾').first,
        matching: find.byType(Row),
      );
      final chip = find.descendant(
        of: row.first,
        matching: find.byType(FilterChip),
      );
      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(marks, {'potassium'});
    });

    test('marked D3 feeds vitamin D estimate, not measured split', () {
      const supp = MealNutrimentsEntity(
        energyKcal100: 0,
        proteins100: 0,
        fat100: 0,
        carbohydrates100: 0,
        sugars100: 0,
        saturatedFat100: 0,
        fiber100: 0,
        extraNutrients100: {'vitaminD3': 5000, 'vitaminK2': 20000},
        estimatedNutrientIds: ['vitaminD3', 'vitaminK2'],
      );
      final intake = _intake('示例', supp, amount: 1);
      final record = budgetRecordFromIntake(intake);
      expect(record.amounts.containsKey('vitaminD'), isFalse);
      expect(record.amounts.containsKey('vitaminK2'), isFalse);
      final est = budgetEstimatesFromIntakes([intake]);
      expect(est['vitaminD']!.total, closeTo(50, 0.01));
      expect(est['vitaminK2']!.total, closeTo(200, 0.01));
      final split = vitaminSplitTotals([intake]);
      expect(split.hasAny, isFalse);
    });
  });
}
