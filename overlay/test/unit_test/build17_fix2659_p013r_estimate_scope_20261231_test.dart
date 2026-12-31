// fix26.59 row13 residual: pure declared-estimate G/S in an
// ordinary meal must still show as T2 occupancy estimate 200.
// F/G/S fields themselves imply supplement/fortified source,
// mirroring measured source promotion; other nutrients from the
// same ordinary intake must not leak into the scoped row.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';

MealEntity _meal({
  Map<String, double>? extra,
  List<String>? estimated,
  double? vitaminC,
}) => MealEntity(
  code: null,
  name: '普通餐估算5MTHF',
  brands: null,
  url: null,
  mealQuantity: '100',
  mealUnit: 'g',
  servingQuantity: null,
  servingUnit: null,
  servingSize: null,
  source: MealSourceEntity.custom,
  nutriments: MealNutrimentsEntity(
    energyKcal100: 100,
    carbohydrates100: 10,
    fat100: 1,
    proteins100: 5,
    sugars100: 1,
    saturatedFat100: 0.5,
    fiber100: 1,
    vitaminC100: vitaminC,
    extraNutrients100: extra,
    estimatedNutrientIds: estimated,
  ),
);

IntakeEntity _ordinary(MealEntity meal) => IntakeEntity(
  id: 'x-${meal.name}',
  unit: 'g',
  amount: 100,
  type: IntakeTypeEntity.lunch,
  dateTime: DateTime(2026, 12, 31, 12),
  meal: meal,
);

void main() {
  test('BUILD four places fix26.59', () {
    expect(AppConst.buildTag, '20261227-17.fix26.59');
    for (final path in [
      'web/index.html',
      'web/nb_service_worker.js',
      'lib/core/utils/app_const.dart',
      'lib/features/diary/presentation/widgets/panel_compute_cache.dart',
    ]) {
      expect(
        File(path).readAsStringSync(),
        contains('20261227-17.fix26.59'),
        reason: path,
      );
    }
  });

  test('pure estimate G/S ordinary meal shows T2 estimate 200', () {
    final intake = _ordinary(
      _meal(
        extra: {'folate5MthfFortified': 100, 'folate5MthfSupplement': 100},
        estimated: ['folate5MthfFortified', 'folate5MthfSupplement'],
        vitaminC: 50,
      ),
    );
    final measured = budgetRecordsFromIntakes([intake]).single;
    expect(measured.amounts.containsKey('folicAcidSynthetic'), isFalse);
    final scoped = budgetEstimatesFromIntakes([
      intake,
    ], scope: SourceScope.supplementAndFortified);
    expect(scoped['folicAcidSynthetic']?.total, closeTo(200, 0.001));
    expect(scoped['folicAcidSynthetic']?.details.length, 2);
    // No whole-intake promotion: ordinary vitamin C estimate
    // must not leak into supplement+fortified scope.
    expect(scoped.containsKey('vitaminC'), isFalse);
    final split = budgetMissingSplitFromIntakes(
      [intake],
      'folicAcidSynthetic',
      SourceScope.supplementAndFortified,
    );
    expect(split.estimatedRecords, 1);
    expect(split.unknownRecords, 0);
  });

  test('pure estimate F ordinary meal shows T2 estimate', () {
    final intake = _ordinary(
      _meal(
        extra: {'folicAcidSynthetic': 250},
        estimated: ['folicAcidSynthetic'],
      ),
    );
    final scoped = budgetEstimatesFromIntakes([
      intake,
    ], scope: SourceScope.supplementAndFortified);
    expect(scoped['folicAcidSynthetic']?.total, closeTo(250, 0.001));
  });

  test('measured G/S ordinary meal detail equals judged occupancy', () {
    final intake = _ordinary(
      _meal(extra: {'folate5MthfFortified': 100, 'folate5MthfSupplement': 100}),
    );
    expect(
      budgetRecordsFromIntakes([intake]).single.amounts['folicAcidSynthetic'],
      200,
    );
    final detail = budgetMeasuredDetailsFromIntakes(
      [intake],
      'folicAcidSynthetic',
      SourceScope.supplementAndFortified,
    );
    expect(detail.total, closeTo(200, 0.001));
  });

  test('warning layer counts pure estimate G/S toward T2 cap', () {
    final existing = _ordinary(
      _meal(
        extra: {'folate5MthfFortified': 450, 'folate5MthfSupplement': 450},
        estimated: ['folate5MthfFortified', 'folate5MthfSupplement'],
      ),
    );
    final candidateMeal = _meal(extra: {'folicAcidSynthetic': 200});
    final warnings = ulWarningsForCandidates(
      todayIntakes: [existing],
      candidates: [(meal: candidateMeal, grams: 100, isSupplement: false)],
      day: DateTime(2026, 12, 31),
    );
    final folate = warnings.where((w) => w.nutrientId == 'folicAcidSynthetic');
    expect(folate, isNotEmpty);
    expect(folate.first.estimateInvolved, isTrue);
  });
}
