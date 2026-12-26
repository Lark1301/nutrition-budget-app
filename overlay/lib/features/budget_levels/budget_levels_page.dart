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
import 'package:opennutritracker/features/diary/presentation/widgets/budget_level_panel.dart';

/// First-level 1-to-7 budget page (audit items 1+3, GY 2026-12-26):
/// hosts the existing [BudgetLevelPanel] unchanged in the bottom-bar
/// slot the old Home page occupied, while the merged home/diary page
/// (DiaryPage) is the default landing page.
///
/// The panel is fed *today's* intakes (the logical day under the
/// configured day-start boundary), loaded the same way CalendarDayBloc
/// loads a day. It deliberately does not follow the day picked on the
/// merged page's calendar: this page has no date picker, so silently
/// showing a past day's budget here would read as today's. The date
/// header states which day is shown.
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
      if (state is CalendarDayLoaded) _load();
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

  Future<void> _load() async {
    final generation = ++_loadGeneration;
    try {
      final config = await locator<GetConfigUsecase>().getConfig();
      final day = DayBoundaryCalc.currentLogicalDayLabel(
        config.dayStartOffsetHours,
        config.dayStartOffsetMinutes,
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
      // A calendar reload for an unchanged today (e.g. picking a past
      // day on the merged page) must not churn the panel: a fresh list
      // identity would make it reload its week data for nothing.
      if (_day == day && _intakes != null && listEquals(_intakes, intakes)) {
        if (_loadFailed) setState(() => _loadFailed = false);
        return;
      }
      setState(() {
        _day = day;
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
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          if (_loadFailed)
            Padding(
              padding: const EdgeInsets.only(bottom: Dimens.spacing8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      isZh
                          ? '今日记录读取失败，下面可能不是最新数据。'
                          : "Today's entries could not be loaded; "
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
