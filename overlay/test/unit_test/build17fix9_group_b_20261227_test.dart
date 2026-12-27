import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/data/repository/intake_repository.dart';
import 'package:opennutritracker/core/domain/entity/body_weight_unit_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/domain/entity/tracked_day_entity.dart';
import 'package:opennutritracker/core/domain/entity/water_intake_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_tracked_day_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_user_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_water_intake_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_weight_log_usecase.dart';
import 'package:opennutritracker/core/utils/energy_unit_provider.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/home/presentation/widgets/quick_water_widget.dart';
import 'package:opennutritracker/features/trends/presentation/bloc/trends_bloc.dart';
import 'package:opennutritracker/features/trends/presentation/bloc/trends_live_totals.dart';
import 'package:opennutritracker/features/trends/presentation/trends_page.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:provider/provider.dart';

/// BUILD-17 residuals 2 + 4 (group B):
/// 2. Drinking chip vs total-water row: each surface names its
///    caliber and goal source (EFSA-derived seed vs user override).
/// 4. Trends macros vs diary same day: recorded day = has entries
///    (not kcal > 0), goal average only over days carrying a goal,
///    duplicate snapshot rows never double-count, trends water is
///    the chip's numerator (quick + meal liquids) by logical day.

IntakeEntity _intake({
  required DateTime at,
  String unit = 'g',
  double amount = 100,
  String name = 'test food',
  double? kcal100 = 300,
  double? carbs100 = 20,
  double? fat100 = 10,
  double? protein100 = 10,
}) => IntakeEntity(
  id: 'x${at.microsecondsSinceEpoch}$name',
  unit: unit,
  amount: amount,
  type: IntakeTypeEntity.breakfast,
  dateTime: at,
  meal: MealEntity(
    code: 'x',
    name: name,
    url: null,
    mealQuantity: null,
    mealUnit: unit,
    servingQuantity: null,
    servingUnit: null,
    servingSize: null,
    source: MealSourceEntity.custom,
    nutriments: MealNutrimentsEntity(
      energyKcal100: kcal100,
      carbohydrates100: carbs100,
      fat100: fat100,
      proteins100: protein100,
      sugars100: 0,
      saturatedFat100: 0,
      fiber100: 0,
    ),
  ),
);

TrackedDayEntity _row(
  DateTime day, {
  double calorieGoal = 2000,
  double? carbsGoal,
  double? fatGoal,
  double? proteinGoal,
}) => TrackedDayEntity(
  day: day,
  calorieGoal: calorieGoal,
  caloriesTracked: 9999, // stale snapshot; live totals must win
  carbsGoal: carbsGoal,
  carbsTracked: 999,
  fatGoal: fatGoal,
  fatTracked: 999,
  proteinGoal: proteinGoal,
  proteinTracked: 999,
);

class _FakeGetTrackedDayUsecase extends Fake implements GetTrackedDayUsecase {}

class _FakeGetWeightLogUsecase extends Fake implements GetWeightLogUsecase {}

class _FakeGetUserUsecase extends Fake implements GetUserUsecase {}

class _FakeGetConfigUsecase extends Fake implements GetConfigUsecase {}

class _FakeGetWaterIntakeUsecase extends Fake
    implements GetWaterIntakeUsecase {}

class _FakeIntakeRepository extends Fake implements IntakeRepository {}

class _SeededTrendsBloc extends TrendsBloc {
  _SeededTrendsBloc(TrendsLoaded seeded)
    : super(
        _FakeGetTrackedDayUsecase(),
        _FakeGetWeightLogUsecase(),
        _FakeGetUserUsecase(),
        _FakeGetConfigUsecase(),
        _FakeGetWaterIntakeUsecase(),
        _FakeIntakeRepository(),
      ) {
    emit(seeded);
  }

  @override
  void add(TrendsEvent event) {}
}

Future<void> _pumpTrends(WidgetTester tester, TrendsLoaded loaded) async {
  tester.view.physicalSize = const Size(1080, 8000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  locator.registerSingleton<TrendsBloc>(_SeededTrendsBloc(loaded));
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => EnergyUnitProvider(usesKilojoules: false),
      child: const MaterialApp(
        locale: Locale('zh'),
        localizationsDelegates: [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.supportedLocales,
        home: Scaffold(body: TrendsPage()),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  tearDown(() async => locator.reset());

  group('residual 4: live totals reconcile with diary', () {
    test('duplicate snapshot rows for one day count once, live wins', () {
      final day = DateTime(2026, 12, 27);
      final days = liveTrackedDays(
        snapshotDays: [
          _row(day, carbsGoal: 100),
          _row(day, carbsGoal: 200), // duplicate artefact, last wins
        ],
        intakes: [_intake(at: DateTime(2026, 12, 27, 12))],
        dayStartOffsetMinutes: 0,
      );
      expect(days, hasLength(1));
      expect(days.single.caloriesTracked, 300); // not 9999 snapshot
      expect(days.single.carbsTracked, 20);
      expect(days.single.carbsGoal, 200);
    });

    test('day-start offset: after-midnight intake files to prior day', () {
      final days = liveTrackedDays(
        snapshotDays: [_row(DateTime(2026, 12, 27), carbsGoal: 200)],
        intakes: [
          _intake(at: DateTime(2026, 12, 27, 12)),
          // 02:00 next calendar day, logical day is still the 27th
          // under a 04:00 boundary — same filing as the diary.
          _intake(at: DateTime(2026, 12, 28, 2)),
        ],
        dayStartOffsetMinutes: 240,
      );
      expect(days, hasLength(1));
      expect(days.single.day, DateTime(2026, 12, 27));
      expect(days.single.carbsTracked, 40);
    });

    test('drinking water by day = chip numerator, logical day', () {
      final byDay = drinkingWaterMlByDay(
        waterEntries: [
          WaterIntakeEntity(
            id: 'w1',
            dateTime: DateTime(2026, 12, 28, 2), // logical 27th
            amountMl: 350,
          ),
        ],
        intakes: [
          // Milk 500 ml in a meal counts 87% = 435, like the chip.
          _intake(
            at: DateTime(2026, 12, 27, 8),
            unit: 'ml',
            amount: 500,
            name: '牛奶',
          ),
          // Solid food moisture never counts toward drinking.
          _intake(at: DateTime(2026, 12, 27, 12), name: '西瓜'),
        ],
        dayStartOffsetMinutes: 240,
      );
      expect(byDay, {DateTime(2026, 12, 27): 785});
    });
  });

  group('residual 2: chip names caliber and goal source', () {
    Future<void> pumpChip(WidgetTester tester, {required bool custom}) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.supportedLocales,
          home: Scaffold(
            body: QuickWaterWidget(
              waterMlToday: 900,
              waterGoalMl: custom ? 2200 : 1900,
              waterGoalIsCustom: custom,
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('seed goal credits EFSA total-water AI minus food', (
      tester,
    ) async {
      await pumpChip(tester, custom: false);
      expect(find.textContaining('饮水 900 / 1900 毫升'), findsOneWidget);
      expect(find.textContaining('不含食物水分'), findsOneWidget);
      expect(find.textContaining('EFSA总水AI减食物水分约20%'), findsOneWidget);
      expect(find.textContaining('守线总水行含食物水分'), findsOneWidget);
    });

    testWidgets('custom goal is labelled user-set, not EFSA-derived', (
      tester,
    ) async {
      await pumpChip(tester, custom: true);
      expect(find.textContaining('饮水 900 / 2200 毫升'), findsOneWidget);
      expect(find.textContaining('目标为自设饮水目标'), findsOneWidget);
      expect(find.textContaining('减食物水分约20%'), findsNothing);
    });
  });

  group('residual 4: macros card denominators', () {
    testWidgets(
      'zero-kcal recorded day counts; goal-less day does not drag goal',
      (tester) async {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final yesterday = today.subtract(const Duration(days: 1));
        // Today: 0 kcal but 30 g protein, no stored goals.
        // Yesterday: 2000 kcal, 90 g protein, protein goal 120.
        // Recorded days = 2 (has entries), protein average =
        // (30+90)/2 = 60; goal average over goal-carrying days
        // only = 120, not (0+120)/2 = 60.
        final days = [
          TrackedDayEntity(
            day: yesterday,
            calorieGoal: 2000,
            caloriesTracked: 2000,
            carbsGoal: 200,
            carbsTracked: 200,
            fatGoal: 60,
            fatTracked: 60,
            proteinGoal: 120,
            proteinTracked: 90,
          ),
          TrackedDayEntity(
            day: today,
            calorieGoal: 2000,
            caloriesTracked: 0,
            carbsTracked: 0,
            fatTracked: 0,
            proteinTracked: 30,
          ),
        ];
        await _pumpTrends(
          tester,
          TrendsLoaded(
            rangeDays: 7,
            windowDays: 7,
            days: days,
            priorWeek: const [],
            weight: const [],
            bodyWeightUnit: BodyWeightUnit.kg,
            targetWeightKg: null,
            waterByDay: const {},
            waterGoalMl: 1900,
            energyCompositionByDay: {
              yesterday: (
                proteinKcal: 360,
                carbsKcal: 800,
                fatKcal: 540,
                alcoholKcal: 0,
                fibreKcal: 0,
              ),
              today: (
                proteinKcal: 120,
                carbsKcal: 0,
                fatKcal: 0,
                alcoholKcal: 0,
                fibreKcal: 0,
              ),
            },
          ),
        );
        expect(find.textContaining('按有饮食记录的 2 天平均'), findsOneWidget);
        expect(find.text('60 / 120 g'), findsOneWidget); // protein row
        expect(find.textContaining('目标按有目标记录的 1 天平均'), findsOneWidget);
        // Same-day reconciliation line for today.
        expect(find.textContaining('今日（与日记同日对账'), findsOneWidget);
      },
    );
  });
}
