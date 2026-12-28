import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/calc/quantity_unit_converter.dart';

// R047 (fix20): edit-field initial values must preserve the stored
// amount. formatQuantityForUnit rounds g/ml >= 10 to whole numbers
// for display; seeding an edit field with it made 62.5 g prefill as
// '63', so confirming without changes rewrote the record, and at a
// strict bound 499.9 g prefilling as '500' flipped the verdict.
// Edit fields now use formatQuantityForEdit; display rounding stays
// display-only and is never parsed back into storage.
void main() {
  group('R047 edit initial value preserves precision', () {
    test('g/ml decimals survive formatting and parse back identical', () {
      for (final unit in ['g', 'ml']) {
        expect(formatQuantityForEdit(62.5, unit), '62.5');
        expect(formatQuantityForEdit(499.9, unit), '499.9');
        expect(formatQuantityForEdit(500, unit), '500');
        expect(formatQuantityForEdit(500.1, unit), '500.1');
        for (final v in [62.5, 499.9, 500.0, 500.1]) {
          expect(double.parse(formatQuantityForEdit(v, unit)), v);
        }
      }
    });

    test('no-change confirm keeps 62.5 g (was prefilled 63)', () {
      final prefilled = formatQuantityForEdit(62.5, 'g');
      expect(double.parse(prefilled), 62.5);
      // The display formatter still rounds — and must not be the
      // edit seed.
      expect(formatQuantityForUnit(62.5, 'g'), '63');
    });

    test('litres keep the 0.1 ml side of a strict bound', () {
      expect(formatQuantityForEdit(0.4999, 'l'), '0.4999');
      expect(formatQuantityForEdit(0.25, 'l'), '0.25');
    });

    test('oz conversion reading unchanged (200 g -> 7.05 oz)', () {
      final oz = convertQuantityBetweenUnits(200, 'g', 'oz')!;
      expect(formatQuantityForEdit(oz, 'oz'), '7.05');
    });
  });

  group('R047 strict bound: sodium 400 mg/100 g, limit < 2000 mg', () {
    // Sodium mg for an amount parsed back from the edit field —
    // exactly what a no-change confirm would store and judge.
    double sodiumMg(double grams) =>
        double.parse(formatQuantityForEdit(grams, 'g')) * 400 / 100;

    test('499.9 g -> 1999.6 mg, under the strict bound', () {
      expect(sodiumMg(499.9), closeTo(1999.6, 1e-9));
      expect(sodiumMg(499.9) < 2000, isTrue);
    });

    test('500 g -> 2000 mg, not under the strict bound', () {
      expect(sodiumMg(500), 2000);
      expect(sodiumMg(500) < 2000, isFalse);
    });

    test('500.1 g -> 2000.4 mg, over the strict bound', () {
      expect(sodiumMg(500.1), closeTo(2000.4, 1e-9));
      expect(sodiumMg(500.1) < 2000, isFalse);
    });
  });
}
