import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';

/// A19/M15 (2026-12-27): weekly-cumulative contaminant preview.
/// Methylmercury TWI 1.3µg/kg/week; at 70kg the weekly reference
/// is 91µg. The preview must sum the rolling 7 days against the
/// full 91µg — never upperBudget/7 (13µg) against the target
/// day alone, which both missed prior-day accumulation and
/// false-alarmed a lone portion over the daily average.
MealEntity _fish(double methylmercuryPer100, {String name = '鱼'}) =>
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
        carbohydrates100: 0,
        fat100: 1,
        proteins100: 20,
        sugars100: 0,
        saturatedFat100: 0.5,
        fiber100: 0,
        extraNutrients100: {'methylmercury': methylmercuryPer100},
      ),
    );

IntakeEntity _intake(MealEntity meal, double grams, DateTime at) =>
    IntakeEntity(
      id: 'x${meal.name}$grams${at.day}',
      unit: 'g',
      amount: grams,
      type: IntakeTypeEntity.lunch,
      meal: meal,
      dateTime: at,
    );

void main() {
  final day = DateTime(2026, 12, 27, 12);

  test('85µg prior week + 8µg candidate crosses 91µg/week', () {
    final warnings = ulWarningsForCandidate(
      todayIntakes: const [],
      priorWeekIntakes: [
        _intake(_fish(85, name: 'prior'), 100, DateTime(2026, 12, 24, 12)),
      ],
      candidate: _fish(8, name: 'candidate'),
      candidateGrams: 100,
      candidateIsSupplement: false,
      day: day,
      targetIsToday: true,
      bodyWeightKg: 70,
    );
    final w = warnings.firstWhere((w) => w.nutrientId == 'methylmercury');
    expect(w.state, UlWarningState.crosses);
    expect(w.weeklyCumulative, isTrue);
    expect(w.todayTotal, closeTo(85, 1e-9));
    expect(w.upperDaily, closeTo(91, 1e-9));
    expect(w.candidateAmount, closeTo(8, 1e-9));
    final text = w.text(const Locale('zh'), isSupplement: false);
    expect(text, contains('近7天累计'));
    expect(text, contains('93.0'));
    expect(text, contains('周参考 91.0'));
  });

  test('lone 14µg portion in empty week does not false-alarm', () {
    final warnings = ulWarningsForCandidate(
      todayIntakes: const [],
      candidate: _fish(14),
      candidateGrams: 100,
      candidateIsSupplement: false,
      day: day,
      targetIsToday: true,
      bodyWeightKg: 70,
    );
    expect(warnings.where((w) => w.nutrientId == 'methylmercury'), isEmpty);
  });

  test('85µg on target day itself + 8µg also crosses', () {
    final warnings = ulWarningsForCandidate(
      todayIntakes: [_intake(_fish(85, name: 'today'), 100, day)],
      candidate: _fish(8, name: 'candidate'),
      candidateGrams: 100,
      candidateIsSupplement: false,
      day: day,
      targetIsToday: true,
      bodyWeightKg: 70,
    );
    final w = warnings.firstWhere((w) => w.nutrientId == 'methylmercury');
    expect(w.state, UlWarningState.crosses);
    expect(w.todayTotal, closeTo(85, 1e-9));
  });

  test('already over weekly reference stays over', () {
    final warnings = ulWarningsForCandidate(
      todayIntakes: const [],
      priorWeekIntakes: [
        _intake(_fish(95, name: 'prior'), 100, DateTime(2026, 12, 23, 12)),
      ],
      candidate: _fish(1, name: 'candidate'),
      candidateGrams: 100,
      candidateIsSupplement: false,
      day: day,
      targetIsToday: true,
      bodyWeightKg: 70,
    );
    final w = warnings.firstWhere((w) => w.nutrientId == 'methylmercury');
    expect(w.state, UlWarningState.over);
  });
}
