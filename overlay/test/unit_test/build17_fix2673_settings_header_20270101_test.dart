import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/styles/app_theme.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/budget_level_panel.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/settings_rows.dart';

// fix26.73: guardline panel header title must not ellipsize in any
// locale (was 累计摄入·七… / Intake · 7 P… / Ingesta · … at standard
// size); settings rows subtitle steps down to bodySmall.
void main() {
  testWidgets('panel header title full, no ellipsis, es narrow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final intake = IntakeEntity(
      id: '1',
      unit: 'g',
      amount: 100,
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
          energyKcal100: 100,
          carbohydrates100: 10,
          fat100: 1,
          proteins100: 5,
          sugars100: 1,
          saturatedFat100: 0,
          fiber100: 1,
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        supportedLocales: const [Locale('zh'), Locale('en'), Locale('es')],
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
    final title = tester.widget<AutoSizeText>(find.byType(AutoSizeText));
    expect(title.maxLines, 1);
    expect(title.minFontSize, greaterThanOrEqualTo(12));
    // Large-text control keeps its full label reachable (tooltip).
    expect(find.byTooltip('Texto grande (solo este panel)'), findsOneWidget);
    expect(find.byType(Switch), findsOneWidget);
    expect(find.text('Diario'), findsOneWidget);
    expect(find.text('Semanal'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('settings tile subtitle uses bodySmall', (tester) async {
    late TextTheme text;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(textTheme: appTextTheme(AppPalette.light)),
        home: Builder(
          builder: (context) {
            text = Theme.of(context).textTheme;
            return Scaffold(
              body: SettingsTile(
                palette: AppPalette.light,
                icon: Icons.kitchen_rounded,
                title: 'Food units',
                subtitle: 'Metric (g, ml)',
                onTap: () {},
              ),
            );
          },
        ),
      ),
    );
    final subtitle = tester.widget<Text>(find.text('Metric (g, ml)'));
    expect(subtitle.style?.fontSize, text.bodySmall?.fontSize);
    expect(subtitle.style?.fontSize, lessThan(text.bodyMedium!.fontSize!));
  });
}
