import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';

/// fix26.14 (GY ruling 2026-12-29): estimates DO participate in
/// the add-time red warning judgement — that stays unchanged.
/// The requirement is labelling: whenever an estimate is in the
/// numbers, the warning text must say so （含估算 / measured +
/// estimated split) in every language.
MealEntity _fish(double hg, {bool estimated = false, String name = '鱼'}) =>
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
        extraNutrients100: {'methylmercury': hg},
        estimatedNutrientIds: estimated ? const ['methylmercury'] : null,
      ),
    );

IntakeEntity _intake(MealEntity meal, DateTime at) => IntakeEntity(
  id: 'x${meal.name}${at.day}',
  unit: 'g',
  amount: 100,
  type: IntakeTypeEntity.lunch,
  meal: meal,
  dateTime: at,
);

void main() {
  final day = DateTime(2026, 12, 29, 12);
  const hant = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant');

  UlWarning warn(List<IntakeEntity> today, MealEntity candidate) =>
      ulWarningsForCandidate(
        todayIntakes: today,
        candidate: candidate,
        candidateGrams: 100,
        candidateIsSupplement: false,
        day: day,
        targetIsToday: true,
        bodyWeightKg: 70,
      ).firstWhere((w) => w.nutrientId == 'methylmercury');

  test('BUILD fix26.14', () {
    expect(AppConst.buildTag, '20261227-17.fix26.14');
  });

  test('measured 85 + estimated candidate 8 crosses, labelled', () {
    final w = warn([
      _intake(_fish(85, name: 'measured'), day),
    ], _fish(8, estimated: true, name: 'estimated'));
    // Judgement unchanged: estimate participates, red crosses.
    expect(w.state, UlWarningState.crosses);
    expect(w.estimateInvolved, isTrue);
    expect(w.candidateEstimated, isTrue);
    final zh = w.text(const Locale('zh'), isSupplement: false);
    expect(zh, contains('实测85.0+估算8.0'));
    expect(zh, contains('含估算'));
    expect(w.text(hant, isSupplement: false), contains('估算'));
    expect(
      w.text(const Locale('en'), isSupplement: false),
      contains('measured 85.0 + estimated 8.0'),
    );
    expect(
      w.text(const Locale('es'), isSupplement: false),
      contains('medido 85.0 + estimado 8.0'),
    );
  });

  test('estimated logged 85 + measured candidate 8 crosses, labelled', () {
    final w = warn([
      _intake(_fish(85, estimated: true, name: 'estimated'), day),
    ], _fish(8, name: 'measured'));
    expect(w.state, UlWarningState.crosses);
    expect(w.estimateInvolved, isTrue);
    final zh = w.text(const Locale('zh'), isSupplement: false);
    expect(zh, contains('实测8.0+估算85.0'));
    expect(zh, contains('含估算'));
  });

  test('estimate-inclusive already-over day labelled', () {
    final w = warn([
      _intake(_fish(85, name: 'measured'), day),
      _intake(_fish(8, estimated: true, name: 'estimated'), day),
    ], _fish(1, name: 'candidate'));
    expect(w.state, UlWarningState.over);
    final zh = w.text(const Locale('zh'), isSupplement: false);
    expect(zh, contains('估算'));
    expect(
      w.text(const Locale('en'), isSupplement: false),
      contains('estimated'),
    );
  });

  test('pure measured crossing carries no estimate label', () {
    final w = warn([
      _intake(_fish(85, name: 'measured'), day),
    ], _fish(8, name: 'candidate'));
    expect(w.state, UlWarningState.crosses);
    expect(w.estimateInvolved, isFalse);
    expect(
      w.text(const Locale('zh'), isSupplement: false),
      isNot(contains('估算')),
    );
  });
}
