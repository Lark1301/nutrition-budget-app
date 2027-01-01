import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/budget_level_panel.dart';

// fix26.66: fraction + percent at the bar's right end, same
// numerator/denominator as percent and bar (Astra N04); full
// amount prose moves verbatim into the caliber subfold.
void main() {
  NutrientResult r({
    required String id,
    required double total,
    double? upper,
    int missing = 0,
    int known = 1,
  }) => NutrientResult(
    nutrientId: id,
    total: total,
    lowerBudget: null,
    upperBudget: upper,
    lowerStrength: null,
    upperStrength: upper == null ? null : BudgetStrength.official,
    scope: SourceScope.allSources,
    pureUpperLimit: upper != null,
    upperLimitKind: upper == null
        ? UpperLimitKind.noUpperLimitSafe
        : UpperLimitKind.bounded,
    referencePointBudget: null,
    status: BudgetStatus.ok,
    missingRecords: missing,
    note: null,
    windowDays: 1,
    validDays: 1,
    knownRecordCount: known,
    inScopeRecordCount: 1,
    windowRecordCount: 1,
    perDayTotals: const {},
    highestDayTotal: null,
    highestDay: null,
  );

  BudgetHeadline h(NutrientResult x) => budgetHeadlineZh(
    x,
    weekly: false,
    percentLabelBase: budgetPercentLabel(const Locale('zh'), x),
  );

  test('fraction same group as percent/bar; unknown has none', () {
    final sodium = h(r(id: 'sodium', total: 1234, upper: 2000));
    expect(sodium.fractionText, '1234mg / 2000mg');
    expect(sodium.percentValue, '62%');
    expect(sodium.measuredFraction, closeTo(1234 / 2000, 1e-9));
    expect(sodium.amountText, contains('上限 2000mg'));

    final unknown = h(r(id: 'sodium', total: 0, upper: 2000, known: 0));
    expect(unknown.fractionText, isNull);
    expect(unknown.percentValue, isNull);
    expect(unknown.showBar, isFalse);
  });

  testWidgets('right-end numbers visible, prose folded to caliber', (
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
    // Sodium 3000mg / 2000mg at the bar's right end + percent.
    expect(find.textContaining('3000mg / 2000mg'), findsWidgets);
    expect(find.textContaining('150%'), findsWidgets);
    // Full prose not on the default row.
    expect(find.textContaining('盐=钠×2.5'), findsNothing);
    expect(find.textContaining('严格小于'), findsNothing);
    // Caliber subfold carries the full amount prose verbatim.
    final details = find.byIcon(Icons.info_outline_rounded);
    await tester.ensureVisible(details.first);
    await tester.tap(details.first);
    await tester.pumpAndSettle();
    final caliber = find.text('口径说明');
    expect(caliber, findsWidgets);
    await tester.ensureVisible(caliber.first);
    await tester.tap(caliber.first);
    await tester.pumpAndSettle();
    expect(find.textContaining('上限'), findsWidgets);
    await tester.pump(const Duration(seconds: 10));
  });
}
