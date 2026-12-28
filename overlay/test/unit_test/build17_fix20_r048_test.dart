// R048 (fix20): candidate/tray upper warnings must word the
// bound by its BudgetStrength. Iron (40 mg/day) and manganese
// (8 mg/day) uppers are EFSA safe levels, not ULs — a 41 mg iron
// or 9 mg manganese candidate must read 高于安全摄入水平需复核,
// never the hard-UL conclusion 将超上限/已过量. Reference and
// soft-limit bounds get 参考值/软参考 wording; a true official UL
// (sodium) keeps 将超上限. Judgement numbers are unchanged.
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';

MealEntity _meal({
  double? iron100,
  double? sodium100,
  double? vitaminC100,
  double saturatedFat100 = 0.5,
  Map<String, double>? extra,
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
    saturatedFat100: saturatedFat100,
    fiber100: 1,
    iron100: iron100,
    sodium100: sodium100,
    vitaminC100: vitaminC100,
    extraNutrients100: extra,
  ),
);

IntakeEntity _intake(MealEntity meal, DateTime at, {String id = 'x'}) =>
    IntakeEntity(
      id: id,
      unit: 'g',
      amount: 100,
      type: IntakeTypeEntity.lunch,
      meal: meal,
      dateTime: at,
    );

void main() {
  final day = DateTime(2026, 12, 28, 12);
  const zh = Locale('zh');
  const zhHant = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant');

  UlWarning warn(
    String nutrientId, {
    required MealEntity candidate,
    List<IntakeEntity> today = const [],
    List<IntakeEntity> queued = const [],
    bool softReferenceEnabled = false,
    bool candidateIsSupplement = false,
  }) => ulWarningsForCandidate(
    todayIntakes: today,
    candidate: candidate,
    candidateGrams: 100,
    candidateIsSupplement: candidateIsSupplement,
    queuedIntakes: queued,
    day: day,
    targetIsToday: true,
    softReferenceEnabled: softReferenceEnabled,
  ).firstWhere((w) => w.nutrientId == nutrientId);

  void expectSafeLevelWording(String text) {
    expect(text, contains('安全'));
    expect(text, isNot(contains('将超上限')));
    expect(text, isNot(contains('已过量')));
    expect(text, isNot(contains('超上限')));
  }

  test('iron/manganese definitions are safeLevel, 40/8 mg/day', () {
    final weekly = budgetDefinitionsFor(weekly: true);
    for (final (id, weeklyUpper) in [('iron', 280.0), ('manganese', 56.0)]) {
      final nb = weekly
          .expand((l) => l.nutrients)
          .firstWhere((n) => n.nutrientId == id && n.upper != null);
      expect(nb.upper!.strength, BudgetStrength.safeLevel, reason: id);
      expect(nb.upper!.amount, weeklyUpper, reason: id);
    }
  });

  test('iron 41 mg candidate: safe-level wording, no hard UL', () {
    final w = warn('iron', candidate: _meal(iron100: 41));
    expect(w.state, UlWarningState.crosses);
    expect(w.upperStrength, BudgetStrength.safeLevel);
    expect(w.upperDaily, closeTo(40, 0.001));
    final text = w.text(zh, isSupplement: false);
    expect(text, contains('将高于安全摄入水平'));
    expect(text, contains('需复核'));
    expect(text, contains('41.0'));
    expectSafeLevelWording(text);
    // Traditional / English / Spanish carry the same distinction.
    final hant = w.text(zhHant, isSupplement: false);
    expect(hant, contains('安全攝入水平'));
    expect(hant, contains('需複核'));
    expect(hant, isNot(contains('將超上限')));
    final en = w.text(const Locale('en'), isSupplement: false);
    expect(en, contains('safe intake level'));
    expect(en, contains('should be reviewed'));
    expect(en, isNot(contains('over the limit')));
    final es = w.text(const Locale('es'), isSupplement: false);
    expect(es, contains('nivel seguro de ingesta'));
    expect(es, contains('conviene revisarlo'));
    expect(es, isNot(contains('supera el límite')));
  });

  test('manganese 9 mg candidate: safe-level wording, no hard UL', () {
    final w = warn('manganese', candidate: _meal(extra: {'manganese': 9}));
    expect(w.state, UlWarningState.crosses);
    expect(w.upperStrength, BudgetStrength.safeLevel);
    expect(w.upperDaily, closeTo(8, 0.001));
    final text = w.text(zh, isSupplement: false);
    expect(text, contains('将高于安全摄入水平'));
    expect(text, contains('需复核'));
    expectSafeLevelWording(text);
  });

  test('iron already over + tray queue: same safe-level wording', () {
    final over = warn(
      'iron',
      today: [_intake(_meal(iron100: 45), day)],
      candidate: _meal(iron100: 1),
    );
    expect(over.state, UlWarningState.over);
    final overText = over.text(zh, isSupplement: false);
    expect(overText, contains('已高于安全摄入水平'));
    expect(overText, contains('需复核'));
    expectSafeLevelWording(overText);

    // Tray: queued 20 mg + candidate 21 mg crosses 40 together.
    final tray = warn(
      'iron',
      queued: [_intake(_meal(iron100: 20), day, id: 'q1')],
      candidate: _meal(iron100: 21),
    );
    expect(tray.state, UlWarningState.crosses);
    expectSafeLevelWording(tray.text(zh, isSupplement: false));
    expect(tray.text(zh, isSupplement: false), contains('需复核'));
  });

  test('reference bound (saturated fat): 参考值 wording, not UL', () {
    final w = warn('saturatedFat', candidate: _meal(saturatedFat100: 30));
    expect(w.upperStrength, BudgetStrength.reference);
    final text = w.text(zh, isSupplement: false);
    expect(text, contains('参考值'));
    expect(text, isNot(contains('将超上限')));
    expect(text, isNot(contains('已过量')));
  });

  test('soft limit (vitamin C, opted in): 软参考 wording, not UL', () {
    final w = warn(
      'vitaminC',
      candidate: _meal(vitaminC100: 2500),
      softReferenceEnabled: true,
      candidateIsSupplement: true,
    );
    expect(w.upperStrength, BudgetStrength.softLimit);
    final text = w.text(zh, isSupplement: true);
    expect(text, contains('软参考'));
    expect(text, isNot(contains('将超上限')));
    expect(text, isNot(contains('已过量')));
  });

  test('true official UL (sodium) still says 将超上限', () {
    final w = warn(
      'sodium',
      today: [_intake(_meal(sodium100: 1800), day)],
      candidate: _meal(sodium100: 400),
    );
    expect(w.state, UlWarningState.crosses);
    expect(w.upperStrength, BudgetStrength.official);
    expect(w.text(zh, isSupplement: false), contains('将超上限'));
  });
}
