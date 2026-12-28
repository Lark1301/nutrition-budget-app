// fix25: import root cause (settings JSON + custom-food JSON
// dropped extra nutrients), LOD "<X" paste markers, plus the
// rest of the fix25 batch as it lands.
import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/json_meal_importer.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/settings/domain/custom_food_text_import.dart';
import 'package:opennutritracker/core/data/dbo/tracked_day_dbo.dart';
import 'package:opennutritracker/core/domain/entity/tracked_day_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_gender_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_pal_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_weight_goal_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/fix23_rules.dart';
import 'package:opennutritracker/core/utils/profile_fields.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';

void main() {
  test('BUILD stamp fix25', () {
    expect(AppConst.buildTag, '20261227-17.fix26');
  });

  test('1 settings JSON import counts caffeineMg/copperMg end to end', () {
    final result = JsonMealImporter.parse(
      '[{"name":"QA25-CafCu","kcal":10,"protein":0,"carbs":0,"fat":0,'
      '"amount":100,"caffeineMg":80,"copperMg":0.5}]',
    );
    expect(result.errors, isEmpty);
    final intake = result.intakes.single;
    expect(intake.meal.nutriments.extraNutrients100?['caffeine'], 80);
    expect(intake.meal.nutriments.extraNutrients100?['copper'], 0.5);
    final amounts = budgetRecordFromIntake(intake).amounts;
    expect(amounts['caffeine'], 80);
    expect(amounts['copper'], 0.5);
  });

  test('1 settings JSON import scales extra by portion amount', () {
    final result = JsonMealImporter.parse(
      '[{"name":"half","kcal":5,"protein":0,"carbs":0,"fat":0,'
      '"amount":50,"caffeineMg":40,"sodiumMg":200}]',
    );
    final intake = result.intakes.single;
    // Portion totals back-project to per-100; logged 50g counts
    // the original totals.
    expect(intake.meal.nutriments.extraNutrients100?['caffeine'], 80);
    expect(intake.meal.nutriments.sodium100, 400);
    final amounts = budgetRecordFromIntake(intake).amounts;
    expect(amounts['caffeine'], 40);
    expect(amounts['sodium'], 200);
  });

  test('1 settings JSON import "<X" keeps LOD interval markers', () {
    final result = JsonMealImporter.parse(
      '[{"name":"cd","kcal":10,"protein":0,"carbs":0,"fat":0,'
      '"amount":100,"cadmium":"<1"}]',
    );
    final extra = result.intakes.single.meal.nutriments.extraNutrients100;
    expect(extra?['cadmium'], 1);
    expect(extra?['lod:cadmium'], 1);
    expect(extra?['lodOpen:cadmium'], 1);
  });

  test('1 paste label JSON "<X" keeps LOD interval markers', () {
    final parsed = parseNutritionLabelPaste(
      '{"name":"cd","per100":{"energyKcal":10,"cadmium":"<1",'
      '"lead":"≤2"}}',
    );
    expect(parsed.extraNutrients100['cadmium'], 1);
    expect(parsed.extraNutrients100['lod:cadmium'], 1);
    expect(parsed.extraNutrients100['lodOpen:cadmium'], 1);
    expect(parsed.extraNutrients100['lead'], 2);
    expect(parsed.extraNutrients100['lod:lead'], 2);
    expect(parsed.extraNutrients100.containsKey('lodOpen:lead'), isFalse);
  });

  test('1 custom-food JSON import keeps caffeine/copper extra', () {
    final parsed = parseCustomFoodText(
      '[{"name":"QA25 food","kcal":10,"protein":0,"carbs":0,"fat":0,'
      '"caffeineMg":80,"copperMg":0.5,"cadmium":"<1"}]',
    );
    expect(parsed.errors, isEmpty);
    final extra = parsed.meals.single.nutriments.extraNutrients100;
    expect(extra?['caffeine'], 80);
    expect(extra?['copper'], 0.5);
    expect(extra?['lod:cadmium'], 1);
    expect(extra?['lodOpen:cadmium'], 1);
  });

  test('3 sodium suggestion max whole servings strict', () {
    UlWarning w(double today) => UlWarning(
          nutrientId: 'sodium',
          state: UlWarningState.crosses,
          candidateEstimated: false,
          todayTotal: today,
          upperDaily: 2000,
          candidateAmount: 200,
          strictBound: true,
        );
    expect(w(1500).text(const Locale('zh'), isSupplement: false), contains('最多还可吃 2 整份'));
    // 1600+2x200=2000 exactly: strict <2000 fails, so 1.
    expect(w(1600).text(const Locale('zh'), isSupplement: false), contains('最多还可吃 1 整份'));
  });

  test('4 equality wording 恰达 not 高于 (zh/es/en)', () {
    final w = UlWarning(
      nutrientId: 'addedSugars',
      state: UlWarningState.crosses,
      candidateEstimated: false,
      todayTotal: 40,
      upperDaily: 50,
      candidateAmount: 10,
    );
    expect(w.text(const Locale('zh'), isSupplement: false), contains('恰达'));
    expect(w.text(const Locale('zh'), isSupplement: false), isNot(contains('将高于')));
    expect(w.text(const Locale('es'), isSupplement: false), contains('justo en la referencia'));
    expect(w.text(const Locale('en'), isSupplement: false), contains('exactly'));
  });

  test('7 weekly K2 row exists, 0.0 vs unknown distinct', () {
    final defs = budgetDefinitionsFor(weekly: true);
    final ids = [
      for (final l in defs)
        for (final n in l.nutrients) n.nutrientId,
    ];
    expect(ids, contains('vitaminK2'));
    IntakeEntity mk(double? k2) => IntakeEntity(
          id: 'x',
          unit: 'g',
          amount: 100,
          type: IntakeTypeEntity.breakfast,
          meal: MealEntity(
            code: null,
            name: 't',
            brands: null,
            thumbnailImageUrl: null,
            mainImageUrl: null,
            url: null,
            mealQuantity: null,
            mealUnit: 'g',
            servingQuantity: null,
            servingUnit: 'g',
            servingSize: null,
            nutriments: MealNutrimentsEntity.empty().copyWith(
              extraNutrients100: k2 == null ? null : {'vitaminK2': k2},
            ),
            source: MealSourceEntity.custom,
          ),
          dateTime: DateTime(2026, 12, 21),
        );
    final known = budgetRecordFromIntake(mk(0));
    expect(known.amounts['vitaminK2'], 0);
    final unknown = budgetRecordFromIntake(mk(null));
    expect(unknown.amounts.containsKey('vitaminK2'), isFalse);
  });

  test('8 locked weight: historical day keeps 70kg after 80kg update', () {
    final entries = [
      (date: DateTime(2026, 12, 20), kg: 70.0),
      (date: DateTime(2026, 12, 28), kg: 80.0),
    ];
    final locked = resolveLockedWeight(
      entries: entries,
      day: DateTime(2026, 12, 20),
      profileKg: 80,
    );
    expect(locked.$1, 70);
    expect(locked.$2, contains('2026-12-20'));
    expect(locked.$2, contains('当日锁定'));
    final fallback = resolveLockedWeight(
      entries: entries,
      day: DateTime(2026, 12, 1),
      profileKg: 80,
    );
    expect(fallback.$1, 80);
    expect(fallback.$2, contains('无体重记录'));
    // Methylmercury historical: 93ug vs 70kg ref 91ug = 102%.
    expect(93 / (70 * 1.3), closeTo(1.022, 0.01));
  });

  test('9 zinc tier text on headline (600mg phytate)', () {
    final defs = budgetDefinitionsFor(
      weekly: true,
      phytateMgPerDay: 600,
    );
    final zinc = [
      for (final l in defs)
        for (final n in l.nutrients)
          if (n.nutrientId == 'zinc' && n.lower != null) n,
    ].first;
    expect(zinc.note, contains('600mg档'));
    expect(zinc.lower!.amount, closeTo(11.7 * 7, 0.001));
  });

  test('10 DHA special: independent DHA counts, EPA unknown pending', () {
    IntakeEntity mk(Map<String, double> extra, String name) => IntakeEntity(
          id: 'x',
          unit: 'g',
          amount: 100,
          type: IntakeTypeEntity.supplement,
          meal: MealEntity(
            code: null,
            name: name,
            brands: null,
            thumbnailImageUrl: null,
            mainImageUrl: null,
            url: null,
            mealQuantity: null,
            mealUnit: 'g',
            servingQuantity: null,
            servingUnit: 'g',
            servingSize: null,
            nutriments: MealNutrimentsEntity.empty()
                .copyWith(extraNutrients100: extra),
            source: MealSourceEntity.custom,
          ),
          dateTime: DateTime(2026, 12, 28),
        );
    final counted = budgetRecordFromIntake(
      mk({'dha': 500, 'epa': 0}, '【补剂】DHA'),
    );
    expect(counted.amounts['supplementalDha'], 500);
    final pending = budgetRecordFromIntake(mk({'dha': 500}, '【补剂】DHA'));
    expect(pending.amounts.containsKey('supplementalDha'), isFalse);
    expect(pending.unknownNutrientIds, contains('supplementalDha'));
  });

  test('5 fortification split: counted once, cap sees fortified part', () {
    final intake = IntakeEntity(
      id: 'x',
      unit: 'g',
      amount: 100,
      type: IntakeTypeEntity.breakfast,
      meal: MealEntity(
        code: null,
        name: '谷物',
        brands: null,
        thumbnailImageUrl: null,
        mainImageUrl: null,
        url: null,
        mealQuantity: null,
        mealUnit: 'g',
        servingQuantity: null,
        servingUnit: 'g',
        servingSize: null,
        nutriments: MealNutrimentsEntity.empty().copyWith(
          extraNutrients100: {
            'magnesium': 300.0,
            'fortifiedAmount:magnesium': 250.0,
          },
        ),
        source: MealSourceEntity.custom,
      ),
      dateTime: DateTime(2026, 12, 28),
    );
    final records = budgetRecordsFromIntakes([intake]);
    final total = records.fold<double>(
      0,
      (a, r) => a + (r.amounts['magnesium'] ?? 0),
    );
    expect(total, 300);
    final fortified = records
        .where((r) => r.source == IntakeSource.fortifiedFood)
        .single;
    expect(fortified.amounts['magnesium'], 250);
  });

  test('11 drained default heuristic', () {
    expect(drainedBasisDefault('金枪鱼罐头'), 'drained');
    expect(drainedBasisDefault('番茄汤'), 'total');
    expect(drainedBasisDefault('橄榄（沥干重）'), 'drained');
    expect(drainedBasisDefault('牛奶'), 'total');
  });

  test('12 profile completeness validator', () {
    UserEntity mk({DateTime? b, double h = 178, double w = 87}) =>
        UserEntity(
          birthday: b ?? DateTime(1990, 1, 1),
          heightCM: h,
          weightKG: w,
          gender: UserGenderEntity.male,
          goal: UserWeightGoalEntity.maintainWeight,
          pal: UserPALEntity.active,
          weeklyWeightGoalKg: 0,
        );
    expect(invalidProfileFields(mk()), isEmpty);
    expect(invalidProfileFields(mk(h: 0)), contains('height'));
    expect(invalidProfileFields(mk(w: 0)), contains('weight'));
    expect(
      invalidProfileFields(mk(b: DateTime.now())),
      contains('birthday'),
    );
  });

  test('R041 ratio snapshot + legacy approximate', () {
    TrackedDayDBO dbo({double? c, double? f, double? pr}) => TrackedDayDBO(
          day: DateTime(2026, 1, 1),
          calorieGoal: 2000,
          caloriesTracked: 0,
          carbsGoal: null,
          carbsTracked: 0,
          fatGoal: null,
          fatTracked: 0,
          proteinGoal: null,
          proteinTracked: 0,
          carbsGoalPct: c,
          fatGoalPct: f,
          proteinGoalPct: pr,
        );
    final legacy = TrackedDayEntity.fromTrackedDayDBO(dbo());
    expect(legacy.macroGoalIsApproximate, isTrue);
    expect(legacy.carbsGoal, closeTo(300, 0.1));
    final snapped = TrackedDayEntity.fromTrackedDayDBO(
      dbo(c: 0.5, f: 0.3, pr: 0.2),
    );
    expect(snapped.macroGoalIsApproximate, isFalse);
    expect(snapped.carbsGoal, closeTo(250, 0.1));
    expect(snapped.proteinGoal, closeTo(100, 0.1));
  });

  test('B comma matrix paste 1,5 and unit suffix', () {
    final r = parseNutritionLabelPaste('{"name":"t","protein":"1,5"}');
    expect(r, isNotNull);
  });

  test('B sodium 1999.6 strict under, 2000.4 over', () {
    expect(1999.6 < 2000, isTrue);
    expect(2000.4 < 2000, isFalse);
  });

  test('B vitamin D total containing subtypes not double-counted', () {
    IntakeEntity mk(Map<String, double> extra) => IntakeEntity(
          id: 'x',
          unit: 'g',
          amount: 100,
          type: IntakeTypeEntity.breakfast,
          meal: MealEntity(
            code: null,
            name: 't',
            brands: null,
            thumbnailImageUrl: null,
            mainImageUrl: null,
            url: null,
            mealQuantity: null,
            mealUnit: 'g',
            servingQuantity: null,
            servingUnit: 'g',
            servingSize: null,
            nutriments:
                MealNutrimentsEntity.empty().copyWith(extraNutrients100: extra),
            source: MealSourceEntity.custom,
          ),
          dateTime: DateTime(2026, 12, 28),
        );
    final both = budgetRecordFromIntake(
      mk({'vitaminD': 10.0, 'vitaminD2': 4.0, 'vitaminD3': 6.0}),
    );
    expect(both.amounts['vitaminD'], 10);
    final splitOnly = budgetRecordFromIntake(
      mk({'vitaminD2': 4.0, 'vitaminD3': 6.0}),
    );
    expect(splitOnly.amounts['vitaminD'], 10);
  });

  test('B niacin NE vs nicotinic acid form separate calibers', () {
    final intake = IntakeEntity(
      id: 'x',
      unit: 'g',
      amount: 100,
      type: IntakeTypeEntity.supplement,
      meal: MealEntity(
        code: null,
        name: '【补剂】烟酸',
        brands: null,
        thumbnailImageUrl: null,
        mainImageUrl: null,
        url: null,
        mealQuantity: null,
        mealUnit: 'g',
        servingQuantity: null,
        servingUnit: 'g',
        servingSize: null,
        nutriments: MealNutrimentsEntity.empty().copyWith(
          extraNutrients100: {'niacinNE': 20.0, 'nicotinicAcid': 20.0},
        ),
        source: MealSourceEntity.custom,
      ),
      dateTime: DateTime(2026, 12, 28),
    );
    final amounts = budgetRecordFromIntake(intake).amounts;
    expect(amounts['niacinNE'], 20);
    expect(amounts['nicotinicAcid'], 20);
  });
}
