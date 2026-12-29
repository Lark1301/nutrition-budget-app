import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/data/dbo/intake_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_nutriments_dbo.dart';
import 'package:opennutritracker/features/settings/domain/full_backup.dart';

Map<String, dynamic> _nutriments(Object? extra) => {
  'energyKcal100': 100,
  'carbohydrates100': null,
  'fat100': null,
  'proteins100': null,
  'sugars100': null,
  'saturatedFat100': null,
  'fiber100': null,
  'extraNutrients100': extra,
};

void main() {
  test('fix26.34 BUILD stamp', () {
    expect(
      File('lib/core/utils/app_const.dart').readAsStringSync(),
      contains('20261227-17.fix26.34'),
    );
  });

  // Pages fix26.33: choosing qa2633-backup-dedup.json (intakes whose
  // nutriments carry "extraNutrients100": {}) failed both imports with
  // "Instance of 'Map<dynamic, double>' is not a subtype of
  // Map<String, dynamic>".
  test('empty extraNutrients100 map imports instead of crashing', () {
    final decoded = jsonDecode(jsonEncode(_nutriments({})));
    final dbo = MealNutrimentsDBO.fromJson(
      (decoded as Map).cast<String, dynamic>(),
    );
    expect(dbo.energyKcal100, 100);
    expect(dbo.extraNutrients100, isEmpty);
  });

  test('non-empty extraNutrients100 keeps values, ints become doubles', () {
    final decoded = jsonDecode(
      jsonEncode(_nutriments({'vitaminK2': 12, 'drainedBasis': 1})),
    );
    final dbo = MealNutrimentsDBO.fromJson(
      (decoded as Map).cast<String, dynamic>(),
    );
    expect(dbo.extraNutrients100, {'vitaminK2': 12.0, 'drainedBasis': 1.0});
  });

  test('full backup intake row with empty extra decodes end to end', () {
    final backup = decodeFullBackup(
      jsonEncode({
        'format': fullBackupFormat,
        'version': 1,
        'data': {
          'intakes': [
            {
              'id': 'qa2634-1',
              'unit': 'g',
              'amount': 100,
              'type': 'breakfast',
              'dateTime': '2027-02-17T08:00:00.000',
              'meal': {
                'code': 'qa2634-food',
                'name': 'QA2634',
                'mealQuantity': '100',
                'mealUnit': 'g',
                'servingQuantity': 100,
                'servingUnit': 'g',
                'servingSize': '100g',
                'source': 'custom',
                'nutriments': _nutriments({}),
                'detailed': false,
                'machineTranslatedName': false,
                'dataVersion': 1,
              },
            },
          ],
        },
      }),
    );
    final row = backup.datasets['intakes']!.single;
    final intake = IntakeDBO.fromJson(row);
    expect(intake.id, 'qa2634-1');
    expect(intake.meal.nutriments.extraNutrients100, isEmpty);
  });

  test('malformed extraNutrients100 gives readable error, not a crash', () {
    // Non-map extra: generated cast would throw a raw TypeError.
    expect(
      () => MealNutrimentsDBO.fromJson(_nutriments('oops')),
      throwsFormatException,
    );
    // Non-numeric values are dropped, numeric kept (existing caliber).
    final dbo = MealNutrimentsDBO.fromJson(
      _nutriments({'vitaminK2': 'x', 'folate': 30}),
    );
    expect(dbo.extraNutrients100, {'folate': 30.0});
  });
}
