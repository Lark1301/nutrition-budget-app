// fix24: import caffeine/copper, LOD range+endpoints, free
// sugar save crash, 5-MTHF adapter, beta-carotene T4, DHA
//专项， vitamin E free alpha, caffeine event id.
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/fix23_rules.dart';
import 'package:opennutritracker/core/utils/calc/fix24_rules.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';
import 'package:opennutritracker/features/settings/domain/competitor_csv_import.dart';

MealEntity _meal(String name, {Map<String, double>? extra, double? sugars}) =>
    MealEntity(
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
        fat100: null,
        proteins100: null,
        sugars100: sugars,
        saturatedFat100: null,
        fiber100: null,
        extraNutrients100: extra,
      ),
    );

IntakeEntity _intake(
  MealEntity m, {
  IntakeTypeEntity type = IntakeTypeEntity.breakfast,
  double amount = 100,
}) => IntakeEntity(
  id: 'x-${m.name}-${type.name}-$amount',
  unit: 'g',
  amount: amount,
  type: type,
  meal: m,
  dateTime: DateTime(2026, 12, 28, 12),
);

void main() {
  test('BUILD stamp fix24', () {
    expect(AppConst.buildTag, '20261227-17.fix24');
  });

  test('1 paste JSON caffeineMg/copperMg unit-suffix keys parse', () {
    final parsed = parseNutritionLabelPaste(
      '{"name":"coffee","per100":{"energyKcal":10,"caffeineMg":120,"copperMg":0.5}}',
    );
    expect(parsed.extraNutrients100['caffeine'], 120);
    expect(parsed.extraNutrients100['copper'], 0.5);
  });

  test('1 CSV Chinese headers 咖啡因/铜 parse into extra', () {
    final preview = parseCompetitorCsv(
      'Date,Meal,Calories,咖啡因 (mg),铜 (mg)\n'
      '2026-12-28,Breakfast,100,150,0.8\n',
    );
    expect(preview.entries, hasLength(1));
    final extra = preview.entries.single.nutriments.extraNutrients100;
    expect(extra?['caffeine'], 150);
    expect(extra?['copper'], 0.8);
    expect(preview.droppedColumns, isEmpty);
  });

  test('1 CSV LOD cell stores upper bound + open marker', () {
    final preview = parseCompetitorCsv(
      'Date,Meal,Calories,Copper (mg)\n'
      '2026-12-28,Breakfast,100,<0.5\n',
    );
    final extra = preview.entries.single.nutriments.extraNutrients100;
    expect(extra?['copper'], 0.5);
    expect(extra?['lod:copper'], 0.5);
    expect(extra?['lodOpen:copper'], 1);
  });

  test('2/9 LOD range shows in unknown state, open endpoint', () {
    final r = NutrientResult(
      nutrientId: 'cadmium',
      total: 0,
      lowerBudget: null,
      upperBudget: 17.5,
      lowerStrength: null,
      upperStrength: BudgetStrength.official,
      scope: SourceScope.allSources,
      pureUpperLimit: true,
      upperLimitKind: UpperLimitKind.bounded,
      referencePointBudget: null,
      status: BudgetStatus.incompleteData,
      missingRecords: 1,
      note: null,
      windowRecordCount: 1,
      inScopeRecordCount: 1,
      knownRecordCount: 0,
    );
    final h = budgetHeadlineZh(
      r,
      weekly: false,
      percentLabelBase: '占上限',
      lodIntervalWidth: 5,
      lodUpperOpen: true,
    );
    expect(h.amountText, contains('检出限区间'));
    expect(h.amountText, contains('<0'));
  });

  test('9 LOD endpoint storage open vs closed, stale cleared', () {
    expect(detectionLimitParse('<5')?.open, isTrue);
    expect(detectionLimitParse('≤5')?.open, isFalse);
    final open = nutrimentsFromNutrientValues(
      {'sodium': 5},
      lodIds: {'sodium'},
      lodOpenIds: {'sodium'},
    );
    expect(open.extraNutrients100?['lod:sodium'], 5);
    expect(open.extraNutrients100?['lodOpen:sodium'], 1);
    final closed = nutrimentsFromNutrientValues(
      {'sodium': 5},
      base: open,
      lodIds: {'sodium'},
      lodOpenIds: const {},
    );
    expect(closed.extraNutrients100?['lodOpen:sodium'], isNull);
    final plain = nutrimentsFromNutrientValues(
      {'sodium': 5},
      base: open,
      lodIds: const {},
      lodOpenIds: const {},
    );
    expect(plain.extraNutrients100?['lod:sodium'], isNull);
    // Old record: width only, no open marker -> closed reading.
    expect(lodUpperOpen({'lod:sodium': 5}, 'sodium'), isFalse);
    expect(
      lodJudgement(
        lower: 0,
        upper: 2000,
        upperOpen: true,
        threshold: 2000,
        strict: true,
      ),
      LodJudgement.excluded,
    );
  });

  test('3 free sugar: total known free unknown saves (no crash)', () {
    final plain = _intake(_meal('测试食品', sugars: 30));
    final record = budgetRecordFromIntake(plain);
    expect(record.unknownNutrientIds, contains('addedSugars'));
    // Explicit-category zero total used to crash on added!.
    final juice0 = _intake(_meal('橙汁', sugars: 0));
    final juiceRecord = budgetRecordFromIntake(juice0);
    expect(juiceRecord.amounts['addedSugars'], 0);
    final juice30 = _intake(_meal('橙汁', sugars: 30));
    expect(budgetRecordFromIntake(juice30).amounts['addedSugars'], 30);
  });

  test('4 5-MTHF adapter: k tier by day S, T2=F+G+S, N excluded', () {
    // Two supplement records S=250+250=500/day -> k=2.0 whole group.
    final a = _intake(
      _meal('【补剂】A', extra: {'folate5MthfSupplement': 250}),
      type: IntakeTypeEntity.supplement,
    );
    final b = _intake(
      _meal('【补剂】B', extra: {'folate5MthfSupplement': 250}),
      type: IntakeTypeEntity.supplement,
    );
    final records = budgetRecordsFromIntakes([a, b]);
    expect(records.first.amounts['folateDFE'], 500); // 2.0 x 250
    expect(records.first.amounts['folicAcidSynthetic'], 250);
    // S=300/day -> k=1.7.
    final c = _intake(
      _meal('【补剂】C', extra: {'folate5MthfSupplement': 300}),
      type: IntakeTypeEntity.supplement,
    );
    expect(
      budgetRecordsFromIntakes([c]).single.amounts['folateDFE'],
      closeTo(510, 0.001),
    );
    // Natural + F + G: T4=N+1.7F+1.7G, T2=F+G (N excluded).
    final food = _intake(
      _meal(
        '强化食品',
        extra: {
          'folateDFE': 100,
          'folicAcidSynthetic': 100,
          'folate5MthfFortified': 100,
        },
      ),
    );
    final foodRecord = budgetRecordsFromIntakes([food]).single;
    expect(foodRecord.amounts['folateDFE'], closeTo(440, 0.001));
    expect(foodRecord.amounts['folicAcidSynthetic'], 200);
    expect(foodRecord.source, IntakeSource.fortifiedFood);
  });

  test('5 beta-carotene 6:1 into T4 total, never T2 preformed', () {
    final intake = _intake(_meal('胡萝卜', extra: {'betaCarotene': 6000}));
    final record = budgetRecordFromIntake(intake);
    expect(record.amounts['vitaminATotalRE'], 1000);
    expect(record.amounts.containsKey('vitaminAPreformed'), isFalse);
    final defs = budgetDefinitionsFor(weekly: true);
    final totalRow = defs
        .expand((l) => l.nutrients)
        .firstWhere((n) => n.nutrientId == 'vitaminATotalRE');
    expect(totalRow.lower?.amount, 5250);
    expect(totalRow.upper, isNull);
    final preformedRow = defs
        .expand((l) => l.nutrients)
        .firstWhere(
          (n) =>
              n.nutrientId == 'vitaminAPreformed' &&
              n.scope == SourceScope.allSources,
        );
    expect(preformedRow.upper?.amount, 21000);
    expect(preformedRow.lower, isNull);
  });

  test('6 DHA专项： per-source EPA/DHA<0.3, pending, 1000 non-UL', () {
    IntakeRecord rec(Map<String, double> extra) => budgetRecordFromIntake(
      _intake(_meal('【补剂】鱼油', extra: extra), type: IntakeTypeEntity.supplement),
    );
    expect(rec({'dha': 500, 'epa': 100}).amounts['supplementalDha'], 500);
    // Ratio exactly 0.3 does not count (strict <).
    expect(rec({'dha': 500, 'epa': 150}).amounts['supplementalDha'], 0);
    final pending = rec({'dha': 500});
    expect(pending.amounts.containsKey('supplementalDha'), isFalse);
    expect(pending.unknownNutrientIds, contains('supplementalDha'));
    // Food DHA never enters the supplemental专项.
    final food = budgetRecordFromIntake(
      _intake(_meal('三文鱼', extra: {'dha': 500, 'epa': 0})),
    );
    expect(food.amounts.containsKey('supplementalDha'), isFalse);
    final defs = budgetDefinitionsFor(weekly: false);
    final row = defs
        .expand((l) => l.nutrients)
        .firstWhere((n) => n.nutrientId == 'supplementalDha');
    expect(row.deferred, isFalse);
    expect(row.upper?.amount, 1000);
    expect(row.upper?.strength, BudgetStrength.safeLevel);
  });

  test('7 vitamin E free alpha UL, form-insufficient 待核', () {
    final suppTotalOnly = budgetRecordFromIntake(
      _intake(
        _meal('【补剂】维E', extra: {'vitaminE': 400}),
        type: IntakeTypeEntity.supplement,
      ),
    );
    expect(suppTotalOnly.amounts.containsKey('vitaminE'), isFalse);
    expect(suppTotalOnly.unknownNutrientIds, contains('vitaminE'));
    final suppFree = budgetRecordFromIntake(
      _intake(
        _meal('【补剂】维E', extra: {'vitaminE': 400, 'vitaminEFreeAlpha': 268}),
        type: IntakeTypeEntity.supplement,
      ),
    );
    expect(suppFree.amounts['vitaminE'], 268);
    final food = budgetRecordFromIntake(
      _intake(_meal('坚果', extra: {'vitaminE': 20})),
    );
    expect(food.amounts['vitaminE'], 20);
  });

  test('8 caffeine event id groups latest event, legacy by type', () {
    MealEntity coffee(double mg, double? event) => _meal(
      '咖啡',
      extra: {'caffeine': mg, if (event != null) caffeineEventExtraKey: event},
    );
    bool warns(List<IntakeEntity> today) => ulWarningsForCandidates(
      todayIntakes: today,
      candidates: [
        (meal: coffee(120, null), grams: 100.0, isSupplement: false),
      ],
      day: DateTime(2026, 12, 28),
    ).any((w) => w.state == UlWarningState.caffeineSingleDose);
    // Earlier separate event 120 + latest event 50 + candidate
    // 120 = 170 same-event, no warn (old type grouping: 290).
    expect(
      warns([
        _intake(coffee(120, 1000), type: IntakeTypeEntity.snack),
        _intake(coffee(50, 2000), type: IntakeTypeEntity.snack),
      ]),
      isFalse,
    );
    // Latest event itself 120 + candidate 120 = 240 warns.
    expect(
      warns([_intake(coffee(120, 2000), type: IntakeTypeEntity.snack)]),
      isTrue,
    );
    // Legacy record without event id still groups by type.
    expect(
      warns([_intake(coffee(120, null), type: IntakeTypeEntity.snack)]),
      isTrue,
    );
    expect(
      caffeineEventIdOfIntake(
        _intake(coffee(10, 1234), type: IntakeTypeEntity.snack),
      ),
      1234,
    );
  });
}
