import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_groups_form.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';
import 'package:opennutritracker/features/budget_levels/budget_day_sync.dart';

MealEntity _meal({
  double? sodium100,
  double? niacin100,
  Map<String, double>? extra,
  List<String>? estimatedIds,
  String name = 'test',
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
    sodium100: sodium100,
    niacin100: niacin100,
    extraNutrients100: extra,
    estimatedNutrientIds: estimatedIds,
  ),
);

IntakeEntity _intake(MealEntity meal, double grams, IntakeTypeEntity type) =>
    IntakeEntity(
      id: 'x$grams${type.name}${meal.name}',
      unit: 'g',
      amount: grams,
      type: type,
      meal: meal,
      dateTime: DateTime(2026, 12, 25, 12),
    );

void main() {
  group('add follows selected day (P0-1)', () {
    test('selected past day wins, composed at noon', () {
      expect(
        resolveAddTargetMoment(
          diarySelectedDay: DateTime(2026, 12, 25),
          today: DateTime(2026, 12, 27),
        ),
        DateTime(2026, 12, 25, 12),
      );
    });

    test('no selection falls back to logical today at noon', () {
      expect(
        resolveAddTargetMoment(
          diarySelectedDay: null,
          today: DateTime(2026, 12, 27),
        ),
        DateTime(2026, 12, 27, 12),
      );
    });

    test('midnight selected day normalises to noon same date', () {
      expect(noonOfDay(DateTime(2026, 12, 25)), DateTime(2026, 12, 25, 12));
      expect(
        noonOfDay(DateTime(2026, 12, 25, 23, 59)),
        DateTime(2026, 12, 25, 12),
      );
    });
  });

  group('UL warning estimates + three states (P0-2)', () {
    final day = DateTime(2026, 12, 25, 12);

    test('estimated candidate amount can trigger crosses', () {
      final warnings = ulWarningsForCandidate(
        todayIntakes: [
          _intake(_meal(sodium100: 1500), 100, IntakeTypeEntity.lunch),
        ],
        candidate: _meal(sodium100: 800, estimatedIds: const ['sodium']),
        candidateGrams: 100,
        candidateIsSupplement: false,
        day: day,
        targetIsToday: false,
      );
      final w = warnings.firstWhere((w) => w.nutrientId == 'sodium');
      expect(w.state, UlWarningState.crosses);
      expect(w.candidateEstimated, isTrue);
      expect(w.estimateInvolved, isTrue);
      final text = w.text(const Locale('zh'), isSupplement: false);
      expect(text, contains('该日加本份将超摄入上限'));
      expect(text, contains('估算含'));
    });

    test('declared estimate in day total counts toward near', () {
      final warnings = ulWarningsForCandidate(
        todayIntakes: [
          _intake(_meal(sodium100: 1000), 100, IntakeTypeEntity.lunch),
          _intake(
            _meal(sodium100: 900, estimatedIds: const ['sodium']),
            100,
            IntakeTypeEntity.dinner,
          ),
        ],
        candidate: _meal(sodium100: 10),
        candidateGrams: 100,
        candidateIsSupplement: false,
        day: day,
        targetIsToday: true,
      );
      final w = warnings.firstWhere((w) => w.nutrientId == 'sodium');
      expect(w.state, UlWarningState.near);
      expect(w.todayTotal, closeTo(1900, 0.001));
      expect(w.estimateInvolved, isTrue);
      expect(w.candidateEstimated, isFalse);
      final text = w.text(const Locale('zh'), isSupplement: false);
      expect(text, contains('今日已接近摄入上限'));
      expect(text, contains('含估算'));
    });

    test('over state wording in zh/hant/en/es', () {
      final warnings = ulWarningsForCandidate(
        todayIntakes: [
          _intake(_meal(sodium100: 2500), 100, IntakeTypeEntity.lunch),
        ],
        candidate: _meal(sodium100: 10),
        candidateGrams: 100,
        candidateIsSupplement: true,
        day: day,
        targetIsToday: true,
      );
      final w = warnings.firstWhere((w) => w.nutrientId == 'sodium');
      expect(w.state, UlWarningState.over);
      expect(w.alreadyOver, isTrue);
      expect(w.text(const Locale('zh'), isSupplement: true), contains('今日已过量'));
      expect(
        w.text(
          const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
          isSupplement: true,
        ),
        contains('今日已過量'),
      );
      expect(
        w.text(const Locale('en'), isSupplement: true),
        contains("already over today's limit"),
      );
      expect(
        w.text(const Locale('es'), isSupplement: true),
        contains('ya supera hoy el límite'),
      );
    });

    test('crosses wording en/es names that day', () {
      final warnings = ulWarningsForCandidate(
        todayIntakes: [
          _intake(_meal(sodium100: 1500), 100, IntakeTypeEntity.lunch),
        ],
        candidate: _meal(sodium100: 800),
        candidateGrams: 100,
        candidateIsSupplement: false,
        day: day,
        targetIsToday: false,
      );
      final w = warnings.firstWhere((w) => w.nutrientId == 'sodium');
      expect(w.state, UlWarningState.crosses);
      expect(
        w.text(const Locale('en'), isSupplement: false),
        contains("will exceed that day's limit with this portion"),
      );
      expect(
        w.text(const Locale('es'), isSupplement: false),
        contains('superará ese día el límite con esta porción'),
      );
    });

    test('queued tray items count into the day total', () {
      final queued = [
        _intake(_meal(sodium100: 900), 100, IntakeTypeEntity.lunch),
      ];
      final withTray = ulWarningsForCandidate(
        todayIntakes: [
          _intake(_meal(sodium100: 1000), 100, IntakeTypeEntity.lunch),
        ],
        candidate: _meal(sodium100: 10),
        candidateGrams: 100,
        candidateIsSupplement: false,
        queuedIntakes: queued,
        day: day,
      );
      expect(
        withTray.firstWhere((w) => w.nutrientId == 'sodium').state,
        UlWarningState.near,
      );
      final withoutTray = ulWarningsForCandidate(
        todayIntakes: [
          _intake(_meal(sodium100: 1000), 100, IntakeTypeEntity.lunch),
        ],
        candidate: _meal(sodium100: 10),
        candidateGrams: 100,
        candidateIsSupplement: false,
        day: day,
      );
      expect(withoutTray.any((w) => w.nutrientId == 'sodium'), isFalse);
    });

    test('batch candidates cross together', () {
      final warnings = ulWarningsForCandidates(
        todayIntakes: [
          _intake(_meal(sodium100: 1000), 100, IntakeTypeEntity.lunch),
        ],
        candidates: [
          (meal: _meal(sodium100: 600), grams: 100, isSupplement: false),
          (meal: _meal(sodium100: 600), grams: 100, isSupplement: false),
        ],
        day: day,
      );
      expect(
        warnings.firstWhere((w) => w.nutrientId == 'sodium').state,
        UlWarningState.crosses,
      );
    });
  });

  group('niacin NE conservative warning (P0-2e)', () {
    final day = DateTime(2026, 12, 25, 12);

    test('supplement NE-only candidate judged as nicotinic acid 10mg', () {
      final warnings = ulWarningsForCandidate(
        todayIntakes: const [],
        candidate: _meal(niacin100: 16),
        candidateGrams: 100,
        candidateIsSupplement: true,
        day: day,
      );
      final w = warnings.firstWhere((w) => w.nutrientId == 'nicotinicAcid');
      expect(w.state, UlWarningState.crosses);
      expect(w.niacinFormAssumed, isTrue);
      expect(
        w.text(const Locale('zh'), isSupplement: true),
        contains('未分型，按烟酸保守计'),
      );
    });

    test('split nicotinamide does not trigger nicotinic warning', () {
      final warnings = ulWarningsForCandidate(
        todayIntakes: const [],
        candidate: _meal(niacin100: 16, extra: {'nicotinamide': 16}),
        candidateGrams: 100,
        candidateIsSupplement: true,
        day: day,
      );
      expect(warnings.any((w) => w.nutrientId == 'nicotinicAcid'), isFalse);
    });

    test('food NE does not trigger supplement-form warning', () {
      final warnings = ulWarningsForCandidate(
        todayIntakes: const [],
        candidate: _meal(niacin100: 16),
        candidateGrams: 100,
        candidateIsSupplement: false,
        day: day,
      );
      expect(warnings.any((w) => w.nutrientId == 'nicotinicAcid'), isFalse);
    });

    test('today supplement NE counts into nicotinic total', () {
      final warnings = ulWarningsForCandidate(
        todayIntakes: [
          _intake(_meal(niacin100: 8), 100, IntakeTypeEntity.supplement),
        ],
        candidate: _meal(niacin100: 3),
        candidateGrams: 100,
        candidateIsSupplement: true,
        day: day,
      );
      final w = warnings.firstWhere((w) => w.nutrientId == 'nicotinicAcid');
      expect(w.todayTotal, closeTo(8, 0.001));
      expect(w.state, UlWarningState.crosses);
    });
  });

  group('DFE double-count guard (P0-4)', () {
    test('helpers: total 680 + synthetic 400 -> food part 0', () {
      expect(folateFoodPartFromDfeTotal(680, 400), closeTo(0, 0.001));
      expect(folateFoodPartFromDfeTotal(780, 400), closeTo(100, 0.001));
      expect(folateFoodPartFromDfeTotal(100, 400), 0);
      expect(folateDfeTotal(100, 400), closeTo(780, 0.001));
    });

    test('paste JSON DFE total + folic acid deducts, judged once', () {
      final parsed = parseNutritionLabelPaste(
        '{"name":"Multi","per100":{"energyKcal":0,'
        '"extra":{"folateDFE":680,"folicAcidSynthetic":400}}}',
      );
      expect(parsed.extraNutrients100['folicAcidSynthetic'], 400);
      expect(parsed.extraNutrients100['folateDFE'], closeTo(0, 0.001));
      expect(parsed.warnings.join(), contains('避免双计'));
      final record = budgetRecordFromIntake(
        _intake(
          _meal(extra: parsed.extraNutrients100),
          100,
          IntakeTypeEntity.supplement,
        ),
      );
      expect(record.amounts['folateDFE'], closeTo(680, 0.001));
    });

    test('paste text folate + folic acid deducts', () {
      final parsed = parseNutritionLabelPaste(
        'Folate 680 µg\nFolic acid 400 µg',
      );
      expect(parsed.extraNutrients100['folicAcidSynthetic'], 400);
      expect(parsed.extraNutrients100['folateDFE'], closeTo(0, 0.001));
    });

    test('form parent total reads back as food part', () {
      final controllers = createNutrientControllers(null);
      addTearDown(() => disposeNutrientControllers(controllers));
      controllers['folateDFE']!.text = '780';
      controllers['folicAcidSynthetic']!.text = '400';
      final values = readNutrientControllers(controllers);
      expect(values['folateDFE'], closeTo(100, 0.001));
      expect(values['folicAcidSynthetic'], 400);
    });

    test('form displays stored food+synthetic as DFE total', () {
      final controllers = createNutrientControllers(
        const MealNutrimentsEntity(
          energyKcal100: 0,
          carbohydrates100: 0,
          fat100: 0,
          proteins100: 0,
          sugars100: 0,
          saturatedFat100: 0,
          fiber100: 0,
          extraNutrients100: {'folateDFE': 100, 'folicAcidSynthetic': 400},
        ),
      );
      addTearDown(() => disposeNutrientControllers(controllers));
      expect(double.parse(controllers['folateDFE']!.text), 780);
      expect(double.parse(controllers['folicAcidSynthetic']!.text), 400);
      // Round trip: reading the displayed total back stores the
      // original food part, never the total.
      final values = readNutrientControllers(controllers);
      expect(values['folateDFE'], closeTo(100, 0.001));
    });
  });
}
