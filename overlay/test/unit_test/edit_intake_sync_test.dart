import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:opennutritracker/core/data/data_source/custom_meal_data_source.dart';
import 'package:opennutritracker/core/data/data_source/intake_data_source.dart';
import 'package:opennutritracker/core/data/data_source/tracked_day_data_source.dart';
import 'package:opennutritracker/core/data/dbo/config_dbo.dart';
import 'package:opennutritracker/core/data/dbo/intake_dbo.dart';
import 'package:opennutritracker/core/data/dbo/intake_type_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_dbo.dart';
import 'package:opennutritracker/core/data/dbo/tracked_day_dbo.dart';
import 'package:opennutritracker/core/data/repository/config_repository.dart';
import 'package:opennutritracker/core/data/repository/favourite_meal_repository.dart';
import 'package:opennutritracker/core/data/repository/intake_repository.dart';
import 'package:opennutritracker/core/data/repository/tracked_day_repository.dart';
import 'package:opennutritracker/core/domain/usecase/add_tracked_day_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/edit_meal/presentation/bloc/edit_meal_bloc.dart';

import '../helpers/fake_hive_db_provider.dart';
import '../helpers/hive_test_setup.dart';

/// GY 2026-12-22: editing a food from a diary entry (import-overwrite or
/// manual) must rewrite that one entry's meal snapshot on save, with the
/// day totals following. Same-name history stays untouched.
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
    customMealBox = await Hive.openBox<MealDBO>('sync_custom_$stamp');
    intakeBox = await Hive.openBox<IntakeDBO>('sync_intake_$stamp');
    trackedDayBox = await Hive.openBox<TrackedDayDBO>('sync_tracked_$stamp');
    final configBox = await Hive.openBox<ConfigDBO>('sync_config_$stamp');
    final db = FakeHiveDBProvider(
      configBox: configBox,
      customMealBox: customMealBox,
      intakeBox: intakeBox,
      trackedDayBox: trackedDayBox,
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

  MealEntity egg({
    required double kcal,
    required double fat,
    required double protein,
    required double carbs,
  }) => MealEntity(
    code: '8437000261452',
    name: 'Huevos',
    url: null,
    mealQuantity: '100',
    mealUnit: 'g',
    servingQuantity: 50,
    servingUnit: 'g',
    servingSize: '',
    nutriments: MealNutrimentsEntity(
      energyKcal100: kcal,
      carbohydrates100: carbs,
      fat100: fat,
      proteins100: protein,
      sugars100: null,
      saturatedFat100: null,
      fiber100: null,
    ),
    source: MealSourceEntity.custom,
  );

  IntakeDBO intakeOf(String id, MealEntity meal, DateTime when) => IntakeDBO(
    id: id,
    unit: 'g',
    amount: 100,
    type: IntakeTypeDBO.breakfast,
    meal: MealDBO.fromMealEntity(meal),
    dateTime: when,
  );

  test(
    'sync rewrites only the edited entry and reconciles day totals',
    () async {
      // Dirty scanned values (fat 475.5) vs corrected library egg.
      final dirty = egg(kcal: 4755, fat: 475.5, protein: 628, carbs: 7.2);
      final fixed = egg(kcal: 143, fat: 9.51, protein: 12.56, carbs: 0.72);
      await intakeBox.addAll([
        intakeOf('today', dirty, day),
        intakeOf('history', dirty, day.subtract(const Duration(days: 1))),
      ]);
      await addTrackedDay.addNewTrackedDay(day, 2000, 250, 70, 100);
      await addTrackedDay.addDayCaloriesTracked(day, 4755);
      await addTrackedDay.addDayMacrosTracked(
        day,
        carbsTracked: 7.2,
        fatTracked: 475.5,
        proteinTracked: 628,
      );

      final ok = await bloc.syncEditedMealToIntake(
        intakeId: 'today',
        meal: fixed,
      );

      expect(ok, isTrue);
      final today = intakeBox.values.singleWhere((i) => i.id == 'today');
      expect(today.meal.nutriments.energyKcal100, 143);
      expect(today.meal.nutriments.fat100, 9.51);
      expect(today.meal.nutriments.proteins100, 12.56);
      expect(today.amount, 100);
      expect(today.unit, 'g');
      expect(today.dateTime, day);

      // Same-name history is not rewritten.
      final history = intakeBox.values.singleWhere((i) => i.id == 'history');
      expect(history.meal.nutriments.fat100, 475.5);
      expect(intakeBox.length, 2);

      // Day totals follow the corrected snapshot.
      final tracked = trackedDayBox.values.single;
      expect(tracked.caloriesTracked, closeTo(143, 0.001));
      expect(tracked.carbsTracked, closeTo(0.72, 0.001));
      expect(tracked.fatTracked, closeTo(9.51, 0.001));
      expect(tracked.proteinTracked, closeTo(12.56, 0.001));
    },
  );

  test('sync with a missing entry is a no-op returning false', () async {
    final ok = await bloc.syncEditedMealToIntake(
      intakeId: 'gone',
      meal: egg(kcal: 143, fat: 9.51, protein: 12.56, carbs: 0.72),
    );
    expect(ok, isFalse);
    expect(intakeBox.length, 0);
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
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('Unexpected call: ${invocation.memberName}');
}
