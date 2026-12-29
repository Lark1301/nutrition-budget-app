import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';

void main() {
  test('kg unit converts to grams, not read as grams', () {
    final e = parseAiPortionEstimate('{"portionGrams":0.25,"unit":"kg"}');
    expect(e.grams, 250);
    expect(e.unit, 'g');
    expect(e.inPlausibleRange, isTrue);
  });
  test('inverted range normalized', () {
    final e = parseAiPortionEstimate(
        '{"portionGrams":250,"portionRangeGrams":[300,200],"unit":"g"}');
    expect(e.rangeLow, 200);
    expect(e.rangeHigh, 300);
  });
  test('point outside own range gets no one-tap agree', () {
    final e = parseAiPortionEstimate(
        '{"portionGrams":900,"portionRangeGrams":[200,300],"unit":"g"}');
    expect(e.inPlausibleRange, isFalse);
  });
  test('negative and absurd text no agree', () {
    expect(parseAiPortionEstimate('{"portionGrams":-5,"unit":"g"}').inPlausibleRange, isFalse);
    expect(parseAiPortionEstimate('约5000g').inPlausibleRange, isFalse);
  });
}
