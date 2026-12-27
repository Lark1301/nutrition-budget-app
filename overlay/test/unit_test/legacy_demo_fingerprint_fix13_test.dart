import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:opennutritracker/core/data/data_source/custom_activity_template_dbo.dart';
import 'package:opennutritracker/core/data/data_source/user_activity_dbo.dart';
import 'package:opennutritracker/core/data/dbo/fasting_session_dbo.dart';
import 'package:opennutritracker/core/data/dbo/recipe_dbo.dart';
import 'package:opennutritracker/core/data/dbo/weight_log_dbo.dart';
import 'package:opennutritracker/core/data/dbo/config_dbo.dart';
import 'package:opennutritracker/core/data/dbo/intake_dbo.dart';
import 'package:opennutritracker/core/data/dbo/intake_type_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_nutriments_dbo.dart';
import 'package:opennutritracker/core/data/dbo/physical_activity_dbo.dart';
import 'package:opennutritracker/core/data/dbo/tracked_day_dbo.dart';
import 'package:opennutritracker/core/data/dbo/water_intake_dbo.dart';
import 'package:opennutritracker/core/utils/demo/demo_registry.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_hive_db_provider.dart';
import '../helpers/hive_test_setup.dart';

MealDBO _food(
  String name,
  String code,
  double kcal,
  double carbs,
  double fat,
  double protein,
) => MealDBO(
  code: code,
  name: name,
  brands: null,
  thumbnailImageUrl: null,
  mainImageUrl: null,
  url: null,
  mealQuantity: null,
  mealUnit: 'g',
  servingQuantity: null,
  servingUnit: null,
  servingSize: null,
  nutriments: MealNutrimentsDBO(
    energyKcal100: kcal,
    carbohydrates100: carbs,
    fat100: fat,
    proteins100: protein,
    sugars100: null,
    saturatedFat100: null,
    fiber100: null,
  ),
  source: MealSourceDBO.custom,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Box<ConfigDBO> configBox;
  late Box<IntakeDBO> intakeBox;
  late Box<UserActivityDBO> activityBox;
  late Box<TrackedDayDBO> trackedDayBox;
  late Box<WaterIntakeDBO> waterBox;
  late Box<MealDBO> customMealBox;
  late Box<RecipeDBO> recipeBox;
  late Box<CustomActivityTemplateDBO> templateBox;
  late Box<WeightLogDBO> weightBox;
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
    configBox = await Hive.openBox<ConfigDBO>('legacy_config_$tag');
    intakeBox = await Hive.openBox<IntakeDBO>('legacy_intake_$tag');
    activityBox = await Hive.openBox<UserActivityDBO>('legacy_act_$tag');
    trackedDayBox = await Hive.openBox<TrackedDayDBO>('legacy_day_$tag');
    waterBox = await Hive.openBox<WaterIntakeDBO>('legacy_water_$tag');
    customMealBox = await Hive.openBox<MealDBO>('legacy_custom_$tag');
    recipeBox = await Hive.openBox<RecipeDBO>('legacy_recipe_$tag');
    templateBox =
        await Hive.openBox<CustomActivityTemplateDBO>('legacy_tpl_$tag');
    weightBox = await Hive.openBox<WeightLogDBO>('legacy_weight_$tag');
    fastingBox = await Hive.openBox<FastingSessionDBO>('legacy_fast_$tag');
    boxes = [
      configBox, intakeBox, activityBox, trackedDayBox, waterBox,
      customMealBox, recipeBox, templateBox, weightBox, fastingBox,
    ];
    db = FakeHiveDBProvider(
      activeProfileId: 'profile-a',
      configBox: configBox,
      intakeBox: intakeBox,
      userActivityBox: activityBox,
      trackedDayBox: trackedDayBox,
      waterIntakeBox: waterBox,
      customMealBox: customMealBox,
      recipeBox: recipeBox,
      customActivityTemplateBox: templateBox,
      weightLogBox: weightBox,
      fastingBox: fastingBox,
    );
  });

  tearDown(() async {
    for (final box in boxes) {
      await box.deleteFromDisk();
    }
  });

  test(
    'legacy fingerprint survives timezone shift and double seed, '
    'keeps real rows, re-enters after flag cleared',
    () async {
      // 12 days, hours shifted +2 from seed hours (timezone drift),
      // meal codes alternate between two seeds.
      final foods = <(MealDBO Function(String), IntakeTypeDBO, int)>[
        ((c) => _food('Oatmeal', c, 150, 27, 3, 5), IntakeTypeDBO.breakfast, 10),
        ((c) => _food('Chicken breast', c, 165, 0, 3.6, 31), IntakeTypeDBO.lunch, 15),
        ((c) => _food('Broccoli', c, 35, 7, 0.4, 2.4), IntakeTypeDBO.dinner, 21),
        ((c) => _food('Brown rice', c, 123, 26, 1, 3), IntakeTypeDBO.dinner, 21),
        ((c) => _food('Olive oil', c, 884, 0, 100, 0), IntakeTypeDBO.dinner, 21),
        ((c) => _food('Banana', c, 89, 23, 0.3, 1.1), IntakeTypeDBO.snack, 18),
        ((c) => _food('Almonds', c, 579, 22, 50, 21), IntakeTypeDBO.snack, 18),
        ((c) => _food('Salmon fillet', c, 208, 0, 13, 20), IntakeTypeDBO.lunch, 15),
      ];
      final intakes = <IntakeDBO>[];
      for (var d = 0; d < 12; d++) {
        final day = DateTime(2026, 12, 6 + d);
        for (var f = 0; f < foods.length; f++) {
          final seed = d.isEven ? 'seed-a' : 'seed-b';
          intakes.add(
            IntakeDBO(
              id: 'demo-$d-$f',
              unit: 'g',
              amount: 100,
              type: foods[f].$2,
              meal: foods[f].$1('$seed-$f'),
              dateTime: DateTime(day.year, day.month, day.day, foods[f].$3, d),
            ),
          );
        }
        await trackedDayBox.put(
          '2026-12-${(6 + d).toString().padLeft(2, '0')}',
          TrackedDayDBO(
            day: day,
            calorieGoal: 3301,
            caloriesTracked: 2720,
            carbsGoal: 400,
            carbsTracked: 340,
            fatGoal: 90,
            fatTracked: 84,
            proteinGoal: 150,
            proteinTracked: 152,
          ),
        );
        await activityBox.add(
          UserActivityDBO(
            'demo-act-$d',
            40,
            300,
            DateTime(day.year, day.month, day.day, 20, 5),
            PhysicalActivityDBO(
              '12150',
              'Running, vigorous effort',
              'Running at a fast pace',
              12,
              const [],
              PhysicalActivityTypeDBO.running,
            ),
          ),
        );
        await waterBox.addAll([
          WaterIntakeDBO(
            id: 'demo-water-$d-a',
            dateTime: DateTime(day.year, day.month, day.day, 10, 3),
            amountMl: 500,
          ),
          WaterIntakeDBO(
            id: 'demo-water-$d-b',
            dateTime: DateTime(day.year, day.month, day.day, 13, 3),
            amountMl: 500,
          ),
        ]);
      }
      // Real rows: same demo food logged at a wall-clock time, a
      // real activity, real water.
      intakes.add(
        IntakeDBO(
          id: 'real-oatmeal',
          unit: 'g',
          amount: 80,
          type: IntakeTypeDBO.breakfast,
          meal: _food('Oatmeal', 'seed-a-0', 150, 27, 3, 5),
          dateTime: DateTime(2026, 12, 27, 9, 41, 37),
        ),
      );
      await intakeBox.addAll(intakes);
      await activityBox.add(
        UserActivityDBO(
          'real-act',
          40,
          300,
          DateTime(2026, 12, 10, 20, 5, 12),
          PhysicalActivityDBO(
            '12150',
            'Running, vigorous effort',
            'Running at a fast pace',
            12,
            const [],
            PhysicalActivityTypeDBO.running,
          ),
        ),
      );
      await waterBox.add(
        WaterIntakeDBO(
          id: 'real-water',
          dateTime: DateTime(2026, 12, 10, 10, 3, 44),
          amountMl: 500,
        ),
      );

      final legacy = identifyLegacyDemoRegistry(db, 'profile-a');
      expect(legacy, isNotNull);
      expect(legacy!.intakeIds.length, 96);
      expect(legacy.activityIds.length, 12);
      expect(legacy.waterIds.length, 24);

      // Flag already cleared by an earlier first record; persona
      // re-entry still clears, real rows survive, dots go.
      final cleared = await clearDemoOnFirstRealRecord(
        db: db,
        profileId: 'profile-a',
        readIsDemoData: () async => false,
        writeIsDemoData: (_) async {},
        restoreProfile: (_) async {},
        isDemoPersona: true,
      );
      expect(cleared, isTrue);
      expect(intakeBox.values.map((e) => e.id), ['real-oatmeal']);
      expect(activityBox.values.map((e) => e.id), ['real-act']);
      expect(waterBox.values.map((e) => e.id), ['real-water']);
      // Only days still listing real rows keep a tracked-day row.
      expect(trackedDayBox.keys.toSet(), {'2026-12-10', '2026-12-27'});
    },
  );

  test('below gate never guess-deletes', () async {
    await intakeBox.add(
      IntakeDBO(
        id: 'only',
        unit: 'g',
        amount: 100,
        type: IntakeTypeDBO.breakfast,
        meal: _food('Oatmeal', 'x', 150, 27, 3, 5),
        dateTime: DateTime(2026, 12, 20, 8, 3),
      ),
    );
    expect(identifyLegacyDemoRegistry(db, 'profile-a'), isNull);
    final cleared = await clearDemoOnFirstRealRecord(
      db: db,
      profileId: 'profile-a',
      readIsDemoData: () async => false,
      writeIsDemoData: (_) async {},
      restoreProfile: (_) async {},
      isDemoPersona: true,
    );
    expect(cleared, isFalse);
    expect(intakeBox.length, 1);
  });
}
