import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
import 'package:opennutritracker/core/utils/energy_unit_provider.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/log_tray.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/log_tray_widgets.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/quantity_dialog.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/edit_meal/presentation/bloc/edit_meal_bloc.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:provider/provider.dart';

import '../helpers/fake_hive_db_provider.dart';
import '../helpers/hive_test_setup.dart';

/// GY 2026-12-22 23:21-23:26 final outcome: editing any food from
/// any path saves a NEW own entry, search ranks it first by
/// completeness with the original second; quantity window on +;
/// own entries deletable with a clear 我的/食物库 badge.
void main() {
  late Box<MealDBO> customMealBox;
  late Box<IntakeDBO> intakeBox;
  late EditMealBloc bloc;
  late CustomMealDataSource customSource;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    Hive.init('.');
    registerHiveAdaptersOnce();
  });

  setUp(() async {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    customMealBox = await Hive.openBox<MealDBO>('new_custom_$stamp');
    intakeBox = await Hive.openBox<IntakeDBO>('new_intake_$stamp');
    final trackedDayBox = await Hive.openBox<TrackedDayDBO>(
      'new_tracked_$stamp',
    );
    final configBox = await Hive.openBox<ConfigDBO>('new_config_$stamp');
    final profileBox = await Hive.openBox<ProfileDBO>('new_profile_$stamp');
    final db = FakeHiveDBProvider(
      configBox: configBox,
      customMealBox: customMealBox,
      intakeBox: intakeBox,
      trackedDayBox: trackedDayBox,
      profileBox: profileBox,
    );
    customSource = CustomMealDataSource(db);
    bloc = EditMealBloc(
      _FakeGetConfigUsecase(),
      customSource,
      _FakeConfigRepository(),
      _FakeFavouriteMealRepository(),
      IntakeRepository(IntakeDataSource(db)),
      addTrackedDayUsecase: AddTrackedDayUsecase(
        TrackedDayRepository(TrackedDayDataSource(db)),
      ),
    );
  });

  tearDown(() async {
    await bloc.close();
    await Hive.deleteFromDisk();
  });

  MealEntity libraryEgg() => searchLocalFoodLibrary('鸡蛋').first;

  /// The library egg supplemented with water etc. (GY's paste-parse
  /// completion), still carrying the library identity as the old
  /// edit path saved it.
  MealEntity supplementedEgg() {
    final egg = libraryEgg();
    final extra = {
      ...?egg.nutriments.extraNutrients100,
      'water': 76.15,
      'monounsaturatedFat': 3.658,
      'polyunsaturatedFat': 1.827,
    };
    return MealEntity(
      code: egg.code,
      name: egg.name,
      brands: egg.brands,
      url: null,
      mealQuantity: '100',
      mealUnit: 'g',
      servingQuantity: 50,
      servingUnit: 'g',
      servingSize: '1颗（约50g）',
      nutriments: MealNutrimentsEntity(
        energyKcal100: 143,
        carbohydrates100: 0.72,
        fat100: 9.51,
        proteins100: 12.56,
        sugars100: 0.37,
        saturatedFat100: 3.126,
        fiber100: egg.nutriments.fiber100,
        transFat100: egg.nutriments.transFat100,
        cholesterol100: egg.nutriments.cholesterol100,
        sodium100: egg.nutriments.sodium100,
        potassium100: egg.nutriments.potassium100,
        magnesium100: egg.nutriments.magnesium100,
        calcium100: egg.nutriments.calcium100,
        iron100: egg.nutriments.iron100,
        zinc100: egg.nutriments.zinc100,
        phosphorus100: egg.nutriments.phosphorus100,
        vitaminC100: egg.nutriments.vitaminC100,
        vitaminD100: egg.nutriments.vitaminD100,
        vitaminB6100: egg.nutriments.vitaminB6100,
        vitaminB12100: egg.nutriments.vitaminB12100,
        niacin100: egg.nutriments.niacin100,
        extraNutrients100: extra,
        estimatedNutrientIds: egg.nutriments.estimatedNutrientIds,
      ),
      source: MealSourceEntity.custom,
      detailed: true,
    );
  }

  test(
    'GY path: edit library egg -> new entry first, original second',
    () async {
      final original = libraryEgg();
      expect(original.code, 'library:鸡蛋（生）');
      // Edit form identity: library code mints a fresh own id.
      expect(codeAfterEdit(original, '', newId: () => 'fresh-id'), 'fresh-id');
      expect(
        codeAfterEdit(original, null, newId: () => 'fresh-id'),
        'fresh-id',
      );
      // A typed barcode still wins.
      expect(codeAfterEdit(original, '8437000261452'), '8437000261452');

      final saved = await bloc.saveCustomMeal(
        supplementedEgg(),
        previous: original,
        asNewEntry: true,
      );
      expect(saved.code, isNot(startsWith('library:')));
      expect(customMealBox.length, 1);

      final candidates = customMealBox.values
          .map(MealEntity.fromMealDBO)
          .where((m) => mealMatchesFoodQuery(m, '鸡蛋'))
          .toList();
      final ranked = ownMealsFirst(
        candidates: candidates,
        library: searchLocalFoodLibrary('鸡蛋'),
      );
      expect(ranked.first.code, saved.code);
      expect(
        ranked.first.nutriments.extraNutrients100?['water'],
        closeTo(76.15, 0.001),
      );
      expect(ranked[1].code, 'library:鸡蛋（生）');
      expect(mealOriginBadge(ranked.first), '我的');
      expect(mealOriginBadge(ranked[1]), '食物库');
    },
  );

  test('rescue: pre-fix library-coded supplemented copy ranks first, '
      'original second, deletable without touching diary', () async {
    final rescued = supplementedEgg();
    await customMealBox.add(MealDBO.fromMealEntity(rescued));
    await intakeBox.add(
      IntakeDBO(
        id: 'lunch-egg',
        unit: 'g',
        amount: 50,
        type: IntakeTypeDBO.lunch,
        meal: MealDBO.fromMealEntity(rescued),
        dateTime: DateTime(2026, 12, 22, 12),
      ),
    );
    final ranked = ownMealsFirst(
      candidates: customMealBox.values.map(MealEntity.fromMealDBO).toList(),
      library: searchLocalFoodLibrary('鸡蛋'),
    );
    expect(ranked.first.code, 'library:鸡蛋（生）');
    expect(
      ranked.first.nutriments.extraNutrients100?['water'],
      closeTo(76.15, 0.001),
    );
    expect(ranked[1].code, 'library:鸡蛋（生）');
    expect(ranked[1].nutriments.extraNutrients100?['water'], isNull);
    expect(mealOriginBadge(ranked.first), '我的');
    expect(isDeletableOwnMeal(ranked.first), isTrue);
    expect(isDeletableOwnMeal(ranked[1]), isFalse);

    await customSource.deleteCustomMeal(rescued.code!);
    expect(customMealBox.length, 0);
    // Diary snapshot untouched.
    expect(intakeBox.length, 1);
    expect(intakeBox.values.single.meal.name, rescued.name);
  });

  test('unedited library history copy does not duplicate the original', () {
    final ranked = ownMealsFirst(
      candidates: [libraryEgg()],
      library: searchLocalFoodLibrary('鸡蛋'),
    );
    expect(ranked.where((m) => m.code == 'library:鸡蛋（生）'), hasLength(1));
  });

  testWidgets('quantity window: egg opens 1 颗， 2 颗 = 100 g; '
      'tray row tap edits quantity', (tester) async {
    final egg = libraryEgg();
    final tray = LogTray();
    LogTrayItem? chosen;
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => EnergyUnitProvider(usesKilojoules: false),
        child: MaterialApp(
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => Column(
                children: [
                  FilledButton(
                    onPressed: () async {
                      final (quantity, unit) = defaultQuantityUnit(
                        egg,
                        usesImperialUnits: false,
                        defaultToRawFoodUnits: false,
                      );
                      chosen = await showQuantityDialog(
                        context,
                        meal: egg,
                        initialQuantity: quantity,
                        initialUnit: unit,
                      );
                      if (chosen != null) tray.add(chosen!);
                    },
                    child: const Text('add'),
                  ),
                  ListenableBuilder(
                    listenable: tray,
                    builder: (context, _) => LogTrayList(tray: tray),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('add'));
    await tester.pumpAndSettle();
    // Opens at 1 颗.
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('quantity-input')))
          .controller!
          .text,
      '1',
    );
    expect(find.textContaining('颗'), findsWidgets);
    await tester.enterText(find.byKey(const Key('quantity-input')), '2');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quantity-confirm')));
    await tester.pumpAndSettle();
    expect(chosen, isNotNull);
    expect(chosen!.amount, closeTo(100, 0.001));
    expect(chosen!.unit, 'g');
    expect(chosen!.quantity, 2);
    expect(chosen!.displayUnit, 'piece');
    expect(tray.items.single.amount, closeTo(100, 0.001));

    // Tap the tray row, change to 3 颗 = 150 g.
    await tester.tap(find.textContaining('鸡蛋'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('quantity-input')), '3');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quantity-confirm')));
    await tester.pumpAndSettle();
    expect(tray.items.single.amount, closeTo(150, 0.001));
    expect(tray.items.single.quantity, 3);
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
