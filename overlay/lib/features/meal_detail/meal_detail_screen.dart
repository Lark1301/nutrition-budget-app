import 'package:cached_network_image/cached_network_image.dart';
import 'package:opennutritracker/core/utils/extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:logging/logging.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/ul_warning_lines.dart';
import 'package:opennutritracker/core/presentation/widgets/meal_value_unit_text.dart';
import 'package:opennutritracker/core/presentation/widgets/image_full_screen.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/utils/energy_display.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/demo/unsplash_attribution.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/features/add_meal/presentation/log_tray.dart';
import 'package:opennutritracker/features/add_meal/presentation/screens/paste_nutrition_label_screen.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/add_meal/util/per_dose.dart';
import 'package:opennutritracker/features/add_meal/util/nutrient_plausibility.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/favourite_toggle_button.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/drained_basis_selector.dart';
import 'package:opennutritracker/core/data/data_source/custom_meal_data_source.dart';
import 'package:opennutritracker/core/data/dbo/meal_dbo.dart';
import 'package:opennutritracker/features/edit_meal/presentation/edit_meal_screen.dart';
import 'package:opennutritracker/features/meal_detail/presentation/bloc/meal_detail_bloc.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/daily_kcal_overview.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/meal_detail_bottom_sheet.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/meal_detail_macro_nutrients.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/meal_detail_nutriments_table.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/meal_energy_ring.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/meal_info_button.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/meal_placeholder.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/meal_title_expanded.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/off_disclaimer.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/generated/l10n.dart';

class MealDetailScreen extends StatefulWidget {
  const MealDetailScreen({super.key});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  static const _containerSize = 350.0;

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
  // BUILD-15: logical-today verdict for the target day (day-start
  // offset aware), so the day-total header can say 今日（M月D日）
  // vs 补记M月D日. Null until resolved; the header then falls
  // back to a calendar comparison.
  bool? _targetIsToday;
  // #1126: preloaded from `ConfigEntity.defaultToRawFoodUnits`. False keeps
  // the pre-existing "serving wins whenever one exists" default; true
  // steers `_applyInitialSelection` to grams/oz (or ml/fl oz) instead.
  bool _defaultToRawFoodUnits = false;
  bool _isDemoData = false;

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
  static const double _collapseScrollThreshold = 144.0;
  bool _showAppBarTitle = false;

  @override
  void initState() {
    _mealDetailBloc = locator<MealDetailBloc>();
    _loadDetailPreferences();
    _scrollController.addListener(_handleScroll);
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    quantityTextController.dispose();
    super.dispose();
  }

  void _handleScroll() {
    final show = _scrollController.offset >= _collapseScrollThreshold - 4;
    if (show != _showAppBarTitle) {
      setState(() => _showAppBarTitle = show);
    }
  }

  Future<void> _loadDetailPreferences() async {
    final config = await locator<GetConfigUsecase>().getConfig();
    if (!mounted) return;
    final wasSelectionInitialised = _initialUnit != "";
    setState(() {
      _showMicronutrients = config.showMicronutrients;
      _defaultToRawFoodUnits = config.defaultToRawFoodUnits;
      _isDemoData = config.isDemoData;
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
      // P0-01 (fix14): legacy per-dose records (servingSize 1片，
      // unit g) are normalised so the default is 1 粒/片/份.
      meal = normalizePerDoseMeal(args.mealEntity);
      _day = args.day;
      intakeTypeEntity = args.intakeTypeEntity;
      _usesImperialUnits = args.usesImperialUnits;
      _logTray = args.logTray;
      _argumentsRead = true;
      ulTargetIsToday(_day).then((isToday) {
        if (mounted) setState(() => _targetIsToday = isToday);
      });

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
        isPerDoseMeal(meal) ||
        ((meal.scalableServingQuantity != null || isEggPiece) &&
            !_defaultToRawFoodUnits);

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
        } else if (meal.isLiquid || isLiquidFoodName(meal.name, meal.brands)) {
          // Gram-based liquids default to ml (audit item six), the
          // same unit home/diary/contribution show for the record.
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
      child: SafeArea(
        child: Scaffold(
          backgroundColor:
              (Theme.of(context).brightness == Brightness.dark
                      ? AppPalette.dark
                      : AppPalette.light)
                  .canvas,
          body: BlocBuilder<MealDetailBloc, MealDetailState>(
            bloc: _mealDetailBloc,
            builder: (context, state) {
              if (state is MealDetailInitial) {
                return _getLoadedContent(
                  context,
                  state.totalQuantityConverted,
                  state.totalKcal,
                  state.totalCarbs,
                  state.totalFat,
                  state.totalProtein,
                  state.selectedUnit,
                  state.dayKcalConsumed,
                  state.dayKcalGoal,
                  state.isHydrating,
                );
              }
              return const Center(child: CircularProgressIndicator());
            },
          ),
        ),
      ),
    );
  }

  Widget _getLoadedContent(
    BuildContext context,
    String totalQuantity,
    double totalKcal,
    double totalCarbs,
    double totalFat,
    double totalProtein,
    String selectedUnit,
    double dayKcalConsumed,
    double dayKcalGoal,
    bool isHydrating,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        SliverAppBar(
          pinned: true,
          backgroundColor: palette.surface,
          surfaceTintColor: Colors.transparent,
          expandedHeight: dayKcalGoal > 0 ? 268 : 200,
          // The real toolbar title slot, not FlexibleSpaceBar.title: that
          // widget bottom-anchors itself within the whole flexible-space
          // stack (which includes the `bottom` bar's height), so with the
          // DailyKcalOverview bottom bar present it renders underneath that
          // bar instead of in the visible toolbar row.
          title: AnimatedOpacity(
            opacity: _showAppBarTitle ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 200),
            child: Text(
              meal.name ?? '',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(dayKcalGoal > 0 ? 68 : 0),
            // BUILD-16: whole-meal trial — the header counts the
            // queued tray ("待记") on top of logged + this food.
            // ListenableBuilder so a tray change under this screen
            // re-reads instead of showing a stale queue total.
            child: _logTray == null
                ? DailyKcalOverview(
                    dayKcalConsumed: dayKcalConsumed,
                    dayKcalGoal: dayKcalGoal,
                    currentSelectionKcal: totalKcal,
                    targetDay: _day,
                    intakeType: intakeTypeEntity,
                    targetIsToday: _targetIsToday,
                    demoMode: _isDemoData,
                  )
                : ListenableBuilder(
                    listenable: _logTray!,
                    builder: (context, _) => DailyKcalOverview(
                      dayKcalConsumed: dayKcalConsumed,
                      dayKcalGoal: dayKcalGoal,
                      currentSelectionKcal: totalKcal,
                      trayKcal: _logTray!.totalKcal,
                      trayCount: _logTray!.length,
                      targetDay: _day,
                      intakeType: intakeTypeEntity,
                      targetIsToday: _targetIsToday,
                      demoMode: _isDemoData,
                    ),
                  ),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: Padding(
              padding: EdgeInsets.only(bottom: dayKcalGoal > 0 ? 68 : 0),
              child: MealTitleExpanded(
                meal: meal,
                usesImperialUnits: _usesImperialUnits,
              ),
            ),
          ),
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
        ),
        SliverList(
          delegate: SliverChildListDelegate([
            const SizedBox(height: 16),
            // All-empty entry (feedback 30): warned before adding.
            if (mealHasNoNutritionData(meal))
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  uiText(
                    Localizations.localeOf(context),
                    zh: '⚠ 这条没有营养数据（能量和三大营养素全是 0），直接添加会记成 0。建议返回改选本地食物库的完整条目，或点右上角编辑补全后再添加。',
                    hant:
                        '⚠ 這條沒有營養資料（能量和三大營養素全是 0），直接添加會記成 0。建議返回改選本地食物庫的完整條目，或點右上角編輯補全後再添加。',
                    es: '⚠ Sin datos nutricionales (energía y macros a 0); añadirlo lo registraría como 0. Elige una entrada completa de la biblioteca local o complétalo con el editor de arriba a la derecha.',
                    en: '⚠ No nutrition data (energy and macros are all 0); adding it would log 0. Pick a complete local-library entry, or fill it in via Edit at the top right first.',
                  ),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            // Add-time UL warning (BUILD-13/14): red reminder
            // only, never blocks adding. Shared UlWarningLines
            // loads the target day, counts declared estimates
            // and queued tray items, and words the day as
            // 今日/该日 by the selected target day.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: UlWarningLines(
                day: _day,
                candidates: [
                  (
                    meal: meal,
                    grams: parseLenientDouble(totalQuantity) ?? 0,
                    isSupplement:
                        intakeTypeEntity == IntakeTypeEntity.supplement,
                  ),
                ],
                queuedIntakes: ulQueuedIntakesFromTray(
                  _logTray,
                  type: intakeTypeEntity,
                  day: _day,
                ),
                isSupplement: intakeTypeEntity == IntakeTypeEntity.supplement,
                intakeType: intakeTypeEntity,
              ),
            ),
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(80),
                child: GestureDetector(
                  child: Hero(
                    tag: ImageFullScreen.fullScreenHeroTag,
                    child: CachedNetworkImage(
                      width: 250,
                      height: 250,
                      cacheManager: locator<CacheManager>(),
                      imageUrl: meal.mainImageUrl ?? "",
                      fit: BoxFit.cover,
                      placeholder: (context, string) => const MealPlaceholder(),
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
            ),
            UnsplashCreditLine(imageUrl: meal.mainImageUrl),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        // A value the food lacks shows as missing, not as
                        // the bloc's 0 (#1474).
                        meal.nutriments.energyKcal100 == null
                            ? missingNutrientPlaceholder
                            : EnergyDisplay.formatBothKcalKj(totalKcal),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      MealValueUnitText(
                        value: (parseLenientDouble(totalQuantity) ?? 0),
                        meal: meal,
                        displayUnit:
                            selectedUnit == UnitDropdownItem.serving.toString()
                            ? meal.servingUnit
                            : selectedUnit,
                        usesImperialUnits: _usesImperialUnits,
                        textStyle: Theme.of(context).textTheme.bodyMedium,
                        prefix: ' / ',
                      ),
                    ],
                  ),
                  const SizedBox(height: Dimens.spacing16),
                  MealEnergyRing(
                    totalKcal: totalKcal,
                    energyKnown: meal.nutriments.energyKcal100 != null,
                    proteinG: meal.nutriments.proteins100 == null
                        ? null
                        : totalProtein,
                    carbsG: meal.nutriments.carbohydrates100 == null
                        ? null
                        : totalCarbs,
                    fiberG: meal.nutriments.fiber100 == null
                        ? null
                        : meal.nutriments.fiber100! *
                              (parseLenientDouble(totalQuantity) ?? 0) /
                              100,
                    fatG: meal.nutriments.fat100 == null ? null : totalFat,
                    // Alcohol lives in extraNutrients100['alcohol']
                    // (g/100, canonical slot — same source as the
                    // trends stack, BUILD-12).
                    alcoholG:
                        meal.nutriments.extraNutrients100?['alcohol'] == null
                        ? null
                        : meal.nutriments.extraNutrients100!['alcohol']! *
                              (parseLenientDouble(totalQuantity) ?? 0) /
                              100,
                    proteinLabel: S.of(context).proteinLabel,
                    carbsLabel: S.of(context).carbsLabel,
                    fiberLabel: S.of(context).fiberLabel,
                    fatLabel: S.of(context).fatLabel,
                    alcoholLabel: S.of(context).alcoholLabel,
                  ),
                  const SizedBox(height: Dimens.spacing16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      MealDetailMacroNutrients(
                        typeString: S.of(context).carbsLabel,
                        value: meal.nutriments.carbohydrates100 == null
                            ? null
                            : totalCarbs,
                        color: palette.carbs,
                      ),
                      MealDetailMacroNutrients(
                        typeString: S.of(context).fatLabel,
                        value: meal.nutriments.fat100 == null ? null : totalFat,
                        color: palette.fat,
                      ),
                      MealDetailMacroNutrients(
                        typeString: S.of(context).proteinLabel,
                        value: meal.nutriments.proteins100 == null
                            ? null
                            : totalProtein,
                        color: palette.protein,
                      ),
                    ],
                  ),
                  const SizedBox(height: Dimens.spacing16),
                  MealDetailBottomSheet(
                    product: meal,
                    day: _day,
                    intakeTypeEntity: intakeTypeEntity,
                    selectedUnit: selectedUnit,
                    usesImperialUnits: _usesImperialUnits,
                    mealDetailBloc: _mealDetailBloc,
                    quantityTextController: quantityTextController,
                    onQuantityOrUnitChanged: onQuantityOrUnitChanged,
                    logTray: _logTray,
                    embedded: true,
                  ),
                  for (final violation in impossiblePer100Violations(
                    meal.nutriments,
                    locale: Localizations.localeOf(context),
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
                  // fix26.1: same selector as edit/paste; changing
                  // it recalculates this page (setState) and
                  // persists for custom meals; for other sources
                  // the pick rides into the logged intake.
                  DrainedBasisSelector(
                    name: meal.name ?? '',
                    pick:
                        drainedBasisIsAssumed(meal.nutriments.extraNutrients100)
                        ? null
                        : drainedBasisPickFor(
                            meal.nutriments.extraNutrients100,
                            meal.name ?? '',
                          ),
                    drainedRatio: drainedRatioOf(
                      meal.nutriments.extraNutrients100,
                    ),
                    drainedNetGrams:
                        meal.nutriments.extraNutrients100?['drainedNetGrams'],
                    drainedGrams:
                        meal.nutriments.extraNutrients100?['drainedGrams'],
                    onGramsChanged: (n, d) async {
                      final updated = applyDrainedBasis(
                        meal,
                        drainedBasisPickFor(
                          meal.nutriments.extraNutrients100,
                          meal.name ?? '',
                        ),
                        drainedNetGrams: n,
                        drainedGrams: d,
                      );
                      setState(() => meal = updated);
                      if (updated.source == MealSourceEntity.custom) {
                        await locator<CustomMealDataSource>().saveCustomMeal(
                          MealDBO.fromMealEntity(updated),
                        );
                      }
                    },
                    onRatioChanged: (ratio) async {
                      final updated = applyDrainedBasis(
                        meal,
                        drainedBasisPickFor(
                          meal.nutriments.extraNutrients100,
                          meal.name ?? '',
                        ),
                        drainedRatio: ratio,
                      );
                      setState(() => meal = updated);
                      if (updated.source == MealSourceEntity.custom) {
                        await locator<CustomMealDataSource>().saveCustomMeal(
                          MealDBO.fromMealEntity(updated),
                        );
                      }
                    },
                    onChanged: (pick) async {
                      final updated = applyDrainedBasis(meal, pick);
                      setState(() => meal = updated);
                      if (updated.source == MealSourceEntity.custom) {
                        await locator<CustomMealDataSource>().saveCustomMeal(
                          MealDBO.fromMealEntity(updated),
                        );
                      }
                    },
                  ),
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
                      label: Text(
                        uiText(
                          Localizations.localeOf(context),
                          zh: '补充/修正营养素（存为自定义，下次扫码优先）',
                          hant: '補充/修正營養素（存為自訂，下次掃碼優先）',
                          es: 'Completar/corregir nutrientes (se guarda como personalizado; prioritario al escanear)',
                          en: 'Fill in / fix nutrients (saved as custom, preferred on next scan)',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: Dimens.spacing24),
                  Divider(color: palette.border, height: Dimens.hairline),
                  const SizedBox(height: Dimens.spacing24),
                  if (isHydrating)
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
                    isSupplement:
                        intakeTypeEntity == IntakeTypeEntity.supplement,
                    // Same selected-day plan source as the diary
                    // header (TrackedDay.calorieGoal via bloc).
                    planKcal: dayKcalGoal > 0 ? dayKcalGoal : null,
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
                  const SizedBox(height: 32.0),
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
    _scrollToCalorieText();
  }

  void _scrollToCalorieText() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _containerSize - 50,
        duration: const Duration(seconds: 1),
        curve: Curves.easeInOut,
      );
    }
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
