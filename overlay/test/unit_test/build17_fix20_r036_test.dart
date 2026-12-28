// fix20 R036: profile switch carried the outgoing profile's
// picked diary day into the new profile. Old profile picked
// 12/2, new independent profile's diary showed 12/28 (today),
// but tapping the add entry offered 补记12月2日.
//
// Root cause: CalendarDayBloc is a locator singleton and
// ProfileSwitchCoordinator.reloadTabBlocs() sent
// RefreshCalendarDayEvent, which reloads _currentDay (12/2)
// against the new profile's boxes instead of clearing it. The
// recreated DiaryPage selects today, yet the FAB add target
// (main_screen: resolveAddTargetMoment(diarySelectedDay:
// CalendarDayBloc.currentDay)) still resolved to 12/2, and the
// stale CalendarDayLoaded state rendered under today's calendar
// because DiaryPage only loads on CalendarDayInitial.
//
// Fix: reloadTabBlocs sends ResetCalendarDayEvent (currentDay
// cleared, state back to Initial), so the diary reloads today
// and add entries fall back to the logical today until it does.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/app_theme_entity.dart';
import 'package:opennutritracker/core/domain/entity/config_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/tracked_day_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_activity_entity.dart';
import 'package:opennutritracker/core/domain/usecase/add_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/add_tracked_day_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/delete_intake_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/delete_user_activity_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_intake_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_tracked_day_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_user_activity_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/update_intake_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/update_user_activity_usecase.dart';
import 'package:opennutritracker/features/budget_levels/budget_day_sync.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/calendar_day_bloc.dart';

/// Holds each day's activity read until the test releases it.
class _GatedActivities extends Fake implements GetUserActivityUsecase {
  final Map<DateTime, Completer<List<UserActivityEntity>>> gates = {};

  @override
  Future<List<UserActivityEntity>> getUserActivityByDay(
    DateTime day, {
    int dayStartOffsetHours = 0,
    int dayStartOffsetMinutes = 0,
  }) => gates.putIfAbsent(day, Completer.new).future;
}

class _NoActivities extends Fake implements GetUserActivityUsecase {
  @override
  Future<List<UserActivityEntity>> getUserActivityByDay(
    DateTime day, {
    int dayStartOffsetHours = 0,
    int dayStartOffsetMinutes = 0,
  }) async => [];
}

class _NoIntakes extends Fake implements GetIntakeUsecase {
  @override
  Future<List<IntakeEntity>> getBreakfastIntakeByDay(
    DateTime day, {
    int dayStartOffsetHours = 0,
    int dayStartOffsetMinutes = 0,
  }) async => [];

  @override
  Future<List<IntakeEntity>> getLunchIntakeByDay(
    DateTime day, {
    int dayStartOffsetHours = 0,
    int dayStartOffsetMinutes = 0,
  }) async => [];

  @override
  Future<List<IntakeEntity>> getDinnerIntakeByDay(
    DateTime day, {
    int dayStartOffsetHours = 0,
    int dayStartOffsetMinutes = 0,
  }) async => [];

  @override
  Future<List<IntakeEntity>> getSnackIntakeByDay(
    DateTime day, {
    int dayStartOffsetHours = 0,
    int dayStartOffsetMinutes = 0,
  }) async => [];

  @override
  Future<List<IntakeEntity>> getSupplementIntakeByDay(
    DateTime day, {
    int dayStartOffsetHours = 0,
    int dayStartOffsetMinutes = 0,
  }) async => [];
}

class _DayNamingTrackedDays extends Fake implements GetTrackedDayUsecase {
  @override
  Future<TrackedDayEntity?> getTrackedDay(DateTime day) async =>
      TrackedDayEntity(day: day, calorieGoal: 2000, caloriesTracked: 0);
}

class _Config extends Fake implements GetConfigUsecase {
  @override
  Future<ConfigEntity> getConfig() async =>
      const ConfigEntity(true, true, false, AppThemeEntity.system);
}

class _Unused1 extends Fake implements DeleteIntakeUsecase {}

class _Unused2 extends Fake implements DeleteUserActivityUsecase {}

class _Unused3 extends Fake implements AddTrackedDayUsecase {}

class _Unused4 extends Fake implements UpdateIntakeUsecase {}

class _Unused5 extends Fake implements UpdateUserActivityUsecase {}

class _Unused6 extends Fake implements AddConfigUsecase {}

CalendarDayBloc _bloc(GetUserActivityUsecase activities) => CalendarDayBloc(
  activities,
  _NoIntakes(),
  _Unused1(),
  _Unused2(),
  _DayNamingTrackedDays(),
  _Unused3(),
  _Unused4(),
  _Unused5(),
  _Config(),
  _Unused6(),
);

void main() {
  // The reported dates: old profile picked Dec 2, today is Dec 28.
  final pickedDay = DateTime(2026, 12, 2);
  final today = DateTime(2026, 12, 28);

  test('reset on profile switch clears the picked day; add target '
      'falls back to today, then diary reload unifies on today', () async {
    final bloc = _bloc(_NoActivities());
    addTearDown(bloc.close);

    // Old profile: user picks 12/2 in the diary.
    bloc.add(LoadCalendarDayEvent(pickedDay));
    await pumpEventQueue();
    expect(bloc.currentDay, pickedDay);
    expect(bloc.state, isA<CalendarDayLoaded>());

    // Profile switch / onboarding exit (reloadTabBlocs).
    bloc.add(const ResetCalendarDayEvent());
    await pumpEventQueue();
    expect(bloc.currentDay, isNull);
    expect(bloc.state, isA<CalendarDayInitial>());

    // FAB add target before the diary reloads: today at noon,
    // never the stale 12/2 （补记）.
    expect(
      resolveAddTargetMoment(diarySelectedDay: bloc.currentDay, today: today),
      DateTime(2026, 12, 28, 12),
    );

    // Recreated DiaryPage sees Initial and loads its selected
    // day (today); currentDay and the shown day now agree.
    bloc.add(LoadCalendarDayEvent(today));
    await pumpEventQueue();
    expect(bloc.currentDay, today);
    expect((bloc.state as CalendarDayLoaded).day, today);
    expect(
      resolveAddTargetMoment(diarySelectedDay: bloc.currentDay, today: today),
      DateTime(2026, 12, 28, 12),
    );
  });

  test('an in-flight load of the old profile day finishing after '
      'the reset does not resurrect it', () async {
    final activities = _GatedActivities();
    final bloc = _bloc(activities);
    addTearDown(bloc.close);

    bloc.add(LoadCalendarDayEvent(pickedDay));
    await pumpEventQueue();
    bloc.add(const ResetCalendarDayEvent());
    await pumpEventQueue();
    expect(bloc.currentDay, isNull);

    activities.gates[pickedDay]!.complete([]);
    await pumpEventQueue();
    expect(bloc.currentDay, isNull);
    expect(bloc.state, isA<CalendarDayInitial>());
  });

  test('refresh after reset is a no-op (nothing to refresh)', () async {
    final bloc = _bloc(_NoActivities());
    addTearDown(bloc.close);

    bloc.add(LoadCalendarDayEvent(pickedDay));
    await pumpEventQueue();
    bloc.add(const ResetCalendarDayEvent());
    await pumpEventQueue();
    bloc.add(const RefreshCalendarDayEvent());
    await pumpEventQueue();
    expect(bloc.currentDay, isNull);
    expect(bloc.state, isA<CalendarDayInitial>());
  });

  group('source guards', () {
    test('reloadTabBlocs resets the calendar day, never refreshes', () {
      final src = File(
        'lib/features/profile/presentation/utils/'
        'profile_switch_coordinator.dart',
      ).readAsStringSync();
      final reload = src.substring(src.indexOf('static void reloadTabBlocs'));
      expect(reload, contains('ResetCalendarDayEvent'));
      expect(reload, isNot(contains('RefreshCalendarDayEvent')));
    });

    test('diary reloads its selected day from Initial', () {
      final src = File('lib/features/diary/diary_page.dart').readAsStringSync();
      expect(src, contains('state is CalendarDayInitial'));
      expect(src, contains('LoadCalendarDayEvent(_selectedDate)'));
    });

    test('FAB add target follows CalendarDayBloc.currentDay', () {
      final src = File(
        'lib/core/presentation/main_screen.dart',
      ).readAsStringSync();
      expect(
        src,
        contains('diarySelectedDay: locator<CalendarDayBloc>().currentDay'),
      );
    });
  });
}
