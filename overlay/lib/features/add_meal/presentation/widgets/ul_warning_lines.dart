import 'package:flutter/material.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_intake_usecase.dart';
import 'package:opennutritracker/core/utils/calc/day_boundary_calc.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/add_meal/presentation/log_tray.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';

/// Load the target [day]'s logged intakes (all meal sections +
/// supplements) for the UL warning. Advisory only: any failure
/// (unwired locator in tests, store error) yields an empty list
/// and therefore no warning, never a blocked add flow.
Future<List<IntakeEntity>> loadUlDayIntakes(DateTime day) async {
  if (!locator.isRegistered<GetIntakeUsecase>() ||
      !locator.isRegistered<GetConfigUsecase>()) {
    return const [];
  }
  try {
    final config = await locator<GetConfigUsecase>().getConfig();
    final getIntake = locator<GetIntakeUsecase>();
    Future<List<IntakeEntity>> byDay(
      Future<List<IntakeEntity>> Function(
        DateTime, {
        int dayStartOffsetHours,
        int dayStartOffsetMinutes,
      })
      fetch,
    ) => fetch(
      day,
      dayStartOffsetHours: config.dayStartOffsetHours,
      dayStartOffsetMinutes: config.dayStartOffsetMinutes,
    );
    return <IntakeEntity>[
      ...await byDay(getIntake.getBreakfastIntakeByDay),
      ...await byDay(getIntake.getLunchIntakeByDay),
      ...await byDay(getIntake.getDinnerIntakeByDay),
      ...await byDay(getIntake.getSnackIntakeByDay),
      ...await byDay(getIntake.getSupplementIntakeByDay),
    ];
  } catch (_) {
    return const [];
  }
}

/// Whether [day] is the logical today under the configured
/// day-start offset, for the 今日/该日 wording. Falls back to a
/// plain calendar comparison when config is unavailable.
Future<bool> ulTargetIsToday(DateTime day) async {
  try {
    if (locator.isRegistered<GetConfigUsecase>()) {
      final config = await locator<GetConfigUsecase>().getConfig();
      final today = DayBoundaryCalc.currentLogicalDayLabel(
        config.dayStartOffsetHours,
        config.dayStartOffsetMinutes,
      );
      return day.year == today.year &&
          day.month == today.month &&
          day.day == today.day;
    }
  } catch (_) {
    // Fall through to the calendar comparison.
  }
  final now = DateTime.now();
  return day.year == now.year && day.month == now.month && day.day == now.day;
}

/// Tray items as queued intakes for the warning total: already
/// picked, not yet logged, so they must count before the tray
/// is written (BUILD-14). [exclude] drops one item by identity
/// (the row whose quantity is being edited — its replacement is
/// the candidate, counting both would double it).
List<IntakeEntity> ulQueuedIntakesFromTray(
  LogTray? tray, {
  required IntakeTypeEntity type,
  required DateTime day,
  LogTrayItem? exclude,
}) {
  if (tray == null) return const [];
  return [
    for (final item in tray.items)
      if (!identical(item, exclude))
        IntakeEntity(
          id: 'ul-queued-${identityHashCode(item)}',
          unit: item.unit,
          amount: item.amount,
          type: type,
          meal: item.meal,
          dateTime: day,
        ),
  ];
}

/// Red UL warning lines for a submit point (BUILD-14): quantity
/// dialog, tray log button, quick-add form, paste-label save,
/// bulk submit, meal detail. Loads the target day's intakes
/// once per day and recomputes from [candidates] on every
/// rebuild, so quantity/form edits update the lines live.
/// Reminder only — renders nothing when there is no warning
/// and never disables the submit action beside it.
class UlWarningLines extends StatefulWidget {
  final DateTime day;
  final List<UlCandidate> candidates;
  final List<IntakeEntity> queuedIntakes;

  /// Wording: 该补剂 vs 该食物.
  final bool isSupplement;
  final EdgeInsetsGeometry padding;

  const UlWarningLines({
    super.key,
    required this.day,
    required this.candidates,
    this.queuedIntakes = const [],
    required this.isSupplement,
    this.padding = const EdgeInsets.only(bottom: 8),
  });

  @override
  State<UlWarningLines> createState() => _UlWarningLinesState();
}

class _UlWarningLinesState extends State<UlWarningLines> {
  List<IntakeEntity>? _dayIntakes;
  bool? _targetIsToday;
  DateTime? _loadedDay;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(UlWarningLines oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.day != widget.day) _load();
  }

  Future<void> _load() async {
    final day = widget.day;
    _loadedDay = day;
    final intakes = await loadUlDayIntakes(day);
    final isToday = await ulTargetIsToday(day);
    if (!mounted || _loadedDay != day) return;
    setState(() {
      _dayIntakes = intakes;
      _targetIsToday = isToday;
    });
  }

  @override
  Widget build(BuildContext context) {
    final intakes = _dayIntakes;
    if (intakes == null || widget.candidates.isEmpty) {
      return const SizedBox.shrink();
    }
    final warnings = ulWarningsForCandidates(
      todayIntakes: intakes,
      candidates: widget.candidates,
      queuedIntakes: widget.queuedIntakes,
      day: widget.day,
      targetIsToday: _targetIsToday,
    );
    if (warnings.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: widget.padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final warning in warnings)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                warning.text(
                  Localizations.localeOf(context),
                  isSupplement: widget.isSupplement,
                ),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
