// fix26.26 row11 residual: paste fortified fill + Pages save failure.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/hive_db_provider.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_groups_form.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';

void main() {
  test('paste nested fortifiedAmount object fills form and survives save', () {
    // Exact Workers sample 2026-12-29: total parsed, fortified lost.
    final parsed = parseNutritionLabelPaste(
      '{"name":"QA","energyKcal":100,"magnesium":300,'
      '"fortifiedAmount":{"magnesium":250}}',
    );
    expect(parsed.magnesiumMg100, 300);
    expect(parsed.extraNutrients100['fortifiedAmount:magnesium'], 250);
    // Paste -> confirmation form: fortified field visibly filled.
    final controllers = createNutrientControllers(null);
    addTearDown(() => disposeNutrientControllers(controllers));
    fillNutrientControllers(controllers, parsed.toNutriments());
    expect(controllers['fortifiedAmount:magnesium']!.text, '250.0');
    expect(controllers['magnesium']!.text, '300.0');
    // Form -> saved entity -> reopen keeps both.
    final built = nutrimentsFromNutrientValues(
      readNutrientControllers(controllers),
    );
    expect(built.magnesium100, 300);
    expect(built.extraNutrients100?['fortifiedAmount:magnesium'], 250);
    fillNutrientControllers(controllers, built);
    expect(controllers['fortifiedAmount:magnesium']!.text, '250.0');
  });

  test('paste plural fortifiedAmounts and per100 nesting', () {
    final parsed = parseNutritionLabelPaste(
      '{"name":"QA","per100":{"energyKcal":100,"magnesium":300,'
      '"fortifiedAmounts":{"magnesium":250}}}',
    );
    expect(parsed.extraNutrients100['fortifiedAmount:magnesium'], 250);
  });

  test('paste text fortified lines es/zh keep total and part separate', () {
    final es = parseNutritionLabelPaste(
      'Energía 100 kcal\nMagnesio 300 mg\nMagnesio fortificado 250 mg',
    );
    expect(es.magnesiumMg100, 300);
    expect(es.extraNutrients100['fortifiedAmount:magnesium'], 250);
    final zh = parseNutritionLabelPaste('能量 100 kcal\n镁 300 mg\n其中强化镁 250 mg');
    expect(zh.magnesiumMg100, 300);
    expect(zh.extraNutrients100['fortifiedAmount:magnesium'], 250);
  });

  test('save failure classifier covers web IDB DOMException names', () {
    for (final name in [
      'NotFoundError: object store not found',
      'ReadOnlyError',
      'VersionError',
      'UnknownError',
      'DataError',
    ]) {
      expect(
        HiveDBProvider.saveFailureKind(Exception(name)),
        'idb',
        reason: name,
      );
    }
    expect(HiveDBProvider.saveFailureKind(Exception('disk full')), 'other');
  });

  test('save failure is visible with original error and retry action', () {
    final edit = File(
      'lib/features/edit_meal/presentation/edit_meal_screen.dart',
    ).readAsStringSync();
    expect(edit, contains('errorMealSave'));
    expect(edit, contains('exception'));
    expect(edit, contains('SnackBarAction'));
    final paste = File(
      'lib/features/add_meal/presentation/screens/'
      'paste_nutrition_label_screen.dart',
    ).readAsStringSync();
    expect(paste, contains('SnackBarAction'));
  });
}
