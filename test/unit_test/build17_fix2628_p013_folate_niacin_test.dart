// fix26.28 row13 P1-A16/A17 folate/5-MTHF + niacin form.
// DFE = N + 1.7F + 1.7G + kS (k by DAY supplement 5-MTHF total);
// T2 occupancy = F+G+S. Untyped niacin NE = 待核, never counted
// conservatively as nicotinic acid on any page.
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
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
  double? niacin,
  List<String>? estimated,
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
  source: MealSourceEntity.custom,
  nutriments: MealNutrimentsEntity(
    energyKcal100: 100,
    carbohydrates100: 10,
    fat100: 1,
    proteins100: 5,
    sugars100: 1,
    saturatedFat100: 0.5,
    fiber100: 1,
    niacin100: niacin,
    extraNutrients100: extra,
    estimatedNutrientIds: estimated,
  ),
);

IntakeEntity _intake(
  MealEntity meal, {
  IntakeTypeEntity type = IntakeTypeEntity.supplement,
  double amount = 100,
}) => IntakeEntity(
  id: 'x-${meal.name}-$amount',
  unit: 'g',
  amount: amount,
  type: type,
  dateTime: DateTime(2026, 12, 29, 12),
  meal: meal,
);

void main() {
  test('BUILD stamp fix26.28', () {
    expect(AppConst.buildTag, '20261227-17.fix26.28');
  });

  test('DFE synthesis N+F+G+S and T2 occupancy, k by day S', () {
    final one = _intake(
      _meal(
        '叶酸补剂',
        extra: {
          'folateDFE': 100,
          'folicAcidSynthetic': 100,
          'folate5MthfFortified': 100,
          'folate5MthfSupplement': 100,
        },
      ),
    );
    final r = budgetRecordsFromIntakes([one]).single;
    expect(r.amounts['folateDFE'], closeTo(610, 0.001));
    expect(r.amounts['folicAcidSynthetic'], 300);
    // Day S = 250+250 = 500 >= 400 -> k=2.0 for the whole group.
    final a = _intake(_meal('S甲', extra: {'folate5MthfSupplement': 250}));
    final b = _intake(_meal('S乙', extra: {'folate5MthfSupplement': 250}));
    final records = budgetRecordsFromIntakes([a, b]);
    expect(records.first.amounts['folateDFE'], 500);
    expect(records.last.amounts['folateDFE'], 500);
  });

  test('form parent DFE total includes F/G/S, reopen resave stable', () {
    final n = _meal(
      '叶酸表单',
      extra: {
        'folateDFE': 100,
        'folicAcidSynthetic': 100,
        'folate5MthfFortified': 100,
        'folate5MthfSupplement': 100,
      },
    ).nutriments;
    final controllers = createNutrientControllers(n);
    addTearDown(() => disposeNutrientControllers(controllers));
    // Parent = 100 + 1.7*(100+100+100) = 610.
    expect(double.parse(controllers['folateDFE']!.text), closeTo(610, 0.001));
    final rebuilt = nutrimentsFromNutrientValues(
      readNutrientControllers(controllers),
    );
    expect(rebuilt.extraNutrients100?['folateDFE'], closeTo(100, 0.001));
    expect(rebuilt.extraNutrients100?['folate5MthfFortified'], 100);
    expect(rebuilt.extraNutrients100?['folate5MthfSupplement'], 100);
  });

  test('paste DFE total with F/G/S deducts all, no double count', () {
    final parsed = parseNutritionLabelPaste(
      '{"name":"QA-FOL","energyKcal":100,"folateDFE":610,'
      '"folicAcid":100,"5mthfFortified":100,"5mthfSupplement":100}',
    );
    final n = parsed.toNutriments();
    expect(n.extraNutrients100?['folateDFE'], closeTo(100, 0.001));
    final r = budgetRecordsFromIntakes([_intake(_meal('QA-FOL2', extra: n.extraNutrients100))]).single;
    expect(r.amounts['folateDFE'], closeTo(610, 0.001));
    expect(r.amounts['folicAcidSynthetic'], 300);
  });

  test('JSON import DFE total with F/G/S deducts all', () {
    final result = JsonMealImporter.parse(
      '[{"name":"QA-JSON-FOL","kcal":100,"protein":5,"carbs":10,'
      '"fat":1,"amount":100,"mealType":"supplement",'
      '"folateDFE":610,"folicAcid":100,"5mthfFortified":100,'
      '"5mthfSupplement":100}]',
      now: DateTime(2026, 12, 29),
    );
    expect(result.errors, isEmpty);
    final intake = result.intakes.single;
    expect(
      intake.meal.nutriments.extraNutrients100?['folateDFE'],
      closeTo(100, 0.001),
    );
    final r = budgetRecordsFromIntakes([intake]).single;
    expect(r.amounts['folateDFE'], closeTo(610, 0.001));
    expect(r.amounts['folicAcidSynthetic'], 300);
  });

  test('declared-estimate G/S feed DFE estimate, not measured', () {
    final intake = _intake(
      _meal(
        '估算5MTHF',
        extra: {'folate5MthfFortified': 100, 'folate5MthfSupplement': 100},
        estimated: ['folate5MthfFortified', 'folate5MthfSupplement'],
      ),
    );
    final measured = budgetRecordsFromIntakes([intake]).single;
    expect(measured.amounts.containsKey('folateDFE'), isFalse);
    expect(measured.amounts.containsKey('folicAcidSynthetic'), isFalse);
    final estimates = budgetEstimatesFromIntakes([intake]);
    expect(estimates['folateDFE']?.total, closeTo(340, 0.001));
    expect(estimates['folicAcidSynthetic']?.total, closeTo(200, 0.001));
    // Warning layer estimate amount mirrors the same synthesis.
    expect(declaredEstimateAmount(intake, 'folateDFE'), closeTo(340, 0.001));
    expect(
      declaredEstimateAmount(intake, 'folicAcidSynthetic'),
      closeTo(200, 0.001),
    );
  });

  test('untyped supplement NE is 待核 unknown, never nicotinic cap', () {
    final intake = _intake(_meal('烟酸未分型补剂', niacin: 16));
    final record = budgetRecordsFromIntakes([intake]).single;
    expect(record.amounts['niacinNE'], 16);
    expect(record.amounts.containsKey('nicotinicAcid'), isFalse);
    expect(record.unknownNutrientIds, contains('nicotinicAcid'));
    expect(record.unknownNutrientIds, contains('nicotinamide'));
    final assessment = niacinFormAssessmentFromIntakes([intake]);
    expect(assessment.needsFormCheck, isTrue);
    expect(assessment.hasCapWarning, isFalse);
    // Daily + weekly definitions both carry the form rows in
    // supplement+fortified scope (cross-page same caliber).
    for (final weekly in [false, true]) {
      final rows = budgetDefinitionsFor(weekly: weekly)
          .expand((l) => l.nutrients)
          .where((n) => n.nutrientId == 'nicotinicAcid')
          .toList();
      expect(rows, isNotEmpty);
      expect(
        rows.every((n) => n.scope == SourceScope.supplementAndFortified),
        isTrue,
      );
      expect(rows.any((n) => n.upper?.amount == 10), isTrue);
    }
    // Adding another untyped NE portion raises no cap warning.
    final warnings = ulWarningsForCandidates(
      todayIntakes: [intake],
      candidates: [(meal: _meal('烟酸候选', niacin: 16), grams: 100, isSupplement: true)],
      day: DateTime(2026, 12, 29),
    );
    expect(warnings.where((w) => w.nutrientId == 'nicotinicAcid'), isEmpty);
    expect(warnings.where((w) => w.nutrientId == 'nicotinamide'), isEmpty);
  });

  test('explicit nicotinic acid over 10 still warns, food NE ignored', () {
    final food = _intake(
      _meal('普通食物', niacin: 30),
      type: IntakeTypeEntity.breakfast,
    );
    expect(
      budgetRecordsFromIntakes([food]).single.unknownNutrientIds,
      isNot(contains('nicotinicAcid')),
    );
    final warnings = ulWarningsForCandidates(
      todayIntakes: const [],
      candidates: [
        (
          meal: _meal('明确烟酸', niacin: 16, extra: {'nicotinicAcid': 16}),
          grams: 100,
          isSupplement: true,
        ),
      ],
      day: DateTime(2026, 12, 29),
    );
    expect(
      warnings.where((w) => w.nutrientId == 'nicotinicAcid'),
      isNotEmpty,
    );
  });
}
