import 'dart:async';
import 'package:opennutritracker/core/l10n/ui_text.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/domain/entity/tracked_day_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_activity_entity.dart';
import 'package:opennutritracker/core/presentation/widgets/edit_activity_dialog.dart';
import 'package:opennutritracker/core/presentation/widgets/edit_dialog.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/calc/met_calc.dart';
import 'package:opennutritracker/core/domain/usecase/get_user_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_user_activity_usecase.dart';
import 'package:opennutritracker/features/activity_detail/presentation/bloc/activity_detail_bloc.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/add_meal/presentation/add_meal_type.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/calendar_day_bloc.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/diary_bloc.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/diary_table_calendar.dart';
import 'package:opennutritracker/core/presentation/widgets/wheel_selector.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/day_info_widget.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/drag_drop_signal.dart';
import 'package:opennutritracker/core/presentation/widgets/undo_snackbar.dart';
import 'package:opennutritracker/core/presentation/main_tab_request.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/day_swipe_logic.dart';
import 'package:opennutritracker/features/meal_detail/presentation/bloc/meal_detail_bloc.dart';
import 'package:opennutritracker/features/trends/presentation/bloc/trends_bloc.dart';
import 'package:opennutritracker/features/insights/insights_screen.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:flutter/services.dart';
import 'package:opennutritracker/core/data/repository/recipe_repository.dart';
import 'package:opennutritracker/core/presentation/widgets/share_qr_dialog.dart';
import 'package:opennutritracker/features/home/domain/entity/shared_meal_payload.dart';

String _t(
  BuildContext context, {
  required String zh,
  required String hant,
  required String es,
  required String en,
}) =>
    uiText(Localizations.localeOf(context), zh: zh, hant: hant, es: es, en: en);

class DiaryPage extends StatefulWidget {
  const DiaryPage({super.key});

  @override
  State<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends State<DiaryPage> with WidgetsBindingObserver {
  final log = Logger('DiaryPage');

  late DiaryBloc _diaryBloc;
  late CalendarDayBloc _calendarDayBloc;
  late MealDetailBloc _mealDetailBloc;
  late ActivityDetailBloc _activityDetailBloc;

  // #292: Extended from 356 days (~1 year) to 5 years so old entries are never truncated
  static const _calendarDurationDays = Duration(days: 365 * 5);
  // Derive today from the DiaryBloc so the "jump to today" button and swipe
  // clamp honour the configured day-start offset (otherwise between midnight
  // and e.g. 4 am Home and Diary disagree on which day is "today").
  DateTime get _currentDate => _diaryBloc.currentDay;

  // Null while the Diary is on "today", which is then the logical day the
  // bloc resolved, not the calendar date: with "Day starts at" later than
  // the current time, the calendar date is a day nothing is filed under
  // yet, and the Diary opened on it empty while Home showed the food
  // (#1360). A day the user picked stays picked.
  DateTime? _pickedDate;
  DateTime get _selectedDate => _pickedDate ?? _currentDate;
  DateTime get _focusedDate => _selectedDate;

  // The "today" the day view was last loaded for, so a reload that moves
  // it (a day-boundary change, or a resume past the boundary) moves the
  // day view along with it.
  DateTime? _loadedToday;

  /// Long-press drag (GY 2026-12-26): while a food entry is being
  /// dragged the bottom trash bar shows; dropping there deletes with
  /// no second confirmation, backed by an undo SnackBar.
  final _scrollController = ScrollController();
  bool _draggingIntake = false;
  final _trashSignal = DropLineSignal();
  final _trashKey = GlobalKey();

  /// Edge auto-scroll while dragging, throttled to one step per tick
  /// so the list (and the drop-line signals under the finger) does
  /// not run away.
  Timer? _edgeScrollTimer;
  double _dragPointerY = 0;

  /// Day-flip swipe tracking (BUILD 20261226-11): accumulated
  /// displacement of the current horizontal drag plus the pointer
  /// ids that went down on an entry row, so a drag starting on an
  /// entry never flips the day (see day_swipe_logic.dart).
  double _swipeDx = 0;
  double _swipeDy = 0;
  int? _swipePointer;
  final Set<int> _entryPointerIds = {};

  @override
  void initState() {
    WidgetsBinding.instance.addObserver(this);
    _diaryBloc = locator<DiaryBloc>();
    _calendarDayBloc = locator<CalendarDayBloc>();
    _mealDetailBloc = locator<MealDetailBloc>();
    _activityDetailBloc = locator<ActivityDetailBloc>();
    // First-run guidance is the bubble guide in MainScreen (merged
    // with the old light onboarding — never two first-run popups).
    if (_diaryBloc.state is DiaryLoadedState) _loadedToday = _currentDate;
    // P1-09: an add flow (Quick Add) may ask the diary to open
    // on the entry's day instead of today. Consume a pending
    // request now (recreated page) and listen for later ones
    // (page kept alive in the IndexedStack).
    final pendingDay = MainTabRequest.consumeDiaryDay();
    if (pendingDay != null) {
      _pickedDate = resolveDiaryPickedDate(pendingDay, _currentDate);
    }
    MainTabRequest.diaryDayRequest.addListener(_onDiaryDayRequest);
    super.initState();
  }

  void _onDiaryDayRequest() {
    final day = MainTabRequest.consumeDiaryDay();
    if (day == null || !mounted) return;
    setState(() {
      _pickedDate = resolveDiaryPickedDate(day, _currentDate);
    });
    _calendarDayBloc.add(LoadCalendarDayEvent(_selectedDate));
  }

  @override
  void dispose() {
    MainTabRequest.diaryDayRequest.removeListener(_onDiaryDayRequest);
    _edgeScrollTimer?.cancel();
    _scrollController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _onIntakeDragChanged(bool dragging) {
    if (!mounted) return;
    setState(() => _draggingIntake = dragging);
    if (!dragging) {
      _stopEdgeScroll();
      _trashSignal.reset();
    }
  }

  void _onDragPointerMove(PointerMoveEvent event) {
    if (!_draggingIntake) return;
    _dragPointerY = event.position.dy;
    final height = MediaQuery.of(context).size.height;
    // Bottom zone is the strip above the trash bar; inside the trash
    // itself the list must hold still so the drop can land.
    final nearEdge =
        _dragPointerY < 96 ||
        (_dragPointerY > height - 168 && _dragPointerY < height - 96);
    if (!nearEdge) {
      _stopEdgeScroll();
      return;
    }
    _edgeScrollTimer ??= Timer.periodic(
      const Duration(milliseconds: 50),
      (_) => _edgeScrollStep(),
    );
  }

  void _edgeScrollStep() {
    if (!_draggingIntake || !_scrollController.hasClients) {
      _stopEdgeScroll();
      return;
    }
    final height = MediaQuery.of(context).size.height;
    // Bottom edge zone sits above the trash bar, so aiming for the
    // trash itself does not keep scrolling the list away.
    final direction = _dragPointerY < 96
        ? -1
        : (_dragPointerY > height - 168 && _dragPointerY < height - 96)
        ? 1
        : 0;
    if (direction == 0) {
      _stopEdgeScroll();
      return;
    }
    final position = _scrollController.position;
    final next = (position.pixels + direction * 14).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (next != position.pixels) _scrollController.jumpTo(next);
  }

  void _stopEdgeScroll() {
    _edgeScrollTimer?.cancel();
    _edgeScrollTimer = null;
  }

  /// Bottom trash bar: red, centred trash icon. Same signal line as
  /// the meal sections (~1/3 down): crossing it ticks once and
  /// deepens the red / enlarges the icon (the web signal); releasing
  /// inside deletes, releasing outside drops nothing.
  Widget _buildTrashBar(BuildContext context) {
    return Semantics(
      identifier: 'diary-trash-drop',
      container: true,
      child: DragTarget<IntakeEntity>(
        hitTestBehavior: HitTestBehavior.opaque,
        onMove: (details) {
          final box =
              _trashKey.currentContext?.findRenderObject() as RenderBox?;
          if (box == null || !box.hasSize || box.size.height <= 0) return;
          final local = box.globalToLocal(details.offset);
          if (_trashSignal.update(local.dy / box.size.height)) {
            ThrottledHaptics.tryFire();
            if (mounted) setState(() {});
          }
        },
        onLeave: (_) {
          if (_trashSignal.signaled && mounted) {
            _trashSignal.reset();
            setState(() {});
          } else {
            _trashSignal.reset();
          }
        },
        onAcceptWithDetails: (details) {
          _trashSignal.reset();
          _onTrashDeleteIntake(details.data);
        },
        builder: (context, candidateData, rejectedData) {
          final signaled = _trashSignal.signaled;
          return AnimatedContainer(
            key: _trashKey,
            duration: const Duration(milliseconds: 120),
            height: 72,
            decoration: BoxDecoration(
              color: signaled
                  ? const Color(0xFFB71C1C)
                  : const Color(0xFFC62828),
              borderRadius: Dimens.borderRadiusL,
              border: Border.all(
                color: signaled ? Colors.white : Colors.transparent,
                width: 2,
              ),
            ),
            child: Center(
              child: AnimatedScale(
                scale: signaled ? 1.3 : 1,
                duration: const Duration(milliseconds: 120),
                child: const Icon(
                  Icons.delete_rounded,
                  size: 32,
                  color: Colors.white,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Trash drop: delete at once (no confirmation), then offer undo
  /// for 5 seconds. Undo re-logs the same food, amount, unit,
  /// meal and original timestamp; the diary's time order sorts by
  /// that timestamp, so the restored entry reappears at its original
  /// place in the meal instead of unseen at the list end (the fresh
  /// row's insertion position — 2026-12-26 audit: undo judged failed
  /// while the dinner header already counted the restored entry).
  Future<void> _onTrashDeleteIntake(IntakeEntity intake) =>
      _deleteIntakeWithUndo(intake, _selectedDate);

  /// Unified undo for every delete path (trash drop, three-dot menu):
  /// same 5s SnackBar (undo_snackbar.dart), restore original meal/timestamp.
  Future<void> _deleteIntakeWithUndo(IntakeEntity intake, DateTime day) async {
    await _calendarDayBloc.deleteIntakeItem(context, intake, day);
    _diaryBloc.add(const LoadDiaryYearEvent());
    _calendarDayBloc.add(LoadCalendarDayEvent(day));
    _diaryBloc.updateHomePage();
    _refreshTrends();
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    // Shared 5s floating bar clear of the bottom bar/FAB
    // (undo_snackbar.dart); replaces whatever is showing.
    showUndoSnackBar(
      messenger,
      message: uiDeletedText(
        Localizations.localeOf(context),
        intake.meal.name ?? uiEntryFallback(Localizations.localeOf(context)),
      ),
      onUndo: () async {
        // One restore per delete: a double-tap (or an automated
        // retry click) before the bar dismisses must not re-log
        // the entry twice and double-count it in the meal header.
        await _mealDetailBloc.addIntake(
          context,
          intake.unit,
          intake.amount.toString(),
          intake.type,
          intake.meal,
          intake.dateTime,
          countsAsRealRecord: false,
          preservedIntakeId: intake.id,
        );
        _diaryBloc.add(const LoadDiaryYearEvent());
        // Reload the day the entry was deleted from, captured
        // above — not whatever day is selected by tap time.
        _calendarDayBloc.add(LoadCalendarDayEvent(day));
        _diaryBloc.updateHomePage();
        _refreshTrends();
        // Visible confirmation that the restore landed; without
        // it a restored entry outside the current scroll position
        // reads as "undo did nothing".
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          buildRestoredSnackBar(
            uiRestoredText(
              Localizations.localeOf(context),
              intake.meal.name ??
                  uiEntryFallback(Localizations.localeOf(context)),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DiaryBloc, DiaryState>(
      bloc: _diaryBloc,
      listener: (context, state) {
        if (state is DiaryLoadedState) _followToday();
      },
      builder: (context, state) {
        if (state is DiaryInitial) {
          _diaryBloc.add(const LoadDiaryYearEvent());
        } else if (state is DiaryLoadingState) {
          return _getLoadingContent();
        } else if (state is DiaryLoadedState) {
          return _getLoadedContent(
            context,
            state.trackedDayMap,
            state.usesImperialUnits,
            state.showMealMacros,
            state.showActivityTracking,
            state.daysWithEntries,
          );
        }
        return const SizedBox();
      },
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      log.info('App resumed');
      _refreshPageOnDayChange();
    }
    super.didChangeAppLifecycleState(state);
  }

  Widget _getLoadingContent() =>
      const Center(child: CircularProgressIndicator());

  Widget _getLoadedContent(
    BuildContext context,
    Map<String, TrackedDayEntity> trackedDaysMap,
    bool usesImperialUnits,
    bool showMealMacros,
    bool showActivityTracking,
    Set<String> daysWithEntries,
  ) {
    return Stack(
      children: [
        Listener(
          onPointerDown: (event) => _swipePointer = event.pointer,
          onPointerMove: _onDragPointerMove,
          onPointerUp: (_) => _stopEdgeScroll(),
          onPointerCancel: (_) => _stopEdgeScroll(),
          child: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.only(bottom: Dimens.spacing16),
            children: [
              DiaryTableCalendar(
                trackedDaysMap: trackedDaysMap,
                daysWithEntries: daysWithEntries,
                onDateSelected: _onDateSelected,
                calendarDurationDays: _calendarDurationDays,
                currentDate: _currentDate,
                selectedDate: _selectedDate,
                focusedDate: _focusedDate,
              ),
              if (!DateUtils.isSameDay(_selectedDate, _currentDate))
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: Dimens.spacing8),
                    child: IconButton(
                      icon: const Icon(Icons.today_rounded),
                      onPressed: () =>
                          _onDateSelected(_currentDate, trackedDaysMap),
                    ),
                  ),
                ),
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: Dimens.spacing8),
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.insights_rounded, size: 18),
                    label: Text(
                      _t(
                        context,
                        zh: '常用 · 趋势 · 导出',
                        hant: '常用 · 趨勢 · 匯出',
                        es: 'Frecuentes · Tendencias · Exportar',
                        en: 'Frequent · Trends · Export',
                      ),
                    ),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const InsightsScreen()),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Dimens.spacing8),
              // Swipe horizontally on the day's detail to step a day back / forward.
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragStart: (d) {
                  _swipeDx = 0;
                  _swipeDy = 0;
                },
                onHorizontalDragUpdate: (d) {
                  _swipeDx += d.delta.dx;
                  _swipeDy += d.delta.dy;
                },
                onHorizontalDragEnd: (d) => _onDaySwipe(d, trackedDaysMap),
                onHorizontalDragCancel: () {
                  _swipeDx = 0;
                  _swipeDy = 0;
                },
                child: BlocBuilder<CalendarDayBloc, CalendarDayState>(
                  bloc: _calendarDayBloc,
                  builder: (context, state) {
                    if (state is CalendarDayInitial) {
                      _calendarDayBloc.add(LoadCalendarDayEvent(_selectedDate));
                    } else if (state is CalendarDayLoading) {
                      return _getLoadingContent();
                    } else if (state is CalendarDayLoaded) {
                      final allIntakes = [
                        ...state.breakfastIntakeList,
                        ...state.lunchIntakeList,
                        ...state.dinnerIntakeList,
                        ...state.snackIntakeList,
                        ...state.supplementIntakeList,
                      ];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (allIntakes.isNotEmpty)
                            Align(
                              alignment: Alignment.centerRight,
                              child: Padding(
                                padding: const EdgeInsets.only(
                                  right: Dimens.spacing8,
                                ),
                                child: OutlinedButton.icon(
                                  icon: const Icon(
                                    Icons.share_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                    _t(
                                      context,
                                      zh: '分享全天',
                                      hant: '分享全天',
                                      es: 'Compartir el día',
                                      en: 'Share whole day',
                                    ),
                                  ),
                                  onPressed: () =>
                                      _shareWholeDay(context, allIntakes),
                                ),
                              ),
                            ),
                          DayInfoWidget(
                            trackedDayEntity: state.trackedDayEntity,
                            selectedDay: _selectedDate,
                            currentDay: _currentDate,
                            userActivities: state.userActivityList,
                            breakfastIntake: state.breakfastIntakeList,
                            lunchIntake: state.lunchIntakeList,
                            dinnerIntake: state.dinnerIntakeList,
                            snackIntake: state.snackIntakeList,
                            supplementIntake: state.supplementIntakeList,
                            onDeleteIntake: _onDeleteIntakeItem,
                            onDeleteAllIntakes: _onDeleteAllIntakes,
                            onDeleteActivity: _onDeleteActivityItem,
                            onCopyIntake: _onCopyIntakeItem,
                            onCopyActivity: _onCopyActivityItem,
                            onEditIntake: _onEditIntakeItem,
                            onEditActivity: _onEditActivityItem,
                            onIntakeDragChanged: _onIntakeDragChanged,
                            onEntryPointerDown: (pointer) =>
                                _entryPointerIds.add(pointer),
                            usesImperialUnits: usesImperialUnits,
                            showMealMacros: showMealMacros,
                            showActivityTracking: showActivityTracking,
                            breakfastKcalTarget: state.breakfastKcalTarget,
                            lunchKcalTarget: state.lunchKcalTarget,
                            dinnerKcalTarget: state.dinnerKcalTarget,
                            snackKcalTarget: state.snackKcalTarget,
                            breakfastSharePct: state.breakfastSharePct,
                            lunchSharePct: state.lunchSharePct,
                            dinnerSharePct: state.dinnerSharePct,
                            snackSharePct: state.snackSharePct,
                            diarySortPreferences: state.diarySortPreferences,
                          ),
                        ],
                      );
                    }
                    return const SizedBox();
                  },
                ),
              ),
            ],
          ),
        ),
        if (_draggingIntake)
          Positioned(
            left: Dimens.spacing16,
            right: Dimens.spacing16,
            bottom: Dimens.spacing12,
            child: _buildTrashBar(context),
          ),
      ],
    );
  }

  /// Whole-day share (GY 2026-12-22): one code for all four meals
  /// plus supplements. Import lands in the meal the receiver picks.
  Future<void> _shareWholeDay(
    BuildContext context,
    List<IntakeEntity> intakes,
  ) async {
    String? code;
    try {
      code = SharedMealPayload.fromIntakeList(
        intakes,
        recipeRepository: locator<RecipeRepository>(),
      ).toJsonString();
      if (!context.mounted) return;
      await showDialog(
        context: context,
        useRootNavigator: true,
        builder: (_) => ShareQrDialog(
          title: _t(
            context,
            zh: '分享全天（四餐+补剂）',
            hant: '分享全天（四餐+補劑）',
            es: 'Compartir el día (4 comidas + suplementos)',
            en: 'Share whole day (4 meals + supplements)',
          ),
          code: code!,
          fileBaseName: 'day_qr',
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      if (code != null) {
        await showDialog(
          context: context,
          useRootNavigator: true,
          builder: (dialogContext) => AlertDialog(
            title: Text(
              _t(
                context,
                zh: '分享全天（四餐+补剂）',
                hant: '分享全天（四餐+補劑）',
                es: 'Compartir el día (4 comidas + suplementos)',
                en: 'Share whole day (4 meals + supplements)',
              ),
            ),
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

  void _onDaySwipe(
    DragEndDetails details,
    Map<String, TrackedDayEntity> trackedDaysMap,
  ) {
    // Tightened (BUILD 20261226-11): displacement threshold +
    // horizontal dominance + entry-start suppression, instead of
    // flipping on any non-zero end velocity (day_swipe_logic.dart).
    final startedOnEntry =
        _swipePointer != null && _entryPointerIds.contains(_swipePointer);
    _entryPointerIds.clear();
    final delta = daySwipeDelta(
      dx: _swipeDx,
      dy: _swipeDy,
      velocityX: details.primaryVelocity ?? 0,
      startedOnEntry: startedOnEntry,
      draggingIntake: _draggingIntake,
    );
    _swipeDx = 0;
    _swipeDy = 0;
    if (delta == 0) return;
    final today = DateTime(
      _currentDate.year,
      _currentDate.month,
      _currentDate.day,
    );
    // Swipe left advances a day, swipe right goes back. Clamp to the calendar's
    // range (no further back than 5 years, no further forward than today).
    var next = DateUtils.addDaysToDate(_selectedDate, delta);
    final first = today.subtract(_calendarDurationDays);
    if (next.isBefore(first)) next = first;
    if (next.isAfter(today)) next = today;
    if (!DateUtils.isSameDay(next, _selectedDate)) {
      _onDateSelected(next, trackedDaysMap);
    }
  }

  /// Trends reload after record changes (BUILD-14 P1-B); the
  /// tab-switch refresh in MainScreen is the backstop for paths
  /// that leave this page (add/edit screens).
  void _refreshTrends() {
    try {
      locator<TrendsBloc>().add(const RefreshTrendsEvent());
    } catch (_) {
      // Partial/test locator: Trends loads fresh on open.
    }
  }

  /// Whole-meal delete as ONE undoable action (BUILD-14 P1-B):
  /// entries are deleted in turn, then a single 5s bar offers
  /// restoring all of them — per-entry bars used to replace
  /// each other, leaving only the last entry undoable.
  Future<void> _deleteIntakesWithUndo(
    List<IntakeEntity> intakes,
    DateTime day,
  ) async {
    if (intakes.isEmpty) return;
    for (final intake in intakes) {
      await _calendarDayBloc.deleteIntakeItem(context, intake, day);
    }
    _diaryBloc.add(const LoadDiaryYearEvent());
    _calendarDayBloc.add(LoadCalendarDayEvent(day));
    _diaryBloc.updateHomePage();
    _refreshTrends();
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    showUndoSnackBar(
      messenger,
      message: uiDeletedMealText(
        Localizations.localeOf(context),
        intakes.length,
      ),
      onUndo: () async {
        for (final intake in intakes) {
          await _mealDetailBloc.addIntake(
            context,
            intake.unit,
            intake.amount.toString(),
            intake.type,
            intake.meal,
            intake.dateTime,
            countsAsRealRecord: false,
            preservedIntakeId: intake.id,
          );
        }
        _diaryBloc.add(const LoadDiaryYearEvent());
        _calendarDayBloc.add(LoadCalendarDayEvent(day));
        _diaryBloc.updateHomePage();
        _refreshTrends();
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          buildRestoredSnackBar(
            uiRestoredMealText(Localizations.localeOf(context), intakes.length),
          ),
        );
      },
    );
  }

  void _onDeleteAllIntakes(List<IntakeEntity> intakes, DateTime day) =>
      _deleteIntakesWithUndo(intakes, day);

  void _onDeleteIntakeItem(IntakeEntity intakeEntity, DateTime day) async {
    // The day the entry was listed under when it was long-pressed, not
    // `trackedDayEntity?.day ?? DateTime.now()`: on a past day with no
    // tracked-day row that fallback debited today's row for an entry of
    // another day (#1317). Not the current selection either, which moves
    // on with "today" if the boundary passes while the dialog is open
    // (#1360).
    await _deleteIntakeWithUndo(intakeEntity, day);
  }

  void _onDeleteActivityItem(
    UserActivityEntity userActivityEntity,
    DateTime day,
  ) async {
    // The entry's day, for the same reasons as _onDeleteIntakeItem: the
    // fallback lowered today's goal for a past day's activity (#1317).
    await _calendarDayBloc.deleteUserActivityItem(
      context,
      userActivityEntity,
      day,
    );
    _diaryBloc.add(const LoadDiaryYearEvent());
    _calendarDayBloc.add(LoadCalendarDayEvent(_selectedDate));
    _diaryBloc.updateHomePage();
    _refreshTrends();
    if (!mounted) return;
    // Activity delete gets the same 5s undo as food
    // (BUILD-14 P1-B), restoring entry + goal credit.
    final messenger = ScaffoldMessenger.of(context);
    final name = userActivityEntity.physicalActivityEntity.getName(context);
    showUndoSnackBar(
      messenger,
      message: uiDeletedText(Localizations.localeOf(context), name),
      onUndo: () async {
        await _calendarDayBloc.restoreUserActivityItem(userActivityEntity, day);
        _diaryBloc.add(const LoadDiaryYearEvent());
        _calendarDayBloc.add(LoadCalendarDayEvent(day));
        _diaryBloc.updateHomePage();
        _refreshTrends();
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          buildRestoredSnackBar(
            uiRestoredText(Localizations.localeOf(context), name),
          ),
        );
      },
    );
  }

  void _onCopyIntakeItem(
    IntakeEntity intakeEntity,
    TrackedDayEntity? trackedDayEntity,
    AddMealType? type,
  ) async {
    IntakeTypeEntity finalType;
    if (type == null) {
      finalType = intakeEntity.type;
    } else {
      finalType = type.getIntakeType();
    }
    final created = await _mealDetailBloc.addIntake(
      context,
      intakeEntity.unit,
      intakeEntity.amount.toString(),
      finalType,
      intakeEntity.meal,
      DateTime.now(),
    );
    _diaryBloc.updateHomePage();
    _diaryBloc.add(const LoadDiaryYearEvent());
    _calendarDayBloc.add(LoadCalendarDayEvent(_selectedDate));
    if (!mounted) return;
    // BUILD-17 P1: copy previously had no bar; same 5s undo now.
    final undoContext = context;
    showUndoableSnackBar(
      ScaffoldMessenger.of(context),
      message: uiCopiedText(
        Localizations.localeOf(context),
        intakeEntity.meal.name ??
            uiEntryFallback(Localizations.localeOf(context)),
      ),
      undoneMessage: uiUndoCopyText(Localizations.localeOf(context)),
      onUndo: () async {
        await _calendarDayBloc.deleteIntakeItem(
          undoContext,
          created,
          created.dateTime,
        );
        _diaryBloc.add(const LoadDiaryYearEvent());
        _calendarDayBloc.add(LoadCalendarDayEvent(_selectedDate));
        _diaryBloc.updateHomePage();
        _refreshTrends();
      },
    );
  }

  void _onCopyActivityItem(
    UserActivityEntity userActivityEntity,
    TrackedDayEntity? trackedDayEntity,
  ) async {
    final activity = userActivityEntity.physicalActivityEntity;
    // BUILD-17 P1: persistActivity does not return the new entry,
    // so capture today's ids first; the copy is the one new id
    // after, which is exactly what undo deletes.
    final beforeIds =
        (await locator<GetUserActivityUsecase>().getTodayUserActivity())
            .map((a) => a.id)
            .toSet();
    if (activity.isCustom) {
      // Custom activities (#70) store the user-entered kcal directly — the
      // MET formula would just return zero for them, so we pass the saved
      // kcal figure through unchanged so a copied entry keeps its calories.
      final kcal = userActivityEntity.userKcal ?? userActivityEntity.burnedKcal;
      await _activityDetailBloc.persistActivity(
        kcal.toString(),
        kcal,
        activity,
        DateTime.now(),
      );
    } else {
      final user = await locator<GetUserUsecase>().getUserData();
      final burnedKcal = METCalc.getTotalBurnedKcal(
        user,
        activity,
        userActivityEntity.duration,
      );
      await _activityDetailBloc.persistActivity(
        userActivityEntity.duration.toString(),
        burnedKcal,
        activity,
        DateTime.now(),
      );
    }
    _diaryBloc.updateHomePage();
    final created =
        (await locator<GetUserActivityUsecase>().getTodayUserActivity())
            .where((a) => !beforeIds.contains(a.id))
            .toList();
    _diaryBloc.add(const LoadDiaryYearEvent());
    _calendarDayBloc.add(LoadCalendarDayEvent(_selectedDate));
    if (!mounted || created.isEmpty) return;
    final undoContext = context;
    final name = activity.getName(context);
    showUndoableSnackBar(
      ScaffoldMessenger.of(context),
      message: uiCopiedText(Localizations.localeOf(context), name),
      undoneMessage: uiUndoCopyText(Localizations.localeOf(context)),
      onUndo: () async {
        for (final copy in created) {
          await _calendarDayBloc.deleteUserActivityItem(
            undoContext,
            copy,
            copy.date,
          );
        }
        _diaryBloc.add(const LoadDiaryYearEvent());
        _calendarDayBloc.add(LoadCalendarDayEvent(_selectedDate));
        _diaryBloc.updateHomePage();
        _refreshTrends();
      },
    );
  }

  void _onEditIntakeItem(
    BuildContext context,
    IntakeEntity intakeEntity,
    bool usesImperialUnits,
  ) async {
    // The day the entry is listed under now: "today" can move on while
    // the dialog is open (#1360), and the row to adjust is this one.
    final day = _selectedDate;
    final change = await showDialog<EditDialogResult>(
      context: context,
      builder: (context) => EditDialog(
        intakeEntity: intakeEntity,
        usesImperialUnits: usesImperialUnits,
      ),
    );
    if (change != null) {
      await _calendarDayBloc.updateIntakeItem(intakeEntity.id, {
        'amount': change.amount,
        'meal': change.meal,
      }, day);
      _diaryBloc.add(const LoadDiaryYearEvent());
      _calendarDayBloc.add(LoadCalendarDayEvent(_selectedDate));
      _diaryBloc.updateHomePage();
      _refreshTrends();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.of(context).itemUpdatedSnackbar)),
        );
      }
    }
  }

  void _onEditActivityItem(
    BuildContext context,
    UserActivityEntity activityEntity,
  ) async {
    // As in _onEditIntakeItem: the entry's day, captured before the dialog.
    final day = _selectedDate;
    final newDuration = await showDialog<double>(
      context: context,
      builder: (context) => EditActivityDialog(activityEntity: activityEntity),
    );
    if (newDuration != null) {
      await _calendarDayBloc.updateUserActivityItem(
        activityEntity,
        newDuration,
        day,
      );
      _diaryBloc.add(const LoadDiaryYearEvent());
      _calendarDayBloc.add(LoadCalendarDayEvent(_selectedDate));
      _diaryBloc.updateHomePage();
      _refreshTrends();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.of(context).itemUpdatedSnackbar)),
        );
      }
    }
  }

  void _onDateSelected(
    DateTime newDate,
    Map<String, TrackedDayEntity> trackedDaysMap,
  ) {
    setState(() {
      _pickedDate = DateUtils.isSameDay(newDate, _currentDate) ? null : newDate;
      _calendarDayBloc.add(LoadCalendarDayEvent(_selectedDate));
    });
    if (newDate.isAfter(_currentDate) &&
        !DateUtils.isSameDay(newDate, _currentDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.of(context).diaryFutureDateWarning)),
      );
    } else {
      // Back on today (or any non-future day): the future-date
      // warning must not linger over the day it no longer
      // describes (BUILD 20261226-11). This also dismisses a stale
      // undo bar when the day changes under it.
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
    }
  }

  /// Keeps the day view on "today" when today moves under it, unless the
  /// user has picked a day of their own.
  void _followToday() {
    final today = _currentDate;
    final previous = _loadedToday;
    _loadedToday = today;
    if (previous == null || DateUtils.isSameDay(previous, today)) return;
    if (_pickedDate != null) {
      // The picked day may be the new today; stop treating it as picked.
      if (DateUtils.isSameDay(_pickedDate, today)) _pickedDate = null;
      return;
    }
    _calendarDayBloc.add(LoadCalendarDayEvent(today));
  }

  void _refreshPageOnDayChange() {
    // #139: refresh unconditionally on resume so any day-boundary
    // setting change while the app was backgrounded is picked up.
    // The cost is one extra LoadDiaryYearEvent (already cheap) plus a
    // single CalendarDay refresh; keeping the original isSameDay check
    // would miss the offset case entirely.
    _calendarDayBloc.add(LoadCalendarDayEvent(_selectedDate));
    _diaryBloc.add(const LoadDiaryYearEvent());
  }
}
