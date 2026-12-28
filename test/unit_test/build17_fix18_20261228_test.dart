// fix18 = fix17 + C1-C4 (GY 2026-12-28 merge decision):
// C1 edit basis toggle rescale, C2 warning measured+estimate
// split, C3 summary row-set partition (sulfite), C4 numeric
// input guard ("<1" detection-limit spellings).
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/core/utils/numeric_input_guard.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/daily_nutrient_panel.dart';

MealEntity _meal({Map<String, double>? extra, List<String>? estimatedIds}) =>
    MealEntity(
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
        extraNutrients100: extra,
        estimatedNutrientIds: estimatedIds,
      ),
    );

IntakeEntity _intake(MealEntity meal, double grams, DateTime when) =>
    IntakeEntity(
      id: 'x$grams${when.day}',
      unit: 'g',
      amount: grams,
      type: IntakeTypeEntity.lunch,
      meal: meal,
      dateTime: when,
    );

void main() {
  group('C1 basis rescale', () {
    test('per-100 -> total for a 1 g/ml proxy supplement', () {
      // B6 500mg per-100, portion 1g: total reads 5mg, not 500.
      final f = basisRescaleFactor(toTotal: true, mealQty: 1, baseQty: 100);
      expect(f, 0.01);
      expect(formatRescaledValue(500 * f!), '5');
      final back = basisRescaleFactor(
        toTotal: false,
        mealQty: 1,
        baseQty: 100,
      );
      expect(formatRescaledValue(5 * back!), '500');
    });
    test('missing/non-positive quantities refuse the toggle', () {
      expect(basisRescaleFactor(toTotal: true, mealQty: null, baseQty: 100),
          isNull);
      expect(basisRescaleFactor(toTotal: true, mealQty: 0, baseQty: 100),
          isNull);
      expect(basisRescaleFactor(toTotal: false, mealQty: 100, baseQty: 0),
          isNull);
    });
  });

  group('C2 warning measured+estimate split', () {
    test('methylmercury 85 measured + 8 estimated crosses 91', () {
      final day = DateTime(2026, 12, 28);
      final warnings = ulWarningsForCandidate(
        todayIntakes: const [],
        priorWeekIntakes: [
          _intake(
            _meal(extra: {'methylmercury': 85}),
            100,
            DateTime(2026, 12, 26, 12),
          ),
        ],
        candidate: _meal(
          extra: {'methylmercury': 8},
          estimatedIds: ['methylmercury'],
        ),
        candidateGrams: 100,
        candidateIsSupplement: false,
        day: day,
        bodyWeightKg: 70,
      );
      final w = warnings.firstWhere((w) => w.nutrientId == 'methylmercury');
      expect(w.measuredTotal, closeTo(85, 0.001));
      expect(w.estimateTotal, closeTo(8, 0.001));
      final zh = w.text(const Locale('zh'), isSupplement: false);
      expect(zh, contains('实测85.0+估算8.0'));
      expect(zh, contains('含估算可能超上限'));
      final en = w.text(const Locale('en'), isSupplement: false);
      expect(en, contains('measured 85.0 + estimated 8.0'));
    });
  });

  group('C3 summary row-set partition', () {
    test('sulfite is level-only, never pointed at weekly summary', () {
      final dailySummaryIds = [
        for (final nb in summaryBudgetsForPanel(defaultDailyLevelDefinitions))
          nb.nutrientId,
      ];
      final weeklySummaryIds = [
        for (final nb in summaryBudgetsForPanel(defaultWeeklyLevelDefinitions))
          if (!summaryWeeklyExcludedContaminants.contains(nb.nutrientId))
            nb.nutrientId,
      ];
      final levelIds = [
        for (final l in [
          ...defaultDailyLevelDefinitions,
          ...defaultWeeklyLevelDefinitions,
        ])
          for (final nb in l.nutrients) nb.nutrientId,
      ];
      // Weekly level table does carry sulfite (no quota/bar).
      expect(levelIds, contains('sulfite'));
      final fromDaily = summaryRowSetMissing(
        presentIds: dailySummaryIds,
        otherSummaryIds: weeklySummaryIds,
        levelIds: levelIds,
      );
      expect(fromDaily.levelOnly, contains('sulfite'));
      expect(fromDaily.inOtherSummary, isNot(contains('sulfite')));
      final text = panelSummaryMissingText(
        const Locale('zh'),
        weekly: false,
        inOtherSummaryIds: fromDaily.inOtherSummary,
        levelOnlyIds: fromDaily.levelOnly,
      );
      expect(text, contains('守线表'));
      expect(text, contains('亚硫酸盐'));
      // No id is named in both parts.
      expect(
        fromDaily.inOtherSummary.toSet().intersection(
          fromDaily.levelOnly.toSet(),
        ),
        isEmpty,
      );
    });
  });

  group('C4 numeric input guard', () {
    test('detection-limit spellings are interval-valid (fix23), blank/0/comma ok', () {
      expect(isInvalidNumericInput('<1'), isFalse);
      expect(isInvalidNumericInput('≤0.5'), isFalse);
      expect(isInvalidNumericInput('约5'), isTrue);
      expect(isInvalidNumericInput('NaN'), isTrue);
      expect(isInvalidNumericInput(''), isFalse);
      expect(isInvalidNumericInput('  '), isFalse);
      expect(isInvalidNumericInput('0'), isFalse);
      expect(isInvalidNumericInput('1,25'), isFalse);
      expect(isInvalidNumericInput('2.5'), isFalse);
      expect(
        firstInvalidNumericField({'镉': '约1', '钠': '500'}),
        '镉',
      );
      expect(firstInvalidNumericField({'镉': '', '钠': '0'}), isNull);
    });
  });

  test('BUILD stamp is fix18 (fix17 + C1-C4)', () {
    expect(AppConst.buildTag, '20261227-17.fix23');
  });
}
