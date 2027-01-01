import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/calc/quantity_unit_converter.dart';

// R047 (fix20): confirming an edit field without changes must not
// rewrite the record. formatQuantityForUnit rounds g/ml >= 10 to
// whole numbers for display; seeding an edit field with it made
// 62.5 g prefill as '63', and at a strict bound 499.9 g prefilling
// as '500' flipped the verdict.
//
// fix26.63: the edit formatting itself now reads g/ml to two
// decimals (full precision leaked float tails like
// 62.5000000001 into the field), and the no-change guarantee sits
// in the unedited-confirm guard every edit entry carries
// (edit dialog, quantity dialog, meal-detail sheet):
// quantityFromEditedDisplay returns the original amount whenever
// the text still reads as the formatting of it. Storage is never
// rounded; display rounding stays display-only.
void main() {
  group('R047 edit initial value reads clean, guard preserves amount', () {
    test('g/ml two decimals trimmed', () {
      for (final unit in ['g', 'ml']) {
        expect(formatQuantityForEdit(62.5, unit), '62.5');
        expect(formatQuantityForEdit(499.9, unit), '499.9');
        expect(formatQuantityForEdit(500, unit), '500');
        expect(formatQuantityForEdit(500.1, unit), '500.1');
        expect(formatQuantityForEdit(62.5000000001, unit), '62.5');
        expect(formatQuantityForEdit(499.999, unit), '500');
      }
    });

    test('no-change confirm keeps the stored amount exactly', () {
      for (final v in [62.5, 499.9, 500.0, 500.1, 499.999, 62.5000000001]) {
        final prefilled = formatQuantityForEdit(v, 'g');
        expect(
          quantityFromEditedDisplay(prefilled, 'g', originalGrams: v),
          v,
        );
      }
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
    // Sodium mg for the amount a no-change confirm stores: the
    // guard returns the original grams, never the rounded text.
    double sodiumMg(double grams) =>
        quantityFromEditedDisplay(
          formatQuantityForEdit(grams, 'g'),
          'g',
          originalGrams: grams,
        )! *
        400 /
        100;

    test('499.9 g -> 1999.6 mg, under the strict bound', () {
      expect(sodiumMg(499.9), closeTo(1999.6, 1e-9));
      expect(sodiumMg(499.9) < 2000, isTrue);
    });

    test('499.999 g reads 500 but stores 499.999, still under', () {
      expect(formatQuantityForEdit(499.999, 'g'), '500');
      expect(sodiumMg(499.999), closeTo(1999.996, 1e-9));
      expect(sodiumMg(499.999) < 2000, isTrue);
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
