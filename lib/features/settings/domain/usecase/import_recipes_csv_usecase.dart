import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:opennutritracker/core/domain/usecase/save_recipe_usecase.dart';
import 'package:opennutritracker/core/utils/csv_recipe_importer.dart';
import 'package:opennutritracker/features/settings/domain/usecase/import_data_usecase.dart'
    show PickImportFile;

class ImportRecipesCsvResult {
  /// Recipes actually added (new content-derived id).
  final int imported;

  /// Recipes already stored under the same content-derived id,
  /// overwritten in place instead of duplicated (fix26.35).
  final int duplicates;
  final int skippedRows;
  final List<String> errorMessages;

  const ImportRecipesCsvResult({
    required this.imported,
    this.duplicates = 0,
    required this.skippedRows,
    required this.errorMessages,
  });
}

Future<PlatformFile?> _pickCsvFile() =>
    FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['csv']);

/// Picks a CSV file from disk, parses it via [CsvRecipeImporter], and
/// persists each recipe via [SaveRecipeUseCase] (which re-aggregates
/// nutrition so values are consistent with the rest of the recipe flows).
class ImportRecipesCsvUsecase {
  final SaveRecipeUseCase _saveRecipeUseCase;

  /// Seam for tests: `FilePicker.pickFile` is static and needs a platform
  /// channel, so the picker outcomes plus the save-side wiring
  /// (`totalWeightOverridden`, #1194) can only be driven from here.
  final PickImportFile _pickFile;

  ImportRecipesCsvUsecase(
    this._saveRecipeUseCase, {
    PickImportFile pickFile = _pickCsvFile,
  }) : _pickFile = pickFile;

  /// Returns null when the user cancelled the file picker.
  Future<ImportRecipesCsvResult?> importFromPickedFile() async {
    final picked = await _pickFile();
    if (picked == null) {
      return null;
    }

    // fix26.44 (row23 residual): read bytes, never File(path) — on
    // web the picker returns a blob: URI whose path is null, and
    // treating that as a cancelled pick silently imported nothing.
    final content = utf8.decode(await picked.readAsBytes());

    final parseResult = CsvRecipeImporter.parse(content);

    final existingIds = _saveRecipeUseCase.existingRecipeIds();
    var added = 0;
    var duplicates = 0;
    for (final imported in parseResult.recipes) {
      if (existingIds.add(imported.recipe.id)) {
        added++;
      } else {
        duplicates++;
      }
      // The CSV importer pre-computes nutrition, but SaveRecipeUseCase
      // recomputes on save anyway — that's intentional, so the same code
      // path runs whether the recipe came from CSV import, the builder,
      // or QR import. `totalWeightOverridden` is threaded through so an
      // explicit `recipe_total_weight_g` survives the recompute instead
      // of collapsing back to the ingredient sum (#1139 / #1194).
      await _saveRecipeUseCase.save(
        imported.recipe,
        totalWeightOverridden: imported.totalWeightOverridden,
      );
    }

    return ImportRecipesCsvResult(
      imported: added,
      duplicates: duplicates,
      skippedRows: parseResult.errors.length,
      errorMessages: parseResult.errors,
    );
  }
}
