// fix26.81 residual branch of Orion row1: Spanish labels commonly
// declare the basis as "POR 1 UNIDAD" (with the numeral), which
// fix26.80's "por/cada unidad" phrase did not recognise, so values
// dropped to per-100g. Same class: por/per + count + dose noun in
// es/en/zh. Bare "1 unidad de huevo" still invents no basis.
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/add_meal/util/per_dose.dart';

void main() {
  test('BUILD stamp fix26.81', () {
    expect(AppConst.buildTag, '20261227-17.fix26.81');
  });

  test('POR 1 UNIDAD text declares per-unit basis, values unscaled', () {
    final p = parseNutritionLabelPaste(
      'Nombre: ZZ\nPOR 1 UNIDAD\nEnergía 10 kcal\nVitamina B6 5 mg',
    );
    expect(p.perDose, isTrue);
    expect(p.doseLabel, '每单位');
    expect(doseUnitFromLabel(p.doseLabel), '粒');
    expect(p.energyKcal100, 10);
  });

  test('counted dose phrases in es/en/zh declare per-dose basis', () {
    final cases = <String, String>{
      'Nombre: ZZ\nPor 1 comprimido\nEnergía 10 kcal': '每片',
      'Nombre: ZZ\nPor 1 cápsula\nEnergía 10 kcal': '每胶囊',
      'Nombre: ZZ\nPor una unidad\nEnergía 10 kcal': '每单位',
      'Nombre: ZZ\nValores por cada 1 unidad\nEnergía 10 kcal': '每单位',
      'Name: ZZ\nPer 1 unit\nEnergy 10 kcal': '每单位',
      'Name: ZZ\nPer 1 tablet\nEnergy 10 kcal': '每片',
      'Name: ZZ\nEach 1 capsule\nEnergy 10 kcal': '每胶囊',
      '名称：ZZ\n每1单位\n能量 10kcal': '每单位',
      '名稱：ZZ\n每 1 單位\n能量 10kcal': '每单位',
      '名称：ZZ\n每1片\n能量 10kcal': '每片',
      '名称：ZZ\n每1胶囊\n能量 10kcal': '每胶囊',
    };
    for (final entry in cases.entries) {
      final p = parseNutritionLabelPaste(entry.key);
      expect(p.perDose, isTrue, reason: entry.key);
      expect(p.doseLabel, entry.value, reason: entry.key);
    }
  });

  test('values per 2 units fold back to per-unit', () {
    final p = parseNutritionLabelPaste(
      'Nombre: ZZ\nPor 2 unidades\nEnergía 20 kcal',
    );
    expect(p.perDose, isTrue);
    expect(p.doseLabel, '每单位');
    expect(p.energyKcal100, 10);
  });

  test('bare counted mention invents no dose basis', () {
    for (final text in [
      'Nombre: ZZ\nIngredientes: 1 unidad de huevo\nEnergía 100 kcal',
      'Nombre: ZZ\nContiene 1 comprimido por envase\nEnergía 100 kcal',
    ]) {
      expect(parseNutritionLabelPaste(text).perDose, isFalse, reason: text);
    }
  });

  test('per-100 declaration still wins over POR 1 UNIDAD', () {
    final p = parseNutritionLabelPaste(
      'Nombre: ZZ\nPor 100 g\nEnergía 100 kcal\nPOR 1 UNIDAD = 30 g',
    );
    expect(p.perDose, isFalse);
  });

  test('JSON counted doseLabel / unit declares per-dose', () {
    for (final json in [
      '{"name":"ZZ","doseLabel":"POR 1 UNIDAD","energyKcal":10}',
      '{"name":"ZZ","unit":"1 unidad","energyKcal":10}',
      '{"name":"ZZ","unit":"por 1 unidad","energyKcal":10}',
    ]) {
      final p = parseNutritionLabelPaste(json);
      expect(p.perDose, isTrue, reason: json);
      expect(p.doseLabel, '每单位', reason: json);
    }
    final tablet = parseNutritionLabelPaste(
      '{"name":"ZZ","doseLabel":"por 1 comprimido","energyKcal":10}',
    );
    expect(tablet.perDose, isTrue);
    expect(tablet.doseLabel, '每片');
  });

  test('plain gram JSON stays per-100', () {
    final grams = parseNutritionLabelPaste(
      '{"name":"ZZ","unit":"g","energyKcal":100}',
    );
    expect(grams.perDose, isFalse);
  });
}
