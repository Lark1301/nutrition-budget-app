// fix20 R045: nutrient-density search food rows hardcoded
// IntakeTypeEntity.snack, so entering from e.g. lunch and picking
// a food landed the detail/direct-add in 零食 (the tray path
// already logged under the parent meal). The screen already
// received the parent day + intakeType + tray from
// add_meal_screen; the food row just never used it.
//
// Source guard (same style as other build17 fix tests): the
// pass-through chain must stay wired for all five sections and
// no hardcoded meal type may creep back into the food row.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';

String _read(String path) => File(path).readAsStringSync();

void main() {
  final nutrientSearch = _read(
    'lib/features/add_meal/presentation/screens/'
    'nutrient_search_screen.dart',
  );
  final addMeal = _read(
    'lib/features/add_meal/presentation/add_meal_screen.dart',
  );

  group('fix20 R045 nutrient search parent-meal pass-through', () {
    test('five sections exist and none is hardcoded in the screen', () {
      expect(IntakeTypeEntity.values, hasLength(5));
      // The supplement tab legitimately tags its own items
      // supplement; every other section literal is a hardcode.
      for (final type in IntakeTypeEntity.values) {
        if (type == IntakeTypeEntity.supplement) continue;
        expect(
          nutrientSearch.contains('IntakeTypeEntity.${type.name}'),
          isFalse,
          reason:
              'nutrient_search_screen must not hardcode '
              'IntakeTypeEntity.${type.name}; food rows carry the '
              'parent meal (widget.intakeType)',
        );
      }
    });

    test('food row opens detail with the parent intakeType', () {
      expect(
        nutrientSearch,
        contains(
          '_openMeal(\n'
          '                  mealFromFoodLibraryEntry(row.entry),\n'
          '                  widget.intakeType,\n'
          '                )',
        ),
      );
    });

    test('supplement tab still tags its items supplement', () {
      expect(
        nutrientSearch,
        contains(
          '_openMeal(\n'
          '                  row.intake.meal,\n'
          '                  IntakeTypeEntity.supplement,\n'
          '                )',
        ),
      );
    });

    test('_openMeal forwards type, day and tray unchanged', () {
      expect(
        nutrientSearch,
        contains(
          'MealDetailScreenArguments(\n'
          '        meal,\n'
          '        type,\n'
          '        widget.day,\n'
          '        widget.usesImperialUnits,\n'
          '        logTray: widget.logTray,\n'
          '      )',
        ),
      );
      // No parent-supplement override masking a hardcoded row type.
      expect(
        nutrientSearch.contains(
          'widget.intakeType == IntakeTypeEntity.supplement',
        ),
        isFalse,
      );
    });

    test('add_meal entry passes parent day, meal type and tray', () {
      expect(
        addMeal,
        contains(
          'NutrientSearchScreen(\n'
          '                      day: _day,\n'
          '                      intakeType: _mealType.getIntakeType(),',
        ),
      );
      expect(addMeal, contains('logTray: _logTray,'));
    });

    test('screen requires day + intakeType (no default meal)', () {
      expect(nutrientSearch, contains('required this.day,'));
      expect(nutrientSearch, contains('required this.intakeType,'));
    });
  });
}
