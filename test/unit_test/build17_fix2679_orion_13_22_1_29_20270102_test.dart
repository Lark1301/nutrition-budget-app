// fix26.79 Orion re-review rows 13/22/1/29, serial determinations:
// row13 JSON zh/hant/es folate/niacin keys were dropped (text paste
// already mapped); row22 kJ average surfaces already follow the
// preference (locked here, no code change); row1 Spanish per-dose
// basis + JSON dose unit dropped to per-100g; row29 edit duplicate
// search row is the GY 2026-12-22 asNewEntry design (locked by
// edit_new_entry_quantity_test, unchanged here).
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/budget_levels/budget_summary_cards.dart';
import 'package:opennutritracker/features/insights/borrowed_logic.dart';

void main() {
  test('BUILD stamp fix26.79', () {
    expect(AppConst.buildTag, '20261227-17.fix26.79');
  });

  test('row13 JSON zh keys folate/niacin map, DFE 680 NE 16', () {
    final p = parseNutritionLabelPaste(
      '{"name":"ZZ维生素","energyKcal":100,"叶酸":400,"烟酸":16}',
    );
    expect(p.warnings.where((w) => w.contains('未识别')), isEmpty);
    final n = p.toNutriments();
    expect(n.extraNutrients100?['folicAcidSynthetic'], 400);
    expect(n.niacin100, 16);
    final meal = MealEntity(
      code: null,
      name: 'ZZ维生素',
      brands: null,
      url: null,
      mealQuantity: '100',
      mealUnit: 'g',
      servingQuantity: null,
      servingUnit: null,
      servingSize: null,
      source: MealSourceEntity.custom,
      nutriments: n,
    );
    final r = budgetRecordsFromIntakes([
      IntakeEntity(
        id: 'x',
        unit: 'g',
        amount: 100,
        type: IntakeTypeEntity.supplement,
        dateTime: DateTime(2027, 1, 2, 12),
        meal: meal,
      ),
    ]).single;
    expect(r.amounts['folateDFE'], 680);
    expect(r.amounts['niacinNE'], 16);
  });

  test('row13 JSON hant/es variants map same semantics', () {
    final hant = parseNutritionLabelPaste(
      '{"name":"ZZ","energyKcal":100,"葉酸鹽":680,"菸酸":16,"菸鹼醯胺":10}',
    ).toNutriments();
    expect(hant.extraNutrients100?['folateDFE'], 680);
    expect(hant.niacin100, 16);
    expect(hant.extraNutrients100?['nicotinamide'], 10);
    final es = parseNutritionLabelPaste(
      '{"name":"ZZ","energyKcal":100,"ácido fólico":400,"niacina":16}',
    ).toNutriments();
    expect(es.extraNutrients100?['folicAcidSynthetic'], 400);
    expect(es.niacin100, 16);
  });

  test('row22 weekly average + trend series follow kJ', () {
    const s = WeeklyEnergySummary(
      totalKcal: 233,
      dailyAverageKcal: 233,
      highestDay: null,
      highestDayKcal: 233,
      coveredDays: 1,
    );
    // highestDay null renders no-record text; use a dated summary
    // for the average reading Orion reported (233/day).
    final dated = WeeklyEnergySummary(
      totalKcal: s.totalKcal,
      dailyAverageKcal: s.dailyAverageKcal,
      highestDay: DateTime(2027, 1, 2),
      highestDayKcal: s.highestDayKcal,
      coveredDays: s.coveredDays,
    );
    final kj = weeklyEnergySummaryText(const Locale('zh'), dated, useKj: true);
    expect(kj, contains('975 kJ'));
    expect(kj, isNot(contains('kcal')));
    expect(trendDisplayValue(233, 'energy', useKj: true), closeTo(974.872, 0.01));
    expect(trendDisplayUnit('energy', useKj: true), 'kJ');
  });

  test('row1 Spanish per-dose text basis detected', () {
    for (final (text, label) in [
      ('Nombre: ZZ\nPor comprimido\nEnergía 1 kcal', '每片'),
      ('Nombre: ZZ\npor cápsula\nEnergía 1 kcal', '每胶囊'),
      ('名称：ZZ\n每胶囊\n能量 1kcal', '每胶囊'),
    ]) {
      final p = parseNutritionLabelPaste(text);
      expect(p.perDose, isTrue, reason: text);
      expect(p.doseLabel, label, reason: text);
    }
  });

  test('row1 JSON dose unit / doseLabel alone declares per-dose', () {
    final zh = parseNutritionLabelPaste(
      '{"name":"ZZ","unit":"粒","energyKcal":1}',
    );
    expect(zh.perDose, isTrue);
    expect(zh.doseLabel, '每粒');
    final es = parseNutritionLabelPaste(
      '{"name":"ZZ","unit":"comprimido","energyKcal":1}',
    );
    expect(es.perDose, isTrue);
    expect(es.doseLabel, '每片');
    final labelOnly = parseNutritionLabelPaste(
      '{"name":"ZZ","doseLabel":"每粒","energyKcal":1}',
    );
    expect(labelOnly.perDose, isTrue);
    // Plain gram JSON stays per-100, no invented dose basis.
    final grams = parseNutritionLabelPaste(
      '{"name":"ZZ","unit":"g","energyKcal":100}',
    );
    expect(grams.perDose, isFalse);
  });
}
