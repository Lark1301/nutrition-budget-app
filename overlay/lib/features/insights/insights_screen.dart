import 'dart:convert';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:opennutritracker/core/utils/save_file_result.dart';
import 'package:flutter/services.dart';
import 'package:opennutritracker/core/data/dbo/intake_dbo.dart';
import 'package:opennutritracker/core/data/repository/config_repository.dart';
import 'package:opennutritracker/core/data/repository/intake_repository.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/core/utils/energy_display.dart';
import 'package:opennutritracker/core/presentation/widgets/bubble_guide.dart';
import 'package:opennutritracker/core/presentation/widgets/caliber_fold.dart';
import 'package:opennutritracker/core/presentation/widgets/undo_snackbar.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/utils/hive_db_provider.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/off_micronutrient_repair.dart';
import 'package:opennutritracker/core/utils/profile_scoped_prefs.dart';
import 'package:opennutritracker/core/utils/tracked_day_lock.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/calendar_day_bloc.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/diary_bloc.dart';
import 'package:opennutritracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:opennutritracker/features/insights/borrowed_logic.dart';
import 'package:opennutritracker/features/meal_detail/presentation/bloc/meal_detail_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _t(
  BuildContext context, {
  required String zh,
  required String hant,
  required String es,
  required String en,
}) =>
    uiText(Localizations.localeOf(context), zh: zh, hant: hant, es: es, en: en);

/// Borrowed-features hub (GY 2026-12-21): frequent foods one-tap
/// re-log, combo meals, 7/30-day trends, CSV export, food-library
/// correction report, portion references, light onboarding.
/// Native health sync already exists upstream (settings); on web
/// it is unavailable and manual weight/activity entry is the path.
class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});
  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  List<IntakeEntity> _intakes = [];
  bool _loading = true;
  String _trendNutrient = 'energy';
  int _trendDays = 7;
  int _dayStartOffsetMinutes = 0;
  List<Map<String, dynamic>> _combos = [];

  String get _comboKey =>
      comboMealsPrefsKey(locator<HiveDBProvider>().activeProfileId);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final stamp = ProfileStamp.now();
    final dbos = await locator<IntakeRepository>().getAllIntakesDBO();
    final config = await locator<ConfigRepository>().getConfig();
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_comboKey);
    if (!mounted || !stamp.isCurrent) return;
    final combos = raw == null
        ? <Map<String, dynamic>>[]
        : (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    // fix26.67 A9: combo items are IntakeDBO JSON snapshots;
    // clear the old split format once and persist the stamped
    // rows, like every Hive store holding a meal.
    var combosChanged = false;
    for (final combo in combos) {
      final items = combo['items'];
      if (items is! List) continue;
      combo['items'] = [
        for (final item in items)
          if (item is Map<String, dynamic>)
            () {
              final intake = IntakeDBO.fromJson(item);
              final fixed = OffMicronutrientRepair.repairIntake(intake);
              if (!identical(fixed, intake)) combosChanged = true;
              return fixed.toJson();
            }()
          else
            item,
      ];
    }
    if (combosChanged) {
      await prefs.setString(_comboKey, jsonEncode(combos));
      if (!mounted || !stamp.isCurrent) return;
    }
    setState(() {
      _intakes = dbos.map(IntakeEntity.fromIntakeDBO).toList();
      _dayStartOffsetMinutes = config.dayStartOffsetTotalMinutes;
      _combos = combos;
      _loading = false;
    });
  }

  Future<void> _saveCombos() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_comboKey, jsonEncode(_combos));
  }

  void _refresh() {
    locator<HomeBloc>().add(const LoadItemsEvent());
    locator<DiaryBloc>().add(const LoadDiaryYearEvent());
    locator<CalendarDayBloc>().add(const RefreshCalendarDayEvent());
  }

  Future<void> _relog(IntakeEntity intake) async {
    final created = await locator<MealDetailBloc>().addIntake(
      context,
      intake.unit,
      intake.amount.toString(),
      intake.type,
      intake.meal,
      DateTime.now(),
    );
    _refresh();
    if (mounted) {
      // BUILD-17 P1: copy/re-log gets the same 5s undo bar.
      final undoContext = context;
      showUndoableSnackBar(
        ScaffoldMessenger.of(context),
        message: _t(
          context,
          zh: '已再记：${intake.meal.name ?? ''}',
          hant: '已再記：${intake.meal.name ?? ''}',
          es: 'Registrado otra vez: ${intake.meal.name ?? ''}',
          en: 'Logged again: ${intake.meal.name ?? ''}',
        ),
        undoneMessage: _t(
          context,
          zh: '已撤销再记',
          hant: '已撤銷再記',
          es: 'Registro deshecho',
          en: 'Re-log undone',
        ),
        onUndo: () async {
          await locator<CalendarDayBloc>().deleteIntakeItem(
            undoContext,
            created,
            created.dateTime,
          );
          _refresh();
          _load();
        },
      );
      _load();
    }
  }

  Future<void> _saveCombo() async {
    final today = DateTime.now();
    final todayItems = _intakes.where((i) {
      final d = i.dateTime;
      return d.year == today.year &&
          d.month == today.month &&
          d.day == today.day;
    }).toList();
    if (todayItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              context,
              zh: '今天还没有记录，先记一餐再存组合',
              hant: '今天還沒有記錄，先記一餐再存組合',
              es: 'Hoy no hay registros; registra una comida primero',
              en: 'Nothing logged today yet — log a meal first',
            ),
          ),
        ),
      );
      return;
    }
    final controller = TextEditingController(
      text: _t(
        context,
        zh: '我的固定搭配',
        hant: '我的固定搭配',
        es: 'Mi combinación',
        en: 'My usual combo',
      ),
    );
    final name = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(
          _t(
            c,
            zh: '存为组合餐',
            hant: '存為組合餐',
            es: 'Guardar como combinación',
            en: 'Save as combo',
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _t(
                c,
                zh: '将今天 ${todayItems.length} 条记录存为组合，量和估算标记原样保留。',
                hant: '將今天 ${todayItems.length} 條記錄存為組合，量和估算標記原樣保留。',
                es: 'Guarda los ${todayItems.length} registros de hoy como combinación, con cantidades y marcas de estimación.',
                en: 'Save today’s ${todayItems.length} entries as a combo, amounts and estimate marks kept.',
              ),
            ),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: _t(
                  c,
                  zh: '组合名称',
                  hant: '組合名稱',
                  es: 'Nombre',
                  en: 'Combo name',
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(
              _t(c, zh: '取消', hant: '取消', es: 'Cancelar', en: 'Cancel'),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, controller.text.trim()),
            child: Text(_t(c, zh: '保存', hant: '儲存', es: 'Guardar', en: 'Save')),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    setState(() {
      _combos = [
        ..._combos,
        {
          'name': name,
          'items': [
            for (final i in todayItems) IntakeDBO.fromIntakeEntity(i).toJson(),
          ],
        },
      ];
    });
    await _saveCombos();
  }

  Future<void> _useCombo(Map<String, dynamic> combo) async {
    final items = (combo['items'] as List).cast<Map<String, dynamic>>();
    final created = <IntakeEntity>[];
    for (final item in items) {
      final intake = IntakeEntity.fromIntakeDBO(IntakeDBO.fromJson(item));
      if (!mounted) return;
      created.add(
        await locator<MealDetailBloc>().addIntake(
          context,
          intake.unit,
          intake.amount.toString(),
          intake.type,
          intake.meal,
          DateTime.now(),
        ),
      );
    }
    _refresh();
    if (mounted) {
      final undoContext = context;
      showUndoableSnackBar(
        ScaffoldMessenger.of(context),
        message: _t(
          context,
          zh: '组合「${combo['name']}」已记入今天',
          hant: '組合「${combo['name']}」已記入今天',
          es: 'Combinación «${combo['name']}» registrada hoy',
          en: 'Combo "${combo['name']}" logged today',
        ),
        undoneMessage: _t(
          context,
          zh: '已撤销组合 ${created.length} 条',
          hant: '已撤銷組合 ${created.length} 條',
          es: 'Combinación deshecha (${created.length})',
          en: 'Combo undone (${created.length} entries)',
        ),
        onUndo: () async {
          for (final intake in created) {
            await locator<CalendarDayBloc>().deleteIntakeItem(
              undoContext,
              intake,
              intake.dateTime,
            );
          }
          _refresh();
          _load();
        },
      );
      _load();
    }
  }

  Future<void> _exportCsv({required bool download}) async {
    // Empty export and a failed save must say so, never a silent
    // header-only file or nothing at all (Orion BUILD-17).
    if (_intakes.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _t(
                context,
                zh: '还没有记录可导出，先记一餐再导出 CSV',
                hant: '還沒有記錄可匯出，先記一餐再匯出 CSV',
                es: 'No hay registros para exportar todavía',
                en: 'No records to export yet — log a meal first',
              ),
            ),
          ),
        );
      }
      return;
    }
    final csv = intakesToCsv(_intakes);
    try {
      if (download) {
        final now = DateTime.now();
        String two(int v) => v.toString().padLeft(2, '0');
        final name =
            'nutrition-records-${now.year}${two(now.month)}${two(now.day)}.csv';
        final result = await FilePicker.saveFile(
          fileName: name,
          type: FileType.custom,
          allowedExtensions: ['csv'],
          bytes: Uint8List.fromList(utf8.encode(csv)),
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result == null &&
                        saveFileResultCountsAsSaved(result, isWeb: kIsWeb)
                    ? _t(
                        context,
                        zh: '已触发下载：$name（请在浏览器下载记录确认）',
                        hant: '已觸發下載：$name（請在瀏覽器下載記錄確認）',
                        es: 'Descarga iniciada: $name',
                        en: 'Download started: $name (check browser downloads)',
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
                        zh: 'CSV 已保存：$name（${_intakes.length} 条）',
                        hant: 'CSV 已儲存：$name（${_intakes.length} 條）',
                        es: 'CSV guardado: $name (${_intakes.length} registros)',
                        en: 'CSV saved: $name (${_intakes.length} entries)',
                      ),
              ),
            ),
          );
        }
      } else {
        await Clipboard.setData(ClipboardData(text: csv));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _t(
                  context,
                  zh: 'CSV 已复制（${_intakes.length} 条）',
                  hant: 'CSV 已複製（${_intakes.length} 條）',
                  es: 'CSV copiado (${_intakes.length} registros)',
                  en: 'CSV copied (${_intakes.length} entries)',
                ),
              ),
            ),
          );
        }
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              context,
              zh: '导出失败，请改用「复制 CSV」',
              hant: '匯出失敗，請改用「複製 CSV」',
              es: 'La exportación falló; usa «Copiar CSV»',
              en: 'Export failed — try Copy CSV instead',
            ),
          ),
        ),
      );
    }
  }

  Future<void> _correctionReport() async {
    final locale = Localizations.localeOf(context);
    final food = TextEditingController();
    final nutrient = TextEditingController();
    final current = TextEditingController();
    final suggested = TextEditingController();
    final source = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(
          _t(
            c,
            zh: '食物库纠错报告',
            hant: '食物庫糾錯報告',
            es: 'Informe de corrección',
            en: 'Food-library correction',
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _t(
                  c,
                  zh: '无后台：生成报告文本后复制，发到群组或 GitHub Issues；核对后修正食物库并标注来源。',
                  hant: '無後台：生成報告文字後複製，發到群組或 GitHub Issues；核對後修正食物庫並標註來源。',
                  es: 'Sin servidor: copia el informe y envíalo al grupo o a GitHub Issues.',
                  en: 'No backend: copy the report and send it to the group or GitHub Issues.',
                ),
              ),
              TextField(
                controller: food,
                decoration: InputDecoration(
                  labelText: _t(
                    c,
                    zh: '食物',
                    hant: '食物',
                    es: 'Alimento',
                    en: 'Food',
                  ),
                ),
              ),
              TextField(
                controller: nutrient,
                decoration: InputDecoration(
                  labelText: _t(
                    c,
                    zh: '营养素',
                    hant: '營養素',
                    es: 'Nutriente',
                    en: 'Nutrient',
                  ),
                ),
              ),
              TextField(
                controller: current,
                decoration: InputDecoration(
                  labelText: _t(
                    c,
                    zh: '当前值（每100g）',
                    hant: '目前值（每100g）',
                    es: 'Valor actual (por 100 g)',
                    en: 'Current value (per 100 g)',
                  ),
                ),
              ),
              TextField(
                controller: suggested,
                decoration: InputDecoration(
                  labelText: _t(
                    c,
                    zh: '建议值（每100g）',
                    hant: '建議值（每100g）',
                    es: 'Valor sugerido (por 100 g)',
                    en: 'Suggested value (per 100 g)',
                  ),
                ),
              ),
              TextField(
                controller: source,
                decoration: InputDecoration(
                  labelText: _t(
                    c,
                    zh: '依据来源',
                    hant: '依據來源',
                    es: 'Fuente',
                    en: 'Source',
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(
              _t(c, zh: '取消', hant: '取消', es: 'Cancelar', en: 'Cancel'),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(
              _t(
                c,
                zh: '生成并复制',
                hant: '生成並複製',
                es: 'Generar y copiar',
                en: 'Generate and copy',
              ),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final text = correctionReportText(
      foodName: food.text.trim(),
      nutrient: nutrient.text.trim(),
      currentValue: current.text.trim(),
      suggestedValue: suggested.text.trim(),
      source: source.text.trim(),
      languageCode: locale.languageCode,
      traditional: isTraditionalChinese(locale),
    );
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              context,
              zh: '纠错报告已复制，可粘贴发送',
              hant: '糾錯報告已複製，可貼上傳送',
              es: 'Informe copiado, listo para pegar',
              en: 'Report copied — paste to send',
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final frequent = frequentFoods(_intakes);
    final trend = dailyTrend(
      _intakes,
      _trendNutrient,
      days: _trendDays,
      anchor: DateTime.now(),
      dayStartOffsetMinutes: _dayStartOffsetMinutes,
    );
    final maxTrend = trend.whereType<double>().fold(
      0.0,
      (a, b) => a > b ? a : b,
    );
    return Scaffold(
      appBar: AppBar(
        // fix26.76: long Spanish title scales instead of
        // ellipsizing (same form as fix26.73/75 headers).
        title: AutoSizeText(
          _t(
            context,
            zh: '常用 · 趋势 · 导出',
            hant: '常用 · 趨勢 · 匯出',
            es: 'Frecuentes · Tendencias · Exportar',
            en: 'Frequent · Trends · Export',
          ),
          maxLines: 1,
          minFontSize: 12,
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  _t(
                    context,
                    zh: '常用食物（一键再记）',
                    hant: '常用食物（一鍵再記）',
                    es: 'Alimentos frecuentes (un toque)',
                    en: 'Frequent foods (one-tap re-log)',
                  ),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (frequent.isEmpty)
                  Text(
                    _t(
                      context,
                      zh: '还没有记录，记几餐后这里会出现常用食物。',
                      hant: '還沒有記錄，記幾餐後這裡會出現常用食物。',
                      es: 'Sin registros aún; tus frecuentes aparecerán aquí.',
                      en: 'No records yet — frequent foods will appear here.',
                    ),
                  ),
                for (final f in frequent)
                  ListTile(
                    title: Text(
                      f.latest.meal.name ??
                          _t(
                            context,
                            zh: '（未命名）',
                            hant: '（未命名）',
                            es: '(sin nombre)',
                            en: '(unnamed)',
                          ),
                    ),
                    subtitle: Text(
                      _t(
                        context,
                        zh: '记过 ${f.count} 次 · 上次 ${f.latest.amount}${f.latest.unit.split('#').first}',
                        hant:
                            '記過 ${f.count} 次 · 上次 ${f.latest.amount}${f.latest.unit.split('#').first}',
                        es: '${f.count} veces · última ${f.latest.amount}${f.latest.unit.split('#').first}',
                        en: '${f.count} times · last ${f.latest.amount}${f.latest.unit.split('#').first}',
                      ),
                    ),
                    trailing: FilledButton(
                      onPressed: () => _relog(f.latest),
                      child: Text(
                        _t(
                          context,
                          zh: '再记一次',
                          hant: '再記一次',
                          es: 'Registrar otra vez',
                          en: 'Log again',
                        ),
                      ),
                    ),
                  ),
                const Divider(),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _t(
                          context,
                          zh: '组合餐（固定搭配）',
                          hant: '組合餐（固定搭配）',
                          es: 'Combinaciones guardadas',
                          en: 'Saved combos',
                        ),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    OutlinedButton(
                      onPressed: _saveCombo,
                      child: Text(
                        _t(
                          context,
                          zh: '存今天为组合',
                          hant: '存今天為組合',
                          es: 'Guardar hoy como combinación',
                          en: 'Save today as combo',
                        ),
                      ),
                    ),
                  ],
                ),
                if (_combos.isEmpty)
                  Text(
                    _t(
                      context,
                      zh: '暂无组合。把今天的固定搭配存下来，下次一键记入。',
                      hant: '暫無組合。把今天的固定搭配存下來，下次一鍵記入。',
                      es: 'Sin combinaciones. Guarda la de hoy para registrarla de un toque.',
                      en: 'No combos yet. Save today’s usual meal for one-tap logging.',
                    ),
                  ),
                for (final (index, combo) in _combos.indexed)
                  ListTile(
                    title: Text('${combo['name']}'),
                    subtitle: Text(
                      _t(
                        context,
                        zh: '${(combo['items'] as List).length} 条',
                        hant: '${(combo['items'] as List).length} 條',
                        es: '${(combo['items'] as List).length} registros',
                        en: '${(combo['items'] as List).length} entries',
                      ),
                    ),
                    trailing: Wrap(
                      children: [
                        FilledButton(
                          onPressed: () => _useCombo(combo),
                          child: Text(
                            _t(
                              context,
                              zh: '记入今天',
                              hant: '記入今天',
                              es: 'Registrar hoy',
                              en: 'Log today',
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            setState(() => _combos.removeAt(index));
                            await _saveCombos();
                          },
                        ),
                      ],
                    ),
                  ),
                const Divider(),
                Text(
                  _t(
                    context,
                    zh: '趋势报告（实测）',
                    hant: '趨勢報告（實測）',
                    es: 'Tendencia (medido)',
                    en: 'Trend (measured)',
                  ),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final id in [
                      'energy',
                      'protein',
                      'fibre',
                      'calcium',
                      'potassium',
                      'vitaminC',
                      'sodium',
                    ])
                      ChoiceChip(
                        label: Text(
                          budgetNutrientName(
                            Localizations.localeOf(context),
                            id,
                          ),
                        ),
                        selected: _trendNutrient == id,
                        onSelected: (_) => setState(() => _trendNutrient = id),
                      ),
                    for (final d in [7, 30])
                      ChoiceChip(
                        label: Text(
                          _t(
                            context,
                            zh: '$d天',
                            hant: '$d天',
                            es: '$d días',
                            en: '$d days',
                          ),
                        ),
                        selected: _trendDays == d,
                        onSelected: (_) => setState(() => _trendDays = d),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 120,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final v in trend)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 1),
                            child: Container(
                              height: v == null || maxTrend == 0
                                  ? 2
                                  : 8 + 100 * (v / maxTrend),
                              color: v == null
                                  ? Theme.of(
                                      context,
                                    ).colorScheme.surfaceContainerHighest
                                  : Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Builder(
                  builder: (context) {
                    final recorded = trend.whereType<double>().toList();
                    final avg = recorded.isEmpty
                        ? null
                        : recorded.reduce((a, b) => a + b) / recorded.length;
                    // fix26.41 (row22): energy series follows the
                    // kJ preference and every series names its unit.
                    final useKj = EnergyDisplay.usesKj(context);
                    final unit = trendDisplayUnit(_trendNutrient, useKj: useKj);
                    String shown(double v) => trendDisplayValue(
                      v,
                      _trendNutrient,
                      useKj: useKj,
                    ).toStringAsFixed(0);
                    final series = trend
                        .map((v) => v == null ? '—' : shown(v))
                        .join(' / ');
                    final avgText = avg == null ? '—' : shown(avg);
                    final nutrientName = budgetNutrientName(
                      Localizations.localeOf(context),
                      _trendNutrient,
                    );
                    return Text(
                      _t(
                        context,
                        zh: '最近$_trendDays天 $nutrientName（$unit，实测，估算不混入；空柱=无记录）：$series\n日均 $avgText $unit（按有记录的 ${recorded.length} 天平均，空日不计入）',
                        hant:
                            '最近$_trendDays天 $nutrientName（$unit，實測，估算不混入；空柱=無記錄）：$series\n日均 $avgText $unit（按有記錄的 ${recorded.length} 天平均，空日不計入）',
                        es: 'Últimos $_trendDays días, $nutrientName ($unit, medido, sin estimaciones; vacío = sin registro): $series\nMedia diaria $avgText $unit (sobre ${recorded.length} días con registro)',
                        en: 'Last $_trendDays days, $nutrientName ($unit, measured, estimates excluded; blank = no record): $series\nDaily average $avgText $unit (over ${recorded.length} recorded days)',
                      ),
                    );
                  },
                ),
                const Divider(),
                Text(
                  _t(
                    context,
                    zh: '导出与纠错',
                    hant: '匯出與糾錯',
                    es: 'Exportar y corregir',
                    en: 'Export and corrections',
                  ),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    FilledButton(
                      onPressed: () => _exportCsv(download: true),
                      child: Text(
                        _t(
                          context,
                          zh: '下载 CSV',
                          hant: '下載 CSV',
                          es: 'Descargar CSV',
                          en: 'Download CSV',
                        ),
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () => _exportCsv(download: false),
                      child: Text(
                        _t(
                          context,
                          zh: '复制 CSV',
                          hant: '複製 CSV',
                          es: 'Copiar CSV',
                          en: 'Copy CSV',
                        ),
                      ),
                    ),
                    OutlinedButton(
                      onPressed: _correctionReport,
                      child: Text(
                        _t(
                          context,
                          zh: '食物库纠错',
                          hant: '食物庫糾錯',
                          es: 'Corregir base de alimentos',
                          en: 'Correct food library',
                        ),
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () {
                        // Replay the bubble guide on the main screen
                        // (merged with the old light onboarding).
                        Navigator.of(context).popUntil((r) => r.isFirst);
                        BubbleGuideReplay.request();
                      },
                      child: Text(
                        _t(
                          context,
                          zh: '新手引导',
                          hant: '新手引導',
                          es: 'Guía inicial',
                          en: 'Starter guide',
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(),
                Text(
                  _t(
                    context,
                    zh: '份量参考（没秤时估算）',
                    hant: '份量參考（沒秤時估算）',
                    es: 'Referencias de porción (sin báscula)',
                    en: 'Portion references (no scale)',
                  ),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                CaliberFold(
                  semanticsId: 'insights-caliber-fold',
                  child: Text(
                  _t(
                    context,
                    zh: '在食物详情数量区点份量参考即可填入，整条按估算标记，不进实测判定。',
                    hant: '在食物詳情數量區點份量參考即可填入，整條按估算標記，不進實測判定。',
                    es: 'En el detalle, toca una referencia para rellenar; se marca como estimación y no entra en el juicio medido.',
                    en: 'In food detail, tap a portion reference to fill it in; the entry is marked estimated and stays out of measured judgement.',
                  ),
                  ),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final p in portionReferences)
                      Chip(
                        label: Text(
                          p.labelFor(
                            Localizations.localeOf(context).languageCode,
                            traditional: isTraditionalChinese(
                              Localizations.localeOf(context),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const Divider(),
                CaliberFold(
                  semanticsId: 'insights-caliber-fold',
                  child: Text(
                  _t(
                    context,
                    zh: '健康同步：Apple Health / Health Connect 同步在原生版设置里；网页版无法同步，请手动记体重和活动，TDEE 按资料与活动量计算。',
                    hant:
                        '健康同步：Apple Health / Health Connect 同步在原生版設定裡；網頁版無法同步，請手動記體重和活動，TDEE 按資料與活動量計算。',
                    es: 'Salud: Apple Health / Health Connect se sincroniza en la app nativa; en web registra peso y actividad a mano.',
                    en: 'Health sync: Apple Health / Health Connect syncs in the native app; on web, log weight and activity manually.',
                  ),
                  ),
                ),
              ],
            ),
    );
  }
}
