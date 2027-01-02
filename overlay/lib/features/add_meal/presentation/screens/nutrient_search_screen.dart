import 'package:flutter/material.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/data/repository/intake_repository.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/log_tray.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/add_meal/util/nutrient_search.dart';
import 'package:opennutritracker/features/meal_detail/meal_detail_screen.dart';

/// Independent search-by-nutrient entry (GY 2026-12-27, BUILD-13):
/// type a nutrient name (zh/en/es), pick it, and foods rank by
/// nutrient density per 100 kcal with per-100g content on the
/// card. Library values are estimates, labelled. The supplement
/// tab ranks the user's own logged supplements by per-serving
/// content. Nutrients the library does not carry show an explicit
/// empty state instead of an invented ranking.
class NutrientSearchScreen extends StatefulWidget {
  final DateTime day;
  final IntakeTypeEntity intakeType;
  final bool usesImperialUnits;
  final LogTray? logTray;

  const NutrientSearchScreen({
    super.key,
    required this.day,
    required this.intakeType,
    required this.usesImperialUnits,
    this.logTray,
  });

  @override
  State<NutrientSearchScreen> createState() => _NutrientSearchScreenState();
}

class _NutrientSearchScreenState extends State<NutrientSearchScreen> {
  String _query = '';
  String? _selectedNutrientId;
  bool _supplementTab = false;
  List<IntakeEntity>? _supplementIntakes;

  String _t(Locale locale, String zh, String hant, String es, String en) =>
      uiText(locale, zh: zh, hant: hant, es: es, en: en);

  Future<void> _loadSupplements() async {
    if (_supplementIntakes != null) return;
    try {
      final all = await locator<IntakeRepository>().getAllIntakesDBO();
      final supplements = [
        for (final dbo in all)
          if (IntakeEntity.fromIntakeDBO(dbo).type ==
              IntakeTypeEntity.supplement)
            IntakeEntity.fromIntakeDBO(dbo),
      ];
      if (mounted) setState(() => _supplementIntakes = supplements);
    } catch (_) {
      if (mounted) setState(() => _supplementIntakes = const []);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final matches = searchNutrientsByName(_query);
    final selected = _selectedNutrientId;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _t(
            locale,
            '按营养素找食物',
            '按營養素找食物',
            'Buscar por nutriente',
            'Find by nutrient',
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimens.spacing16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: Dimens.spacing8),
              Semantics(
                identifier: 'nutrient-search-field',
                child: TextField(
                  decoration: InputDecoration(
                    hintText: _t(
                      locale,
                      '输入营养素名，如 钙 / calcium / calcio',
                      '輸入營養素名，如 鈣 / calcium / calcio',
                      'Nutriente, p. ej. calcio / calcium / 钙',
                      'Nutrient name, e.g. calcium / calcio / 钙',
                    ),
                    prefixIcon: const Icon(Icons.search_rounded),
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() {
                    _query = v;
                    _selectedNutrientId = null;
                  }),
                ),
              ),
              const SizedBox(height: Dimens.spacing12),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text(
                      _t(locale, '食物库', '食物庫', 'Alimentos', 'Food library'),
                    ),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text(
                      _t(
                        locale,
                        '我的补剂',
                        '我的補劑',
                        'Mis suplementos',
                        'My supplements',
                      ),
                    ),
                  ),
                ],
                selected: {_supplementTab},
                onSelectionChanged: (s) {
                  setState(() => _supplementTab = s.first);
                  if (_supplementTab) _loadSupplements();
                },
              ),
              const SizedBox(height: Dimens.spacing12),
              if (selected == null) ...[
                Text(
                  _t(
                    locale,
                    '选一个营养素（全营养素字典，中英西名都能搜）：',
                    '選一個營養素（全營養素字典，中英西名都能搜）：',
                    'Elige un nutriente (diccionario completo, zh/en/es):',
                    'Pick a nutrient (full dictionary, zh/en/es names):',
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: Dimens.spacing8),
                Expanded(
                  child: matches.isEmpty
                      ? Text(
                          _t(
                            locale,
                            '字典里没有这个营养素名，换个说法试试。',
                            '字典裡沒有這個營養素名，換個說法試試。',
                            'Ese nombre no está en el diccionario.',
                            'That name is not in the nutrient dictionary.',
                          ),
                        )
                      : ListView(
                          children: [
                            for (final e in matches)
                              ListTile(
                                dense: true,
                                title: Text(
                                  budgetNutrientName(locale, e.nutrientId),
                                ),
                                subtitle: Text(
                                  '${budgetNutrientName(const Locale('zh'), e.nutrientId)} · '
                                  '${budgetNutrientName(const Locale('en'), e.nutrientId)} · '
                                  '${budgetNutrientName(const Locale('es'), e.nutrientId)}',
                                ),
                                trailing: const Icon(
                                  Icons.chevron_right_rounded,
                                ),
                                onTap: () => setState(
                                  () => _selectedNutrientId = e.nutrientId,
                                ),
                              ),
                          ],
                        ),
                ),
              ] else ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        budgetNutrientName(locale, selected),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          setState(() => _selectedNutrientId = null),
                      child: Text(
                        _t(locale, '换营养素', '換營養素', 'Cambiar', 'Change'),
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: _supplementTab
                      ? _supplementResults(locale, selected)
                      : _libraryResults(locale, selected),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _libraryResults(Locale locale, String nutrientId) {
    final rows = libraryFoodsByNutrientDensity(nutrientId);
    final unit = nutrientUnit(nutrientId);
    if (rows.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: Dimens.spacing16),
        child: Text(
          _t(
            locale,
            '本地食物库（387条，Ciqual 2025/USDA 逐营养素）暂无「${budgetNutrientName(locale, nutrientId)}」数据：'
                '添加糖、硒、碘、叶酸、咖啡因、酒精和污染物等不做估算，不编排名。'
                '可以改用补剂页看自己的补剂，或在食物详情里看标签实测值。',
            '本地食物庫（387條，Ciqual 2025/USDA 逐營養素）暫無「${budgetNutrientName(locale, nutrientId)}」資料：'
                '添加糖、硒、碘、葉酸、咖啡因、酒精和污染物等不做估算，不編排名。'
                '可以改用補劑頁看自己的補劑，或在食物詳情裡看標籤實測值。',
            'La biblioteca local (387 alimentos, Ciqual 2025/USDA por nutriente) no tiene datos de '
                '${budgetNutrientName(locale, nutrientId)}: azúcares añadidos, selenio, yodo, '
                'folato, cafeína, alcohol y contaminantes no se estiman.',
            'The local library (387 foods, Ciqual 2025/USDA per nutrient) has no '
                '${budgetNutrientName(locale, nutrientId)} data: added sugars, selenium, iodine, '
                'folate, caffeine, alcohol and contaminants are not estimated.',
          ),
        ),
      );
    }
    String fmt(double v) =>
        v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _t(
            locale,
            '按每100kcal含量（密度）排序，卡上是每100g含量；库内值是估算（USDA典型值），不进实测判定。',
            '按每100kcal含量（密度）排序，卡上是每100g含量；庫內值是估算（USDA典型值），不進實測判定。',
            'Ordenado por contenido por 100 kcal; la tarjeta muestra por 100 g. Valores estimados (USDA).',
            'Ranked by content per 100 kcal; cards show per 100 g. Library values are estimates (USDA typical).',
          ),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: Dimens.spacing8),
        Expanded(
          child: ListView.builder(
            itemCount: rows.length,
            itemBuilder: (context, i) {
              final row = rows[i];
              final name = switch (locale.languageCode) {
                'es' => row.entry.nameEs,
                'zh' => row.entry.nameZh,
                _ => row.entry.nameEn,
              };
              return ListTile(
                dense: true,
                leading: Text('${i + 1}'),
                title: Text(name),
                subtitle: Text(
                  '${row.entry.nameZh} · ${row.entry.usdaDescription}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Text(
                  '${fmt(row.per100g)}$unit/100g\n'
                  '${fmt(row.per100Kcal)}$unit/100kcal（${_t(locale, '估算', '估算', 'estimado', 'est.')}）',
                  textAlign: TextAlign.right,
                ),
                // Food rows log under the parent meal the user
                // entered from (fix20 R045): hardcoding snack here
                // sent e.g. a lunch density-search pick to 零食 on
                // the detail/direct-add path.
                onTap: () => _openMeal(
                  mealFromFoodLibraryEntry(row.entry, locale: locale),
                  widget.intakeType,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _supplementResults(Locale locale, String nutrientId) {
    final intakes = _supplementIntakes;
    if (intakes == null) {
      _loadSupplements();
      return const Center(child: CircularProgressIndicator());
    }
    // Distinct supplements by name, latest serving size wins;
    // rank by per-serving content of the nutrient.
    final byName = <String, IntakeEntity>{};
    for (final intake in intakes) {
      final name = (intake.meal.name ?? '').trim();
      if (name.isEmpty) continue;
      final existing = byName[name];
      if (existing == null || intake.dateTime.isAfter(existing.dateTime)) {
        byName[name] = intake;
      }
    }
    final rows = <({IntakeEntity intake, double perServing, bool estimated})>[];
    for (final intake in byName.values) {
      final values = nutrientValuesFromEntity(intake.meal.nutriments);
      final per100 = values[nutrientId];
      if (per100 == null || !per100.isFinite || per100 <= 0) continue;
      rows.add((
        intake: intake,
        perServing: per100 * intake.amount / 100.0,
        estimated: intake.meal.nutriments.isEstimated(nutrientId),
      ));
    }
    rows.sort((a, b) => b.perServing.compareTo(a.perServing));
    final unit = nutrientUnit(nutrientId);
    if (rows.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: Dimens.spacing16),
        child: Text(
          _t(
            locale,
            '你记录过的补剂里没有含「${budgetNutrientName(locale, nutrientId)}」的（或没填含量）。',
            '你記錄過的補劑裡沒有含「${budgetNutrientName(locale, nutrientId)}」的（或沒填含量）。',
            'Ninguno de tus suplementos registrados contiene ${budgetNutrientName(locale, nutrientId)}.',
            'None of your logged supplements contain ${budgetNutrientName(locale, nutrientId)}.',
          ),
        ),
      );
    }
    String fmt(double v) =>
        v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _t(
            locale,
            '按每份含量排序（份量取你最近一次记录的量）。',
            '按每份含量排序（份量取你最近一次記錄的量）。',
            'Ordenado por contenido por ración (tu última ración registrada).',
            'Ranked by per-serving content (your most recent logged serving).',
          ),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: Dimens.spacing8),
        Expanded(
          child: ListView.builder(
            itemCount: rows.length,
            itemBuilder: (context, i) {
              final row = rows[i];
              return ListTile(
                dense: true,
                leading: Text('${i + 1}'),
                title: Text(row.intake.meal.name ?? ''),
                subtitle: Text(
                  '${fmt(row.intake.amount)}g/${_t(locale, '份', '份', 'ración', 'serving')}',
                ),
                trailing: Text(
                  '${fmt(row.perServing)}$unit/${_t(locale, '份', '份', 'ración', 'serving')}'
                  '${row.estimated ? '（${_t(locale, '估算', '估算', 'estimado', 'est.')}）' : ''}',
                ),
                onTap: () =>
                    _openMeal(row.intake.meal, IntakeTypeEntity.supplement),
              );
            },
          ),
        ),
      ],
    );
  }

  /// [type] is decided by the row: food-library rows pass the
  /// parent meal ([widget.intakeType], all five sections), the
  /// supplement tab passes [IntakeTypeEntity.supplement] because
  /// the item itself is a supplement. Day and tray ride along
  /// unchanged, so detail/direct-add lands in the same section
  /// and day the tray path already logged under (fix20 R045).
  void _openMeal(MealEntity meal, IntakeTypeEntity type) {
    Navigator.of(context).pushNamed(
      NavigationOptions.mealDetailRoute,
      arguments: MealDetailScreenArguments(
        meal,
        type,
        widget.day,
        widget.usesImperialUnits,
        logTray: widget.logTray,
      ),
    );
  }
}
