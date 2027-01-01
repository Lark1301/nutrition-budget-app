import 'package:flutter/material.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/domain/entity/tracked_day_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_activity_entity.dart';
import 'package:opennutritracker/core/presentation/widgets/activity_vertial_list.dart';
import 'package:opennutritracker/core/presentation/widgets/copy_or_delete_dialog.dart';
import 'package:opennutritracker/core/presentation/widgets/macro_nutriments_widget.dart';
import 'package:opennutritracker/core/presentation/widgets/app_card.dart';
import 'package:opennutritracker/core/presentation/widgets/caliber_fold.dart';
import 'package:opennutritracker/core/presentation/widgets/empty_hint.dart';
import 'package:opennutritracker/core/presentation/widgets/delete_dialog.dart';
import 'package:opennutritracker/core/presentation/widgets/undo_snackbar.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/calc/unit_calc.dart';
import 'package:opennutritracker/core/utils/custom_icons.dart';
import 'package:opennutritracker/core/utils/energy_unit_provider.dart';
import 'package:opennutritracker/core/utils/extensions.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/add_meal/presentation/add_meal_type.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/calendar_day_bloc.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/daily_nutrient_panel.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/diary_sort_type.dart';
import 'package:opennutritracker/core/domain/usecase/get_intake_usecase.dart';
import 'package:opennutritracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:opennutritracker/features/home/presentation/widgets/intake_vertical_list.dart';
import 'package:opennutritracker/features/home/presentation/widgets/quick_water_widget.dart';
import 'package:opennutritracker/features/meal_detail/presentation/bloc/meal_detail_bloc.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/core/utils/calc/fix23_rules.dart';

String _t(
  BuildContext context, {
  required String zh,
  required String hant,
  required String es,
  required String en,
}) =>
    uiText(Localizations.localeOf(context), zh: zh, hant: hant, es: es, en: en);

class DayInfoWidget extends StatefulWidget {
  final DateTime selectedDay;

  /// The Diary's "today": the logical day under the "Day starts at"
  /// boundary, which is yesterday's date while the boundary is still
  /// ahead (#1360). Copying an entry goes to this day, so it is offered
  /// only on the other days; on this one a copy would land on the same
  /// day as a duplicate.
  final DateTime currentDay;
  final TrackedDayEntity? trackedDayEntity;
  final List<UserActivityEntity> userActivities;
  final List<IntakeEntity> breakfastIntake;
  final List<IntakeEntity> lunchIntake;
  final List<IntakeEntity> dinnerIntake;
  final List<IntakeEntity> snackIntake;
  final List<IntakeEntity> supplementIntake;
  // #150: per-meal recommended kcal targets for the selected calendar day.
  // 0 means no target should be shown for that section (e.g. days with no
  // tracked daily goal).
  final double breakfastKcalTarget;
  final double lunchKcalTarget;
  final double dinnerKcalTarget;
  final double snackKcalTarget;
  // #150 follow-up: per-meal share percentages. A 0% share hides the section
  // while it is empty — useful for OMAD / two-meal users who don't want an
  // empty meal slot they've explicitly opted out of staring back at them.
  final int breakfastSharePct;
  final int lunchSharePct;
  final int dinnerSharePct;
  final int snackSharePct;

  final bool usesImperialUnits;
  final bool showMealMacros;
  // When the user disables Show Activity Tracking in Settings, the diary's
  // per-day Activity section is hidden alongside the home one.
  final bool showActivityTracking;
  // Persisted per-meal sort preference loaded by [CalendarDayBloc]. Keys are
  // meal-type strings (breakfast / lunch / dinner / snack) and values are
  // [DiarySortType] enum indices. Null when the user has never picked a
  // sort, in which case every section starts on [DiarySortType.timeAdded].
  final Map<String, int>? diarySortPreferences;
  // The delete callbacks get the day the entry was listed under when the
  // user long-pressed it. [selectedDay] can move while the dialogs are
  // open (the Diary follows "today" across a day boundary, #1360), and the
  // row to debit is the entry's day, not the one shown afterwards.
  final Function(IntakeEntity intake, DateTime day) onDeleteIntake;

  /// Whole-meal delete as one undoable action (BUILD-14 P1-B).
  final Function(List<IntakeEntity> intakes, DateTime day)? onDeleteAllIntakes;
  final Function(UserActivityEntity userActivityEntity, DateTime day)
  onDeleteActivity;
  final Function(
    IntakeEntity intake,
    TrackedDayEntity? trackedDayEntity,
    AddMealType? type,
  )
  onCopyIntake;
  final Function(
    UserActivityEntity userActivityEntity,
    TrackedDayEntity? trackedDayEntity,
  )
  onCopyActivity;
  final Function(
    BuildContext context,
    IntakeEntity intake,
    bool usesImperialUnits,
  )?
  onEditIntake;

  /// Long-press drag state of a food entry (GY 2026-12-26): long press
  /// no longer opens a delete dialog in the diary — it starts a drag
  /// to another meal or to the bottom trash bar, which the diary page
  /// shows while this reports true.
  final ValueChanged<bool>? onIntakeDragChanged;

  /// Pointer-down inside a meal section (BUILD 20261226-11):
  /// forwarded to the diary so its day-flip swipe ignores drags
  /// that started on entries.
  final ValueChanged<int>? onEntryPointerDown;
  final Function(BuildContext context, UserActivityEntity activity)?
  onEditActivity;

  const DayInfoWidget({
    super.key,
    required this.selectedDay,
    required this.currentDay,
    required this.trackedDayEntity,
    required this.userActivities,
    required this.breakfastIntake,
    required this.lunchIntake,
    required this.dinnerIntake,
    required this.snackIntake,
    this.supplementIntake = const [],
    required this.usesImperialUnits,
    this.showMealMacros = true,
    this.showActivityTracking = true,
    this.diarySortPreferences,
    required this.onDeleteIntake,
    this.onDeleteAllIntakes,
    required this.onDeleteActivity,
    required this.onCopyIntake,
    required this.onCopyActivity,
    this.onEditIntake,
    this.onEditActivity,
    this.onIntakeDragChanged,
    this.onEntryPointerDown,
    this.breakfastKcalTarget = 0,
    this.lunchKcalTarget = 0,
    this.dinnerKcalTarget = 0,
    this.snackKcalTarget = 0,
    this.breakfastSharePct = 30,
    this.lunchSharePct = 40,
    this.dinnerSharePct = 20,
    this.snackSharePct = 10,
  });

  @override
  State<DayInfoWidget> createState() => _DayInfoWidgetState();
}

class _DayInfoWidgetState extends State<DayInfoWidget> {
  // Per-meal sort selection. Seeded from the persisted preferences on
  // [ConfigDBO] (via [CalendarDayBloc]) so the choice survives navigation
  // and app restart, and falls back to [DiarySortType.timeAdded] for any
  // meal type the user has not yet customised. We keep a local widget-state
  // copy so the picker updates optimistically without waiting for the next
  // calendar-day reload.
  late Map<IntakeTypeEntity, DiarySortType> _sortByMeal;

  @override
  void initState() {
    super.initState();
    _sortByMeal = _seedFromPreferences(widget.diarySortPreferences);
  }

  @override
  void didUpdateWidget(covariant DayInfoWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If the bloc emits an updated preference map (for example because the
    // user switched days and the freshly loaded config has a different
    // breakfast sort), reseed so the picker reflects what's persisted.
    if (oldWidget.diarySortPreferences != widget.diarySortPreferences) {
      _sortByMeal = _seedFromPreferences(widget.diarySortPreferences);
    }
  }

  Map<IntakeTypeEntity, DiarySortType> _seedFromPreferences(
    Map<String, int>? persisted,
  ) {
    Map<IntakeTypeEntity, DiarySortType> defaults() => {
      IntakeTypeEntity.breakfast: DiarySortType.timeAdded,
      IntakeTypeEntity.lunch: DiarySortType.timeAdded,
      IntakeTypeEntity.dinner: DiarySortType.timeAdded,
      IntakeTypeEntity.snack: DiarySortType.timeAdded,
      IntakeTypeEntity.supplement: DiarySortType.timeAdded,
    };

    if (persisted == null) return defaults();

    final seeded = defaults();
    for (final mealType in IntakeTypeEntity.values) {
      final storedIndex = persisted[mealType.name];
      if (storedIndex == null) continue;
      // Defensive bound check — if a future build ever removes a sort
      // option, an older index might land here. Falling back to the default
      // keeps the diary from crashing on stale data.
      if (storedIndex < 0 || storedIndex >= DiarySortType.values.length) {
        continue;
      }
      seeded[mealType] = DiarySortType.values[storedIndex];
    }
    return seeded;
  }

  void _setSortFor(IntakeTypeEntity mealType, DiarySortType sortType) {
    setState(() {
      _sortByMeal[mealType] = sortType;
    });
    // Persist asynchronously — we don't block the UI on the write. The
    // optimistic widget-state update above means the picker reflects the
    // user's choice immediately even if the disk write is still in flight.
    locator<CalendarDayBloc>().setDiarySortPreference(
      mealType.name,
      sortType.index,
    );
  }

  @override
  Widget build(BuildContext context) {
    final trackedDay = widget.trackedDayEntity;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Dimens.spacing20,
            Dimens.spacing8,
            Dimens.spacing20,
            Dimens.spacing4,
          ),
          child: Text(
            DateFormat.yMMMMEEEEd(
              Localizations.localeOf(context).toLanguageTag(),
            ).format(widget.selectedDay),
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(height: Dimens.spacing8),
        if (_showsCurrentDay) _quickWaterRow(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            trackedDay == null
                ? EmptyHint(
                    icon: Icons.restaurant_rounded,
                    title: S.of(context).nothingAddedLabel,
                  )
                : const SizedBox(),
            trackedDay != null
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Dimens.spacing16,
                    ),
                    child: AppCard(
                      padding: const EdgeInsets.fromLTRB(
                        Dimens.spacing20,
                        Dimens.spacing20,
                        Dimens.spacing20,
                        Dimens.spacing20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Dimens.spacing16,
                              vertical: Dimens.spacing12,
                            ),
                            decoration: BoxDecoration(
                              color: widget.trackedDayEntity
                                  ?.getRatingDayTextBackgroundColor(context),
                              borderRadius: Dimens.borderRadiusM,
                            ),
                            child: Text(
                              _getCaloriesTrackedDisplayString(
                                context,
                                trackedDay,
                              ),
                              style: textTheme.titleLarge?.copyWith(
                                color: widget.trackedDayEntity
                                    ?.getRatingDayTextColor(context),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: Dimens.spacing16),
                          MacroNutrientsView(
                            totalCarbsIntake: _allIntakes.fold(
                              0.0,
                              (sum, i) => sum + i.totalCarbsGram,
                            ),
                            totalFatsIntake: _allIntakes.fold(
                              0.0,
                              (sum, i) => sum + i.totalFatsGram,
                            ),
                            totalProteinsIntake: _allIntakes.fold(
                              0.0,
                              (sum, i) => sum + i.totalProteinsGram,
                            ),
                            totalCarbsGoal: trackedDay.carbsGoal ?? 0.0,
                            totalFatsGoal: trackedDay.fatGoal ?? 0.0,
                            totalProteinsGoal: trackedDay.proteinGoal ?? 0.0,
                          ),
                          if (trackedDay.macroGoalIsApproximate) ...[
                            const SizedBox(height: Dimens.spacing8),
                            Text(
                              _t(
                                context,
                                zh: '该日无宏量比例快照，上方宏量目标按默认 60/25/15 近似，非该日实测比例。',
                                hant:
                                    '該日無宏量比例快照，上方宏量目標按預設 60/25/15 近似，非該日實測比例。',
                                es: 'Sin instantánea de reparto ese día: metas de macros aproximadas con el reparto por defecto 60/25/15, no el reparto real de ese día.',
                                en: 'No macro-split snapshot for this day: macro goals above are approximated with the default 60/25/15 split, not that day\'s measured split.',
                              ),
                              style: textTheme.bodySmall?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                          const SizedBox(height: Dimens.spacing8),
                          // Dual-caliber label (BUILD 20261226-11):
                          // this card's goals are the stored
                          // personal goal (IOM-2005 TDEE + weight-
                          // goal/activity adjustment; macros as
                          // energy shares, protein default 15%),
                          // while the budget page's detail rows
                          // use EFSA reference bounds / Mifflin
                          // TDEE band and protein 0.83–1.66 g/kg.
                          // Same day, two labelled calibers —
                          // neither number is wrong.
                          // fix26.74: long dual-caliber note folds
                          // behind the shared CaliberFold (original
                          // verbatim, default hidden); the macro-
                          // approximate label above stays visible.
                          CaliberFold(
                            semanticsId: 'diary-caliber-fold',
                            child: Text(
                              _t(
                                context,
                                zh: '上方为个人目标口径（IOM TDEE＋体重目标/活动调整，蛋白按能量占比）；守线页明细为 EFSA 参考口径（蛋白 ${formatDecimalForLocale(0.83, Localizations.localeOf(context).toString())}–${formatDecimalForLocale(1.66, Localizations.localeOf(context).toString())} g/kg），两处数字不同是口径不同。',
                                hant:
                                    '上方為個人目標口徑（IOM TDEE＋體重目標/活動調整，蛋白按能量占比）；守線頁明細為 EFSA 參考口徑（蛋白 ${formatDecimalForLocale(0.83, Localizations.localeOf(context).toString())}–${formatDecimalForLocale(1.66, Localizations.localeOf(context).toString())} g/kg），兩處數字不同是口徑不同。',
                                es: 'Arriba: criterio de objetivo personal (IOM TDEE + ajuste por objetivo de peso/actividad; proteína como proporción de energía). El detalle de Límites usa los valores de referencia EFSA (proteína ${formatDecimalForLocale(0.83, Localizations.localeOf(context).toString())}–${formatDecimalForLocale(1.66, Localizations.localeOf(context).toString())} g/kg): es otro criterio, no un error.',
                                en: 'Above: personal-goal caliber (IOM TDEE + weight-goal/activity adjustment; protein as energy share). Limits-page detail uses EFSA reference bounds (protein ${formatDecimalForLocale(0.83, Localizations.localeOf(context).toString())}–${formatDecimalForLocale(1.66, Localizations.localeOf(context).toString())} g/kg) — different caliber, not an error.',
                              ),
                              style: textTheme.bodySmall?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : const SizedBox(),
            // #160 + #173 + #404: Daily micronutrient panel — aggregates
            // ten nutrients (fibre, sodium, saturated fat, sugar, calcium,
            // iron, potassium, vitamin D, vitamin B12, magnesium) across
            // the day's intake list, with a Day/Week toggle that pulls the
            // previous six days' intakes itself via the locator. The
            // tracked-day entity is forwarded so the panel can prefer the
            // user's per-nutrient targets from Settings → Nutrient goals
            // when they've configured any (#173). No-op when there's
            // nothing logged for the current day yet.
            if (_allIntakes.isNotEmpty) ...[
              const SizedBox(height: Dimens.spacing12),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Dimens.spacing16,
                ),
                child: DailyNutrientPanel(
                  intakes: _allIntakes,
                  selectedDay: widget.selectedDay,
                  trackedDay: widget.trackedDayEntity,
                ),
              ),
            ],
            if (widget.showActivityTracking) ...[
              const SizedBox(height: Dimens.spacing8),
              ActivityVerticalList(
                day: widget.selectedDay,
                title: S.of(context).activityLabel,
                userActivityList: widget.userActivities,
                onItemLongPressedCallback: onActivityItemLongPressed,
                onItemTappedCallback: widget.onEditActivity,
                onCopyActivityCallback: _showsCurrentDay
                    ? null
                    : (activity) => widget.onCopyActivity(
                        activity,
                        widget.trackedDayEntity,
                      ),
              ),
            ],
            // #150 follow-up: a 0% share hides an empty section so OMAD users
            // (and anyone else who's set a meal slot to 0%) don't see a meal
            // type they explicitly opted out of. A section that holds intakes
            // always shows, so they stay editable and deletable (#1305).
            if (IntakeVerticalList.isShown(
              sharePct: widget.breakfastSharePct,
              intakes: widget.breakfastIntake,
            ))
              _withCopyYesterday(
                IntakeVerticalList(
                  day: widget.selectedDay,
                  title: S.of(context).breakfastLabel,
                  listIcon: Icons.bakery_dining_outlined,
                  addMealType: AddMealType.breakfastType,
                  intakeList: _sortByMeal[IntakeTypeEntity.breakfast]!.apply(
                    widget.breakfastIntake,
                  ),
                  onDeleteIntakeCallback: _deleteIntakeOnShownDay,
                  onDeleteAllIntakesCallback: _deleteAllIntakesOnShownDay,
                  onItemDragCallback: widget.onIntakeDragChanged,
                  onEntryPointerDown: widget.onEntryPointerDown,
                  trackedDayLabel: widget.selectedDay,
                  onItemTappedCallback: widget.onEditIntake,
                  onCopyIntakeCallback: _showsCurrentDay
                      ? null
                      : widget.onCopyIntake,
                  usesImperialUnits: widget.usesImperialUnits,
                  showMealMacros: widget.showMealMacros,
                  trackedDayEntity: trackedDay,
                  mealKcalTarget: widget.breakfastKcalTarget,
                  sortType: _sortByMeal[IntakeTypeEntity.breakfast],
                  onSortTypeChanged: (sort) =>
                      _setSortFor(IntakeTypeEntity.breakfast, sort),
                ),
                IntakeTypeEntity.breakfast,
                widget.breakfastIntake,
              ),
            if (IntakeVerticalList.isShown(
              sharePct: widget.lunchSharePct,
              intakes: widget.lunchIntake,
            ))
              _withCopyYesterday(
                IntakeVerticalList(
                  day: widget.selectedDay,
                  title: S.of(context).lunchLabel,
                  listIcon: Icons.lunch_dining_outlined,
                  addMealType: AddMealType.lunchType,
                  intakeList: _sortByMeal[IntakeTypeEntity.lunch]!.apply(
                    widget.lunchIntake,
                  ),
                  onDeleteIntakeCallback: _deleteIntakeOnShownDay,
                  onDeleteAllIntakesCallback: _deleteAllIntakesOnShownDay,
                  onItemDragCallback: widget.onIntakeDragChanged,
                  onEntryPointerDown: widget.onEntryPointerDown,
                  trackedDayLabel: widget.selectedDay,
                  onItemTappedCallback: widget.onEditIntake,
                  usesImperialUnits: widget.usesImperialUnits,
                  showMealMacros: widget.showMealMacros,
                  onCopyIntakeCallback: _showsCurrentDay
                      ? null
                      : widget.onCopyIntake,
                  trackedDayEntity: trackedDay,
                  mealKcalTarget: widget.lunchKcalTarget,
                  sortType: _sortByMeal[IntakeTypeEntity.lunch],
                  onSortTypeChanged: (sort) =>
                      _setSortFor(IntakeTypeEntity.lunch, sort),
                ),
                IntakeTypeEntity.lunch,
                widget.lunchIntake,
              ),
            if (IntakeVerticalList.isShown(
              sharePct: widget.dinnerSharePct,
              intakes: widget.dinnerIntake,
            ))
              _withCopyYesterday(
                IntakeVerticalList(
                  day: widget.selectedDay,
                  title: S.of(context).dinnerLabel,
                  listIcon: Icons.dinner_dining_outlined,
                  addMealType: AddMealType.dinnerType,
                  intakeList: _sortByMeal[IntakeTypeEntity.dinner]!.apply(
                    widget.dinnerIntake,
                  ),
                  onDeleteIntakeCallback: _deleteIntakeOnShownDay,
                  onDeleteAllIntakesCallback: _deleteAllIntakesOnShownDay,
                  onItemDragCallback: widget.onIntakeDragChanged,
                  onEntryPointerDown: widget.onEntryPointerDown,
                  trackedDayLabel: widget.selectedDay,
                  onItemTappedCallback: widget.onEditIntake,
                  onCopyIntakeCallback: _showsCurrentDay
                      ? null
                      : widget.onCopyIntake,
                  usesImperialUnits: widget.usesImperialUnits,
                  showMealMacros: widget.showMealMacros,
                  mealKcalTarget: widget.dinnerKcalTarget,
                  sortType: _sortByMeal[IntakeTypeEntity.dinner],
                  onSortTypeChanged: (sort) =>
                      _setSortFor(IntakeTypeEntity.dinner, sort),
                ),
                IntakeTypeEntity.dinner,
                widget.dinnerIntake,
              ),
            if (IntakeVerticalList.isShown(
              sharePct: widget.snackSharePct,
              intakes: widget.snackIntake,
            ))
              _withCopyYesterday(
                IntakeVerticalList(
                  day: widget.selectedDay,
                  title: S.of(context).snackLabel,
                  listIcon: CustomIcons.food_apple_outline,
                  addMealType: AddMealType.snackType,
                  intakeList: _sortByMeal[IntakeTypeEntity.snack]!.apply(
                    widget.snackIntake,
                  ),
                  onDeleteIntakeCallback: _deleteIntakeOnShownDay,
                  onDeleteAllIntakesCallback: _deleteAllIntakesOnShownDay,
                  onItemDragCallback: widget.onIntakeDragChanged,
                  onEntryPointerDown: widget.onEntryPointerDown,
                  trackedDayLabel: widget.selectedDay,
                  onItemTappedCallback: widget.onEditIntake,
                  usesImperialUnits: widget.usesImperialUnits,
                  showMealMacros: widget.showMealMacros,
                  onCopyIntakeCallback: _showsCurrentDay
                      ? null
                      : widget.onCopyIntake,
                  trackedDayEntity: trackedDay,
                  mealKcalTarget: widget.snackKcalTarget,
                  sortType: _sortByMeal[IntakeTypeEntity.snack],
                  onSortTypeChanged: (sort) =>
                      _setSortFor(IntakeTypeEntity.snack, sort),
                ),
                IntakeTypeEntity.snack,
                widget.snackIntake,
              ),
            _withCopyYesterday(
              IntakeVerticalList(
                day: widget.selectedDay,
                title: S.of(context).supplementLabel,
                listIcon: IntakeTypeEntity.supplement.getIconData(),
                addMealType: AddMealType.supplementType,
                intakeList: _sortByMeal[IntakeTypeEntity.supplement]!.apply(
                  widget.supplementIntake,
                ),
                onDeleteIntakeCallback: _deleteIntakeOnShownDay,
                onDeleteAllIntakesCallback: _deleteAllIntakesOnShownDay,
                onItemDragCallback: widget.onIntakeDragChanged,
                onEntryPointerDown: widget.onEntryPointerDown,
                trackedDayLabel: widget.selectedDay,
                onItemTappedCallback: widget.onEditIntake,
                usesImperialUnits: widget.usesImperialUnits,
                showMealMacros: widget.showMealMacros,
                onCopyIntakeCallback: _showsCurrentDay
                    ? null
                    : widget.onCopyIntake,
                trackedDayEntity: trackedDay,
                sortType: _sortByMeal[IntakeTypeEntity.supplement],
                onSortTypeChanged: (sort) =>
                    _setSortFor(IntakeTypeEntity.supplement, sort),
              ),
              IntakeTypeEntity.supplement,
              widget.supplementIntake,
            ),
            // The 1-to-7 level budget panel used to sit here; it now
            // has its own bottom-bar page (BudgetLevelsPage), so the
            // diary no longer duplicates it at the bottom.
            const SizedBox(height: Dimens.spacing16),
          ],
        ),
      ],
    );
  }

  // #182: Compute from actual intakes instead of stale cached values
  List<IntakeEntity> get _allIntakes => [
    ...widget.breakfastIntake,
    ...widget.lunchIntake,
    ...widget.dinnerIntake,
    ...widget.snackIntake,
    ...widget.supplementIntake,
  ];

  String _getCaloriesTrackedDisplayString(
    BuildContext context,
    TrackedDayEntity trackedDay,
  ) {
    final actualKcal = _allIntakes.fold(0.0, (sum, i) => sum + i.totalKcal);
    // P0-02 (fix14): unknown-energy entries make the day total a
    // known lower bound, never a plain figure (and never 0).
    final unknownEnergy = _allIntakes
        .where((i) => i.meal.nutriments.energyKcal100 == null)
        .length;
    final usesKilojoules = context.watch<EnergyUnitProvider>().usesKilojoules;
    final clampedKcal = actualKcal < 0 ? 0.0 : actualKcal;
    final displayActual = usesKilojoules
        ? UnitCalc.kcalToKj(clampedKcal).round()
        : clampedKcal.round();
    final displayGoal = usesKilojoules
        ? UnitCalc.kcalToKj(trackedDay.calorieGoal).round()
        : trackedDay.calorieGoal.round();
    final unit = usesKilojoules
        ? S.of(context).kjLabel
        : S.of(context).kcalLabel;
    final prefix = unknownEnergy == 0
        ? ''
        : uiText(
            Localizations.localeOf(context),
            zh: '${knownAtLeastPrefix()} ',
            hant: '${knownAtLeastPrefix()} ',
            es: 'al menos ',
            en: 'at least ',
          );
    final suffix = unknownEnergy == 0
        ? ''
        : uiText(
            Localizations.localeOf(context),
            zh: '（$unknownEnergy项能量未知）',
            hant: '（$unknownEnergy項能量未知）',
            es: ' ($unknownEnergy sin energía conocida)',
            en: ' ($unknownEnergy unknown-energy)',
          );
    return '$prefix$displayActual/$displayGoal $unit$suffix';
  }

  bool get _showsCurrentDay =>
      DateUtils.isSameDay(widget.selectedDay, widget.currentDay);

  /// Quick-water chip migrated from the old Home page (merged away
  /// 2026-12-26): one row under the date, reusing [QuickWaterWidget]
  /// and its LogWaterDialog unchanged. Shown only on the current
  /// day — the chip total is today's and the dialog logs/undoes
  /// today, so under a past date both would be mislabelled.
  /// QuickWeight/Fasting were not migrated (the You page has them).
  ///
  /// Data comes from HomeBloc exactly as on Home: logging water,
  /// undoing it, and meal-liquid changes all reload that bloc, so
  /// the chip stays in step. With Home gone nothing loads the bloc
  /// at startup any more, so the first build kicks the load (the
  /// same thing HomePage's build did), which also refreshes the
  /// calorie-widget snapshot Home used to publish.
  Widget _quickWaterRow() {
    final HomeBloc homeBloc;
    try {
      homeBloc = locator<HomeBloc>();
      // A partial/test locator (a Fake bloc whose members throw)
      // degrades to no row instead of crashing the diary;
      // BudgetLevelPanel's internal loads guard the same way.
      if (homeBloc.isClosed) return const SizedBox.shrink();
    } catch (_) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Dimens.spacing16,
        0,
        Dimens.spacing16,
        Dimens.spacing8,
      ),
      child: BlocBuilder<HomeBloc, HomeState>(
        bloc: homeBloc,
        // Every reload passes through HomeLoadingState first; keep
        // the chip on screen with its last values instead of
        // blanking it until the new totals land.
        buildWhen: (_, next) => next is HomeLoadedState || next is HomeInitial,
        builder: (context, state) {
          if (state is HomeInitial) {
            homeBloc.add(const LoadItemsEvent());
          }
          if (state is! HomeLoadedState) {
            // Reserve the chip's height so the diary does not jump
            // when the first load lands.
            return const SizedBox(height: 72);
          }
          return QuickWaterWidget(
            waterMlToday: state.waterMlToday,
            waterGoalMl: state.waterGoalMl,
            usesImperialUnits: widget.usesImperialUnits,
            waterGoalIsCustom: state.waterGoalIsCustom,
          );
        },
      ),
    );
  }

  /// A section's "delete all" deletes on the day it was listed under, so
  /// the callback is bound to that day per build.
  Function(IntakeEntity, TrackedDayEntity?) get _deleteIntakeOnShownDay {
    final day = widget.selectedDay;
    return (intake, _) => widget.onDeleteIntake(intake, day);
  }

  Function(List<IntakeEntity>, TrackedDayEntity?)?
  get _deleteAllIntakesOnShownDay {
    final callback = widget.onDeleteAllIntakes;
    if (callback == null) return null;
    final day = widget.selectedDay;
    return (intakes, _) => callback(intakes, day);
  }

  bool _copyingYesterday = false;

  /// Copy-from-yesterday row under each meal section (feedback
  /// 26, two layers): one-click whole meal, or pick individual
  /// items from yesterday's same meal. Never whole-day.
  Widget _withCopyYesterday(
    Widget section,
    IntakeTypeEntity type,
    List<IntakeEntity> current,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        section,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimens.spacing16),
          child: Wrap(
            spacing: Dimens.spacing8,
            children: [
              Semantics(
                identifier: 'copy-yesterday-meal-${type.name}',
                child: TextButton.icon(
                  onPressed: _copyingYesterday
                      ? null
                      : () => _copyYesterdayMeal(type, current),
                  icon: const Icon(Icons.content_copy_rounded, size: 16),
                  label: Text(
                    _t(
                      context,
                      zh: '复制昨日此餐',
                      hant: '複製昨日此餐',
                      es: 'Copiar esta comida de ayer',
                      en: 'Copy yesterday’s meal',
                    ),
                  ),
                ),
              ),
              Semantics(
                identifier: 'copy-yesterday-items-${type.name}',
                child: TextButton.icon(
                  onPressed: _copyingYesterday
                      ? null
                      : () => _copyYesterdayItems(type, current),
                  icon: const Icon(Icons.checklist_rounded, size: 16),
                  label: Text(
                    _t(
                      context,
                      zh: '选昨日条目复制',
                      hant: '選昨日條目複製',
                      es: 'Elegir registros de ayer',
                      en: 'Pick yesterday’s entries',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<List<IntakeEntity>> _yesterdayIntakes(IntakeTypeEntity type) async {
    final yesterday = DateTime(
      widget.selectedDay.year,
      widget.selectedDay.month,
      widget.selectedDay.day,
    ).subtract(const Duration(days: 1));
    final get = locator<GetIntakeUsecase>();
    return switch (type) {
      IntakeTypeEntity.breakfast => get.getBreakfastIntakeByDay(yesterday),
      IntakeTypeEntity.lunch => get.getLunchIntakeByDay(yesterday),
      IntakeTypeEntity.dinner => get.getDinnerIntakeByDay(yesterday),
      IntakeTypeEntity.snack => get.getSnackIntakeByDay(yesterday),
      IntakeTypeEntity.supplement => get.getSupplementIntakeByDay(yesterday),
    };
  }

  Future<void> _copyYesterdayMeal(
    IntakeTypeEntity type,
    List<IntakeEntity> current,
  ) async {
    final yesterday = await _yesterdayIntakes(type);
    if (!mounted) return;
    if (yesterday.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              context,
              zh: '昨天这一餐没有记录',
              hant: '昨天這一餐沒有記錄',
              es: 'Ayer esta comida no tuvo registros',
              en: 'No entries in this meal yesterday',
            ),
          ),
        ),
      );
      return;
    }
    await _confirmAndCopy(yesterday, type, current);
  }

  Future<void> _copyYesterdayItems(
    IntakeTypeEntity type,
    List<IntakeEntity> current,
  ) async {
    final yesterday = await _yesterdayIntakes(type);
    if (!mounted) return;
    if (yesterday.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              context,
              zh: '昨天这一餐没有记录',
              hant: '昨天這一餐沒有記錄',
              es: 'Ayer esta comida no tuvo registros',
              en: 'No entries in this meal yesterday',
            ),
          ),
        ),
      );
      return;
    }
    final selected = await showDialog<List<IntakeEntity>>(
      context: context,
      builder: (dialogContext) {
        final checked = List.filled(yesterday.length, true);
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(
              _t(
                context,
                zh: '选昨日条目复制',
                hant: '選昨日條目複製',
                es: 'Elegir registros de ayer',
                en: 'Pick yesterday’s entries',
              ),
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: yesterday.length,
                itemBuilder: (context, index) {
                  final item = yesterday[index];
                  return CheckboxListTile(
                    value: checked[index],
                    onChanged: (v) =>
                        setDialogState(() => checked[index] = v ?? false),
                    title: Text(
                      item.meal.name ??
                          _t(
                            context,
                            zh: '（未命名食物）',
                            hant: '（未命名食物）',
                            es: '(alimento sin nombre)',
                            en: '(unnamed food)',
                          ),
                    ),
                    subtitle: Text(
                      budgetDetailLabelText(
                        Localizations.localeOf(context),
                        intakeAmountLabel(
                          amount: item.amount,
                          storedUnit: item.unit,
                          mealUnit: item.meal.mealUnit,
                          name: item.meal.name,
                          brands: item.meal.brands,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(
                  _t(
                    context,
                    zh: '取消',
                    hant: '取消',
                    es: 'Cancelar',
                    en: 'Cancel',
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop([
                  for (var i = 0; i < yesterday.length; i++)
                    if (checked[i]) yesterday[i],
                ]),
                child: Text(
                  _t(
                    context,
                    zh: '复制所选',
                    hant: '複製所選',
                    es: 'Copiar seleccionados',
                    en: 'Copy selected',
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (selected == null || selected.isEmpty || !mounted) return;
    await _confirmAndCopy(selected, type, current);
  }

  /// Merge vs overwrite confirmation when the target meal already
  /// has entries; appends exactly (food, amount, unit, estimate
  /// marks ride on the meal object) to the selected day.
  Future<void> _confirmAndCopy(
    List<IntakeEntity> items,
    IntakeTypeEntity type,
    List<IntakeEntity> current,
  ) async {
    if (_copyingYesterday) return;
    var overwrite = false;
    if (current.isNotEmpty) {
      final choice = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(
            _t(
              context,
              zh: '这一餐已有记录',
              hant: '這一餐已有記錄',
              es: 'Esta comida ya tiene registros',
              en: 'This meal already has entries',
            ),
          ),
          content: Text(
            _t(
              dialogContext,
              zh: '要复制 ${items.length} 条过来。合并是追加在现有记录后面；覆盖是先删掉现有 ${current.length} 条再复制。',
              hant:
                  '要複製 ${items.length} 條過來。合併是追加在現有記錄後面；覆蓋是先刪掉現有 ${current.length} 條再複製。',
              es: 'Se copiarán ${items.length} registros. Combinar añade a lo existente; reemplazar borra primero los ${current.length} actuales.',
              en: 'Copying ${items.length} entries. Merge appends after existing entries; replace deletes the current ${current.length} first.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                _t(context, zh: '取消', hant: '取消', es: 'Cancelar', en: 'Cancel'),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop('overwrite'),
              child: Text(
                _t(
                  context,
                  zh: '覆盖',
                  hant: '覆蓋',
                  es: 'Reemplazar',
                  en: 'Replace',
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop('merge'),
              child: Text(
                _t(
                  context,
                  zh: '合并追加',
                  hant: '合併追加',
                  es: 'Añadir a lo existente',
                  en: 'Merge (append)',
                ),
              ),
            ),
          ],
        ),
      );
      if (choice == null || !mounted) return;
      overwrite = choice == 'overwrite';
    }
    setState(() => _copyingYesterday = true);
    try {
      final day = DateTime(
        widget.selectedDay.year,
        widget.selectedDay.month,
        widget.selectedDay.day,
        12,
      );
      if (overwrite) {
        for (final existing in current) {
          widget.onDeleteIntake(existing, widget.selectedDay);
        }
      }
      final bloc = locator<MealDetailBloc>();
      final created = <IntakeEntity>[];
      for (final item in items) {
        created.add(
          await bloc.addIntake(
            context,
            item.unit,
            item.amount.toString(),
            type,
            item.meal,
            day,
          ),
        );
      }
      locator<HomeBloc>().add(const LoadItemsEvent());
      locator<CalendarDayBloc>().add(LoadCalendarDayEvent(widget.selectedDay));
      if (mounted) {
        // BUILD-17 P1: copy gets the same 5s undo bar. Undo removes
        // the copies; in overwrite mode it also re-logs the entries
        // the overwrite deleted (their own delete bars were replaced
        // by this one, so this bar owns the whole reversal).
        final undoContext = context;
        final overwritten = overwrite ? List.of(current) : <IntakeEntity>[];
        showUndoableSnackBar(
          ScaffoldMessenger.of(context),
          message: _t(
            context,
            zh: '已复制 ${items.length} 条到这一餐',
            hant: '已複製 ${items.length} 條到這一餐',
            es: 'Copiados ${items.length} registros a esta comida',
            en: 'Copied ${items.length} entries into this meal',
          ),
          undoneMessage: _t(
            context,
            zh: '已撤销复制 ${created.length} 条',
            hant: '已撤銷複製 ${created.length} 條',
            es: 'Copia deshecha (${created.length})',
            en: 'Copy undone (${created.length} entries)',
          ),
          onUndo: () async {
            for (final intake in created) {
              await locator<CalendarDayBloc>().deleteIntakeItem(
                undoContext,
                intake,
                intake.dateTime,
              );
            }
            for (final intake in overwritten) {
              await bloc.addIntake(
                undoContext,
                intake.unit,
                intake.amount.toString(),
                intake.type,
                intake.meal,
                intake.dateTime,
                countsAsRealRecord: false,
                preservedIntakeId: intake.id,
              );
            }
            locator<HomeBloc>().add(const LoadItemsEvent());
            locator<CalendarDayBloc>().add(
              LoadCalendarDayEvent(widget.selectedDay),
            );
          },
        );
      }
    } finally {
      if (mounted) setState(() => _copyingYesterday = false);
    }
  }

  void onActivityItemLongPressed(
    BuildContext context,
    UserActivityEntity activityEntity,
  ) async {
    final day = widget.selectedDay;
    if (DateUtils.isSameDay(day, widget.currentDay)) {
      final shouldDelete = await showDialog<bool>(
        context: context,
        builder: (context) => const DeleteDialog(),
      );
      if (shouldDelete == true) {
        widget.onDeleteActivity(activityEntity, day);
      }
    } else {
      final copyOrDelete = await showDialog<bool>(
        context: context,
        builder: (context) => const CopyOrDeleteDialog(),
      );
      if (context.mounted) {
        if (copyOrDelete == false) {
          widget.onDeleteActivity(activityEntity, day);
        } else if (copyOrDelete == true) {
          widget.onCopyActivity(activityEntity, widget.trackedDayEntity);
        }
      }
    }
  }
}
