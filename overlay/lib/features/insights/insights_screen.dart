import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:opennutritracker/core/data/dbo/intake_dbo.dart';
import 'package:opennutritracker/core/data/repository/intake_repository.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/calendar_day_bloc.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/diary_bloc.dart';
import 'package:opennutritracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:opennutritracker/features/insights/borrowed_logic.dart';
import 'package:opennutritracker/features/meal_detail/presentation/bloc/meal_detail_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Borrowed-features hub (GY 2026-12-21): frequent foods one-tap
/// re-log, combo meals, 7/30-day trends, CSV export, food-library
/// correction report, portion references, light onboarding.
/// Native health sync already exists upstream (settings); on web
/// it is unavailable and manual weight/activity entry is the path.
class InsightsScreen extends StatefulWidget {
  /// Land directly on the combo-meals section (add-meal screen's
  /// 常吃组合 entry, GY 2026-12-25) instead of the top of the page.
  final bool scrollToCombos;
  const InsightsScreen({super.key, this.scrollToCombos = false});
  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  List<IntakeEntity> _intakes = [];
  bool _loading = true;
  String _trendNutrient = 'energy';
  int _trendDays = 7;
  List<Map<String, dynamic>> _combos = [];
  final _comboSectionKey = GlobalKey();
  bool _scrolledToCombos = false;

  static const _comboKey = 'combo_meals_v1';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final dbos = await locator<IntakeRepository>().getAllIntakesDBO();
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_comboKey);
    if (!mounted) return;
    setState(() {
      _intakes = dbos.map(IntakeEntity.fromIntakeDBO).toList();
      _combos = raw == null
          ? []
          : (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      _loading = false;
    });
    if (widget.scrollToCombos && !_scrolledToCombos) {
      _scrolledToCombos = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = _comboSectionKey.currentContext;
        if (target != null) {
          Scrollable.ensureVisible(target, alignment: 0.05);
        }
      });
    }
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
    await locator<MealDetailBloc>().addIntake(
      context,
      intake.unit,
      intake.amount.toString(),
      intake.type,
      intake.meal,
      DateTime.now(),
    );
    _refresh();
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('已再记：${intake.meal.name ?? ''}')));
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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('今天还没有记录，先记一餐再存组合')));
      return;
    }
    final controller = TextEditingController(text: '我的固定搭配');
    final name = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('存为组合餐'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('将今天 ${todayItems.length} 条记录存为组合，量和估算标记原样保留。'),
            TextField(
              controller: controller,
              decoration: const InputDecoration(labelText: '组合名称'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, controller.text.trim()),
            child: const Text('保存'),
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
    for (final item in items) {
      final intake = IntakeEntity.fromIntakeDBO(IntakeDBO.fromJson(item));
      if (!mounted) return;
      await locator<MealDetailBloc>().addIntake(
        context,
        intake.unit,
        intake.amount.toString(),
        intake.type,
        intake.meal,
        DateTime.now(),
      );
    }
    _refresh();
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('组合「${combo['name']}」已记入今天')));
      _load();
    }
  }

  Future<void> _exportCsv({required bool download}) async {
    final csv = intakesToCsv(_intakes);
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
          SnackBar(content: Text(result == null ? '已取消导出' : 'CSV 已保存：$name')),
        );
      }
    } else {
      await Clipboard.setData(ClipboardData(text: csv));
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('CSV 已复制')));
      }
    }
  }

  Future<void> _correctionReport() async {
    final food = TextEditingController();
    final nutrient = TextEditingController();
    final current = TextEditingController();
    final suggested = TextEditingController();
    final source = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('食物库纠错报告'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('无后台：生成报告文本后复制，发到群组或 GitHub Issues；核对后修正食物库并标注来源。'),
              TextField(
                controller: food,
                decoration: const InputDecoration(labelText: '食物'),
              ),
              TextField(
                controller: nutrient,
                decoration: const InputDecoration(labelText: '营养素'),
              ),
              TextField(
                controller: current,
                decoration: const InputDecoration(labelText: '当前值（每100g）'),
              ),
              TextField(
                controller: suggested,
                decoration: const InputDecoration(labelText: '建议值（每100g）'),
              ),
              TextField(
                controller: source,
                decoration: const InputDecoration(labelText: '依据来源'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('生成并复制'),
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
    );
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('纠错报告已复制，可粘贴发送')));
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
    );
    final maxTrend = trend.whereType<double>().fold(
      0.0,
      (a, b) => a > b ? a : b,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('常用 · 趋势 · 导出')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  '常用食物（一键再记）',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (frequent.isEmpty) const Text('还没有记录，记几餐后这里会出现常用食物。'),
                for (final f in frequent)
                  ListTile(
                    title: Text(f.latest.meal.name ?? '（未命名）'),
                    subtitle: Text(
                      '记过 ${f.count} 次 · 上次 ${f.latest.amount}${f.latest.unit.split('#').first}',
                    ),
                    trailing: FilledButton(
                      onPressed: () => _relog(f.latest),
                      child: const Text('再记一次'),
                    ),
                  ),
                const Divider(),
                Row(
                  key: _comboSectionKey,
                  children: [
                    Expanded(
                      child: Text(
                        '组合餐（固定搭配）',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    OutlinedButton(
                      onPressed: _saveCombo,
                      child: const Text('存今天为组合'),
                    ),
                  ],
                ),
                if (_combos.isEmpty) const Text('暂无组合。把今天的固定搭配存下来，下次一键记入。'),
                for (final (index, combo) in _combos.indexed)
                  ListTile(
                    title: Text('${combo['name']}'),
                    subtitle: Text('${(combo['items'] as List).length} 条'),
                    trailing: Wrap(
                      children: [
                        FilledButton(
                          onPressed: () => _useCombo(combo),
                          child: const Text('记入今天'),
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
                  '趋势报告（实测）',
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
                        label: Text(budgetNutrientNamesZh[id] ?? id),
                        selected: _trendNutrient == id,
                        onSelected: (_) => setState(() => _trendNutrient = id),
                      ),
                    for (final d in [7, 30])
                      ChoiceChip(
                        label: Text('$d天'),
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
                Text(
                  '最近$_trendDays天 ${budgetNutrientNamesZh[_trendNutrient]}（实测，估算不混入；空柱=无记录）：'
                  '${trend.map((v) => v == null ? '—' : v.toStringAsFixed(0)).join(' / ')}',
                ),
                const Divider(),
                Text('导出与纠错', style: Theme.of(context).textTheme.titleMedium),
                Wrap(
                  spacing: 8,
                  children: [
                    FilledButton(
                      onPressed: () => _exportCsv(download: true),
                      child: const Text('下载 CSV'),
                    ),
                    OutlinedButton(
                      onPressed: () => _exportCsv(download: false),
                      child: const Text('复制 CSV'),
                    ),
                    OutlinedButton(
                      onPressed: _correctionReport,
                      child: const Text('食物库纠错'),
                    ),
                    OutlinedButton(
                      onPressed: () => showLightOnboarding(context),
                      child: const Text('新手引导'),
                    ),
                  ],
                ),
                const Divider(),
                Text(
                  '份量参考（没秤时估算）',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Text('在食物详情数量区点份量参考即可填入，整条按估算标记，不进实测判定。'),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final p in portionReferences)
                      Chip(label: Text(p.label)),
                  ],
                ),
                const Divider(),
                const Text(
                  '健康同步：Apple Health / Health Connect 同步在原生版设置里；'
                  '网页版无法同步，请手动记体重和活动，TDEE 按资料与活动量计算。',
                ),
              ],
            ),
    );
  }
}

/// Light onboarding: first meal in under 3 minutes, skippable,
/// never blocks existing users or data.
Future<void> showLightOnboarding(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('3 分钟记完第一餐'),
      content: const SingleChildScrollView(
        child: Text(
          '1. 点底部「+」选餐次（早/午/晚/加餐/补剂）。\n'
          '2. 搜食物名（中/西/英都可以），或扫条码，或粘贴标签照片识别的文本。\n'
          '3. 填量：有秤填克数，没秤用份量参考（一拳米饭≈200g），估算会自动标记。\n'
          '4. 保存后在日记页看 1–7 级预算面板：实测和估算分开显示，点行可看来源。\n'
          '5. 明天吃一样：日记页每餐下「复制昨日此餐」，或在「常用」里一键再记。',
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text('跳过')),
        FilledButton(
          onPressed: () => Navigator.pop(c),
          child: const Text('开始记录'),
        ),
      ],
    ),
  );
}

/// Show onboarding once for a brand-new user (no intakes yet).
Future<void> maybeShowLightOnboarding(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool('light_onboarding_seen') ?? false) return;
  final dbos = await locator<IntakeRepository>().getAllIntakesDBO();
  await prefs.setBool('light_onboarding_seen', true);
  if (dbos.isNotEmpty || !context.mounted) return;
  await showLightOnboarding(context);
}
