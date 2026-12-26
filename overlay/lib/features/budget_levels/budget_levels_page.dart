import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_intake_usecase.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/calc/day_boundary_calc.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/calendar_day_bloc.dart';
import 'package:opennutritracker/features/budget_levels/budget_day_sync.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/budget_level_panel.dart';

/// First-level 1-to-7 budget page (audit items 1+3, GY 2026-12-26):
/// hosts the existing [BudgetLevelPanel] unchanged in the bottom-bar
/// slot the old Home page occupied, while the merged home/diary page
/// (DiaryPage) is the default landing page.
///
/// The panel follows the diary's selected day (BUILD 20261226-11,
/// reversing the earlier pin-to-today): picking the 25th in the
/// diary and switching here shows the 25th, with the date header
/// stating which day is shown and a 跟随日记选中日 note when it is
/// not today. Before the diary has loaded anything it falls back
/// to the logical today. Intakes load the same way CalendarDayBloc
/// loads a day; the panel's compute cache key already contains
/// the anchor date, so a day change can never serve stale numbers.
///
/// Refresh: every CalendarDayBloc reload (add / edit / delete / undo /
/// copy / profile switch / health sync all refresh the calendar day)
/// reloads today here too, as does an app resume (day boundary may
/// have moved). The panel itself still loads its rolling-7-day and
/// quick-water data internally, exactly as it did inside the diary.
class BudgetLevelsPage extends StatefulWidget {
  const BudgetLevelsPage({super.key});

  @override
  State<BudgetLevelsPage> createState() => _BudgetLevelsPageState();
}

class _BudgetLevelsPageState extends State<BudgetLevelsPage>
    with WidgetsBindingObserver {
  List<IntakeEntity>? _intakes;
  DateTime? _day;
  DateTime? _logicalToday;
  bool _loadFailed = false;

  /// Drops stale loads: calendar reloads can queue several of these,
  /// and only the last one asked for may land.
  int _loadGeneration = 0;

  StreamSubscription<CalendarDayState>? _calendarDaySubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _calendarDaySubscription = locator<CalendarDayBloc>().stream.listen((
      state,
    ) {
      if (state is CalendarDayLoaded) _load(diaryDay: state.day);
    });
    _load();
  }

  @override
  void dispose() {
    _calendarDaySubscription?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) _load();
  }

  Future<void> _load({DateTime? diaryDay}) async {
    final generation = ++_loadGeneration;
    try {
      final config = await locator<GetConfigUsecase>().getConfig();
      final today = DayBoundaryCalc.currentLogicalDayLabel(
        config.dayStartOffsetHours,
        config.dayStartOffsetMinutes,
      );
      // Follow the diary's selected day: the state that triggered
      // this load, else the bloc's last-asked day, else today.
      final day = resolveBudgetPageDay(
        diarySelectedDay: diaryDay ?? locator<CalendarDayBloc>().currentDay,
        today: today,
      );
      final getIntake = locator<GetIntakeUsecase>();
      final intakes = <IntakeEntity>[
        ...await getIntake.getBreakfastIntakeByDay(
          day,
          dayStartOffsetHours: config.dayStartOffsetHours,
          dayStartOffsetMinutes: config.dayStartOffsetMinutes,
        ),
        ...await getIntake.getLunchIntakeByDay(
          day,
          dayStartOffsetHours: config.dayStartOffsetHours,
          dayStartOffsetMinutes: config.dayStartOffsetMinutes,
        ),
        ...await getIntake.getDinnerIntakeByDay(
          day,
          dayStartOffsetHours: config.dayStartOffsetHours,
          dayStartOffsetMinutes: config.dayStartOffsetMinutes,
        ),
        ...await getIntake.getSnackIntakeByDay(
          day,
          dayStartOffsetHours: config.dayStartOffsetHours,
          dayStartOffsetMinutes: config.dayStartOffsetMinutes,
        ),
        ...await getIntake.getSupplementIntakeByDay(
          day,
          dayStartOffsetHours: config.dayStartOffsetHours,
          dayStartOffsetMinutes: config.dayStartOffsetMinutes,
        ),
      ];
      if (!mounted || generation != _loadGeneration) return;
      // A calendar reload for an unchanged day must not churn the
      // panel: a fresh list
      // identity would make it reload its week data for nothing.
      if (_day == day && _intakes != null && listEquals(_intakes, intakes)) {
        if (_loadFailed) setState(() => _loadFailed = false);
        return;
      }
      setState(() {
        _day = day;
        _logicalToday = today;
        _intakes = intakes;
        _loadFailed = false;
      });
    } catch (_) {
      if (!mounted || generation != _loadGeneration) return;
      // Keep showing the last good data if there is any; only a
      // first-load failure shows the empty panel plus the retry row,
      // so a transient read error never zeroes a visible budget.
      setState(() {
        _loadFailed = true;
        _intakes ??= const [];
        _day ??= DateTime.now();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final intakes = _intakes;
    if (intakes == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    return Semantics(
      identifier: 'budget-levels-page',
      container: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          Dimens.spacing16,
          Dimens.spacing16,
          Dimens.spacing16,
          // Clear of the centre-docked Add FAB.
          72,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: Dimens.spacing4,
              bottom: Dimens.spacing8,
            ),
            child: Text(
              DateFormat.yMMMMEEEEd().format(_day ?? DateTime.now()),
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          Builder(
            builder: (context) {
              final shown = _day;
              final isToday =
                  shown == null ||
                  DateUtils.isSameDay(shown, _logicalToday ?? DateTime.now());
              return Padding(
                padding: const EdgeInsets.only(
                  left: Dimens.spacing4,
                  bottom: Dimens.spacing8,
                ),
                child: Text(
                  isZh
                      ? '${isToday ? '' : '跟随日记选中日（非今天）· '}明细为 EFSA 参考口径（能量参考带、蛋白 0.83–1.66 g/kg）；日记页顶为个人目标口径，两处数字不同是口径不同。'
                      : '${isToday ? '' : 'Following the diary-selected day (not today) · '}Detail uses EFSA reference bounds (energy reference band, protein 0.83–1.66 g/kg); the diary header uses the personal-goal caliber.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              );
            },
          ),
          if (_loadFailed)
            Padding(
              padding: const EdgeInsets.only(bottom: Dimens.spacing8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      isZh
                          ? '该日记录读取失败，下面可能不是最新数据。'
                          : "This day's entries could not be loaded; "
                                'the panel below may be out of date.',
                    ),
                  ),
                  Semantics(
                    identifier: 'budget-levels-retry',
                    child: TextButton(
                      onPressed: _load,
                      child: Text(isZh ? '重试' : 'Retry'),
                    ),
                  ),
                ],
              ),
            ),
          BudgetLevelPanel(intakes: intakes, selectedDay: _day),
        ],
      ),
    );
  }
}
