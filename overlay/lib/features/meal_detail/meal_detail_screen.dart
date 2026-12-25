import 'package:cached_network_image/cached_network_image.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:logging/logging.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/presentation/widgets/meal_value_unit_text.dart';
import 'package:opennutritracker/core/presentation/widgets/image_full_screen.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/demo/unsplash_attribution.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/features/add_meal/presentation/log_tray.dart';
import 'package:opennutritracker/features/add_meal/presentation/screens/paste_nutrition_label_screen.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/add_meal/util/nutrient_plausibility.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/favourite_toggle_button.dart';
import 'package:opennutritracker/features/edit_meal/presentation/edit_meal_screen.dart';
import 'package:opennutritracker/features/meal_detail/presentation/bloc/meal_detail_bloc.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/daily_kcal_overview.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/meal_detail_bottom_sheet.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/meal_detail_nutriments_table.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/meal_info_button.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/meal_placeholder.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/off_disclaimer.dart';
import 'package:opennutritracker/core/utils/off_const.dart';
import 'package:opennutritracker/features/add_meal/data/dto/sp/sp_const.dart';

class MealDetailScreen extends StatefulWidget {
  const MealDetailScreen({super.key});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  static const String _initialQuantityMetric = '100';
  static const String _initialQuantityImperial = '1';

  final log = Logger('ItemDetailScreen');

  late MealDetailBloc _mealDetailBloc;
  final _scrollController = ScrollController();

  late MealEntity meal;
  late DateTime _day;
  late IntakeTypeEntity intakeTypeEntity;

  final quantityTextController = TextEditingController();
  late bool _usesImperialUnits;
  LogTray? _logTray;
  bool _showMicronutrients = false;
  // #1126: preloaded from `ConfigEntity.defaultToRawFoodUnits`. False keeps
  // the pre-existing "serving wins whenever one exists" default; true
  // steers `_applyInitialSelection` to grams/oz (or ml/fl oz) instead.
  bool _defaultToRawFoodUnits = false;

  String _initialUnit = "";
  String _initialQuantity = "";

  // Set on the first didChangeDependencies pass, which is the only one that
  // reads the route arguments and requests hydration (see there).
  bool _argumentsRead = false;
  bool _userChangedSelection = false;

  /// True while `_applyInitialSelection` is running. The bottom sheet's
  /// text-change listener echoes every write to `quantityTextController`
  /// back through [onQuantityOrUnitChanged], including the ones this
  /// method makes itself, and its `widget.selectedUnit` is the last
  /// rendered value — not the unit we're currently switching to. Without
  /// this guard the echo would (a) dispatch a stale-unit UpdateKcalEvent
  /// on top of the explicit one below, (b) flip [_userChangedSelection]
  /// to true although nobody touched anything, and (c) call
  /// `_scrollToCalorieText` on open — enough scroll to collapse the app
  /// bar and push the product image out of view.
  bool _applyingInitialSelection = false;

  // Scroll distance from expandedHeight down to the collapsed SliverAppBar
  // (toolbar + bottom bar): 268-124 with the DailyKcalOverview bottom bar,
  // 200-56 without it — always 144 either way, so no need to key it off
  // dayKcalGoal.

  @override
  void initState() {
    _mealDetailBloc = locator<MealDetailBloc>();
    _loadDetailPreferences();
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    quantityTextController.dispose();
    super.dispose();
  }

  Future<void> _loadDetailPreferences() async {
    final config = await locator<GetConfigUsecase>().getConfig();
    if (!mounted) return;
    final wasSelectionInitialised = _initialUnit != "";
    setState(() {
      _showMicronutrients = config.showMicronutrients;
      _defaultToRawFoodUnits = config.defaultToRawFoodUnits;
    });
    // #1126: the config read is async, so `_applyInitialSelection` may have
    // already run with the fallback default of "prefer serving". Re-pick
    // if the user hasn't touched selection yet, so opting into raw units
    // still switches the very first render's dropdown to grams/oz.
    if (wasSelectionInitialised &&
        _defaultToRawFoodUnits &&
        !_userChangedSelection) {
      _initialUnit = "";
      _initialQuantity = "";
      _applyInitialSelection();
    }
  }

  @override
  void didChangeDependencies() {
    // `ModalRoute.of` re-runs this whenever a route is pushed over or popped
    // off this screen — the unit dropdown's own menu included — so the
    // arguments are read once. Re-reading `meal` on every pass handed the
    // thin search hit back to the sheet the moment the dropdown opened,
    // after hydration had already swapped in the full record: the serving
    // entry the user then tapped was no longer in the rebuilt list and the
    // button went blank (#1216).
    if (!_argumentsRead) {
      final args =
          ModalRoute.of(context)?.settings.arguments
              as MealDetailScreenArguments;
      meal = args.mealEntity;
      _day = args.day;
      intakeTypeEntity = args.intakeTypeEntity;
      _usesImperialUnits = args.usesImperialUnits;
      _logTray = args.logTray;
      _argumentsRead = true;

      // Thin OFF search results get hydrated to the full product record
      // (serving fields + micronutrients) once, in the background; the
      // listener in build() swaps the displayed meal in when it arrives.
      _mealDetailBloc.add(HydrateMealEvent(meal));
    }

    _mealDetailBloc.add(LoadDailyTotalsEvent(_day));

    _applyInitialSelection();

    super.didChangeDependencies();
  }

  /// Pick the default unit and quantity from the meal's shape. Serving-based
  /// meals default to 1 serving; otherwise to 100 g/ml (or 1 oz/fl oz in
  /// imperial). Guarded so it only runs while the user hasn't chosen yet, and
  /// re-run after hydration reveals serving values.
  void _applyInitialSelection() {
    // #1126: when the user has opted into raw units in Settings, the
    // scalable-serving branch is skipped so grams/oz (or ml/fl oz)
    // becomes the very first render's default. `hasScalableServing`
    // stays the classifier — a record with no parseable serving still
    // falls through to weight/volume the same way it always did.
    // Whole eggs default to pieces (feedback 31), even without
    // serving data (1 piece = about 50 g in the converter).
    final isEggPiece =
        isWholeEggFoodName(meal.name) && meal.servingQuantity != 1;
    final preferServing =
        (meal.scalableServingQuantity != null || isEggPiece) &&
        !_defaultToRawFoodUnits;

    _applyingInitialSelection = true;
    try {
      if (_initialUnit == "") {
        // `scalableServingQuantity`, not `hasServingValues` (#629): the latter
        // is true for a record whose serving is unparseable text, and nothing
        // can scale those — they defaulted to "1 serving" and logged 1 g.
        if (preferServing) {
          _initialUnit = isEggPiece
              ? UnitDropdownItem.piece.toString()
              : UnitDropdownItem.serving.toString();
        } else if (meal.isLiquid) {
          _initialUnit = _usesImperialUnits
              ? UnitDropdownItem.flOz.toString()
              : UnitDropdownItem.ml.toString();
        } else if (meal.isSolid) {
          _initialUnit = _usesImperialUnits
              ? UnitDropdownItem.oz.toString()
              : UnitDropdownItem.g.toString();
        } else {
          _initialUnit = UnitDropdownItem.gml.toString();
        }
        _mealDetailBloc.add(
          UpdateKcalEvent(meal: meal, selectedUnit: _initialUnit),
        );
      }

      if (_initialQuantity == "") {
        // Gated the same way as the unit above, so a bare "1" can never end
        // up beside a weight unit.
        if (preferServing) {
          _initialQuantity = "1";
          quantityTextController.text = "1";
        } else if (_usesImperialUnits) {
          _initialQuantity = _initialQuantityImperial;
          quantityTextController.text = _initialQuantityImperial;
        } else {
          _initialQuantity = _initialQuantityMetric;
          quantityTextController.text = _initialQuantityMetric;
        }
        // The unit rides along, not just the quantity: on the re-pick after
        // hydration the bottom sheet is already listening to the controller,
        // and the write above echoes back through onQuantityOrUnitChanged
        // with the unit the sheet last rendered (#1216). That echo is also
        // what `_applyingInitialSelection` makes `onQuantityOrUnitChanged`
        // ignore, so neither the stale unit nor the phantom
        // `_userChangedSelection` flip nor the scroll reaches the screen.
        _mealDetailBloc.add(
          UpdateKcalEvent(
            meal: meal,
            totalQuantity: quantityTextController.text,
            selectedUnit: _initialUnit,
          ),
        );
      }
    } finally {
      _applyingInitialSelection = false;
    }
  }

  /// Apply the hydrated full product to the screen. If the user hasn't touched
  /// the quantity/unit yet, re-pick the defaults (so serving becomes the
  /// default now that serving data exists); otherwise just recompute totals
  /// against the fuller nutriments while keeping the user's selection.
  void _onMealHydrated(MealEntity full) {
    setState(() => meal = full);
    if (_userChangedSelection) {
      _mealDetailBloc.add(
        UpdateKcalEvent(
          meal: meal,
          totalQuantity: quantityTextController.text,
          selectedUnit: _mealDetailBloc.state.selectedUnit,
        ),
      );
    } else {
      _initialUnit = "";
      _initialQuantity = "";
      _applyInitialSelection();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MealDetailBloc, MealDetailState>(
      bloc: _mealDetailBloc,
      listenWhen: (prev, curr) =>
          curr.hydratedMeal != null && curr.hydratedMeal != prev.hydratedMeal,
      listener: (context, state) => _onMealHydrated(state.hydratedMeal!),
      child: BlocBuilder<MealDetailBloc, MealDetailState>(
        bloc: _mealDetailBloc,
        builder: (context, state) {
          if (state is! MealDetailInitial) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          // Single-page layout (batch 1): portion controls scroll in
          // the body, only the fixed-height action bar stays pinned.
          // No persistent bottomSheet drawer covering the table.
          return MealDetailBottomSheet(
            product: meal,
            day: _day,
            intakeTypeEntity: intakeTypeEntity,
            selectedUnit: state.selectedUnit,
            usesImperialUnits: _usesImperialUnits,
            mealDetailBloc: _mealDetailBloc,
            quantityTextController: quantityTextController,
            onQuantityOrUnitChanged: onQuantityOrUnitChanged,
            logTray: _logTray,
            builder: (context, portionSection, actionBar) => Scaffold(
              backgroundColor:
                  (Theme.of(context).brightness == Brightness.dark
                          ? AppPalette.dark
                          : AppPalette.light)
                      .canvas,
              appBar: _buildAppBar(context, state),
              body: _getLoadedContent(context, state, portionSection),
              bottomNavigationBar: actionBar,
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    MealDetailInitial state,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    return AppBar(
      backgroundColor: palette.surface,
      surfaceTintColor: Colors.transparent,
      title: Text(
        meal.name ?? '',
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      bottom: state.dayKcalGoal > 0
          ? PreferredSize(
              preferredSize: const Size.fromHeight(68),
              child: DailyKcalOverview(
                dayKcalConsumed: state.dayKcalConsumed,
                dayKcalGoal: state.dayKcalGoal,
                currentSelectionKcal: state.totalKcal,
              ),
            )
          : null,
      actions: [
        FavouriteToggleButton(
          meal: meal,
          semanticsIdentifier: 'meal-detail-favourite',
        ),
        Semantics(
          identifier: 'meal-detail-edit',
          child: IconButton(
            onPressed: () {
              Navigator.of(context).pushNamed(
                NavigationOptions.editMealRoute,
                arguments: EditMealScreenArguments(
                  _day,
                  meal,
                  intakeTypeEntity,
                  _usesImperialUnits,
                  logTray: _logTray,
                ),
              );
            },
            icon: const Icon(Icons.edit_rounded),
          ),
        ),
      ],
    );
  }

  /// Source / estimate / completeness tags, kept out of the title
  /// (GY screenshot: 「本地食物库·plátano（估算）100g」混在标题里）.
  List<String> _sourceTags() {
    final tags = <String>[];
    final code = meal.code ?? '';
    final backendLabel = SPConst.foodSourceShortNames[meal.backendSource];
    if (code.startsWith('library:')) {
      tags.add('本地食物库');
      // brands carries 「本地食物库·<es name>（估算）」; the Spanish
      // name stays visible as its own tag, not in the title.
      final brands = meal.brands ?? '';
      final es = brands
          .replaceFirst('本地食物库·', '')
          .replaceAll('（估算）', '')
          .trim();
      if (es.isNotEmpty && es != brands) tags.add(es);
    } else if (backendLabel != null) {
      tags.add(backendLabel);
    } else if (meal.source == MealSourceEntity.off) {
      tags.add(OFFConst.offSourceName);
    } else if (meal.source == MealSourceEntity.recipe) {
      tags.add('食谱');
    } else if (meal.source == MealSourceEntity.custom) {
      tags.add('我的');
    }
    if (meal.brands != null &&
        meal.brands!.trim().isNotEmpty &&
        !code.startsWith('library:')) {
      tags.add(meal.brands!.trim());
    }
    final estimated = meal.nutriments.estimatedNutrientIds ?? const [];
    if (estimated.isNotEmpty) tags.add('含估算值');
    // Completeness: filled nutrient fields, display only.
    final n = meal.nutriments;
    final filled =
        <double?>[
          n.energyKcal100,
          n.carbohydrates100,
          n.fat100,
          n.proteins100,
          n.sugars100,
          n.saturatedFat100,
          n.fiber100,
          n.sodium100,
          n.potassium100,
          n.magnesium100,
          n.calcium100,
          n.iron100,
          n.zinc100,
          n.phosphorus100,
          n.vitaminA100,
          n.vitaminC100,
          n.vitaminD100,
          n.vitaminB6100,
          n.vitaminB12100,
          n.niacin100,
        ].where((v) => v != null).length +
        (n.extraNutrients100?.length ?? 0);
    tags.add('已填 $filled 项营养素');
    return tags;
  }

  Widget _getLoadedContent(
    BuildContext context,
    MealDetailInitial state,
    Widget portionSection,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    final totalQuantity = double.tryParse(state.totalQuantityConverted) ?? 0;
    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        SliverList(
          delegate: SliverChildListDelegate([
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Title (small) + thumbnail; source tags on their
                  // own line below.
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: GestureDetector(
                          child: Hero(
                            tag: ImageFullScreen.fullScreenHeroTag,
                            child: CachedNetworkImage(
                              width: 72,
                              height: 72,
                              cacheManager: locator<CacheManager>(),
                              imageUrl: meal.mainImageUrl ?? "",
                              fit: BoxFit.cover,
                              placeholder: (context, string) =>
                                  const MealPlaceholder(),
                              errorWidget: (context, url, error) =>
                                  const MealPlaceholder(),
                            ),
                          ),
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              NavigationOptions.imageFullScreenRoute,
                              arguments: ImageFullScreenArguments(
                                meal.mainImageUrl ?? "",
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: Dimens.spacing12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              meal.name ?? '',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: Dimens.spacing4),
                            Wrap(
                              spacing: Dimens.spacing8,
                              runSpacing: Dimens.spacing4,
                              children: [
                                for (final tag in _sourceTags())
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: Dimens.spacing8,
                                      vertical: Dimens.spacing4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: palette.surfaceMuted,
                                      borderRadius: Dimens.borderRadiusS,
                                    ),
                                    child: Text(
                                      tag,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: palette.textMuted,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  UnsplashCreditLine(imageUrl: meal.mainImageUrl),
                  const SizedBox(height: Dimens.spacing16),
                  // All-empty entry (feedback 30): warned before adding.
                  if (mealHasNoNutritionData(meal))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        '⚠ 这条没有营养数据（能量和三大营养素全是 0），'
                        '直接添加会记成 0。建议返回改选本地食物库的完整条目，'
                        '或点右上角编辑补全后再添加。',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  // Portion controls, in the scroll (was the drawer).
                  portionSection,
                  const SizedBox(height: Dimens.spacing16),
                  // Energy ring + macro grams, recomputed live from
                  // the same bloc totals as the table below.
                  _EnergyRingSection(
                    meal: meal,
                    totalKcal: state.totalKcal,
                    totalCarbs: state.totalCarbs,
                    totalFat: state.totalFat,
                    totalProtein: state.totalProtein,
                    totalQuantityBase: totalQuantity,
                  ),
                  Row(
                    children: [
                      MealValueUnitText(
                        value: totalQuantity,
                        meal: meal,
                        displayUnit:
                            state.selectedUnit ==
                                UnitDropdownItem.serving.toString()
                            ? meal.servingUnit
                            : state.selectedUnit,
                        usesImperialUnits: _usesImperialUnits,
                        textStyle: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: palette.textMuted),
                        prefix: '本次份量 ',
                      ),
                      Text(
                        ' · 基准每100${meal.isLiquid ? 'ml' : 'g'}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: palette.textMuted,
                        ),
                      ),
                    ],
                  ),
                  for (final violation in impossiblePer100Violations(
                    meal.nutriments,
                  ))
                    Padding(
                      padding: const EdgeInsets.only(top: Dimens.spacing8),
                      child: Text(
                        violation,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.red,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  const SizedBox(height: Dimens.spacing16),
                  Semantics(
                    identifier: 'meal-detail-supplement-nutrients',
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PasteNutritionLabelScreen(
                              initialMeal: meal,
                              day: _day,
                              intakeTypeEntity: intakeTypeEntity,
                              usesImperialUnits: _usesImperialUnits,
                              logTray: _logTray,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit_note_rounded),
                      label: const Text('补充/修正营养素（存为自定义，下次扫码优先）'),
                    ),
                  ),
                  const SizedBox(height: Dimens.spacing24),
                  Divider(color: palette.border, height: Dimens.hairline),
                  const SizedBox(height: Dimens.spacing24),
                  if (state.isHydrating)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 16.0),
                      child: LinearProgressIndicator(minHeight: 2),
                    ),
                  MealDetailNutrimentsTable(
                    product: meal,
                    usesImperialUnits: _usesImperialUnits,
                    servingQuantity: meal.servingQuantity,
                    servingUnit: meal.servingUnit,
                    showMicronutrients: _showMicronutrients,
                    selectedAmountBase: totalQuantity,
                  ),
                  const SizedBox(height: 32.0),
                  MealInfoButton(
                    url: meal.url,
                    source: meal.source,
                    backendSource: meal.backendSource,
                  ),
                  meal.source == MealSourceEntity.off
                      ? const Column(
                          children: [SizedBox(height: 32), OffDisclaimer()],
                        )
                      : const SizedBox(),
                  const SizedBox(height: Dimens.spacing24),
                ],
              ),
            ),
          ]),
        ),
      ],
    );
  }

  void onQuantityOrUnitChanged(String? quantityString, String? unit) {
    if (quantityString == null || unit == null) {
      return;
    }
    if (_applyingInitialSelection) {
      // Echo from `_applyInitialSelection`'s own controller.text write;
      // that method dispatches an authoritative UpdateKcalEvent itself.
      // Treating this as a user edit would collapse the app bar on open
      // via `_scrollToCalorieText` and record a phantom selection.
      return;
    }
    _userChangedSelection = true;
    _mealDetailBloc.add(
      UpdateKcalEvent(
        meal: meal,
        totalQuantity: quantityString,
        selectedUnit: unit,
      ),
    );
  }
}

/// Energy ring, four segments by energy share (GY 2026-12-25):
/// protein 4 kcal/g, net carbs 4, dietary fibre 2, fat 9. Net carbs
/// + fibre = total carbs, readable as such. A missing macro means
/// no ring at all — never invent a segment; missing fibre alone
/// drops just its segment and net carbs reads as total carbs.
/// Grams and centre kcal recompute with quantity/spec; the shares
/// do not move.
class _EnergyRingSection extends StatelessWidget {
  final MealEntity meal;
  final double totalKcal;
  final double totalCarbs;
  final double totalFat;
  final double totalProtein;
  final double totalQuantityBase;

  const _EnergyRingSection({
    required this.meal,
    required this.totalKcal,
    required this.totalCarbs,
    required this.totalFat,
    required this.totalProtein,
    required this.totalQuantityBase,
  });

  @override
  Widget build(BuildContext context) {
    final n = meal.nutriments;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    final fibre = n.fiber100 == null
        ? null
        : totalQuantityBase * n.fiber100! / 100;
    final missingMacro =
        n.proteins100 == null || n.carbohydrates100 == null || n.fat100 == null;
    final netCarbs = fibre == null
        ? totalCarbs
        : (totalCarbs - fibre).clamp(0.0, double.infinity);
    final segments = <({String label, double grams, double kcal, Color color})>[
      (
        label: '蛋白质',
        grams: totalProtein,
        kcal: totalProtein * 4,
        color: palette.protein,
      ),
      (label: '净碳水', grams: netCarbs, kcal: netCarbs * 4, color: palette.carbs),
      if (fibre != null)
        (label: '膳食纤维', grams: fibre, kcal: fibre * 2, color: palette.accent),
      (label: '脂肪', grams: totalFat, kcal: totalFat * 9, color: palette.fat),
    ];
    final segmentKcal = segments.fold(0.0, (sum, s) => sum + s.kcal);

    String fmt(double v) =>
        v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

    return Padding(
      padding: const EdgeInsets.only(bottom: Dimens.spacing16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 132,
            height: 132,
            child: missingMacro || segmentKcal <= 0
                ? Center(
                    child: Text(
                      '缺宏量数据\n不画能量环',
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: palette.textMuted),
                    ),
                  )
                : Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 44,
                          startDegreeOffset: -90,
                          sections: [
                            for (final s in segments)
                              if (s.kcal > 0)
                                PieChartSectionData(
                                  value: s.kcal,
                                  color: s.color,
                                  radius: 20,
                                  showTitle: false,
                                ),
                          ],
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            n.energyKcal100 == null
                                ? missingNutrientPlaceholder
                                : fmt(totalKcal),
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'kcal',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: palette.textMuted),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),
          const SizedBox(width: Dimens.spacing16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final s in segments)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: s.color,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(width: Dimens.spacing8),
                        Expanded(child: Text(s.label)),
                        Text(
                          missingMacro
                              ? missingNutrientPlaceholder
                              : '${fmt(s.grams)}g'
                                    '${segmentKcal > 0 ? ' · ${(s.kcal / segmentKcal * 100).round()}%' : ''}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: Dimens.spacing4),
                Text(
                  fibre == null
                      ? '纤维数据缺失，净碳水按总碳水计；纤维能量按 2kcal/g'
                      : '净碳水+膳食纤维=总碳水；纤维能量按 2kcal/g',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: palette.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MealDetailScreenArguments {
  final MealEntity mealEntity;
  final IntakeTypeEntity intakeTypeEntity;
  final DateTime day;
  final bool usesImperialUnits;

  /// The add-food screen's "To log" list. With one, the button adds the food
  /// to it and returns there instead of logging.
  final LogTray? logTray;

  MealDetailScreenArguments(
    this.mealEntity,
    this.intakeTypeEntity,
    this.day,
    this.usesImperialUnits, {
    this.logTray,
  });
}
