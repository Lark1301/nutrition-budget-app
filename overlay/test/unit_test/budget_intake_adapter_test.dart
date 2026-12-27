import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/data/dto/off/off_product_nutriments_dto.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';

IntakeEntity intake(MealNutrimentsEntity nutriments, {double amount = 200}) {
  return IntakeEntity(
    id: 'test',
    unit: 'g',
    amount: amount,
    type: IntakeTypeEntity.breakfast,
    dateTime: DateTime(2026, 12, 19, 8),
    meal: MealEntity(
      code: 'x',
      name: 'test food',
      url: null,
      mealQuantity: null,
      mealUnit: 'g',
      servingQuantity: null,
      servingUnit: null,
      servingSize: null,
      source: MealSourceEntity.off,
      nutriments: nutriments,
    ),
  );
}

MealNutrimentsEntity nutriments({
  double? sodium100,
  double? salt100,
  double? sugars100,
  double? vitaminA100,
  double? cholesterol100,
}) {
  return MealNutrimentsEntity(
    energyKcal100: 200,
    carbohydrates100: 20,
    fat100: 10,
    proteins100: 5,
    sugars100: sugars100,
    saturatedFat100: 3,
    fiber100: 2,
    sodium100: sodium100,
    salt100: salt100,
    vitaminA100: vitaminA100,
    cholesterol100: cholesterol100,
  );
}

void main() {
  group('budgetRecordFromIntake', () {
    test('scales per-100g values by amount', () {
      final r = budgetRecordFromIntake(intake(nutriments(sodium100: 400)));
      expect(r.amounts['energy'], 400);
      expect(r.amounts['protein'], 10);
      expect(r.amounts['sodium'], 800);
      expect(r.source, IntakeSource.food);
    });

    test('derives sodium from EU label salt when sodium missing', () {
      // 200g at 1.25g salt/100g = 2.5g salt = 1000mg sodium.
      final r = budgetRecordFromIntake(intake(nutriments(salt100: 1.25)));
      // Sodium is canonical; salt is display conversion only and is
      // never accumulated as a second quantity.
      expect(r.amounts.containsKey('salt'), isFalse);
      expect(r.amounts['sodium'], closeTo(1000, 1e-9));
    });

    test('prefers reported sodium over salt conversion', () {
      final r = budgetRecordFromIntake(
        intake(nutriments(sodium100: 400, salt100: 9)),
      );
      expect(r.amounts['sodium'], 800);
    });

    test('missing nutrients stay absent, never zero', () {
      final r = budgetRecordFromIntake(intake(nutriments()));
      expect(r.amounts.containsKey('sodium'), isFalse);
      expect(r.amounts.containsKey('calcium'), isFalse);
    });

    test('total sugars are not mapped to added sugars', () {
      final r = budgetRecordFromIntake(intake(nutriments(sugars100: 12)));
      expect(r.amounts.containsKey('addedSugars'), isFalse);
    });

    test('vitamin A RAE is not mapped to preformed vitamin A', () {
      final r = budgetRecordFromIntake(intake(nutriments(vitaminA100: 800)));
      expect(r.amounts.containsKey('vitaminAPreformed'), isFalse);
    });
  });

  group('OFF salt_100g DTO', () {
    test('parses salt_100g and entity carries it in grams', () {
      final dto = OFFProductNutrimentsDTO.fromJson({
        'energy-kcal_100g': 200,
        'carbohydrates_100g': 20,
        'fat_100g': 10,
        'proteins_100g': 5,
        'sugars_100g': 2,
        'saturated-fat_100g': 3,
        'fiber_100g': 2,
        'salt_100g': 1.25,
      });
      expect(dto.salt_100g, 1.25);
      final entity = MealNutrimentsEntity.fromOffNutriments(dto);
      expect(entity.salt100, 1.25);
      expect(entity.sodium100, isNull);
    });
  });

  group('engine integration through adapter', () {
    test('daily sodium budget verdict from adapted records', () {
      // 200g at 1500mg sodium/100g = 3000mg > 2000mg daily cap.
      final records = budgetRecordsFromIntakes([
        intake(nutriments(sodium100: 1500)),
      ]);
      final levels = BudgetEngine.evaluateDay(
        defaultDailyLevelDefinitions,
        records,
        DateTime(2026, 12, 19),
        bodyWeightKg: 70,
      );
      final sodium = levels
          .expand((l) => l.nutrients)
          .firstWhere((n) => n.nutrientId == 'sodium');
      expect(sodium.status, BudgetStatus.over);
      expect(sodium.pureUpperLimit, isTrue);
      expect(budgetStatusLabelZh(sodium), '超上限');
    });

    test('lower-is-better label never says safe', () {
      final levels = BudgetEngine.evaluateDay(
        defaultDailyLevelDefinitions,
        budgetRecordsFromIntakes([intake(nutriments(cholesterol100: 50))]),
        DateTime(2026, 12, 19),
        bodyWeightKg: 70,
      );
      final cholesterol = levels
          .expand((l) => l.nutrients)
          .firstWhere((n) => n.nutrientId == 'cholesterol');
      expect(cholesterol.upperLimitKind, UpperLimitKind.lowerIsBetter);
      expect(budgetStatusLabelZh(cholesterol), contains('越低越好'));
      expect(budgetStatusLabelZh(cholesterol), isNot(contains('安全')));
    });
  });

  group('full-day reference-energy basis (2026-12-20 fix)', () {
    NutrientResult nutrient(List<LevelResult> levels, String id) =>
        levels.expand((l) => l.nutrients).firstWhere((n) => n.nutrientId == id);

    List<LevelResult> day(List<IntakeRecord> records) =>
        BudgetEngine.evaluateDay(
          defaultDailyLevelDefinitions,
          records,
          DateTime(2026, 12, 20),
          bodyWeightKg: 70,
        );

    test('empty day: percent bounds use full-day 2000 kcal reference', () {
      final levels = day(const []);
      // Saturated fat <10% energy: 2000*0.10/9 = 22.2g, not ~6.5g.
      final saturated = nutrient(levels, 'saturatedFat');
      expect(saturated.upperBudget, closeTo(22.2, 0.1));
      expect(saturated.upperStrength, BudgetStrength.reference);
      expect(saturated.status, BudgetStatus.noRecords);
      expect(budgetBoundLabelZh(saturated), contains('参考上限 22.2g'));
      expect(budgetBoundLabelZh(saturated), contains('≤10%能量'));
      expect(budgetBoundLabelZh(saturated), contains('非硬上限'));
      expect(budgetStatusLabelZh(saturated), contains('暂无法评估'));
      // Total fat is a 20-35% range: 44.4-77.8g, labelled 区间.
      final fat = nutrient(levels, 'fat');
      expect(fat.lowerBudget, closeTo(44.4, 0.1));
      expect(fat.upperBudget, closeTo(77.8, 0.1));
      expect(budgetBoundLabelZh(fat), contains('区间 44.4g–77.8g'));
      expect(budgetBoundLabelZh(fat), contains('20–35%能量'));
      expect(budgetStatusLabelZh(fat), '当日无记录，暂无法评估');
      // Carbohydrate 45-60%, added sugar <10%, trans <1%.
      expect(nutrient(levels, 'carbohydrates').lowerBudget, closeTo(225, 0.1));
      expect(nutrient(levels, 'carbohydrates').upperBudget, closeTo(300, 0.1));
      expect(nutrient(levels, 'addedSugars').upperBudget, closeTo(50, 0.1));
      expect(nutrient(levels, 'transFat').upperBudget, closeTo(2.2, 0.1));
      // Linoleic 4% / ALA 0.5% floors.
      expect(nutrient(levels, 'linoleicAcid').lowerBudget, closeTo(8.9, 0.1));
      expect(
        nutrient(levels, 'alphaLinolenicAcid').lowerBudget,
        closeTo(1.1, 0.1),
      );
      // Per-MJ floors: B1 0.1mg/MJ, niacin 1.6mg NE/MJ at 2000 kcal.
      expect(nutrient(levels, 'vitaminB1').lowerBudget, closeTo(0.84, 0.01));
      expect(nutrient(levels, 'niacinNE').lowerBudget, closeTo(13.4, 0.1));
    });

    test('bounds do not shrink with recorded energy (regression)', () {
      // ~590 kcal recorded used to show saturated cap 6.5g and
      // total-fat top 22.9g; full-day basis must not move.
      final small = day([
        IntakeRecord(
          date: DateTime(2026, 12, 20),
          amounts: {'energy': 590, 'saturatedFat': 3, 'fat': 20},
        ),
      ]);
      expect(nutrient(small, 'saturatedFat').upperBudget, closeTo(22.2, 0.1));
      expect(nutrient(small, 'fat').upperBudget, closeTo(77.8, 0.1));
      // Nor grow past the reference when recorded energy is large,
      // and missing energy no longer blocks the bound.
      final large = day([
        IntakeRecord(
          date: DateTime(2026, 12, 20),
          amounts: {'energy': 3000, 'saturatedFat': 3},
        ),
      ]);
      expect(nutrient(large, 'saturatedFat').upperBudget, closeTo(22.2, 0.1));
      final noEnergy = day([
        IntakeRecord(
          date: DateTime(2026, 12, 20),
          amounts: {'saturatedFat': 3},
        ),
      ]);
      expect(
        nutrient(noEnergy, 'saturatedFat').upperBudget,
        closeTo(22.2, 0.1),
      );
      expect(
        nutrient(noEnergy, 'saturatedFat').status,
        isNot(BudgetStatus.incompleteData),
      );
    });

    test('saturated-fat reference wording: warning/over are not hard cap', () {
      final warn = day([
        IntakeRecord(
          date: DateTime(2026, 12, 20),
          amounts: {'energy': 2000, 'saturatedFat': 20},
        ),
      ]);
      expect(budgetStatusLabelZh(nutrient(warn, 'saturatedFat')), '接近参考上限');
      final over = day([
        IntakeRecord(
          date: DateTime(2026, 12, 20),
          amounts: {'energy': 2000, 'saturatedFat': 30},
        ),
      ]);
      expect(nutrient(over, 'saturatedFat').status, BudgetStatus.over);
      expect(budgetStatusLabelZh(nutrient(over, 'saturatedFat')), '超参考值');
    });

    test('weekly percent bound converts against 7x daily reference', () {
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
      final levels = BudgetEngine.evaluateWeek(
        weekly,
        const [],
        DateTime(2026, 12, 20),
      );
      expect(
        nutrient(levels, 'saturatedFat').upperBudget,
        closeTo(22.2 * 7, 0.5),
      );
    });

    test('sodium canonical, salt display conversion; energy kcal/kJ', () {
      final levels = day([
        IntakeRecord(
          date: DateTime(2026, 12, 20),
          amounts: {'energy': 400, 'sodium': 800},
        ),
      ]);
      final sodium = nutrient(levels, 'sodium');
      expect(budgetAmountLabelZh(sodium), '800mg（≈盐2.0g）');
      expect(budgetBoundLabelZh(sodium), '上限 <2000mg（≈盐5.0g）（严格小于）');
      final energy = nutrient(levels, 'energy');
      expect(budgetAmountLabelZh(energy), '400 kcal（1674 kJ）');
      expect(budgetBoundLabelZh(energy), contains('kcal'));
      expect(budgetBoundLabelZh(energy), contains('kJ'));
      for (final label in [
        budgetAmountLabelZh(energy),
        budgetBoundLabelZh(energy),
        budgetBoundLabelZh(nutrient(levels, 'saturatedFat')),
      ]) {
        expect(label, isNot(contains('卡路里')));
        expect(label, isNot(contains('千卡')));
      }
    });
  });

  group('budgetEstimatesFromIntakes', () {
    test(
      'added sugars estimated from total sugars, separate from measured',
      () {
        final est = budgetEstimatesFromIntakes([
          intake(nutriments(sugars100: 10)),
        ]);
        // unknown type ratio 0.5, 200g -> 10g estimated
        expect(est['addedSugars']!.total, closeTo(10, 1e-9));
        expect(est['addedSugars']!.records, 1);
        // measured record still has no addedSugars
        expect(
          budgetRecordFromIntake(
            intake(nutriments(sugars100: 10)),
          ).amounts.containsKey('addedSugars'),
          isFalse,
        );
      },
    );
    test('saturated fat estimated only when label omits it', () {
      final withSat = budgetEstimatesFromIntakes([intake(nutriments())]);
      expect(withSat.containsKey('saturatedFat'), isFalse);
    });
  });
}
