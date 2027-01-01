import 'dart:convert';

import 'package:opennutritracker/core/data/dbo/tracked_day_dbo.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/tracked_day_entity.dart';
import 'package:opennutritracker/features/settings/domain/backup_profile_identity.dart';

/// Full local-data backup as one JSON document: diary records,
/// custom foods, activities, recipes, favourites, weight/water logs,
/// activity templates and settings. This is the web-friendly
/// counterpart of the upstream zip export (which omits the custom
/// food library): the JSON can be downloaded, shared or copied, and
/// pasted back on another device/browser.
///
/// Import accepts, in order:
///  1. this format (`format: nutrition-budget-full-backup`),
///  2. a map of the old zip bundle's file names to their JSON
///     contents (`user_intake.json`, `user_activity.json`, …),
///  3. a bare JSON list, treated as custom foods (the old paste-import
///     shape).
/// Anything else is rejected before a single row is written.
const fullBackupFormat = 'nutrition-budget-full-backup';
const fullBackupVersion = 1;

/// Dataset keys in display/summary order, with Chinese labels.
const fullBackupDatasets = <String, String>{
  'intakes': '饮食记录',
  'customMeals': '自定义食物',
  'activities': '活动记录',
  'trackedDays': '每日汇总',
  'recipes': '食谱',
  'favourites': '收藏',
  'weightLog': '体重记录',
  'waterIntake': '饮水记录',
  'customActivityTemplates': '自定义活动模板',
};

class FullBackupData {
  /// Dataset key -> list of row JSON maps.
  final Map<String, List<Map<String, dynamic>>> datasets;

  /// Goal settings JSON (GoalSettingsBackup shape), when present.
  final Map<String, dynamic>? goalSettings;

  /// Preference subset (units, kJ, visibility…), when present.
  final Map<String, dynamic>? preferences;

  final String? exportedAt;

  /// Minutes after midnight the tracked-day rows are keyed by, when
  /// the backup records it (fix26.33, row17). Null = legacy backup
  /// with no boundary record.
  final int? trackedDayBoundaryOffsetMinutes;

  /// Profile this backup was exported from (fix26.70, A15).
  /// Null = legacy backup with no identity stamp; import warns
  /// that the source profile cannot be verified.
  final BackupProfileIdentity? profile;

  const FullBackupData({
    required this.datasets,
    this.goalSettings,
    this.preferences,
    this.exportedAt,
    this.trackedDayBoundaryOffsetMinutes,
    this.profile,
  });

  int countOf(String key) => datasets[key]?.length ?? 0;

  int get totalRows =>
      datasets.values.fold(0, (sum, rows) => sum + rows.length);

  /// Human-readable counts for the import confirmation dialog.
  List<String> get summaryLines => [
    for (final entry in fullBackupDatasets.entries)
      if (countOf(entry.key) > 0) '${entry.value} ${countOf(entry.key)} 条',
    if (goalSettings != null) '目标设置',
    if (preferences != null) '偏好设置',
  ];
}

/// Serialise a backup. [datasets] values are row JSON maps as produced
/// by each DBO's `toJson()`.
String encodeFullBackup({
  required Map<String, List<Map<String, dynamic>>> datasets,
  Map<String, dynamic>? goalSettings,
  Map<String, dynamic>? preferences,
  DateTime? exportedAt,
  int? trackedDayBoundaryOffsetMinutes,
  BackupProfileIdentity? profile,
}) {
  return const JsonEncoder.withIndent('  ').convert({
    'format': fullBackupFormat,
    'version': fullBackupVersion,
    'exportedAt': (exportedAt ?? DateTime.now()).toIso8601String(),
    // Top-level, outside `data`: older builds reject unknown
    // data sections but ignore unknown top-level keys, so a
    // stamped backup still restores on them.
    if (profile != null) 'profile': profile.toJson(),
    'data': {
      for (final key in fullBackupDatasets.keys) key: datasets[key] ?? const [],
      if (goalSettings != null) 'goalSettings': goalSettings,
      if (preferences != null) 'preferences': preferences,
      if (trackedDayBoundaryOffsetMinutes != null)
        'trackedDayBoundaryOffsetMinutes': trackedDayBoundaryOffsetMinutes,
    },
  });
}

/// Parse a backup document. Throws [FormatException] with a
/// user-readable message when the text is not a recognisable backup;
/// never returns a half-parsed result.
FullBackupData decodeFullBackup(String text) {
  final trimmed = text.replaceFirst('\uFEFF', '').trim();
  if (trimmed.isEmpty) {
    throw const FormatException('备份内容为空');
  }
  Object? decoded;
  try {
    decoded = jsonDecode(trimmed);
  } catch (_) {
    throw const FormatException('不是有效的 JSON，请粘贴完整的备份文件内容');
  }

  // Old paste-import shape: a bare list of custom foods.
  if (decoded is List) {
    return FullBackupData(
      datasets: {'customMeals': _rowList(decoded, '自定义食物')},
    );
  }
  if (decoded is! Map) {
    throw const FormatException('无法识别的备份格式');
  }
  final map = decoded.cast<String, dynamic>();

  if (map['format'] == fullBackupFormat) {
    final version = map['version'];
    if (version is! int || version < 1) {
      throw const FormatException('备份版本无法识别，文件可能已损坏');
    }
    if (version > fullBackupVersion) {
      throw FormatException('备份版本 $version 比当前 app 新，请先更新 app');
    }
    final data = map['data'];
    if (data is! Map) {
      throw const FormatException('备份缺少 data 内容');
    }
    final dataMap = data.cast<String, dynamic>();
    const known = {
      ...fullBackupDatasets,
      'goalSettings': '',
      'preferences': '',
      'trackedDayBoundaryOffsetMinutes': '',
    };
    for (final key in dataMap.keys) {
      if (!known.containsKey(key)) {
        throw FormatException('备份含无法识别的数据段「$key」，已拒绝导入以免静默丢数据');
      }
    }
    final boundary = dataMap['trackedDayBoundaryOffsetMinutes'];
    if (boundary != null &&
        (boundary is! int || boundary < 0 || boundary >= 1440)) {
      throw const FormatException('备份的日期边界无效，文件可能已损坏');
    }
    return FullBackupData(
      datasets: {
        for (final key in fullBackupDatasets.keys)
          if (dataMap[key] != null) key: _rowList(dataMap[key], key),
      },
      goalSettings: _strictMap(dataMap['goalSettings'], '目标设置'),
      preferences: _validatePreferences(
        _strictMap(dataMap['preferences'], '偏好设置'),
      ),
      exportedAt: map['exportedAt']?.toString(),
      trackedDayBoundaryOffsetMinutes: boundary as int?,
      profile: BackupProfileIdentity.fromJson(map['profile']),
    );
  }

  // Old zip bundle flattened to {fileName: contents}.
  const legacyFiles = <String, String>{
    'user_intake.json': 'intakes',
    'user_activity.json': 'activities',
    'user_tracked_day.json': 'trackedDays',
    'user_recipe.json': 'recipes',
    'user_recipes.json': 'recipes',
    'recipes.json': 'recipes',
    'user_favourites.json': 'favourites',
    'user_weight_log.json': 'weightLog',
    'weight_log.json': 'weightLog',
    'custom_activity_templates.json': 'customActivityTemplates',
    'custom_meals.json': 'customMeals',
  };
  final datasets = <String, List<Map<String, dynamic>>>{};
  for (final entry in legacyFiles.entries) {
    final raw = map[entry.key];
    if (raw == null) continue;
    final rows = raw is String ? _decodeLegacy(raw, entry.key) : raw;
    datasets[entry.value] = _rowList(rows, entry.key);
  }
  final boundaryRaw = map['tracked_day_boundary.json'];
  final profileRaw = map[backupProfileJsonFileName];
  if (datasets.isNotEmpty ||
      map.containsKey('goal_settings.json') ||
      boundaryRaw != null) {
    final goalRaw = map['goal_settings.json'];
    int? boundary;
    if (boundaryRaw != null) {
      final parsed = boundaryRaw is String
          ? _decodeLegacy(boundaryRaw, 'tracked_day_boundary.json')
          : boundaryRaw;
      if (parsed is! Map) {
        throw const FormatException('备份的日期边界无效，文件可能已损坏');
      }
      final bmap = parsed.cast<String, dynamic>();
      final bver = bmap['version'];
      if (bver is int && bver > 1) {
        boundary = null; // newer record: unknown, like zip import
      } else {
        final v = bmap['dayStartOffsetMinutes'];
        if (v is! int || v < 0 || v >= 1440) {
          throw const FormatException('备份的日期边界无效，文件可能已损坏');
        }
        boundary = v;
      }
    }
    return FullBackupData(
      datasets: datasets,
      goalSettings: _strictMap(
        goalRaw is String
            ? _decodeLegacy(goalRaw, 'goal_settings.json')
            : goalRaw,
        '目标设置',
      ),
      trackedDayBoundaryOffsetMinutes: boundary,
      profile: BackupProfileIdentity.fromJson(
        profileRaw is String
            ? _decodeLegacy(profileRaw, backupProfileJsonFileName)
            : profileRaw,
      ),
    );
  }

  throw const FormatException('无法识别的备份格式：请使用本 app 导出的 JSON 备份（或旧版导出文件内容）');
}

List<Map<String, dynamic>> _rowList(Object? raw, String label) {
  if (raw is! List) {
    throw FormatException('备份中「$label」不是列表，文件可能已损坏');
  }
  return [
    for (final row in raw)
      if (row is Map)
        row.cast<String, dynamic>()
      else
        throw FormatException('备份中「$label」有无法识别的行，文件可能已损坏'),
  ];
}

Map<String, dynamic>? _strictMap(Object? raw, String label) {
  if (raw == null) return null;
  if (raw is Map) return raw.cast<String, dynamic>();
  throw FormatException('备份中「$label」格式无效，文件可能已损坏');
}

Object? _decodeLegacy(String raw, String label) {
  try {
    return jsonDecode(raw.replaceFirst('\uFEFF', ''));
  } catch (_) {
    throw FormatException('备份中「$label」不是有效的 JSON，文件可能已损坏');
  }
}

/// Known preference keys are type/range checked at decode time so a
/// malformed backup is rejected before confirmation, never half
/// applied. Unknown keys are ignored for forward compatibility.
Map<String, dynamic>? _validatePreferences(Map<String, dynamic>? prefs) {
  if (prefs == null) return null;
  const boolKeys = {
    'usesImperialUnits',
    'usesImperialFoodUnits',
    'usesImperialHeightUnits',
    'usesKilojoules',
    'showActivityTracking',
    'showMealMacros',
    'showMicronutrients',
  };
  for (final key in boolKeys) {
    final v = prefs[key];
    if (v != null && v is! bool) {
      throw FormatException('备份偏好「$key」无效，文件可能已损坏');
    }
  }
  for (final key in const ['selectedLocale', 'customMealFormMode']) {
    final v = prefs[key];
    if (v != null && v is! String) {
      throw FormatException('备份偏好「$key」无效，文件可能已损坏');
    }
  }
  final bw = prefs['bodyWeightUnitIndex'];
  if (bw != null && (bw is! int || bw < 0 || bw > 2)) {
    throw const FormatException('备份偏好「bodyWeightUnitIndex」无效，文件可能已损坏');
  }
  return prefs;
}

/// Recompute daily summaries for intake days that have no
/// tracked-day row (fix14, stage-12 A25): a minimal backup with
/// intakes but no trackedDays used to import into a diary whose
/// header read "Nothing added" / 0 while meals and sodium were
/// present, and adding 100 kcal showed 100 instead of the day
/// total. Totals are summed from [allIntakes] (backup rows merged
/// with what is already stored, deduped by id by the caller);
/// goals come from the existing row for that day when there is
/// one, else [fallbackCalorieGoal] (the current plan), else the
/// nearest existing goal. Days that already have a row in
/// [existingDays] are returned with recomputed tracked totals
/// only when [recomputeExisting] — import passes false for days
/// the backup itself supplied, true is never needed there.
List<TrackedDayDBO> recomputeMissingTrackedDays({
  required List<IntakeEntity> allIntakes,
  required List<TrackedDayEntity> existingDays,
  required Set<DateTime> daysToRecompute,
  double? fallbackCalorieGoal,
}) {
  DateTime dayOf(DateTime t) => DateTime(t.year, t.month, t.day);
  final existingByDay = {for (final d in existingDays) dayOf(d.day): d};
  final out = <TrackedDayDBO>[];
  for (final day in daysToRecompute.map(dayOf).toSet()) {
    final dayIntakes = allIntakes.where((i) => dayOf(i.dateTime) == day);
    if (dayIntakes.isEmpty) continue;
    double sum(double Function(IntakeEntity) pick) =>
        dayIntakes.fold(0.0, (a, i) => a + pick(i));
    final existing = existingByDay[day];
    final goal =
        existing?.calorieGoal ??
        fallbackCalorieGoal ??
        (existingDays.isEmpty ? 2000.0 : existingDays.last.calorieGoal);
    out.add(
      TrackedDayDBO(
        day: day,
        calorieGoal: goal,
        caloriesTracked: sum((i) => i.totalKcal),
        carbsGoal: existing?.carbsGoal,
        carbsTracked: sum((i) => i.totalCarbsGram),
        fatGoal: existing?.fatGoal,
        fatTracked: sum((i) => i.totalFatsGram),
        proteinGoal: existing?.proteinGoal,
        proteinTracked: sum((i) => i.totalProteinsGram),
        fibreGoal: existing?.fibreGoal,
        satFatGoal: existing?.satFatGoal,
        sugarsGoal: existing?.sugarsGoal,
        sodiumGoal: existing?.sodiumGoal,
        calciumGoal: existing?.calciumGoal,
        ironGoal: existing?.ironGoal,
        potassiumGoal: existing?.potassiumGoal,
        vitaminDGoal: existing?.vitaminDGoal,
        vitaminB12Goal: existing?.vitaminB12Goal,
        magnesiumGoal: existing?.magnesiumGoal,
        // fix26.56 (row30): recomputing totals must not drop the
        // day's measured split snapshot.
        carbsGoalPct: existing?.carbsGoalPct,
        fatGoalPct: existing?.fatGoalPct,
        proteinGoalPct: existing?.proteinGoalPct,
      ),
    );
  }
  out.sort((a, b) => a.day.compareTo(b.day));
  return out;
}
