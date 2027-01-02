import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/l10n/app_locales.dart';
import 'package:opennutritracker/core/l10n/shipped_locales.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/core/utils/calc/food_library.dart';
import 'package:opennutritracker/features/add_meal/data/dto/off/off_product_nutriments_dto.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/add_meal/util/nutrient_search.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_glass_bar.dart';

NutrientResult _nutrient(List<LevelResult> levels, String id) =>
    levels.expand((l) => l.nutrients).firstWhere((n) => n.nutrientId == id);

MealEntity _meal({
  double? sodium100,
  double? vitaminD100,
  Map<String, double>? extra,
  List<String>? estimatedIds,
}) => MealEntity(
  code: null,
  name: 'test',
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
    vitaminD100: vitaminD100,
    extraNutrients100: extra,
    estimatedNutrientIds: estimatedIds,
  ),
);

IntakeEntity _intake(MealEntity meal, double grams, IntakeTypeEntity type) =>
    IntakeEntity(
      id: 'x$grams${type.name}',
      unit: 'g',
      amount: grams,
      type: type,
      meal: meal,
      dateTime: DateTime(2026, 12, 27, 12),
    );

void main() {
  group('weekly supplements enter upper-limit judgement (P0)', () {
    test('supplement vitamin D counts toward weekly total cap', () {
      // 7 days x 150 µg supplement D = 1050 > 700/week cap.
      final records = [
        for (var i = 0; i < 7; i++)
          IntakeRecord(
            date: DateTime(2026, 12, 21 + i),
            amounts: const {'vitaminD': 150},
            source: IntakeSource.supplement,
          ),
      ];
      final levels = BudgetEngine.evaluateWeek(
        defaultWeeklyLevelDefinitions,
        records,
        DateTime(2026, 12, 27),
        bodyWeightKg: 70,
      );
      final d = _nutrient(levels, 'vitaminD');
      expect(d.total, 1050);
      expect(d.status, BudgetStatus.over);
    });

    test('supplement selenium and iron count toward weekly caps', () {
      final records = [
        IntakeRecord(
          date: DateTime(2026, 12, 27),
          amounts: const {'selenium': 2000, 'iron': 300},
          source: IntakeSource.supplement,
        ),
      ];
      final levels = BudgetEngine.evaluateWeek(
        defaultWeeklyLevelDefinitions,
        records,
        DateTime(2026, 12, 27),
        bodyWeightKg: 70,
      );
      expect(_nutrient(levels, 'selenium').status, BudgetStatus.over);
      expect(_nutrient(levels, 'iron').status, BudgetStatus.over);
    });

    test('preformed vitamin A scope unchanged: beta-carotene excluded', () {
      final records = [
        IntakeRecord(
          date: DateTime(2026, 12, 27),
          amounts: const {'vitaminAPreformed': 100, 'carotenoids': 99999},
          source: IntakeSource.supplement,
        ),
      ];
      final levels = BudgetEngine.evaluateWeek(
        defaultWeeklyLevelDefinitions,
        records,
        DateTime(2026, 12, 27),
        bodyWeightKg: 70,
      );
      expect(_nutrient(levels, 'vitaminAPreformed').total, 100);
    });

    test('magnesium cap still supplement+fortified only (daily)', () {
      final levels = BudgetEngine.evaluateDay(
        defaultDailyLevelDefinitions,
        [
          IntakeRecord(
            date: DateTime(2026, 12, 27),
            amounts: const {'magnesium': 900},
          ),
        ],
        DateTime(2026, 12, 27),
        bodyWeightKg: 70,
      );
      // Food magnesium does not enter the supplement-only cap row.
      final rows = levels
          .expand((l) => l.nutrients)
          .where((n) => n.nutrientId == 'magnesium')
          .toList();
      expect(rows.any((n) => n.status == BudgetStatus.over), isFalse);
    });
  });

  group('DFE auto calculation (P0)', () {
    test('food folate 100 + synthetic 400 -> DFE 780', () {
      final records = budgetRecordsFromIntakes([
        _intake(
          _meal(extra: {'folateDFE': 100, 'folicAcidSynthetic': 400}),
          100,
          IntakeTypeEntity.breakfast,
        ),
      ]);
      expect(records.single.amounts['folateDFE'], closeTo(780, 0.001));
      expect(records.single.amounts['folicAcidSynthetic'], 400);
    });

    test('synthetic only 400 -> DFE 680', () {
      final records = budgetRecordsFromIntakes([
        _intake(
          _meal(extra: {'folicAcidSynthetic': 400}),
          100,
          IntakeTypeEntity.supplement,
        ),
      ]);
      expect(records.single.amounts['folateDFE'], closeTo(680, 0.001));
    });
  });

  group('alcohol wiring (P0)', () {
    test('OFF alcohol %vol converts to g/100ml via 0.789', () {
      final dto = OFFProductNutrimentsDTO.fromJson({
        'energy-kcal_100g': 43,
        'alcohol_100g': 5.0,
      });
      final entity = MealNutrimentsEntity.fromOffNutriments(dto);
      expect(entity.extraNutrients100?['alcohol'], closeTo(5.0 * 0.789, 0.001));
    });

    test('atwater includes alcohol 7 and fibre 2, net carbs', () {
      // net carbs 8*4=32, fibre 2*2=4, protein 5*4=20, fat 1*9=9,
      // alcohol 10*7=70 -> 135 vs stated 135.
      const n = MealNutrimentsEntity(
        energyKcal100: 135,
        carbohydrates100: 10,
        fat100: 1,
        proteins100: 5,
        sugars100: 1,
        saturatedFat100: 0.5,
        fiber100: 2,
        extraNutrients100: {'alcohol': 10},
      );
      expect(atwaterEnergyRelativeError(n), closeTo(0, 0.001));
    });
  });

  group('UL add-time warning', () {
    final day = DateTime(2026, 12, 27);

    test('already over today + candidate contains -> 已过量', () {
      final warnings = ulWarningsForCandidate(
        todayIntakes: [
          _intake(_meal(sodium100: 2500), 100, IntakeTypeEntity.lunch),
        ],
        candidate: _meal(sodium100: 500),
        candidateGrams: 100,
        candidateIsSupplement: false,
        day: day,
      );
      final w = warnings.firstWhere((w) => w.nutrientId == 'sodium');
      expect(w.alreadyOver, isTrue);
      expect(w.text(const Locale('zh'), isSupplement: false), contains('已过量'));
      // 17批修复: no '该食物含请注意' fragment; the warning
      // states the projected whole-day total vs the day reference.
      expect(w.text(const Locale('zh'), isSupplement: false), contains('全天'));
      expect(
        w.text(const Locale('zh'), isSupplement: false),
        contains('高于当日参考'),
      );
      expect(
        w.text(const Locale('zh'), isSupplement: false),
        isNot(contains('请注意')),
      );
    });

    test('near 90% warns; far below does not', () {
      final near = ulWarningsForCandidate(
        todayIntakes: [
          _intake(_meal(sodium100: 1850), 100, IntakeTypeEntity.lunch),
        ],
        candidate: _meal(sodium100: 10),
        candidateGrams: 100,
        candidateIsSupplement: false,
        day: day,
      );
      expect(near.any((w) => w.nutrientId == 'sodium'), isTrue);
      final far = ulWarningsForCandidate(
        todayIntakes: [
          _intake(_meal(sodium100: 500), 100, IntakeTypeEntity.lunch),
        ],
        candidate: _meal(sodium100: 10),
        candidateGrams: 100,
        candidateIsSupplement: false,
        day: day,
      );
      expect(far.any((w) => w.nutrientId == 'sodium'), isFalse);
    });

    test('this portion crossing the cap warns', () {
      final warnings = ulWarningsForCandidate(
        todayIntakes: [
          _intake(_meal(sodium100: 1500), 100, IntakeTypeEntity.lunch),
        ],
        candidate: _meal(sodium100: 800),
        candidateGrams: 100,
        candidateIsSupplement: false,
        day: day,
      );
      final w = warnings.firstWhere((w) => w.nutrientId == 'sodium');
      expect(w.alreadyOver, isFalse);
    });

    // BUILD-14: an estimated candidate amount CAN trigger the
    // crosses state now (warning layer counts declared
    // estimates); the 守线 judgement stays measured-only.
    test('estimated candidate labelled 估算含 and can cross alone', () {
      final candidate = _meal(sodium100: 800, estimatedIds: const ['sodium']);
      final crossingOnly = ulWarningsForCandidate(
        todayIntakes: [
          _intake(_meal(sodium100: 1500), 100, IntakeTypeEntity.lunch),
        ],
        candidate: candidate,
        candidateGrams: 100,
        candidateIsSupplement: false,
        day: day,
      );
      expect(crossingOnly.any((w) => w.nutrientId == 'sodium'), isTrue);
      final nearToday = ulWarningsForCandidate(
        todayIntakes: [
          _intake(_meal(sodium100: 1900), 100, IntakeTypeEntity.lunch),
        ],
        candidate: candidate,
        candidateGrams: 100,
        candidateIsSupplement: false,
        day: day,
      );
      final w = nearToday.firstWhere((w) => w.nutrientId == 'sodium');
      expect(w.candidateEstimated, isTrue);
      expect(w.text(const Locale('zh'), isSupplement: false), contains('实测'));
    });

    test('weekly cap as daily average: supplement vitamin D spike', () {
      final warnings = ulWarningsForCandidate(
        todayIntakes: [
          _intake(_meal(vitaminD100: 95), 100, IntakeTypeEntity.supplement),
        ],
        candidate: _meal(vitaminD100: 25),
        candidateGrams: 100,
        candidateIsSupplement: true,
        day: day,
      );
      expect(warnings.any((w) => w.nutrientId == 'vitaminD'), isTrue);
    });
  });

  group('nutrient search', () {
    test('aliases hit in zh/en/es', () {
      expect(
        searchNutrientsByName('硒').any((e) => e.nutrientId == 'selenium'),
        isTrue,
      );
      expect(
        searchNutrientsByName('selenio').any((e) => e.nutrientId == 'selenium'),
        isTrue,
      );
      expect(
        searchNutrientsByName(
          'added sugar',
        ).any((e) => e.nutrientId == 'addedSugars'),
        isTrue,
      );
      expect(
        searchNutrientsByName('添加糖').any((e) => e.nutrientId == 'addedSugars'),
        isTrue,
      );
    });

    test('density ranking descending per 100 kcal', () {
      final rows = libraryFoodsByNutrientDensity('calcium');
      expect(rows, isNotEmpty);
      for (var i = 1; i < rows.length; i++) {
        expect(
          rows[i - 1].per100Kcal,
          greaterThanOrEqualTo(rows[i].per100Kcal),
        );
      }
    });

    test('library-missing nutrients return empty (explicit empty state)', () {
      for (final id in ['addedSugars', 'selenium', 'iodine']) {
        expect(libraryFoodsByNutrientDensity(id), isEmpty, reason: id);
        expect(libraryHasNutrient(id), isFalse, reason: id);
      }
    });

    test('saturated fat coverage 379/387, 8 without source stay empty', () {
      expect(foodLibraryPhaseA.length, 387);
      final withSat = foodLibraryPhaseA
          .where((e) => e.nutrientsPer100g.containsKey('saturatedFat'))
          .length;
      expect(withSat, 379); // fix26.82 Ciqual adds one
      final addedSugar = foodLibraryPhaseA
          .where((e) => e.nutrientsPer100g.containsKey('addedSugars'))
          .length;
      expect(addedSugar, 0);
    });
  });

  group('small fixes', () {
    test('intakeAmountLabel never renders 100oz for stored grams', () {
      final label = intakeAmountLabel(amount: 100, storedUnit: 'oz');
      expect(label, isNot(contains('oz')));
      expect(label, contains('100'));
    });

    test('alcohol no-bound display reference fraction', () {
      expect(noBoundReferenceFraction('alcohol', 10), closeTo(0.5, 0.001));
      expect(noBoundReferenceFraction('alcohol', 40), 1.0);
      expect(noBoundReferenceFraction('cholesterol', 150), closeTo(0.5, 0.001));
    });

    test('traditional Chinese shipped + locale parse + 守線 name', () {
      expect(shippedLocales.containsKey('zh_TW'), isTrue);
      expect(parseLocaleCode('zh_TW'), const Locale('zh', 'TW'));
      expect(budgetNutrientName(const Locale('zh', 'TW'), 'sodium'), '鈉');
      expect(budgetNutrientName(const Locale('es'), 'sodium'), isNot('钠'));
    });

    test('fluoride/chloride/chromium rows exist, fluoride capped', () {
      final levels = BudgetEngine.evaluateDay(
        defaultDailyLevelDefinitions,
        const [],
        DateTime(2026, 12, 27),
        bodyWeightKg: 70,
      );
      final fluoride = _nutrient(levels, 'fluoride');
      expect(fluoride.upperBudget, closeTo(3.3, 0.001));
      expect(fluoride.pureUpperLimit, isTrue);
      expect(_nutrient(levels, 'chloride'), isNotNull);
      expect(_nutrient(levels, 'chromium'), isNotNull);
    });
  });
}
