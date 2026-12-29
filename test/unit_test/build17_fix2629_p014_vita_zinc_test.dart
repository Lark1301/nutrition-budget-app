// fix26.29 row14 P1-A15/M13 vitamin A / zinc phytate tiers.
// Preformed UL counts preformed only; total activity RE =
// preformed + beta-carotene/6 + other provitamin A/12 (EFSA);
// generic carotenoids never convert. Zinc PRI by phytate tier,
// UL 25mg/day independent.
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/fix23_rules.dart';
import 'package:opennutritracker/core/utils/json_meal_importer.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_groups_form.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';

MealEntity _meal(
  String name, {
  Map<String, double>? extra,
  double? vitaminA,
  double? zinc,
  List<String>? estimated,
  MealSourceEntity source = MealSourceEntity.custom,
}) => MealEntity(
  code: null,
  name: name,
  brands: null,
  url: null,
  mealQuantity: '100',
  mealUnit: 'g',
  servingQuantity: null,
  servingUnit: null,
  servingSize: null,
  source: source,
  nutriments: MealNutrimentsEntity(
    energyKcal100: 100,
    carbohydrates100: 10,
    fat100: 1,
    proteins100: 5,
    sugars100: 1,
    saturatedFat100: 0.5,
    fiber100: 1,
    vitaminA100: vitaminA,
    zinc100: zinc,
    extraNutrients100: extra,
    estimatedNutrientIds: estimated,
  ),
);

IntakeEntity _intake(MealEntity meal, {double amount = 100}) => IntakeEntity(
  id: 'x-${meal.name}-$amount',
  unit: 'g',
  amount: amount,
  type: IntakeTypeEntity.snack,
  dateTime: DateTime(2026, 12, 29, 12),
  meal: meal,
);

void main() {
  test('BUILD stamp fix26.29', () {
    expect(AppConst.buildTag, '20261227-17.fix26.29');
  });

  test('A15: preformed 200 + beta 3300 = total 750, UL row 200', () {
    final r = budgetRecordsFromIntakes([
      _intake(
        _meal('维A', extra: {'vitaminAPreformed': 200, 'betaCarotene': 3300}),
      ),
    ]).single;
    expect(r.amounts['vitaminAPreformed'], 200);
    expect(r.amounts['vitaminATotalRE'], closeTo(750, 0.001));
    // Generic carotenoids never convert, bare RAE never preformed.
    final g = budgetRecordsFromIntakes([
      _intake(
        _meal(
          '泛类',
          vitaminA: 900,
          extra: {'carotenoids': 3300},
          source: MealSourceEntity.off,
        ),
      ),
    ]).single;
    expect(g.amounts.containsKey('vitaminAPreformed'), isFalse);
    expect(g.amounts.containsKey('vitaminATotalRE'), isFalse);
  });

  test('other provitamin A field /12 into total, not UL', () {
    expect(nutrientFieldCatalog.any((d) => d.id == 'otherProvitaminA'), isTrue);
    final r = budgetRecordsFromIntakes([
      _intake(
        _meal(
          '维A原',
          extra: {
            'vitaminAPreformed': 200,
            'betaCarotene': 3300,
            'otherProvitaminA': 1200,
          },
        ),
      ),
    ]).single;
    expect(r.amounts['vitaminAPreformed'], 200);
    expect(r.amounts['vitaminATotalRE'], closeTo(850, 0.001));
  });

  test('estimated beta/preformed feed total RE estimate layer', () {
    final intake = _intake(
      _meal(
        '估维A',
        extra: {'vitaminAPreformed': 100, 'betaCarotene': 6000},
        estimated: ['vitaminAPreformed', 'betaCarotene'],
      ),
    );
    final estimates = budgetEstimatesFromIntakes([intake]);
    expect(estimates['vitaminATotalRE']?.total, closeTo(1100, 0.001));
    expect(
      declaredEstimateAmount(intake, 'vitaminATotalRE'),
      closeTo(1100, 0.001),
    );
    // Measured judgement stays empty for declared estimates.
    final r = budgetRecordsFromIntakes([intake]).single;
    expect(r.amounts.containsKey('vitaminATotalRE'), isFalse);
  });

  test('form shows explicit preformed, not legacy total RAE', () {
    final n = _meal(
      '显式预制',
      vitaminA: 900,
      extra: {'vitaminAPreformed': 100},
    ).nutriments;
    final controllers = createNutrientControllers(n);
    addTearDown(() => disposeNutrientControllers(controllers));
    expect(double.parse(controllers['vitaminAPreformed']!.text), 100);
  });

  test('zinc tiers both sexes, unknown lowest, UL independent', () {
    expect(zincPhytateTier(female: false, phytateMgPerDay: 299).priMg, 9.4);
    expect(zincPhytateTier(female: false, phytateMgPerDay: 600).priMg, 11.7);
    expect(zincPhytateTier(female: true, phytateMgPerDay: 900).priMg, 11.0);
    expect(zincPhytateTier(female: true, phytateMgPerDay: 1200).priMg, 12.7);
    expect(zincPhytateTier(female: false).unknown, isTrue);
    final defs = budgetDefinitionsFor(weekly: true, phytateMgPerDay: 600);
    final zinc = [
      for (final l in defs)
        for (final n in l.nutrients)
          if (n.nutrientId == 'zinc' && n.lower != null) n,
    ].single;
    expect(zinc.lower!.amount, closeTo(11.7 * 7, 0.001));
    expect(zinc.upper!.amount, 175);
  });

  test('partial phytate coverage labelled at-least, tier is floor', () {
    final defs = budgetDefinitionsFor(
      weekly: true,
      phytateMgPerDay: 600,
      phytatePartial: true,
    );
    final zinc = [
      for (final l in defs)
        for (final n in l.nutrients)
          if (n.nutrientId == 'zinc' && n.lower != null) n,
    ].single;
    expect(zinc.note, contains('已知至少'));
    expect(zinc.note, contains('可能更高'));
    expect(zinc.lower!.amount, closeTo(11.7 * 7, 0.001));
  });

  test('paste + JSON beta/phytate/zinc retained, beta IU not raw ug', () {
    final parsed = parseNutritionLabelPaste(
      '{"name":"QA-AZN","energyKcal":100,"zinc":10,"phytate":600,'
      '"betaCarotene":3300,"otherProvitaminA":1200}',
    );
    final n = parsed.toNutriments();
    expect(n.zinc100, 10);
    expect(n.extraNutrients100?['phytate'], 600);
    expect(n.extraNutrients100?['betaCarotene'], 3300);
    expect(n.extraNutrients100?['otherProvitaminA'], 1200);
    final imported = JsonMealImporter.parse(
      '[{"name":"QA-AZN2","kcal":100,"protein":5,"carbs":10,"fat":1,'
      '"zinc":10,"phytate":600,"betaCarotene":3300}]',
    );
    expect(imported.errors, isEmpty);
    final inN = imported.intakes.single.meal.nutriments;
    expect(inN.zinc100, 10);
    expect(inN.extraNutrients100?['phytate'], 600);
    expect(inN.extraNutrients100?['betaCarotene'], 3300);
    // Beta-carotene IU must not be stored as the same number of ug.
    final iu = parseNutritionLabelPaste('QA-BIU\nβ-胡萝卜素 10000 IU');
    final iuBeta = iu.toNutriments().extraNutrients100?['betaCarotene'];
    expect(iuBeta, isNot(10000));
  });
}
