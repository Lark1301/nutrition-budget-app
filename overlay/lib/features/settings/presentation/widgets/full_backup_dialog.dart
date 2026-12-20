import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:opennutritracker/core/data/data_source/custom_activity_template_dbo.dart';
import 'package:opennutritracker/core/data/data_source/custom_meal_data_source.dart';
import 'package:opennutritracker/core/data/data_source/user_activity_dbo.dart';
import 'package:opennutritracker/core/data/dbo/favourite_meal_dbo.dart';
import 'package:opennutritracker/core/data/dbo/intake_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_dbo.dart';
import 'package:opennutritracker/core/data/dbo/recipe_dbo.dart';
import 'package:opennutritracker/core/data/dbo/tracked_day_dbo.dart';
import 'package:opennutritracker/core/data/dbo/water_intake_dbo.dart';
import 'package:opennutritracker/core/data/dbo/weight_log_dbo.dart';
import 'package:opennutritracker/core/data/repository/config_repository.dart';
import 'package:opennutritracker/core/data/repository/custom_activity_template_repository.dart';
import 'package:opennutritracker/core/data/repository/favourite_meal_repository.dart';
import 'package:opennutritracker/core/data/repository/intake_repository.dart';
import 'package:opennutritracker/core/data/repository/recipe_repository.dart';
import 'package:opennutritracker/core/data/repository/tracked_day_repository.dart';
import 'package:opennutritracker/core/data/repository/user_activity_repository.dart';
import 'package:opennutritracker/core/data/repository/water_intake_repository.dart';
import 'package:opennutritracker/core/data/repository/weight_log_repository.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/reload_diary_and_trends.dart';
import 'package:opennutritracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:opennutritracker/features/settings/domain/full_backup.dart';
import 'package:opennutritracker/features/settings/domain/goal_settings_backup.dart';
import 'package:share_plus/share_plus.dart';

/// Export/import of ALL local data as one JSON file (records, custom
/// foods, settings). Web-first: export downloads or copies the JSON,
/// import accepts a picked file or pasted text, always shows what
/// will be restored and asks before writing. Merging is by id (the
/// repositories' upserts), so importing the same backup twice does
/// not duplicate rows, and existing data is never deleted.
class FullBackupDialog extends StatefulWidget {
  const FullBackupDialog({super.key});

  static Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
    builder: (_) => const FullBackupDialog(),
  );

  @override
  State<FullBackupDialog> createState() => _FullBackupDialogState();
}

class _FullBackupDialogState extends State<FullBackupDialog> {
  final _pasteController = TextEditingController();
  String? _exportJson;
  String? _status;
  bool _busy = false;

  @override
  void dispose() {
    _pasteController.dispose();
    super.dispose();
  }

  Future<String> _gatherExportJson() async {
    final config = await locator<ConfigRepository>().getConfigDBO();
    final datasets = <String, List<Map<String, dynamic>>>{
      'intakes': [
        for (final row in await locator<IntakeRepository>().getAllIntakesDBO())
          row.toJson(),
      ],
      'customMeals': [
        for (final row in locator<CustomMealDataSource>().getAllCustomMeals())
          row.toJson(),
      ],
      'activities': [
        for (final row
            in await locator<UserActivityRepository>().getAllUserActivityDBO())
          row.toJson(),
      ],
      'trackedDays': [
        for (final row
            in await locator<TrackedDayRepository>().getAllTrackedDaysDBO())
          row.toJson(),
      ],
      'recipes': [
        for (final row in locator<RecipeRepository>().getAllRecipesDBO())
          row.toJson(),
      ],
      'favourites': [
        for (final row
            in await locator<FavouriteMealRepository>().getAllFavouritesDBO())
          row.toJson(),
      ],
      'weightLog': [
        for (final row
            in await locator<WeightLogRepository>().getAllEntriesDBO())
          row.toJson(),
      ],
      'waterIntake': [
        for (final row
            in await locator<WaterIntakeRepository>().getAllEntriesDBO())
          row.toJson(),
      ],
      'customActivityTemplates': [
        for (final row
            in await locator<CustomActivityTemplateRepository>()
                .allTemplateDBOs())
          row.toJson(),
      ],
    };
    return encodeFullBackup(
      datasets: datasets,
      goalSettings: GoalSettingsBackup.fromConfigDBO(config).toJson(),
      preferences: {
        'usesImperialUnits': config.usesImperialUnits,
        'usesImperialFoodUnits': config.usesImperialFoodUnits,
        'usesImperialHeightUnits': config.usesImperialHeightUnits,
        'usesKilojoules': config.usesKilojoules,
        'showActivityTracking': config.showActivityTracking,
        'showMealMacros': config.showMealMacros,
        'showMicronutrients': config.showMicronutrients,
        'selectedLocale': config.selectedLocale,
        'customMealFormMode': config.customMealFormMode,
      },
    );
  }

  Future<String> _ensureExport() async =>
      _exportJson ??= await _gatherExportJson();

  String get _fileName {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return 'nutrition-backup-${now.year}${two(now.month)}${two(now.day)}'
        '-${two(now.hour)}${two(now.minute)}.json';
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _status = '失败：$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _download() => _run(() async {
    final json = await _ensureExport();
    // On web FilePicker.saveFile triggers a browser download; on
    // native it opens the save dialog. Either way the user keeps
    // the file where they choose.
    final result = await FilePicker.saveFile(
      fileName: _fileName,
      type: FileType.custom,
      allowedExtensions: ['json'],
      bytes: Uint8List.fromList(utf8.encode(json)),
    );
    if (mounted) {
      setState(() => _status = result == null ? '已取消导出' : '备份文件已保存：$_fileName');
    }
  });

  Future<void> _share() => _run(() async {
    final json = await _ensureExport();
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            Uint8List.fromList(utf8.encode(json)),
            name: _fileName,
            mimeType: 'application/json',
          ),
        ],
        subject: '营养预算数据备份',
      ),
    );
  });

  Future<void> _copy() => _run(() async {
    final json = await _ensureExport();
    await Clipboard.setData(ClipboardData(text: json));
    if (mounted) {
      setState(() => _status = '备份 JSON 已复制，可粘贴保存到备忘录/文件');
    }
  });

  Future<void> _pickImportFile() => _run(() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['json', 'txt'],
    );
    if (picked == null) return;
    // readAsBytes works on web (blob) and native (path) alike.
    final bytes = await picked.readAsBytes();
    _pasteController.text = utf8.decode(bytes);
    if (mounted) setState(() => _status = '已读取文件，请核对后点「导入恢复」');
  });

  Future<void> _import() async {
    final FullBackupData backup;
    try {
      backup = decodeFullBackup(_pasteController.text);
    } on FormatException catch (e) {
      setState(() => _status = e.message);
      return;
    }
    if (backup.totalRows == 0 &&
        backup.goalSettings == null &&
        backup.preferences == null) {
      setState(() => _status = '备份里没有可恢复的数据');
      return;
    }
    // Confirm before writing anything.
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认导入恢复？'),
        content: Text(
          '将合并恢复以下数据（按 id 合并，不删除现有数据，'
          '重复导入不会产生重复记录）：\n\n'
          '${backup.summaryLines.join('\n')}'
          '${backup.exportedAt == null ? '' : '\n\n备份时间：${backup.exportedAt}'}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('确认导入'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(() async {
      await _applyBackup(backup);
      reloadDiaryAndTrends();
      locator<HomeBloc>().add(const LoadItemsEvent());
      if (mounted) {
        setState(
          () => _status =
              '导入完成：${backup.summaryLines.join('、')}。'
              '如界面未刷新，切换页面或重开 app。',
        );
      }
    });
  }

  /// Decode every row first (a malformed row aborts before any
  /// write), then upsert dataset by dataset.
  Future<void> _applyBackup(FullBackupData backup) async {
    List<T> rows<T>(String key, T Function(Map<String, dynamic>) fromJson) => [
      for (final row in backup.datasets[key] ?? const []) fromJson(row),
    ];

    final intakes = rows('intakes', IntakeDBO.fromJson);
    final customMeals = rows('customMeals', MealDBO.fromJson);
    final activities = rows('activities', UserActivityDBO.fromJson);
    final trackedDays = rows('trackedDays', TrackedDayDBO.fromJson);
    final recipes = rows('recipes', RecipeDBO.fromJson);
    final favourites = rows('favourites', FavouriteMealDBO.fromJson);
    final weightLog = rows('weightLog', WeightLogDBO.fromJson);
    final water = rows('waterIntake', WaterIntakeDBO.fromJson);
    final templates = rows(
      'customActivityTemplates',
      CustomActivityTemplateDBO.fromJson,
    );
    final goalSettings = backup.goalSettings == null
        ? null
        : GoalSettingsBackup.fromJson(backup.goalSettings);

    if (intakes.isNotEmpty) {
      await locator<IntakeRepository>().upsertAllIntakeDBOs(intakes);
    }
    final customMealSource = locator<CustomMealDataSource>();
    for (final meal in customMeals) {
      await customMealSource.saveCustomMeal(meal);
    }
    if (activities.isNotEmpty) {
      await locator<UserActivityRepository>().upsertAllUserActivityDBOs(
        activities,
      );
    }
    if (trackedDays.isNotEmpty) {
      await locator<TrackedDayRepository>().addAllTrackedDays(trackedDays);
    }
    if (recipes.isNotEmpty) {
      await locator<RecipeRepository>().addAllRecipeDBOs(recipes);
    }
    if (favourites.isNotEmpty) {
      await locator<FavouriteMealRepository>().addAllFavouriteDBOs(favourites);
    }
    if (weightLog.isNotEmpty) {
      await locator<WeightLogRepository>().addAllEntries(weightLog);
    }
    if (water.isNotEmpty) {
      await locator<WaterIntakeRepository>().addAllEntries(water);
    }
    if (templates.isNotEmpty) {
      await locator<CustomActivityTemplateRepository>().upsertAllTemplateDBOs(
        templates,
      );
    }
    final config = locator<ConfigRepository>();
    if (goalSettings != null) {
      await config.setConfigGoalSettings(
        kcalAdjustment: goalSettings.kcalAdjustment,
        carbGoalPct: goalSettings.carbGoalPct,
        proteinGoalPct: goalSettings.proteinGoalPct,
        fatGoalPct: goalSettings.fatGoalPct,
        mealKcalSharesPct: goalSettings.mealKcalSharesPct,
        dailyWaterGoalMl: goalSettings.dailyWaterGoalMl,
      );
    }
    final prefs = backup.preferences;
    if (prefs != null) {
      Future<void> applyBool(
        String key,
        Future<void> Function(bool) setter,
      ) async {
        final value = prefs[key];
        if (value is bool) await setter(value);
      }

      await applyBool(
        'usesImperialFoodUnits',
        config.setConfigUsesImperialFoodUnits,
      );
      await applyBool('usesKilojoules', config.setConfigUsesKilojoules);
      await applyBool(
        'showActivityTracking',
        config.setConfigShowActivityTracking,
      );
      await applyBool('showMealMacros', config.setConfigShowMealMacros);
      await applyBool('showMicronutrients', config.setConfigShowMicronutrients);
      final locale = prefs['selectedLocale'];
      if (locale is String) await config.setSelectedLocale(locale);
      final formMode = prefs['customMealFormMode'];
      if (formMode is String) await config.setCustomMealFormMode(formMode);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('导出 / 导入全部数据（JSON 备份）'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '导出包含饮食记录、自定义食物、活动、食谱、收藏、体重/饮水记录和设置，'
                '只生成一个 JSON 文件。换手机或清缓存前先导出保存；'
                '导入时按 id 合并，不删除现有数据。API 密钥不在备份内。',
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Semantics(
                    identifier: 'full-backup-download',
                    child: FilledButton.icon(
                      onPressed: _busy ? null : _download,
                      icon: const Icon(Icons.download_rounded),
                      label: const Text('导出下载 JSON'),
                    ),
                  ),
                  Semantics(
                    identifier: 'full-backup-share',
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : _share,
                      icon: const Icon(Icons.share_rounded),
                      label: const Text('分享保存'),
                    ),
                  ),
                  Semantics(
                    identifier: 'full-backup-copy',
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : _copy,
                      icon: const Icon(Icons.copy_rounded),
                      label: const Text('复制 JSON'),
                    ),
                  ),
                ],
              ),
              const Divider(height: 32),
              const Text('导入恢复：选择备份文件，或把备份 JSON 粘贴到下面。'),
              const SizedBox(height: 8),
              Semantics(
                identifier: 'full-backup-pick-file',
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _pickImportFile,
                  icon: const Icon(Icons.folder_open_rounded),
                  label: const Text('选择备份文件'),
                ),
              ),
              const SizedBox(height: 8),
              Semantics(
                identifier: 'full-backup-paste-input',
                child: TextField(
                  controller: _pasteController,
                  minLines: 4,
                  maxLines: 8,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: '粘贴备份 JSON…',
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Semantics(
                identifier: 'full-backup-import',
                child: FilledButton.icon(
                  onPressed: _busy ? null : _import,
                  icon: const Icon(Icons.upload_rounded),
                  label: const Text('导入恢复（先确认）'),
                ),
              ),
              if (_busy) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(),
              ],
              if (_status != null) ...[
                const SizedBox(height: 12),
                Text(_status!),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('关闭'),
        ),
      ],
    );
  }
}
