import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_groups_form.dart';
import 'package:opennutritracker/generated/l10n.dart';

// fix26.75: add-food form estimate instruction folds behind the
// shared CaliberFold (default hidden, original verbatim on tap);
// group tiles stay (macro expanded, filled counts visible).
void main() {
  testWidgets('estimate instruction folded, groups intact', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controllers = createNutrientControllers(null);
    addTearDown(() => disposeNutrientControllers(controllers));
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: S.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: NutrientGroupsForm(controllers: controllers),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('never enter the judgement'), findsNothing);
    expect(find.text('Macros & energy'), findsOneWidget);
    final fold = find.byWidgetPredicate(
      (w) =>
          w is Semantics &&
          w.properties.identifier == 'addfood-estimate-fold',
    );
    expect(fold, findsOneWidget);
    await tester.tap(fold);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('never enter the judgement'), findsOneWidget);
  });
}
