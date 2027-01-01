import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/meal_energy_ring.dart';
import 'package:opennutritracker/generated/l10n.dart';

// fix26.76: insights (常用) AppBar title scales instead of
// ellipsizing the long Spanish title; meal-detail energy-ring
// percent-basis note folds behind CaliberFold (legend numbers
// stay visible, original verbatim on tap).
void main() {
  Widget app(Widget home, Locale locale) => MaterialApp(
    locale: locale,
    localizationsDelegates: const [
      S.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ],
    supportedLocales: S.supportedLocales,
    home: home,
  );

  testWidgets('ring percent-basis note folded, legend intact', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        const Scaffold(
          body: MealEnergyRing(
            totalKcal: 200,
            proteinG: 10,
            carbsG: 20,
            fiberG: 2,
            fatG: 5,
            alcoholG: null,
            proteinLabel: 'Protein',
            carbsLabel: 'Carbs',
            fiberLabel: 'Fiber',
            fatLabel: 'Fat',
            alcoholLabel: 'Alcohol',
          ),
        ),
        const Locale('en'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('share of macro energy'), findsNothing);
    expect(find.textContaining('Protein 10'), findsOneWidget);
    final fold = find.byWidgetPredicate(
      (w) =>
          w is Semantics && w.properties.identifier == 'meal-detail-ring-fold',
    );
    expect(fold, findsOneWidget);
    await tester.tap(fold);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('share of macro energy'), findsOneWidget);
  });

  test('insights AppBar title scales, Spanish string verbatim', () {
    // Pumping the real screen needs the full locator/Hive graph;
    // lock the title form at source level (same pattern as the
    // build17 UI source locks), dual-site render checks the rest.
    final source = File(
      'lib/features/insights/insights_screen.dart',
    ).readAsStringSync();
    expect(source, contains('AutoSizeText('));
    expect(source, contains("es: 'Frecuentes · Tendencias · Exportar'"));
    final titleBlock = source.substring(source.indexOf('appBar: AppBar('));
    expect(titleBlock, contains('maxLines: 1'));
    expect(titleBlock, contains('minFontSize: 12'));
  });
}
