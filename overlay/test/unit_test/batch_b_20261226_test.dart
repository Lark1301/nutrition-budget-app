import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/body_weight_unit_entity.dart';
import 'package:opennutritracker/core/presentation/disclaimer_consent_screen.dart';
import 'package:opennutritracker/core/presentation/widgets/bubble_guide.dart';
import 'package:opennutritracker/core/utils/calc/unit_calc.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/profile_wheel_pickers.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/set_height_dialog.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/set_weight_dialog.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/feedback_screen.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(Widget home, {Map<String, WidgetBuilder> routes = const {}}) {
  return MaterialApp(
    locale: const Locale('zh'),
    localizationsDelegates: const [
      S.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ],
    supportedLocales: S.supportedLocales,
    routes: routes,
    home: home,
  );
}

void main() {
  group('disclaimer consent decision', () {
    test('brand-new user without consent sees the screen', () {
      expect(
        resolveDisclaimerConsent(stored: null, userInitialized: false),
        DisclaimerConsentDecision.show,
      );
      expect(
        resolveDisclaimerConsent(stored: false, userInitialized: false),
        DisclaimerConsentDecision.show,
      );
    });

    test('already agreed never shows again', () {
      expect(
        resolveDisclaimerConsent(stored: true, userInitialized: false),
        DisclaimerConsentDecision.pass,
      );
    });

    test('existing user is not interrupted, flag seeded', () {
      expect(
        resolveDisclaimerConsent(stored: null, userInitialized: true),
        DisclaimerConsentDecision.passAndMark,
      );
    });

    test('read failure fails open (no blocked launch)', () {
      expect(
        resolveDisclaimerConsent(
          stored: null,
          userInitialized: false,
          readFailed: true,
        ),
        DisclaimerConsentDecision.pass,
      );
    });
  });

  group('bubble guide decision (merged with legacy light guide)', () {
    test('only brand-new, no records, neither guide seen', () {
      expect(
        shouldShowBubbleGuide(
          bubbleSeen: false,
          legacySeen: false,
          hasRecords: false,
        ),
        isTrue,
      );
      expect(
        shouldShowBubbleGuide(
          bubbleSeen: true,
          legacySeen: false,
          hasRecords: false,
        ),
        isFalse,
      );
      // Legacy light guide seen = already guided, no double popup.
      expect(
        shouldShowBubbleGuide(
          bubbleSeen: false,
          legacySeen: true,
          hasRecords: false,
        ),
        isFalse,
      );
      expect(
        shouldShowBubbleGuide(
          bubbleSeen: false,
          legacySeen: false,
          hasRecords: true,
        ),
        isFalse,
      );
    });

    test('three steps: add food, budget bars, supplements', () {
      final steps = bubbleGuideSteps();
      expect(steps, hasLength(3));
      expect(steps[0].titleZh, contains('加食物'));
      expect(steps[1].titleZh, contains('守线'));
      expect(steps[2].titleZh, contains('补剂'));
    });
  });

  group('birthday wheels', () {
    test('leap-aware month lengths', () {
      expect(daysInMonth(2024, 2), 29);
      expect(daysInMonth(2025, 2), 28);
      expect(daysInMonth(2025, 4), 30);
    });

    test('day clamps into the month', () {
      expect(birthdayFromWheels(1990, 2, 31), DateTime(1990, 2, 28));
      expect(birthdayFromWheels(1992, 2, 31), DateTime(1992, 2, 29));
    });

    test('too-young birthday clamps to the accepted bound', () {
      final now = DateTime(2026, 12, 26);
      final picked = birthdayFromWheels(2020, 1, 1, now: now);
      // Youngest accepted age is 13 years before today.
      expect(picked, DateTime(2013, 12, 26));
    });
  });

  group('canonical metric storage', () {
    test('inch and lbs conversions round-trip near the metric value', () {
      expect(UnitCalc.inchesToCm(UnitCalc.cmToInches(170)), closeTo(170, 0.01));
      expect(UnitCalc.lbsToKg(UnitCalc.kgToLbs(70)), closeTo(70, 0.1));
    });
  });

  group('feedback mailto + FAQ', () {
    test('mailto carries category, version, page, support address', () {
      final uri = buildFeedbackMailto(
        category: FeedbackCategory.dataError,
        message: '钠含量不对',
        appVersion: '1.0.5+6',
        fromPage: '设置',
        locale: const Locale('zh'),
      );
      expect(uri.scheme, 'mailto');
      expect(uri.path, 'nutritier.support@gmail.com');
      expect(uri.queryParameters['subject'], contains('数据错误'));
      expect(uri.queryParameters['body'], contains('钠含量不对'));
      expect(uri.queryParameters['body'], contains('1.0.5+6'));
      expect(uri.queryParameters['body'], contains('设置'));
    });

    test('five FAQs covering the required questions', () {
      expect(feedbackFaqs, hasLength(5));
      final questions = feedbackFaqs.map((f) => f.questionZh).join();
      expect(questions, contains('条码'));
      expect(questions, contains('估算'));
      expect(questions, contains('守线'));
      expect(questions, contains('空日'));
      expect(questions, contains('换手机'));
      // Blank-value wording explains, never sells.
      final budgetAnswer = feedbackFaqs[2].answerZh;
      expect(budgetAnswer, contains('留空'));
      expect(budgetAnswer, contains('不是功能宣传'));
    });
  });

  group('widgets', () {
    testWidgets('height: toggling cm->inch without scrolling keeps exact cm', (
      tester,
    ) async {
      double? result;
      bool? unitChanged;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showDialog<double>(
                  context: context,
                  builder: (_) => SetHeightDialog(
                    userHeightCm: 170,
                    usesImperialUnits: false,
                    onUnitChanged: (v) => unitChanged = v,
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('英寸'));
      await tester.pumpAndSettle();
      expect(unitChanged, isTrue);
      await tester.tap(find.bySemanticsIdentifier('set-height-ok'));
      await tester.pumpAndSettle();
      // No inch-rounding drift into storage.
      expect(result, 170.0);
    });

    testWidgets('weight: toggling kg->lbs without scrolling keeps exact kg', (
      tester,
    ) async {
      double? result;
      BodyWeightUnit? unitChanged;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showDialog<double>(
                  context: context,
                  builder: (_) => SetWeightDialog(
                    initialKg: 70.3,
                    unit: BodyWeightUnit.kg,
                    onUnitChanged: (v) => unitChanged = v,
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('磅').first);
      await tester.pumpAndSettle();
      expect(unitChanged, BodyWeightUnit.lb);
      await tester.tap(find.bySemanticsIdentifier('set-weight-ok'));
      await tester.pumpAndSettle();
      expect(result, 70.3);
    });

    testWidgets('consent: agree disabled until checkbox, then enters app', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        _app(
          const DisclaimerConsentScreen(nextRoute: 'next'),
          routes: {'next': (_) => const Scaffold(body: Text('entered'))},
        ),
      );
      await tester.pumpAndSettle();
      final agree = tester.widget<FilledButton>(
        find.descendant(
          of: find.bySemanticsIdentifier('consent-agree'),
          matching: find.byType(FilledButton),
        ),
      );
      expect(agree.onPressed, isNull);
      expect(find.textContaining('不是医疗建议'), findsOneWidget);
      await tester.tap(find.bySemanticsIdentifier('consent-checkbox'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsIdentifier('consent-agree'));
      await tester.pumpAndSettle();
      expect(find.text('entered'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(disclaimerConsentKey), isTrue);
    });

    testWidgets('bubble guide: three steps, skip ends it', (tester) async {
      var done = false;
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: Stack(
              children: [
                Positioned.fill(
                  child: BubbleGuideOverlay(onDone: () => done = true),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('加食物'), findsOneWidget);
      await tester.tap(find.bySemanticsIdentifier('bubble-guide-next'));
      await tester.pumpAndSettle();
      expect(find.text('看守线条'), findsOneWidget);
      await tester.tap(find.bySemanticsIdentifier('bubble-guide-skip'));
      await tester.pumpAndSettle();
      expect(done, isTrue);
    });

    testWidgets('feedback screen shows categories, email, five FAQs', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const FeedbackScreen()));
      await tester.pumpAndSettle();
      // Let the version-load timeout elapse (fake-async timer).
      await tester.pump(const Duration(seconds: 4));
      expect(find.text('功能问题'), findsOneWidget);
      expect(find.text('数据错误'), findsOneWidget);
      expect(
        find.textContaining('nutritier.support@gmail.com'),
        findsOneWidget,
      );
      expect(find.textContaining('条码扫不到'), findsOneWidget);
      // Last FAQ starts below the fold; drag the list up to it.
      await tester.drag(find.byType(ListView), const Offset(0, -700));
      await tester.pumpAndSettle();
      expect(find.text('换手机了，数据怎么搬？'), findsWidgets);
    });
  });
}
