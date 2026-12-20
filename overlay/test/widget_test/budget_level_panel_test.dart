import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/budget_level_panel.dart';

void main() {
  testWidgets('budget panel renders daily levels with framework labels', (
    tester,
  ) async {
    final intake = IntakeEntity(
      id: '1',
      unit: 'g',
      amount: 200,
      type: IntakeTypeEntity.breakfast,
      dateTime: DateTime(2026, 12, 19, 8),
      meal: MealEntity(
        code: 'x',
        name: 'test',
        url: null,
        mealQuantity: null,
        mealUnit: 'g',
        servingQuantity: null,
        servingUnit: null,
        servingSize: null,
        source: MealSourceEntity.off,
        nutriments: const MealNutrimentsEntity(
          energyKcal100: 200,
          carbohydrates100: 20,
          fat100: 10,
          proteins100: 5,
          sugars100: 2,
          saturatedFat100: 3,
          fiber100: 2,
          sodium100: 1500,
          cholesterol100: 50,
          salt100: 3.75,
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: BudgetLevelPanel(
              intakes: [intake],
              selectedDay: DateTime(2026, 12, 19),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('营养预算（1到7级）'), findsOneWidget);
    expect(find.textContaining('钠（各来源合计）'), findsOneWidget);
    expect(find.textContaining('超上限'), findsWidgets);
    expect(find.textContaining('纯上限，到线即止，不用凑足'), findsWidgets);
    expect(find.textContaining('越低越好'), findsWidgets);
    // Full-day basis: saturated-fat reference cap and total-fat range
    // are distinct labels at 2000 kcal reference, not shrunk by the
    // 400 kcal recorded so far; sodium shows salt conversion, energy
    // shows kcal/kJ.
    expect(find.textContaining('参考上限 22.2g'), findsOneWidget);
    expect(find.textContaining('区间 44.4g–77.8g'), findsOneWidget);
    expect(find.textContaining('≈盐'), findsWidgets);
    expect(find.textContaining('kcal'), findsWidgets);
    expect(find.textContaining('kJ'), findsWidgets);
    expect(find.textContaining('卡路里'), findsNothing);
    expect(find.textContaining('千卡'), findsNothing);
    // Weekly toggle switches to the weekly table.
    await tester.tap(find.text('每周'));
    await tester.pump();
    expect(find.textContaining('滚动7天累计'), findsOneWidget);
  });

  testWidgets('budget panel renders on an empty day', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: BudgetLevelPanel(
              intakes: const [],
              selectedDay: DateTime(2026, 12, 20),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('营养预算（1到7级）'), findsOneWidget);
    // Empty day still shows full-day bounds (saturated ~22g).
    expect(find.textContaining('参考上限 22.2g'), findsOneWidget);
    expect(find.textContaining('按全天参考2000 kcal换算'), findsWidgets);
  });

  testWidgets('D2/D3 split, K2 no-reference row, large-text switch', (
    tester,
  ) async {
    final intake = IntakeEntity(
      id: '2',
      unit: 'g',
      amount: 100,
      type: IntakeTypeEntity.supplement,
      dateTime: DateTime(2026, 12, 20, 8),
      meal: MealEntity(
        code: 'y',
        name: 'D3+K2',
        url: null,
        mealQuantity: null,
        mealUnit: 'g',
        servingQuantity: null,
        servingUnit: null,
        servingSize: null,
        source: MealSourceEntity.off,
        nutriments: const MealNutrimentsEntity(
          energyKcal100: 0,
          carbohydrates100: 0,
          fat100: 0,
          proteins100: 0,
          sugars100: 0,
          saturatedFat100: 0,
          fiber100: 0,
          extraNutrients100: {
            'vitaminD2': 20,
            'vitaminD3': 50,
            'vitaminK2': 100,
          },
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: BudgetLevelPanel(
              intakes: [intake],
              selectedDay: DateTime(2026, 12, 20),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.textContaining('EFSA等值合计 70.0µg'), findsOneWidget);
    expect(find.textContaining('效力估算 61.0µg'), findsOneWidget);
    expect(find.textContaining('不影响判定'), findsOneWidget);
    expect(find.textContaining('维生素K2 100.0µg · 无官方参考值'), findsOneWidget);
    expect(find.text('大字（仅放大本面板）'), findsOneWidget);
    expect(find.byType(Switch), findsOneWidget);
  });
}
