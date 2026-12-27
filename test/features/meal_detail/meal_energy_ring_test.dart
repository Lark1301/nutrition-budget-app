import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/meal_energy_ring.dart';

void main() {
  testWidgets('ring legend follows portion totals', (tester) async {
    Widget app(double scale) => MaterialApp(
      home: Scaffold(
        body: MealEnergyRing(
          totalKcal: 61 * scale,
          proteinG: 3.2 * scale,
          carbsG: 4.8 * scale,
          fiberG: 0,
          fatG: 3.3 * scale,
          alcoholG: null,
          proteinLabel: '蛋白质',
          carbsLabel: '碳水',
          fiberLabel: '膳食纤维',
          fatLabel: '脂肪',
          alcoholLabel: '酒精',
        ),
      ),
    );
    await tester.pumpWidget(app(1));
    expect(find.text('61'), findsOneWidget);
    expect(find.textContaining('蛋白质 3.2 g'), findsOneWidget);
    await tester.pumpWidget(app(2));
    expect(find.text('122'), findsOneWidget);
    expect(find.textContaining('蛋白质 6.4 g'), findsOneWidget);
  });

  testWidgets('missing macro omitted, shown as placeholder', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MealEnergyRing(
            totalKcal: 100,
            proteinG: null,
            carbsG: 10,
            fiberG: 2,
            fatG: 5,
            alcoholG: null,
            proteinLabel: '蛋白质',
            carbsLabel: '碳水',
            fiberLabel: '膳食纤维',
            fatLabel: '脂肪',
            alcoholLabel: '酒精',
          ),
        ),
      ),
    );
    expect(find.textContaining('蛋白质 —'), findsOneWidget);
    expect(find.textContaining('纤维按 2 kcal/g'), findsOneWidget);
  });
}
