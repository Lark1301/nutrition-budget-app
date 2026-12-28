// fix22 vitamin E IU (GY 2026-12-28): natural 0.67 / synthetic
// 0.45, unknown defaults food 0.67 / supplement 0.45, estimate
// caliber labelled; fortified follows the entry used.
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_groups_form.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/add_meal/util/vitamin_e_iu.dart';

void main() {
  group('vitamin E IU factors', () {
    test('400 IU natural = 268 mg, synthetic = 180 mg', () {
      expect(
        vitaminEIuToMg(400, VitaminEForm.natural, supplementEntry: false),
        closeTo(268, 1e-9),
      );
      expect(
        vitaminEIuToMg(400, VitaminEForm.synthetic, supplementEntry: true),
        closeTo(180, 1e-9),
      );
    });

    test('unknown defaults: food 0.67, supplement 0.45', () {
      expect(
        vitaminEIuToMg(400, VitaminEForm.unknown, supplementEntry: false),
        closeTo(268, 1e-9),
      );
      expect(
        vitaminEIuToMg(400, VitaminEForm.unknown, supplementEntry: true),
        closeTo(180, 1e-9),
      );
    });

    test('note states estimate caliber', () {
      expect(
        vitaminEIuNoteZh(VitaminEForm.synthetic, supplementEntry: true),
        '估算：按合成0.45',
      );
      expect(
        vitaminEIuNoteZh(VitaminEForm.unknown, supplementEntry: true),
        contains('补剂端默认合成0.45'),
      );
      expect(
        vitaminEIuNoteZh(VitaminEForm.unknown, supplementEntry: false),
        contains('食物端默认天然0.67'),
      );
    });
  });

  group('form entry conversion', () {
    tearDown(() {
      vitaminEEntryForm = VitaminEForm.unknown;
      vitaminESupplementEntry = false;
    });

    test('vitamin E offers IU unit', () {
      expect(selectableUnitsForNutrient('vitaminE', 'mg'), contains('IU'));
    });

    test('supplement entry unknown form converts 400 IU to 180 mg', () {
      vitaminEEntryForm = VitaminEForm.unknown;
      vitaminESupplementEntry = true;
      expect(
        nutrientEntryToCanonical('vitaminE', 400, 'IU', 'mg'),
        closeTo(180, 1e-9),
      );
    });

    test('food entry unknown form converts 400 IU to 268 mg', () {
      vitaminEEntryForm = VitaminEForm.unknown;
      vitaminESupplementEntry = false;
      expect(
        nutrientEntryToCanonical('vitaminE', 400, 'IU', 'mg'),
        closeTo(268, 1e-9),
      );
    });

    test('changing form recalculates from same IU amount', () {
      vitaminESupplementEntry = true;
      vitaminEEntryForm = VitaminEForm.synthetic;
      expect(
        nutrientEntryToCanonical('vitaminE', 400, 'IU', 'mg'),
        closeTo(180, 1e-9),
      );
      vitaminEEntryForm = VitaminEForm.natural;
      expect(
        nutrientEntryToCanonical('vitaminE', 400, 'IU', 'mg'),
        closeTo(268, 1e-9),
      );
    });
  });

  group('paste parser context', () {
    test('supplement paste 400 IU -> 180 mg, estimated, noted', () {
      final parsed = parseNutritionLabelPaste(
        '维生素E 400 IU',
        supplementEntry: true,
      );
      expect(parsed.extraNutrients100['vitaminE'], closeTo(180, 1e-9));
      expect(parsed.estimatedNutrientIds, contains('vitaminE'));
      expect(parsed.warnings.join(), contains('估算：按不确定·补剂端默认合成0.45'));
    });

    test('food paste 400 IU -> 268 mg, estimated, noted', () {
      final parsed = parseNutritionLabelPaste('维生素E 400 IU');
      expect(parsed.extraNutrients100['vitaminE'], closeTo(268, 1e-9));
      expect(parsed.estimatedNutrientIds, contains('vitaminE'));
      expect(parsed.warnings.join(), contains('食物端默认天然0.67'));
    });

    test('JSON string IU follows entry too', () {
      final parsed = parseNutritionLabelPaste(
        '{"name":"x","per100":{"vitaminE":"400 IU"}}',
        supplementEntry: true,
      );
      expect(parsed.extraNutrients100['vitaminE'], closeTo(180, 1e-9));
      expect(parsed.estimatedNutrientIds, contains('vitaminE'));
    });

    test('mg paste unchanged and not estimate-marked', () {
      final parsed = parseNutritionLabelPaste(
        '维生素E 180 mg',
        supplementEntry: true,
      );
      expect(parsed.extraNutrients100['vitaminE'], closeTo(180, 1e-9));
      expect(parsed.estimatedNutrientIds, isNot(contains('vitaminE')));
    });
  });
}
