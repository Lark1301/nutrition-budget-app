import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/data/repository/user_repository.dart';
import 'package:opennutritracker/core/data/repository/weight_log_repository.dart';
import 'package:opennutritracker/core/domain/entity/user_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_gender_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_pal_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_weight_goal_entity.dart';
import 'package:opennutritracker/core/domain/entity/weight_log_entity.dart';
import 'package:opennutritracker/core/domain/usecase/add_weight_log_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/delete_weight_log_usecase.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/fix23_rules.dart';

// Row26 S10-4 weight history (supervision 2026-12-30): per-day locked
// weight, history never backfilled from current profile, per-kg
// warning caliber, locked weight/date labelled. Full-entry inventory:
// panels (daily/budget), UL warning lines, quick weight, profile,
// trends date entry, weight history add/delete, onboarding,
// profile-completeness, zip/full-backup import, demo seed.

class _FakeWeightRepo extends Fake implements WeightLogRepository {
  final List<WeightLogEntity> entries = [];
  @override
  Future<void> addEntry(WeightLogEntity entry) async {
    entries.removeWhere(
      (e) =>
          e.date.year == entry.date.year &&
          e.date.month == entry.date.month &&
          e.date.day == entry.date.day,
    );
    entries.add(entry);
  }

  @override
  Future<List<WeightLogEntity>> getAllEntries() async => List.of(entries);
  @override
  Future<void> deleteEntry(DateTime date) async {
    entries.removeWhere(
      (e) =>
          e.date.year == date.year &&
          e.date.month == date.month &&
          e.date.day == date.day,
    );
  }
}

class _FakeUserRepo extends Fake implements UserRepository {
  _FakeUserRepo(this.user);
  UserEntity user;
  @override
  Future<UserEntity> getUserData() async => user;
  @override
  Future<void> updateUserData(UserEntity userEntity) async => user = userEntity;
}

UserEntity _user(double kg) => UserEntity(
  birthday: DateTime(1990, 1, 1),
  heightCM: 175,
  weightKG: kg,
  gender: UserGenderEntity.male,
  goal: UserWeightGoalEntity.maintainWeight,
  pal: UserPALEntity.sedentary,
);

void main() {
  test('BUILD fix26.46 three places', () {
    expect(AppConst.buildTag, '20261227-17.fix26.46');
    expect(
      File(
        'lib/features/diary/presentation/widgets/panel_compute_cache.dart',
      ).readAsStringSync(),
      contains('20261227-17.fix26.46'),
    );
    expect(
      File('web/index.html').readAsStringSync(),
      contains('20261227-17.fix26.46'),
    );
  });

  test('locked weight: latest on/before day, later log never backfills', () {
    final entries = [
      (date: DateTime(2026, 12, 20), kg: 70.0),
      (date: DateTime(2026, 12, 29), kg: 80.0),
    ];
    final hist = resolveLockedWeight(
      entries: entries,
      day: DateTime(2026, 12, 25),
      profileKg: 80,
      today: DateTime(2026, 12, 30),
    );
    expect(hist.$1, 70.0);
    expect(hist.$2, contains('2026-12-20'));
    // Before first log: pending, current profile must not backfill.
    final before = resolveLockedWeight(
      entries: entries,
      day: DateTime(2026, 12, 19),
      profileKg: 80,
      today: DateTime(2026, 12, 30),
    );
    expect(before.$1, isNull);
    // No logs at all: labelled profile fallback.
    final none = resolveLockedWeight(
      entries: const [],
      day: DateTime(2026, 12, 25),
      profileKg: 80,
      today: DateTime(2026, 12, 30),
    );
    expect(none.$1, 80.0);
    expect(none.$2, contains('资料'));
  });

  test('future-only log does not block today profile fallback', () {
    final r = resolveLockedWeight(
      entries: [(date: DateTime(2027, 1, 5), kg: 60.0)],
      day: DateTime(2026, 12, 30),
      profileKg: 80,
      today: DateTime(2026, 12, 30),
    );
    expect(r.$1, 80.0);
  });

  test('locked label localised es/en/hant, weight+date named', () {
    final entries = [(date: DateTime(2026, 12, 20), kg: 70.0)];
    final es = resolveLockedWeight(
      entries: entries,
      day: DateTime(2026, 12, 25),
      profileKg: 80,
      today: DateTime(2026, 12, 30),
      languageCode: 'es',
    );
    expect(es.$2, contains('70.0'));
    expect(es.$2, contains('2026-12-20'));
    expect(es.$2, isNot(contains('当日锁定')));
    final en = resolveLockedWeight(
      entries: entries,
      day: DateTime(2026, 12, 25),
      profileKg: 80,
      today: DateTime(2026, 12, 30),
      languageCode: 'en',
    );
    expect(en.$2.toLowerCase(), contains('weight'));
    final pendingEs = resolveLockedWeight(
      entries: entries,
      day: DateTime(2026, 12, 19),
      profileKg: 80,
      today: DateTime(2026, 12, 30),
      languageCode: 'es',
    );
    expect(pendingEs.$1, isNull);
    expect(pendingEs.$2, isNot(contains('待核')));
  });

  test('weight logged at 02:00 files under logical day (offset 4h)', () async {
    final repo = _FakeWeightRepo();
    final users = _FakeUserRepo(_user(70));
    final usecase = AddWeightLogUsecase(
      repo,
      users,
      boundaryMinutes: () async => 240,
      clock: () => DateTime(2026, 12, 30, 2),
    );
    await usecase.addEntry(
      WeightLogEntity(date: DateTime(2026, 12, 30), weightKg: 71),
    );
    // Logical today is 2026-12-29; entry must lock that day, and the
    // previous profile weight is preserved the logical day before.
    final byDay = {
      for (final e in repo.entries)
        '${e.date.year}-${e.date.month}-${e.date.day}': e.weightKg,
    };
    expect(byDay['2026-12-29'], 71.0);
    expect(byDay['2026-12-28'], 70.0);
    expect(users.user.weightKG, 71.0);
    final locked = resolveLockedWeight(
      entries: repo.entries.map((e) => (date: e.date, kg: e.weightKg)),
      day: DateTime(2026, 12, 29),
      profileKg: users.user.weightKG,
      today: DateTime(2026, 12, 29),
    );
    expect(locked.$1, 71.0);
  });

  test('backdated entry never touches profile; today entry syncs', () async {
    final repo = _FakeWeightRepo();
    final users = _FakeUserRepo(_user(80));
    final usecase = AddWeightLogUsecase(
      repo,
      users,
      clock: () => DateTime(2026, 12, 30, 12),
    );
    await usecase.addEntry(
      WeightLogEntity(date: DateTime(2026, 12, 20), weightKg: 70),
    );
    expect(users.user.weightKG, 80.0);
    await usecase.addEntry(
      WeightLogEntity(date: DateTime(2026, 12, 30), weightKg: 81),
    );
    expect(users.user.weightKG, 81.0);
    // History still locks 70 on 12-25, not rewritten by 81.
    final hist = resolveLockedWeight(
      entries: repo.entries.map((e) => (date: e.date, kg: e.weightKg)),
      day: DateTime(2026, 12, 25),
      profileKg: users.user.weightKG,
      today: DateTime(2026, 12, 30),
    );
    expect(hist.$1, 70.0);
  });

  test(
    'deleting latest log reverts profile to earlier locked weight',
    () async {
      final repo = _FakeWeightRepo()
        ..entries.addAll([
          WeightLogEntity(date: DateTime(2026, 12, 20), weightKg: 70),
          WeightLogEntity(date: DateTime(2026, 12, 30), weightKg: 81),
        ]);
      final users = _FakeUserRepo(_user(81));
      final usecase = DeleteWeightLogUsecase(
        repo,
        userRepository: users,
        clock: () => DateTime(2026, 12, 30, 12),
      );
      await usecase.deleteEntry(repo.entries.last);
      expect(users.user.weightKG, 70.0);
      // Deleting a historical entry while a later log stands: no change.
      final repo2 = _FakeWeightRepo()
        ..entries.addAll([
          WeightLogEntity(date: DateTime(2026, 12, 20), weightKg: 70),
          WeightLogEntity(date: DateTime(2026, 12, 30), weightKg: 81),
        ]);
      final users2 = _FakeUserRepo(_user(81));
      await DeleteWeightLogUsecase(
        repo2,
        userRepository: users2,
        clock: () => DateTime(2026, 12, 30, 12),
      ).deleteEntry(repo2.entries.first);
      expect(users2.user.weightKG, 81.0);
    },
  );
}
