import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/data/dbo/meal_nutriments_dbo.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/screens/paste_nutrition_label_screen.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/meal_energy_ring.dart';
import 'package:opennutritracker/features/trends/presentation/bloc/trends_live_totals.dart';

/// BUILD-12 subtask A locks:
/// 1. Alcohol + fibre energy segments agree across the trends
///    stack and the meal-detail ring (same source slots, same
///    kcal/g factors, net-carbs rule, five-colour tokens).
/// 2. A declared-estimate mark on a newly created custom food
///    survives save -> storage -> re-read (it used to save as
///    measured from the paste-label screen), stays out of
///    measured judgement, and lands in the estimate total.

MealNutrimentsEntity _nutriments({
  double? carbs = 20,
  double? fiber = 5,
  Map<String, double>? extra = const {'alcohol': 10},
  List<String>? estimated,
}) => MealNutrimentsEntity(
  energyKcal100: 300,
  carbohydrates100: carbs,
  fat100: 10,
  proteins100: 10,
  sugars100: 8,
  saturatedFat100: 3,
  fiber100: fiber,
  extraNutrients100: extra,
  estimatedNutrientIds: estimated,
);

IntakeEntity _intake(MealNutrimentsEntity n, {double amount = 100}) =>
    IntakeEntity(
      id: 'x',
      unit: 'g',
      amount: amount,
      type: IntakeTypeEntity.breakfast,
      dateTime: DateTime(2026, 12, 26, 8),
      meal: MealEntity(
        code: 'x',
        name: 'test food',
        url: null,
        mealQuantity: null,
        mealUnit: 'g',
        servingQuantity: null,
        servingUnit: null,
        servingSize: null,
        source: MealSourceEntity.custom,
        nutriments: n,
      ),
    );

void main() {
  group('trends energy composition alcohol + fibre (BUILD-12)', () {
    test('alcohol 10g and fibre split out, carbs netted like the ring', () {
      final byDay = dailyEnergyComposition(
        intakes: [_intake(_nutriments())],
        dayStartOffsetMinutes: 0,
      );
      final c = byDay[DateTime(2026, 12, 26)]!;
      expect(c.proteinKcal, 40); // 10g x 4
      expect(c.carbsKcal, 60); // net (20-5)g x 4, not 80
      expect(c.fibreKcal, 10); // 5g x 2
      expect(c.fatKcal, 90); // 10g x 9
      expect(c.alcoholKcal, 70); // 10g x 7
    });

    test('fibre above carbs clamps net carbs at 0, never negative', () {
      final byDay = dailyEnergyComposition(
        intakes: [_intake(_nutriments(carbs: 3, fiber: 5))],
        dayStartOffsetMinutes: 0,
      );
      final c = byDay[DateTime(2026, 12, 26)]!;
      expect(c.carbsKcal, 0);
      expect(c.fibreKcal, 10);
    });

    test('unknown fibre/alcohol: no segment, carbs un-netted', () {
      final byDay = dailyEnergyComposition(
        intakes: [_intake(_nutriments(fiber: null, extra: null))],
        dayStartOffsetMinutes: 0,
      );
      final c = byDay[DateTime(2026, 12, 26)]!;
      expect(c.carbsKcal, 80);
      expect(c.fibreKcal, 0);
      expect(c.alcoholKcal, 0);
    });
  });

  group('meal energy ring alcohol segment (BUILD-12)', () {
    Widget ring({required double? alcoholG}) => MaterialApp(
      home: Scaffold(
        body: MealEnergyRing(
          totalKcal: 270,
          proteinG: 10,
          carbsG: 20,
          fiberG: 5,
          fatG: 10,
          alcoholG: alcoholG,
          proteinLabel: '蛋白质',
          carbsLabel: '碳水',
          fiberLabel: '膳食纤维',
          fatLabel: '脂肪',
          alcoholLabel: '酒精',
        ),
      ),
    );

    testWidgets('alcohol 10g legend value, share and five-colour token', (
      tester,
    ) async {
      await tester.pumpWidget(ring(alcoholG: 10));
      // Total segment energy 40+60+10+90+70 = 270; alcohol 70/270.
      expect(find.textContaining('酒精 10.0 g · 26%'), findsOneWidget);
      expect(find.textContaining('膳食纤维 5.0 g · 4%'), findsOneWidget);
      // Legend dot carries the alcohol token colour in its glass
      // gradient (same MacroColors source as the trends stack).
      final dots = tester.widgetList<Container>(find.byType(Container));
      final hasAlcoholDot = dots.any((c) {
        final d = c.decoration;
        return d is BoxDecoration &&
            d.gradient is LinearGradient &&
            (d.gradient! as LinearGradient).colors.contains(
              MacroColors.alcohol(Brightness.light),
            );
      });
      expect(hasAlcoholDot, isTrue);
      expect(MacroColors.alcohol(Brightness.light), const Color(0xFFA648F1));
      expect(MacroColors.fibre(Brightness.light), const Color(0xFF3F8B5A));
    });

    testWidgets('unknown alcohol: no legend row, ring still drawn', (
      tester,
    ) async {
      await tester.pumpWidget(ring(alcoholG: null));
      expect(find.textContaining('酒精'), findsNothing);
      expect(find.textContaining('膳食纤维 5.0 g'), findsOneWidget);
    });
  });

  group('estimate mark persistence (BUILD-12)', () {
    test('added sugars 4g marked estimated survives DBO round-trip', () {
      final built = nutrimentsFromNutrientValues(
        {'energy': 100, 'addedSugars': 4},
        estimatedIds: {'addedSugars'},
      );
      expect(built.extraNutrients100?['addedSugars'], 4);
      expect(built.isEstimated('addedSugars'), isTrue);

      // Save -> storage -> re-read, the exact path a custom food
      // takes (HiveField 29, no storage change needed).
      final dbo = MealNutrimentsDBO.fromProductNutrimentsEntity(built);
      final reread = MealNutrimentsEntity.fromMealNutrimentsDBO(dbo);
      expect(reread.extraNutrients100?['addedSugars'], 4);
      expect(reread.isEstimated('addedSugars'), isTrue);
    });

    test('estimated added sugars stay out of measured judgement and '
        'land in the estimate total with contribution detail', () {
      final n = nutrimentsFromNutrientValues(
        {'energy': 100, 'carbohydrates': 20, 'sugars': 8, 'addedSugars': 4},
        estimatedIds: {'addedSugars'},
      );
      final intake = _intake(n);
      // Measured record (status judgement input) has no addedSugars.
      expect(
        budgetRecordFromIntake(intake).amounts.containsKey('addedSugars'),
        isFalse,
      );
      // Estimate total carries the declared 4g (100g eaten), with a
      // per-record contribution detail naming the food.
      final est = budgetEstimatesFromIntakes([intake]);
      expect(est['addedSugars']!.total, closeTo(4, 1e-9));
      expect(est['addedSugars']!.details, hasLength(1));
      expect(est['addedSugars']!.details.single.value, closeTo(4, 1e-9));
      expect(est['addedSugars']!.details.single.foodName, 'test food');
    });

    testWidgets(
      'paste-label screen: chip-marked added sugars save as estimated',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 3000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        MealEntity? popped;
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: FilledButton(
                  onPressed: () async {
                    popped = await Navigator.of(context).push<MealEntity>(
                      MaterialPageRoute(
                        builder: (_) =>
                            const PasteNutritionLabelScreen(fillOnly: true),
                      ),
                    );
                  },
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        Finder field(String id) => find.descendant(
          of: find.bySemanticsIdentifier('nutrient-field-$id'),
          matching: find.byType(TextFormField),
        );
        await tester.enterText(
          find.descendant(
            of: find.bySemanticsIdentifier('paste-label-name'),
            matching: find.byType(TextField),
          ),
          '自建测试食物',
        );
        await tester.ensureVisible(field('addedSugars'));
        await tester.enterText(field('addedSugars'), '4');
        final toggle = find.descendant(
          of: find.bySemanticsIdentifier(
            'nutrient-estimated-toggle-addedSugars',
          ),
          matching: find.byType(FilterChip),
        );
        await tester.ensureVisible(toggle);
        await tester.tap(toggle);
        await tester.pumpAndSettle();
        expect(tester.widget<FilterChip>(toggle).selected, isTrue);

        final save = find.bySemanticsIdentifier('paste-label-save');
        await tester.ensureVisible(save);
        await tester.tap(save);
        await tester.pumpAndSettle();

        expect(popped, isNotNull);
        expect(popped!.nutriments.extraNutrients100?['addedSugars'], 4);
        expect(popped!.nutriments.isEstimated('addedSugars'), isTrue);
      },
    );
  });
}
