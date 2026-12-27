import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';

IntakeEntity intake(
  String name, {
  double amount = 100,
  String unit = 'g',
  double? vitaminC100,
}) => IntakeEntity(
  id: name,
  unit: unit,
  amount: amount,
  type: IntakeTypeEntity.breakfast,
  dateTime: DateTime(2026, 12, 20, 8),
  meal: MealEntity(
    code: 'x',
    name: name,
    url: null,
    mealQuantity: null,
    mealUnit: unit,
    servingQuantity: null,
    servingUnit: null,
    servingSize: null,
    source: MealSourceEntity.off,
    nutriments: MealNutrimentsEntity(
      energyKcal100: 60,
      carbohydrates100: 5,
      fat100: 3,
      proteins100: 3,
      sugars100: 5,
      saturatedFat100: 2,
      fiber100: 0,
      vitaminC100: vitaminC100,
    ),
  ),
);

NutrientResult nutrient(List<LevelResult> levels, String id) =>
    levels.expand((l) => l.nutrients).firstWhere((n) => n.nutrientId == id);

void main() {
  group('beverage water ratio (feedback 17)', () {
    test('milk 500ml x0.87 + water 350ml = 785ml total water, not 850', () {
      final intakes = [
        intake('牛奶', amount: 500, unit: 'ml'),
        intake('水', amount: 350, unit: 'ml'),
      ];
      final records = budgetRecordsFromIntakes(intakes);
      expect(records[0].amounts['water'], closeTo(435, 1e-9));
      expect(records[1].amounts['water'], 350);
      final day = BudgetEngine.evaluateDay(
        defaultDailyLevelDefinitions,
        records,
        DateTime(2026, 12, 20),
      );
      expect(nutrient(day, 'water').total, closeTo(785, 1e-9));
      // Drinking volume stays distinguishable from total water.
      final totals = beverageWaterTotals(intakes);
      expect(totals.liquidVolumeMl, 850);
      expect(totals.waterContentMl, closeTo(785, 1e-9));
      // Home top chip moves by water content too.
      expect(mealLiquidWaterMl(intakes), closeTo(785, 1e-9));
    });

    test('pure water 100%, milk 87%, unrecognised liquid defaults 100%', () {
      expect(beverageWaterRatio('矿泉水'), 1.0);
      expect(beverageWaterRatio('牛奶'), 0.87);
      expect(beverageWaterRatio('whole milk'), 0.87);
      expect(beverageWaterRatio('奶茶'), 0.85); // not read as plain tea
      expect(beverageWaterRatio('some drink'), 1.0);
      // Solid milk (g) keeps moisture as estimate only.
      final est = budgetEstimatesFromIntakes([intake('牛奶', amount: 250)]);
      expect(est['water']?.total, closeTo(217.5, 1e-9));
      expect(
        budgetRecordFromIntake(intake('牛奶', amount: 250)).amounts['water'],
        isNull,
      );
    });
  });

  group('personal TDEE (Mifflin-St Jeor x activity factor)', () {
    test('male/female BMR and TDEE arithmetic', () {
      final male = estimatePersonalEnergy(
        sex: BudgetSex.male,
        ageYears: 40,
        weightKg: 70,
        heightCm: 175,
        activity: BudgetActivityLevel.lowActive,
      )!;
      // BMR = 10x70 + 6.25x175 - 5x40 + 5 = 1598.75; x1.5 PAL.
      expect(male.bmrKcal, closeTo(1598.75, 1e-9));
      expect(male.tdeeKcal, closeTo(2398.125, 1e-9));
      final female = estimatePersonalEnergy(
        sex: BudgetSex.female,
        ageYears: 40,
        weightKg: 70,
        heightCm: 175,
        activity: BudgetActivityLevel.sedentary,
      )!;
      // BMR = 700 + 1093.75 - 200 - 161 = 1432.75; x1.25 PAL.
      expect(female.bmrKcal, closeTo(1432.75, 1e-9));
      expect(female.tdeeKcal, closeTo(1790.9375, 1e-9));
      final label = personalEnergyBasisLabelZh(male);
      expect(label, contains('Mifflin-St Jeor'));
      expect(label, contains('活动系数×1.5'));
      expect(label, contains('IOM 2005'));
      expect(label, contains('非硬上限'));
    });

    test('missing/implausible profile data returns null (fallback)', () {
      PersonalEnergyEstimate? est({
        int? age = 40,
        double? weight = 70,
        double? height = 175,
        BudgetActivityLevel? activity = BudgetActivityLevel.active,
      }) => estimatePersonalEnergy(
        sex: BudgetSex.male,
        ageYears: age,
        weightKg: weight,
        heightCm: height,
        activity: activity,
      );
      expect(est(height: null), isNull);
      expect(est(activity: null), isNull);
      expect(est(age: null), isNull);
      expect(est(weight: null), isNull);
      expect(est(age: 12), isNull); // adult tables only
      expect(est(height: 0), isNull);
      expect(personalEnergyBasisLabelZh(null), contains('2000 kcal'));
      expect(personalEnergyBasisLabelZh(null), contains('回退'));
    });

    test('percent bounds scale with personal TDEE, not fixed 2000', () {
      final male = estimatePersonalEnergy(
        sex: BudgetSex.male,
        ageYears: 40,
        weightKg: 70,
        heightCm: 175,
        activity: BudgetActivityLevel.lowActive,
      )!;
      final defs = budgetDefinitionsFor(
        weekly: false,
        ageYears: 40,
        personalTdeeKcal: male.tdeeKcal,
      );
      final day = BudgetEngine.evaluateDay(
        defs,
        const [],
        DateTime(2026, 12, 20),
        bodyWeightKg: 70,
        referenceEnergyKcal: male.tdeeKcal,
        referenceEnergyIsPersonal: true,
      );
      // Total fat 20-35% of 2398 kcal: 53.3-93.3g (not 44.4-77.8).
      final fat = nutrient(day, 'fat');
      expect(fat.lowerBudget, closeTo(2398.125 * 0.20 / 9, 0.1));
      expect(fat.upperBudget, closeTo(2398.125 * 0.35 / 9, 0.1));
      expect(budgetBoundLabelZh(fat), contains('20–35%能量'));
      // GY 2026-12-26 (audit-20261226-6 §八): no TDEE-conversion
      // wording above the bar; it stays in the 明细说明 note.
      expect(budgetBoundLabelZh(fat), isNot(contains('TDEE')));
      expect(budgetBoundLabelZh(fat), isNot(contains('换算')));
      expect(fat.note, contains('按个人TDEE换算'));
      // Saturated fat <10% reference: 26.6g, still not a hard cap.
      final saturated = nutrient(day, 'saturatedFat');
      expect(saturated.upperBudget, closeTo(2398.125 * 0.10 / 9, 0.1));
      expect(saturated.upperStrength, BudgetStrength.reference);
      expect(budgetBoundLabelZh(saturated), contains('参考上限'));
      expect(budgetBoundLabelZh(saturated), contains('非硬上限'));
      expect(budgetStatusLabelZh(saturated), contains('未超参考上限'));
      // Energy row: TDEE +/-10% reference band.
      final energy = nutrient(day, 'energy');
      expect(energy.lowerBudget, closeTo(2398.125 * 0.9, 0.1));
      expect(energy.upperBudget, closeTo(2398.125 * 1.1, 0.1));
      expect(energy.upperStrength, BudgetStrength.reference);
      expect(energy.note, contains('Mifflin-St Jeor'));
      expect(energy.note, contains('非硬上限'));
      // Weekly percent bounds use 7x personal TDEE.
      const weekly = [
        LevelDefinition(
          level: 2,
          window: BudgetWindow.weekly,
          name: 'test',
          nutrients: [
            NutrientBudget(
              nutrientId: 'saturatedFat',
              upper: BudgetBound(
                10,
                basis: BudgetBasis.percentOfEnergy,
                strength: BudgetStrength.reference,
              ),
              pureUpperLimit: true,
              kcalPerGram: 9,
            ),
          ],
        ),
      ];
      final week = BudgetEngine.evaluateWeek(
        weekly,
        const [],
        DateTime(2026, 12, 20),
        referenceEnergyKcal: male.tdeeKcal,
        referenceEnergyIsPersonal: true,
      );
      expect(
        nutrient(week, 'saturatedFat').upperBudget,
        closeTo(2398.125 * 7 * 0.10 / 9, 0.5),
      );
    });

    test('no profile: 2000 kcal fallback, labelled in detail note', () {
      final day = BudgetEngine.evaluateDay(
        defaultDailyLevelDefinitions,
        const [],
        DateTime(2026, 12, 20),
        bodyWeightKg: 70,
      );
      final saturated = nutrient(day, 'saturatedFat');
      expect(saturated.upperBudget, closeTo(22.2, 0.1));
      expect(saturated.referenceEnergyIsPersonal, isFalse);
      // Above-bar label carries no conversion/fallback wording
      // (GY 2026-12-26); the 明细说明 note keeps it verbatim.
      expect(budgetBoundLabelZh(saturated), isNot(contains('换算')));
      expect(budgetBoundLabelZh(saturated), isNot(contains('回退')));
      expect(saturated.note, contains('按个人TDEE换算'));
      expect(saturated.note, contains('资料缺失回退2000 kcal'));
      // Adult male without personal TDEE: definitions unchanged.
      expect(
        identical(
          budgetDefinitionsFor(weekly: false, ageYears: 40),
          defaultDailyLevelDefinitions,
        ),
        isTrue,
      );
    });
  });

  group('specific-food vitamin C estimates', () {
    test('spinach 100g estimates 28.1mg (USDA), overriding category 25', () {
      final est = budgetEstimatesFromIntakes([intake('菠菜', amount: 100)]);
      expect(est['vitaminC']?.total, closeTo(28.1, 1e-9));
      final est200 = budgetEstimatesFromIntakes([intake('生菠菜', amount: 200)]);
      expect(est200['vitaminC']?.total, closeTo(56.2, 1e-9));
      // Estimate-only: measured record carries no vitamin C.
      expect(
        budgetRecordFromIntake(intake('菠菜')).amounts.containsKey('vitaminC'),
        isFalse,
      );
    });

    test('named foods use own values; unnamed veg uses category', () {
      double vitC(String name) =>
          budgetEstimatesFromIntakes([intake(name)])['vitaminC']!.total;
      expect(vitC('番茄'), closeTo(13.7, 1e-9));
      expect(vitC('西兰花'), closeTo(89.2, 1e-9));
      expect(vitC('橙子'), closeTo(53.2, 1e-9));
      expect(vitC('蔬菜'), closeTo(25, 1e-9)); // category fallback
      // Reported vitamin C is never re-estimated.
      final est = budgetEstimatesFromIntakes([intake('菠菜', vitaminC100: 30)]);
      expect(est['vitaminC'], isNull);
    });
  });

  group('spice auto-estimates', () {
    test('black pepper and dried parsley estimate without hand-filling', () {
      final pepper = budgetEstimatesFromIntakes([intake('胡椒粉', amount: 2)]);
      expect(pepper['calcium']?.total, closeTo(443 * 0.02, 1e-9));
      expect(pepper['iron']?.total, closeTo(9.7 * 0.02, 1e-9));
      expect(pepper['vitaminK1']?.total, closeTo(163.7 * 0.02, 1e-9));
      expect(pepper['manganese']?.total, closeTo(6.3 * 0.02, 1e-9));
      final parsley = budgetEstimatesFromIntakes([intake('欧芹干', amount: 1)]);
      expect(parsley['vitaminC']?.total, closeTo(1.22, 1e-9));
      expect(parsley['vitaminK1']?.total, closeTo(13.595, 1e-9));
      expect(parsley['calcium']?.total, closeTo(11.4, 1e-9));
      // Generic spice fallback also estimates.
      final generic = budgetEstimatesFromIntakes([intake('混合香料', amount: 3)]);
      expect(generic['calcium']?.total, closeTo(18, 1e-9));
      // Estimate-only: measured amounts stay absent.
      final record = budgetRecordFromIntake(intake('胡椒粉', amount: 2));
      expect(record.amounts.containsKey('calcium'), isFalse);
      expect(record.amounts.containsKey('vitaminK1'), isFalse);
      // Excluded nutrients stay unestimated even for spices.
      for (final id in ['iodine', 'selenium', 'caffeine', 'alcohol']) {
        expect(pepper[id], isNull, reason: id);
      }
    });
  });
}
