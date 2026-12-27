import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/calendar_day_bloc.dart';

IntakeEntity _intake(String id) => IntakeEntity(
  id: id,
  unit: 'g',
  amount: 100,
  type: IntakeTypeEntity.dinner,
  dateTime: DateTime(2026, 1, 1, 19),
  meal: MealEntity(
    code: id,
    name: 'Meal $id',
    url: null,
    mealQuantity: '100',
    mealUnit: 'g',
    servingQuantity: null,
    servingUnit: 'g',
    servingSize: '100 g',
    nutriments: MealNutrimentsEntity(
      energyKcal100: 200,
      carbohydrates100: 20,
      fat100: 10,
      proteins100: 5,
      sugars100: null,
      saturatedFat100: null,
      fiber100: null,
    ),
    source: MealSourceEntity.custom,
  ),
);

CalendarDayLoaded _loaded(List<IntakeEntity> dinner) => CalendarDayLoaded(
  null,
  const [],
  const [],
  const [],
  dinner,
  const [],
  0,
  0,
  0,
  0,
  25,
  25,
  25,
  25,
);

void main() {
  // 2026-12-26 audit: props omitted the intake lists, so a fresh
  // load after trash-undo / cross-meal drag could compare equal to
  // the stale state and be deduped away, leaving the Diary showing
  // pre-undo entries while the store held the restored row.
  test('Loaded states differing only in entries are not equal', () {
    expect(_loaded([_intake('a')]), isNot(_loaded(const [])));
    expect(_loaded([_intake('a')]), isNot(_loaded([_intake('b')])));
    expect(_loaded([_intake('a')]), _loaded([_intake('a')]));
  });
}
