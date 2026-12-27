import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/presentation/widgets/edit_dialog.dart';
import 'package:opennutritracker/core/presentation/widgets/wheel_selector.dart';
import 'package:opennutritracker/core/utils/calc/quantity_unit_converter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/log_tray.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/meal_detail/presentation/bloc/meal_detail_bloc.dart';
import 'package:opennutritracker/generated/l10n.dart';

// Audit 2026-12-26 §1-§3 (BUILD 20261226-6): solids could not switch
// unit (oats offered g alone, wheel rolled onto blank slots), the
// 200 g -> 7.05 oz conversion was unreachable, and the edit dialog
// still showed gram-based liquids in g while home/contribution
// showed ml (estimate).
MealEntity _meal(String name, {String mealUnit = 'g'}) => MealEntity(
  code: 'x',
  name: name,
  url: null,
  mealQuantity: '100',
  mealUnit: mealUnit,
  servingQuantity: null,
  servingUnit: null,
  servingSize: null,
  source: MealSourceEntity.off,
  nutriments: MealNutrimentsEntity(
    energyKcal100: 389,
    carbohydrates100: 66,
    fat100: 7,
    proteins100: 17,
    sugars100: 0,
    saturatedFat100: 1,
    fiber100: 10,
  ),
);

IntakeEntity _intake(MealEntity meal, double amount, {String unit = 'g'}) =>
    IntakeEntity(
      id: 'x',
      unit: unit,
      amount: amount,
      type: IntakeTypeEntity.breakfast,
      dateTime: DateTime(2026, 12, 26, 8),
      meal: meal,
    );

Widget _editHost(IntakeEntity intake) => MaterialApp(
  localizationsDelegates: const [S.delegate],
  supportedLocales: const [Locale('en')],
  home: Scaffold(
    body: EditDialog(intakeEntity: intake, usesImperialUnits: false),
  ),
);

void main() {
  group('quantity unit options (§1)', () {
    test('oats offer g and oz, no blank or duplicate units', () {
      final oats = searchLocalFoodLibrary('燕麦').first;
      final units = quantityUnitOptions(oats);
      expect(units, contains(UnitDropdownItem.g.toString()));
      expect(units, contains(UnitDropdownItem.oz.toString()));
      expect(units.every((u) => u.trim().isNotEmpty), isTrue);
      expect(units.toSet().length, units.length);
    });

    test('milk keeps ml first, cheese stays g/oz without ml', () {
      final milk = quantityUnitOptions(_meal('全脂牛奶'));
      expect(milk.first, UnitDropdownItem.ml.toString());
      expect(milk, contains(UnitDropdownItem.l.toString()));

      final cheese = quantityUnitOptions(_meal('切达奶酪'));
      expect(cheese, contains(UnitDropdownItem.g.toString()));
      expect(cheese, contains(UnitDropdownItem.oz.toString()));
      expect(cheese, isNot(contains(UnitDropdownItem.ml.toString())));
    });

    test('unknown base never leaves a single wheel item', () {
      final units = quantityUnitOptions(_meal('mystery', mealUnit: 'gml'));
      expect(units.length, greaterThan(1));
      expect(units, contains(UnitDropdownItem.oz.toString()));
    });
  });

  group('unit conversion (§2)', () {
    test('200 g -> 7.05 oz -> 200 g, canonical grams', () {
      final oz = convertQuantityBetweenUnits(200, 'g', 'oz')!;
      expect(formatQuantityForUnit(oz, 'oz'), '7.05');
      final back = quantityToCanonicalGrams(7.05, 'oz')!;
      expect((back - 200).abs(), lessThanOrEqualTo(1));
      expect(
        formatQuantityForUnit(canonicalGramsToQuantity(back, 'g')!, 'g'),
        '200',
      );
    });
  });

  group('edit dialog liquid rule (§3)', () {
    testWidgets('gram-based milk edits in ml with estimate label',
        (tester) async {
      await tester.pumpWidget(_editHost(_intake(_meal('全脂牛奶'), 250)));
      await tester.pump();
      expect(find.text('ml（估算）'), findsOneWidget);
      expect(find.text('250'), findsOneWidget);
    });

    testWidgets('oats edit in g with oz switchable, number converts',
        (tester) async {
      await tester.pumpWidget(_editHost(_intake(_meal('燕麦片'), 200)));
      await tester.pump();
      expect(find.text('g'), findsOneWidget);
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('oz').last);
      await tester.pumpAndSettle();
      expect(find.text('7.05'), findsOneWidget);
    });

    testWidgets('cheese exclusion stays grams, no ml offered',
        (tester) async {
      await tester.pumpWidget(_editHost(_intake(_meal('切达奶酪'), 100)));
      await tester.pump();
      expect(find.text('g'), findsOneWidget);
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      expect(find.textContaining('ml'), findsNothing);
    });
  });

  group('wheel empty/single protection (§1)', () {
    testWidgets('blank labels are filtered, never rendered', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 160,
                child: WheelOptionSelector<String>(
                  options: ['g', '', 'oz'],
                  labels: ['g', '', 'oz'],
                  selected: 'g',
                  onChanged: _ignore,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('g'), findsOneWidget);
      expect(find.text('oz'), findsOneWidget);
      expect(find.text(''), findsNothing);
    });

    testWidgets('single option locks the wheel, no arrows', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 160,
                child: WheelOptionSelector<String>(
                  options: ['g'],
                  labels: ['g'],
                  selected: 'g',
                  onChanged: _ignore,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final wheel = tester.widget<ListWheelScrollView>(
        find.byType(ListWheelScrollView),
      );
      expect(wheel.physics, isA<NeverScrollableScrollPhysics>());
      expect(find.byIcon(Icons.keyboard_arrow_up_rounded), findsNothing);
      expect(find.byIcon(Icons.keyboard_arrow_down_rounded), findsNothing);
    });
  });
}

void _ignore(String _) {}
