import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:opennutritracker/core/data/data_source/custom_meal_data_source.dart';
import 'package:opennutritracker/core/data/data_source/intake_data_source.dart';
import 'package:opennutritracker/core/data/data_source/tracked_day_data_source.dart';
import 'package:opennutritracker/core/data/dbo/config_dbo.dart';
import 'package:opennutritracker/core/data/dbo/intake_dbo.dart';
import 'package:opennutritracker/core/data/dbo/intake_type_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_dbo.dart';
import 'package:opennutritracker/core/data/dbo/profile_dbo.dart';
import 'package:opennutritracker/core/data/dbo/tracked_day_dbo.dart';
import 'package:opennutritracker/core/data/repository/config_repository.dart';
import 'package:opennutritracker/core/data/repository/favourite_meal_repository.dart';
import 'package:opennutritracker/core/data/repository/intake_repository.dart';
import 'package:opennutritracker/core/data/repository/tracked_day_repository.dart';
import 'package:opennutritracker/core/domain/usecase/add_tracked_day_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_groups_form.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/edit_meal/presentation/bloc/edit_meal_bloc.dart';

import '../helpers/fake_hive_db_provider.dart';
import '../helpers/hive_test_setup.dart';

/// GY 2026-12-22 23:07 end-to-end gate: the whole user chain in one
/// test, not segments — diary holds the dirty el granjero Huevos
/// (fat 475.5) -> edit -> paste-parse the full egg nutrient text ->
/// save -> this meal's snapshot becomes the parsed values, the day
/// totals follow, and searching 鸡蛋 puts the completed own entry
/// first. Each step uses the same code the screens call:
/// parseNutritionLabelPaste + ParsedNutritionLabel.toNutriments
/// (paste screen), fillNutrientControllers (edit form),
/// EditMealBloc.createNewMealEntity + saveCustomMeal +
/// syncEditedMealToIntake (edit save), ownMealsFirst (add-meal
/// search merge over custom templates + local library).
void main() {
  final day = DateTime(2026, 12, 22, 8);

  late Box<MealDBO> customMealBox;
  late Box<IntakeDBO> intakeBox;
  late Box<TrackedDayDBO> trackedDayBox;
  late EditMealBloc bloc;
  late AddTrackedDayUsecase addTrackedDay;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    Hive.init('.');
    registerHiveAdaptersOnce();
  });

  setUp(() async {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    customMealBox = await Hive.openBox<MealDBO>('e2e_custom_$stamp');
    intakeBox = await Hive.openBox<IntakeDBO>('e2e_intake_$stamp');
    trackedDayBox = await Hive.openBox<TrackedDayDBO>('e2e_tracked_$stamp');
    final configBox = await Hive.openBox<ConfigDBO>('e2e_config_$stamp');
    final profileBox = await Hive.openBox<ProfileDBO>('e2e_profile_$stamp');
    final db = FakeHiveDBProvider(
      configBox: configBox,
      customMealBox: customMealBox,
      intakeBox: intakeBox,
      trackedDayBox: trackedDayBox,
      profileBox: profileBox,
    );
    addTrackedDay = AddTrackedDayUsecase(
      TrackedDayRepository(TrackedDayDataSource(db)),
    );
    bloc = EditMealBloc(
      _FakeGetConfigUsecase(),
      CustomMealDataSource(db),
      _FakeConfigRepository(),
      _FakeFavouriteMealRepository(),
      IntakeRepository(IntakeDataSource(db)),
      addTrackedDayUsecase: addTrackedDay,
    );
  });

  tearDown(() async {
    await bloc.close();
    await Hive.deleteFromDisk();
  });

  test('dirty Huevos -> paste-parse egg text -> save -> snapshot, day '
      'totals and 鸡蛋 search all land on the completed values', () async {
    // Step 0: diary entry + custom template carry the dirty scanned
    // values GY actually had (fat 475.5, protein 628, satFat 156.3,
    // mono 183, water 3810, cholesterol 18600).
    final dirty = MealEntity(
      code: '8437000261452',
      name: 'Huevos',
      brands: 'el granjero',
      url: null,
      mealQuantity: '100',
      mealUnit: 'g',
      servingQuantity: 50,
      servingUnit: 'g',
      servingSize: '',
      nutriments: MealNutrimentsEntity(
        energyKcal100: 143,
        carbohydrates100: 0.72,
        fat100: 475.5,
        proteins100: 628,
        sugars100: null,
        saturatedFat100: 156.3,
        fiber100: null,
        extraNutrients100: const {
          'monounsaturatedFat': 183,
          'polyunsaturatedFat': 96,
          'water': 3810,
          'cholesterol': 18600,
        },
      ),
      source: MealSourceEntity.custom,
    );
    await customMealBox.add(MealDBO.fromMealEntity(dirty));
    await intakeBox.add(
      IntakeDBO(
        id: 'today-egg',
        unit: 'g',
        amount: 100,
        type: IntakeTypeDBO.breakfast,
        meal: MealDBO.fromMealEntity(dirty),
        dateTime: day,
      ),
    );
    await addTrackedDay.addNewTrackedDay(day, 2000, 250, 70, 100);
    await addTrackedDay.addDayCaloriesTracked(day, 143);
    await addTrackedDay.addDayMacrosTracked(
      day,
      carbsTracked: 0.72,
      fatTracked: 475.5,
      proteinTracked: 628,
    );

    // Step 1: paste-parse the full egg text GY was given; the paste
    // screen merges parsed values onto the dirty base.
    final parsed = parseNutritionLabelPaste(
      '鸡蛋（生）每100g：能量143kcal，蛋白质12.56g，脂肪9.51g，'
      '饱和脂肪3.126g，单不饱和脂肪3.658g，多不饱和脂肪1.827g，'
      '反式脂肪0.038g，碳水化合物0.72g，糖0.37g，膳食纤维0g，'
      '水76.15g，胆固醇372mg，钠142mg，钾138mg，钙56mg，镁12mg，'
      '磷198mg，铁1.75mg，锌1.29mg，铜0.072mg，锰0.028mg，'
      '维生素A（预制/视黄醇）160µg，类胡萝卜素0µg，维生素B1 0.04mg，'
      '维生素B2 0.457mg，维生素B6 0.17mg，维生素B12 0.89µg，'
      '泛酸1.533mg，烟酸当量0.075mg NE，维生素C 0mg，维生素D3 2µg，'
      '维生素E 1.05mg，维生素K1 0.3µg，胆碱293.8mg，亚油酸1.531g，'
      'α-亚麻酸0.036g，EPA+DHA 58mg',
    );
    expect(parsed.hasAnyNutrient, isTrue);
    final merged = parsed.toNutriments(base: dirty.nutriments);

    // Step 2: edit form filled from the merged entity, saved the
    // way EditMealScreen._save builds it (legacy texts mirror the
    // grouped catalog controllers, base quantity 100).
    final controllers = createNutrientControllers(dirty.nutriments);
    addTearDown(() => disposeNutrientControllers(controllers));
    fillNutrientControllers(controllers, merged);
    String catalogText(String id) => controllers[id]!.text;
    final nutrientTexts = <String, String>{
      for (final def in nutrientFieldCatalog)
        if (!const {
          'energy',
          'carbohydrates',
          'fat',
          'protein',
        }.contains(def.id))
          def.id: catalogText(def.id),
    };
    final edited = bloc.createNewMealEntity(
      dirty,
      parsed.name ?? dirty.name ?? '',
      dirty.brands ?? '',
      '100',
      '50',
      '100',
      'g',
      catalogText('energy'),
      catalogText('carbohydrates'),
      catalogText('fat'),
      catalogText('protein'),
      fiberText: catalogText('fibre'),
      saturatedFatText: catalogText('saturatedFat'),
      sugarsText: catalogText('sugars'),
      sodiumText: catalogText('sodium'),
      calciumText: catalogText('calcium'),
      ironText: catalogText('iron'),
      potassiumText: catalogText('potassium'),
      magnesiumText: catalogText('magnesium'),
      vitaminDText: catalogText('vitaminD'),
      vitaminB12Text: catalogText('vitaminB12'),
      dryResidueText: catalogText('dryResidue'),
      bicarbonateText: catalogText('bicarbonate'),
      chlorideText: catalogText('chloride'),
      nutrientTexts: nutrientTexts,
      estimatedIds: merged.estimatedNutrientIds?.toSet(),
      barcodeOverride: dirty.code,
    );
    // GY 2026-12-22 23:21: editing saves a NEW entry beside the
    // original; this meal syncs to the new entry.
    final saved = await bloc.saveCustomMeal(
      edited,
      previous: dirty,
      asNewEntry: true,
    );
    expect(saved.code, startsWith('custom:8437000261452:'));
    expect(customMealBox.length, 2);
    final synced = await bloc.syncEditedMealToIntake(
      intakeId: 'today-egg',
      meal: saved,
    );
    expect(synced, isTrue);

    // Step 3: this meal's snapshot now holds the parsed values —
    // every nutrient, dirty leftovers gone.
    final intake = intakeBox.values.single;
    final snapshot = MealEntity.fromMealDBO(intake.meal);
    final values = nutrientValuesFromEntity(snapshot.nutriments);
    const expected = <String, double>{
      'energy': 143,
      'protein': 12.56,
      'fat': 9.51,
      'saturatedFat': 3.126,
      'monounsaturatedFat': 3.658,
      'polyunsaturatedFat': 1.827,
      'transFat': 0.038,
      'carbohydrates': 0.72,
      'sugars': 0.37,
      'fibre': 0,
      'water': 76.15,
      'cholesterol': 372,
      'sodium': 142,
      'potassium': 138,
      'calcium': 56,
      'magnesium': 12,
      'phosphorus': 198,
      'iron': 1.75,
      'zinc': 1.29,
      'copper': 0.072,
      'manganese': 0.028,
      'vitaminAPreformed': 160,
      'carotenoids': 0,
      'vitaminB1': 0.04,
      'vitaminB2': 0.457,
      'vitaminB6': 0.17,
      'vitaminB12': 0.89,
      'pantothenicAcid': 1.533,
      'niacinNE': 0.075,
      'vitaminC': 0,
      'vitaminD3': 2,
      'vitaminE': 1.05,
      'vitaminK1': 0.3,
      'choline': 293.8,
      'linoleicAcid': 1.531,
      'alphaLinolenicAcid': 0.036,
      'omega3EpaDha': 58,
    };
    for (final e in expected.entries) {
      expect(values[e.key], closeTo(e.value, 0.0001), reason: e.key);
    }
    expect(intake.amount, 100);
    expect(intake.unit, 'g');

    // Step 4: day totals reconciled to the corrected snapshot.
    final tracked = trackedDayBox.values.single;
    expect(tracked.caloriesTracked, closeTo(143, 0.001));
    expect(tracked.carbsTracked, closeTo(0.72, 0.001));
    expect(tracked.fatTracked, closeTo(9.51, 0.001));
    expect(tracked.proteinTracked, closeTo(12.56, 0.001));

    // Step 5: searching 鸡蛋 — own candidates come from the custom
    // template box (as SearchProductsUsecase collects them), the
    // completed own entry leads the library.
    final ownCandidates = customMealBox.values
        .map(MealEntity.fromMealDBO)
        .where((m) => mealMatchesFoodQuery(m, '鸡蛋'))
        .toList();
    expect(ownCandidates, hasLength(2));
    final ranked = ownMealsFirst(
      candidates: ownCandidates,
      library: searchLocalFoodLibrary('鸡蛋'),
    );
    // Supplemented copy first by completeness; the dirty original
    // is retained (sunk below the library, deletable by hand).
    expect(ranked.first.code, startsWith('custom:8437000261452:'));
    expect(ranked.map((m) => m.code), contains('8437000261452'));
    expect(
      mealNutrientCompleteness(ranked.first),
      greaterThanOrEqualTo(mealNutrientCompleteness(ranked[1])),
    );
  });
}

class _FakeGetConfigUsecase implements GetConfigUsecase {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('Unexpected call: ${invocation.memberName}');
}

class _FakeConfigRepository implements ConfigRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('Unexpected call: ${invocation.memberName}');
}

class _FakeFavouriteMealRepository implements FavouriteMealRepository {
  @override
  Future<void> moveFavourite(MealEntity previous, MealEntity updated) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('Unexpected call: ${invocation.memberName}');
}
