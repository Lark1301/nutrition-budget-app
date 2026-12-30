import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:opennutritracker/core/l10n/ui_text.dart';

import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/id_generator.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';

/// Result of parsing a pasted JSON blob. [intakes] holds the entries that
/// will be written; [errors] holds a one-line reason for each entry that
/// could not be parsed. A blob that fails JSON.decode at the top level
/// returns a result with an empty [intakes] list and a single entry in
/// [errors] describing the malformed JSON.
///
/// The JSON shape mirrors the CSV importer — see the doc comment on
/// [JsonMealImporter] for the accepted field set.
class JsonImportResult {
  final List<IntakeEntity> intakes;
  final List<String> errors;

  const JsonImportResult({required this.intakes, required this.errors});

  bool get hasErrors => errors.isNotEmpty;
}

/// Lenient JSON-paste importer for the diary. Accepts either a single
/// object or a JSON array of objects; the shape is:
///
/// ```
/// {
///   "name": "Apple",
///   "kcal": 95,
///   "protein": 0.5,
///   "carbs": 25,
///   "fat": 0.3,
///   "mealType": "snack",   // optional, default "snack"
///   "amount": 100,         // optional, default 100
///   "unit": "g",           // optional, default "g"
///   "date": "2026-05-13",  // optional, default today
///   "serving_size": 100    // optional — when set, the saved custom meal
///                          // defaults to 1 serving on re-log
/// }
/// ```
///
/// `name`, `kcal`, `protein`, `carbs`, and `fat` are required; everything
/// else has a sensible default. `kcal` / `protein` / `carbs` / `fat` are
/// the totals for the logged portion — the importer back-projects them to
/// per-100[g|ml] so the resulting MealEntity is consistent with how the
/// rest of the app stores nutriments. So pasting `{ "amount": 50, "kcal":
/// 100, ... }` records a 50 g entry whose underlying meal is 200 kcal /
/// 100 g, and the diary totals end up correct.
///
/// The importer never silently drops a malformed entry — every failure
/// produces a one-line message in [JsonImportResult.errors] referencing
/// the entry's index so the user can fix and retry.
class JsonMealImporter {
  static const _kName = 'name';
  static const _kKcal = 'kcal';
  static const _kProtein = 'protein';
  static const _kCarbs = 'carbs';
  static const _kFat = 'fat';
  static const _kMealType = 'mealType';
  static const _kAmount = 'amount';
  static const _kUnit = 'unit';
  static const _kDate = 'date';
  static const _kServingSize = 'serving_size';

  static const _requiredKeys = <String>[
    _kName,
    _kKcal,
    _kProtein,
    _kCarbs,
    _kFat,
  ];

  /// Pretty-printed JSON the "Sample meals (json)" button hands to the user. Three
  /// entries that between them show every supported field, including the
  /// optional ones (mealType, amount, unit, date). The shape mirrors the
  /// CSV sample so a user familiar with one path can read the other.
  static String sampleJson() {
    return '''[
  {
    "name": "Banana",
    "kcal": 89,
    "protein": 1.1,
    "carbs": 22.8,
    "fat": 0.3,
    "mealType": "snack",
    "amount": 100,
    "unit": "g"
  },
  {
    "name": "Porridge with milk",
    "kcal": 145,
    "protein": 6.5,
    "carbs": 17.2,
    "fat": 5.6,
    "mealType": "breakfast",
    "amount": 250,
    "unit": "g",
    "date": "2026-05-13"
  },
  {
    "name": "Greek salad",
    "kcal": 220,
    "protein": 7.0,
    "carbs": 12.0,
    "fat": 16.0,
    "mealType": "lunch",
    "serving_size": 250
  }
]
''';
  }

  /// Parse [jsonContent]. [now] is injectable for tests so we don't have
  /// to freeze time globally; production callers should leave it null and
  /// the importer uses [DateTime.now].
  static JsonImportResult parse(
    String jsonContent, {
    DateTime? now,
    Locale locale = const Locale('en'),
  }) {
    // fix26.48 (row27): error lines are user-visible; localise
    // them (English default keeps existing callers/tests).
    String t(String zh, String hant, String es, String en) =>
        uiText(locale, zh: zh, hant: hant, es: es, en: en);
    final today = now ?? DateTime.now();

    final trimmed = jsonContent.trim();
    if (trimmed.isEmpty) {
      return JsonImportResult(
        intakes: const [],
        errors: [
          t('JSON 为空', 'JSON 為空', 'El JSON está vacío', 'JSON is empty'),
        ],
      );
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(trimmed);
    } on FormatException {
      return JsonImportResult(
        intakes: const [],
        errors: [
          t(
            '无法解析 JSON，请检查格式',
            '無法解析 JSON，請檢查格式',
            'No se pudo analizar el JSON; revisa el formato',
            'Could not parse: invalid JSON',
          ),
        ],
      );
    }

    final entries = <Map<String, dynamic>>[];
    if (decoded is Map) {
      entries.add(Map<String, dynamic>.from(decoded));
    } else if (decoded is List) {
      for (var i = 0; i < decoded.length; i++) {
        final item = decoded[i];
        if (item is Map) {
          entries.add(Map<String, dynamic>.from(item));
        } else {
          return JsonImportResult(
            intakes: const [],
            errors: [
              t(
                '无法解析：第 ${i + 1} 条不是对象',
                '無法解析：第 ${i + 1} 條不是物件',
                'No se pudo analizar: la entrada ${i + 1} no es un objeto',
                'Could not parse: entry #${i + 1} is not an object',
              ),
            ],
          );
        }
      }
    } else {
      return JsonImportResult(
        intakes: const [],
        errors: [
          t(
            '无法解析：顶层 JSON 必须是对象或对象数组',
            '無法解析：頂層 JSON 必須是物件或物件陣列',
            'No se pudo analizar: el JSON debe ser un objeto o una lista de objetos',
            'Could not parse: top-level JSON must be an object or an array of objects',
          ),
        ],
      );
    }

    final intakes = <IntakeEntity>[];
    final errors = <String>[];

    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final entryNum = i + 1;

      final missing = _requiredKeys.where((k) => entry[k] == null).toList();
      if (missing.isNotEmpty) {
        errors.add(
          t(
            '第 $entryNum 条：缺少必填字段：${missing.join(', ')}',
            '第 $entryNum 條：缺少必填欄位：${missing.join(', ')}',
            'Entrada $entryNum: faltan campos obligatorios: ${missing.join(', ')}',
            'Entry $entryNum: missing required field(s): ${missing.join(', ')}',
          ),
        );
        continue;
      }

      final name = entry[_kName]?.toString().trim() ?? '';
      if (name.isEmpty) {
        errors.add(
          t(
            '第 $entryNum 条：name 为空',
            '第 $entryNum 條：name 為空',
            'Entrada $entryNum: name está vacío',
            'Entry $entryNum: name is empty',
          ),
        );
        continue;
      }

      final kcalTotal = _asDouble(entry[_kKcal]);
      final proteinTotal = _asDouble(entry[_kProtein]);
      final carbsTotal = _asDouble(entry[_kCarbs]);
      final fatTotal = _asDouble(entry[_kFat]);
      if (kcalTotal == null ||
          proteinTotal == null ||
          carbsTotal == null ||
          fatTotal == null) {
        errors.add(
          t(
            '第 $entryNum 条：kcal / protein / carbs / fat 必须都是数字',
            '第 $entryNum 條：kcal / protein / carbs / fat 必須都是數字',
            'Entrada $entryNum: kcal / protein / carbs / fat deben ser números',
            'Entry $entryNum: kcal / protein / carbs / fat must all be numbers',
          ),
        );
        continue;
      }

      final mealTypeRaw = (entry[_kMealType]?.toString().trim() ?? '')
          .toLowerCase();
      final IntakeTypeEntity mealType;
      if (mealTypeRaw.isEmpty) {
        mealType = IntakeTypeEntity.snack;
      } else {
        final parsed = _parseMealType(mealTypeRaw);
        if (parsed == null) {
          errors.add(
            t(
              '第 $entryNum 条：mealType 必须是 breakfast、lunch、dinner、snack、supplement 之一（收到 "$mealTypeRaw"）',
              '第 $entryNum 條：mealType 必須是 breakfast、lunch、dinner、snack、supplement 之一（收到 "$mealTypeRaw"）',
              'Entrada $entryNum: mealType debe ser breakfast, lunch, dinner, snack o supplement (recibido "$mealTypeRaw")',
              'Entry $entryNum: mealType must be one of breakfast, lunch, dinner, snack, supplement '
                  '(got "$mealTypeRaw")',
            ),
          );
          continue;
        }
        mealType = parsed;
      }

      final amount = entry[_kAmount] == null
          ? 100.0
          : _asDouble(entry[_kAmount]);
      if (amount == null || amount <= 0) {
        errors.add(
          t(
            '第 $entryNum 条：amount 必须是正数',
            '第 $entryNum 條：amount 必須是正數',
            'Entrada $entryNum: amount debe ser un número positivo',
            'Entry $entryNum: amount must be a positive number',
          ),
        );
        continue;
      }

      final unit = (entry[_kUnit]?.toString().trim().isNotEmpty == true)
          ? entry[_kUnit].toString().trim()
          : 'g';

      // Optional serving_size: independent of `amount`. `amount` is what
      // was logged this time; `serving_size` describes what a serving
      // *generally* is, and once the meal is saved as a custom food the
      // meal-detail screen uses it to default re-logged quantities to
      // 1 serving instead of 100 g.
      double? servingQuantity;
      if (entry.containsKey(_kServingSize) && entry[_kServingSize] != null) {
        final parsed = _asDouble(entry[_kServingSize]);
        if (parsed == null || parsed <= 0) {
          errors.add(
            t(
              '第 $entryNum 条：serving_size 必须是正数',
              '第 $entryNum 條：serving_size 必須是正數',
              'Entrada $entryNum: serving_size debe ser un número positivo',
              'Entry $entryNum: serving_size must be a positive number',
            ),
          );
          continue;
        }
        servingQuantity = parsed;
      }

      DateTime date;
      final dateRaw = entry[_kDate]?.toString().trim();
      if (dateRaw == null || dateRaw.isEmpty) {
        date = DateTime(today.year, today.month, today.day);
      } else {
        final parsedDate = DateTime.tryParse(dateRaw);
        if (parsedDate == null) {
          errors.add(
            t(
              '第 $entryNum 条：date 必须是 ISO-8601（如 "2026-05-13"）；收到 "$dateRaw"',
              '第 $entryNum 條：date 必須是 ISO-8601（如 "2026-05-13"）；收到 "$dateRaw"',
              'Entrada $entryNum: date debe ser ISO-8601 (por ejemplo "2026-05-13"); recibido "$dateRaw"',
              'Entry $entryNum: date must be ISO-8601 (for example "2026-05-13"); '
                  'got "$dateRaw"',
            ),
          );
          continue;
        }
        date = parsedDate;
      }

      // Back-project the totals to per-100[unit] values so the stored
      // MealEntity is consistent with the rest of the app's nutriments.
      // Both the energyPerUnit / *PerUnit getters and the diary's daily
      // sums multiply per-unit values by the logged amount, so this
      // keeps the displayed kcal/macros faithful to what was pasted.
      final factor = 100.0 / amount;
      // fix25: extra nutrients (caffeineMg, copperMg, cadmium:"<1",
      // ...) were silently dropped here — only kcal/macros were
      // read, so imported caffeine/copper never counted (fix24
      // dual-site retest). Values are portion totals like the
      // macros, back-projected with the same factor; LOD markers
      // scale with the interval width. Ids with a dedicated
      // entity slot go to that slot instead of extra (no double
      // count in the adapter).
      final extraRaw = extraNutrientsFromJsonEntry(entry);
      double? dedicated(String id) {
        final v = extraRaw.remove(id);
        return v == null ? null : v * factor;
      }

      final sugars = _asDouble(entry['sugars']) ?? _asDouble(entry['sugar']);
      final saturatedFat =
          _asDouble(entry['saturatedFat']) ?? _asDouble(entry['saturated_fat']);
      final fiber = _asDouble(entry['fiber']) ?? _asDouble(entry['fibre']);
      final salt = _asDouble(entry['salt']);
      // Macros already landed in dedicated slots above; a second
      // copy riding extra would overwrite adapter amounts.
      for (final legacy in const [
        'energy',
        'protein',
        'fat',
        'carbohydrates',
        'sugars',
        'fibre',
        'salt',
        'saturatedFat',
      ]) {
        extraRaw.remove(legacy);
      }
      // fix26.27: an imported declared vitamin D total already
      // contains its D2/D3 split; canonical storage keeps only
      // the unspecified remainder (judgement = remainder+D2+D3).
      var vitaminDTotal = dedicated('vitaminD');
      final dSplit =
          ((extraRaw['vitaminD2'] ?? 0) + (extraRaw['vitaminD3'] ?? 0)) *
          factor;
      if (vitaminDTotal != null && dSplit > 0) {
        final remainder = vitaminDTotal - dSplit;
        vitaminDTotal = remainder > 0 ? remainder : null;
      }
      // fix26.28: imported DFE total already contains
      // 1.7 x (synthetic + fortified/supplement 5-MTHF); storage
      // keeps the food part only, else adapter double-counts.
      final folateTotal = extraRaw['folateDFE'];
      final folateParts =
          (extraRaw['folicAcidSynthetic'] ?? 0) +
          (extraRaw['folate5MthfFortified'] ?? 0) +
          (extraRaw['folate5MthfSupplement'] ?? 0);
      if (folateTotal != null && folateParts > 0) {
        final food = folateTotal - 1.7 * folateParts;
        extraRaw['folateDFE'] = food > 0 ? food : 0;
      }
      final nutriments = MealNutrimentsEntity(
        energyKcal100: kcalTotal * factor,
        carbohydrates100: carbsTotal * factor,
        fat100: fatTotal * factor,
        proteins100: proteinTotal * factor,
        sugars100: sugars == null ? null : sugars * factor,
        saturatedFat100: saturatedFat == null ? null : saturatedFat * factor,
        fiber100: fiber == null ? null : fiber * factor,
        salt100: salt == null ? null : salt * factor,
        sodium100: dedicated('sodium'),
        potassium100: dedicated('potassium'),
        magnesium100: dedicated('magnesium'),
        calcium100: dedicated('calcium'),
        iron100: dedicated('iron'),
        zinc100: dedicated('zinc'),
        phosphorus100: dedicated('phosphorus'),
        vitaminC100: dedicated('vitaminC'),
        vitaminD100: vitaminDTotal,
        vitaminB6100: dedicated('vitaminB6'),
        vitaminB12100: dedicated('vitaminB12'),
        niacin100: dedicated('niacinNE'),
        chloride100: dedicated('chloride'),
        dryResidue100: dedicated('dryResidue'),
        bicarbonate100: dedicated('bicarbonate'),
        monounsaturatedFat100: dedicated('monounsaturatedFat'),
        polyunsaturatedFat100: dedicated('polyunsaturatedFat'),
        transFat100: dedicated('transFat'),
        cholesterol100: dedicated('cholesterol'),
        extraNutrients100: extraRaw.isEmpty
            ? null
            : {
                for (final e in extraRaw.entries)
                  e.key: e.key.startsWith('lodOpen:')
                      ? e.value
                      : e.value * factor,
              },
      );

      final meal = MealEntity(
        code: null,
        name: name,
        url: null,
        mealQuantity: amount.toString(),
        mealUnit: unit,
        servingQuantity: servingQuantity,
        servingUnit: unit,
        servingSize: servingQuantity != null
            ? '${_formatNumber(servingQuantity)} $unit'
            : '$amount $unit',
        nutriments: nutriments,
        source: MealSourceEntity.custom,
      );

      intakes.add(
        IntakeEntity(
          id: IdGenerator.getUniqueID(),
          unit: unit,
          amount: amount,
          type: mealType,
          meal: meal,
          dateTime: date,
        ),
      );
    }

    return JsonImportResult(intakes: intakes, errors: errors);
  }

  static double? _asDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return null;
      return double.tryParse(trimmed.replaceAll(',', '.'));
    }
    return null;
  }

  static String _formatNumber(double n) {
    if (n == n.truncateToDouble()) return n.toInt().toString();
    return n.toString();
  }

  static IntakeTypeEntity? _parseMealType(String raw) {
    switch (raw) {
      case 'breakfast':
        return IntakeTypeEntity.breakfast;
      case 'lunch':
        return IntakeTypeEntity.lunch;
      case 'dinner':
        return IntakeTypeEntity.dinner;
      case 'snack':
        return IntakeTypeEntity.snack;
      case 'supplement':
        return IntakeTypeEntity.supplement;
      default:
        return null;
    }
  }
}
