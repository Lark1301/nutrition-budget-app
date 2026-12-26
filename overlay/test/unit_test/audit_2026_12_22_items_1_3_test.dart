import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/data/data_source/custom_meal_data_source.dart';
import 'package:opennutritracker/core/data/repository/config_repository.dart';
import 'package:opennutritracker/core/data/repository/favourite_meal_repository.dart';
import 'package:opennutritracker/core/data/repository/intake_repository.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_groups_form.dart';
import 'package:opennutritracker/features/edit_meal/presentation/bloc/edit_meal_bloc.dart';

class _Fake
    implements
        GetConfigUsecase,
        CustomMealDataSource,
        ConfigRepository,
        FavouriteMealRepository,
        IntakeRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Audit 2026-12-22 items 1+3 (§12 vitamin D edit double-count,
/// §6 preformed vitamin A judgement + ratio-estimate double count).
/// Permanent regression coverage for the edit-save path GY uses
/// with a D3 supplement: D3 10 edited and saved must still judge 10.
void main() {
  late EditMealBloc bloc;

  setUp(() {
    final fake = _Fake();
    bloc = EditMealBloc(fake, fake, fake, fake, fake);
  });

  tearDown(() async => bloc.close());

  MealNutrimentsEntity nutriments({
    double? sugars100,
    double? fat100,
    double? sodium100,
    double? salt100,
    double? vitaminA100,
    double? vitaminD100,
    Map<String, double>? extra,
    List<String>? estimatedIds,
  }) => MealNutrimentsEntity(
    energyKcal100: 100,
    carbohydrates100: 10,
    fat100: fat100,
    proteins100: 5,
    sugars100: sugars100,
    saturatedFat100: null,
    fiber100: null,
    sodium100: sodium100,
    salt100: salt100,
    vitaminA100: vitaminA100,
    vitaminD100: vitaminD100,
    extraNutrients100: extra,
    estimatedNutrientIds: estimatedIds,
  );

  MealEntity meal(
    MealNutrimentsEntity n, {
    String name = 'test food',
    MealSourceEntity source = MealSourceEntity.custom,
  }) => MealEntity(
    code: 'x',
    name: name,
    url: null,
    mealQuantity: '100',
    mealUnit: 'g',
    servingQuantity: null,
    servingUnit: null,
    servingSize: null,
    source: source,
    nutriments: n,
  );

  IntakeEntity intake(MealEntity m, {double amount = 100}) => IntakeEntity(
    id: 'test',
    unit: 'g',
    amount: amount,
    type: IntakeTypeEntity.breakfast,
    dateTime: DateTime(2026, 12, 22, 8),
    meal: m,
  );

  /// The edit-meal screen's save path: grouped-form controllers are
  /// passed to the bloc as raw texts (parent vitamin D = total).
  MealEntity editSave(MealEntity old, {Set<String>? estimatedIds}) {
    final controllers = createNutrientControllers(old.nutriments);
    addTearDown(() => disposeNutrientControllers(controllers));
    final nutrientTexts = <String, String>{
      for (final def in nutrientFieldCatalog)
        if (!const {
          'energy',
          'carbohydrates',
          'fat',
          'protein',
        }.contains(def.id))
          def.id: controllers[def.id]!.text,
    };
    return bloc.createNewMealEntity(
      old,
      old.name ?? 'test food',
      '',
      '100',
      '',
      '100',
      'g',
      '100',
      '10',
      '5',
      '5',
      vitaminDText: controllers['vitaminD']!.text,
      nutrientTexts: nutrientTexts,
      estimatedIds: estimatedIds,
    );
  }

  group('A: vitamin D edit-save never double-counts', () {
    test('D3 10 edited and saved still judges 10, not 20', () {
      final old = meal(nutriments(extra: {'vitaminD3': 10}));
      final saved = editSave(old);
      expect(saved.nutriments.vitaminD100, isNull); // remainder only
      expect(saved.nutriments.extraNutrients100?['vitaminD3'], 10);
      final record = budgetRecordFromIntake(intake(saved));
      expect(record.amounts['vitaminD'], 10);
    });

    test('unspecified remainder 5 + D3 10 survives edit-save (15)', () {
      final old = meal(nutriments(vitaminD100: 5, extra: {'vitaminD3': 10}));
      // Form parent shows the total, remainder smaller than the
      // split must not be clamped away.
      final controllers = createNutrientControllers(old.nutriments);
      addTearDown(() => disposeNutrientControllers(controllers));
      expect(controllers['vitaminD']!.text, '15.0');
      final saved = editSave(old);
      expect(saved.nutriments.vitaminD100, 5);
      expect(saved.nutriments.extraNutrients100?['vitaminD3'], 10);
      expect(budgetRecordFromIntake(intake(saved)).amounts['vitaminD'], 15);
    });

    test('read controllers: parent below split is kept as remainder', () {
      final controllers = createNutrientControllers(null);
      addTearDown(() => disposeNutrientControllers(controllers));
      controllers['vitaminD']!.text = '5';
      controllers['vitaminD3']!.text = '10';
      final values = readNutrientControllers(controllers);
      expect(values['vitaminD'], 5);
      expect(values['vitaminD3'], 10);
    });

    test('salt-only estimate mark covers sodium (measured + estimate)', () {
      final m = meal(
        nutriments(sodium100: 400, salt100: 1.0, estimatedIds: ['salt']),
      );
      expect(
        budgetRecordFromIntake(intake(m)).amounts.containsKey('sodium'),
        isFalse,
      );
      final est = budgetEstimatesFromIntakes([intake(m)]);
      expect(est['sodium']!.total, closeTo(400, 1e-9));
      expect(est['sodium']!.records, 1);
    });

    test('sodium-only estimate mark covers salt, counted once', () {
      final m = meal(
        nutriments(
          sodium100: 400,
          salt100: 1.0,
          estimatedIds: ['sodium', 'salt'],
        ),
      );
      expect(
        budgetRecordFromIntake(intake(m)).amounts.containsKey('sodium'),
        isFalse,
      );
      final est = budgetEstimatesFromIntakes([intake(m)]);
      expect(est['sodium']!.total, closeTo(400, 1e-9));
      expect(est['sodium']!.records, 1);
    });

    test('edit-save links salt/sodium estimate marks', () {
      final saved = editSave(
        meal(nutriments(sodium100: 400, salt100: 1.0)),
        estimatedIds: {'salt'},
      );
      expect(
        saved.nutriments.estimatedNutrientIds,
        containsAll(['salt', 'sodium']),
      );
    });
  });

  group('B: explicit preformed vitamin A enters measured judgement', () {
    test('custom entry (form/parser field) vitaminA100 is preformed', () {
      final m = meal(nutriments(vitaminA100: 160));
      final record = budgetRecordFromIntake(intake(m));
      expect(record.amounts['vitaminAPreformed'], 160);
      // No ratio estimate stacked on the explicit value.
      final est = budgetEstimatesFromIntakes([intake(m)]);
      expect(est.containsKey('vitaminAPreformed'), isFalse);
    });

    test('OFF RAE is not preformed; ratio estimate still covers it', () {
      final m = meal(
        nutriments(vitaminA100: 800),
        source: MealSourceEntity.off,
      );
      final record = budgetRecordFromIntake(intake(m));
      expect(record.amounts.containsKey('vitaminAPreformed'), isFalse);
      final est = budgetEstimatesFromIntakes([intake(m)]);
      expect(est['vitaminAPreformed']!.total, closeTo(40, 1e-9)); // 800 x 0.05
    });

    test('extra vitaminAPreformed is explicit even for OFF source', () {
      final m = meal(
        nutriments(vitaminA100: 800, extra: {'vitaminAPreformed': 300}),
        source: MealSourceEntity.off,
      );
      expect(
        budgetRecordFromIntake(intake(m)).amounts['vitaminAPreformed'],
        300,
      );
    });

    test('declared-estimate preformed: estimate once, never measured', () {
      final m = meal(
        nutriments(vitaminA100: 160, estimatedIds: ['vitaminAPreformed']),
      );
      expect(
        budgetRecordFromIntake(
          intake(m),
        ).amounts.containsKey('vitaminAPreformed'),
        isFalse,
      );
      final est = budgetEstimatesFromIntakes([intake(m)]);
      expect(est['vitaminAPreformed']!.total, closeTo(160, 1e-9));
      expect(est['vitaminAPreformed']!.records, 1);
    });

    test('edit-save stamps explicit preformed into extra', () {
      final saved = editSave(meal(nutriments(vitaminA100: 160)));
      expect(saved.nutriments.extraNutrients100?['vitaminAPreformed'], 160);
      expect(saved.nutriments.vitaminA100, 160);
    });
  });

  group('C: ratio estimates never stack on reported values', () {
    test('reported added sugars: no ratio estimate', () {
      final m = meal(nutriments(sugars100: 10, extra: {'addedSugars': 3}));
      expect(budgetRecordFromIntake(intake(m)).amounts['addedSugars'], 3);
      final est = budgetEstimatesFromIntakes([intake(m)]);
      expect(est.containsKey('addedSugars'), isFalse);
    });

    test('reported omega-3 on sardines: no category estimate', () {
      final m = meal(nutriments(extra: {'omega3EpaDha': 500}), name: '沙丁鱼');
      final est = budgetEstimatesFromIntakes([intake(m)]);
      expect(est.containsKey('omega3EpaDha'), isFalse);
    });

    test('reported water: no moisture estimate stacked', () {
      final m = meal(nutriments(extra: {'water': 76.15}), name: '鸡蛋');
      expect(budgetRecordFromIntake(intake(m)).amounts['water'], 76.15);
      final est = budgetEstimatesFromIntakes([intake(m)]);
      expect(est.containsKey('water'), isFalse);
    });

    test('reported saturated fat in extra: no ratio estimate', () {
      final m = meal(nutriments(fat100: 20, extra: {'saturatedFat': 5}));
      final est = budgetEstimatesFromIntakes([intake(m)]);
      expect(est.containsKey('saturatedFat'), isFalse);
    });

    test('D3 only: no library total-vitamin-D estimate stacked', () {
      // 香菇（干） library entry carries vitaminD 3.9/100g.
      final m = meal(nutriments(extra: {'vitaminD3': 10}), name: '香菇（干）');
      expect(budgetRecordFromIntake(intake(m)).amounts['vitaminD'], 10);
      final est = budgetEstimatesFromIntakes([intake(m)]);
      expect(est.containsKey('vitaminD'), isFalse);
    });

    test('nicotinamide only: no library niacin-NE estimate stacked', () {
      final m = meal(nutriments(extra: {'nicotinamide': 5}), name: '香菇（干）');
      final est = budgetEstimatesFromIntakes([intake(m)]);
      expect(est.containsKey('niacinNE'), isFalse);
    });
  });
}
