import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/competitor_csv_import_dialog.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/features/settings/domain/competitor_csv_import.dart';

const _cronometer = '''
Day,Time,Group,Food Name,Amount,Category,Energy (kcal),Protein (g),Carbs (g),Fiber (g),Sugars (g),Added Sugars (g),Fat (g),Saturated (g),Monounsaturated (g),Polyunsaturated (g),Trans-Fats (g),Cholesterol (mg),Sodium (mg),Potassium (mg),Calcium (mg),Iron (mg),Vitamin A (mcg),Retinol (mcg),Vitamin C (mg),Vitamin D (IU),Vitamin B12 (mcg),Niacin (B3) (mg),Folate (mcg),Vitamin K (mcg),Caffeine (mg),Alcohol (g),Net Carbs (g),Omega-3 (g),Water (g)
2026-12-01,08:30 AM,Breakfast,"Oats, rolled",80 g,Grains,300,10,54,8,1,0,5,1,2,2,0,0,5,350,40,3,0,0,0,0,0,1,40,2,0,0,46,0.1,10
2026-12-01,1:05 PM,Lunch,Salmon,150 g,Fish,310,34,0,0,0,0,18,4,7,5,0,80,90,600,15,0.5,60,45,2,400,4.5,14,25,0.5,0,0,0,2.5,110
2026-12-02,,Supplements,Vitamin D3 tablet,1 tablet,Supplements,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1000,0,0,0,0,0,0,0,0,0
2026-12-02,21:00,Evening Treats,Dark chocolate,30 g,Sweets,160,2,14,3,7,6,11,6,4,0.3,0,1,8,220,20,3.4,0,0,0,0,0,0.3,2,2,25,0,11,0,1
''';

const _mfp = '''
Date,Meal,Calories,Protein (g),Carbohydrates (g),Fiber (g),Sugar (g),Fat (g),Saturated Fat (g),Polyunsaturated Fat (g),Monounsaturated Fat (g),Trans Fat (g),Cholesterol (mg),Sodium (mg),Potassium (mg),Vitamin A (%),Vitamin C (%),Calcium (%),Iron (%)
12/01/2026,Breakfast,450,20,55,6,12,15,5,3,6,0,120,400,800,50,80,30,25
12/01/2026,Lunch,700,45,60,8,5,25,7,4,10,0.2,90,900,1100,120,40,20,35
12/13/2026,Dinner,650,40,50,5,4,28,9,3,12,0,110,1000,900,60,30,15,30
''';

void main() {
  group('Cronometer servings.csv (P1-A)', () {
    final preview = parseCompetitorCsv(_cronometer);

    test('recognised, all rows land, range and days counted', () {
      expect(preview.source, CompetitorSource.cronometer);
      expect(preview.entries.length, 4);
      expect(preview.totalRows, 4);
      expect(preview.dayCount, 2);
      expect(preview.skippedReasons, isEmpty);
    });

    test('R053 real portion kept, totals rescaled per-100, Amount kept', () {
      final oats = preview.entries.first;
      expect(oats.name, 'Oats, rolled');
      expect(oats.type, IntakeTypeEntity.breakfast);
      expect(oats.dateTime, DateTime(2026, 12, 1, 8, 30));
      expect(oats.servingSize, '80 g');
      expect(oats.nutriments.energyKcal100, 375);
      expect(oats.nutriments.proteins100, 12.5);
      expect(oats.nutriments.carbohydrates100, 67.5);
      expect(oats.nutriments.sugars100, 1.25);
      final dbo = oats.toIntakeDBO();
      expect(dbo.amount, 80);
      expect(dbo.unit, 'g');
      expect(dbo.meal.source.name, 'custom');
      expect(dbo.meal.servingSize, '80 g');
    });

    test('added sugars only from its own column; extras mapped', () {
      final choc = preview.entries.last;
      expect(choc.nutriments.sugars100, closeTo(23.333, 0.001));
      expect(choc.nutriments.extraNutrients100?['addedSugars'], closeTo(20, 0.001));
      expect(choc.nutriments.extraNutrients100?['caffeine'], closeTo(83.333, 0.001));
      final oats = preview.entries.first;
      expect(oats.nutriments.extraNutrients100?['addedSugars'], 0);
      expect(oats.nutriments.extraNutrients100?['folateDFE'], 50);
      expect(oats.nutriments.extraNutrients100?['vitaminK1'], 2.5);
      expect(preview.notes, contains('folateDfeAssumed'));
      expect(preview.notes, contains('vitaminKAsK1'));
    });

    test('vitamin D IU converts; retinol is preformed, RAE is stamped', () {
      final salmon = preview.entries[1];
      expect(salmon.nutriments.vitaminD100, closeTo(6.667, 0.001)); // 400IU/40 at 150g
      expect(salmon.nutriments.vitaminA100, 40);
      expect(salmon.nutriments.extraNutrients100?['vitaminAPreformed'], 30);
      expect(salmon.nutriments.extraNutrients100?['vitaminATotalRAE'], 40);
      expect(salmon.nutriments.niacin100, closeTo(9.333, 0.001));
      expect(salmon.nutriments.vitaminB12100, 3);
    });

    test(
      'supplement group + missing time uses default; unknown group snacks',
      () {
        final tablet = preview.entries[2];
        expect(tablet.type, IntakeTypeEntity.supplement);
        expect(tablet.dateTime, DateTime(2026, 12, 2, 9, 0));
        expect(tablet.nutriments.vitaminD100, 25);
        final choc = preview.entries.last;
        expect(choc.type, IntakeTypeEntity.snack);
        expect(preview.unknownMealGroups, ['Evening Treats']);
        expect(preview.mealMapping['Breakfast'], IntakeTypeEntity.breakfast);
        expect(preview.mealMapping['Supplements'], IntakeTypeEntity.supplement);
      },
    );

    test('unmapped columns dropped and listed', () {
      expect(preview.droppedColumns, [
        'Net Carbs (g)',
        'Omega-3 (g)',
        'Water (g)',
      ]);
    });

    test('missing nutrient stays null, never zero', () {
      final p = parseCompetitorCsv(
        'Day,Group,Food Name,Amount,Energy (kcal),Protein (g),Sodium (mg)\n'
        '2026-12-01,Breakfast,Egg,1 egg,70,6,\n',
      );
      expect(p.entries.single.nutriments.sodium100, isNull);
      expect(p.entries.single.nutriments.fat100, isNull);
    });

    test('free-tier export without nutrient columns is refused', () {
      expect(
        () => parseCompetitorCsv(
          'Day,Time,Group,Food Name,Amount,Category\n'
          '2026-12-01,08:00,Breakfast,Oats,80 g,Grains\n',
        ),
        throwsA(
          isA<CompetitorImportException>().having(
            (e) => e.code,
            'code',
            'cronometerNoNutrients',
          ),
        ),
      );
    });

    test('identical rows in one file stay two records with distinct ids', () {
      final p = parseCompetitorCsv(
        'Day,Group,Food Name,Amount,Energy (kcal)\n'
        '2026-12-01,Breakfast,Egg,1 egg,70\n'
        '2026-12-01,Breakfast,Egg,1 egg,70\n',
      );
      expect(p.entries.length, 2);
      expect(p.entries[0].id, isNot(p.entries[1].id));
    });
  });

  group('MyFitnessPal Nutrition Summary (P1-A)', () {
    final preview = parseCompetitorCsv(_mfp);

    test('one synthetic record per meal, default meal times', () {
      expect(preview.source, CompetitorSource.myFitnessPal);
      expect(preview.entries.length, 3);
      final breakfast = preview.entries.first;
      expect(breakfast.name, '早餐（MyFitnessPal导入）');
      expect(breakfast.type, IntakeTypeEntity.breakfast);
      expect(breakfast.dateTime, DateTime(2026, 12, 1, 8, 0));
      expect(breakfast.nutriments.energyKcal100, 450);
      expect(breakfast.nutriments.carbohydrates100, 55);
      expect(breakfast.nutriments.sugars100, 12);
      // Total sugar must not become added sugars.
      expect(breakfast.nutriments.extraNutrients100?['addedSugars'], isNull);
    });

    test('%DV columns convert on the old label basis and are flagged', () {
      final breakfast = preview.entries.first;
      expect(breakfast.nutriments.vitaminA100, 450); // 50% of 900 µg
      expect(breakfast.nutriments.vitaminC100, 48); // 80% of 60 mg
      expect(breakfast.nutriments.calcium100, 300); // 30% of 1000 mg
      expect(breakfast.nutriments.iron100, 4.5); // 25% of 18 mg
      expect(preview.notes, contains('percentDvConverted'));
    });

    test('slash dates disambiguated by the whole file (13 = day)', () {
      expect(preview.dateOrderAmbiguous, isFalse);
      expect(preview.dateOrder, CompetitorDateOrder.monthDayYear);
      expect(preview.entries.last.dateTime, DateTime(2026, 12, 13, 18, 30));
    });

    test('totals rows and bad rows are skipped with reasons', () {
      final p = parseCompetitorCsv(
        'Date,Meal,Calories,Protein (g)\n'
        '2026-12-01,Breakfast,450,20\n'
        '2026-12-01,Totals,450,20\n'
        'not-a-date,Lunch,700,45\n'
        '2026-12-01,Dinner,,\n',
      );
      expect(p.entries.length, 1);
      expect(p.skippedReasons['totalsRow'], 1);
      expect(p.skippedReasons['badDate'], 1);
      expect(p.skippedReasons['noNutrients'], 1);
    });
  });

  group('date order ambiguity (P1-A)', () {
    const ambiguousCsv =
        'Date,Meal,Calories\n'
        '03/04/2026,Breakfast,450\n'
        '05/06/2026,Lunch,700\n';

    test('still ambiguous: defaults MDY and flags for the dialog', () {
      final p = parseCompetitorCsv(ambiguousCsv);
      expect(p.dateOrderAmbiguous, isTrue);
      expect(p.dateOrder, CompetitorDateOrder.monthDayYear);
      expect(p.entries.first.dateTime.month, 3);
      expect(p.entries.first.dateTime.day, 4);
    });

    test('user-chosen DMY re-reads the same file', () {
      final p = parseCompetitorCsv(
        ambiguousCsv,
        dateOrder: CompetitorDateOrder.dayMonthYear,
      );
      expect(p.entries.first.dateTime.month, 4);
      expect(p.entries.first.dateTime.day, 3);
    });

    test('day-first file inferred without asking', () {
      final p = parseCompetitorCsv(
        'Date,Meal,Calories\n'
        '13/04/2026,Breakfast,450\n'
        '03/04/2026,Lunch,700\n',
      );
      expect(p.dateOrderAmbiguous, isFalse);
      expect(p.dateOrder, CompetitorDateOrder.dayMonthYear);
      expect(p.entries.last.dateTime, DateTime(2026, 4, 3, 12, 30));
    });
  });

  group('idempotency + rejection (P1-A)', () {
    test('same file parses to the same ids (upsert, no duplicates)', () {
      final a = parseCompetitorCsv(_cronometer);
      final b = parseCompetitorCsv(_cronometer);
      expect(
        [for (final e in a.entries) e.id],
        [for (final e in b.entries) e.id],
      );
      expect(a.entries.first.id, startsWith('competitor-cronometer-'));
      final mfp = parseCompetitorCsv(_mfp);
      expect(mfp.entries.first.id, startsWith('competitor-mfp-'));
    });

    test('empty and unrecognised files are refused', () {
      expect(
        () => parseCompetitorCsv('  \n'),
        throwsA(
          isA<CompetitorImportException>().having(
            (e) => e.code,
            'code',
            'empty',
          ),
        ),
      );
      expect(
        () => parseCompetitorCsv('Foo,Bar\n1,2\n'),
        throwsA(
          isA<CompetitorImportException>().having(
            (e) => e.code,
            'code',
            'unrecognized',
          ),
        ),
      );
    });

    test('unit conversion: kJ, mg->g, mcg->mg, unknown unit dropped', () {
      final p = parseCompetitorCsv(
        'Day,Group,Food Name,Amount,Energy (kJ),Protein (mg),'
        'Vitamin C (mcg),Sodium (furlongs)\n'
        '2026-12-01,Breakfast,Test,100 g,418.4,10000,60000,5\n',
      );
      final n = p.entries.single.nutriments;
      expect(n.energyKcal100, closeTo(100, 0.001));
      expect(n.proteins100, 10);
      expect(n.vitaminC100, 60);
      expect(n.sodium100, isNull);
      expect(p.droppedColumns, ['Sodium (furlongs)']);
    });

    test('semicolon export with decimal commas', () {
      final p = parseCompetitorCsv(
        'Day;Group;Food Name;Amount;Energy (kcal);Protein (g)\n'
        '2026-12-01;Breakfast;Test;100 g;250,5;12,5\n',
      );
      expect(p.entries.single.nutriments.energyKcal100, 250.5);
      expect(p.entries.single.nutriments.proteins100, 12.5);
    });

    test('meal aliases incl. Chinese and supplement', () {
      expect(competitorMealType('早餐'), IntakeTypeEntity.breakfast);
      expect(competitorMealType('午饭'), IntakeTypeEntity.lunch);
      expect(competitorMealType('晚餐'), IntakeTypeEntity.dinner);
      expect(competitorMealType('加餐'), IntakeTypeEntity.snack);
      expect(competitorMealType('补剂'), IntakeTypeEntity.supplement);
      expect(competitorMealType('營養補充劑'), IntakeTypeEntity.supplement);
      expect(competitorMealType('Desayuno'), IntakeTypeEntity.breakfast);
      expect(competitorMealType('My Supplements'), IntakeTypeEntity.supplement);
      expect(competitorMealType('Uncategorized'), isNull);
    });
  });

  group('import dialog smoke (P1-A)', () {
    testWidgets('renders title, intro and pick button in zh and en', (
      tester,
    ) async {
      for (final (locale, title) in [
        (const Locale('zh'), '导入 Cronometer / MyFitnessPal 数据'),
        (const Locale('en'), 'Import Cronometer / MyFitnessPal data'),
        (const Locale('es'), 'Importar datos de Cronometer / MyFitnessPal'),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            supportedLocales: const [Locale('zh'), Locale('en'), Locale('es')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: const Scaffold(body: CompetitorCsvImportDialog()),
          ),
        );
        expect(find.text(title), findsOneWidget);
        expect(find.byIcon(Icons.folder_open_rounded), findsOneWidget);
      }
    });
  });
}
