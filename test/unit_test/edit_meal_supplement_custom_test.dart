import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/data/data_source/custom_meal_data_source.dart';
import 'package:opennutritracker/core/data/repository/config_repository.dart';
import 'package:opennutritracker/core/data/repository/favourite_meal_repository.dart';
import 'package:opennutritracker/core/data/repository/intake_repository.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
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

/// Supplementing a scanned product (e.g. Agua Auchan with no macros in
/// the database) must produce the user's custom version under the same
/// barcode — that is what the barcode lookup prefers next scan — and
/// must not wipe nutrients the form does not show.
void main() {
  late EditMealBloc bloc;

  setUp(() {
    final fake = _Fake();
    bloc = EditMealBloc(fake, fake, fake, fake, fake);
  });

  tearDown(() async => bloc.close());

  MealEntity scannedWater() => const MealEntity(
    code: '8412345678905',
    name: 'Agua Auchan',
    brands: 'Auchan',
    url: null,
    mealQuantity: '1500',
    mealUnit: 'ml',
    servingQuantity: null,
    servingUnit: 'ml',
    servingSize: null,
    nutriments: MealNutrimentsEntity(
      energyKcal100: null,
      carbohydrates100: null,
      fat100: null,
      proteins100: null,
      sugars100: null,
      saturatedFat100: null,
      fiber100: null,
      salt100: 0.01,
      calcium100: 12,
      vitaminC100: 3,
    ),
    source: MealSourceEntity.off,
    detailed: true,
  );

  test('edited OFF product becomes custom, barcode kept, zeros stored', () {
    final meal = bloc.createNewMealEntity(
      scannedWater(),
      'Agua Auchan',
      'Auchan',
      '1500',
      '',
      '100',
      'ml',
      '0',
      '0',
      '0',
      '0',
      barcodeOverride: '8412345678905',
    );
    expect(meal.source, MealSourceEntity.custom);
    expect(meal.code, '8412345678905');
    expect(meal.nutriments.energyKcal100, 0);
    expect(meal.nutriments.carbohydrates100, 0);
    expect(meal.nutriments.fat100, 0);
    expect(meal.nutriments.proteins100, 0);
  });

  test('nutrients the form does not show carry over unchanged', () {
    final meal = bloc.createNewMealEntity(
      scannedWater(),
      'Agua Auchan',
      'Auchan',
      '1500',
      '',
      '100',
      'ml',
      '0',
      '0',
      '0',
      '0',
      barcodeOverride: '8412345678905',
    );
    expect(meal.nutriments.salt100, 0.01);
    expect(meal.nutriments.calcium100, 12);
    expect(meal.nutriments.vitaminC100, 3);
  });

  test('untouched micro field is not rescaled by a non-100 base', () {
    final meal = bloc.createNewMealEntity(
      scannedWater(),
      'Agua Auchan',
      'Auchan',
      '1500',
      '',
      '50', // typed values are per 50 ml
      'ml',
      '0',
      '0',
      '0',
      '0',
      barcodeOverride: '8412345678905',
    );
    // Calcium was already per-100; it must stay 12, not become 24.
    expect(meal.nutriments.calcium100, 12);
  });
}
