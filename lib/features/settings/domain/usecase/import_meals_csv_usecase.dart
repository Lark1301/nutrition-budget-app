import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:opennutritracker/core/data/data_source/custom_meal_data_source.dart';
import 'package:opennutritracker/core/data/dbo/meal_dbo.dart';
import 'package:opennutritracker/core/utils/csv_meal_importer.dart';
import 'package:opennutritracker/features/settings/domain/usecase/import_data_usecase.dart'
    show PickImportFile;

Future<PlatformFile?> _pickCsvFile() =>
    FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['csv']);

class ImportMealsCsvResult {
  /// Meals actually added (new code/name identity).
  final int imported;

  /// Meals whose code/name already existed and were overwritten
  /// in place instead of added again (fix26.35).
  final int duplicates;
  final int skipped;
  final List<String> errorMessages;

  /// True when at least one imported meal had a barcode set. The UI uses
  /// this to nudge the user to contribute the product to Open Food Facts.
  final bool anyImportedHadBarcode;

  const ImportMealsCsvResult({
    required this.imported,
    this.duplicates = 0,
    required this.skipped,
    required this.errorMessages,
    required this.anyImportedHadBarcode,
  });
}

/// Picks a CSV file from disk, parses it via [CsvMealImporter], and saves
/// the successfully-parsed meals into the existing custom-meal box. The
/// caller surfaces the counts via a snackbar / dialog.
class ImportMealsCsvUsecase {
  final CustomMealDataSource _customMealDataSource;

  /// Seam for tests: `FilePicker.pickFile` is static and needs a
  /// platform channel (same shape as the recipe importers).
  final PickImportFile _pickFile;

  ImportMealsCsvUsecase(
    this._customMealDataSource, {
    PickImportFile pickFile = _pickCsvFile,
  }) : _pickFile = pickFile;

  /// Returns null when the user cancelled the file picker.
  Future<ImportMealsCsvResult?> importFromPickedFile() async {
    final picked = await _pickFile();
    if (picked == null) {
      return null;
    }

    // fix26.44 (row23 residual): read bytes, never File(path) — on
    // web the picker returns a blob: URI whose path is null, and
    // treating that as a cancelled pick silently imported nothing
    // (supervision spot-check: CSV interval food not searchable).
    final content = utf8.decode(await picked.readAsBytes());

    final parseResult = CsvMealImporter.parse(content);

    // fix26.35 (row17): count by the identity saveCustomMeal
    // matches on (code when present, else name), so re-importing
    // the same file reports added 0 / duplicates N.
    final existing = _customMealDataSource.getAllCustomMeals();
    final codes = {
      for (final meal in existing)
        if (meal.code != null) meal.code!,
    };
    final names = {
      for (final meal in existing)
        if (meal.name != null) meal.name!,
    };
    var added = 0;
    var duplicates = 0;
    for (final meal in parseResult.meals) {
      final duplicate = meal.code != null
          ? codes.contains(meal.code)
          : names.contains(meal.name);
      if (duplicate) {
        duplicates++;
      } else {
        added++;
      }
      if (meal.code != null) codes.add(meal.code!);
      if (meal.name != null) names.add(meal.name!);
      await _customMealDataSource.saveCustomMeal(MealDBO.fromMealEntity(meal));
    }

    return ImportMealsCsvResult(
      imported: added,
      duplicates: duplicates,
      skipped: parseResult.errors.length,
      errorMessages: parseResult.errors,
      anyImportedHadBarcode: parseResult.meals.any(
        (m) => m.code != null && m.code!.isNotEmpty,
      ),
    );
  }
}
