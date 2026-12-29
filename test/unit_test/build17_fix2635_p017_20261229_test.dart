import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/calc/fix23_rules.dart';
import 'package:opennutritracker/core/utils/csv_recipe_importer.dart';
import 'package:opennutritracker/core/utils/json_recipe_importer.dart';

void main() {
  test('fix26.35 BUILD stamp', () {
    expect(
      File('lib/core/utils/app_const.dart').readAsStringSync(),
      contains('20261227-17.fix26.35'),
    );
  });

  // Dual-site fix26.34: the second import of the same 2-record backup
  // still read "饮食记录 2 条" (Spanish UI), with no added/duplicates
  // counts, although the upsert merge kept the record count unchanged.
  test('second import counts added 0 duplicates 2 in every language', () {
    final counts = importResultCounts(['a', 'b'], ['a', 'b']);
    expect(counts.added, 0);
    expect(counts.duplicates, 2);
    expect(importResultLabelZh(0, 2), contains('新增 0 条'));
    expect(importResultLabelZh(0, 2), contains('跳过重复 2 条'));
    expect(importResultLabelHant(0, 2), contains('新增 0 條'));
    expect(importResultLabelHant(0, 2), contains('略過重複 2 條'));
    expect(importResultLabelEs(0, 2), contains('0 añadidos'));
    expect(importResultLabelEs(0, 2), contains('2 duplicados omitidos'));
    expect(importResultLabelEn(0, 2), contains('0 added'));
    expect(importResultLabelEn(0, 2), contains('2 duplicates skipped'));
  });

  test('full-backup counts aggregate every dataset, not intakes only', () {
    final first = importResultCountsForDatasets([
      (existing: <String>[], imported: ['intake-1', 'intake-2']),
      (existing: <String>[], imported: ['meal-1']),
      (existing: ['recipe-1'], imported: ['recipe-1', 'recipe-2']),
    ]);
    expect(first.added, 4);
    expect(first.duplicates, 1);

    final second = importResultCountsForDatasets([
      (existing: ['intake-1', 'intake-2'], imported: ['intake-1', 'intake-2']),
      (existing: ['meal-1'], imported: ['meal-1']),
      (existing: ['recipe-1', 'recipe-2'], imported: ['recipe-1', 'recipe-2']),
    ]);
    expect(second.added, 0);
    expect(second.duplicates, 5);
  });

  test('recipe file imports derive stable ids so re-import upserts', () {
    final json1 = JsonRecipeImporter.parse(JsonRecipeImporter.sampleJson());
    final json2 = JsonRecipeImporter.parse(JsonRecipeImporter.sampleJson());
    expect(json1.recipes, isNotEmpty);
    expect(
      json2.recipes.map((r) => r.recipe.id),
      json1.recipes.map((r) => r.recipe.id),
    );
    expect(
      json2.recipes.first.recipe.ingredients.map((i) => i.snapshotMeal.code),
      json1.recipes.first.recipe.ingredients.map((i) => i.snapshotMeal.code),
    );

    final csv1 = CsvRecipeImporter.parse(CsvRecipeImporter.sampleCsv());
    final csv2 = CsvRecipeImporter.parse(CsvRecipeImporter.sampleCsv());
    expect(csv1.recipes, isNotEmpty);
    expect(
      csv2.recipes.map((r) => r.recipe.id),
      csv1.recipes.map((r) => r.recipe.id),
    );
  });

  test('all restore entries surface added/duplicates counts', () {
    final fullBackup = File(
      'lib/features/settings/presentation/widgets/full_backup_dialog.dart',
    ).readAsStringSync();
    expect(fullBackup, contains('importResultLabelHant'));
    expect(fullBackup, contains('importResultLabelEs'));
    expect(fullBackup, contains('importResultCountsForDatasets'));

    final competitor = File(
      'lib/features/settings/presentation/widgets/competitor_csv_import_dialog.dart',
    ).readAsStringSync();
    expect(competitor, contains('importResultCounts('));
    expect(competitor, contains('importResultLabelEs'));

    final customFood = File(
      'lib/features/settings/presentation/widgets/import_custom_food_data_dialog.dart',
    ).readAsStringSync();
    expect(customFood, contains('state.duplicates'));
  });
}
