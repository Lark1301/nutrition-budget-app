import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/data/dbo/favourite_meal_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_nutriments_dbo.dart';
import 'package:opennutritracker/core/data/repository/tracked_day_repository.dart';
import 'package:opennutritracker/core/data/repository/user_repository.dart';
import 'package:opennutritracker/core/data/repository/weight_log_repository.dart';
import 'package:opennutritracker/core/domain/entity/tracked_day_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_gender_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_pal_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_weight_goal_entity.dart';
import 'package:opennutritracker/core/domain/entity/weight_log_entity.dart';
import 'package:opennutritracker/core/domain/usecase/delete_weight_log_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_tracked_day_usecase.dart';
import 'package:opennutritracker/core/utils/off_micronutrient_repair.dart';

// fix26.63 group 4 (candidate denominator), group 3 shared
// favourite repair, group 7 delete-on-logical-day. New APIs, so
// this file does not compile on fix26.62 — that is the pre-fix
// reproduction for these three; the observation file carries the
// assertion-level failures for the rest.
class _FakeTrackedRepo extends Fake implements TrackedDayRepository {
  _FakeTrackedRepo(this.rows);
  final List<TrackedDayEntity> rows;

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Future<TrackedDayEntity?> getTrackedDay(DateTime day) async {
    for (final row in rows) {
      if (_sameDay(row.day, day)) return row;
    }
    return null;
  }

  @override
  Future<TrackedDayEntity?> getNearestPriorTrackedDay(DateTime day) async {
    TrackedDayEntity? best;
    for (final row in rows) {
      final rowDay = DateTime(row.day.year, row.day.month, row.day.day);
      if (rowDay.isBefore(DateTime(day.year, day.month, day.day)) &&
          (best == null || rowDay.isAfter(best.day))) {
        best = row;
      }
    }
    return best;
  }
}

class _FakeWeightRepo extends Fake implements WeightLogRepository {
  final List<WeightLogEntity> entries = [];
  @override
  Future<void> addEntry(WeightLogEntity entry) async => entries.add(entry);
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

TrackedDayEntity _row(DateTime day, double kcal, {double? sodium}) =>
    TrackedDayEntity(
      day: day,
      calorieGoal: kcal,
      caloriesTracked: 0,
      sodiumGoal: sodium,
    );

void main() {
  group('4 resolveCandidateGoals mirrors the write path', () {
    // Prior stored day: 2000 kcal, personal sodium 1900.
    // Recomputed today fallback: 3000 kcal.
    final prior = _row(DateTime(2026, 12, 20), 2000, sodium: 1900);
    final now = DateTime(2026, 12, 30, 12);
    Future<double?> fallback() async => 3000;

    test('row present: row goals win (past row 1800)', () async {
      final usecase = GetTrackedDayUsecase(
        _FakeTrackedRepo([prior, _row(DateTime(2026, 12, 25), 1800, sodium: 1700)]),
      );
      final goals = await usecase.resolveCandidateGoals(
        DateTime(2026, 12, 25),
        fallbackCalorieGoal: fallback,
        now: now,
      );
      expect(goals.calorieGoal, 1800);
      expect(goals.sodiumGoal, 1700);
      expect(goals.trackedDay?.calorieGoal, 1800);
    });

    test('no row, past day: inherits prior 2000, not today 3000', () async {
      final usecase = GetTrackedDayUsecase(_FakeTrackedRepo([prior]));
      final goals = await usecase.resolveCandidateGoals(
        DateTime(2026, 12, 25),
        fallbackCalorieGoal: fallback,
        now: now,
      );
      expect(goals.calorieGoal, 2000);
      expect(goals.sodiumGoal, 1900);
      expect(goals.trackedDay, isNull);
    });

    test('no row, today: recomputed 3000, sodium still inherited', () async {
      final usecase = GetTrackedDayUsecase(_FakeTrackedRepo([prior]));
      final goals = await usecase.resolveCandidateGoals(
        DateTime(2026, 12, 30),
        fallbackCalorieGoal: fallback,
        now: now,
      );
      expect(goals.calorieGoal, 3000);
      expect(goals.sodiumGoal, 1900);
    });

    test('no row, future day: recomputed 3000, sodium inherited', () async {
      final usecase = GetTrackedDayUsecase(_FakeTrackedRepo([prior]));
      final goals = await usecase.resolveCandidateGoals(
        DateTime(2027, 1, 5),
        fallbackCalorieGoal: fallback,
        now: now,
      );
      expect(goals.calorieGoal, 3000);
      expect(goals.sodiumGoal, 1900);
    });

    test('no row, past day, no prior: fallback, no sodium goal', () async {
      final usecase = GetTrackedDayUsecase(_FakeTrackedRepo(const []));
      final goals = await usecase.resolveCandidateGoals(
        DateTime(2026, 12, 25),
        fallbackCalorieGoal: fallback,
        now: now,
      );
      expect(goals.calorieGoal, 3000);
      expect(goals.sodiumGoal, isNull);
    });
  });

  group('3 repairFavourite shared by both import legs', () {
    FavouriteMealDBO favourite({int? dataVersion, double sodium = 0.4}) =>
        FavouriteMealDBO(
          meal: MealDBO(
            code: '123',
            name: 'OFF food',
            brands: null,
            thumbnailImageUrl: null,
            mainImageUrl: null,
            url: null,
            mealQuantity: null,
            mealUnit: 'g',
            servingQuantity: null,
            servingUnit: null,
            servingSize: null,
            source: MealSourceDBO.off,
            dataVersion: dataVersion,
            nutriments: MealNutrimentsDBO(
              energyKcal100: 250,
              carbohydrates100: 30,
              fat100: 10,
              proteins100: 8,
              sugars100: 12,
              saturatedFat100: 4,
              fiber100: 2,
              sodium100: sodium,
              extraNutrients100: const {'vitaminK2': 30},
            ),
          ),
          addedAt: DateTime(2026, 12, 1),
        );

    test('unstamped OFF favourite sodium 0.4 -> 400, addedAt kept', () {
      final repaired = OffMicronutrientRepair.repairFavourite(favourite());
      expect(repaired.meal.nutriments.sodium100, 400);
      expect(repaired.meal.nutriments.extraNutrients100, {'vitaminK2': 30});
      expect(repaired.addedAt, DateTime(2026, 12, 1));
      final again = OffMicronutrientRepair.repairFavourite(repaired);
      expect(identical(again, repaired), isTrue);
    });

    test('stamped favourite passes through untouched', () {
      final stamped = favourite(
        dataVersion: MealDBO.dataVersionOffMicronutrientsInAppUnits,
        sodium: 400,
      );
      expect(
        identical(OffMicronutrientRepair.repairFavourite(stamped), stamped),
        isTrue,
      );
    });
  });

  group('7 delete reverts against the logical today', () {
    test('deleting logical-today log at 02:00 reverts profile', () async {
      final repo = _FakeWeightRepo()
        ..entries.addAll([
          WeightLogEntity(date: DateTime(2026, 12, 28), weightKg: 70),
          WeightLogEntity(date: DateTime(2026, 12, 29), weightKg: 71),
        ]);
      final users = _FakeUserRepo(
        UserEntity(
          birthday: DateTime(1990, 1, 1),
          heightCM: 175,
          weightKG: 71,
          gender: UserGenderEntity.male,
          goal: UserWeightGoalEntity.maintainWeight,
          pal: UserPALEntity.sedentary,
        ),
      );
      final usecase = DeleteWeightLogUsecase(
        repo,
        userRepository: users,
        boundaryMinutes: () async => 240,
        clock: () => DateTime(2026, 12, 30, 2),
      );
      await usecase.deleteEntry(repo.entries.last);
      expect(users.user.weightKG, 70.0);
    });

    test('future log under logical today never touches profile', () async {
      final repo = _FakeWeightRepo()
        ..entries.addAll([
          WeightLogEntity(date: DateTime(2026, 12, 29), weightKg: 71),
          WeightLogEntity(date: DateTime(2026, 12, 30), weightKg: 72),
        ]);
      final users = _FakeUserRepo(
        UserEntity(
          birthday: DateTime(1990, 1, 1),
          heightCM: 175,
          weightKG: 71,
          gender: UserGenderEntity.male,
          goal: UserWeightGoalEntity.maintainWeight,
          pal: UserPALEntity.sedentary,
        ),
      );
      final usecase = DeleteWeightLogUsecase(
        repo,
        userRepository: users,
        boundaryMinutes: () async => 240,
        clock: () => DateTime(2026, 12, 30, 2),
      );
      // 12-30 is still future relative to the logical today 12-29.
      await usecase.deleteEntry(repo.entries.last);
      expect(users.user.weightKG, 71.0);
    });
  });
}
