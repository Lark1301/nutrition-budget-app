import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:opennutritracker/core/data/data_source/config_data_source.dart';
import 'package:opennutritracker/core/data/repository/intake_repository.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/utils/calc/fix23_rules.dart';
import 'package:opennutritracker/core/utils/demo/demo_seeder.dart';
import 'package:opennutritracker/core/utils/hive_db_provider.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/reload_diary_and_trends.dart';
import 'package:opennutritracker/core/utils/tracked_day_reconciler.dart';
import 'package:opennutritracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:opennutritracker/features/settings/domain/competitor_csv_import.dart';

/// Import diary history from a Cronometer `servings.csv` or a
/// MyFitnessPal Nutrition Summary CSV (BUILD-14 P1-A). Pick a file,
/// preview exactly what will land (source, date range, rows, skips,
/// meal mapping, same-day conflicts, rows that overwrite an earlier
/// import), confirm, then write. Merging is by deterministic id:
/// existing data is never deleted and re-importing the same export
/// does not duplicate.
class CompetitorCsvImportDialog extends StatefulWidget {
  const CompetitorCsvImportDialog({super.key});

  static Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
    builder: (_) => const CompetitorCsvImportDialog(),
  );

  @override
  State<CompetitorCsvImportDialog> createState() =>
      _CompetitorCsvImportDialogState();
}

/// Four-language strings (简/繁/英/西) via the shared [uiText] picker.
class _L {
  final Locale locale;
  const _L(this.locale);

  String pick(String zh, String hant, String es, String en) =>
      uiText(locale, zh: zh, hant: hant, es: es, en: en);

  String get title => pick(
    '导入 Cronometer / MyFitnessPal 数据',
    '匯入 Cronometer / MyFitnessPal 資料',
    'Importar datos de Cronometer / MyFitnessPal',
    'Import Cronometer / MyFitnessPal data',
  );
  String get intro => pick(
    '选择 Cronometer 导出的 servings.csv，或 MyFitnessPal 的 Nutrition Summary CSV。'
        '导入的是饮食记录（不进食物库），按记录合并、去重，不删除现有数据；'
        '重复导入同一文件不会产生重复记录。写入前会先预览确认。',
    '選擇 Cronometer 匯出的 servings.csv，或 MyFitnessPal 的 Nutrition Summary CSV。'
        '匯入的是飲食記錄（不進食物庫），按記錄合併、去重，不刪除現有資料；'
        '重複匯入同一檔案不會產生重複記錄。寫入前會先預覽確認。',
    'Elige el servings.csv exportado de Cronometer o el CSV Nutrition Summary de MyFitnessPal. '
        'Se importan registros del diario (no la biblioteca de alimentos), fusionando y sin duplicar; '
        'no se borra nada y reimportar el mismo archivo no duplica. Verás una vista previa antes de guardar.',
    'Choose a Cronometer servings.csv export or a MyFitnessPal Nutrition Summary CSV. '
        'Diary records are imported (not into the food library), merged and de-duplicated; '
        'nothing existing is deleted and re-importing the same file does not duplicate. '
        'You preview before anything is written.',
  );
  String get pickFile =>
      pick('选择 CSV 文件', '選擇 CSV 檔案', 'Elegir archivo CSV', 'Choose CSV file');
  String get confirmImport =>
      pick('确认导入', '確認匯入', 'Confirmar importación', 'Confirm import');
  String get cancel => pick('取消', '取消', 'Cancelar', 'Cancel');
  String get close => pick('关闭', '關閉', 'Cerrar', 'Close');
  String get dateOrderQuestion => pick(
    '文件里的日期（如 03/04/2026）两种读法都成立，请确认顺序：',
    '檔案裡的日期（如 03/04/2026）兩種讀法都成立，請確認順序：',
    'Las fechas del archivo (p. ej. 03/04/2026) se pueden leer de dos formas; confirma el orden:',
    'Dates in the file (e.g. 03/04/2026) read both ways; please confirm the order:',
  );
  String get monthFirst =>
      pick('月/日/年', '月/日/年', 'Mes/Día/Año', 'Month/Day/Year');
  String get dayFirst =>
      pick('日/月/年', '日/月/年', 'Día/Mes/Año', 'Day/Month/Year');

  String mealName(IntakeTypeEntity type) => switch (type) {
    IntakeTypeEntity.breakfast => pick('早餐', '早餐', 'Desayuno', 'Breakfast'),
    IntakeTypeEntity.lunch => pick('午餐', '午餐', 'Almuerzo', 'Lunch'),
    IntakeTypeEntity.dinner => pick('晚餐', '晚餐', 'Cena', 'Dinner'),
    IntakeTypeEntity.snack => pick('零食', '零食', 'Merienda', 'Snacks'),
    IntakeTypeEntity.supplement => pick(
      '补剂',
      '補劑',
      'Suplementos',
      'Supplements',
    ),
  };

  Map<IntakeTypeEntity, String> get mfpMealNames => {
    for (final type in IntakeTypeEntity.values)
      type: pick(
        '${mealName(type)}（MyFitnessPal导入）',
        '${mealName(type)}（MyFitnessPal匯入）',
        '${mealName(type)} (importado de MyFitnessPal)',
        '${mealName(type)} (MyFitnessPal import)',
      ),
  };

  String mfpUnknownMeal(String label) => pick(
    '$label（MyFitnessPal导入）',
    '$label（MyFitnessPal匯入）',
    '$label (importado de MyFitnessPal)',
    '$label (MyFitnessPal import)',
  );

  String error(String code) => switch (code) {
    'empty' => pick(
      '文件为空或没有数据行。',
      '檔案為空或沒有資料列。',
      'El archivo está vacío o no tiene filas de datos.',
      'The file is empty or has no data rows.',
    ),
    'unrecognized' => pick(
      '无法识别这个文件：需要 Cronometer 的 servings.csv（带 Food Name 列）'
          '或 MyFitnessPal 的 Nutrition Summary CSV（带 Date / Meal 列）。',
      '無法識別這個檔案：需要 Cronometer 的 servings.csv（帶 Food Name 欄）'
          '或 MyFitnessPal 的 Nutrition Summary CSV（帶 Date / Meal 欄）。',
      'No se reconoce el archivo: se necesita el servings.csv de Cronometer (con columna Food Name) '
          'o el CSV Nutrition Summary de MyFitnessPal (con columnas Date / Meal).',
      'This file is not recognised: it needs to be a Cronometer servings.csv '
          '(with a Food Name column) or a MyFitnessPal Nutrition Summary CSV (with Date / Meal columns).',
    ),
    'cronometerNoNutrients' => pick(
      '这个 Cronometer 文件没有营养素列（免费版导出不含营养数据），无法导入。'
          '请使用包含 Energy / Protein 等营养列的 servings.csv（Gold 版导出）。',
      '這個 Cronometer 檔案沒有營養素欄（免費版匯出不含營養資料），無法匯入。'
          '請使用包含 Energy / Protein 等營養欄的 servings.csv（Gold 版匯出）。',
      'Este archivo de Cronometer no tiene columnas de nutrientes (la exportación gratuita no las incluye). '
          'Usa un servings.csv con columnas Energy / Protein (exportación Gold).',
      'This Cronometer file has no nutrient columns (the free export omits them), so it cannot be imported. '
          'Use a servings.csv that includes Energy / Protein columns (Gold export).',
    ),
    'noNutrients' => pick(
      '文件里没有可识别的营养素列，无法导入。',
      '檔案裡沒有可識別的營養素欄，無法匯入。',
      'El archivo no tiene columnas de nutrientes reconocibles.',
      'The file has no recognisable nutrient columns.',
    ),
    'noRows' => pick(
      '没有可导入的记录（所有行都被跳过）。',
      '沒有可匯入的記錄（所有列都被跳過）。',
      'No hay registros importables (todas las filas se omitieron).',
      'No importable records (every row was skipped).',
    ),
    _ => code,
  };

  String skipReason(String code) => switch (code) {
    'badDate' => pick(
      '日期无法解析',
      '日期無法解析',
      'fecha no válida',
      'unparseable date',
    ),
    'noName' => pick(
      '没有食物名',
      '沒有食物名',
      'sin nombre de alimento',
      'no food name',
    ),
    'noNutrients' => pick(
      '没有营养数据',
      '沒有營養資料',
      'sin datos de nutrientes',
      'no nutrient data',
    ),
    'totalsRow' => pick('合计行', '合計列', 'fila de totales', 'totals row'),
    _ => code,
  };

  String note(String code) => switch (code) {
    'folateDfeAssumed' => pick(
      '叶酸按 µg DFE 计入（源文件未注明口径，存疑）。',
      '葉酸按 µg DFE 計入（源檔案未註明口徑，存疑）。',
      'El folato se cuenta como µg DFE (el archivo no indica el criterio).',
      'Folate is counted as µg DFE (the source file does not state its basis).',
    ),
    'percentDvConverted' => pick(
      '百分比（%DV）列已按旧标签基准换算（维A 900µg、维C 60mg、钙 1000mg、铁 18mg 等）。',
      '百分比（%DV）欄已按舊標籤基準換算（維A 900µg、維C 60mg、鈣 1000mg、鐵 18mg 等）。',
      'Las columnas %DV se convirtieron con la base antigua (vit. A 900 µg, vit. C 60 mg, calcio 1000 mg, hierro 18 mg…).',
      '%DV columns were converted on the old label basis (vitamin A 900 µg, C 60 mg, calcium 1000 mg, iron 18 mg…).',
    ),
    'vitaminKAsK1' => pick(
      '「Vitamin K」总量按维生素 K1 计入。',
      '「Vitamin K」總量按維生素 K1 計入。',
      'El total «Vitamin K» se cuenta como vitamina K1.',
      'Total “Vitamin K” is counted as vitamin K1.',
    ),
    'vitaminAIuApprox' => pick(
      '维生素 A 的 IU 按 1 IU = 0.3 µg RAE 近似换算。',
      '維生素 A 的 IU 按 1 IU = 0.3 µg RAE 近似換算。',
      'La vitamina A en IU se convirtió como 1 IU = 0,3 µg RAE (aprox.).',
      'Vitamin A IU was converted as 1 IU = 0.3 µg RAE (approximate).',
    ),
    _ => code,
  };
}

class _CompetitorCsvImportDialogState extends State<CompetitorCsvImportDialog> {
  String? _fileText;
  CompetitorImportPreview? _preview;
  CompetitorDateOrder? _chosenOrder;
  String? _status;
  bool _busy = false;
  bool _done = false;

  // Existing-data context for the preview, loaded once per file.
  int _overwriteCount = 0;
  int _conflictDays = 0;
  int _conflictRows = 0;

  _L get _l => _L(Localizations.localeOf(context));

  String _dayLabel(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickFile() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      final picked = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['csv', 'txt'],
      );
      if (picked == null) return;
      // readAsBytes works on web (blob) and native (path) alike.
      final bytes = await picked.readAsBytes();
      _fileText = utf8.decode(bytes, allowMalformed: true);
      _chosenOrder = null;
      _done = false;
      await _reparse();
    } catch (e) {
      if (mounted) {
        setState(
          () => _status = _l.pick(
            '读取文件失败：$e',
            '讀取檔案失敗：$e',
            'No se pudo leer el archivo: $e',
            'Could not read the file: $e',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reparse() async {
    final text = _fileText;
    if (text == null) return;
    final l = _l;
    try {
      final preview = parseCompetitorCsv(
        text,
        dateOrder: _chosenOrder,
        mfpMealNames: l.mfpMealNames,
        mfpUnknownMealName: l.mfpUnknownMeal,
      );
      // Same-day conflict + overwrite counts against what is stored.
      final existing = await locator<IntakeRepository>().getAllIntakesDBO();
      final importIds = {for (final e in preview.entries) e.id};
      final importDays = {
        for (final e in preview.entries) _dayLabel(e.dateTime),
      };
      var overwrite = 0;
      var conflictRows = 0;
      final conflictDaySet = <String>{};
      for (final row in existing) {
        if (importIds.contains(row.id)) {
          overwrite++;
        } else if (importDays.contains(_dayLabel(row.dateTime))) {
          conflictRows++;
          conflictDaySet.add(_dayLabel(row.dateTime));
        }
      }
      if (!mounted) return;
      setState(() {
        _preview = preview;
        _overwriteCount = overwrite;
        _conflictRows = conflictRows;
        _conflictDays = conflictDaySet.length;
        _status = null;
      });
    } on CompetitorImportException catch (e) {
      if (!mounted) return;
      setState(() {
        _preview = null;
        _status = l.error(e.code);
      });
    }
  }

  Future<void> _confirmImport() async {
    final preview = _preview;
    if (preview == null || _busy || _done) return;
    final l = _l;
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      // fix26.35 (row17): count added vs duplicate by deterministic
      // id before upsert, so re-importing the same file reports
      // added 0 instead of the file's row count again.
      // fix26.55 row29 residual: diary-record import into a demo
      // profile clears sample rows first (preview already parsed,
      // so a cancelled/failed pick never exits demo).
      await clearDemoBeforeRealImport();
      final counts = importResultCounts([
        for (final row in await locator<IntakeRepository>().getAllIntakesDBO())
          row.id,
      ], preview.entries.map((entry) => entry.id));
      await locator<IntakeRepository>().upsertAllIntakeDBOs([
        for (final entry in preview.entries) entry.toIntakeDBO(),
      ]);
      // Imported days may have no tracked-day row yet (or stale
      // totals); reconcile before the diary/trends reload reads them.
      await ensureTrackedDaysMatchEntries(
        locator<HiveDBProvider>(),
        locator<ConfigDataSource>(),
      );
      reloadDiaryAndTrends();
      locator<HomeBloc>().add(const LoadItemsEvent());
      if (!mounted) return;
      setState(() {
        _done = true;
        _status = l.pick(
          '导入完成：${importResultLabelZh(counts.added, counts.duplicates)}（文件含 ${preview.entries.length} 条记录，覆盖 ${preview.dayCount} 天）。',
          '匯入完成：${importResultLabelHant(counts.added, counts.duplicates)}（檔案含 ${preview.entries.length} 條記錄，覆蓋 ${preview.dayCount} 天）。',
          'Importación completa: ${importResultLabelEs(counts.added, counts.duplicates)} (archivo: ${preview.entries.length} registros en ${preview.dayCount} días).',
          'Import complete: ${importResultLabelEn(counts.added, counts.duplicates)} (${preview.entries.length} records across ${preview.dayCount} days).',
        );
      });
    } catch (e) {
      if (mounted) {
        setState(
          () => _status = l.pick(
            '导入失败：$e',
            '匯入失敗：$e',
            'Error al importar: $e',
            'Import failed: $e',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  List<String> _previewLines(_L l, CompetitorImportPreview p) {
    final lines = <String>[
      l.pick(
        '来源：${p.source == CompetitorSource.cronometer ? 'Cronometer' : 'MyFitnessPal'}',
        '來源：${p.source == CompetitorSource.cronometer ? 'Cronometer' : 'MyFitnessPal'}',
        'Origen: ${p.source == CompetitorSource.cronometer ? 'Cronometer' : 'MyFitnessPal'}',
        'Source: ${p.source == CompetitorSource.cronometer ? 'Cronometer' : 'MyFitnessPal'}',
      ),
      l.pick(
        '日期范围：${_dayLabel(p.firstDay!)} ～ ${_dayLabel(p.lastDay!)}，共 ${p.dayCount} 天',
        '日期範圍：${_dayLabel(p.firstDay!)} ～ ${_dayLabel(p.lastDay!)}，共 ${p.dayCount} 天',
        'Fechas: ${_dayLabel(p.firstDay!)} – ${_dayLabel(p.lastDay!)}, ${p.dayCount} días',
        'Dates: ${_dayLabel(p.firstDay!)} – ${_dayLabel(p.lastDay!)}, ${p.dayCount} days',
      ),
      l.pick(
        '将导入 ${p.entries.length} 条记录（文件共 ${p.totalRows} 行）',
        '將匯入 ${p.entries.length} 條記錄（檔案共 ${p.totalRows} 列）',
        'Se importarán ${p.entries.length} registros (${p.totalRows} filas en el archivo)',
        'Will import ${p.entries.length} records (${p.totalRows} rows in file)',
      ),
    ];
    if (p.skippedReasons.isNotEmpty) {
      final parts = [
        for (final e in p.skippedReasons.entries)
          '${l.skipReason(e.key)} ${e.value}',
      ];
      lines.add(
        l.pick(
          '跳过：${parts.join('、')}',
          '跳過：${parts.join('、')}',
          'Omitidas: ${parts.join(', ')}',
          'Skipped: ${parts.join(', ')}',
        ),
      );
    }
    if (p.mealMapping.isNotEmpty) {
      final parts = [
        for (final e in p.mealMapping.entries)
          '${e.key} → ${l.mealName(e.value)}',
      ];
      lines.add(
        l.pick(
          '餐别映射：${parts.join('；')}',
          '餐別映射：${parts.join('；')}',
          'Comidas: ${parts.join('; ')}',
          'Meal mapping: ${parts.join('; ')}',
        ),
      );
    }
    if (p.unknownMealGroups.isNotEmpty) {
      lines.add(
        l.pick(
          '未识别的餐别（归入零食）：${p.unknownMealGroups.join('、')}',
          '未識別的餐別（歸入零食）：${p.unknownMealGroups.join('、')}',
          'Comidas no reconocidas (van a merienda): ${p.unknownMealGroups.join(', ')}',
          'Unrecognised meal groups (filed as snacks): ${p.unknownMealGroups.join(', ')}',
        ),
      );
    }
    if (_overwriteCount > 0) {
      lines.add(
        l.pick(
          '其中 $_overwriteCount 条已存在（之前导入过），将覆盖更新，不会重复。',
          '其中 $_overwriteCount 條已存在（之前匯入過），將覆蓋更新，不會重複。',
          '$_overwriteCount ya existen (importados antes); se actualizarán sin duplicar.',
          '$_overwriteCount already exist (imported before) and will be updated, not duplicated.',
        ),
      );
    }
    if (_conflictRows > 0) {
      lines.add(
        l.pick(
          '注意：导入的日期中有 $_conflictDays 天已有 $_conflictRows 条其他记录，'
              '导入后这些天会同时包含两边的数据（不删除现有记录）。',
          '注意：匯入的日期中有 $_conflictDays 天已有 $_conflictRows 條其他記錄，'
              '匯入後這些天會同時包含兩邊的資料（不刪除現有記錄）。',
          'Ojo: $_conflictDays de los días importados ya tienen $_conflictRows registros; '
              'esos días contendrán ambos conjuntos (no se borra nada).',
          'Note: $_conflictDays of the imported days already hold $_conflictRows other records; '
              'those days will contain both sets (nothing is deleted).',
        ),
      );
    }
    if (p.droppedColumns.isNotEmpty) {
      lines.add(
        l.pick(
          '未导入的列（${p.droppedColumns.length}）：${p.droppedColumns.join('、')}',
          '未匯入的欄（${p.droppedColumns.length}）：${p.droppedColumns.join('、')}',
          'Columnas no importadas (${p.droppedColumns.length}): ${p.droppedColumns.join(', ')}',
          'Columns not imported (${p.droppedColumns.length}): ${p.droppedColumns.join(', ')}',
        ),
      );
    }
    for (final code in p.notes) {
      lines.add(l.note(code));
    }
    return lines;
  }

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final preview = _preview;
    return AlertDialog(
      title: Text(l.title),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.intro),
              const SizedBox(height: 12),
              Semantics(
                identifier: 'competitor-import-pick-file',
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _pickFile,
                  icon: const Icon(Icons.folder_open_rounded),
                  label: Text(l.pickFile),
                ),
              ),
              if (preview != null && preview.dateOrderAmbiguous && !_done) ...[
                const SizedBox(height: 12),
                Text(l.dateOrderQuestion),
                const SizedBox(height: 8),
                SegmentedButton<CompetitorDateOrder>(
                  segments: [
                    ButtonSegment(
                      value: CompetitorDateOrder.monthDayYear,
                      label: Text(l.monthFirst),
                    ),
                    ButtonSegment(
                      value: CompetitorDateOrder.dayMonthYear,
                      label: Text(l.dayFirst),
                    ),
                  ],
                  selected: {preview.dateOrder},
                  onSelectionChanged: _busy
                      ? null
                      : (selection) async {
                          _chosenOrder = selection.first;
                          await _reparse();
                        },
                ),
              ],
              if (preview != null) ...[
                const SizedBox(height: 12),
                for (final line in _previewLines(l, preview))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(line),
                  ),
              ],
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
          child: Text(preview == null || _done ? l.close : l.cancel),
        ),
        if (preview != null && !_done)
          Semantics(
            identifier: 'competitor-import-confirm',
            child: FilledButton(
              onPressed: _busy ? null : _confirmImport,
              child: Text(l.confirmImport),
            ),
          ),
      ],
    );
  }
}
