import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/data/dbo/user_dbo.dart';
import 'package:opennutritracker/core/domain/entity/profile_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_gender_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_pal_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_weight_goal_entity.dart';
import 'package:opennutritracker/core/domain/usecase/delete_profile_usecase.dart';
import 'package:opennutritracker/features/trends/presentation/bloc/trends_bloc.dart';

String src(String p) => File(p).readAsStringSync();

void main() {
  test('default LoadTrendsEvent keeps last picked range (30 not 7)', () {
    // Page recreation after a profile switch fires the default event;
    // it must not snap the chip back to 7.
    expect(const LoadTrendsEvent().rangeDays, isNull);
    expect(const LoadTrendsEvent(rangeDays: 30).rangeDays, 30);
    final bloc = src('lib/features/trends/presentation/bloc/trends_bloc.dart');
    expect(bloc, contains('event.rangeDays ?? _rangeDays ?? 7'));
  });

  test(
    'paste + competitor import clear demo, dialog scrollable+identified',
    () {
      final settings = src('lib/features/settings/settings_screen.dart');
      expect(settings, contains('clearDemoBeforeRealImport'));
      expect(settings, contains("identifier: 'paste-import-confirm'"));
      expect(settings, contains('SingleChildScrollView'));
      final competitor = src(
        'lib/features/settings/presentation/widgets/'
        'competitor_csv_import_dialog.dart',
      );
      expect(competitor, contains('clearDemoBeforeRealImport'));
    },
  );

  test('delete fallback combo: empty first, onboarded second wins', () async {
    ProfileEntity p(String id) => ProfileEntity(
      id: id,
      name: id,
      createdAt: DateTime(2026),
      boxSuffix: id,
    );
    final empty = p('empty');
    final onboarded = p('onboarded');
    final picked = await DeleteProfileUsecase.pickFallback([
      empty,
      onboarded,
    ], (candidate) async => candidate.id == 'onboarded');
    expect(picked.id, 'onboarded');
    // All empty: first other (onboarding is then unavoidable).
    final pickedEmpty = await DeleteProfileUsecase.pickFallback([
      empty,
      onboarded,
    ], (_) async => false);
    expect(pickedEmpty.id, 'empty');
  });

  test('weekly rate survives user DBO round-trip; switch writes no user', () {
    final user = UserEntity(
      birthday: DateTime(1990),
      heightCM: 175,
      weightKG: 70,
      gender: UserGenderEntity.male,
      goal: UserWeightGoalEntity.loseWeight,
      pal: UserPALEntity.lowActive,
      weeklyWeightGoalKg: -0.25,
    );
    final restored = UserEntity.fromUserDBO(UserDBO.fromUserEntity(user));
    expect(restored.weeklyWeightGoalKg, -0.25);
    // No migration/switch path nulls the rate: the only assignments
    // are the profile dialog's explicit set/clear.
    final coordinator = src(
      'lib/features/profile/presentation/utils/'
      'profile_switch_coordinator.dart',
    );
    expect(coordinator, isNot(contains('weeklyWeightGoalKg')));
  });

  test('BUILD three places fix26.55', () {
    for (final p in [
      'lib/core/utils/app_const.dart',
      'lib/features/diary/presentation/widgets/panel_compute_cache.dart',
      'web/index.html',
    ]) {
      expect(src(p), contains('20261227-17.fix26.55'), reason: p);
    }
  });
}
