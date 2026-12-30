import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/data/data_source/remote_search_cache_data_source.dart';
import 'package:opennutritracker/core/data/data_source/tracked_day_data_source.dart';
import 'package:opennutritracker/core/data/dbo/tracked_day_dbo.dart';
import 'package:opennutritracker/core/data/repository/tracked_day_repository.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/domain/usecase/add_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/add_tracked_day_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_kcal_goal_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_macro_goal_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_tracked_day_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/set_day_boundary_usecase.dart';
import 'package:opennutritracker/core/utils/calc/sodium_dual_goal.dart';
import 'package:opennutritracker/core/utils/hive_db_provider.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';
import 'package:opennutritracker/features/settings/presentation/bloc/settings_bloc.dart';

/// Row21 P1-13-01 personal sodium goal, fix26.40.
/// Full branches: settings save/reset, candidate prompt, diary and
/// 守线 dual lines, strict public <2000 unchanged, history locking,
/// carry-forward to a newly created day, estimate two-layer wording.
class _FakeDataSource extends TrackedDayDataSource {
  _FakeDataSource(this.rows) : super(HiveDBProvider());
  final List<TrackedDayDBO> rows;

  @override
  Future<List<TrackedDayDBO>> getAllTrackedDays() async => List.of(rows);

  @override
  Future<TrackedDayDBO?> getTrackedDay(DateTime day) async {
    for (final r in rows) {
      if (r.day.year == day.year &&
          r.day.month == day.month &&
          r.day.day == day.day) {
        return r;
      }
    }
    return null;
  }

  @override
  Future<bool> saveTrackedDayIfAbsent(TrackedDayDBO dbo) async {
    if (await getTrackedDay(dbo.day) != null) return false;
    rows.add(dbo);
    return true;
  }
}

TrackedDayDBO _row(
  DateTime day, {
  double? sodiumGoal,
  double? fibreGoal,
  double calorieGoal = 2100,
}) => TrackedDayDBO(
  day: day,
  calorieGoal: calorieGoal,
  caloriesTracked: 0,
  carbsGoal: 260,
  carbsTracked: 0,
  fatGoal: 70,
  fatTracked: 0,
  proteinGoal: 105,
  proteinTracked: 0,
  sodiumGoal: sodiumGoal,
  fibreGoal: fibreGoal,
);

MealEntity _meal({double? sodium100, bool estimated = false}) => MealEntity(
  code: null,
  name: 'test',
  brands: null,
  url: null,
  mealQuantity: '100',
  mealUnit: 'g',
  servingQuantity: null,
  servingUnit: null,
  servingSize: null,
  source: MealSourceEntity.custom,
  nutriments: MealNutrimentsEntity(
    energyKcal100: null,
    carbohydrates100: null,
    fat100: null,
    proteins100: null,
    sugars100: null,
    saturatedFat100: null,
    fiber100: null,
    sodium100: sodium100,
    estimatedNutrientIds: estimated ? const ['sodium'] : null,
  ),
);

IntakeEntity _intake(double sodiumMg, DateTime day) => IntakeEntity(
  id: 'x$sodiumMg-${day.day}',
  unit: 'g',
  amount: 100,
  type: IntakeTypeEntity.lunch,
  meal: _meal(sodium100: sodiumMg),
  dateTime: day,
);

void main() {
  const zh = Locale('zh');
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final tomorrow = today.add(const Duration(days: 1));

  group('carry-forward: personal goal survives into a new day', () {
    test('tomorrow created day inherits sodium 1900 + other goals, '
        'calorie goal stays caller-supplied', () async {
      final ds = _FakeDataSource([
        _row(today, sodiumGoal: 1900, fibreGoal: 30),
      ]);
      final repo = TrackedDayRepository(ds);
      final created = await repo.addNewTrackedDayIfAbsent(
        tomorrow,
        2200,
        275,
        73,
        110,
      );
      expect(created, isTrue);
      final row = await ds.getTrackedDay(tomorrow);
      expect(row?.sodiumGoal, 1900);
      expect(row?.fibreGoal, 30);
      expect(row?.calorieGoal, 2200);
    });

    test('today created day inherits from yesterday', () async {
      final ds = _FakeDataSource([_row(yesterday, sodiumGoal: 1900)]);
      final repo = TrackedDayRepository(ds);
      await repo.addNewTrackedDayIfAbsent(today, 2200, 275, 73, 110);
      expect((await ds.getTrackedDay(today))?.sodiumGoal, 1900);
    });

    test('reset (nearest prior null) does not resurrect older goal', () async {
      final ds = _FakeDataSource([
        _row(today.subtract(const Duration(days: 2)), sodiumGoal: 1900),
        _row(yesterday, sodiumGoal: null),
      ]);
      final repo = TrackedDayRepository(ds);
      await repo.addNewTrackedDayIfAbsent(today, 2200, 275, 73, 110);
      expect((await ds.getTrackedDay(today))?.sodiumGoal, isNull);
    });

    test('existing row untouched; history day keeps its own goal', () async {
      final ds = _FakeDataSource([
        _row(yesterday, sodiumGoal: null),
        _row(today, sodiumGoal: 1900),
      ]);
      final repo = TrackedDayRepository(ds);
      final created = await repo.addNewTrackedDayIfAbsent(
        yesterday,
        9999,
        1,
        1,
        1,
      );
      expect(created, isFalse);
      expect((await ds.getTrackedDay(yesterday))?.sodiumGoal, isNull);
      expect((await ds.getTrackedDay(yesterday))?.calorieGoal, 2100);
    });

    test('settings read: today row absent falls back to prior goal, '
        'today row present wins', () async {
      SettingsBloc bloc(_FakeDataSource ds) => SettingsBloc(
        _FakeGetConfig(),
        _FakeAddConfig(),
        _FakeAddTrackedDay(),
        _FakeGetKcal(),
        _FakeGetMacro(),
        _FakeRemoteCache(),
        GetTrackedDayUsecase(TrackedDayRepository(ds)),
        _FakeSetBoundary(),
      );
      final absent = bloc(_FakeDataSource([_row(yesterday, sodiumGoal: 1900)]));
      expect((await absent.getTodayTrackedDay(today))?.sodiumGoal, 1900);
      final present = bloc(
        _FakeDataSource([
          _row(yesterday, sodiumGoal: 1900),
          _row(today, sodiumGoal: 1800),
        ]),
      );
      expect((await present.getTodayTrackedDay(today))?.sodiumGoal, 1800);
      final none = bloc(_FakeDataSource([]));
      expect(await none.getTodayTrackedDay(today), isNull);
    });
  });

  group('candidate prompt two-layer estimate wording', () {
    List<UlWarning> warn({
      required double daySodium,
      required double? candidateSodium,
      bool candidateEstimated = false,
    }) => ulWarningsForCandidate(
      todayIntakes: [_intake(daySodium, today)],
      candidate: _meal(
        sodium100: candidateSodium,
        estimated: candidateEstimated,
      ),
      candidateGrams: 100,
      candidateIsSupplement: false,
      day: today,
      targetIsToday: true,
      personalSodiumGoalMg: 1900,
    );

    test('estimate crossing personal goal is labelled, not judged over', () {
      final w = warn(
        daySodium: 1800,
        candidateSodium: 150,
        candidateEstimated: true,
      ).firstWhere((w) => w.nutrientId == 'sodium');
      final t = w.text(zh, isSupplement: false);
      expect(t, contains('含估算约 1950mg'));
      expect(t, isNot(contains('超个人目标 50mg')));
      expect(t, contains('未超个人目标'));
    });

    test('measured over personal + estimate: over stays, estimate shown', () {
      final w = warn(
        daySodium: 1950,
        candidateSodium: 100,
        candidateEstimated: true,
      ).firstWhere((w) => w.nutrientId == 'sodium');
      final t = w.text(zh, isSupplement: false);
      expect(t, contains('超个人目标 50mg'));
      expect(t, contains('含估算约 2050mg'));
      expect(t, contains('未跨公共线'));
      expect(t, contains('含估算可能超上限'));
    });

    test('unknown candidate sodium: dual line marked incomplete', () {
      final w = warn(
        daySodium: 1800,
        candidateSodium: null,
      ).firstWhere((w) => w.nutrientId == 'sodium');
      final t = w.text(zh, isSupplement: false);
      expect(t, contains('实际可能更高'));
      expect(t, contains('含量未知'));
    });

    test('measured candidate 1000+950 dual unchanged', () {
      final w = warn(
        daySodium: 1000,
        candidateSodium: 950,
      ).firstWhere((w) => w.nutrientId == 'sodium');
      final t = w.text(zh, isSupplement: false);
      expect(t, contains('超个人目标 50mg'));
      expect(t, contains('未跨公共线'));
    });
  });

  group('boundaries locked', () {
    test('1899/1900/1950/2000/2001 + personal above public', () {
      String dual(double total, {double personal = 1900}) =>
          sodiumDualGoalText(zh, totalMg: total, personalMg: personal)!;
      expect(dual(1899), contains('未超个人目标（还差 1mg）'));
      expect(dual(1900), contains('恰达个人目标，未超'));
      expect(dual(1950), contains('超个人目标 50mg'));
      expect(dual(2000), contains('恰达 2000mg，不满足严格上限'));
      expect(dual(2001), contains('已跨公共线（超线 1mg）'));
      expect(dual(2100, personal: 2300), contains('未超个人目标'));
      expect(dual(2100, personal: 2300), contains('已跨公共线'));
      expect(sodiumDualGoalText(zh, totalMg: 1950, personalMg: null), isNull);
    });

    test('BUILD three places fix26.40', () {
      for (final path in [
        'lib/core/utils/app_const.dart',
        'lib/features/diary/presentation/widgets/panel_compute_cache.dart',
        'web/index.html',
      ]) {
        expect(
          File(path).readAsStringSync(),
          contains('20261227-17.fix26.40'),
          reason: path,
        );
      }
    });
  });
}

class _FakeGetConfig extends Fake implements GetConfigUsecase {}

class _FakeAddConfig extends Fake implements AddConfigUsecase {}

class _FakeAddTrackedDay extends Fake implements AddTrackedDayUsecase {}

class _FakeGetKcal extends Fake implements GetKcalGoalUsecase {}

class _FakeGetMacro extends Fake implements GetMacroGoalUsecase {}

class _FakeRemoteCache extends Fake implements RemoteSearchCacheDataSource {}

class _FakeSetBoundary extends Fake implements SetDayBoundaryUsecase {}
