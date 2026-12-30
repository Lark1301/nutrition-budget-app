import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/data/repository/recipe_repository.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/domain/entity/recipe_entity.dart';
import 'package:opennutritracker/core/domain/usecase/compute_recipe_nutrition_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/save_recipe_usecase.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';
import 'package:opennutritracker/core/data/data_source/custom_meal_data_source.dart';
import 'package:opennutritracker/core/data/dbo/meal_dbo.dart';
import 'package:opennutritracker/features/settings/domain/usecase/import_meals_csv_usecase.dart';
import 'package:opennutritracker/features/settings/domain/usecase/import_recipes_csv_usecase.dart';

// Row23 residual reopen (supervision spot-check 2026-12-30):
// 1. CSV web import silent failure — on web the picker hands back a
//    blob: URI, PlatformFile.path is null, and the importers that
//    read via File(path) returned null exactly like a cancelled
//    picker: no prompt, nothing imported, food not searchable.
// 2. Pollutant estimate deep-orange unverified — locked here with
//    the measured 85 + estimate 8 crossing construction (limit 91).

class _FakeRecipeRepository implements RecipeRepository {
  final List<RecipeEntity> saved = [];

  @override
  Future<void> saveRecipe(RecipeEntity recipe) async => saved.add(recipe);

  @override
  List<RecipeEntity> getAllRecipes() => List.of(saved);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('Unexpected call: ${invocation.memberName}');
}

/// Web-shaped pick: blob URI, no local path, bytes readable.
base class _WebPlatformFile extends PlatformFile {
  _WebPlatformFile(this.name, this._bytes);

  @override
  final String name;
  final Uint8List _bytes;

  @override
  Uri get uri => Uri.parse('blob:https://example.invalid/qa-fix2644');

  @override
  Never get xFile => throw UnimplementedError();

  @override
  int? lengthSync() => _bytes.length;

  @override
  Future<int> length() async => _bytes.length;

  @override
  Future<Uint8List> readAsBytes() async => _bytes;

  @override
  Stream<Uint8List> readAsByteStream() => Stream.value(_bytes);
}

class _FakeCustomMealDataSource implements CustomMealDataSource {
  final List<MealDBO> saved = [];

  @override
  List<MealDBO> getAllCustomMeals() => List.of(saved);

  @override
  Future<void> saveCustomMeal(MealDBO mealDBO, {MealDBO? previous}) async =>
      saved.add(mealDBO);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('Unexpected call: ${invocation.memberName}');
}

IntakeEntity _intake({
  required String name,
  required double methylmercury,
  bool estimated = false,
}) => IntakeEntity(
  id: name,
  unit: 'g',
  amount: 100,
  type: IntakeTypeEntity.breakfast,
  dateTime: DateTime(2026, 12, 29, 8),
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
      extraNutrients100: {'methylmercury': methylmercury},
      estimatedNutrientIds: estimated ? const ['methylmercury'] : null,
    ),
    source: MealSourceEntity.custom,
  ),
);

NutrientResult _methylmercuryResult({
  required double total,
  required int known,
  required int missing,
}) => NutrientResult(
  nutrientId: 'methylmercury',
  total: total,
  lowerBudget: null,
  upperBudget: 91,
  lowerStrength: null,
  upperStrength: BudgetStrength.official,
  scope: SourceScope.allSources,
  pureUpperLimit: true,
  upperLimitKind: UpperLimitKind.bounded,
  referencePointBudget: null,
  status: BudgetStatus.ok,
  missingRecords: missing,
  note: null,
  weeklyCumulative: true,
  windowDays: 7,
  validDays: 1,
  highestDayTotal: total,
  highestDay: DateTime(2026, 12, 29),
  inScopeRecordCount: known + missing,
  windowRecordCount: known + missing,
  knownRecordCount: known,
  recordedDays: 1,
);

void main() {
  test(
    'web blob pick (path null) imports recipe CSV, not silent null',
    () async {
      final repo = _FakeRecipeRepository();
      const csv =
          'recipe_name,recipe_description,recipe_servings,'
          'recipe_total_weight_g,recipe_tags,ingredient_name,'
          'ingredient_brands,ingredient_amount,ingredient_unit,'
          'ingredient_kcal_100,ingredient_carbs_100,ingredient_fat_100,'
          'ingredient_protein_100,ingredient_sugars_100,'
          'ingredient_sat_fat_100,ingredient_fiber_100\n'
          'QA2644,,,100,,Flour,,100,g,360,,,,,,\n';
      final usecase = ImportRecipesCsvUsecase(
        SaveRecipeUseCase(repo, ComputeRecipeNutritionUseCase()),
        pickFile: () async => _WebPlatformFile(
          'recipes.csv',
          Uint8List.fromList(utf8.encode(csv)),
        ),
      );
      final result = await usecase.importFromPickedFile();
      expect(result, isNotNull, reason: 'web pick must not read as cancelled');
      expect(result!.imported, 1);
      expect(repo.saved.single.name, 'QA2644');
    },
  );

  test(
    'web blob pick imports custom-food CSV LOD interval, searchable',
    () async {
      final store = _FakeCustomMealDataSource();
      const csv =
          'name,kcal_per_100g,carbs_per_100g,fiber_per_100g\n'
          'QA2644区间食物,100,<10,≤2\n';
      final usecase = ImportMealsCsvUsecase(
        store,
        pickFile: () async =>
            _WebPlatformFile('foods.csv', Uint8List.fromList(utf8.encode(csv))),
      );
      final result = await usecase.importFromPickedFile();
      expect(result, isNotNull, reason: 'web pick must not read as cancelled');
      expect(result!.imported, 1);
      expect(store.saved.single.name, 'QA2644区间食物');
      final extra = store.saved.single.nutriments.extraNutrients100;
      expect(extra?['lod:carbohydrates'], 10);
      expect(extra?['lodOpen:carbohydrates'], 1);
      expect(extra?['lod:fibre'], 2);
    },
  );

  test('cancelled pick still returns null, imports nothing', () async {
    final store = _FakeCustomMealDataSource();
    final usecase = ImportMealsCsvUsecase(store, pickFile: () async => null);
    expect(await usecase.importFromPickedFile(), isNull);
    expect(store.saved, isEmpty);
  });

  test('pollutant deep orange: measured 85 + estimate 8 crosses 91', () {
    final intakes = [
      _intake(name: 'QA实测鱼', methylmercury: 85),
      _intake(name: 'QA估算鱼', methylmercury: 8, estimated: true),
    ];
    final estimates = budgetEstimatesFromIntakes(intakes);
    expect(estimates['methylmercury']?.total, 8);
    final r = _methylmercuryResult(total: 85, known: 1, missing: 1);
    final headline = budgetHeadlineZh(
      r,
      weekly: true,
      estimate: estimates['methylmercury'],
      percentLabelBase: '占周参考',
    );
    expect(headline.amountText, contains('含估算可能超过上限'));
    expect(headline.amountText, contains('建议避免继续摄入'));
    expect(headline.amountText, isNot(contains('已超')));
    // Deep orange, never red: estimateOver, judgement measured-only.
    expect(
      nutrientAlarmState(r, combinedTotal: 85 + 8),
      NutrientAlarmState.estimateOver,
    );
  });

  test('pollutant deep orange: pure estimate over limit also triggers', () {
    final intakes = [
      _intake(name: 'QA纯估算鱼', methylmercury: 100, estimated: true),
    ];
    final estimates = budgetEstimatesFromIntakes(intakes);
    expect(estimates['methylmercury']?.total, 100);
    final r = _methylmercuryResult(total: 0, known: 0, missing: 1);
    final headline = budgetHeadlineZh(
      r,
      weekly: true,
      estimate: estimates['methylmercury'],
      percentLabelBase: '占周参考',
    );
    expect(headline.amountText, contains('含估算可能超过上限'));
    expect(headline.amountText, contains('建议避免继续摄入'));
    expect(
      nutrientAlarmState(r, combinedTotal: 100),
      NutrientAlarmState.estimateOver,
    );
  });

  test('BUILD three places fix26.44', () {
    expect(AppConst.buildTag, '20261227-17.fix26.44');
    expect(
      File(
        'lib/features/diary/presentation/widgets/panel_compute_cache.dart',
      ).readAsStringSync(),
      contains('20261227-17.fix26.44'),
    );
    expect(
      File('web/index.html').readAsStringSync(),
      contains('20261227-17.fix26.44'),
    );
  });
}
