import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/styles/app_theme.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_groups_form.dart';

/// GY 2026-12-22: floating labels on the edit-meal nutrient fields were
/// clipped (first row cut, saturated-fat label half shown). The label
/// straddles the field's top border, so each field needs headroom and
/// an always-floated label with inner top padding.
void main() {
  testWidgets('nutrient field labels render fully, not clipped',
      (tester) async {
    final controllers = createNutrientControllers(null);
    controllers['saturatedFat']?.text = '3.126';
    controllers['sugars']?.text = '0.37';
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(AppPalette.dark),
        home: Scaffold(
          body: SingleChildScrollView(
            child: NutrientGroupsForm(
              controllers: controllers,
              excludeIds: const {'energy', 'carbohydrates', 'fat', 'protein'},
              helperText: '每 100 g',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Macro group is expanded by default; saturated fat is in it.
    final label = find.text('饱和脂肪');
    expect(label, findsOneWidget);
    final labelRect = tester.getRect(label);
    final formRect = tester.getRect(find.byType(NutrientGroupsForm));
    // The whole label sits inside the form's painted area (not clipped
    // by the ExpansionTile header above it).
    expect(labelRect.top, greaterThanOrEqualTo(formRect.top));
    expect(labelRect.height, greaterThan(10));

    // Decoration reserves room for the floated label.
    final field = tester.widget<TextField>(
      find.ancestor(of: label, matching: find.byType(TextField)),
    );
    expect(
      field.decoration?.floatingLabelBehavior,
      FloatingLabelBehavior.always,
    );
    expect((field.decoration?.contentPadding as EdgeInsets?)?.top,
        greaterThanOrEqualTo(18));
  });
}
