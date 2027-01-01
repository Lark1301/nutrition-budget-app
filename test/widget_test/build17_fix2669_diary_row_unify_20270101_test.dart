import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/daily_nutrient_panel.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/guardline_row_parts.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';

// fix26.69 (GY 2027-01-01): diary 今日营养素 rows use the same
// default row as 守线 — fraction + percent at the bar's right
// end, short chip only for anomaly kinds, long text (full
// amount prose + official note) folded behind ⓘ, verbatim.
void main() {
  testWidgets('diary sodium row: fraction+percent, strict chip, '
      'no default chip/official line, ⓘ fold keeps originals', (tester) async {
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
            child: DailyNutrientPanel(
              intakes: [intake],
              selectedDay: DateTime(2026, 12, 19),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Shared row parts render on the diary panel too.
    expect(find.byType(GuardlineBarNumbers), findsWidgets);
    expect(find.byType(GuardlineStatusChip), findsWidgets);
    // Fraction + percent at the bar's right end (3000/2000mg).
    expect(find.textContaining('3000mg'), findsWidgets);
    expect(find.textContaining('150%'), findsWidgets);
    // Strict bound is one of the five anomaly chip kinds.
    expect(find.textContaining('严格界'), findsWidgets);
    // Normal judgement chips / official-note text line are gone
    // from the default layer.
    expect(find.text('超上限'), findsNothing);
    expect(find.textContaining('纯上限'), findsNothing);
    expect(find.textContaining('官方说明'), findsNothing);
    // Blue body + red over-limit tail, same as 守线.
    final tail = find.byWidgetPredicate((w) {
      if (w is! Container) return false;
      final d = w.decoration;
      if (d is! BoxDecoration) return false;
      final g = d.gradient;
      return g is LinearGradient &&
          g.colors.contains(NutrientStateColors.alarmLight);
    });
    expect(tail, findsWidgets);

    // ⓘ fold: official note original reachable, not deleted.
    expect(find.textContaining('维持体液与神经功能'), findsNothing);
    final details = find.bySemanticsIdentifier('daily-row-details-sodium');
    expect(details, findsOneWidget);
    await tester.ensureVisible(details);
    await tester.tap(details);
    await tester.pumpAndSettle();
    expect(find.textContaining('维持体液与神经功能'), findsWidgets);
    await tester.pump(const Duration(seconds: 10));
  });
}
