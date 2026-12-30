import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/data/data_source/custom_meal_data_source.dart';
import 'package:opennutritracker/core/data/data_source/recipe_data_source.dart';
import 'package:opennutritracker/core/data/dbo/meal_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_nutriments_dbo.dart';
import 'package:opennutritracker/core/data/dbo/recipe_dbo.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/domain/entity/recipe_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_intake_usecase.dart';
import 'package:opennutritracker/core/presentation/widgets/add_item_bottom_sheet.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/add_meal_type.dart';
import 'package:opennutritracker/features/add_meal/presentation/bloc/favourite_toggle_bloc.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/meal_item_card.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/generated/l10n.dart';

import '../helpers/fake_favourites.dart';

/// Audit 2026-12-22 items 5+6 (GY authorised):
/// 5. A pre-fix library-coded copy whose completeness is <= the
///    library original (value corrected / field dropped / mark
///    changed) must still surface in search as 我的 beside the
///    retained original, and be deletable.
/// 6. No fake deletes: a recipe card deletes the recipe itself; a
///    snapshot-only own entry (history/favourite, no template) is
///    explicitly not deletable; the home add sheet's recent card
///    disappears after deletion instead of lingering tappable.
void main() {
  // In-memory fakes, not Hive: testWidgets runs in a fake-async
  // zone where awaiting real Hive file IO deadlocks. The real
  // boxes' delete is already covered by
  // edit_new_entry_quantity_test; here the card's routing (which
  // box, cancel vs confirm, snapshot state) is what is under test.
  late _FakeCustomMealDataSource fakeCustom;
  late _FakeRecipeDataSource fakeRecipes;
  late FakeFavourites favourites;

  setUp(() {
    fakeCustom = _FakeCustomMealDataSource();
    fakeRecipes = _FakeRecipeDataSource();
    favourites = FakeFavourites();
    locator.registerFactory<FavouriteToggleBloc>(
      () => FavouriteToggleBloc(favourites.get, favourites.toggle),
    );
    locator.registerSingleton<CustomMealDataSource>(fakeCustom);
    locator.registerSingleton<RecipeDataSource>(fakeRecipes);
  });

  tearDown(() async {
    await locator.reset();
    await favourites.dispose();
  });

  MealEntity libraryEgg() => searchLocalFoodLibrary('鸡蛋').first;

  /// The library egg with selected fields changed, still carrying
  /// the library identity as the pre-fix edit path saved it.
  MealEntity eggVariant({
    double? sodium,
    bool dropMicros = false,
    List<String>? estimatedIds,
    Map<String, double>? extra,
  }) {
    final egg = libraryEgg();
    final n = egg.nutriments;
    return MealEntity(
      code: egg.code,
      name: egg.name,
      brands: egg.brands,
      url: null,
      mealQuantity: egg.mealQuantity,
      mealUnit: egg.mealUnit,
      servingQuantity: egg.servingQuantity,
      servingUnit: egg.servingUnit,
      servingSize: egg.servingSize,
      nutriments: MealNutrimentsEntity(
        energyKcal100: n.energyKcal100,
        carbohydrates100: n.carbohydrates100,
        fat100: n.fat100,
        proteins100: n.proteins100,
        sugars100: n.sugars100,
        saturatedFat100: n.saturatedFat100,
        fiber100: n.fiber100,
        monounsaturatedFat100: n.monounsaturatedFat100,
        polyunsaturatedFat100: n.polyunsaturatedFat100,
        transFat100: n.transFat100,
        cholesterol100: n.cholesterol100,
        sodium100: sodium ?? n.sodium100,
        salt100: n.salt100,
        potassium100: dropMicros ? null : n.potassium100,
        magnesium100: dropMicros ? null : n.magnesium100,
        calcium100: dropMicros ? null : n.calcium100,
        iron100: dropMicros ? null : n.iron100,
        zinc100: dropMicros ? null : n.zinc100,
        phosphorus100: dropMicros ? null : n.phosphorus100,
        vitaminA100: n.vitaminA100,
        vitaminC100: n.vitaminC100,
        vitaminD100: n.vitaminD100,
        vitaminB6100: n.vitaminB6100,
        vitaminB12100: n.vitaminB12100,
        niacin100: n.niacin100,
        dryResidue100: n.dryResidue100,
        bicarbonate100: n.bicarbonate100,
        chloride100: n.chloride100,
        extraNutrients100: extra ?? n.extraNutrients100,
        estimatedNutrientIds: estimatedIds ?? n.estimatedNutrientIds,
      ),
      source: MealSourceEntity.custom,
      detailed: true,
    );
  }

  List<MealEntity> searchEggWith(MealEntity candidate) => ownMealsFirst(
    candidates: [candidate],
    library: searchLocalFoodLibrary('鸡蛋'),
  );

  group('audit 5: library copy at <= completeness surfaces as own', () {
    test('supplemented copy (water 76.15) first, original second', () {
      final egg = libraryEgg();
      final supplemented = eggVariant(
        extra: {...?egg.nutriments.extraNutrients100, 'water': 76.15},
      );
      final ranked = searchEggWith(supplemented);
      expect(ranked.first.nutriments.extraNutrients100?['water'], 76.15);
      expect(mealOriginBadge(ranked.first), '我的');
      expect(ranked[1].code, 'library:鸡蛋（生）');
      expect(ranked[1].nutriments.extraNutrients100?['water'], isNull);
      expect(mealOriginBadge(ranked[1]), '食物库');
    });

    test('equal completeness (sodium corrected) is not swallowed', () {
      final corrected = eggVariant(sodium: 999);
      expect(
        mealNutrientCompleteness(corrected),
        mealNutrientCompleteness(libraryEgg()),
      );
      final ranked = searchEggWith(corrected);
      final eggs = ranked.where((m) => m.code == 'library:鸡蛋（生）').toList();
      expect(eggs, hasLength(2), reason: 'own copy + retained original');
      expect(eggs.first.nutriments.sodium100, 999);
      expect(mealOriginBadge(eggs.first), '我的');
      expect(isDeletableOwnMeal(eggs.first), isTrue);
      expect(mealOriginBadge(eggs[1]), '食物库');
      expect(isDeletableOwnMeal(eggs[1]), isFalse);
    });

    test('lower completeness (wrong fields dropped) is not swallowed', () {
      final trimmed = eggVariant(dropMicros: true);
      expect(
        mealNutrientCompleteness(trimmed),
        lessThan(mealNutrientCompleteness(libraryEgg())),
      );
      final ranked = searchEggWith(trimmed);
      final eggs = ranked.where((m) => m.code == 'library:鸡蛋（生）').toList();
      expect(eggs, hasLength(2), reason: 'own copy + retained original');
      final own = eggs.where((m) => mealOriginBadge(m) == '我的').toList();
      expect(own, hasLength(1));
      expect(own.single.nutriments.calcium100, isNull);
      expect(isDeletableOwnMeal(own.single), isTrue);
    });

    test('mark-only change (estimate unmarked) is not swallowed', () {
      final egg = libraryEgg();
      final unmarked = eggVariant(
        estimatedIds: [...?egg.nutriments.estimatedNutrientIds]
          ..remove('sodium'),
      );
      expect(mealNutrientCompleteness(unmarked), mealNutrientCompleteness(egg));
      final ranked = searchEggWith(unmarked);
      final eggs = ranked.where((m) => m.code == 'library:鸡蛋（生）').toList();
      expect(eggs, hasLength(2));
      expect(mealOriginBadge(eggs.first), '我的');
    });

    test('unedited library snapshot still deduplicates to the original', () {
      final ranked = searchEggWith(libraryEgg());
      expect(ranked.where((m) => m.code == 'library:鸡蛋（生）'), hasLength(1));
      expect(mealOriginBadge(ranked.first), '食物库');
    });
  });

  Future<void> pumpCard(
    WidgetTester tester,
    MealEntity meal, {
    VoidCallback? onDeleted,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.supportedLocales,
        locale: const Locale('zh'),
        home: Scaffold(
          body: MealItemCard(
            day: DateTime(2026, 12, 22),
            mealEntity: meal,
            addMealType: AddMealType.lunchType,
            usesImperialUnits: false,
            onDeleted: onDeleted,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openMenuAndTap(WidgetTester tester, String label) async {
    await tester.tap(find.byKey(const Key('own-meal-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  group('audit 6: no fake deletes', () {
    testWidgets('recipe card deletes the recipe itself; cancel keeps it', (
      tester,
    ) async {
      final dbo = RecipeDBO(
        id: 'recipe-1',
        name: '我的食谱',
        description: null,
        ingredients: [],
        totalWeightG: 100,
        aggregatedNutrimentsPer100: MealNutrimentsDBO(
          energyKcal100: 100,
          carbohydrates100: 10,
          fat100: 5,
          proteins100: 5,
          sugars100: null,
          saturatedFat100: null,
          fiber100: null,
        ),
        createdAt: DateTime(2026, 12, 22),
        updatedAt: DateTime(2026, 12, 22),
        servingsCount: null,
        tags: null,
        imagePath: null,
      );
      fakeRecipes.recipes.add(dbo);
      var deletedCalls = 0;
      await pumpCard(
        tester,
        RecipeEntity.fromDBO(dbo).toMealEntity(),
        onDeleted: () => deletedCalls++,
      );
      expect(find.text('我的'), findsOneWidget);

      // Cancel must not delete.
      await openMenuAndTap(tester, '删除食谱');
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      expect(fakeRecipes.recipes.length, 1);
      expect(deletedCalls, 0);

      // Confirm deletes the recipe body, not the custom box.
      await openMenuAndTap(tester, '删除食谱');
      await tester.tap(find.byKey(const Key('own-meal-delete-confirm')));
      await tester.pumpAndSettle();
      expect(fakeRecipes.recipes.length, 0);
      expect(deletedCalls, 1);
    });

    testWidgets('snapshot-only own entry is explicitly not deletable', (
      tester,
    ) async {
      final snapshot = MealEntity(
        code: 'gone-template',
        name: '旧条目',
        url: null,
        mealQuantity: '100',
        mealUnit: 'g',
        servingQuantity: null,
        servingUnit: null,
        servingSize: null,
        nutriments: const MealNutrimentsEntity(
          energyKcal100: 100,
          carbohydrates100: 10,
          fat100: 5,
          proteins100: 5,
          sugars100: null,
          saturatedFat100: null,
          fiber100: null,
        ),
        source: MealSourceEntity.custom,
        detailed: true,
      );
      await pumpCard(tester, snapshot);
      await tester.tap(find.byKey(const Key('own-meal-menu')));
      await tester.pumpAndSettle();
      expect(find.text('仅历史/收藏快照，无模板可删'), findsOneWidget);
      expect(find.text('删除我的条目'), findsNothing);
      // Dismiss the menu, then long-press explains instead of deleting.
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await tester.longPress(find.byType(MealItemCard));
      await tester.pumpAndSettle();
      expect(find.text('无模板可删'), findsOneWidget);
    });

    testWidgets('template card: cancel keeps, confirm deletes template', (
      tester,
    ) async {
      final meal = eggVariant(sodium: 999);
      fakeCustom.meals.add(MealDBO.fromMealEntity(meal));
      var deletedCalls = 0;
      await pumpCard(tester, meal, onDeleted: () => deletedCalls++);

      await openMenuAndTap(tester, '删除我的条目');
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      expect(fakeCustom.meals.length, 1);
      expect(deletedCalls, 0);

      await openMenuAndTap(tester, '删除我的条目');
      await tester.tap(find.byKey(const Key('own-meal-delete-confirm')));
      await tester.pumpAndSettle();
      expect(fakeCustom.meals.length, 0);
      expect(deletedCalls, 1);
    });

    testWidgets('home add sheet recent card disappears after deletion', (
      tester,
    ) async {
      final meal = MealEntity(
        code: 'recent-own',
        name: '最近条目',
        url: null,
        mealQuantity: '100',
        mealUnit: 'g',
        servingQuantity: null,
        servingUnit: null,
        servingSize: null,
        nutriments: const MealNutrimentsEntity(
          energyKcal100: 100,
          carbohydrates100: 10,
          fat100: 5,
          proteins100: 5,
          sugars100: null,
          saturatedFat100: null,
          fiber100: null,
        ),
        source: MealSourceEntity.custom,
        detailed: true,
      );
      fakeCustom.meals.add(MealDBO.fromMealEntity(meal));
      locator.registerSingleton<GetIntakeUsecase>(
        _FakeGetIntakeUsecase([
          IntakeEntity(
            id: 'intake-1',
            unit: 'g',
            amount: 100,
            type: IntakeTypeEntity.lunch,
            meal: meal,
            dateTime: DateTime(2026, 12, 22, 12),
          ),
        ]),
      );
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.supportedLocales,
          locale: const Locale('zh'),
          home: Scaffold(
            body: SingleChildScrollView(
              child: AddItemBottomSheet(day: DateTime(2026, 12, 22)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('最近条目'), findsOneWidget);

      await openMenuAndTap(tester, '删除我的条目');
      await tester.tap(find.byKey(const Key('own-meal-delete-confirm')));
      await tester.pumpAndSettle();
      expect(fakeCustom.meals.length, 0);
      expect(
        find.textContaining('最近条目'),
        findsNothing,
        reason: 'deleted recent card must not linger tappable in the sheet',
      );
    });
  });
}

class _FakeGetIntakeUsecase implements GetIntakeUsecase {
  final List<IntakeEntity> recent;
  _FakeGetIntakeUsecase(this.recent);

  @override
  Future<List<IntakeEntity>> getRecentIntake() async => recent;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('Unexpected call: ${invocation.memberName}');
}

class _FakeCustomMealDataSource implements CustomMealDataSource {
  final List<MealDBO> meals = [];

  @override
  List<MealDBO> getAllCustomMeals() => List.of(meals);

  @override
  Future<void> deleteCustomMeal(String mealKey) async {
    meals.removeWhere((m) => (m.code ?? m.name) == mealKey);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('Unexpected call: ${invocation.memberName}');
}

class _FakeRecipeDataSource implements RecipeDataSource {
  final List<RecipeDBO> recipes = [];

  @override
  List<RecipeDBO> getAllRecipes() => List.of(recipes);

  @override
  RecipeDBO? getRecipeById(String id) {
    for (final recipe in recipes) {
      if (recipe.id == id) return recipe;
    }
    return null;
  }

  @override
  Future<void> deleteRecipe(String id) async {
    recipes.removeWhere((r) => r.id == id);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('Unexpected call: ${invocation.memberName}');
}
