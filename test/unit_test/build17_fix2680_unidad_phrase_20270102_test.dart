// fix26.80 residual branch of Orion row1: the complete Spanish
// phrase "por/cada unidad" (and its en/zh equivalents) was not a
// recognised per-dose basis in text paste or JSON, so values
// dropped to per-100g. Bare "unidad" in free text must NOT
// invent a dose basis (ingredient/serving mentions).
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/add_meal/util/per_dose.dart';

void main() {
  test('BUILD stamp fix26.80', () {
    expect(AppConst.buildTag, '20261227-17.fix26.80');
  });

  test('text complete unidad phrases declare per-dose basis', () {
    for (final text in [
      'Nombre: ZZ\nPor unidad\nEnergía 10 kcal\nVitamina B6 5 mg',
      'Nombre: ZZ\nValores por cada unidad\nEnergía 10 kcal',
      'Nombre: ZZ\nContenido por unidad: Energía 10 kcal',
      'Name: ZZ\nPer unit\nEnergy 10 kcal',
      '名称：ZZ\n每单位\n能量 10kcal',
      '名稱：ZZ\n每單位\n能量 10kcal',
    ]) {
      final p = parseNutritionLabelPaste(text);
      expect(p.perDose, isTrue, reason: text);
      expect(p.doseLabel, '每单位', reason: text);
      expect(doseUnitFromLabel(p.doseLabel), '粒', reason: text);
    }
  });

  test('bare unidad in free text invents no dose basis', () {
    final p = parseNutritionLabelPaste(
      'Nombre: ZZ\nIngredientes: 1 unidad de huevo\nEnergía 100 kcal',
    );
    expect(p.perDose, isFalse);
  });

  test('per-100 declaration still wins over unidad phrase', () {
    final p = parseNutritionLabelPaste(
      'Nombre: ZZ\nPor 100 g\nEnergía 100 kcal\n1 unidad = 30 g',
    );
    expect(p.perDose, isFalse);
  });

  test('JSON unidad unit / complete doseLabel declares per-dose', () {
    final unit = parseNutritionLabelPaste(
      '{"name":"ZZ","unit":"unidad","energyKcal":10}',
    );
    expect(unit.perDose, isTrue);
    expect(unit.doseLabel, '每单位');
    for (final label in ['por unidad', 'cada unidad', 'per unit', '每单位']) {
      final p = parseNutritionLabelPaste(
        '{"name":"ZZ","doseLabel":"$label","energyKcal":10}',
      );
      expect(p.perDose, isTrue, reason: label);
      expect(p.doseLabel, '每单位', reason: label);
    }
  });

  test('JSON specific doseLabel normalises to canonical basis', () {
    final tablet = parseNutritionLabelPaste(
      '{"name":"ZZ","doseLabel":"por comprimido","energyKcal":10}',
    );
    expect(tablet.perDose, isTrue);
    expect(tablet.doseLabel, '每片');
    expect(doseUnitFromLabel(tablet.doseLabel), '片');
    final capsule = parseNutritionLabelPaste(
      '{"name":"ZZ","doseLabel":"por cápsula","energyKcal":10}',
    );
    expect(capsule.doseLabel, '每胶囊');
    expect(doseUnitFromLabel(capsule.doseLabel), '胶囊');
    // Legacy raw labels read downstream too.
    expect(doseUnitFromLabel('por comprimido'), '片');
    expect(doseUnitFromLabel('por cápsula'), '胶囊');
    expect(doseUnitFromLabel('por unidad'), '粒');
  });

  test('plain gram JSON stays per-100', () {
    final grams = parseNutritionLabelPaste(
      '{"name":"ZZ","unit":"g","energyKcal":100}',
    );
    expect(grams.perDose, isFalse);
  });
}
