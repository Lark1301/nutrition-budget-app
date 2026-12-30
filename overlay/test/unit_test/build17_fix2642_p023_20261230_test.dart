import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/csv_meal_importer.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';
import 'package:opennutritracker/features/settings/domain/custom_food_text_import.dart';

NutrientResult _r({
  String id = 'cadmium',
  double total = 0,
  double? upper = 17.5,
  int windowDays = 7,
  int validDays = 0,
  int windowRecords = 0,
  int inScope = 0,
  int known = 0,
  int missing = 0,
  bool weeklyCumulative = true,
  double? highest,
  DateTime? highestDay,
  BudgetStatus status = BudgetStatus.ok,
}) => NutrientResult(
  nutrientId: id,
  total: total,
  lowerBudget: null,
  upperBudget: upper,
  lowerStrength: null,
  upperStrength: BudgetStrength.official,
  scope: SourceScope.allSources,
  pureUpperLimit: true,
  upperLimitKind: UpperLimitKind.bounded,
  referencePointBudget: null,
  status: status,
  missingRecords: missing,
  note: null,
  weeklyCumulative: weeklyCumulative,
  windowDays: windowDays,
  validDays: validDays,
  highestDayTotal: highest,
  highestDay: highestDay,
  inScopeRecordCount: inScope,
  windowRecordCount: windowRecords,
  knownRecordCount: known,
  recordedDays: validDays,
);

IntakeEntity _intake({
  required String name,
  required Map<String, double> extra,
  IntakeTypeEntity type = IntakeTypeEntity.breakfast,
  double amount = 100,
}) => IntakeEntity(
  id: name,
  unit: 'g',
  amount: amount,
  type: type,
  dateTime: DateTime(2026, 12, 29, 8),
  meal: MealEntity(
    code: null,
    name: name,
    url: null,
    mealQuantity: '100',
    mealUnit: 'g',
    servingQuantity: 100,
    servingUnit: 'g',
    servingSize: '',
    nutriments: MealNutrimentsEntity(
      energyKcal100: 100,
      carbohydrates100: 10,
      fat100: 5,
      proteins100: 8,
      sugars100: null,
      saturatedFat100: null,
      fiber100: null,
      extraNutrients100: extra,
    ),
    source: MealSourceEntity.custom,
  ),
);

void main() {
  test('empty week four states stay distinct, no fabricated 0%', () {
    final empty = budgetHeadlineZh(
      _r(),
      weekly: true,
      percentLabelBase: '占周参考',
    );
    expect(empty.amountText, contains('近7天无记录，暂无法评估'));
    expect(empty.showBar, isFalse);
    expect(empty.percentValue, isNull);

    final unknown = budgetHeadlineZh(
      _r(windowRecords: 2, inScope: 2, missing: 2),
      weekly: true,
      percentLabelBase: '占周参考',
    );
    expect(unknown.amountText, contains('未知'));
    expect(unknown.amountText, isNot(contains('0.0')));
    expect(unknown.showBar, isFalse);

    final zero = budgetHeadlineZh(
      _r(windowRecords: 1, inScope: 1, known: 1, validDays: 1),
      weekly: true,
      percentLabelBase: '占周参考',
    );
    expect(zero.amountText, contains('0'));
    expect(zero.amountText, contains('覆盖'));
    expect(zero.percentValue, contains('0'));

    final notApplicable = budgetHeadlineZh(
      _r(windowRecords: 3, inScope: 0),
      weekly: true,
      percentLabelBase: '占周参考',
    );
    expect(notApplicable.amountText, contains('不适用'));
    expect(notApplicable.showBar, isFalse);
  });

  test('paste text LOD keeps interval markers, open and closed', () {
    final parsed = parseNutritionLabelPaste(
      '每100g 能量 100kcal 镉 <1µg 甲基汞 ≤5µg 钠 <500mg',
    );
    expect(parsed.extraNutrients100['cadmium'], 1);
    expect(parsed.extraNutrients100['lod:cadmium'], 1);
    expect(parsed.extraNutrients100['lodOpen:cadmium'], 1);
    expect(parsed.extraNutrients100['methylmercury'], 5);
    expect(parsed.extraNutrients100['lod:methylmercury'], 5);
    expect(
      parsed.extraNutrients100.containsKey('lodOpen:methylmercury'),
      isFalse,
    );
    expect(parsed.sodiumMg100, 500);
    expect(parsed.extraNutrients100['lod:sodium'], 500);
    expect(parsed.extraNutrients100['lodOpen:sodium'], 1);
  });

  test('custom food line format keeps pollutants and LOD markers', () {
    final parsed = parseCustomFoodText(
      'QA鱼: kcal 100 protein 10 cadmium <1 methylmercury ≤5 sodium <500',
    );
    expect(parsed.errors, isEmpty);
    final n = parsed.meals.single.nutriments;
    expect(n.extraNutrients100?['cadmium'], 1);
    expect(n.extraNutrients100?['lod:cadmium'], 1);
    expect(n.extraNutrients100?['lodOpen:cadmium'], 1);
    expect(n.extraNutrients100?['methylmercury'], 5);
    expect(n.extraNutrients100?['lod:methylmercury'], 5);
    expect(n.extraNutrients100?.containsKey('lodOpen:methylmercury'), isFalse);
    expect(n.sodium100, 500);
    expect(n.extraNutrients100?['lod:sodium'], 500);
    expect(n.extraNutrients100?['lodOpen:sodium'], 1);
  });

  test('custom food CSV LOD cells keep interval, not unknown/point', () {
    final parsed = CsvMealImporter.parse(
      'name,kcal_per_100g,carbs_per_100g,fiber_per_100g\n'
      'QA,100,<10,≤2\n',
    );
    expect(parsed.errors, isEmpty);
    final n = parsed.meals.single.nutriments;
    expect(n.carbohydrates100, 10);
    expect(n.fiber100, 2);
    expect(n.extraNutrients100?['lod:carbohydrates'], 10);
    expect(n.extraNutrients100?['lodOpen:carbohydrates'], 1);
    expect(n.extraNutrients100?['lod:fibre'], 2);
    expect(n.extraNutrients100?.containsKey('lodOpen:fibre'), isFalse);
  });

  test('weekly scaling: average and highest day both interval', () {
    // One valid day, sodium LOD width 700 of a 1400 total; weekly
    // non-cumulative row: average over 1 valid day, highest same day.
    final r = _r(
      id: 'sodium',
      total: 1400,
      upper: 14000,
      validDays: 1,
      windowRecords: 1,
      inScope: 1,
      known: 1,
      weeklyCumulative: false,
      highest: 1400,
      highestDay: DateTime(2026, 12, 29),
    );
    final label = budgetWeeklyAmountLabelZh(
      r,
      lodIntervalWidth: 700,
      lodUpperOpen: true,
    );
    expect(label, contains('日均 [700, 1400)mg'));
    expect(label, contains('最高日 12月29日 [700, 1400)mg'));
  });

  test('contribution detail closed LOD reads ≤ and closed interval', () {
    final details = budgetMeasuredDetailsFromIntakes(
      [
        _intake(name: 'QA闭区间', extra: {'cadmium': 5, 'lod:cadmium': 5}),
      ],
      'cadmium',
      SourceScope.allSources,
    );
    expect(details.details.single.basisLabel, contains('≤5'));
    expect(details.details.single.basisLabel, contains('[0, 5]'));
    expect(details.details.single.lodUpperBound, isTrue);
  });

  test('LOD width is scope-aware, supplement row excludes food LOD', () {
    final intakes = [
      _intake(
        name: 'QA食物镉',
        extra: {'cadmium': 2, 'lod:cadmium': 2, 'lodOpen:cadmium': 1},
      ),
      _intake(
        name: '【补剂】QA镉',
        type: IntakeTypeEntity.supplement,
        extra: {'cadmium': 3, 'lod:cadmium': 3},
      ),
    ];
    expect(
      lodIntervalWidthFromIntakes(
        intakes,
        'cadmium',
        SourceScope.supplementAndFortified,
      ),
      3,
    );
    expect(
      lodIntervalWidthFromIntakes(intakes, 'cadmium', SourceScope.allSources),
      5,
    );
    expect(
      lodUpperOpenFromIntakes(
        intakes,
        'cadmium',
        SourceScope.supplementAndFortified,
      ),
      isFalse,
    );
    expect(
      lodUpperOpenFromIntakes(intakes, 'cadmium', SourceScope.allSources),
      isTrue,
    );
  });

  test('pollutant estimate crossing: deep orange, advisory, not over', () {
    final r = _r(
      total: 85,
      upper: 91,
      validDays: 1,
      windowRecords: 2,
      inScope: 2,
      known: 1,
      missing: 1,
    );
    final headline = budgetHeadlineZh(
      r,
      weekly: true,
      estimate: const BudgetEstimate(8, 1),
      percentLabelBase: '占周参考',
    );
    expect(headline.amountText, contains('含估算可能超过上限'));
    expect(headline.amountText, contains('建议避免继续摄入'));
    expect(headline.amountText, isNot(contains('已超')));
    expect(
      nutrientAlarmState(r, combinedTotal: 93),
      NutrientAlarmState.estimateOver,
    );
    // Non-pollutant crossing keeps the plain wording.
    final sodium = budgetHeadlineZh(
      _r(
        id: 'sodium',
        total: 1800,
        upper: 2000,
        windowDays: 1,
        validDays: 1,
        windowRecords: 2,
        inScope: 2,
        known: 1,
        missing: 1,
        weeklyCumulative: false,
      ),
      weekly: false,
      estimate: const BudgetEstimate(300, 1),
      percentLabelBase: '占上限',
    );
    expect(sodium.amountText, contains('含估算可能超过上限'));
    expect(sodium.amountText, isNot(contains('建议避免继续摄入')));
  });

  test('BUILD three places fix26.42', () {
    expect(AppConst.buildTag, '20261227-17.fix26.42');
    expect(
      File(
        'lib/features/diary/presentation/widgets/panel_compute_cache.dart',
      ).readAsStringSync(),
      contains('20261227-17.fix26.42'),
    );
    expect(
      File('web/index.html').readAsStringSync(),
      contains('20261227-17.fix26.42'),
    );
  });
}
