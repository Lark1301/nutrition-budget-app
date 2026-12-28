import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('manual simple path: selector right after mode toggle, before name', () {
    final s = File(
      'lib/features/edit_meal/presentation/edit_meal_screen.dart',
    ).readAsStringSync();
    final toggle = s.indexOf("identifier: 'edit-meal-mode-toggle'");
    final sel = s.indexOf('DrainedBasisSelector(');
    final name = s.indexOf('mealNameLabel');
    expect(sel, greaterThan(toggle));
    expect(
      sel,
      lessThan(name),
      reason: 'simple mode first screen must show drained fields',
    );
    expect(s, contains("identifier: 'edit-meal-drained-selector'"));
  });
  test('imperial g/ml unit keeps g/ml label (values are metric)', () {
    final s = File(
      'lib/features/edit_meal/presentation/edit_meal_screen.dart',
    ).readAsStringSync();
    final i = s.indexOf('String _massUnitSuffix');
    expect(s.substring(i, i + 600), contains("case 'g/ml':"));
  });
  test('grams fields floating label not struck through', () {
    final s = File(
      'lib/features/add_meal/presentation/widgets/drained_basis_selector.dart',
    ).readAsStringSync();
    expect(s, contains('FloatingLabelBehavior.always'));
  });
}
