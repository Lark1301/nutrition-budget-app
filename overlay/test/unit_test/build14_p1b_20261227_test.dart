
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/core/utils/demo_data_signal.dart';
import 'package:opennutritracker/core/utils/energy_unit_provider.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_info.dart';
import 'package:opennutritracker/features/meal_detail/meal_detail_screen.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/meal_detail_nutriments_table.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:opennutritracker/main.dart';
import 'package:provider/provider.dart';

MealEntity _meal(MealNutrimentsEntity nutriments) => MealEntity(
  code: null,
  name: 'test',
  brands: null,
  url: null,
  mealQuantity: '100',
  mealUnit: 'g',
  servingQuantity: null,
  servingUnit: null,
  servingSize: null,
  source: MealSourceEntity.custom,
  nutriments: nutriments,
);

MealNutrimentsEntity _nutriments({
  double? energy,
  double? carbs,
  double? fat,
  double? protein,
  double? saturatedFat,
  double? calcium,
  Map<String, double>? extra,
  List<String>? estimatedIds,
}) => MealNutrimentsEntity(
  energyKcal100: energy,
  carbohydrates100: carbs,
  fat100: fat,
  proteins100: protein,
  sugars100: null,
  saturatedFat100: saturatedFat,
  fiber100: null,
  calcium100: calcium,
  extraNutrients100: extra,
  estimatedNutrientIds: estimatedIds,
);

NutrientResult _result(BudgetStatus status) => NutrientResult(
  nutrientId: 'sodium',
  total: 0,
  lowerBudget: null,
  upperBudget: 2000,
  lowerStrength: null,
  upperStrength: BudgetStrength.official,
  scope: SourceScope.allSources,
  pureUpperLimit: true,
  upperLimitKind: UpperLimitKind.bounded,
  referencePointBudget: null,
  status: status,
  missingRecords: 0,
  note: null,
);

void main() {
  group('P1-B1 fluoride/chloride/chromium info', () {
    test('all three have headline + detail from the engine note', () {
      final fluoride = nutrientInfoFor('fluoride');
      expect(fluoride, isNotNull);
      expect(fluoride!.headline, contains('按上限管不凑建议量'));
      expect(fluoride.detailText, contains('3.3mg'));
      expect(nutrientInfoFor('chloride')!.headline, contains('随钠'));
      expect(nutrientInfoFor('chromium')!.headline, contains('未设建议量'));
    });
  });

  group('P1-B2/B11 nutrient names', () {
    test('mono/poly/sugars named in zh/Hant/en/es, never the raw key', () {
      const locales = [
        Locale('zh'),
        Locale('zh', 'TW'),
        Locale('en'),
        Locale('es'),
      ];
      for (final id in ['monounsaturatedFat', 'polyunsaturatedFat', 'sugars']) {
        for (final locale in locales) {
          expect(
            budgetNutrientName(locale, id),
            isNot(id),
            reason: '$id $locale',
          );
        }
      }
      expect(budgetNutrientName(const Locale('zh'), 'sugars'), '总糖');
      expect(
        budgetNutrientName(const Locale('zh', 'TW'), 'monounsaturatedFat'),
        '單不飽和脂肪',
      );
    });

    test('Hant map covers every English key (65)', () {
      expect(budgetNutrientNamesEn.length, 65);
      expect(budgetNutrientNamesHant.length, budgetNutrientNamesEn.length);
      expect(budgetNutrientNamesZh.length, budgetNutrientNamesEn.length);
      expect(budgetNutrientNamesEs.length, budgetNutrientNamesEn.length);
      for (final id in budgetNutrientNamesEn.keys) {
        expect(budgetNutrientNamesHant.containsKey(id), isTrue, reason: id);
      }
    });

    test('status + level names branch en/es/Hant', () {
      expect(
        budgetStatusLabel(const Locale('en'), _result(BudgetStatus.over)),
        'Over the limit',
      );
      expect(
        budgetStatusLabel(const Locale('es'), _result(BudgetStatus.ok)),
        'Sin superar la línea',
      );
      expect(
        budgetStatusLabel(const Locale('zh', 'TW'), _result(BudgetStatus.ok)),
        '未超線',
      );
      expect(
        budgetLevelName(const Locale('en'), '补剂，有上限，容易超'),
        contains('Supplements'),
      );
      expect(
        budgetPanelText(
          const Locale('zh', 'TW'),
          '显示更多',
          'Mostrar más',
          'Show more',
          hant: '顯示更多',
        ),
        '顯示更多',
      );
    });
  });

  group('P1-B5 demo flag', () {
    test('clears only when set, signals, never wipes rows', () async {
      var flag = true;
      DemoDataSignal.cleared.value = null;
      final cleared = await clearDemoDataFlag(
        readIsDemoData: () async => flag,
        writeIsDemoData: (v) async => flag = v,
      );
      expect(cleared, isTrue);
      expect(flag, isFalse);
      expect(DemoDataSignal.cleared.value, isFalse);
      final again = await clearDemoDataFlag(
        readIsDemoData: () async => flag,
        writeIsDemoData: (v) async => flag = v,
      );
      expect(again, isFalse);
    });
  });

  group('P1-B6 supplement no-data false alarm', () {
    test('extra-map-only supplement is real data', () {
      expect(
        mealHasNoNutritionData(
          _meal(_nutriments(extra: const {'vitaminD3': 25})),
        ),
        isFalse,
      );
    });
    test('micro-slot-only supplement is real data', () {
      expect(mealHasNoNutritionData(_meal(_nutriments(calcium: 500))), isFalse);
    });
    test('truly empty / all-zero still reports no data', () {
      expect(mealHasNoNutritionData(_meal(_nutriments())), isTrue);
      expect(
        mealHasNoNutritionData(
          _meal(
            _nutriments(
              energy: 0,
              carbs: 0,
              fat: 0,
              protein: 0,
              extra: const {'vitaminD3': 0},
            ),
          ),
        ),
        isTrue,
      );
    });
  });

  group('P1-B7/B9 route guard + title', () {
    test('argument routes reject missing/wrong arguments', () {
      expect(
        routeArgumentsValid(NavigationOptions.mealDetailRoute, null),
        isFalse,
      );
      expect(
        routeArgumentsValid(NavigationOptions.mealDetailRoute, 'x'),
        isFalse,
      );
      expect(
        routeArgumentsValid(
          NavigationOptions.mealDetailRoute,
          MealDetailScreenArguments(
            _meal(_nutriments(energy: 1)),
            IntakeTypeEntity.lunch,
            DateTime(2026, 12, 27),
            false,
          ),
        ),
        isTrue,
      );
      expect(routeArgumentsValid(NavigationOptions.mainRoute, null), isTrue);
      expect(
        routeArgumentsValid(NavigationOptions.settingsRoute, null),
        isTrue,
      );
    });

    test('title keeps Chinese name, NutriTier elsewhere', () {
      expect(appTitleForLocale(const Locale('zh')), '营养守线');
      expect(appTitleForLocale(const Locale('zh', 'TW')), '營養守線');
      expect(appTitleForLocale(const Locale('en')), 'NutriTier');
      expect(appTitleForLocale(const Locale('es')), 'NutriTier');
    });
  });

  group('P1-B10 detail table estimate marker', () {
    testWidgets('estimated saturated fat row says 估算', (tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => EnergyUnitProvider(),
          child: MaterialApp(
            locale: const Locale('zh'),
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            supportedLocales: S.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: MealDetailNutrimentsTable(
                  product: _meal(
                    _nutriments(
                      energy: 100,
                      carbs: 10,
                      fat: 5,
                      protein: 5,
                      saturatedFat: 2,
                      estimatedIds: const ['saturatedFat'],
                    ),
                  ),
                  usesImperialUnits: false,
                  showMicronutrients: true,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('估算'), findsWidgets);
    });
  });
}
