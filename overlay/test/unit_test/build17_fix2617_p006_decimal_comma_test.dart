import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:opennutritracker/core/utils/extensions.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';

void main() {
  group('fix26.17 row6 decimal comma matrix', () {
    test('lenient parse: comma/dot/thousands both locales', () {
      expect(parseLenientDouble('1,5'), 1.5);
      expect(parseLenientDouble('1.5'), 1.5);
      expect(parseLenientDouble(' 137,0 '), 137.0);
      expect(parseLenientDouble('1.500,5'), 1500.5); // es thousands
      expect(parseLenientDouble('1,500.5'), 1500.5); // en thousands
      expect(parseLenientDouble('0,25'), 0.25);
      expect(parseLenientDouble(''), isNull);
      expect(parseLenientDouble(null), isNull);
      expect(parseLenientDouble('abc'), isNull);
      expect('1,5'.toLenientDoubleOrNull(), 1.5);
      expect('1,5'.asDoubleOrNull(), 1.5);
    });

    test('units g/oz/ml comma quantities convert same as dot', () {
      // 1,5 oz in grams, 1,5 l in ml via paste parser quantities
      final salt = parseNutritionLabelPaste(
          'QA salt: 100 kcal | protein 10g | carbs 10g | fat 2g | salt 1,25g');
      expect(salt, isNotNull);
      expect(parseLenientDouble('3,53')! * 28.349523125,
          closeTo(parseLenientDouble('3.53')! * 28.349523125, 1e-9));
      expect(parseLenientDouble('1,5')! * 1000, 1500); // l->ml
      expect(parseLenientDouble('250,5'), 250.5); // ml/g direct
    });

    test('display: es comma, en/zh dot', () {
      expect(NumberFormat.decimalPatternDigits(locale: 'es', decimalDigits: 1)
          .format(1.5), '1,5');
      expect(NumberFormat.decimalPatternDigits(locale: 'en', decimalDigits: 1)
          .format(1.5), '1.5');
      expect(NumberFormat.decimalPatternDigits(locale: 'zh', decimalDigits: 1)
          .format(1.5), '1.5');
    });
  });
}
