import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:opennutritracker/core/data/data_source/custom_activity_template_dbo.dart';
import 'package:opennutritracker/core/data/data_source/custom_meal_data_source.dart';
import 'package:opennutritracker/core/data/data_source/user_activity_dbo.dart';
import 'package:opennutritracker/core/data/dbo/config_dbo.dart';
import 'package:opennutritracker/core/data/dbo/fasting_session_dbo.dart';
import 'package:opennutritracker/core/data/dbo/intake_dbo.dart';
import 'package:opennutritracker/core/data/dbo/intake_type_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_nutriments_dbo.dart';
import 'package:opennutritracker/core/data/dbo/physical_activity_dbo.dart';
import 'package:opennutritracker/core/data/dbo/recipe_dbo.dart';
import 'package:opennutritracker/core/data/dbo/tracked_day_dbo.dart';
import 'package:opennutritracker/core/data/dbo/water_intake_dbo.dart';
import 'package:opennutritracker/core/data/dbo/weight_log_dbo.dart';
import 'package:opennutritracker/core/data/repository/config_repository.dart';
import 'package:opennutritracker/core/data/repository/favourite_meal_repository.dart';
import 'package:opennutritracker/core/data/repository/intake_repository.dart';
import 'package:opennutritracker/core/domain/entity/recipe_ingredient_entity.dart';
import 'package:opennutritracker/core/domain/usecase/compute_recipe_nutrition_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/demo/demo_registry.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/edit_meal/presentation/bloc/edit_meal_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_hive_db_provider.dart';
import '../helpers/hive_test_setup.dart';

class _EditFake
    implements
        GetConfigUsecase,
        CustomMealDataSource,
        ConfigRepository,
        FavouriteMealRepository,
        IntakeRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

MealEntity _meal(MealNutrimentsEntity nutriments) => MealEntity(
  code: 'a-group',
  name: 'A group food',
  url: null,
  mealQuantity: '100',
  mealUnit: 'g',
  servingQuantity: null,
  servingUnit: 'g',
  servingSize: null,
  nutriments: nutriments,
  source: MealSourceEntity.custom,
);

MealNutrimentsEntity _nutriments({
  double? salt100,
  double? sodium100,
  String? saltSodiumBasis,
}) => MealNutrimentsEntity(
  energyKcal100: null,
  carbohydrates100: null,
  fat100: null,
  proteins100: null,
  sugars100: null,
  saturatedFat100: null,
  fiber100: null,
  salt100: salt100,
  sodium100: sodium100,
  saltSodiumBasis: saltSodiumBasis,
);

MealDBO _mealDbo() => MealDBO(
  code: null,
  name: 'Food',
  brands: null,
  thumbnailImageUrl: null,
  mainImageUrl: null,
  url: null,
  mealQuantity: '100',
  mealUnit: 'g',
  servingQuantity: 100,
  servingUnit: 'g',
  servingSize: null,
  nutriments: MealNutrimentsDBO(
    energyKcal100: 200,
    carbohydrates100: 20,
    fat100: 10,
    proteins100: 5,
    sugars100: null,
    saturatedFat100: null,
    fiber100: null,
  ),
  source: MealSourceDBO.custom,
);

IntakeDBO _intake(String id, DateTime at, double amount) => IntakeDBO(
  id: id,
  unit: 'g',
  amount: amount,
  type: IntakeTypeDBO.breakfast,
  meal: _mealDbo(),
  dateTime: at,
);

UserActivityDBO _activity(String id, DateTime at, double burnedKcal) =>
    UserActivityDBO(
      id,
      30,
      burnedKcal,
      at,
      PhysicalActivityDBO(
        'test',
        'Test activity',
        'Test activity',
        5,
        const [],
        PhysicalActivityTypeDBO.conditioningExercise,
      ),
    );

RecipeDBO _recipe(String id, DateTime now) => RecipeDBO(
  id: id,
  name: id,
  description: null,
  ingredients: const [],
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
  createdAt: now,
  updatedAt: now,
  servingsCount: 1,
  tags: const [],
  imagePath: null,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('P1-01 salt/sodium resolution', () {
    test('rounding-sized differences are not conflicts', () {
      expect(SaltSodium.hasConflict(sodiumMg: 400, saltG: 1), isFalse);
      expect(SaltSodium.hasConflict(sodiumMg: 390, saltG: 1), isFalse);
      expect(SaltSodium.hasConflict(sodiumMg: null, saltG: 1), isFalse);
      expect(SaltSodium.hasConflict(sodiumMg: 400, saltG: null), isFalse);
      expect(SaltSodium.hasConflict(sodiumMg: 10, saltG: 0), isFalse);
    });

    test('clear disagreement and explicit zero against positive conflict', () {
      expect(SaltSodium.hasConflict(sodiumMg: 100, saltG: 2.5), isTrue);
      expect(SaltSodium.hasConflict(sodiumMg: 400, saltG: 0), isTrue);
      expect(SaltSodium.hasConflict(sodiumMg: 0, saltG: 1), isTrue);
    });

    test('resolution counts exactly one printed value', () {
      expect(SaltSodium.resolveSodiumMg(saltG: 1), 400);
      expect(SaltSodium.resolveSodiumMg(sodiumMg: 123), 123);
      expect(
        SaltSodium.resolveSodiumMg(
          sodiumMg: 100,
          saltG: 2.5,
          basis: SaltSodium.basisSalt,
        ),
        1000,
      );
      expect(
        SaltSodium.resolveSodiumMg(
          sodiumMg: 100,
          saltG: 2.5,
          basis: SaltSodium.basisSodium,
        ),
        100,
      );
      // No recorded choice: printed sodium wins, never 100 + 1000.
      expect(SaltSodium.resolveSodiumMg(sodiumMg: 100, saltG: 2.5), 100);
      expect(SaltSodium.resolveSodiumMg(), isNull);
    });

    test('catalog keeps single-sided labels single-sided', () {
      final saltOnly = nutrimentsFromNutrientValues({'salt': 1});
      expect(saltOnly.salt100, 1);
      expect(saltOnly.sodium100, isNull);

      final sodiumOnly = nutrimentsFromNutrientValues({'sodium': 400});
      expect(sodiumOnly.sodium100, 400);
      expect(sodiumOnly.salt100, isNull);
    });

    test(
      'catalog preserves conflicting pair and basis, prunes stale basis',
      () {
        final conflict = nutrimentsFromNutrientValues({
          'salt': 2.5,
          'sodium': 100,
        }, saltSodiumBasis: SaltSodium.basisSalt);
        expect(conflict.salt100, 2.5);
        expect(conflict.sodium100, 100);
        expect(conflict.saltSodiumBasis, SaltSodium.basisSalt);

        final corrected = nutrimentsFromNutrientValues({
          'salt': 2.5,
          'sodium': 1000,
        }, base: conflict);
        expect(corrected.saltSodiumBasis, isNull);

        final singleSided = nutrimentsFromNutrientValues({
          'salt': 2.5,
          'sodium': null,
        }, base: conflict);
        expect(singleSided.sodium100, isNull);
        expect(singleSided.saltSodiumBasis, isNull);
      },
    );

    test('recipe aggregation resolves each ingredient once', () {
      final saltOnly = _meal(_nutriments(salt100: 1));
      final conflict = _meal(
        _nutriments(
          salt100: 2.5,
          sodium100: 100,
          saltSodiumBasis: SaltSodium.basisSalt,
        ),
      );
      RecipeIngredientEntity ingredient(MealEntity meal) =>
          RecipeIngredientEntity(
            snapshotMeal: meal,
            amount: 100,
            unit: 'g',
            convertedAmountG: 100,
          );

      final result = ComputeRecipeNutritionUseCase().compute([
        ingredient(saltOnly),
        ingredient(conflict),
      ]);

      // (400 mg from salt-only + 1000 mg by chosen salt basis) / 200 g.
      expect(result.perHundredG.sodium100, closeTo(700, 0.001));
      expect(result.perHundredG.salt100, closeTo(1.75, 0.001));
    });
  });

  group('P0-05 unknown macros stay null, explicit zero stays zero', () {
    test('catalog blank macros are null and explicit zeros are zero', () {
      final blank = nutrimentsFromNutrientValues({
        'energy': null,
        'carbohydrates': null,
        'fat': null,
        'protein': null,
      });
      expect(blank.energyKcal100, isNull);
      expect(blank.carbohydrates100, isNull);
      expect(blank.fat100, isNull);
      expect(blank.proteins100, isNull);

      final zero = nutrimentsFromNutrientValues({
        'energy': 0,
        'carbohydrates': 0,
        'fat': 0,
        'protein': 0,
      });
      expect(zero.energyKcal100, 0);
      expect(zero.carbohydrates100, 0);
      expect(zero.fat100, 0);
      expect(zero.proteins100, 0);
    });

    test('paste missing macros are null; pasted zeros are zero', () {
      final missing = parseNutritionLabelPaste(
        '{"name":"Mystery","per100":{"salt":1}}',
      );
      expect(missing.energyKcal100, isNull);
      expect(missing.carbohydrates100, isNull);
      expect(missing.fat100, isNull);
      expect(missing.proteins100, isNull);
      expect(missing.toNutriments().energyKcal100, isNull);

      final zero = parseNutritionLabelPaste(
        '{"name":"Water","per100":{"energyKcal":0,"carbohydrates":0,'
        '"fat":0,"protein":0}}',
      );
      expect(zero.energyKcal100, 0);
      expect(zero.carbohydrates100, 0);
      expect(zero.fat100, 0);
      expect(zero.proteins100, 0);
    });

    test('paste conflict warns and resets an old basis choice', () {
      final parsed = parseNutritionLabelPaste(
        '{"name":"Conflict","per100":{"salt":2.5,"sodiumMg":100}}',
      );
      expect(parsed.salt100, 2.5);
      expect(parsed.sodiumMg100, 100);
      expect(parsed.warnings.join(), contains('盐与钠不一致'));

      final base = _nutriments(
        salt100: 2.5,
        sodium100: 100,
        saltSodiumBasis: SaltSodium.basisSalt,
      );
      final merged = parsed.toNutriments(base: base);
      expect(merged.salt100, 2.5);
      expect(merged.sodium100, 100);
      expect(merged.saltSodiumBasis, isNull);
    });

    test('edit blank macros are null, typed zeros and twin values survive', () {
      final fake = _EditFake();
      final bloc = EditMealBloc(fake, fake, fake, fake, fake);
      addTearDown(bloc.close);
      final old = _meal(_nutriments(salt100: 0.01));

      final blank = bloc.createNewMealEntity(
        old,
        'Edited',
        '',
        '100',
        '',
        '100',
        'g',
        '',
        '',
        '',
        '',
        sodiumText: '100',
        nutrientTexts: const {'salt': '2.5'},
        saltSodiumBasis: SaltSodium.basisSalt,
      );
      expect(blank.nutriments.energyKcal100, isNull);
      expect(blank.nutriments.carbohydrates100, isNull);
      expect(blank.nutriments.fat100, isNull);
      expect(blank.nutriments.proteins100, isNull);
      expect(blank.nutriments.salt100, 2.5);
      expect(blank.nutriments.sodium100, 100);
      expect(blank.nutriments.saltSodiumBasis, SaltSodium.basisSalt);

      final zero = bloc.createNewMealEntity(
        old,
        'Edited',
        '',
        '100',
        '',
        '100',
        'g',
        '0',
        '0',
        '0',
        '0',
      );
      expect(zero.nutriments.energyKcal100, 0);
      expect(zero.nutriments.carbohydrates100, 0);
      expect(zero.nutriments.fat100, 0);
      expect(zero.nutriments.proteins100, 0);
      expect(zero.nutriments.salt100, 0.01);
    });
  });

  group('P0-01 demo registry isolation', () {
    late Box<ConfigDBO> configBox;
    late Box<IntakeDBO> intakeBox;
    late Box<UserActivityDBO> activityBox;
    late Box<TrackedDayDBO> trackedDayBox;
    late Box<MealDBO> customMealBox;
    late Box<RecipeDBO> recipeBox;
    late Box<CustomActivityTemplateDBO> templateBox;
    late Box<WeightLogDBO> weightBox;
    late Box<WaterIntakeDBO> waterBox;
    late Box<FastingSessionDBO> fastingBox;
    late FakeHiveDBProvider db;
    late List<Box<dynamic>> boxes;

    setUpAll(() {
      Hive.init('.');
      registerHiveAdaptersOnce();
    });

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final tag = DateTime.now().microsecondsSinceEpoch;
      configBox = await Hive.openBox<ConfigDBO>('a_group_config_$tag');
      intakeBox = await Hive.openBox<IntakeDBO>('a_group_intake_$tag');
      activityBox = await Hive.openBox<UserActivityDBO>(
        'a_group_activity_$tag',
      );
      trackedDayBox = await Hive.openBox<TrackedDayDBO>('a_group_day_$tag');
      customMealBox = await Hive.openBox<MealDBO>('a_group_custom_$tag');
      recipeBox = await Hive.openBox<RecipeDBO>('a_group_recipe_$tag');
      templateBox = await Hive.openBox<CustomActivityTemplateDBO>(
        'a_group_template_$tag',
      );
      weightBox = await Hive.openBox<WeightLogDBO>('a_group_weight_$tag');
      waterBox = await Hive.openBox<WaterIntakeDBO>('a_group_water_$tag');
      fastingBox = await Hive.openBox<FastingSessionDBO>(
        'a_group_fasting_$tag',
      );
      boxes = [
        configBox,
        intakeBox,
        activityBox,
        trackedDayBox,
        customMealBox,
        recipeBox,
        templateBox,
        weightBox,
        waterBox,
        fastingBox,
      ];
      db = FakeHiveDBProvider(
        activeProfileId: 'profile-a',
        configBox: configBox,
        intakeBox: intakeBox,
        userActivityBox: activityBox,
        trackedDayBox: trackedDayBox,
        customMealBox: customMealBox,
        recipeBox: recipeBox,
        customActivityTemplateBox: templateBox,
        weightLogBox: weightBox,
        waterIntakeBox: waterBox,
        fastingBox: fastingBox,
      );
    });

    tearDown(() async {
      for (final box in boxes) {
        await box.deleteFromDisk();
      }
    });

    test(
      'first real record clears only registered demo rows and reconciles',
      () async {
        final demoDay = DateTime(2026, 12, 20);
        final demoOnlyDay = DateTime(2026, 12, 19);

        await intakeBox.addAll([
          _intake('demo-intake', DateTime(2026, 12, 20, 8), 100),
          _intake('real-intake', DateTime(2026, 12, 20, 13), 50),
          _intake('demo-only-intake', DateTime(2026, 12, 19, 8), 100),
        ]);
        await activityBox.addAll([
          _activity('demo-activity', DateTime(2026, 12, 20, 18), 200),
          _activity('real-activity', DateTime(2026, 12, 20, 19), 100),
        ]);
        await trackedDayBox.putAll({
          '2026-12-20': TrackedDayDBO(
            day: demoDay,
            calorieGoal: 2300,
            caloriesTracked: 300,
            carbsGoal: 250,
            carbsTracked: 30,
            fatGoal: 70,
            fatTracked: 15,
            proteinGoal: 100,
            proteinTracked: 7.5,
          ),
          '2026-12-19': TrackedDayDBO(
            day: demoOnlyDay,
            calorieGoal: 2000,
            caloriesTracked: 200,
            carbsGoal: 250,
            carbsTracked: 20,
            fatGoal: 70,
            fatTracked: 10,
            proteinGoal: 100,
            proteinTracked: 5,
          ),
        });
        await waterBox.addAll([
          WaterIntakeDBO(
            id: 'demo-water',
            dateTime: DateTime(2026, 12, 20, 9),
            amountMl: 250,
          ),
          WaterIntakeDBO(
            id: 'real-water',
            dateTime: DateTime(2026, 12, 20, 10),
            amountMl: 300,
          ),
        ]);
        await fastingBox.addAll([
          FastingSessionDBO(
            id: 'demo-fast',
            startedAt: DateTime(2026, 12, 20, 6),
            targetDurationMinutes: 960,
          ),
          FastingSessionDBO(
            id: 'real-fast',
            startedAt: DateTime(2026, 12, 21, 6),
            targetDurationMinutes: 960,
          ),
        ]);
        await weightBox.addAll([
          WeightLogDBO(date: demoDay, weightKg: 87),
          WeightLogDBO(date: demoDay, weightKg: 86.5),
          WeightLogDBO(date: DateTime(2026, 12, 21), weightKg: 86.4),
        ]);
        await customMealBox.add(_mealDbo());
        await recipeBox.addAll([
          _recipe('demo-recipe', demoDay),
          _recipe('real-recipe', demoDay),
        ]);
        await templateBox.addAll([
          CustomActivityTemplateDBO(
            'Gym session',
            400,
            notes: 'Full-body strength training',
          ),
          CustomActivityTemplateDBO(
            'Gym session',
            450,
            notes: 'Edited by user',
          ),
          CustomActivityTemplateDBO('Real template', 300),
        ]);

        const registry = DemoRegistry(
          profileId: 'profile-a',
          intakeIds: ['demo-intake', 'demo-only-intake'],
          activityIds: ['demo-activity'],
          waterIds: ['demo-water'],
          fastingIds: ['demo-fast'],
          weightByDayKey: {'2026-12-20': 87},
          trackedDayKeys: ['2026-12-20', '2026-12-19'],
          recipeIds: ['demo-recipe'],
          templates: [
            (
              name: 'Gym session',
              typicalKcal: 400,
              notes: 'Full-body strength training',
            ),
          ],
          previousProfileName: 'Real Name',
          previousProfileImagePath: 'profiles/real.webp',
        );
        await writeDemoRegistry(registry);
        expect((await readDemoRegistry('profile-a'))?.intakeIds, [
          'demo-intake',
          'demo-only-intake',
        ]);

        var isDemo = true;
        DemoRegistry? restored;
        final cleared = await clearDemoOnFirstRealRecord(
          db: db,
          profileId: 'profile-a',
          readIsDemoData: () async => isDemo,
          writeIsDemoData: (value) async => isDemo = value,
          restoreProfile: (value) async => restored = value,
        );

        expect(cleared, isTrue);
        expect(isDemo, isFalse);
        expect(restored?.previousProfileName, 'Real Name');
        expect(await readDemoRegistry('profile-a'), isNull);

        expect(intakeBox.values.map((dbo) => dbo.id), ['real-intake']);
        expect(activityBox.values.map((dbo) => dbo.id), ['real-activity']);
        expect(waterBox.values.map((dbo) => dbo.id), ['real-water']);
        expect(fastingBox.values.map((dbo) => dbo.id), ['real-fast']);
        expect(weightBox.values.map((dbo) => dbo.weightKg), [86.5, 86.4]);
        expect(customMealBox.length, 1);
        expect(recipeBox.values.map((dbo) => dbo.id), ['real-recipe']);
        expect(
          templateBox.values.map((dbo) => '${dbo.name}:${dbo.typicalKcal}'),
          ['Gym session:450.0', 'Real template:300.0'],
        );

        expect(trackedDayBox.containsKey('2026-12-19'), isFalse);
        final reconciled = trackedDayBox.get('2026-12-20')!;
        expect(reconciled.caloriesTracked, 100);
        expect(reconciled.carbsTracked, 10);
        expect(reconciled.fatTracked, 5);
        expect(reconciled.proteinTracked, 2.5);
        // 2300 included demo 200 + real 100 activity credit; only the
        // demo credit is removed.
        expect(reconciled.calorieGoal, 2100);
      },
    );

    test('legacy demo without registry only clears the flag', () async {
      await intakeBox.add(
        _intake('legacy-intake', DateTime(2026, 12, 20, 8), 100),
      );
      var isDemo = true;
      var restoreCalled = false;

      final cleared = await clearDemoOnFirstRealRecord(
        db: db,
        profileId: 'profile-a',
        readIsDemoData: () async => isDemo,
        writeIsDemoData: (value) async => isDemo = value,
        restoreProfile: (_) async => restoreCalled = true,
      );

      expect(cleared, isTrue);
      expect(isDemo, isFalse);
      expect(restoreCalled, isFalse);
      expect(intakeBox.values.map((dbo) => dbo.id), ['legacy-intake']);
    });
  });
}
