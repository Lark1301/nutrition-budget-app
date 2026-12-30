import 'dart:convert';
import 'package:opennutritracker/core/data/data_source/user_activity_dbo.dart';
import 'package:opennutritracker/core/data/dbo/intake_dbo.dart';
import 'package:opennutritracker/core/data/dbo/intake_type_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_nutriments_dbo.dart';
import 'package:opennutritracker/core/data/dbo/physical_activity_dbo.dart';
import 'package:opennutritracker/core/data/dbo/tracked_day_dbo.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/csv_row_parser.dart';
import 'package:opennutritracker/core/utils/extensions.dart';
import 'package:opennutritracker/core/utils/web_url.dart';

/// Serializes the three exportable Hive datasets (intakes, user activities,
/// tracked days) to flat CSV alongside the existing JSON export. The same
/// utility offers a `parse...FromCsv` symmetry for each format so a round
/// trip (export -> import) lands at structurally-equal DBOs. The
/// `csv_meal_importer.dart` already in the codebase only knew how to
/// import *custom meals*; this module fills the missing leg for the
/// settings-screen export bundle.
///
/// Why CSV when JSON is already produced: see issues #40 and #132. A
/// plaintext column format is easier to inspect in a spreadsheet, easier
/// to diff under a Syncthing-style sync, and friendlier for the user
/// keeping a long-running backup outside the app's encrypted Hive box.
/// The JSON file remains the canonical full backup; CSV is a
/// spreadsheet report whose intake/tracked-day rows round-trip
/// (R051 fields included) but which omits recipes/photos/settings.
class CsvDataExporter {
  // Intake columns. Order matters for the generated CSV; the parser is
  // header-driven and tolerates re-ordering.
  static const intakeColumns = <String>[
    'id',
    'date_time',
    'type',
    'amount',
    'unit',
    'meal_code',
    'meal_name',
    'meal_brands',
    'meal_source',
    'meal_backend_source',
    'meal_quantity',
    'meal_unit',
    'meal_serving_quantity',
    'meal_serving_unit',
    'meal_serving_size',
    'meal_thumbnail_url',
    'meal_main_image_url',
    'meal_url',
    'kcal_per_100g',
    'carbs_per_100g',
    'fat_per_100g',
    'protein_per_100g',
    'sugars_per_100g',
    'saturated_fat_per_100g',
    'fiber_per_100g',
    'monounsaturated_fat_per_100g',
    'polyunsaturated_fat_per_100g',
    'trans_fat_per_100g',
    'cholesterol_per_100g',
    'sodium_per_100g',
    'potassium_per_100g',
    'magnesium_per_100g',
    'calcium_per_100g',
    'iron_per_100g',
    'zinc_per_100g',
    'phosphorus_per_100g',
    'vitamin_a_per_100g',
    'vitamin_c_per_100g',
    'vitamin_d_per_100g',
    'vitamin_b6_per_100g',
    'vitamin_b12_per_100g',
    'niacin_per_100g',
    // Appended last so an older CSV still parses. Mirrors
    // `MealDBO.dataVersion`: a row with `meal_source` of `off` and no value
    // here was written before #775 and holds its micronutrients in raw
    // grams, which the importer scales into app units (#1152).
    'meal_data_version',
    // R051 (Astra 19b): appended so CSV round-trips the fields the
    // budget judgement reads — salt original, mineral-water
    // fields, extra nutrients (methylmercury/omega/D2/D3/... as
    // JSON), estimate marks and the salt/sodium choice. Older
    // CSVs without them still parse (missing = unknown).
    'salt_per_100g',
    'dry_residue_per_100g',
    'bicarbonate_per_100g',
    'chloride_per_100g',
    'extra_nutrients_per_100g_json',
    'estimated_nutrient_ids',
    'salt_sodium_basis',
    'added_sugars_per_100g', // fix26 label added sugar, not free-sugar floor
  ];

  static const userActivityColumns = <String>[
    'id',
    'date',
    'duration',
    'burned_kcal',
    'activity_code',
    'specific_activity',
    'description',
    'mets',
    'tags',
    'type',
    // Appended after the original ten so an older CSV still parses: the
    // parser is header-driven and reads a missing column as null.
    'user_kcal',
    'external_id',
    'source_reported_kcal',
  ];

  static const trackedDayColumns = <String>[
    'day',
    'calorie_goal',
    'calories_tracked',
    'carbs_goal',
    'carbs_tracked',
    'fat_goal',
    'fat_tracked',
    'protein_goal',
    'protein_tracked',
    // R051: per-nutrient goals round-trip too.
    'fibre_goal',
    'sat_fat_goal',
    'sugars_goal',
    'sodium_goal',
    'calcium_goal',
    'iron_goal',
    'potassium_goal',
    'vitamin_d_goal',
    'vitamin_b12_goal',
    'magnesium_goal',
    'carbs_goal_pct',
    'fat_goal_pct',
    'protein_goal_pct',
  ];

  /// Build the intakes CSV string from a list of [IntakeDBO]. Each row
  /// flattens the embedded [MealDBO] and its nutriments so the file can
  /// be opened in a spreadsheet without further joins.
  ///
  /// The quantity and URL are cleaned the way the importer cleans them
  /// (#1476), so a row stored with `"137,0"` or a `javascript:` URL before
  /// 2.6.0 cannot carry either into a backup an older build restores.
  static String intakesToCsv(List<IntakeDBO> intakes) {
    final buf = StringBuffer();
    buf.writeln(intakeColumns.join(','));
    for (final intake in intakes) {
      final meal = intake.meal;
      final n = meal.nutriments;
      final cells = <String>[
        _cell(intake.id),
        _cell(intake.dateTime.toIso8601String()),
        _cell(intake.type.name),
        _num(intake.amount),
        _cell(intake.unit),
        _cell(meal.code),
        _cell(meal.name),
        _cell(meal.brands),
        _cell(meal.source.name),
        _cell(meal.backendSource),
        _cell(meal.mealQuantity?.withDotDecimal()),
        _cell(meal.mealUnit),
        _num(meal.servingQuantity),
        _cell(meal.servingUnit),
        _cell(meal.servingSize),
        _cell(meal.thumbnailImageUrl),
        _cell(meal.mainImageUrl),
        _cell(normalizeWebUrl(meal.url)),
        _num(n.energyKcal100),
        _num(n.carbohydrates100),
        _num(n.fat100),
        _num(n.proteins100),
        _num(n.sugars100),
        _num(n.saturatedFat100),
        _num(n.fiber100),
        _num(n.monounsaturatedFat100),
        _num(n.polyunsaturatedFat100),
        _num(n.transFat100),
        _num(n.cholesterol100),
        _num(n.sodium100),
        _num(n.potassium100),
        _num(n.magnesium100),
        _num(n.calcium100),
        _num(n.iron100),
        _num(n.zinc100),
        _num(n.phosphorus100),
        _num(n.vitaminA100),
        _num(n.vitaminC100),
        _num(n.vitaminD100),
        _num(n.vitaminB6100),
        _num(n.vitaminB12100),
        _num(n.niacin100),
        _num(meal.dataVersion?.toDouble()),
        _num(n.salt100),
        _num(n.dryResidue100),
        _num(n.bicarbonate100),
        _num(n.chloride100),
        _cell(
          n.extraNutrients100 == null || n.extraNutrients100!.isEmpty
              ? null
              : jsonEncode(n.extraNutrients100),
        ),
        _cell(
          n.estimatedNutrientIds == null || n.estimatedNutrientIds!.isEmpty
              ? null
              : n.estimatedNutrientIds!.join('|'),
        ),
        _cell(n.saltSodiumBasis),
        _num(n.extraNutrients100?['addedSugars']),
      ];
      buf.writeln(cells.join(','));
    }
    return buf.toString();
  }

  /// Build the user_activities CSV string from a list of [UserActivityDBO].
  static String userActivitiesToCsv(List<UserActivityDBO> activities) {
    final buf = StringBuffer();
    buf.writeln(userActivityColumns.join(','));
    for (final activity in activities) {
      final pa = activity.physicalActivityDBO;
      // tags is a List<String>; serialize with a `|` separator so the
      // value sits inside a single CSV cell without needing nested
      // escaping. The parser splits on `|` and trims.
      final tagsCell = pa.tags.join('|');
      final cells = <String>[
        _cell(activity.id),
        _cell(activity.date.toIso8601String()),
        _num(activity.duration),
        _num(activity.burnedKcal),
        _cell(pa.code),
        _cell(pa.specificActivity),
        _cell(pa.description),
        _num(pa.mets),
        _cell(tagsCell),
        _cell(pa.type.name),
        _num(activity.userKcal),
        _cell(activity.externalId),
        _num(activity.sourceReportedKcal),
      ];
      buf.writeln(cells.join(','));
    }
    return buf.toString();
  }

  /// Build the tracked_days CSV string from a list of [TrackedDayDBO].
  static String trackedDaysToCsv(List<TrackedDayDBO> days) {
    final buf = StringBuffer();
    buf.writeln(trackedDayColumns.join(','));
    for (final d in days) {
      final cells = <String>[
        _cell(d.day.toIso8601String()),
        _num(d.calorieGoal),
        _num(d.caloriesTracked),
        _num(d.carbsGoal),
        _num(d.carbsTracked),
        _num(d.fatGoal),
        _num(d.fatTracked),
        _num(d.proteinGoal),
        _num(d.proteinTracked),
        _num(d.fibreGoal),
        _num(d.satFatGoal),
        _num(d.sugarsGoal),
        _num(d.sodiumGoal),
        _num(d.calciumGoal),
        _num(d.ironGoal),
        _num(d.potassiumGoal),
        _num(d.vitaminDGoal),
        _num(d.vitaminB12Goal),
        _num(d.magnesiumGoal),
        _num(d.carbsGoalPct),
        _num(d.fatGoalPct),
        _num(d.proteinGoalPct),
      ];
      buf.writeln(cells.join(','));
    }
    return buf.toString();
  }

  /// Parse an intakes CSV back into [IntakeDBO]s. Header-driven so column
  /// re-ordering is tolerated. Returns an empty list for an empty input.
  static List<IntakeDBO> parseIntakesFromCsv(String csv) {
    final rows = _parseRows(csv);
    if (rows.isEmpty) return const [];
    final header = rows.first;
    final out = <IntakeDBO>[];
    for (var i = 1; i < rows.length; i++) {
      final row = _zip(header, rows[i]);
      final nutriments = MealNutrimentsDBO(
        energyKcal100: _double(row['kcal_per_100g']),
        carbohydrates100: _double(row['carbs_per_100g']),
        fat100: _double(row['fat_per_100g']),
        proteins100: _double(row['protein_per_100g']),
        sugars100: _double(row['sugars_per_100g']),
        saturatedFat100: _double(row['saturated_fat_per_100g']),
        fiber100: _double(row['fiber_per_100g']),
        monounsaturatedFat100: _double(row['monounsaturated_fat_per_100g']),
        polyunsaturatedFat100: _double(row['polyunsaturated_fat_per_100g']),
        transFat100: _double(row['trans_fat_per_100g']),
        cholesterol100: _double(row['cholesterol_per_100g']),
        sodium100: _double(row['sodium_per_100g']),
        potassium100: _double(row['potassium_per_100g']),
        magnesium100: _double(row['magnesium_per_100g']),
        calcium100: _double(row['calcium_per_100g']),
        iron100: _double(row['iron_per_100g']),
        zinc100: _double(row['zinc_per_100g']),
        phosphorus100: _double(row['phosphorus_per_100g']),
        vitaminA100: _double(row['vitamin_a_per_100g']),
        vitaminC100: _double(row['vitamin_c_per_100g']),
        vitaminD100: _double(row['vitamin_d_per_100g']),
        vitaminB6100: _double(row['vitamin_b6_per_100g']),
        vitaminB12100: _double(row['vitamin_b12_per_100g']),
        niacin100: _double(row['niacin_per_100g']),
        salt100: _double(row['salt_per_100g']),
        dryResidue100: _double(row['dry_residue_per_100g']),
        bicarbonate100: _double(row['bicarbonate_per_100g']),
        chloride100: _double(row['chloride_per_100g']),
        extraNutrients100: _extraWithAddedSugars(row),
        estimatedNutrientIds: _idsFromCell(row['estimated_nutrient_ids']),
        saltSodiumBasis: SaltSodium.normalizeBasis(
            _nullable(row['salt_sodium_basis'])),
      );
      final meal = MealDBO(
        code: _nullable(row['meal_code']),
        name: _nullable(row['meal_name']),
        brands: _nullable(row['meal_brands']),
        thumbnailImageUrl: _nullable(row['meal_thumbnail_url']),
        mainImageUrl: _nullable(row['meal_main_image_url']),
        url: normalizeWebUrl(row['meal_url']),
        mealQuantity: _nullable(row['meal_quantity'])?.withDotDecimal(),
        mealUnit: _nullable(row['meal_unit']),
        servingQuantity: _double(row['meal_serving_quantity']),
        servingUnit: _nullable(row['meal_serving_unit']),
        servingSize: _nullable(row['meal_serving_size']),
        source: _parseMealSource(row['meal_source']),
        backendSource: _nullable(row['meal_backend_source']),
        nutriments: nutriments,
        dataVersion: _double(row['meal_data_version'])?.toInt(),
      );
      out.add(
        IntakeDBO(
          id: row['id'] ?? '',
          unit: row['unit'] ?? '',
          amount: _double(row['amount']) ?? 0,
          type: _parseIntakeType(row['type']),
          meal: meal,
          dateTime: DateTime.parse(row['date_time'] ?? ''),
        ),
      );
    }
    return out;
  }

  /// Parse a user_activities CSV back into [UserActivityDBO]s.
  static List<UserActivityDBO> parseUserActivitiesFromCsv(String csv) {
    final rows = _parseRows(csv);
    if (rows.isEmpty) return const [];
    final header = rows.first;
    final out = <UserActivityDBO>[];
    for (var i = 1; i < rows.length; i++) {
      final row = _zip(header, rows[i]);
      final rawTags = row['tags'] ?? '';
      final tags = rawTags.isEmpty
          ? <String>[]
          : rawTags.split('|').map((t) => t.trim()).where((t) => t.isNotEmpty).toList();
      final pa = PhysicalActivityDBO(
        row['activity_code'] ?? '',
        row['specific_activity'] ?? '',
        row['description'] ?? '',
        _double(row['mets']) ?? 0,
        tags,
        _parsePhysicalActivityType(row['type']),
      );
      out.add(
        UserActivityDBO(
          row['id'] ?? '',
          _double(row['duration']) ?? 0,
          _double(row['burned_kcal']) ?? 0,
          DateTime.parse(row['date'] ?? ''),
          pa,
          userKcal: _double(row['user_kcal']),
          externalId: _nullable(row['external_id']),
          sourceReportedKcal: _double(row['source_reported_kcal']),
        ),
      );
    }
    return out;
  }

  /// Parse a tracked_days CSV back into [TrackedDayDBO]s.
  static List<TrackedDayDBO> parseTrackedDaysFromCsv(String csv) {
    final rows = _parseRows(csv);
    if (rows.isEmpty) return const [];
    final header = rows.first;
    final out = <TrackedDayDBO>[];
    for (var i = 1; i < rows.length; i++) {
      final row = _zip(header, rows[i]);
      out.add(
        TrackedDayDBO(
          day: DateTime.parse(row['day'] ?? ''),
          calorieGoal: _double(row['calorie_goal']) ?? 0,
          caloriesTracked: _double(row['calories_tracked']) ?? 0,
          carbsGoal: _double(row['carbs_goal']),
          carbsTracked: _double(row['carbs_tracked']),
          fatGoal: _double(row['fat_goal']),
          fatTracked: _double(row['fat_tracked']),
          proteinGoal: _double(row['protein_goal']),
          proteinTracked: _double(row['protein_tracked']),
          fibreGoal: _double(row['fibre_goal']),
          satFatGoal: _double(row['sat_fat_goal']),
          sugarsGoal: _double(row['sugars_goal']),
          sodiumGoal: _double(row['sodium_goal']),
          calciumGoal: _double(row['calcium_goal']),
          ironGoal: _double(row['iron_goal']),
          potassiumGoal: _double(row['potassium_goal']),
          vitaminDGoal: _double(row['vitamin_d_goal']),
          vitaminB12Goal: _double(row['vitamin_b12_goal']),
          magnesiumGoal: _double(row['magnesium_goal']),
          carbsGoalPct: _double(row['carbs_goal_pct']),
          fatGoalPct: _double(row['fat_goal_pct']),
          proteinGoalPct: _double(row['protein_goal_pct']),
        ),
      );
    }
    return out;
  }

  static Map<String, double>? _extraWithAddedSugars(
    Map<String, String> row,
  ) {
    final extra = _extraFromJson(row['extra_nutrients_per_100g_json']);
    final added = _double(row['added_sugars_per_100g']);
    if (added == null) return extra;
    return {...?extra, 'addedSugars': added};
  }

  // --- Internals -----------------------------------------------------------

  static List<List<String>> _parseRows(String csv) {
    final lines = csv.split(RegExp(r'\r?\n')).where((l) => l.trim().isNotEmpty);
    return lines
        .map((l) => CsvRowParser.splitRow(l).map((c) => c.trim()).toList())
        .toList();
  }

  static Map<String, String> _zip(List<String> header, List<String> row) {
    final map = <String, String>{};
    for (var i = 0; i < header.length && i < row.length; i++) {
      map[header[i].toLowerCase()] = row[i];
    }
    return map;
  }

  static Map<String, double>? _extraFromJson(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      throw FormatException('extra nutrients not an object', raw);
    }
    final out = <String, double>{};
    for (final e in decoded.entries) {
      final v = e.value;
      if (v is! num || !v.isFinite) {
        throw FormatException('extra nutrient not finite', raw);
      }
      out[e.key.toString()] = v.toDouble();
    }
    return out.isEmpty ? null : out;
  }

  static List<String>? _idsFromCell(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final ids = raw
        .split('|')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    return ids.isEmpty ? null : ids;
  }

  /// Quote a cell when it contains a character that would break naive CSV
  /// parsing (`,`, `"`, `\n`, or `\r`). Embedded quotes are escaped by
  /// doubling, matching the convention `CsvRowParser` already understands.
  /// Null values render as an empty cell.
  static String _cell(String? value) {
    if (value == null || value.isEmpty) return '';
    final needsQuoting = value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuoting) return value;
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }

  /// Render a nullable numeric cell. Null and non-finite values (NaN, and
  /// an infinity a build before [_double] could store) become empty, so
  /// the importer reads them back as null instead of refusing the file.
  static String _num(double? value) {
    if (value == null || !value.isFinite) return '';
    // Drop trailing `.0` for whole numbers so the CSV is easier to read
    // in a spreadsheet — `1.0` becomes `1` — without losing precision
    // (parseDoubleOrNull happily accepts either form).
    if (value == value.truncateToDouble() && value.abs() < 1e16) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  /// [CsvRowParser.parseDoubleOrNull], but a value that parses to a
  /// non-finite number (`Infinity`, `NaN`) is an error rather than a
  /// number: Dart parses those words, yet no export writes them, and
  /// stored on the device one would make the next JSON export throw. The
  /// import rejects the whole archive for it, before writing anything.
  static double? _double(String? raw) {
    final value = CsvRowParser.parseDoubleOrNull(raw);
    if (value != null && !value.isFinite) {
      throw FormatException('Not a finite number', raw);
    }
    return value;
  }

  static String? _nullable(String? cell) {
    if (cell == null) return null;
    if (cell.isEmpty) return null;
    return cell;
  }

  static IntakeTypeDBO _parseIntakeType(String? raw) {
    final name = (raw ?? '').toLowerCase().trim();
    for (final t in IntakeTypeDBO.values) {
      if (t.name == name) return t;
    }
    return IntakeTypeDBO.snack;
  }

  static MealSourceDBO _parseMealSource(String? raw) {
    final name = (raw ?? '').toLowerCase().trim();
    for (final s in MealSourceDBO.values) {
      if (s.name == name) return s;
    }
    return MealSourceDBO.unknown;
  }

  static PhysicalActivityTypeDBO _parsePhysicalActivityType(String? raw) {
    final name = (raw ?? '').toLowerCase().trim();
    for (final t in PhysicalActivityTypeDBO.values) {
      if (t.name == name) return t;
    }
    return PhysicalActivityTypeDBO.sport;
  }
}
