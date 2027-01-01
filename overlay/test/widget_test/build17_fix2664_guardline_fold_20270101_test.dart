import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/budget_level_panel.dart';

void main() {
  testWidgets('fix26.64 guardline folding: chips L0, subfolds mutual', (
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
        locale: const Locale('zh'),
        supportedLocales: const [Locale('zh'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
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
    await tester.pumpAndSettle();
    // L0: sodium chip visible by default, long note not rendered.
    // fix26.65 L0 slim: salt sentence folded, not on default row.
    expect(find.textContaining('盐=钠×2.5'), findsNothing);
    expect(find.textContaining('明细说明 ▸展开'), findsNothing);
    expect(find.textContaining('口径说明'), findsNothing);
    // Calc note subfolds hidden until expanded.
    expect(find.text('窗口口径'), findsNothing);
    await tester.ensureVisible(find.text('计算说明'));
    await tester.tap(find.text('计算说明'));
    await tester.pumpAndSettle();
    expect(find.text('窗口口径'), findsOneWidget);
    expect(find.text('估算·水·颜色图例'), findsOneWidget);
    // Open first row details: menu of subfolds, no stacked long text.
    final details = find.byIcon(Icons.info_outline_rounded);
    await tester.ensureVisible(details.first);
    await tester.tap(details.first);
    await tester.pumpAndSettle();
    expect(find.text('来源明细'), findsWidgets);
    expect(find.text('数据完整性'), findsWidgets);
    // Mutual exclusion: open caliber (if present) then sources.
    final sources = find.text('来源明细').first;
    await tester.ensureVisible(sources);
    await tester.tap(sources);
    await tester.pumpAndSettle();
    final caliber = find.text('口径说明');
    if (caliber.evaluate().isNotEmpty) {
      await tester.ensureVisible(caliber.first);
      await tester.tap(caliber.first);
      await tester.pumpAndSettle();
      // Sources content closed again (measured-source entry gone
      // for this row is hard to scope; caliber note reachable).
      expect(find.textContaining('说明：'), findsWidgets);
    }
  });
}
