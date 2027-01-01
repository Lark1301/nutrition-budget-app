import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/features/onboarding/presentation/onboarding_intro_page_body.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:package_info_plus/package_info_plus.dart';

// fix26.77: onboarding intro background prose (app description +
// why-we-ask/stored-on-device) folds behind CaliberFold, original
// verbatim on tap; policy/data checkboxes and demo disclaimer
// stay visible (legal/U3 surface untouched).
void main() {
  setUpAll(() {
    PackageInfo.setMockInitialValues(
      appName: 'NutriTier',
      packageName: 'io.github.lark1301.nutritier',
      version: '2.7.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  testWidgets('intro prose folded, consent surface visible', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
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
          body: OnboardingIntroPageBody(setPageContent: (_, _) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('free and open-source'), findsNothing);
    expect(find.textContaining('stored securely on your device'), findsNothing);
    // Consent + demo disclaimer remain visible without any tap.
    expect(find.byType(Checkbox), findsNWidgets(2));
    expect(find.textContaining('fictional sample data'), findsOneWidget);
    final fold = find.byWidgetPredicate(
      (w) =>
          w is Semantics && w.properties.identifier == 'onboarding-intro-fold',
    );
    expect(fold, findsOneWidget);
    await tester.tap(fold);
    await tester.pumpAndSettle();
    expect(find.textContaining('free and open-source'), findsOneWidget);
    expect(find.textContaining('stored securely on your device'), findsOneWidget);
  });

  test('limiting sentences stay unfolded at source level', () {
    // Choice-informing / judgment-limiting prose must not fold:
    // activity descriptions, non-binary baseline note, goal
    // suggestion basis, healthy-range citation.
    final activity = File(
      'lib/features/onboarding/presentation/widgets/onboarding_activity_page_body.dart',
    ).readAsStringSync();
    expect(activity, isNot(contains('CaliberFold')));
    final about = File(
      'lib/features/onboarding/presentation/widgets/onboarding_about_you_page_body.dart',
    ).readAsStringSync();
    expect(about, contains('onboardingNonBinaryDisclaimer'));
    expect(about, isNot(contains('CaliberFold')));
    final overview = File(
      'lib/features/onboarding/presentation/widgets/onboarding_overview_page_body.dart',
    ).readAsStringSync();
    expect(overview, contains('onboarding-overview-macros-fold'));
    expect(overview, contains('onboardingMacrosChangeLaterHint'));
  });
}
