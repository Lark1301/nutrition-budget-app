// fix21 P1 batch (Astra stage 19b): R035 dose-unit contribution
// label, R038 salt/sodium conflict provenance, R041 macro-goal
// fallback, R042 oil not water + quick-water contribution, R043
// weekly coverage split, R049 soft-reference notifier, R050
// vitamin C scope wording, R051 CSV round-trip fidelity, R053
// Cronometer portion fidelity.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/data/dbo/intake_dbo.dart';
import 'package:opennutritracker/core/data/dbo/tracked_day_dbo.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/domain/entity/tracked_day_entity.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/csv_data_exporter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/settings/domain/competitor_csv_import.dart';
import 'package:opennutritracker/features/settings/domain/soft_reference_toggle.dart';


MealNutrimentsEntity _n({
  double? energyKcal100,
  double? sodium100,
  double? salt100,
  double? vitaminB6100,
  double? dryResidue100,
  double? bicarbonate100,
  double? chloride100,
  Map<String, double>? extraNutrients100,
  List<String>? estimatedNutrientIds,
  String? saltSodiumBasis,
}) => MealNutrimentsEntity(
  energyKcal100: energyKcal100,
  carbohydrates100: null,
  fat100: null,
  proteins100: null,
  sugars100: null,
  saturatedFat100: null,
  fiber100: null,
  sodium100: sodium100,
  salt100: salt100,
  vitaminB6100: vitaminB6100,
  dryResidue100: dryResidue100,
  bicarbonate100: bicarbonate100,
  chloride100: chloride100,
  extraNutrients100: extraNutrients100,
  estimatedNutrientIds: estimatedNutrientIds,
  saltSodiumBasis: saltSodiumBasis,
);

MealEntity _meal({
  String name = 'test',
  String mealUnit = 'g',
  String? servingUnit,
  String? servingSize,
  MealNutrimentsEntity? nutriments,
}) => MealEntity(
  code: null,
  name: name,
  brands: null,
  url: null,
  mealQuantity: '100',
  mealUnit: mealUnit,
  servingQuantity: null,
  servingUnit: servingUnit,
  servingSize: servingSize,
  source: MealSourceEntity.custom,
  nutriments: nutriments ?? _n(energyKcal100: 100),
);

IntakeEntity _intake(
  MealEntity meal, {
  double amount = 100,
  String unit = 'g',
  IntakeTypeEntity type = IntakeTypeEntity.lunch,
}) => IntakeEntity(
  id: 'x-${meal.name}-$amount',
  unit: unit,
  amount: amount,
  type: type,
  meal: meal,
  dateTime: DateTime(2026, 12, 28, 12),
);

void main() {
  test('BUILD stamp fix21', () {
    expect(AppConst.buildTag, '20261227-17.fix24');
  });

  group('R035 dose unit label', () {
    test('1粒 stays 1粒, never 1g', () {
      expect(
        intakeAmountLabel(
          amount: 1,
          storedUnit: 'g',
          mealUnit: '粒',
          servingUnit: '粒',
        ),
        '1粒',
      );
      expect(
        intakeAmountLabel(
          amount: 2,
          storedUnit: 'g',
          servingSize: '1片',
        ),
        '2片',
      );
      expect(
        intakeAmountLabel(amount: 62.5, storedUnit: 'g', mealUnit: 'g'),
        '62.5g',
      );
    });

    test('B6 contribution: 1粒 5mg with per-dose basis', () {
      final meal = _meal(
        name: 'B6',
        mealUnit: '粒',
        servingUnit: '粒',
        nutriments: _n(vitaminB6100: 500),
      );
      final d = budgetMeasuredDetailsFromIntakes(
        [_intake(meal, amount: 1, type: IntakeTypeEntity.supplement)],
        'vitaminB6',
        SourceScope.allSources,
      );
      expect(d.details.single.value, closeTo(5, 0.001));
      expect(d.details.single.basisLabel, contains('1粒'));
      expect(d.details.single.basisLabel, isNot(contains('1g')));
    });
  });

  group('R038 salt/sodium provenance', () {
    IntakeEntity saltIntake(String? basis) => _intake(
      _meal(
        name: 'saltfood',
        nutriments: _n(
          sodium100: 500,
          salt100: 1,
          saltSodiumBasis: basis,
        ),
      ),
    );

    test('old record no choice: both originals + pending note', () {
      final d = budgetMeasuredDetailsFromIntakes(
        [saltIntake(null)],
        'sodium',
        SourceScope.allSources,
      );
      expect(d.details.single.value, closeTo(500, 0.001));
      expect(d.details.single.basisLabel, contains('尚未选择'));
      expect(d.details.single.basisLabel, contains('盐原值'));
      expect(d.details.single.basisLabel, contains('钠原值 500mg'));
    });

    test('chosen salt: 400 counted, sodium original kept uncounted', () {
      final d = budgetMeasuredDetailsFromIntakes(
        [saltIntake(SaltSodium.basisSalt)],
        'sodium',
        SourceScope.allSources,
      );
      expect(d.details.single.value, closeTo(400, 0.001));
      expect(d.details.single.basisLabel, contains('按所选盐计'));
    });

    test('chosen sodium: 500 counted, salt original kept uncounted', () {
      final d = budgetMeasuredDetailsFromIntakes(
        [saltIntake(SaltSodium.basisSodium)],
        'sodium',
        SourceScope.allSources,
      );
      expect(d.details.single.value, closeTo(500, 0.001));
      expect(d.details.single.basisLabel, contains('按所选钠计'));
    });
  });

  group('R041 macro goal fallback', () {
    test('null macros derive default split from calorie goal', () {
      final e = TrackedDayEntity.fromTrackedDayDBO(
        TrackedDayDBO(
          day: DateTime(2026, 12, 25),
          calorieGoal: 2688,
          caloriesTracked: 2447,
        ),
      );
      expect(e.carbsGoal, closeTo(2688 * 0.6 / 4, 0.001));
      expect(e.fatGoal, closeTo(2688 * 0.25 / 9, 0.001));
      expect(e.proteinGoal, closeTo(2688 * 0.15 / 4, 0.001));
    });

    test('saved custom split wins; zero goal stays zero-ish', () {
      final e = TrackedDayEntity.fromTrackedDayDBO(
        TrackedDayDBO(
          day: DateTime(2026, 12, 25),
          calorieGoal: 2000,
          caloriesTracked: 0,
          carbsGoal: 100,
          fatGoal: 50,
          proteinGoal: 150,
        ),
      );
      expect(e.carbsGoal, 100);
      expect(e.fatGoal, 50);
      expect(e.proteinGoal, 150);
    });
  });

  group('R042 oil is not water', () {
    test('oil ratio 0, honey low, water 1', () {
      expect(beverageWaterRatio('橄榄油'), 0);
      expect(beverageWaterRatio('olive oil'), 0);
      expect(beverageWaterRatio('aceite de oliva'), 0);
      expect(beverageWaterRatio('蜂蜜'), closeTo(0.17, 0.001));
      expect(beverageWaterRatio('矿泉水'), 1);
    });

    test('10ml oil adds no drinking water; quick water in details', () {
      final oil = _intake(
        _meal(
          name: '橄榄油',
          mealUnit: 'ml',
          nutriments: _n(energyKcal100: 900),
        ),
        amount: 10,
        unit: 'ml',
      );
      final totals = beverageWaterTotals([oil]);
      expect(totals.waterContentMl, 0);
      expect(totals.liquidVolumeMl, 0);
      final d = budgetMeasuredDetailsFromIntakes(
        const [],
        'water',
        SourceScope.allSources,
        quickWaterMl: 250,
      );
      expect(d.details.single.value, 250);
    });
  });

  test('R043 coverage label splits recorded vs valid days', () {
    final src = File(
      'lib/core/utils/calc/budget_intake_adapter.dart',
    ).readAsStringSync();
    expect(src, contains('未知不算0'));
    expect(src, contains('日均按有效'));
    expect(src, contains('recordedDays'));
  });

  test('R049 soft-reference notifier + panels listen', () {
    var heard = 0;
    void listener() => heard++;
    softReferenceJudgementNotifier.addListener(listener);
    softReferenceJudgementNotifier.value =
        !softReferenceJudgementNotifier.value;
    softReferenceJudgementNotifier.removeListener(listener);
    expect(heard, 1);
    for (final f in [
      'lib/features/diary/presentation/widgets/budget_level_panel.dart',
      'lib/features/diary/presentation/widgets/daily_nutrient_panel.dart',
    ]) {
      expect(File(f).readAsStringSync(), contains('_onSoftReferenceChanged'));
    }
    final backup = File(
      'lib/features/settings/presentation/widgets/full_backup_dialog.dart',
    ).readAsStringSync();
    expect(backup, contains('已触发下载'));
  });

  test('R050 vitamin C wording matches all-sources value', () {
    final src = File(
      'lib/core/utils/calc/budget_intake_adapter.dart',
    ).readAsStringSync();
    expect(src, contains('本行计全来源'));
    expect(src, isNot(contains('本行只计补剂端')));
  });

  group('R051 CSV fidelity', () {
    test('intake row round-trips salt/extra/estimate/basis', () {
      final meal = _meal(
        name: 'fish',
        nutriments: _n(
          energyKcal100: 120,
          sodium100: 500,
          salt100: 1,
          dryResidue100: 300,
          bicarbonate100: 100,
          chloride100: 20,
          extraNutrients100: {'methylmercury': 12.5, 'omega3EPA': 0.4},
          estimatedNutrientIds: ['sodium'],
          saltSodiumBasis: SaltSodium.basisSalt,
        ),
      );
      final dbo = IntakeDBO.fromIntakeEntity(_intake(meal));
      final csv = CsvDataExporter.intakesToCsv([dbo]);
      expect(csv.split('\n').first, contains('extra_nutrients_per_100g_json'));
      final back = CsvDataExporter.parseIntakesFromCsv(csv).single;
      final n = back.meal.nutriments;
      expect(n.salt100, 1);
      expect(n.dryResidue100, 300);
      expect(n.bicarbonate100, 100);
      expect(n.chloride100, 20);
      expect(n.extraNutrients100?['methylmercury'], 12.5);
      expect(n.extraNutrients100?['omega3EPA'], 0.4);
      expect(n.estimatedNutrientIds, ['sodium']);
      expect(n.saltSodiumBasis, SaltSodium.basisSalt);
    });

    test('tracked-day nutrient goals round-trip; old CSV parses', () {
      final day = TrackedDayDBO(
        day: DateTime(2026, 12, 25),
        calorieGoal: 2688,
        caloriesTracked: 2447,
        sodiumGoal: 1900,
        vitaminDGoal: 15,
      );
      final back = CsvDataExporter.parseTrackedDaysFromCsv(
        CsvDataExporter.trackedDaysToCsv([day]),
      ).single;
      expect(back.sodiumGoal, 1900);
      expect(back.vitaminDGoal, 15);
      final old = CsvDataExporter.parseIntakesFromCsv(
        'id,unit,amount,type,date_time,meal_name\n'
        'a,g,100,lunch,2026-12-25T12:00:00,old\n',
      );
      expect(old.single.meal.nutriments.salt100, isNull);
    });
  });

  group('R053 Cronometer portion', () {
    test('50 g dinner stays 50 g, totals preserved', () {
      final p = parseCompetitorCsv(
        'Day,Group,Food Name,Amount,Energy (kcal),Protein (g)\n'
        '2026-12-01,Dinner,Test dinner,50 g,60,5\n',
      );
      final e = p.entries.single;
      expect(e.amount, 50);
      expect(e.unit, 'g');
      expect(e.nutriments.energyKcal100, 120);
      expect(e.nutriments.proteins100, 10);
      final dbo = e.toIntakeDBO();
      expect(dbo.amount, 50);
      expect(dbo.meal.mealQuantity, '50');
    });

    test('amount parser units; servings unparseable', () {
      expect(parseCompetitorAmount('250 ml'), (250.0, 'ml'));
      expect(parseCompetitorAmount('1.5 oz')!.$1, closeTo(42.524, 0.001));
      expect(parseCompetitorAmount('1 tablet'), isNull);
      expect(parseCompetitorAmount(''), isNull);
    });
  });
}
