import 'package:flutter/material.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/domain/entity/calories_profile_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_gender_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_pal_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_intake_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_kcal_goal_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_tracked_day_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_user_usecase.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/day_boundary_calc.dart';
import 'package:opennutritracker/core/utils/demo/demo_registry.dart';
import 'package:opennutritracker/core/utils/hive_db_provider.dart';
import 'package:opennutritracker/core/data/repository/weight_log_repository.dart';
import 'package:opennutritracker/core/utils/calc/fix23_rules.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/add_meal/presentation/log_tray.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';
import 'package:opennutritracker/features/settings/domain/soft_reference_toggle.dart';

/// Load the target [day]'s logged intakes (all meal sections +
/// supplements) for the UL warning. Advisory only: any failure
/// (unwired locator in tests, store error) yields an empty list
/// and therefore no warning, never a blocked add flow.
Future<List<IntakeEntity>> loadUlDayIntakes(DateTime day) =>
    _loadUlIntakes([day]);

/// Logged intakes of the 6 days before [day], for the
/// weekly-cumulative contaminant preview (A19/M15).
Future<List<IntakeEntity>> loadUlPriorWeekIntakes(DateTime day) =>
    _loadUlIntakes([
      for (var i = 1; i <= 6; i++) DateTime(day.year, day.month, day.day - i),
    ]);

Future<List<IntakeEntity>> _loadUlIntakes(List<DateTime> days) async {
  if (!locator.isRegistered<GetIntakeUsecase>() ||
      !locator.isRegistered<GetConfigUsecase>()) {
    return const [];
  }
  try {
    final config = await locator<GetConfigUsecase>().getConfig();
    final getIntake = locator<GetIntakeUsecase>();
    Future<List<IntakeEntity>> byDay(
      DateTime day,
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
    final loaded = <IntakeEntity>[
      for (final day in days) ...[
        ...await byDay(day, getIntake.getBreakfastIntakeByDay),
        ...await byDay(day, getIntake.getLunchIntakeByDay),
        ...await byDay(day, getIntake.getDinnerIntakeByDay),
        ...await byDay(day, getIntake.getSnackIntakeByDay),
        ...await byDay(day, getIntake.getSupplementIntakeByDay),
      ],
    ];
    // Demo preview isolation (17残项): registered sample rows
    // never mix into an add-time preview/warning total — the
    // first real record clears them, so counting demo 2720kcal
    // (or its sodium) toward the candidate's projected total
    // (2870) misstates the real day. Real rows logged during
    // the demo are not in the registry and still count.
    if (locator.isRegistered<HiveDBProvider>()) {
      final registry = await readDemoRegistry(
        locator<HiveDBProvider>().activeProfileId,
      );
      final demoIds = registry?.intakeIds.toSet() ?? const <String>{};
      if (demoIds.isNotEmpty) {
        return [
          for (final intake in loaded)
            if (!demoIds.contains(intake.id)) intake,
        ];
      }
    }
    return loaded;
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

  /// fix26.31: meal section being added to (caffeine same-meal).
  final IntakeTypeEntity intakeType;
  final EdgeInsetsGeometry padding;

  const UlWarningLines({
    super.key,
    required this.day,
    required this.candidates,
    this.queuedIntakes = const [],
    required this.isSupplement,
    required this.intakeType,
    this.padding = const EdgeInsets.only(bottom: 8),
  });

  @override
  State<UlWarningLines> createState() => _UlWarningLinesState();
}

class _UlWarningLinesState extends State<UlWarningLines> {
  List<IntakeEntity>? _dayIntakes;
  List<IntakeEntity> _priorWeekIntakes = const [];
  bool? _targetIsToday;

  /// Day [_dayIntakes] actually belongs to. Build renders nothing
  /// while it differs from the widget's day, so a day switch never
  /// shows the previous day's totals against the new candidate
  /// while the reload is in flight (P0-02 async race).
  DateTime? _intakesDay;

  /// Monotonic load token: only the latest _load may publish.
  /// The old day-equality guard let an A->B->A switch resurrect
  /// the first A load if it finished last, overwriting fresher
  /// intakes with stale ones.
  int _loadGeneration = 0;

  /// BUILD-17 A04: warning denominators follow the selected day's
  /// plan (TrackedDay.calorieGoal, diary-header source), then the
  /// recomputed goal, with maintenance TDEE as labelled fallback.
  double? _planKcal;

  /// Target day's own personal sodium goal (fix15 dual prompt);
  /// a past day keeps its stored goal, never today's.
  double? _personalSodiumGoalMg;
  double? _tdeeKcal;
  BudgetSex _sex = BudgetSex.male;
  int? _ageYears;
  double? _weightKg;

  /// Soft-reference judgement switch (P1-07), default off.
  bool _softReferenceOn = false;

  @override
  void initState() {
    super.initState();
    _load();
    // Soft-reference switch loads beside, never blocking the
    // warning load: default off until it resolves (P1-07).
    loadSoftReferenceJudgement().then((on) {
      if (mounted && on != _softReferenceOn) {
        setState(() => _softReferenceOn = on);
      }
    });
    // fix26.57 (row31 R049): flipping the switch while this sheet
    // is open must refresh the warning live, like the panels do.
    softReferenceJudgementNotifier.addListener(_onSoftReferenceChanged);
  }

  void _onSoftReferenceChanged() {
    final on = softReferenceJudgementNotifier.value;
    if (mounted && on != _softReferenceOn) {
      setState(() => _softReferenceOn = on);
    }
  }

  @override
  void dispose() {
    softReferenceJudgementNotifier.removeListener(_onSoftReferenceChanged);
    super.dispose();
  }

  @override
  void didUpdateWidget(UlWarningLines oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.day != widget.day) _load();
  }

  Future<void> _load() async {
    final day = widget.day;
    final generation = ++_loadGeneration;
    final intakes = await loadUlDayIntakes(day);
    // fix19: prior week loads WITH the day, not beside it — the
    // beside-load published an empty prior week first, so a
    // weekly-cumulative candidate (85 measured prior + 8
    // estimated) showed no warning band until/if the second
    // load landed and rebuilt.
    final priorWeek = await loadUlPriorWeekIntakes(day);
    final isToday = await ulTargetIsToday(day);
    double? plan;
    double? sodiumGoal;
    try {
      // fix26.63: shared candidate-goal resolution — a past day
      // with no row previews against the inherited prior goal
      // (calorie and personal sodium), mirroring the write path,
      // instead of today's recomputed goal with no sodium goal.
      final goals = await locator<GetTrackedDayUsecase>()
          .resolveCandidateGoals(
            day,
            fallbackCalorieGoal: () async {
              try {
                return await locator<GetKcalGoalUsecase>().getKcalGoal();
              } catch (_) {
                return null;
              }
            },
          );
      sodiumGoal = goals.sodiumGoal;
      final goal = goals.calorieGoal;
      if (goal != null && goal.isFinite && goal > 0) plan = goal;
    } catch (_) {}
    double? tdee;
    var sex = BudgetSex.male;
    int? age;
    double? weight;
    try {
      final user = await locator<GetUserUsecase>().getUserData();
      sex =
          user.gender == UserGenderEntity.female ||
              user.caloriesProfile == CaloriesProfileEntity.estrogenTypical
          ? BudgetSex.female
          : BudgetSex.male;
      age = user.age;
      // fix25 weight lock: warnings for a historical target day
      // use that day's locked weight, not current profile.
      try {
        final logs = await locator<WeightLogRepository>().getAllEntries();
        weight = resolveLockedWeight(
          entries: logs.map(
            (e) => (date: e.filedDay ?? e.date, kg: e.weightKg),
          ),
          day: day,
          profileKg: user.weightKG,
          today: DateTime.now(),
        ).$1;
      } catch (_) {
        // fix26.46 (row26): log load failure must not silently
        // backfill a historical day with current profile weight;
        // per-kg warnings pause (pending) instead.
        weight = null;
      }
      tdee = estimatePersonalEnergy(
        sex: sex,
        ageYears: user.age,
        weightKg: weight,
        heightCm: user.heightCM,
        activity: switch (user.pal) {
          UserPALEntity.sedentary => BudgetActivityLevel.sedentary,
          UserPALEntity.lowActive => BudgetActivityLevel.lowActive,
          UserPALEntity.active => BudgetActivityLevel.active,
          UserPALEntity.veryActive => BudgetActivityLevel.veryActive,
        },
      )?.tdeeKcal;
    } catch (_) {}
    if (!mounted || generation != _loadGeneration) return;
    setState(() {
      _dayIntakes = intakes;
      _priorWeekIntakes = priorWeek;
      _intakesDay = day;
      _targetIsToday = isToday;
      _planKcal = plan;
      _personalSodiumGoalMg = sodiumGoal;
      _tdeeKcal = tdee;
      _sex = sex;
      _ageYears = age;
      _weightKg = weight;
    });
  }

  @override
  Widget build(BuildContext context) {
    final intakes = _dayIntakes;
    final intakesDay = _intakesDay;
    final sameDay =
        intakesDay != null &&
        intakesDay.year == widget.day.year &&
        intakesDay.month == widget.day.month &&
        intakesDay.day == widget.day.day;
    if (intakes == null || !sameDay || widget.candidates.isEmpty) {
      return const SizedBox.shrink();
    }
    final warnings = ulWarningsForCandidates(
      todayIntakes: intakes,
      candidates: widget.candidates,
      queuedIntakes: widget.queuedIntakes,
      candidateType: widget.intakeType,
      priorWeekIntakes: _priorWeekIntakes,
      day: widget.day,
      targetIsToday: _targetIsToday,
      planKcal: _planKcal,
      personalTdeeKcal: _tdeeKcal,
      sex: _sex,
      ageYears: _ageYears,
      bodyWeightKg: _weightKg,
      softReferenceEnabled: _softReferenceOn,
      personalSodiumGoalMg: _personalSodiumGoalMg,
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
