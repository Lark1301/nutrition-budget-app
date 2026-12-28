import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/domain/entity/tracked_day_entity.dart';
import 'package:opennutritracker/core/utils/calc/sodium_dual_goal.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/daily_nutrient_panel.dart';
import 'package:opennutritracker/features/settings/domain/nutrient_goal_rules.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/meal_detail_nutriments_table.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:opennutritracker/generated/l10n_en.dart';
import 'package:opennutritracker/generated/l10n_zh.dart';

/// Stage-13 fix15: (1) personal sodium goal 1900 shown beside the
/// public strict <2000 line in diary / 守线 / add-time prompt,
/// public judgement unchanged, history days keep their own goal;
/// (2) meal-section header suffix follows the energy unit (kJ).
MealEntity _meal({double? sodium100}) => MealEntity(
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
  String dual(double total, {double? personal = 1900}) =>
      sodiumDualGoalText(zh, totalMg: total, personalMg: personal)!;

  group('sodium dual goal boundaries (personal 1900, public <2000)', () {
    test('1899: under both', () {
      final t = dual(1899);
      expect(t, contains('个人目标 1900mg'));
      expect(t, contains('未超个人目标（还差 1mg）'));
      expect(t, contains('公共上限 <2000mg'));
      expect(t, contains('未跨公共线（距线 101mg）'));
    });

    test('1900: exactly at personal goal, not over; public uncrossed', () {
      final t = dual(1900);
      expect(t, contains('恰达个人目标，未超'));
      expect(t, contains('未跨公共线（距线 100mg）'));
      final a = assessSodiumDualGoal(totalMg: 1900, personalMg: 1900)!;
      expect(a.personalOver, isFalse);
      expect(a.publicCrossed, isFalse);
    });

    test('1901: over personal by 1, public uncrossed', () {
      final t = dual(1901);
      expect(t, contains('超个人目标 1mg'));
      expect(t, contains('未跨公共线（距线 99mg）'));
    });

    test('1950: over personal by 50, public uncrossed', () {
      final t = dual(1950);
      expect(t, contains('超个人目标 50mg'));
      expect(t, contains('未跨公共线（距线 50mg）'));
    });

    test('2000: strict public line already failed at equality', () {
      final t = dual(2000);
      expect(t, contains('超个人目标 100mg'));
      expect(t, contains('恰达 2000mg，不满足严格上限（已跨公共线）'));
      final a = assessSodiumDualGoal(totalMg: 2000, personalMg: 1900)!;
      expect(a.publicCrossed, isTrue);
    });

    test('2001: over personal by 101, public crossed by 1', () {
      final t = dual(2001);
      expect(t, contains('超个人目标 101mg'));
      expect(t, contains('已跨公共线（超线 1mg）'));
    });

    test('personal above public: relations stay independent', () {
      final t = dual(2100, personal: 2300);
      expect(t, contains('未超个人目标（还差 200mg）'));
      expect(t, contains('已跨公共线（超线 100mg）'));
    });

    test('no personal goal: no dual line (history day untouched)', () {
      expect(sodiumDualGoalText(zh, totalMg: 1950, personalMg: null), isNull);
      expect(sodiumDualGoalText(zh, totalMg: 1950, personalMg: 0), isNull);
      expect(
        sodiumDualGoalText(zh, totalMg: 1950, personalMg: double.nan),
        isNull,
      );
    });

    test('estimate/incomplete caveats ride along', () {
      final t = sodiumDualGoalText(
        zh,
        totalMg: 1850,
        personalMg: 1900,
        estimateMg: 100,
        incomplete: true,
      )!;
      expect(t, contains('含估算约 1950mg'));
      expect(t, contains('实际可能更高'));
    });

    test('settings rule text says side by side, public unchanged', () {
      final t = goalRowRuleText(zh, 'sodium', 2000)!;
      expect(t, contains('并列显示'));
      expect(t, contains('公共判定不变'));
      expect(t, isNot(contains('以个人目标显示')));
    });

    test('diary reference: own-day goal, else public 2000 (not 2300)', () {
      TrackedDayEntity day(double? sodiumGoal) => TrackedDayEntity(
        day: DateTime(2026, 12, 27),
        calorieGoal: 2000,
        caloriesTracked: 0,
        sodiumGoal: sodiumGoal,
      );
      expect(DailyNutrientPanel.resolveSodiumReference(day(1900)), 1900);
      expect(DailyNutrientPanel.resolveSodiumReference(day(null)), 2000);
      expect(DailyNutrientPanel.resolveSodiumReference(null), 2000);
    });
  });

  group('add-time （选餐） prompt', () {
    final day = DateTime(2026, 12, 28);
    List<UlWarning> warn({
      required double daySodium,
      required double candidateSodium,
      double? personal = 1900,
    }) => ulWarningsForCandidate(
      todayIntakes: [_intake(daySodium, day)],
      candidate: _meal(sodium100: candidateSodium),
      candidateGrams: 100,
      candidateIsSupplement: false,
      day: day,
      targetIsToday: true,
      personalSodiumGoalMg: personal,
    );

    test('1000 + 950 = 1950 prompts on personal goal alone', () {
      final w = warn(
        daySodium: 1000,
        candidateSodium: 950,
      ).firstWhere((w) => w.nutrientId == 'sodium');
      expect(w.state, UlWarningState.personalGoal);
      final t = w.text(zh, isSupplement: false);
      expect(t, contains('加入这份后'));
      expect(t, contains('超个人目标 50mg'));
      expect(t, contains('未跨公共线'));
      expect(t, isNot(contains('已过量')));
    });

    test('same portion without personal goal stays silent', () {
      final warnings = warn(
        daySodium: 1000,
        candidateSodium: 950,
        personal: null,
      );
      expect(warnings.where((w) => w.nutrientId == 'sodium'), isEmpty);
    });

    test('1850 + 100 = 1950: public near state, dual line attached', () {
      final w = warn(
        daySodium: 1850,
        candidateSodium: 100,
      ).firstWhere((w) => w.nutrientId == 'sodium');
      expect(w.state, UlWarningState.near);
      final t = w.text(zh, isSupplement: false);
      expect(t, contains('已接近上限'));
      expect(t, contains('超个人目标 50mg'));
      expect(t, contains('未跨公共线'));
    });

    test('public over judgement unchanged, dual line attached', () {
      final w = warn(
        daySodium: 2100,
        candidateSodium: 30,
      ).firstWhere((w) => w.nutrientId == 'sodium');
      expect(w.state, UlWarningState.over);
      final t = w.text(zh, isSupplement: false);
      expect(t, contains('已过量'));
      expect(t, contains('超个人目标 230mg'));
      expect(t, contains('已跨公共线（超线 130mg）'));
    });

    test('1800 + 100 = 1900: exactly at personal goal, not over', () {
      final w = warn(
        daySodium: 1800,
        candidateSodium: 100,
      ).firstWhere((w) => w.nutrientId == 'sodium');
      final t = w.text(zh, isSupplement: false);
      expect(t, contains('恰达个人目标，未超'));
      expect(t, contains('未跨公共线'));
    });
  });

  group('per-dose supplement detail (no per-100g scaling)', () {
    // Stored x100: salt 1.25 g/tablet -> salt100 125, sodium
    // 500 mg/tablet -> sodium100 50000, protein 2 g -> 200.
    MealEntity perDoseMeal() => MealEntity(
      code: null,
      name: 'supplement',
      brands: null,
      url: null,
      mealQuantity: '1',
      mealUnit: '粒',
      servingQuantity: 1,
      servingUnit: '粒',
      servingSize: '1粒',
      source: MealSourceEntity.custom,
      nutriments: const MealNutrimentsEntity(
        energyKcal100: 1000,
        carbohydrates100: null,
        fat100: null,
        proteins100: 200,
        sugars100: null,
        saturatedFat100: null,
        fiber100: null,
        salt100: 125,
        sodium100: 50000,
      ),
    );

    testWidgets('header 每粒， salt 1.25g / sodium 500mg, never 125g', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: zh,
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: MealDetailNutrimentsTable(
                product: perDoseMeal(),
                usesImperialUnits: false,
                servingQuantity: 1,
                servingUnit: '粒',
                isSupplement: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('每粒'), findsOneWidget);
      expect(find.textContaining('每 100'), findsNothing);
      expect(find.text('1.25g'), findsOneWidget);
      expect(find.text('125g'), findsNothing);
      expect(find.text('500.0mg'), findsOneWidget);
      expect(find.text('50000mg'), findsNothing);
      // Macros/energy follow the same per-dose basis.
      expect(find.text('2.0g'), findsWidgets);
      expect(find.textContaining('10 kcal'), findsOneWidget);
    });

    testWidgets('ordinary food still reads per 100g unscaled', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: zh,
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: MealDetailNutrimentsTable(
                product: _meal(sodium100: 500),
                usesImperialUnits: false,
                showMicronutrients: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('每 100'), findsOneWidget);
      expect(find.text('500.0mg'), findsOneWidget);
    });
  });

  group('meal header energy unit suffix', () {
    test('dynamic unit: kJ and kcal pass through, zh included', () {
      expect(
        SEn().diaryMealKcalConsumedOfTarget('4184', '8368', 'kJ'),
        '4184 / 8368 kJ',
      );
      expect(
        SEn().diaryMealKcalConsumedOfTarget('1000', '2000', 'kcal'),
        '1000 / 2000 kcal',
      );
      expect(
        SZh().diaryMealKcalConsumedOfTarget('4184', '8368', 'kJ'),
        '4184 / 8368 kJ',
      );
    });
  });
}
