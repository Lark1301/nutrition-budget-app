import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/calc/quantity_unit_converter.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_glass_bar.dart';

void main() {
  test('65g imperial roundtrip exact, incl wheel intermediate units', () {
    final m = QuantitySwitchMemory();
    // Wheel passes intermediate units g -> ml -> oz, back oz -> ml -> g.
    var t = m.convert('65', 'g', 'l')!;
    t = m.convert(t, 'l', 'oz')!;
    expect(t, '2.29');
    t = m.convert(t, 'oz', 'l')!;
    t = m.convert(t, 'l', 'g')!;
    expect(t, '65');
    // Direct switch also exact.
    final m2 = QuantitySwitchMemory();
    expect(m2.convert('65', 'g', 'oz'), '2.29');
    expect(m2.convert('2.29', 'oz', 'g'), '65');
    // Unedited imperial confirm returns original.
    expect(quantityFromEditedDisplay('2.29', 'oz', originalGrams: 65), 65);
    // Edited converts for real.
    expect(
      quantityFromEditedDisplay('2.30', 'oz', originalGrams: 65),
      closeTo(65.20385, 1e-9),
    );
  });
  testWidgets('protein percent label spaced from value', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: NutrientAmountLine(
            amountText: '16.3 / 99.6 g',
            percentLabel: 'of range top',
            percentValue: '16%',
            state: NutrientAlarmState.ok,
          ),
        ),
      ),
    );
    final rich = tester.widgetList<Text>(find.byType(Text)).last;
    expect(rich.textSpan!.toPlainText(), 'of range top 16%');
  });
  test('all quantity entries use switch memory', () {
    for (final f in [
      'lib/core/presentation/widgets/edit_dialog.dart',
      'lib/features/add_meal/presentation/widgets/quantity_dialog.dart',
      'lib/features/meal_detail/presentation/widgets/meal_detail_bottom_sheet.dart',
    ]) {
      expect(File(f).readAsStringSync(), contains('QuantitySwitchMemory'), reason: f);
    }
  });
}
