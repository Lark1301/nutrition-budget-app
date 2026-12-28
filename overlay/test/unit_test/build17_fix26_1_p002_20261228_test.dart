// fix26.1 P0-02 only: manual LOD persistence, paste num-map
// boundary, drained selector default/recalc persistence.
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/json_meal_importer.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/drained_basis_selector.dart';
import 'package:opennutritracker/features/edit_meal/presentation/bloc/edit_meal_bloc.dart';
import 'package:opennutritracker/core/data/data_source/custom_meal_data_source.dart';
import 'package:opennutritracker/core/data/repository/config_repository.dart';
import 'package:opennutritracker/core/data/repository/favourite_meal_repository.dart';
import 'package:opennutritracker/core/data/repository/intake_repository.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
class _FakeGetConfigUsecase implements GetConfigUsecase { @override dynamic noSuchMethod(Invocation i)=>super.noSuchMethod(i); }
class _FakeCustomMealDataSource implements CustomMealDataSource { @override dynamic noSuchMethod(Invocation i)=>super.noSuchMethod(i); }
class _FakeConfigRepository implements ConfigRepository { @override dynamic noSuchMethod(Invocation i)=>super.noSuchMethod(i); }
class _FakeFavouriteMealRepository implements FavouriteMealRepository { @override dynamic noSuchMethod(Invocation i)=>super.noSuchMethod(i); }
class _FakeIntakeRepository implements IntakeRepository { @override dynamic noSuchMethod(Invocation i)=>super.noSuchMethod(i); }

MealEntity _meal({Map<String, double>? extra}) => MealEntity(
  code: 'qa-p002',
  name: '金枪鱼罐头（水浸）',
  url: null,
  mealQuantity: '100',
  mealUnit: 'g',
  servingQuantity: 100,
  servingUnit: 'g',
  servingSize: '100g',
  nutriments: MealNutrimentsEntity(
    energyKcal100: 100,
    carbohydrates100: 0,
    fat100: 0,
    proteins100: 20,
    sugars100: 0,
    saturatedFat100: 0,
    fiber100: 0,
    extraNutrients100: extra,
  ),
  source: MealSourceEntity.custom,
);

void main() {
  test('BUILD stamp fix26.1', () {
    expect(AppConst.buildTag, '20261227-17.fix26.1');
  });

  test('1 manual cadmium <1 persists interval [0,1) via edit save path', () {
    final bloc = EditMealBloc(_FakeGetConfigUsecase(),_FakeCustomMealDataSource(),_FakeConfigRepository(),_FakeFavouriteMealRepository(),_FakeIntakeRepository());
    final meal = bloc.createNewMealEntity(
      _meal(),
      'QA镉',
      '',
      '100',
      '100',
      '100',
      'g',
      '100',
      '0',
      '0',
      '20',
      nutrientTexts: const {'cadmium': '<1'},
    );
    final extra = meal.nutriments.extraNutrients100;
    expect(extra?['cadmium'], 1);
    expect(extra?['lod:cadmium'], 1);
    expect(extra?['lodOpen:cadmium'], 1);
  });

  test('1 import cadmium <1 same interval path', () {
    final result = JsonMealImporter.parse(
      '[{"name":"QA镉","kcal":100,"protein":20,"carbs":0,"fat":0,'
      '"amount":100,"cadmium":"<1"}]',
    );
    expect(result.errors, isEmpty);
    final extra = result.intakes.single.meal.nutriments.extraNutrients100;
    expect(extra?['cadmium'], 1);
    expect(extra?['lod:cadmium'], 1);
    expect(extra?['lodOpen:cadmium'], 1);
  });

  test('1 weekly headline title is interval form, not bare upper bound', () {
    final r = NutrientResult(
      nutrientId: 'cadmium',
      total: 1,
      lowerBudget: null,
      upperBudget: 10,
      lowerStrength: null,
      upperStrength: null,
      scope: SourceScope.allSources,
      pureUpperLimit: true,
      upperLimitKind: UpperLimitKind.bounded,
      referencePointBudget: null,
      status: BudgetStatus.ok,
      missingRecords: 0,
      note: null,
      weeklyCumulative: true,
      validDays: 1,
      recordedDays: 1,
    );
    final h = budgetHeadlineZh(
      r,
      weekly: true,
      percentLabelBase: '占周参考',
      lodIntervalWidth: 1,
      lodUpperOpen: true,
    );
    expect(h.amountText, contains('[0.0, 1.0)'));
    expect(h.amountText.startsWith('1'), isFalse);
  });

  test('2 copyWith accepts Map<String,num> and normalizes to double', () {
    final n = MealNutrimentsEntity.empty().copyWith(
      extraNutrients100: <String, num>{'cadmium': 1, 'lod:cadmium': 1.0},
    );
    expect(n.extraNutrients100, isA<Map<String, double>>());
    expect(n.extraNutrients100?['cadmium'], 1.0);
  });

  test('3 drained default by name, change recalcs marker and persists', () {
    expect(drainedBasisPickFor(null, '金枪鱼罐头（水浸）'), 'drained');
    expect(drainedBasisPickFor(null, '番茄汤罐头'), 'total');
    expect(
      drainedBasisPickFor(const {'drainedBasis': 0}, '金枪鱼罐头（水浸）'),
      'total',
    );
    final changed = applyDrainedBasis(_meal(), 'total');
    expect(changed.nutriments.extraNutrients100?['drainedBasis'], 0);
    expect(
      changed.nutriments.extraNutrients100?.containsKey('drainedBasisAssumed'),
      isFalse,
    );
    // Round-trip through JSON extra map (int values) keeps basis.
    final restored = MealNutrimentsEntity.extraNutrientsFromJson(
      changed.nutriments.extraNutrientsToJson(),
    );
    expect(drainedBasisPickFor(restored, changed.name ?? ''), 'total');
  });
}
