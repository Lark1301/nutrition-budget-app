// fix26.22 row8 P1-A09/M05: estimate split full branches.
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/insights/borrowed_logic.dart';

IntakeEntity _intake(
  String name,
  MealNutrimentsEntity n, {
  double amount = 100,
}) {
  return IntakeEntity(
    id: name,
    unit: 'g',
    amount: amount,
    type: IntakeTypeEntity.breakfast,
    dateTime: DateTime(2026, 12, 29, 8),
    meal: MealEntity(
      code: null,
      name: name,
      brands: null,
      url: null,
      mealQuantity: '100',
      mealUnit: 'g',
      servingQuantity: null,
      servingUnit: null,
      servingSize: null,
      source: MealSourceEntity.custom,
      nutriments: n,
    ),
  );
}

MealNutrimentsEntity _n({
  double? sodium,
  List<String>? est,
  Map<String, double>? extra,
  double? sugars,
}) {
  return MealNutrimentsEntity(
    energyKcal100: 100,
    carbohydrates100: 10,
    fat100: 1,
    proteins100: 1,
    sugars100: sugars,
    saturatedFat100: 0,
    fiber100: 0,
    sodium100: sodium,
    extraNutrients100: extra,
    estimatedNutrientIds: est,
  );
}

void main() {
  group('fix26.22 row8 estimate split', () {
    // Astra M05 construction: measured 1850 + estimate 250 + unknown
    // + explicit 0. Judgement measured-only; combined 2100 may exceed.
    final intakes = [
      _intake('QA2622-measured', _n(sodium: 1850)),
      _intake('QA2622-estimate', _n(sodium: 250, est: ['sodium'])),
      _intake('QA2622-unknown', _n()),
      _intake('QA2622-zero', _n(sodium: 0)),
    ];

    test('measured/estimate/unknown/explicit-zero split + may-exceed', () {
      final records = budgetRecordsFromIntakes(intakes);
      final levels = BudgetEngine.evaluateDay(
        defaultDailyLevelDefinitions,
        records,
        DateTime(2026, 12, 29),
        bodyWeightKg: 70,
      );
      final r = levels
          .expand((l) => l.nutrients)
          .firstWhere((e) => e.nutrientId == 'sodium');
      expect(
        r.total,
        1850,
        reason: 'estimate/unknown/zero leaked into measured',
      );
      expect(
        r.status,
        isNot(BudgetStatus.over),
        reason: 'estimate must not judge over',
      );
      final split = budgetMissingSplitFromIntakes(
        intakes,
        'sodium',
        SourceScope.allSources,
      );
      expect(split.estimatedRecords, 1);
      expect(
        split.unknownRecords,
        1,
        reason: 'explicit 0 must not count unknown',
      );
      final est = budgetEstimatesFromIntakes(intakes)['sodium']!;
      expect(est.total, 250);
      expect(est.details.fold<double>(0, (s, d) => s + d.value), 250);
      expect(est.details.single.sourceLabel, contains('估算'));
      expect(est.details.single.basisLabel, contains('250'));
      final headline = budgetHeadlineZh(
        r,
        weekly: false,
        estimate: est,
        percentLabelBase: '占上限',
        missingSplit: split,
      );
      expect(headline.amountText, contains('1850'));
      expect(headline.amountText, contains('1项估算覆盖'));
      expect(headline.amountText, contains('1项真未知'));
      expect(headline.amountText, contains('2100'));
      expect(headline.amountText, contains('含估算可能超过上限'));
    });

    test('explicit zero alone is explicitZero, not unknown', () {
      final records = budgetRecordsFromIntakes([intakes.last]);
      final levels = BudgetEngine.evaluateDay(
        defaultDailyLevelDefinitions,
        records,
        DateTime(2026, 12, 29),
        bodyWeightKg: 70,
      );
      final r = levels
          .expand((l) => l.nutrients)
          .firstWhere((e) => e.nutrientId == 'sodium');
      expect(r.dataState, BudgetDataState.explicitZero);
      expect(budgetAmountLabelZh(r), contains('0'));
      expect(budgetAmountLabelZh(r), isNot(contains('未知')));
    });

    test('downloadable CSV carries added-sugar fields + estimate split', () {
      final csv = intakesToCsv([
        _intake(
          'QA2622-sugar',
          _n(sodium: 10, sugars: 20, extra: {'addedSugars': 12.5}),
          amount: 200,
        ),
        _intake('QA2622-estimate', _n(sodium: 250, est: ['sodium'])),
      ]);
      final lines = csv.split('\n');
      final header = lines.first.split(',');
      expect(
        header,
        contains('added_sugars_per_100g'),
        reason: 'added sugar label value missing from download CSV',
      );
      expect(
        header,
        contains('added_sugars'),
        reason: 'added sugar portion amount missing from download CSV',
      );
      final sugarRow = lines[1].split(',');
      expect(sugarRow[header.indexOf('added_sugars_per_100g')], '12.50');
      expect(sugarRow[header.indexOf('added_sugars')], '25.00');
      // Estimate value must not masquerade as measured sodium, and
      // must be recoverable from the export (not just the id list).
      final estRow = lines[2].split(',');
      expect(
        estRow[header.indexOf('sodium')],
        '',
        reason: 'estimate leaked into measured sodium column',
      );
      expect(
        header,
        contains('estimated_amounts'),
        reason: 'estimate amounts missing from download CSV',
      );
      expect(
        estRow[header.indexOf('estimated_amounts')],
        contains('sodium=250.00'),
      );
      expect(estRow[header.indexOf('estimated_nutrients')], 'sodium');
    });
  });
}
