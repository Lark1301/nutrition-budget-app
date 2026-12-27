// Regression tests for audit 2026-12-22 items 2 (share loses
// micronutrients / whole-day import lands in one meal, §13) and 4
// (paste parser ignores unit suffixes, §5). GY authorised the fix
// 2026-12-22; these tests pin the repaired behaviour permanently.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/data/data_source/custom_meal_data_source.dart';
import 'package:opennutritracker/core/data/dbo/meal_dbo.dart';
import 'package:opennutritracker/core/data/repository/recipe_repository.dart';
import 'package:opennutritracker/core/domain/entity/app_theme_entity.dart';
import 'package:opennutritracker/core/domain/entity/config_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/domain/entity/recipe_entity.dart';
import 'package:opennutritracker/core/domain/entity/recipe_ingredient_entity.dart';
import 'package:opennutritracker/core/domain/usecase/compute_recipe_nutrition_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/save_recipe_usecase.dart';
import 'package:opennutritracker/core/utils/energy_unit_provider.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/add_meal_type.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/calendar_day_bloc.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/diary_bloc.dart';
import 'package:opennutritracker/features/home/domain/entity/shared_meal_payload.dart';
import 'package:opennutritracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:opennutritracker/features/home/presentation/widgets/shared_meal_importer.dart';
import 'package:opennutritracker/features/meal_detail/presentation/bloc/meal_detail_bloc.dart';
import 'package:opennutritracker/features/recipes/domain/entity/shared_recipe_payload.dart';
import 'package:opennutritracker/features/recipes/presentation/bloc/recipes_bloc.dart';
import 'package:opennutritracker/features/scanner/domain/usecase/search_product_by_barcode_usecase.dart';
import 'package:opennutritracker/features/settings/presentation/bloc/custom_meals_bloc.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:provider/provider.dart';

MealNutrimentsEntity _nutriments({
  double? calcium,
  double? zinc,
  Map<String, double>? extra,
  List<String>? estimated,
}) => MealNutrimentsEntity(
  energyKcal100: 143,
  carbohydrates100: 0.72,
  fat100: 9.51,
  proteins100: 12.56,
  sugars100: 0.37,
  saturatedFat100: 3.126,
  fiber100: 0,
  transFat100: 0.038,
  sodium100: 142,
  salt100: 0.355,
  potassium100: 138,
  calcium100: calcium,
  vitaminB12100: 0.89,
  zinc100: zinc,
  extraNutrients100: extra,
  estimatedNutrientIds: estimated,
);

MealEntity _meal(
  String name, {
  MealSourceEntity source = MealSourceEntity.custom,
  String? code,
  MealNutrimentsEntity? nutriments,
}) => MealEntity(
  code: code ?? name,
  name: name,
  url: null,
  mealQuantity: null,
  mealUnit: 'g',
  servingQuantity: null,
  servingUnit: null,
  servingSize: null,
  nutriments: nutriments ?? _nutriments(calcium: 56),
  source: source,
);

IntakeEntity _intake(
  IntakeTypeEntity type,
  MealEntity meal, {
  double amount = 100,
}) => IntakeEntity(
  id: '${type.name}-${meal.name}',
  unit: 'g',
  amount: amount,
  type: type,
  meal: meal,
  dateTime: DateTime(2026, 12, 22),
);

RecipeEntity _recipe() => RecipeEntity(
  id: 'recipe-1',
  name: '鸡蛋羹',
  description: null,
  servingsCount: null,
  ingredients: [
    RecipeIngredientEntity(
      snapshotMeal: _meal('鸡蛋'),
      amount: 100,
      unit: 'g',
      convertedAmountG: 100,
    ),
  ],
  totalWeightG: 100,
  aggregatedNutrimentsPer100: _nutriments(
    calcium: 56,
    extra: {'vitaminK2': 10},
    estimated: ['potassium'],
  ),
  createdAt: DateTime(2026, 12, 22),
  updatedAt: DateTime(2026, 12, 22),
);

class _RecipeRepo extends Fake implements RecipeRepository {
  @override
  RecipeEntity? getRecipeById(String id) => id == 'recipe-1' ? _recipe() : null;
}

/// Breakfast custom + lunch OFF + dinner recipe + supplement, the
/// whole-day shape that used to lose micros and land in one meal.
SharedMealPayload _wholeDayPayload() => SharedMealPayload.fromIntakeList([
  _intake(
    IntakeTypeEntity.breakfast,
    _meal(
      '鸡蛋',
      nutriments: _nutriments(
        calcium: 56,
        extra: {'vitaminK2': 0.3},
        estimated: ['potassium'],
      ),
    ),
    amount: 50,
  ),
  _intake(
    IntakeTypeEntity.lunch,
    _meal(
      '牛奶',
      source: MealSourceEntity.off,
      code: '8410000000000',
      nutriments: _nutriments(calcium: 120),
    ),
    amount: 200,
  ),
  _intake(
    IntakeTypeEntity.dinner,
    _meal('鸡蛋羹', source: MealSourceEntity.recipe, code: 'recipe-1'),
    amount: 150,
  ),
  _intake(
    IntakeTypeEntity.supplement,
    _meal(
      'D3+K2',
      nutriments: _nutriments(extra: {'vitaminD3': 25, 'vitaminK2': 100}),
    ),
    amount: 1,
  ),
], recipeRepository: _RecipeRepo());

void main() {
  group('audit §13 share payload carries meal type + full nutriments', () {
    test(
      'whole-day round-trip keeps types, micros, extra, marks, small values',
      () {
        final decoded = SharedMealPayload.fromJsonString(
          _wholeDayPayload().toJsonString(),
        );

        expect(decoded.items.map((i) => i.intakeType), [
          IntakeTypeEntity.breakfast,
          IntakeTypeEntity.supplement,
        ]);
        final egg = decoded.items.first;
        expect(egg.nutriments.calcium100, 56);
        expect(egg.nutriments.salt100, 0.355);
        expect(egg.nutriments.sodium100, 142);
        // Small quantities must not be rounded to 0 / 1 decimal.
        expect(egg.nutriments.transFat100, 0.038);
        expect(egg.nutriments.vitaminB12100, 0.89);
        expect(egg.nutriments.extraNutrients100, {'vitaminK2': 0.3});
        expect(egg.nutriments.estimatedNutrientIds, ['potassium']);
        expect(egg.toMealEntity().nutriments.calcium100, 56);

        final supplement = decoded.items.last;
        expect(supplement.nutriments.extraNutrients100, {
          'vitaminD3': 25.0,
          'vitaminK2': 100.0,
        });

        final off = decoded.offRefs.single;
        expect(off.intakeType, IntakeTypeEntity.lunch);
        expect(off.snapshot?.nutriments.calcium100, 120);
        expect(off.snapshot?.intakeType, IntakeTypeEntity.lunch);

        final recipe = decoded.recipes.single;
        expect(recipe.intakeType, IntakeTypeEntity.dinner);
        expect(recipe.recipe.ingredients.single.nutriments.calcium100, 56);
        expect(recipe.recipe.aggregatedNutriments.extraNutrients100, {
          'vitaminK2': 10.0,
        });
        expect(recipe.recipe.aggregatedNutriments.estimatedNutrientIds, [
          'potassium',
        ]);
      },
    );

    test('OFF snapshot wins over fetched record, fetched fills gaps', () {
      final decoded = SharedMealPayload.fromJsonString(
        _wholeDayPayload().toJsonString(),
      );
      final snapshot = decoded.offRefs.single.snapshot!;
      final fetched = _meal(
        'Fetched milk',
        source: MealSourceEntity.off,
        code: '8410000000000',
        nutriments: _nutriments(calcium: 10, zinc: 2),
      );
      final merged = mergeSharedOffSnapshot(fetched, snapshot);
      expect(merged.nutriments.calcium100, 120); // sender's logged value
      expect(merged.nutriments.zinc100, 2); // gap filled from fetch
      expect(merged.name, '牛奶');
      // Offline fallback: snapshot alone is a usable OFF meal.
      final fallback = snapshot.toMealEntity();
      expect(fallback.source, MealSourceEntity.off);
      expect(fallback.code, '8410000000000');
      expect(fallback.nutriments.calcium100, 120);
    });

    test('v1 / v2 / bare-JSON old codes still parse, type absent', () {
      final v1 = SharedMealPayload.fromJsonString(
        '[1,[],[["鸡蛋",null,"g",50,143,0.7,9.5,12.6,0.4,3.1,0,null,null]]]',
      );
      expect(v1.items.single.name, '鸡蛋');
      expect(v1.items.single.intakeType, isNull);
      expect(v1.items.single.nutriments.calcium100, isNull);

      final v2 = SharedMealPayload.fromJsonString(
        '[2,[["8410",200,"ml"]],'
        '[["牛奶",null,"ml",200,64,4.8,3.6,3.3,4.8,2.3,0,null,null,"custom",null]],[]]',
      );
      expect(v2.offRefs.single.barcode, '8410');
      expect(v2.offRefs.single.intakeType, isNull);
      expect(v2.offRefs.single.snapshot, isNull);
      expect(v2.items.single.intakeType, isNull);
      expect(v2.items.single.energyKcal100, 64);
    });

    test('recipe-only share round-trips ingredient micros', () {
      final decoded = SharedRecipePayload.fromJsonString(
        SharedRecipePayload.fromRecipe(_recipe()).toJsonString(),
      );
      expect(decoded.ingredients.single.nutriments.calcium100, 56);
      expect(decoded.ingredients.single.nutriments.vitaminB12100, 0.89);
      expect(
        decoded
            .toRecipeEntity()
            .ingredients
            .single
            .snapshotMeal
            .nutriments
            .calcium100,
        56,
      );
    });
  });

  group('audit §5 paste parser unit suffixes', () {
    test('text dedicated fields convert unit suffixes', () {
      expect(parseNutritionLabelPaste('钙 0.12g').calciumMg100, 120);
      expect(parseNutritionLabelPaste('钙 120mg').calciumMg100, 120);
      expect(parseNutritionLabelPaste('钙120毫克').calciumMg100, 120);
      expect(parseNutritionLabelPaste('盐 500mg').salt100, 0.5);
      expect(parseNutritionLabelPaste('钠 0.4g').sodiumMg100, 400);
      expect(parseNutritionLabelPaste('蛋白质 5000mg').proteins100, 5);
      expect(parseNutritionLabelPaste('calcium 0.12 g').calciumMg100, 120);
      // Lone value line under the heading keeps its unit too.
      expect(parseNutritionLabelPaste('钙\n0.12g').calciumMg100, 120);
      // NRV percentage is not an amount.
      expect(parseNutritionLabelPaste('钙 15%').calciumMg100, isNull);
    });

    test('JSON dedicated string fields convert unit suffixes', () {
      final parsed = parseNutritionLabelPaste(
        '{"per100":{"calciumMg":"0.12 g","salt":"500 mg",'
        '"sugars":"5000 mg","vitaminDUg":"0.025 mg","sodiumMg":"0.4g"}}',
      );
      expect(parsed.calciumMg100, 120);
      expect(parsed.salt100, 0.5);
      expect(parsed.sugars100, 5);
      expect(parsed.vitaminDUg100, 25);
      expect(parsed.sodiumMg100, 400);
    });

    test('water volume units are not truncated', () {
      expect(
        parseNutritionLabelPaste('water 500ml').extraNutrients100['water'],
        500,
      );
      expect(
        parseNutritionLabelPaste('water 0.5l').extraNutrients100['water'],
        500,
      );
      expect(
        parseNutritionLabelPaste('水500ml').extraNutrients100['water'],
        500,
      );
    });

    test('glued generic vitamin D is not swallowed by D2 alias', () {
      final glued = parseNutritionLabelPaste('维生素D25µg');
      expect(glued.vitaminDUg100, 25);
      expect(glued.extraNutrients100.containsKey('vitaminD2'), isFalse);
      // Separated split forms still land on D2/D3.
      expect(
        parseNutritionLabelPaste('维生素D2 5µg').extraNutrients100['vitaminD2'],
        5,
      );
      expect(
        parseNutritionLabelPaste('维生素D3 25µg').extraNutrients100['vitaminD3'],
        25,
      );
    });

    test('added sugars do not also fill total sugars', () {
      final onlyAdded = parseNutritionLabelPaste('添加糖5g');
      expect(onlyAdded.extraNutrients100['addedSugars'], 5);
      expect(onlyAdded.sugars100, isNull);

      final both = parseNutritionLabelPaste('糖5g，添加糖3g');
      expect(both.sugars100, 5);
      expect(both.extraNutrients100['addedSugars'], 3);

      final english = parseNutritionLabelPaste('added sugars 5g');
      expect(english.extraNutrients100['addedSugars'], 5);
      expect(english.sugars100, isNull);

      // Same tail-of-longer-label class: saturated fat is not total fat.
      final saturated = parseNutritionLabelPaste('饱和脂肪3g');
      expect(saturated.saturatedFat100, 3);
      expect(saturated.fat100, isNull);
    });
  });

  group('audit §13 whole-day import landing', () {
    late _Intakes intakes;
    late _Recipes recipes;

    setUp(() {
      intakes = _Intakes();
      recipes = _Recipes();
      locator.registerSingleton<GetConfigUsecase>(_Config());
      locator.registerSingleton<CustomMealDataSource>(_Meals());
      locator.registerSingleton<SearchProductByBarcodeUseCase>(_Barcode());
      locator.registerSingleton<MealDetailBloc>(intakes);
      locator.registerSingleton<SaveRecipeUseCase>(recipes);
      locator.registerSingleton<ComputeRecipeNutritionUseCase>(
        ComputeRecipeNutritionUseCase(),
      );
      locator.registerSingleton<HomeBloc>(_HomeBloc());
      locator.registerSingleton<DiaryBloc>(_DiaryBloc());
      locator.registerSingleton<CalendarDayBloc>(_CalendarDayBloc());
      locator.registerSingleton<RecipesBloc>(_RecipesBloc());
      locator.registerSingleton<CustomMealsBloc>(_CustomMealsBloc());
    });
    tearDown(() async => locator.reset());

    testWidgets(
      'each entry lands in its own meal with micros, receiver pick is snack',
      (tester) async {
        await tester.pumpWidget(
          ChangeNotifierProvider<EnergyUnitProvider>(
            create: (_) => EnergyUnitProvider(usesKilojoules: false),
            child: MaterialApp(
              localizationsDelegates: const [S.delegate],
              supportedLocales: S.supportedLocales,
              home: Scaffold(
                body: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => SharedMealImporter(
                      context,
                      IntakeTypeEntity.snack,
                      AddMealType.snackType,
                      DateTime(2026, 12, 22),
                    ).importCode(_wholeDayPayload().toJsonString()),
                    child: const Text('start'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('start'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.bySemanticsIdentifier('import-meal-preview-import'),
        );
        await tester.pumpAndSettle();

        // Prepare order: items, recipes, OFF refs.
        expect(intakes.types, [
          IntakeTypeEntity.breakfast,
          IntakeTypeEntity.supplement,
          IntakeTypeEntity.dinner,
          IntakeTypeEntity.lunch,
        ]);
        final byName = {for (final m in intakes.meals) m.name: m};
        expect(byName['鸡蛋']!.nutriments.calcium100, 56);
        expect(byName['鸡蛋']!.nutriments.estimatedNutrientIds, ['potassium']);
        expect(byName['D3+K2']!.nutriments.extraNutrients100?['vitaminD3'], 25);
        // OFF lunch: sender snapshot calcium beats the fetched record.
        expect(byName['牛奶']!.nutriments.calcium100, 120);
        expect(byName['鸡蛋羹']!.nutriments.calcium100, 56);
        expect(
          recipes
              .saved
              .single
              .ingredients
              .single
              .snapshotMeal
              .nutriments
              .calcium100,
          56,
        );
      },
    );
  });
}

class _Meals extends Fake implements CustomMealDataSource {
  final saved = <MealDBO>[];
  @override
  Future<void> saveCustomMeal(MealDBO value, {MealDBO? previous}) async =>
      saved.add(value);
}

class _Barcode extends Fake implements SearchProductByBarcodeUseCase {
  @override
  Future<MealEntity> searchProductByBarcode(String barcode) async => _meal(
    'Fetched milk',
    source: MealSourceEntity.off,
    code: barcode,
    nutriments: _nutriments(calcium: 10, zinc: 2),
  );
}

class _Intakes extends Fake implements MealDetailBloc {
  final meals = <MealEntity>[];
  final types = <IntakeTypeEntity>[];
  @override
  Future<void> addIntake(
    BuildContext context,
    String unit,
    String amountText,
    IntakeTypeEntity type,
    MealEntity meal,
    DateTime day, {
    bool countsAsRealRecord = true,
  }) async {
    meals.add(meal);
    types.add(type);
  }
}

class _Config extends Fake implements GetConfigUsecase {
  @override
  Future<ConfigEntity> getConfig() async =>
      ConfigEntity(true, true, false, AppThemeEntity.system);
}

class _Recipes extends Fake implements SaveRecipeUseCase {
  final saved = <RecipeEntity>[];
  @override
  Future<RecipeEntity> save(
    RecipeEntity recipe, {
    bool totalWeightOverridden = false,
  }) async {
    saved.add(recipe);
    return recipe;
  }
}

class _HomeBloc extends Fake implements HomeBloc {
  @override
  void add(dynamic event) {}
}

class _DiaryBloc extends Fake implements DiaryBloc {
  @override
  void add(dynamic event) {}
}

class _CalendarDayBloc extends Fake implements CalendarDayBloc {
  @override
  void add(dynamic event) {}
}

class _RecipesBloc extends Fake implements RecipesBloc {
  @override
  void add(dynamic event) {}
}

class _CustomMealsBloc extends Fake implements CustomMealsBloc {
  @override
  void add(dynamic event) {}
}
