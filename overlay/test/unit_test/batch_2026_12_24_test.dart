import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/domain/entity/recipe_ingredient_entity.dart';
import 'package:opennutritracker/core/domain/entity/tracked_day_entity.dart';
import 'package:opennutritracker/core/domain/usecase/compute_recipe_nutrition_usecase.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/daily_nutrient_panel.dart';
import 'package:opennutritracker/features/trends/presentation/bloc/trends_live_totals.dart';

MealEntity meal(
  String name, {
  String? code,
  MealSourceEntity source = MealSourceEntity.custom,
  MealNutrimentsEntity nutriments = const MealNutrimentsEntity(
    energyKcal100: 100,
    carbohydrates100: 10,
    fat100: 5,
    proteins100: 8,
    sugars100: null,
    saturatedFat100: null,
    fiber100: null,
  ),
}) => MealEntity(
  code: code,
  name: name,
  url: null,
  mealQuantity: '100',
  mealUnit: 'g',
  servingQuantity: null,
  servingUnit: null,
  servingSize: null,
  nutriments: nutriments,
  source: source,
);

IntakeEntity intake(String id, double grams, DateTime when, {MealEntity? m}) =>
    IntakeEntity(
      id: id,
      unit: 'g',
      amount: grams,
      type: IntakeTypeEntity.breakfast,
      meal: m ?? meal('food$id'),
      dateTime: when,
    );

void main() {
  group('trend live totals (GY 2026-12-24: diary 1668 vs trend 586)', () {
    final today = DateTime(2026, 12, 24);
    final snapshot = [
      TrackedDayEntity(
        day: today,
        calorieGoal: 2000,
        caloriesTracked: 586, // stale snapshot
        carbsTracked: 50,
        fatTracked: 20,
        proteinTracked: 30,
      ),
    ];

    test('add path: live sum replaces stale snapshot, goals kept', () {
      final days = liveTrackedDays(
        snapshotDays: snapshot,
        intakes: [
          intake('a', 1000, DateTime(2026, 12, 24, 8)), // 1000 kcal
          intake('b', 668, DateTime(2026, 12, 24, 12)), // 668 kcal
        ],
        dayStartOffsetMinutes: 0,
      );
      expect(days.single.caloriesTracked, closeTo(1668, 0.001));
      expect(days.single.calorieGoal, 2000);
      expect(days.single.proteinTracked, closeTo(133.44, 0.01));
    });

    test('edit and delete paths follow the intake list', () {
      final edited = liveTrackedDays(
        snapshotDays: snapshot,
        intakes: [intake('a', 500, DateTime(2026, 12, 24, 8))],
        dayStartOffsetMinutes: 0,
      );
      expect(edited.single.caloriesTracked, 500);
      final deleted = liveTrackedDays(
        snapshotDays: snapshot,
        intakes: const [],
        dayStartOffsetMinutes: 0,
      );
      expect(deleted.single.caloriesTracked, 0);
      expect(deleted.single.calorieGoal, 2000); // row/goals survive
    });

    test('intake day without snapshot row is synthesised with goals', () {
      final days = liveTrackedDays(
        snapshotDays: snapshot,
        intakes: [intake('a', 100, DateTime(2026, 12, 23, 8))],
        dayStartOffsetMinutes: 0,
      );
      expect(days.length, 2);
      final yesterday = days.firstWhere((d) => d.day.day == 23);
      expect(yesterday.caloriesTracked, 100);
      expect(yesterday.calorieGoal, 2000);
    });

    test('day-start offset files early-morning intake on prior day', () {
      final days = liveTrackedDays(
        snapshotDays: snapshot,
        intakes: [intake('a', 100, DateTime(2026, 12, 24, 2))],
        dayStartOffsetMinutes: 360, // 06:00 boundary
      );
      final filed = days.firstWhere((d) => d.caloriesTracked > 0);
      expect(filed.day.day, 23);
    });
  });

  group('daily panel visible selection', () {
    NutrientResult r(String id, {BudgetStatus status = BudgetStatus.ok}) =>
        NutrientResult(
          nutrientId: id,
          total: status == BudgetStatus.over ? 3000 : 10,
          lowerBudget: null,
          upperBudget: 2000,
          lowerStrength: null,
          upperStrength: BudgetStrength.official,
          scope: SourceScope.allSources,
          pureUpperLimit: true,
          upperLimitKind: UpperLimitKind.bounded,
          referencePointBudget: null,
          status: status,
          missingRecords: 0,
          note: null,
        );

    test('six defaults show, others hidden', () {
      final results = [
        r('sodium'),
        r('addedSugars'),
        r('saturatedFat'),
        r('energy'),
        r('protein'),
        r('fibre'),
        r('calcium'),
        r('iron'),
      ];
      final visible = dailyPanelVisibleResults(results, const {}, const {});
      expect(visible.map((e) => e.nutrientId), [
        'sodium',
        'addedSugars',
        'saturatedFat',
        'energy',
        'protein',
        'fibre',
      ]);
    });

    test('alarm-red promoted even when user hid it; user-on promoted', () {
      final results = [
        r('sodium'),
        r('calcium', status: BudgetStatus.over),
        r('iron'),
        r('zinc'),
      ];
      final visible = dailyPanelVisibleResults(results, const {}, const {
        NutrientPanelKeys.calcium: false,
        NutrientPanelKeys.iron: true,
      });
      expect(
        visible.map((e) => e.nutrientId),
        containsAll(['sodium', 'calcium', 'iron']),
      );
      expect(visible.map((e) => e.nutrientId), isNot(contains('zinc')));
    });

    test('user-off default stays hidden when not alarm', () {
      final visible = dailyPanelVisibleResults(
        [r('sodium'), r('protein')],
        const {},
        const {NutrientPanelKeys.sodium: false},
      );
      expect(visible.map((e) => e.nutrientId), ['protein']);
    });
  });

  group('search residuals', () {
    test('鸡蛋面 does not surface plain 鸡蛋 first', () {
      final results = searchLocalFoodLibrary('鸡蛋面');
      expect(results, isNotEmpty);
      expect(results.first.name, isNot('鸡蛋（生）'));
      expect(
        results.where((m) => m.name == '鸡蛋（生）'),
        isEmpty,
        reason: '鸡蛋面 is a different food from 鸡蛋',
      );
    });

    test('egg/milk prefix false positives gone', () {
      final egg = searchLocalFoodLibrary('egg');
      expect(
        egg.where((m) => (m.name ?? '').contains('茄')),
        isEmpty,
        reason: 'egg must not match eggplant',
      );
      final milk = searchLocalFoodLibrary('milk');
      expect(
        milk.where((m) => (m.name ?? '').contains('奶昔')),
        isEmpty,
        reason: 'milk must not match milkshake',
      );
      expect(milk.map((m) => m.name), contains('全脂牛奶'));
    });

    test('form-qualifier query still works: 菠菜熟', () {
      final results = searchLocalFoodLibrary('菠菜熟');
      expect(results, isNotEmpty);
      expect(results.first.name, contains('菠菜'));
    });

    test('own edited version tops library original even if sparser', () {
      final library = searchLocalFoodLibrary('鸡蛋');
      expect(library.first.name, '鸡蛋（生）');
      // Edited copy: same name, fresh identity, one corrected value,
      // far fewer nutrients than the library original.
      final edited = meal(
        '鸡蛋（生）',
        code: 'fresh-id-1',
        nutriments: const MealNutrimentsEntity(
          energyKcal100: 143,
          carbohydrates100: null,
          fat100: null,
          sugars100: null,
          saturatedFat100: null,
          fiber100: null,
          proteins100: 12.6,
        ),
      );
      final ordered = ownMealsFirst(candidates: [edited], library: library);
      expect(ordered.first.code, 'fresh-id-1');
      expect(ordered[1].name, '鸡蛋（生）'); // original second
    });

    test('sparse own food that is not an edit does not outrank library', () {
      final library = searchLocalFoodLibrary('鸡蛋');
      final sparse = meal(
        'Huevos',
        code: 'huevos-1',
        nutriments: const MealNutrimentsEntity(
          energyKcal100: 143,
          carbohydrates100: null,
          fat100: null,
          proteins100: null,
          sugars100: null,
          saturatedFat100: null,
          fiber100: null,
        ),
      );
      final ordered = ownMealsFirst(candidates: [sparse], library: library);
      expect(ordered.first.name, '鸡蛋（生）');
    });
  });

  group('recipe aggregation keeps extra + estimate marks', () {
    test('extra weighted, marks union, salt aggregated', () {
      final a = meal(
        'a',
        nutriments: const MealNutrimentsEntity(
          energyKcal100: 100,
          carbohydrates100: null,
          fat100: null,
          proteins100: null,
          sugars100: null,
          saturatedFat100: null,
          fiber100: null,
          salt100: 1,
          extraNutrients100: {'vitaminK2': 10, 'iodine': 20},
          estimatedNutrientIds: ['vitaminK2'],
        ),
      );
      final b = meal(
        'b',
        nutriments: const MealNutrimentsEntity(
          energyKcal100: 200,
          carbohydrates100: null,
          fat100: null,
          proteins100: null,
          sugars100: null,
          saturatedFat100: null,
          fiber100: null,
          salt100: 3,
          extraNutrients100: {'vitaminK2': 30},
          estimatedNutrientIds: ['energy'],
        ),
      );
      final result = ComputeRecipeNutritionUseCase().compute([
        RecipeIngredientEntity(
          snapshotMeal: a,
          amount: 100,
          unit: 'g',
          convertedAmountG: 100,
        ),
        RecipeIngredientEntity(
          snapshotMeal: b,
          amount: 100,
          unit: 'g',
          convertedAmountG: 100,
        ),
      ]);
      final per = result.perHundredG;
      expect(per.energyKcal100, 150);
      expect(per.salt100, 2);
      expect(per.extraNutrients100?['vitaminK2'], 20);
      expect(per.extraNutrients100?['iodine'], 10);
      expect(per.estimatedNutrientIds, containsAll(['vitaminK2', 'energy']));
    });
  });

  group('vitamin A RAE stamp', () {
    test('custom source with RAE stamp is not judged preformed', () {
      final m = meal(
        'off product edited',
        source: MealSourceEntity.custom,
        nutriments: const MealNutrimentsEntity(
          energyKcal100: 100,
          carbohydrates100: null,
          fat100: null,
          proteins100: null,
          sugars100: null,
          saturatedFat100: null,
          fiber100: null,
          vitaminA100: 800, // total RAE inherited from OFF
          extraNutrients100: {'vitaminATotalRAE': 800},
        ),
      );
      final record = budgetRecordFromIntake(
        intake('x', 100, DateTime(2026, 12, 24), m: m),
      );
      expect(record.amounts.containsKey('vitaminAPreformed'), isFalse);
    });

    test('explicit preformed extra still judged', () {
      final m = meal(
        'liver',
        nutriments: const MealNutrimentsEntity(
          energyKcal100: 100,
          carbohydrates100: null,
          fat100: null,
          proteins100: null,
          sugars100: null,
          saturatedFat100: null,
          fiber100: null,
          vitaminA100: 5000,
          extraNutrients100: {'vitaminAPreformed': 5000},
        ),
      );
      final record = budgetRecordFromIntake(
        intake('x', 100, DateTime(2026, 12, 24), m: m),
      );
      expect(record.amounts['vitaminAPreformed'], 5000);
    });
  });

  testWidgets('panel: show-more expands once, day/week keeps expanded', (
    tester,
  ) async {
    final m = meal(
      'x',
      nutriments: const MealNutrimentsEntity(
        energyKcal100: 500,
        carbohydrates100: 50,
        fat100: 10,
        proteins100: 20,
        sugars100: 5,
        saturatedFat100: 3,
        fiber100: 4,
        sodium100: 100,
        calcium100: 200,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: DailyNutrientPanel(
              intakes: [intake('a', 100, DateTime(2026, 12, 24, 8), m: m)],
              selectedDay: DateTime(2026, 12, 24),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    // Six defaults visible without any tap; calcium behind 显示更多.
    expect(find.textContaining('钠'), findsWidgets);
    expect(find.textContaining('显示更多'), findsOneWidget);
    await tester.tap(find.textContaining('显示更多'));
    await tester.pump();
    expect(find.textContaining('钙'), findsWidgets);
    expect(find.text('收起'), findsOneWidget);
    // Switch to week: expanded state kept (still 收起, not reset).
    await tester.tap(find.text('周'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.textContaining('每周营养素'), findsOneWidget);
    expect(find.text('收起'), findsOneWidget);
    await tester.tap(find.text('日'));
    await tester.pump();
    expect(find.text('今日营养素（EFSA）'), findsOneWidget);
    expect(find.text('收起'), findsOneWidget);
  });
}
