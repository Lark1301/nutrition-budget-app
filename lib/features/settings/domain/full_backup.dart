import 'dart:convert';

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

  const FullBackupData({
    required this.datasets,
    this.goalSettings,
    this.preferences,
    this.exportedAt,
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
}) {
  return const JsonEncoder.withIndent('  ').convert({
    'format': fullBackupFormat,
    'version': fullBackupVersion,
    'exportedAt': (exportedAt ?? DateTime.now()).toIso8601String(),
    'data': {
      for (final key in fullBackupDatasets.keys) key: datasets[key] ?? const [],
      if (goalSettings != null) 'goalSettings': goalSettings,
      if (preferences != null) 'preferences': preferences,
    },
  });
}

/// Parse a backup document. Throws [FormatException] with a
/// user-readable message when the text is not a recognisable backup;
/// never returns a half-parsed result.
FullBackupData decodeFullBackup(String text) {
  final trimmed = text.trim();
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
    if (version is num && version > fullBackupVersion) {
      throw FormatException('备份版本 $version 比当前 app 新，请先更新 app');
    }
    final data = map['data'];
    if (data is! Map) {
      throw const FormatException('备份缺少 data 内容');
    }
    final dataMap = data.cast<String, dynamic>();
    return FullBackupData(
      datasets: {
        for (final key in fullBackupDatasets.keys)
          if (dataMap[key] != null) key: _rowList(dataMap[key], key),
      },
      goalSettings: _mapOrNull(dataMap['goalSettings']),
      preferences: _mapOrNull(dataMap['preferences']),
      exportedAt: map['exportedAt']?.toString(),
    );
  }

  // Old zip bundle flattened to {fileName: contents}.
  const legacyFiles = <String, String>{
    'user_intake.json': 'intakes',
    'user_activity.json': 'activities',
    'user_tracked_day.json': 'trackedDays',
    'user_recipe.json': 'recipes',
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
    final rows = raw is String ? jsonDecode(raw) : raw;
    datasets[entry.value] = _rowList(rows, entry.key);
  }
  if (datasets.isNotEmpty || map.containsKey('goal_settings.json')) {
    final goalRaw = map['goal_settings.json'];
    return FullBackupData(
      datasets: datasets,
      goalSettings: _mapOrNull(
        goalRaw is String ? jsonDecode(goalRaw) : goalRaw,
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

Map<String, dynamic>? _mapOrNull(Object? raw) =>
    raw is Map ? raw.cast<String, dynamic>() : null;
