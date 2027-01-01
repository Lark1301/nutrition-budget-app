import 'dart:convert';
import 'package:opennutritracker/core/utils/demo/demo_seeder.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:opennutritracker/core/utils/save_file_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:opennutritracker/core/data/data_source/box_upsert.dart';
import 'package:opennutritracker/core/data/data_source/custom_activity_template_dbo.dart';
import 'package:opennutritracker/core/data/data_source/intake_data_source.dart';
import 'package:opennutritracker/core/data/data_source/user_activity_data_source.dart';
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
import 'package:opennutritracker/core/data/data_source/config_data_source.dart';
import 'package:opennutritracker/core/domain/entity/body_weight_unit_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/tracked_day_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_kcal_goal_usecase.dart';
import 'package:opennutritracker/core/utils/calc/fix23_rules.dart';
import 'package:opennutritracker/core/utils/hive_db_provider.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/off_micronutrient_repair.dart';
import 'package:opennutritracker/core/utils/splash_locale_mirror.dart';
import 'package:opennutritracker/core/utils/tracked_day_lock.dart';
import 'package:opennutritracker/core/utils/tracked_day_reconciler.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/util/per_dose.dart';
import 'package:opennutritracker/core/utils/reload_diary_and_trends.dart';
import 'package:opennutritracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:opennutritracker/core/domain/usecase/get_profiles_usecase.dart';
import 'package:opennutritracker/features/settings/domain/backup_profile_identity.dart';
import 'package:opennutritracker/features/settings/domain/full_backup.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/backup_profile_warning.dart';
import 'package:opennutritracker/features/settings/domain/goal_settings_backup.dart';
import 'package:share_plus/share_plus.dart';

String _t(
  BuildContext context, {
  required String zh,
  required String hant,
  required String es,
  required String en,
}) =>
    uiText(Localizations.localeOf(context), zh: zh, hant: hant, es: es, en: en);

/// Localised dataset label for the import summary. The domain
/// `summaryLines` are Chinese-only; the dialog renders its own so
/// en/es/hant users never see bare Chinese dataset names. Dataset
/// keys (the stored format) are unchanged.
String _datasetLabel(BuildContext context, String key) => switch (key) {
  'intakes' => _t(
    context,
    zh: '饮食记录',
    hant: '飲食記錄',
    es: 'Registros de comida',
    en: 'Food records',
  ),
  'customMeals' => _t(
    context,
    zh: '自定义食物',
    hant: '自定義食物',
    es: 'Alimentos personalizados',
    en: 'Custom foods',
  ),
  'activities' => _t(
    context,
    zh: '活动记录',
    hant: '活動記錄',
    es: 'Registros de actividad',
    en: 'Activity records',
  ),
  'trackedDays' => _t(
    context,
    zh: '每日汇总',
    hant: '每日彙總',
    es: 'Resúmenes diarios',
    en: 'Daily summaries',
  ),
  'recipes' => _t(context, zh: '食谱', hant: '食譜', es: 'Recetas', en: 'Recipes'),
  'favourites' => _t(
    context,
    zh: '收藏',
    hant: '收藏',
    es: 'Favoritos',
    en: 'Favourites',
  ),
  'weightLog' => _t(
    context,
    zh: '体重记录',
    hant: '體重記錄',
    es: 'Registros de peso',
    en: 'Weight records',
  ),
  'waterIntake' => _t(
    context,
    zh: '饮水记录',
    hant: '飲水記錄',
    es: 'Registros de agua',
    en: 'Water records',
  ),
  'customActivityTemplates' => _t(
    context,
    zh: '自定义活动模板',
    hant: '自定義活動模板',
    es: 'Plantillas de actividad',
    en: 'Custom activity templates',
  ),
  'goalSettings' => _t(
    context,
    zh: '目标设置',
    hant: '目標設定',
    es: 'Ajustes de objetivos',
    en: 'Goal settings',
  ),
  'preferences' => _t(
    context,
    zh: '偏好设置',
    hant: '偏好設定',
    es: 'Preferencias',
    en: 'Preferences',
  ),
  _ => key,
};

List<String> _summaryLines(BuildContext context, FullBackupData backup) => [
  for (final key in fullBackupDatasets.keys)
    if (backup.countOf(key) > 0)
      _t(
        context,
        zh: '${_datasetLabel(context, key)} ${backup.countOf(key)} 条',
        hant: '${_datasetLabel(context, key)} ${backup.countOf(key)} 條',
        es: '${_datasetLabel(context, key)}: ${backup.countOf(key)}',
        en: '${_datasetLabel(context, key)}: ${backup.countOf(key)}',
      ),
  if (backup.goalSettings != null) _datasetLabel(context, 'goalSettings'),
  if (backup.preferences != null) _datasetLabel(context, 'preferences'),
];

/// The backup decoder (domain, outside this dialog) throws Chinese
/// FormatException messages; map the known shapes to four languages
/// here so the displayed error never leaks bare Chinese. Unknown
/// messages fall back to a localised generic, keeping the original
/// only for Simplified Chinese readers.
String _localizedBackupError(BuildContext context, String message) {
  String t(String zh, String hant, String es, String en) =>
      _t(context, zh: zh, hant: hant, es: es, en: en);
  final versionNewer = RegExp(r'^备份版本 (\d+) 比当前 app 新').firstMatch(message);
  if (versionNewer != null) {
    final v = versionNewer.group(1);
    return t(
      '备份版本 $v 比当前 app 新，请先更新 app',
      '備份版本 $v 比目前 app 新，請先更新 app',
      'La copia es de una versión más nueva ($v); actualiza la app primero',
      'This backup is from a newer app version ($v); update the app first',
    );
  }
  final unknownSection = RegExp(r'^备份含无法识别的数据段「(.+)」').firstMatch(message);
  if (unknownSection != null) {
    final key = unknownSection.group(1);
    return t(
      '备份含无法识别的数据段「$key」，已拒绝导入以免静默丢数据',
      '備份含無法識別的資料段「$key」，已拒絕匯入以免靜默遺失資料',
      'La copia contiene una sección no reconocida («$key»); importación rechazada para no perder datos',
      'Backup contains an unrecognised section ("$key"); import refused to avoid silently losing data',
    );
  }
  // 「label」shapes: label is a dataset key or a Chinese dataset name.
  final labelled = RegExp(r'^备份中「(.+?)」(.+)$').firstMatch(message);
  if (labelled != null) {
    final rawLabel = labelled.group(1)!;
    final label = switch (rawLabel) {
      '自定义食物' => _datasetLabel(context, 'customMeals'),
      '目标设置' => _datasetLabel(context, 'goalSettings'),
      '偏好设置' => _datasetLabel(context, 'preferences'),
      _ => _datasetLabel(context, rawLabel),
    };
    final rest = labelled.group(2)!;
    if (rest.startsWith('不是列表')) {
      return t(
        '备份中「$label」不是列表，文件可能已损坏',
        '備份中「$label」不是列表，檔案可能已損壞',
        '«$label» en la copia no es una lista; el archivo puede estar dañado',
        '"$label" in the backup is not a list; the file may be corrupt',
      );
    }
    if (rest.startsWith('有无法识别的行')) {
      return t(
        '备份中「$label」有无法识别的行，文件可能已损坏',
        '備份中「$label」有無法識別的列，檔案可能已損壞',
        '«$label» en la copia tiene filas no reconocibles; el archivo puede estar dañado',
        '"$label" in the backup has unrecognisable rows; the file may be corrupt',
      );
    }
    if (rest.startsWith('不是有效的 JSON')) {
      return t(
        '备份中「$label」不是有效的 JSON，文件可能已损坏',
        '備份中「$label」不是有效的 JSON，檔案可能已損壞',
        '«$label» en la copia no es JSON válido; el archivo puede estar dañado',
        '"$label" in the backup is not valid JSON; the file may be corrupt',
      );
    }
    return t(
      '备份中「$label」格式无效，文件可能已损坏',
      '備份中「$label」格式無效，檔案可能已損壞',
      '«$label» en la copia tiene un formato no válido; el archivo puede estar dañado',
      '"$label" in the backup has an invalid format; the file may be corrupt',
    );
  }
  // fix26.48 (row27): row-decoder FormatExceptions (meal
  // nutriments extra/estimated shapes) and goal-settings
  // validation errors reach here too — map them, never leak
  // Chinese into es/en or English into zh/hant.
  final rowField = RegExp(
    r'^备份中 (extraNutrients100|estimatedNutrientIds) 格式无效',
  ).firstMatch(message);
  if (rowField != null) {
    final field = rowField.group(1);
    return t(
      '备份中 $field 格式无效，文件可能已损坏',
      '備份中 $field 格式無效，檔案可能已損壞',
      '«$field» en la copia tiene un formato no válido; el archivo puede estar dañado',
      '"$field" in the backup has an invalid format; the file may be corrupt',
    );
  }
  final goalVersion = RegExp(
    r'^unsupported goal settings version: (.+)$',
  ).firstMatch(message);
  if (goalVersion != null) {
    final v = goalVersion.group(1);
    return t(
      '备份中目标设置版本无法识别（$v），文件可能已损坏',
      '備份中目標設定版本無法識別（$v），檔案可能已損壞',
      'Versión de ajustes de objetivos no reconocida ($v); el archivo puede estar dañado',
      'Unrecognised goal settings version ($v); the file may be corrupt',
    );
  }
  final goalField = RegExp(
    r'^(\w+) must be (a number|a whole number)',
  ).firstMatch(message);
  if (goalField != null) {
    final field = goalField.group(1);
    return t(
      '备份中目标设置「$field」格式无效，文件可能已损坏',
      '備份中目標設定「$field」格式無效，檔案可能已損壞',
      '«$field» en los ajustes de objetivos tiene un formato no válido; el archivo puede estar dañado',
      '"$field" in the goal settings has an invalid format; the file may be corrupt',
    );
  }
  if (message.startsWith('goal settings') ||
      message.contains('macro') ||
      message.contains('meal shares') ||
      message.contains('mealKcalSharesPct') ||
      message.contains('kcalAdjustment') ||
      message.contains('dailyWaterGoalMl')) {
    return t(
      '备份中目标设置格式无效，文件可能已损坏',
      '備份中目標設定格式無效，檔案可能已損壞',
      'Los ajustes de objetivos de la copia no son válidos; el archivo puede estar dañado',
      'The goal settings in the backup are invalid; the file may be corrupt',
    );
  }
  final preference = RegExp(r'^备份偏好「(.+?)」无效').firstMatch(message);
  if (preference != null) {
    final key = preference.group(1);
    return t(
      '备份偏好「$key」无效，文件可能已损坏',
      '備份偏好「$key」無效，檔案可能已損壞',
      'La preferencia «$key» de la copia no es válida; el archivo puede estar dañado',
      'Backup preference "$key" is invalid; the file may be corrupt',
    );
  }
  return switch (message) {
    '备份内容为空' => t(
      '备份内容为空',
      '備份內容為空',
      'La copia está vacía',
      'The backup is empty',
    ),
    '不是有效的 JSON，请粘贴完整的备份文件内容' => t(
      '不是有效的 JSON，请粘贴完整的备份文件内容',
      '不是有效的 JSON，請貼上完整的備份檔案內容',
      'No es JSON válido; pega el contenido completo de la copia',
      'Not valid JSON — paste the complete backup file content',
    ),
    '无法识别的备份格式' => t(
      '无法识别的备份格式',
      '無法識別的備份格式',
      'Formato de copia no reconocido',
      'Unrecognised backup format',
    ),
    '无法识别的备份格式：请使用本 app 导出的 JSON 备份（或旧版导出文件内容）' => t(
      '无法识别的备份格式：请使用本 app 导出的 JSON 备份（或旧版导出文件内容）',
      '無法識別的備份格式：請使用本 app 匯出的 JSON 備份（或舊版匯出檔案內容）',
      'Formato no reconocido: usa la copia JSON exportada por esta app (o un archivo de exportación antiguo)',
      'Unrecognised backup format: use a JSON backup exported by this app (or an old export file)',
    ),
    '备份版本无法识别，文件可能已损坏' => t(
      '备份版本无法识别，文件可能已损坏',
      '備份版本無法識別，檔案可能已損壞',
      'Versión de copia no reconocida; el archivo puede estar dañado',
      'Unrecognised backup version; the file may be corrupt',
    ),
    '备份缺少 data 内容' => t(
      '备份缺少 data 内容',
      '備份缺少 data 內容',
      'A la copia le falta el contenido data',
      'The backup is missing its data content',
    ),
    '备份的日期边界无效，文件可能已损坏' => t(
      '备份的日期边界无效，文件可能已损坏',
      '備份的日期邊界無效，檔案可能已損壞',
      'El límite de día de la copia no es válido; el archivo puede estar dañado',
      'The backup day boundary is invalid; the file may be corrupt',
    ),
    // Unknown shape: keep the original only when it is Chinese
    // (Simplified readers); an English domain message must not
    // leak into the Chinese UI either (fix26.48 row27).
    _ => t(
      RegExp(r'[一-鿿]').hasMatch(message) ? message : '备份文件无法读取，文件可能已损坏',
      '備份檔案無法讀取，檔案可能已損壞',
      'No se pudo leer la copia; el archivo puede estar dañado',
      'The backup could not be read; the file may be corrupt',
    ),
  };
}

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
        if (config.bodyWeightUnitIndex != null)
          'bodyWeightUnitIndex': config.bodyWeightUnitIndex,
      },
      trackedDayBoundaryOffsetMinutes: config.trackedDaysOffsetMinutes,
      // fix26.70 (A15): stamp the source profile so importing
      // into a different profile can warn before writing.
      profile: _activeProfileIdentity(),
    );
  }

  BackupProfileIdentity? _activeProfileIdentity() {
    final active = locator<GetProfilesUsecase>().getActiveProfile();
    if (active == null) return null;
    return BackupProfileIdentity(id: active.id, name: active.name);
  }

  // fix25: no export cache. The cached JSON never invalidated,
  // so export -> import in the same dialog -> export again
  // downloaded the pre-import file (Astra reproduced twice).
  // Export is a rare manual action; gather fresh every time.
  Future<String> _ensureExport() => _gatherExportJson();

  String get _fileName {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return 'nutrition-backup-${now.year}${two(now.month)}${two(now.day)}'
        '-${two(now.hour)}${two(now.minute)}${two(now.second)}.json';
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
      // fix26.48 (row27): never show the raw exception — its
      // language is whatever the throwing layer used. Known
      // backup FormatExceptions map to four languages; a
      // StateError here already carries a localised message;
      // anything else is a localised generic (detail to log).
      debugPrint('full backup action failed: $e');
      if (!mounted) return;
      final detail = switch (e) {
        FormatException() => _localizedBackupError(context, e.message),
        StateError() => e.message,
        _ => _t(
          context,
          zh: '操作失败，请重试',
          hant: '操作失敗，請重試',
          es: 'La operación falló; inténtalo de nuevo',
          en: 'The operation failed; please try again',
        ),
      };
      if (mounted)
        setState(
          () => _status = _t(
            context,
            zh: '失败：$detail',
            hant: '失敗：$detail',
            es: 'Error: $detail',
            en: 'Failed: $detail',
          ),
        );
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
      setState(
        // R049: on web saveFile triggers a browser download and
        // returns null even on success — never report that as
        // cancelled.
        () => _status =
            result == null &&
                    saveFileResultCountsAsSaved(result, isWeb: kIsWeb)
            ? _t(
                context,
                zh: '已触发下载：$_fileName（请在浏览器下载记录确认）',
                hant: '已觸發下載：$_fileName（請在瀏覽器下載記錄確認）',
                es: 'Descarga iniciada: $_fileName',
                en: 'Download started: $_fileName (check browser downloads)',
              )
            : result == null
            ? _t(
                context,
                zh: '已取消导出',
                hant: '已取消匯出',
                es: 'Exportación cancelada',
                en: 'Export cancelled',
              )
            : _t(
                context,
                zh: '备份文件已保存：$_fileName',
                hant: '備份檔案已儲存：$_fileName',
                es: 'Copia guardada: $_fileName',
                en: 'Backup saved: $_fileName',
              ),
      );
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
        subject: _t(
          context,
          zh: '守线数据备份',
          hant: '守線資料備份',
          es: 'Copia de datos NutriTier',
          en: 'NutriTier data backup',
        ),
      ),
    );
  });

  Future<void> _copy() => _run(() async {
    final json = await _ensureExport();
    await Clipboard.setData(ClipboardData(text: json));
    if (mounted) {
      setState(
        () => _status = _t(
          context,
          zh: '备份 JSON 已复制，可粘贴保存到备忘录/文件',
          hant: '備份 JSON 已複製，可貼上儲存到備忘錄/檔案',
          es: 'JSON copiado; pégalo en Notas/Archivos',
          en: 'Backup JSON copied — paste it into Notes/Files',
        ),
      );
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
    if (mounted)
      setState(
        () => _status = _t(
          context,
          zh: '已读取文件，请核对后点「导入恢复」',
          hant: '已讀取檔案，請核對後點「匯入恢復」',
          es: 'Archivo leído; revísalo y toca Importar',
          en: 'File read — check it, then tap Import',
        ),
      );
  });

  Future<void> _import() async {
    await clearDemoBeforeRealImport();
    final FullBackupData backup;
    try {
      backup = decodeFullBackup(_pasteController.text);
    } on FormatException catch (e) {
      setState(() => _status = _localizedBackupError(context, e.message));
      return;
    }
    if (backup.totalRows == 0 &&
        backup.goalSettings == null &&
        backup.preferences == null) {
      setState(
        () => _status = _t(
          context,
          zh: '备份里没有可恢复的数据',
          hant: '備份裡沒有可恢復的資料',
          es: 'La copia no contiene datos',
          en: 'This backup has no data to restore',
        ),
      );
      return;
    }
    // Confirm before writing anything.
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          _t(
            context,
            zh: '确认导入恢复？',
            hant: '確認匯入恢復？',
            es: '¿Importar y restaurar?',
            en: 'Import and restore?',
          ),
        ),
        content: Text(
          _t(
                context,
                zh: '将合并恢复以下数据（按 id 合并，不删除现有数据，重复导入不会产生重复记录）：',
                hant: '將合併恢復以下資料（按 id 合併，不刪除現有資料，重複匯入不會產生重複記錄）：',
                es: 'Se restaurará lo siguiente (fusión por id; no borra datos actuales ni duplica al reimportar):',
                en: 'This will merge-restore the following (by id; existing data is kept and re-importing does not duplicate):',
              ) +
              '\n\n${_summaryLines(context, backup).join('\n')}' +
              // fix26.70 (A15): profile identity line — same is
              // stated, different/legacy warns, never blocks.
              '\n\n${backupProfileLine(context, backup: backup.profile, active: _activeProfileIdentity())}' +
              (backup.exportedAt == null
                  ? ''
                  : '\n\n${_t(context, zh: '备份时间：${backup.exportedAt}', hant: '備份時間：${backup.exportedAt}', es: 'Fecha de la copia: ${backup.exportedAt}', en: 'Backup time: ${backup.exportedAt}')}'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              _t(context, zh: '取消', hant: '取消', es: 'Cancelar', en: 'Cancel'),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              _t(
                context,
                zh: '确认导入',
                hant: '確認匯入',
                es: 'Importar',
                en: 'Import',
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(() async {
      final result = await _applyBackup(backup);
      reloadDiaryAndTrends();
      locator<HomeBloc>().add(const LoadItemsEvent());
      if (mounted) {
        setState(
          () => _status = _t(
            context,
            zh: '导入完成：${importResultLabelZh(result.added, result.duplicates)}（文件含 ${_summaryLines(context, backup).join('、')}）。如界面未刷新，切换页面或重开 app。',
            hant:
                '匯入完成：${importResultLabelHant(result.added, result.duplicates)}（檔案含 ${_summaryLines(context, backup).join('、')}）。如介面未刷新，切換頁面或重開 app。',
            es: 'Importación completa: ${importResultLabelEs(result.added, result.duplicates)} (archivo: ${_summaryLines(context, backup).join(', ')}). Si no se actualiza, cambia de pestaña o reabre la app.',
            en: 'Import complete: ${importResultLabelEn(result.added, result.duplicates)} (${_summaryLines(context, backup).join(', ')}). If the screen does not refresh, switch tabs or reopen the app.',
          ),
        );
      }
    });
  }

  /// Decode every row first (a malformed row aborts before any
  /// write), then upsert dataset by dataset.
  Future<({int added, int duplicates})> _applyBackup(
    FullBackupData backup,
  ) async {
    // fix26.34 (row17): a malformed row must surface as a readable
    // import error before any write, not a raw TypeError from a
    // generated cast.
    List<T> rows<T>(String key, T Function(Map<String, dynamic>) fromJson) {
      try {
        return [
          for (final row in backup.datasets[key] ?? const []) fromJson(row),
        ];
      } on FormatException {
        rethrow;
      } catch (_) {
        throw FormatException(
          _t(
            context,
            zh: '备份中「${_datasetLabel(context, key)}」有无法识别的行，文件可能已损坏，未写入任何数据',
            hant: '備份中「${_datasetLabel(context, key)}」有無法識別的列，檔案可能已損壞，未寫入任何資料',
            es: '«${_datasetLabel(context, key)}» en la copia tiene filas no reconocibles; archivo posiblemente dañado, no se escribió nada',
            en: '"${_datasetLabel(context, key)}" in the backup has unrecognisable rows; the file may be corrupt and nothing was written',
          ),
        );
      }
    }

    // P0-01 (fix14): legacy per-dose rows (servingSize 1片， unit
    // g) normalise to dose units on import, so re-importing an
    // old backup cannot resurrect the 100 g default.
    // fix26.35 (row17): blank ids are normalised with the same
    // content-derived identity the upserts write, before counting,
    // so a second import of a blank-id row reports duplicate
    // instead of added again.
    final intakes = withContentIds(
      [
        for (final row in rows(
          'intakes',
          IntakeDBO.fromJson,
        ).map(OffMicronutrientRepair.repairIntake))
          IntakeDBO.fromIntakeEntity(
            IntakeEntity(
              id: row.id,
              unit: row.unit,
              amount: row.amount,
              type: IntakeEntity.fromIntakeDBO(row).type,
              meal: normalizePerDoseMeal(IntakeEntity.fromIntakeDBO(row).meal),
              dateTime: row.dateTime,
            ),
          ),
      ],
      idOf: (dbo) => dbo.id,
      contentOf: IntakeDataSource.contentIdentityFields,
      withId: (dbo, id) => IntakeDBO(
        id: id,
        unit: dbo.unit,
        amount: dbo.amount,
        type: dbo.type,
        meal: dbo.meal,
        dateTime: dbo.dateTime,
      ),
    );
    final customMeals = [
      for (final row in rows(
        'customMeals',
        MealDBO.fromJson,
      ).map(OffMicronutrientRepair.repairMeal))
        MealDBO.fromMealEntity(
          normalizePerDoseMeal(MealEntity.fromMealDBO(row)),
        ),
    ];
    final activities = withContentIds(
      rows('activities', UserActivityDBO.fromJson),
      idOf: (dbo) => dbo.id,
      contentOf: UserActivityDataSource.contentIdentityFields,
      withId: (dbo, id) => UserActivityDBO(
        id,
        dbo.duration,
        dbo.burnedKcal,
        dbo.date,
        dbo.physicalActivityDBO,
        userKcal: dbo.userKcal,
        externalId: dbo.externalId,
        sourceReportedKcal: dbo.sourceReportedKcal,
      ),
    );
    final trackedDays = rows('trackedDays', TrackedDayDBO.fromJson);
    final recipes = withContentIds(
      rows(
        'recipes',
        RecipeDBO.fromJson,
      ).map(OffMicronutrientRepair.repairRecipe).toList(),
      idOf: (dbo) => dbo.id,
      contentOf: (dbo) => [jsonEncode(dbo.toJson())],
      withId: (dbo, id) => RecipeDBO(
        id: id,
        name: dbo.name,
        description: dbo.description,
        ingredients: dbo.ingredients,
        totalWeightG: dbo.totalWeightG,
        aggregatedNutrimentsPer100: dbo.aggregatedNutrimentsPer100,
        createdAt: dbo.createdAt,
        updatedAt: dbo.updatedAt,
        servingsCount: dbo.servingsCount,
        tags: dbo.tags,
        imagePath: dbo.imagePath,
      ),
    );
    // fix26.63: same shared favourite repair as the zip leg.
    final favourites = [
      for (final row in rows('favourites', FavouriteMealDBO.fromJson))
        OffMicronutrientRepair.repairFavourite(row),
    ];
    final weightLog = rows('weightLog', WeightLogDBO.fromJson);
    final water = withContentIds(
      rows('waterIntake', WaterIntakeDBO.fromJson),
      idOf: (dbo) => dbo.id,
      contentOf: (dbo) => [
        dbo.dateTime.toIso8601String(),
        dbo.amountMl.toString(),
      ],
      withId: (dbo, id) => WaterIntakeDBO(
        id: id,
        dateTime: dbo.dateTime,
        amountMl: dbo.amountMl,
      ),
    );
    final templates = rows(
      'customActivityTemplates',
      CustomActivityTemplateDBO.fromJson,
    );
    final goalSettings = backup.goalSettings == null
        ? null
        : GoalSettingsBackup.fromJson(backup.goalSettings);

    // fix26.33 (row17): whole restore under tracked-day lock with
    // profile stamp, imported tracked-day rows re-keyed from the
    // backup boundary to this profile's boundary (same mechanism as
    // zip import). A profile switch overtaking the import aborts
    // before any write instead of splitting datasets across profiles.
    final stamp = ProfileStamp.now();
    ({int added, int duplicates})? result;
    await restoreTrackedDays(
      locator<HiveDBProvider>(),
      locator<ConfigDataSource>(),
      importedDayKeys: {
        for (final d in trackedDays)
          '${d.day.year.toString().padLeft(4, '0')}-${d.day.month.toString().padLeft(2, '0')}-${d.day.day.toString().padLeft(2, '0')}',
        // Recomputed missing-day summaries are written inside too;
        // they must re-key with the supplied rows.
        for (final i in intakes)
          '${i.dateTime.year.toString().padLeft(4, '0')}-${i.dateTime.month.toString().padLeft(2, '0')}-${i.dateTime.day.toString().padLeft(2, '0')}',
      },
      importedActivities: activities,
      keyedByOffsetMinutes: backup.trackedDayBoundaryOffsetMinutes,
      write: () async {
        if (!stamp.isCurrent) {
          throw StateError(
            _t(
              context,
              zh: '导入期间切换了档案，已中止导入',
              hant: '匯入期間切換了檔案，已中止匯入',
              es: 'Se cambió de perfil durante la importación; importación cancelada',
              en: 'Profile switched during backup import; import aborted',
            ),
          );
        }
        result = await _writeBackupDatasets(
          intakes: intakes,
          customMeals: customMeals,
          activities: activities,
          trackedDays: trackedDays,
          recipes: recipes,
          favourites: favourites,
          weightLog: weightLog,
          water: water,
          templates: templates,
          goalSettings: goalSettings,
          preferences: backup.preferences,
        );
      },
    );
    return result ?? (added: 0, duplicates: 0);
  }

  Future<({int added, int duplicates})> _writeBackupDatasets({
    required List<IntakeDBO> intakes,
    required List<MealDBO> customMeals,
    required List<UserActivityDBO> activities,
    required List<TrackedDayDBO> trackedDays,
    required List<RecipeDBO> recipes,
    required List<FavouriteMealDBO> favourites,
    required List<WeightLogDBO> weightLog,
    required List<WaterIntakeDBO> water,
    required List<CustomActivityTemplateDBO> templates,
    required GoalSettingsBackup? goalSettings,
    required Map<String, dynamic>? preferences,
  }) async {
    // fix26.35 (row17): added vs duplicate across EVERY dataset,
    // counted by each dataset's write identity before any upsert,
    // so re-importing the same backup reports added 0 /
    // duplicates N in every language. Before this only intakes
    // were counted and Traditional Chinese / Spanish showed the
    // file's row counts instead.
    String dayKey(DateTime day) =>
        '${day.year.toString().padLeft(4, '0')}-'
        '${day.month.toString().padLeft(2, '0')}-'
        '${day.day.toString().padLeft(2, '0')}';
    final existingCustomMeals = locator<CustomMealDataSource>()
        .getAllCustomMeals();
    // saveCustomMeal matches by code when the imported meal has
    // one, else by name (even against a coded existing meal).
    final existingMealCodes = {
      for (final meal in existingCustomMeals)
        if (meal.code != null) meal.code!,
    };
    final existingMealNames = {
      for (final meal in existingCustomMeals)
        if (meal.name != null) meal.name!,
    };
    var customAdded = 0;
    var customDuplicates = 0;
    for (final meal in customMeals) {
      final duplicate = meal.code != null
          ? existingMealCodes.contains(meal.code)
          : existingMealNames.contains(meal.name);
      if (duplicate) {
        customDuplicates++;
      } else {
        customAdded++;
      }
      if (meal.code != null) existingMealCodes.add(meal.code!);
      if (meal.name != null) existingMealNames.add(meal.name!);
    }
    final counted = importResultCountsForDatasets([
      (
        existing: [
          for (final row
              in await locator<IntakeRepository>().getAllIntakesDBO())
            row.id,
        ],
        imported: intakes.map((i) => i.id),
      ),
      (
        existing: [
          for (final row
              in await locator<UserActivityRepository>()
                  .getAllUserActivityDBO())
            row.id,
        ],
        imported: activities.map((a) => a.id),
      ),
      (
        existing: [
          for (final row
              in await locator<TrackedDayRepository>().getAllTrackedDaysDBO())
            dayKey(row.day),
        ],
        imported: trackedDays.map((d) => dayKey(d.day)),
      ),
      (
        existing: [
          for (final row in locator<RecipeRepository>().getAllRecipesDBO())
            row.id,
        ],
        imported: recipes.map((r) => r.id),
      ),
      (
        existing: [
          for (final row
              in await locator<FavouriteMealRepository>().getAllFavouritesDBO())
            row.mealKey,
        ],
        imported: favourites.map((f) => f.mealKey),
      ),
      (
        existing: [
          for (final row
              in await locator<WeightLogRepository>().getAllEntriesDBO())
            dayKey(row.date),
        ],
        imported: weightLog.map((w) => dayKey(w.date)),
      ),
      (
        existing: [
          for (final row
              in await locator<WaterIntakeRepository>().getAllEntriesDBO())
            row.id,
        ],
        imported: water.map((w) => w.id),
      ),
      (
        existing: [
          for (final row
              in await locator<CustomActivityTemplateRepository>()
                  .allTemplateDBOs())
            row.name,
        ],
        imported: templates.map((t) => t.name),
      ),
    ]);
    final result = (
      added: counted.added + customAdded,
      duplicates: counted.duplicates + customDuplicates,
    );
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
    // fix14 (A25): intake days the backup supplied no summary
    // for get one recomputed from the merged intake set, so the
    // diary header/trends agree with the meals immediately.
    if (intakes.isNotEmpty) {
      DateTime dayOf(DateTime t) => DateTime(t.year, t.month, t.day);
      final suppliedDays = trackedDays.map((d) => dayOf(d.day)).toSet();
      final missingDays = intakes
          .map((i) => dayOf(i.dateTime))
          .where((d) => !suppliedDays.contains(d))
          .toSet();
      if (missingDays.isNotEmpty) {
        final allIntakes = [
          for (final row
              in await locator<IntakeRepository>().getAllIntakesDBO())
            IntakeEntity.fromIntakeDBO(row),
        ];
        final existingDays = [
          for (final row
              in await locator<TrackedDayRepository>().getAllTrackedDaysDBO())
            TrackedDayEntity.fromTrackedDayDBO(row),
        ];
        double? fallbackGoal;
        try {
          fallbackGoal = await locator<GetKcalGoalUsecase>().getKcalGoal();
        } catch (_) {
          fallbackGoal = null;
        }
        final recomputed = recomputeMissingTrackedDays(
          allIntakes: allIntakes,
          existingDays: existingDays,
          daysToRecompute: missingDays,
          fallbackCalorieGoal: fallbackGoal,
        );
        if (recomputed.isNotEmpty) {
          await locator<TrackedDayRepository>().addAllTrackedDays(recomputed);
        }
      }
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
    final prefs = preferences;
    if (prefs != null) {
      Future<void> applyBool(
        String key,
        Future<void> Function(bool) setter,
      ) async {
        final value = prefs[key];
        if (value is bool) await setter(value);
      }

      // fix26.33: height unit was exported but never restored;
      // body-weight unit was neither exported nor restored. Legacy
      // backups with only usesImperialUnits seed food+height.
      final legacyImperial = prefs['usesImperialUnits'];
      if (prefs['usesImperialFoodUnits'] is bool) {
        await applyBool(
          'usesImperialFoodUnits',
          config.setConfigUsesImperialFoodUnits,
        );
      } else if (legacyImperial is bool) {
        await config.setConfigUsesImperialFoodUnits(legacyImperial);
      }
      if (prefs['usesImperialHeightUnits'] is bool) {
        await applyBool(
          'usesImperialHeightUnits',
          config.setConfigUsesImperialHeightUnits,
        );
      } else if (legacyImperial is bool) {
        await config.setConfigUsesImperialHeightUnits(legacyImperial);
      }
      final bwIndex = prefs['bodyWeightUnitIndex'];
      if (bwIndex is int) {
        await config.setConfigBodyWeightUnit(BodyWeightUnit.fromIndex(bwIndex));
      }
      await applyBool('usesKilojoules', config.setConfigUsesKilojoules);
      await applyBool(
        'showActivityTracking',
        config.setConfigShowActivityTracking,
      );
      await applyBool('showMealMacros', config.setConfigShowMealMacros);
      await applyBool('showMicronutrients', config.setConfigShowMicronutrients);
      final locale = prefs['selectedLocale'];
      if (locale is String) {
        await config.setSelectedLocale(locale);
        // fix26.48 (row27): keep the splash mirror in step, else
        // the next boot splash shows the pre-import language.
        mirrorSplashLocale(locale);
      }
      final formMode = prefs['customMealFormMode'];
      if (formMode is String) await config.setCustomMealFormMode(formMode);
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        _t(
          context,
          zh: '导出 / 导入全部数据（JSON 备份）',
          hant: '匯出 / 匯入全部資料（JSON 備份）',
          es: 'Exportar / importar todo (JSON)',
          en: 'Export / import all data (JSON backup)',
        ),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _t(
                  context,
                  zh: '导出包含饮食记录、自定义食物、活动、食谱、收藏、体重/饮水记录和设置，只生成一个 JSON 文件。换手机或清缓存前先导出保存；导入时按 id 合并，不删除现有数据。API 密钥不在备份内。',
                  hant:
                      '匯出包含飲食記錄、自訂食物、活動、食譜、收藏、體重/飲水記錄和設定，只產生一個 JSON 檔案。換手機或清快取前先匯出儲存；匯入時按 id 合併，不刪除現有資料。API 金鑰不在備份內。',
                  es: 'La exportación incluye registros, alimentos propios, actividad, recetas, favoritos, peso/agua y ajustes en un solo JSON. Exporta antes de cambiar de móvil o borrar la caché; la importación fusiona por id y no borra datos. La clave API no va en la copia.',
                  en: 'Export covers food records, custom foods, activity, recipes, favourites, weight/water and settings in one JSON file. Export before switching phones or clearing cache; import merges by id and deletes nothing. API keys are not in the backup.',
                ),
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
                      label: Text(
                        _t(
                          context,
                          zh: '导出下载 JSON',
                          hant: '匯出下載 JSON',
                          es: 'Descargar JSON',
                          en: 'Download JSON',
                        ),
                      ),
                    ),
                  ),
                  Semantics(
                    identifier: 'full-backup-share',
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : _share,
                      icon: const Icon(Icons.share_rounded),
                      label: Text(
                        _t(
                          context,
                          zh: '分享保存',
                          hant: '分享儲存',
                          es: 'Compartir',
                          en: 'Share',
                        ),
                      ),
                    ),
                  ),
                  Semantics(
                    identifier: 'full-backup-copy',
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : _copy,
                      icon: const Icon(Icons.copy_rounded),
                      label: Text(
                        _t(
                          context,
                          zh: '复制 JSON',
                          hant: '複製 JSON',
                          es: 'Copiar JSON',
                          en: 'Copy JSON',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 32),
              Text(
                _t(
                  context,
                  zh: '导入恢复：选择备份文件，或把备份 JSON 粘贴到下面。',
                  hant: '匯入恢復：選擇備份檔案，或把備份 JSON 貼到下面。',
                  es: 'Importar: elige el archivo o pega el JSON abajo.',
                  en: 'Import: pick the backup file, or paste the JSON below.',
                ),
              ),
              const SizedBox(height: 8),
              Semantics(
                identifier: 'full-backup-pick-file',
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _pickImportFile,
                  icon: const Icon(Icons.folder_open_rounded),
                  label: Text(
                    _t(
                      context,
                      zh: '选择备份文件',
                      hant: '選擇備份檔案',
                      es: 'Elegir archivo',
                      en: 'Choose backup file',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Semantics(
                identifier: 'full-backup-paste-input',
                child: TextField(
                  controller: _pasteController,
                  minLines: 4,
                  maxLines: 8,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: _t(
                      context,
                      zh: '粘贴备份 JSON…',
                      hant: '貼上備份 JSON…',
                      es: 'Pega el JSON de la copia…',
                      en: 'Paste backup JSON…',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Semantics(
                identifier: 'full-backup-import',
                child: FilledButton.icon(
                  onPressed: _busy ? null : _import,
                  icon: const Icon(Icons.upload_rounded),
                  label: Text(
                    _t(
                      context,
                      zh: '导入恢复（先确认）',
                      hant: '匯入恢復（先確認）',
                      es: 'Importar (confirmar antes)',
                      en: 'Import (confirm first)',
                    ),
                  ),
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
          child: Text(
            _t(context, zh: '关闭', hant: '關閉', es: 'Cerrar', en: 'Close'),
          ),
        ),
      ],
    );
  }
}
