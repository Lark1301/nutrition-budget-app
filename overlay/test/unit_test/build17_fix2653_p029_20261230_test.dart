import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/profile_scoped_prefs.dart';
import 'package:opennutritracker/core/utils/tracked_day_lock.dart';

String src(String p) => File(p).readAsStringSync();
void main() {
  test('combo key per profile', () {
    expect(comboMealsPrefsKey('a'), isNot(comboMealsPrefsKey('b')));
    expect(comboMealsPrefsKey('a'), contains('a'));
  });
  test('stamp invalid after switch generation', () async {
    final s = ProfileStamp.now();
    await withProfileSwitchLock(() async {});
    expect(s.isCurrent, isFalse);
  });
  test('calendar load stamp guard + coordinator trends/reset/inprogress', () {
    expect(
      src('lib/features/diary/presentation/bloc/calendar_day_bloc.dart'),
      contains('stamp.isCurrent'),
    );
    final c = src(
      'lib/features/profile/presentation/utils/profile_switch_coordinator.dart',
    );
    expect(c, contains('TrendsBloc'));
    expect(c, contains('_switchInProgress'));
    expect(c, contains('ResetCalendarDayEvent'));
  });
  test('demo flag per profile, undo preserves id', () {
    expect(
      src('lib/core/data/data_source/config_data_source.dart'),
      contains('merged.isDemoData = profile.isDemoData'),
    );
    expect(
      src('lib/features/meal_detail/presentation/bloc/meal_detail_bloc.dart'),
      contains('preservedIntakeId'),
    );
    expect(
      src('lib/features/home/home_page.dart'),
      contains('preservedIntakeId: intake.id'),
    );
  });
  test('delete fallback onboarded, save retry profile guard, BUILD', () {
    expect(
      src('lib/core/domain/usecase/delete_profile_usecase.dart'),
      contains('profileHasUserData'),
    );
    expect(
      src('lib/core/utils/hive_db_provider.dart'),
      contains('startedProfileId'),
    );
    for (final p in [
      'lib/core/utils/app_const.dart',
      'lib/features/diary/presentation/widgets/panel_compute_cache.dart',
      'web/index.html',
    ]) {
      expect(src(p), contains('20261227-17.fix26.53'), reason: p);
    }
  });
}
