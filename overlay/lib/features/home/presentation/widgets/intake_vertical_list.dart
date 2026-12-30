import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:opennutritracker/core/data/repository/recipe_repository.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/tracked_day_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_profiles_usecase.dart';
import 'package:opennutritracker/core/presentation/widgets/copy_dialog.dart';
import 'package:opennutritracker/core/presentation/widgets/delete_dialog.dart';
import 'package:opennutritracker/features/edit_meal/presentation/edit_meal_screen.dart';
import 'package:opennutritracker/core/presentation/widgets/copy_to_profile_sheet.dart';
import 'package:opennutritracker/core/presentation/widgets/delete_all_dialog.dart';
import 'package:opennutritracker/core/presentation/widgets/intake_card.dart';
import 'package:opennutritracker/core/presentation/widgets/placeholder_card.dart';
import 'package:opennutritracker/core/presentation/widgets/wheel_selector.dart';
import 'package:opennutritracker/core/presentation/widgets/share_qr_dialog.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/energy_display.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/core/utils/tracked_day_lock.dart';
import 'package:opennutritracker/core/utils/vertical_list_popup_menu_selections.dart';
import 'package:opennutritracker/features/add_meal/presentation/add_meal_screen.dart';
import 'package:opennutritracker/features/add_meal/presentation/add_meal_type.dart';
import 'package:opennutritracker/features/budget_levels/budget_day_sync.dart';
import 'package:opennutritracker/core/presentation/widgets/undo_snackbar.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/calendar_day_bloc.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/diary_bloc.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/diary_sort_type.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/drag_drop_signal.dart';
import 'package:opennutritracker/features/home/domain/entity/shared_meal_payload.dart';
import 'package:opennutritracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:opennutritracker/features/home/presentation/screens/import_meal_scanner_screen.dart';
import 'package:opennutritracker/features/home/presentation/widgets/shared_meal_import_dialogs.dart';
import 'package:opennutritracker/features/home/presentation/widgets/shared_meal_importer.dart';
import 'package:opennutritracker/features/meal_detail/presentation/bloc/meal_detail_bloc.dart';
import 'package:opennutritracker/features/trends/presentation/bloc/trends_bloc.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';

String _t(
  BuildContext context, {
  required String zh,
  required String hant,
  required String es,
  required String en,
}) =>
    uiText(Localizations.localeOf(context), zh: zh, hant: hant, es: es, en: en);

class IntakeVerticalList extends StatefulWidget {
  final DateTime day;
  final String title;
  final IconData listIcon;
  final AddMealType addMealType;
  final List<IntakeEntity> intakeList;
  final bool usesImperialUnits;
  final bool showMealMacros;
  final Function(IntakeEntity intake, TrackedDayEntity? trackedDayEntity)
  onDeleteIntakeCallback;

  /// Whole-section delete as ONE action (BUILD-14 P1-B): when
  /// provided, "delete all" hands the whole list over at once
  /// so the caller shows a single undo bar restoring every
  /// entry, instead of per-entry bars replacing each other.
  final Function(
    List<IntakeEntity> intakes,
    TrackedDayEntity? trackedDayEntity,
  )?
  onDeleteAllIntakesCallback;
  final Function(BuildContext, IntakeEntity)? onItemLongPressedCallback;
  final Function(bool)? onItemDragCallback;

  /// Reports pointer-downs starting on an entry row
  /// (BUILD 20261226-11): the diary's day-flip swipe suppresses
  /// itself for pointers that started on an entry, so a
  /// fast drag on food never changes the date.
  final ValueChanged<int>? onEntryPointerDown;
  final Function(BuildContext, IntakeEntity, bool)? onItemTappedCallback;
  final Function(
    IntakeEntity intake,
    TrackedDayEntity? trackedDayEntity,
    AddMealType? type,
  )?
  onCopyIntakeCallback;
  final TrackedDayEntity? trackedDayEntity;
  // #150: optional recommended kcal target for this meal section. When
  // supplied and > 0, the section header shows "consumed / target kcal" so
  // someone scanning the day can see at a glance whether breakfast (or any
  // other meal) sat inside the share they had planned for it.
  final double? mealKcalTarget;

  /// Current sort applied to [intakeList]. When non-null (and
  /// [onSortTypeChanged] is also provided), a small sort menu is rendered in
  /// the section header. Callers are responsible for sorting [intakeList]
  /// before it reaches the widget — this field only drives the menu's
  /// highlighted selection.
  final DiarySortType? sortType;

  /// Called when the user picks a new sort option from the section header.
  /// When null, the sort menu is hidden.
  final ValueChanged<DiarySortType>? onSortTypeChanged;

  /// Tracked-day row a cross-meal drag out of this section debits.
  /// The Diary passes its selected day (which may be a past day);
  /// Home omits it, meaning the logical today. Without this a past-day
  /// drag credited the past day on re-log but debited today on
  /// delete, double-counting the entry in tracked totals.
  final DateTime? trackedDayLabel;

  const IntakeVerticalList({
    super.key,
    required this.day,
    required this.title,
    required this.listIcon,
    required this.addMealType,
    required this.intakeList,
    required this.usesImperialUnits,
    this.showMealMacros = true,
    required this.onDeleteIntakeCallback,
    this.onDeleteAllIntakesCallback,
    this.onItemLongPressedCallback,
    this.onItemDragCallback,
    this.onEntryPointerDown,
    this.onItemTappedCallback,
    this.onCopyIntakeCallback,
    this.trackedDayEntity,
    this.mealKcalTarget,
    this.sortType,
    this.onSortTypeChanged,
    this.trackedDayLabel,
  });

  /// Whether a meal section is rendered on Home and in the Diary. A 0 % share
  /// hides an empty section the user opted out of (OMAD, two-meal), but one
  /// that already holds intakes always shows: otherwise those entries count
  /// toward the day's totals with no way to see, edit or delete them (#1305).
  static bool isShown({
    required int sharePct,
    required List<IntakeEntity> intakes,
  }) => sharePct > 0 || intakes.isNotEmpty;

  @override
  State<IntakeVerticalList> createState() => _IntakeVerticalListState();
}

class _IntakeVerticalListState extends State<IntakeVerticalList> {
  late MealDetailBloc _mealDetailBloc;
  late HomeBloc _homeBloc;

  /// Whole-section drop zone (header + entries + add row; the
  /// copy-yesterday row lives outside this widget and is never a
  /// target). Crossing the signal line ~1/3 down the section ticks
  /// once and highlights the section — the highlight is the signal
  /// on web, where vibration is unavailable (GY 2026-12-26).
  final _dropSignal = DropLineSignal();
  final _sectionKey = GlobalKey();

  void _onDragMove(DragTargetDetails<IntakeEntity> details) {
    final box = _sectionKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || box.size.height <= 0) return;
    final local = box.globalToLocal(details.offset);
    if (_dropSignal.update(local.dy / box.size.height)) {
      ThrottledHaptics.tryFire();
      if (mounted) setState(() {});
    }
  }

  void _resetDropSignal() {
    if (!_dropSignal.signaled) {
      _dropSignal.reset();
      return;
    }
    _dropSignal.reset();
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    _mealDetailBloc = locator<MealDetailBloc>();
    _homeBloc = locator<HomeBloc>();
    super.initState();
  }

  /// The one list both the header totals and the rendered cards read.
  /// Deduped by id: a duplicated row (same id stored twice, e.g. an
  /// old doubled import) would otherwise count twice in the header
  /// while its duplicate ValueKey breaks the card column — header
  /// and visible entries must never disagree (2026-12-26 audit:
  /// dinner header 1643 vs entries ~1344).
  List<IntakeEntity> get _visibleIntakes {
    final seen = <String>{};
    return [
      for (final intake in widget.intakeList)
        if (seen.add(intake.id)) intake,
    ];
  }

  double get totalKcal {
    return _visibleIntakes.fold(
      0,
      (previousValue, element) => previousValue + element.totalKcal,
    );
  }

  double get totalCarbsGram {
    return _visibleIntakes.fold(
      0,
      (previousValue, element) => previousValue + element.totalCarbsGram,
    );
  }

  double get totalFatsGram {
    return _visibleIntakes.fold(
      0,
      (previousValue, element) => previousValue + element.totalFatsGram,
    );
  }

  double get totalProteinsGram {
    return _visibleIntakes.fold(
      0,
      (previousValue, element) => previousValue + element.totalProteinsGram,
    );
  }

  // #150: only show a header when we have something to say — either some
  // food was logged, or a recommended target exists so the section can read
  // "0 / 600 kcal" before anything is logged.
  bool get _hasMealKcalTarget =>
      widget.mealKcalTarget != null && widget.mealKcalTarget! > 0;

  bool get _shouldShowHeaderSummary => totalKcal > 0 || _hasMealKcalTarget;

  String _buildHeaderSummary(BuildContext context) {
    // Sum of the rounded card values, so the header figure is exactly
    // what the visible entries add up to on screen.
    final consumed = _visibleIntakes
        .fold(
          0,
          (sum, i) => sum + EnergyDisplay.displayValue(context, i.totalKcal),
        )
        .toString();
    // Fix15: consumed/target are already converted to the
    // selected energy unit, so the suffix must be that unit —
    // the old string hard-coded kcal and read e.g. "4184 / 8368
    // kcal" in kJ mode.
    final kcalLine = _hasMealKcalTarget
        ? S
              .of(context)
              .diaryMealKcalConsumedOfTarget(
                consumed,
                EnergyDisplay.formatValue(context, widget.mealKcalTarget!),
                EnergyDisplay.unitLabel(context),
              )
        : EnergyDisplay.formatSumWithUnit(
            context,
            _visibleIntakes.map((i) => i.totalKcal),
          );
    if (widget.showMealMacros && totalKcal > 0) {
      return '$kcalLine\n'
          '${totalCarbsGram.round()} ${S.of(context).carbsLabelShort}  '
          '${totalFatsGram.round()} ${S.of(context).fatLabelShort}  '
          '${totalProteinsGram.round()} ${S.of(context).proteinLabelShort}';
    }
    return kcalLine;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    final accent = Theme.of(context).colorScheme.primary;
    final textTheme = Theme.of(context).textTheme;
    return DragTarget<IntakeEntity>(
      // Opaque: the whole section (padding, gaps between cards)
      // is a drop zone, not only the painted children — a drop
      // into a gap previously fell through and read as "drag
      // does not move" (Orion BUILD-17).
      hitTestBehavior: HitTestBehavior.opaque,
      onMove: _onDragMove,
      onLeave: (_) => _resetDropSignal(),
      onAcceptWithDetails: (details) {
        _resetDropSignal();
        // Dropped back on its own meal: no move, no duplicate, the
        // entry simply stays where it was (no in-meal reordering).
        if (details.data.type == widget.addMealType.getIntakeType()) {
          return;
        }
        _onItemDropped(details.data);
      },
      builder: (context, candidateData, rejectedData) {
        final signaled = _dropSignal.signaled;
        return AnimatedContainer(
          key: _sectionKey,
          duration: const Duration(milliseconds: 120),
          margin: const EdgeInsets.symmetric(horizontal: Dimens.spacing8),
          decoration: BoxDecoration(
            color: signaled
                ? accent.withValues(alpha: 0.06)
                : Colors.transparent,
            border: Border.all(
              color: signaled ? accent : Colors.transparent,
              width: 2,
            ),
            borderRadius: Dimens.borderRadiusM,
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(
                  Dimens.spacing16,
                  Dimens.spacing20,
                  Dimens.spacing12,
                  Dimens.spacing8,
                ),
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(Dimens.spacing8),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        borderRadius: Dimens.borderRadiusS,
                      ),
                      child: Icon(widget.listIcon, size: 20, color: accent),
                    ),
                    const SizedBox(width: Dimens.spacing12),
                    Expanded(
                      child: AutoSizeText(
                        widget.title,
                        maxLines: 1,
                        minFontSize: 14,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleLarge?.copyWith(
                          color: palette.textStrong,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: Dimens.spacing8),
                    if (_shouldShowHeaderSummary)
                      Flexible(
                        child: Text(
                          _buildHeaderSummary(context),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelMedium?.copyWith(
                            color: palette.textMuted,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                          textAlign: TextAlign.end,
                        ),
                      ),
                    if (widget.onSortTypeChanged != null && totalKcal > 0)
                      _buildSortMenu(context),
                    Semantics(
                      identifier: 'intake-section-menu',
                      // Tight bounds: without this the node inherits the flex
                      // Row's full-width box and coordinate taps miss the button.
                      container: true,
                      child: PopupMenuButton<VerticalListPopupMenuSelections>(
                        icon: Icon(
                          Icons.more_vert_rounded,
                          color: palette.textMuted,
                        ),
                        shape: Dimens.shapeM,
                        onSelected:
                            (VerticalListPopupMenuSelections selection) async {
                              // The section as it was when the menu was used: the
                              // Diary can move on to another day while a dialog is
                              // open (#1360), rebuilding this list for that day.
                              final intakes = _visibleIntakes;
                              final onDeleteIntake =
                                  widget.onDeleteIntakeCallback;
                              final trackedDay = widget.trackedDayEntity;
                              switch (selection) {
                                case VerticalListPopupMenuSelections.onCopy:
                                  final copyDialog = CopyDialog(
                                    initialValue: widget.addMealType,
                                  );
                                  final selectedMealType =
                                      await showDialog<AddMealType>(
                                        context: context,
                                        builder: (context) => copyDialog,
                                      );
                                  if (selectedMealType != null) {
                                    for (IntakeEntity intake in intakes) {
                                      widget.onCopyIntakeCallback!(
                                        intake,
                                        null,
                                        selectedMealType,
                                      );
                                    }
                                  }
                                  break;
                                case VerticalListPopupMenuSelections.onDelete:
                                  final shouldDeleteIntakes =
                                      await showDialog<bool>(
                                        context: context,
                                        builder: (context) =>
                                            const DeleteAllDialog(),
                                      );
                                  if (shouldDeleteIntakes != null) {
                                    final onDeleteAll =
                                        widget.onDeleteAllIntakesCallback;
                                    if (onDeleteAll != null) {
                                      onDeleteAll(List.of(intakes), trackedDay);
                                    } else {
                                      for (IntakeEntity intake in intakes) {
                                        onDeleteIntake(intake, trackedDay);
                                      }
                                    }
                                    break;
                                  }
                                case VerticalListPopupMenuSelections.onShare:
                                  if (context.mounted) {
                                    await _shareIntakes(
                                      intakes,
                                      title: S.of(context).shareMealLabel,
                                      fileBaseName: 'meal_qr',
                                    );
                                  }
                                case VerticalListPopupMenuSelections.onImport:
                                  if (context.mounted) {
                                    Navigator.of(context).pushNamed(
                                      NavigationOptions.importMealScannerRoute,
                                      arguments: ImportMealScannerArguments(
                                        widget.addMealType.getIntakeType(),
                                        widget.addMealType,
                                        // Noon (BUILD-14): midnight of
                                        // the selected day rolls into
                                        // the previous logical day
                                        // under a day-start offset.
                                        noonOfDay(widget.day),
                                      ),
                                    );
                                  }
                                case VerticalListPopupMenuSelections
                                    .onImportCode:
                                  final payload =
                                      await showDialog<SharedMealPayload>(
                                        context: context,
                                        builder: (_) =>
                                            const SharedMealCodeDialog(),
                                      );
                                  if (payload != null && context.mounted) {
                                    final imported = await SharedMealImporter(
                                      context,
                                      widget.addMealType.getIntakeType(),
                                      widget.addMealType,
                                      noonOfDay(widget.day),
                                    ).importPayload(payload);
                                    if (imported && context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            S
                                                .of(context)
                                                .importMealSuccessLabel,
                                          ),
                                        ),
                                      );
                                    }
                                  }
                              }
                            },
                        itemBuilder: (BuildContext context) =>
                            <PopupMenuEntry<VerticalListPopupMenuSelections>>[
                              if (widget.onCopyIntakeCallback != null &&
                                  totalKcal > 0)
                                PopupMenuItem<VerticalListPopupMenuSelections>(
                                  value: VerticalListPopupMenuSelections.onCopy,
                                  child: Text(S.of(context).dialogCopyLabel),
                                ),
                              if (totalKcal > 0)
                                PopupMenuItem<VerticalListPopupMenuSelections>(
                                  value:
                                      VerticalListPopupMenuSelections.onDelete,
                                  child: Text(S.of(context).deleteAllLabel),
                                ),
                              if (_visibleIntakes.isNotEmpty)
                                PopupMenuItem<VerticalListPopupMenuSelections>(
                                  value:
                                      VerticalListPopupMenuSelections.onShare,
                                  child: Text(S.of(context).shareMealLabel),
                                ),
                              PopupMenuItem<VerticalListPopupMenuSelections>(
                                value: VerticalListPopupMenuSelections.onImport,
                                child: Text(S.of(context).importMealLabel),
                              ),
                              PopupMenuItem<VerticalListPopupMenuSelections>(
                                value: VerticalListPopupMenuSelections
                                    .onImportCode,
                                child: Semantics(
                                  identifier: 'intake-import-meal-code',
                                  child: Text(S.of(context).pasteCodeLabel),
                                ),
                              ),
                            ],
                      ),
                    ),
                  ],
                ),
              ),
              for (final intakeEntity in _visibleIntakes)
                // Entry-row pointer-downs suppress the diary's
                // day-flip swipe for that pointer (BUILD
                // 20261226-11); section headers/placeholder
                // rows do not, so swiping there still flips.
                Listener(
                  onPointerDown: (event) =>
                      widget.onEntryPointerDown?.call(event.pointer),
                  child: LongPressDraggable<IntakeEntity>(
                    // Shorter than the 500ms default: on web a
                    // mouse long-press at the default delay loses
                    // to scroll/selection and the drag never
                    // starts (Orion BUILD-17).
                    delay: const Duration(milliseconds: 350),
                    key: ValueKey(intakeEntity.id),
                    data: intakeEntity,
                    onDragStarted: () {
                      ThrottledHaptics.tryFire();
                      widget.onItemDragCallback?.call(true);
                    },
                    onDragEnd: (_) => widget.onItemDragCallback?.call(false),
                    feedback: Material(
                      color: Colors.transparent,
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width,
                        child: Opacity(
                          opacity: 0.85,
                          child: IntakeCard(
                            key: ValueKey('fb-${intakeEntity.id}'),
                            intake: intakeEntity,
                            firstListElement: false,
                            usesImperialUnits: widget.usesImperialUnits,
                            sortType: widget.sortType,
                          ),
                        ),
                      ),
                    ),
                    childWhenDragging: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Dimens.spacing16,
                        vertical: Dimens.spacing4,
                      ),
                      child: Container(
                        height: 76,
                        decoration: BoxDecoration(
                          color: palette.surfaceMuted,
                          borderRadius: Dimens.borderRadiusM,
                          border: Border.all(
                            color: palette.border,
                            width: Dimens.hairline,
                          ),
                        ),
                      ),
                    ),
                    child: IntakeCard(
                      key: ValueKey(intakeEntity.id),
                      intake: intakeEntity,
                      onItemLongPressed: widget.onItemLongPressedCallback,
                      onItemTapped: widget.onItemTappedCallback,
                      onShare: () => _shareIntakes(
                        [intakeEntity],
                        title: S.of(context).shareFoodLabel,
                        fileBaseName: 'food_qr',
                      ),
                      onDelete: () async {
                        final shouldDelete = await showDialog<bool>(
                          context: context,
                          builder: (context) => const DeleteDialog(),
                        );
                        if (shouldDelete == true) {
                          widget.onDeleteIntakeCallback(
                            intakeEntity,
                            widget.trackedDayEntity,
                          );
                        }
                      },
                      onEdit: () async {
                        // fix17 (P1-A13 edit-refresh): saving in the
                        // editor rewrites this entry's snapshot in
                        // storage, but this list and the panels hold
                        // the pre-edit IntakeEntity list — without a
                        // reload on return they keep serving the old
                        // nutrients (B6 11→5 saved, day total stayed
                        // 13.0 until an amount edit reloaded). Await
                        // the editor, then reload every surface that
                        // reads intakes, like the amount-edit path.
                        // The panel cache fingerprint covers nutrient
                        // values/amount/estimated ids, so the fresh
                        // list recomputes instead of hitting stale.
                        await Navigator.of(context).pushNamed(
                          NavigationOptions.editMealRoute,
                          arguments: EditMealScreenArguments(
                            widget.day,
                            intakeEntity.meal,
                            intakeEntity.type,
                            widget.usesImperialUnits,
                            editOnly: true,
                            intakeId: intakeEntity.id,
                          ),
                        );
                        locator<CalendarDayBloc>().add(
                          const RefreshCalendarDayEvent(),
                        );
                        locator<DiaryBloc>()
                          ..add(const LoadDiaryYearEvent())
                          ..updateHomePage();
                        try {
                          locator<TrendsBloc>().add(
                            const RefreshTrendsEvent(),
                          );
                        } catch (_) {
                          // Partial/test locator: Trends loads fresh
                          // on open.
                        }
                      },
                      firstListElement: false,
                      usesImperialUnits: widget.usesImperialUnits,
                      sortType: widget.sortType,
                    ),
                  ),
                ),
              PlaceholderCard(
                day: widget.day,
                onTap: () => _onPlaceholderCardTapped(context),
                firstListElement: true,
                semanticIdentifier: 'add-meal-placeholder',
                label: S.of(context).addToSectionLabel(widget.title),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Feedback 33: tapping Share must always give visible feedback.
  /// Any failure (payload generation, QR dialog on web) falls back
  /// to a plain dialog with the copyable code, or an explicit error
  /// message — never silent no-reaction.
  Future<void> _shareIntakes(
    List<IntakeEntity> intakes, {
    required String title,
    required String fileBaseName,
  }) async {
    String? code;
    try {
      code = SharedMealPayload.fromIntakeList(
        intakes,
        recipeRepository: locator<RecipeRepository>(),
      ).toJsonString();
      final hasOtherProfiles =
          locator<GetProfilesUsecase>().getProfiles().length > 1;
      if (!mounted) return;
      await showDialog(
        context: context,
        useRootNavigator: true,
        builder: (_) => ShareQrDialog(
          title: title,
          code: code!,
          fileBaseName: fileBaseName,
          onCopyToProfile: hasOtherProfiles
              ? () => showCopyToProfileSheet(context, intakes)
              : null,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      if (code != null) {
        await showDialog(
          context: context,
          useRootNavigator: true,
          builder: (dialogContext) => AlertDialog(
            title: Text(title),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _t(
                      context,
                      zh: '二维码弹窗打开失败，下面是分享代码，复制后发给对方导入：',
                      hant: '二維碼彈窗打開失敗，下面是分享代碼，複製後發給對方匯入：',
                      es: 'El QR no se abrió; copia este código para compartir:',
                      en: 'QR dialog failed — copy this share code instead:',
                    ),
                  ),
                  const SizedBox(height: 8),
                  SelectableText(code!),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: code!));
                  if (dialogContext.mounted) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      SnackBar(
                        content: Text(
                          _t(
                            dialogContext,
                            zh: '分享代码已复制',
                            hant: '分享代碼已複製',
                            es: 'Código copiado',
                            en: 'Share code copied',
                          ),
                        ),
                      ),
                    );
                  }
                },
                child: Text(
                  _t(
                    dialogContext,
                    zh: '复制代码',
                    hant: '複製代碼',
                    es: 'Copiar código',
                    en: 'Copy code',
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(
                  _t(
                    dialogContext,
                    zh: '关闭',
                    hant: '關閉',
                    es: 'Cerrar',
                    en: 'Close',
                  ),
                ),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _t(
                context,
                zh: '分享失败：$e',
                hant: '分享失敗：$e',
                es: 'Error al compartir: $e',
                en: 'Share failed: $e',
              ),
            ),
          ),
        );
      }
    }
  }

  Widget _buildSortMenu(BuildContext context) {
    final current = widget.sortType ?? DiarySortType.timeAdded;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    return Semantics(
      identifier: 'diary-section-sort-menu',
      child: PopupMenuButton<DiarySortType>(
        tooltip: S.of(context).diarySortByLabel,
        icon: Icon(Icons.sort_rounded, color: palette.textMuted),
        shape: Dimens.shapeM,
        initialValue: current,
        onSelected: (sort) => widget.onSortTypeChanged?.call(sort),
        itemBuilder: (context) => <PopupMenuEntry<DiarySortType>>[
          CheckedPopupMenuItem<DiarySortType>(
            value: DiarySortType.timeAdded,
            checked: current == DiarySortType.timeAdded,
            child: Text(S.of(context).diarySortByTime),
          ),
          CheckedPopupMenuItem<DiarySortType>(
            value: DiarySortType.kcal,
            checked: current == DiarySortType.kcal,
            child: Text(S.of(context).diarySortByKcal),
          ),
          CheckedPopupMenuItem<DiarySortType>(
            value: DiarySortType.protein,
            checked: current == DiarySortType.protein,
            child: Text(S.of(context).diarySortByProtein),
          ),
          CheckedPopupMenuItem<DiarySortType>(
            value: DiarySortType.carbs,
            checked: current == DiarySortType.carbs,
            child: Text(S.of(context).diarySortByCarbs),
          ),
          CheckedPopupMenuItem<DiarySortType>(
            value: DiarySortType.fat,
            checked: current == DiarySortType.fat,
            child: Text(S.of(context).diarySortByFat),
          ),
        ],
      ),
    );
  }

  void _onPlaceholderCardTapped(BuildContext context) {
    Navigator.pushNamed(
      context,
      NavigationOptions.addMealRoute,
      // Noon of the selected day (BUILD-14), see noonOfDay.
      arguments: AddMealScreenArguments(
        widget.addMealType,
        noonOfDay(widget.day),
      ),
    );
  }

  /// Ids with a cross-meal move in flight, shared across sections
  /// (source and target are different widget states). A move is
  /// add-then-delete: a second drop of the same entry while the
  /// first is still writing (slow web store, impatient re-drag)
  /// would add a second copy while its delete finds the original
  /// already gone — a duplicate entry counted twice in the meal
  /// header (2026-12-26 audit). One move per entry at a time.
  static final Set<String> _movingIntakeIds = {};

  Future<void> _onItemDropped(IntakeEntity entity) async {
    if (!_movingIntakeIds.add(entity.id)) return;
    IntakeEntity? moved;
    try {
      // One move under one tracked-day lock (#1317): taken apart, a profile
      // switch queued during the add could run before the delete, which
      // would then debit the incoming profile and leave the outgoing one
      // with the entry in both meals. The refreshes below wait for both,
      // so Home does not reload with the entry in both meals either.
      await withTrackedDayLockOnProfile(() async {
        moved = await _mealDetailBloc.addIntake(
          context,
          entity.unit,
          entity.amount.toString(),
          widget.addMealType.getIntakeType(),
          entity.meal,
          entity.dateTime,
        );
        await _homeBloc.deleteIntakeItem(
          entity,
          dayLabel: widget.trackedDayLabel,
        );
      });
    } catch (_) {
      // A failed move must not be silent (Orion: drag across
      // meals "does not move" with no feedback) and must not
      // leave the entry in both meals: roll the copy back.
      final copy = moved;
      if (copy != null) {
        try {
          await locator<CalendarDayBloc>().deleteIntakeItem(
            context,
            copy,
            copy.dateTime,
          );
        } catch (_) {
          // Rollback failed too; the refresh below shows the
          // real state and the message tells the user to check.
        }
      }
      _movingIntakeIds.remove(entity.id);
      locator<HomeBloc>().add(const LoadItemsEvent());
      locator<DiaryBloc>().add(const LoadDiaryYearEvent());
      locator<CalendarDayBloc>().add(RefreshCalendarDayEvent());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            uiText(
              Localizations.localeOf(context),
              zh: '移动失败，条目留在原餐次，请重试',
              hant: '移動失敗，條目留在原餐次，請重試',
              es: 'No se pudo mover; sigue en su comida. Inténtalo otra vez',
              en: 'Move failed — entry stayed in its meal. Try again',
            ),
          ),
        ),
      );
      return;
    }
    _movingIntakeIds.remove(entity.id);

    // Refresh Home Page
    locator<HomeBloc>().add(const LoadItemsEvent());

    // Refresh Diary Page
    locator<DiaryBloc>().add(const LoadDiaryYearEvent());
    locator<CalendarDayBloc>().add(RefreshCalendarDayEvent());

    // BUILD-17 P1: a cross-meal move previously had no bar at all;
    // it now gets the same 5s undo as add/delete/copy. Undo deletes
    // the moved copy and re-logs the entry in its original meal at
    // its original timestamp.
    final movedIntake = moved;
    if (!mounted || movedIntake == null) return;
    final undoContext = context;
    showUndoableSnackBar(
      ScaffoldMessenger.of(context),
      message: uiText(
        Localizations.localeOf(context),
        zh: '已移动 ${entity.meal.name ?? '条目'}',
        hant: '已移動 ${entity.meal.name ?? '條目'}',
        es: 'Movido: ${entity.meal.name ?? 'registro'}',
        en: 'Moved ${entity.meal.name ?? 'entry'}',
      ),
      undoneMessage: uiText(
        Localizations.localeOf(context),
        zh: '已撤销移动',
        hant: '已撤銷移動',
        es: 'Movimiento deshecho',
        en: 'Move undone',
      ),
      onUndo: () async {
        await locator<CalendarDayBloc>().deleteIntakeItem(
          undoContext,
          movedIntake,
          movedIntake.dateTime,
        );
        await _mealDetailBloc.addIntake(
          undoContext,
          entity.unit,
          entity.amount.toString(),
          entity.type,
          entity.meal,
          entity.dateTime,
          countsAsRealRecord: false,
          preservedIntakeId: intake.id,
        );
        locator<HomeBloc>().add(const LoadItemsEvent());
        locator<DiaryBloc>().add(const LoadDiaryYearEvent());
        locator<CalendarDayBloc>().add(RefreshCalendarDayEvent());
      },
    );
  }
}
