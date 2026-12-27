import 'dart:ui' show Locale;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_glass_bar.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/daily_kcal_overview.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/meal_detail_nutriments_table.dart';
import 'package:opennutritracker/generated/l10n.dart';

String _text({
  required Locale locale,
  required DateTime target,
  required bool isToday,
  String meal = '早餐',
}) => mealDetailDayTotalText(
  locale: locale,
  targetDay: target,
  mealLabel: meal,
  isToday: isToday,
  now: DateTime(2026, 12, 27, 12),
  consumed: '500',
  goal: '2000',
  dayTotalLabel: 'Day total: 500 / 2000',
);

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('es');
  });
  group('BUILD-15 day-total header names the target date', () {
    test('today shows its date and meal (zh)', () {
      expect(
        _text(
          locale: const Locale('zh'),
          target: DateTime(2026, 12, 27),
          isToday: true,
        ),
        '今日（12月27日）·早餐·加入后全天合计：500 / 2000',
      );
    });

    test('past target day is marked 补记 with date and meal (zh)', () {
      expect(
        _text(
          locale: const Locale('zh'),
          target: DateTime(2026, 12, 25),
          isToday: false,
          meal: '晚餐',
        ),
        '补记12月25日·晚餐·加入后全天合计：500 / 2000',
      );
    });

    test('future day carries its date, never 补记 (zh)', () {
      expect(
        _text(
          locale: const Locale('zh'),
          target: DateTime(2026, 12, 28),
          isToday: false,
        ),
        '12月28日·早餐·加入后全天合计：500 / 2000',
      );
    });

    test('traditional Chinese wording', () {
      expect(
        _text(
          locale: const Locale('zh', 'TW'),
          target: DateTime(2026, 12, 25),
          isToday: false,
          meal: '晚餐',
        ),
        '補記12月25日·晚餐·加入後全天合計：500 / 2000',
      );
    });

    test('es/en today and backfill wording', () {
      expect(
        _text(
          locale: const Locale('es'),
          target: DateTime(2026, 12, 27),
          isToday: true,
          meal: 'Desayuno',
        ),
        'Hoy (27/12) · Desayuno · total del día tras añadir: 500 / 2000',
      );
      expect(
        _text(
          locale: const Locale('en'),
          target: DateTime(2026, 12, 25),
          isToday: false,
          meal: 'Dinner',
        ),
        'Backfill Dec 25 · Dinner · day total after adding: 500 / 2000',
      );
    });
  });

  group('BUILD-15 alcohol reference line removed', () {
    test('alcohol prints no 20g reference wording', () {
      expect(noBoundReferenceLabelZh('alcohol'), isNull);
    });

    test('cholesterol keeps its labelled reference', () {
      expect(noBoundReferenceLabelZh('cholesterol'), contains('300mg'));
    });
  });

  test('BUILD-15 AI provider picker names Luces, not Muse', () {
    expect(nutritionLabelAiProviders, contains('Luces'));
    expect(nutritionLabelAiProviders, isNot(contains('Muse')));
  });

  testWidgets(
    'BUILD-15 supplement detail lists every micro row, unknown blank',
    (tester) async {
      final meal = MealEntity(
        code: null,
        name: 'D3+K2',
        brands: null,
        url: null,
        mealQuantity: '100',
        mealUnit: 'g',
        servingQuantity: null,
        servingUnit: null,
        servingSize: null,
        source: MealSourceEntity.custom,
        nutriments: const MealNutrimentsEntity(
          energyKcal100: 0,
          carbohydrates100: 0,
          fat100: 0,
          proteins100: 0,
          sugars100: 0,
          saturatedFat100: 0,
          fiber100: 0,
          magnesium100: 100,
          extraNutrients100: {
            'vitaminD3': 25,
            'vitaminK2': 100,
            'vitaminB1': 1.1,
            'iodine': 150,
            'caffeine': 50,
          },
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('zh'),
          supportedLocales: const [Locale('zh'), Locale('en')],
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          home: Scaffold(
            body: SingleChildScrollView(
              child: MealDetailNutrimentsTable(
                product: meal,
                usesImperialUnits: false,
                // Settings switch off: a supplement still shows all.
                showMicronutrients: false,
                isSupplement: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Filled rows beyond the old subset are present with values.
      expect(find.text('维生素D3'), findsOneWidget);
      expect(find.text('25.0µg'), findsOneWidget);
      expect(find.text('维生素K2'), findsOneWidget);
      expect(find.text('100.0µg'), findsOneWidget);
      expect(find.text('维生素B1'), findsOneWidget);
      expect(find.text('碘'), findsOneWidget);
      expect(find.text('150.0µg'), findsOneWidget);
      expect(find.text('镁'), findsOneWidget);
      // Filled extra outside mineral/vitamin groups is not hidden.
      expect(find.text('咖啡因'), findsOneWidget);
      // Unknown micronutrients stay listed, blank (—), never 0.
      expect(find.text('硒'), findsOneWidget);
      expect(find.text('生物素'), findsOneWidget);
      expect(find.text('—'), findsWidgets);
    },
  );
}
