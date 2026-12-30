// fix26.47 (row27 S10-5 four-language mixing): arb parity for the
// shipped languages and Spanish rendering of the surfaces that were
// zh/en-only (feedback/FAQ, disclaimer consent).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/presentation/disclaimer_consent_screen.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/feedback_screen.dart';
import 'package:opennutritracker/generated/l10n.dart';

Map<String, dynamic> _arb(String name) {
  final raw = File('lib/l10n/$name').readAsStringSync();
  final decoded = jsonDecode(raw) as Map<String, dynamic>;
  return {
    for (final e in decoded.entries)
      if (!e.key.startsWith('@')) e.key: e.value,
  };
}

Widget _wrap(Locale locale, Widget child) => MaterialApp(
  locale: locale,
  supportedLocales: const [Locale('en'), Locale('es'), Locale('zh')],
  localizationsDelegates: const [
    S.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: child,
);

void main() {
  group('fix26.47 arb parity (shipped zh/hant/es/en)', () {
    final en = _arb('intl_en.arb');
    for (final file in ['intl_zh.arb', 'intl_zh_TW.arb', 'intl_es.arb']) {
      test('$file covers every en key, no empty values', () {
        final arb = _arb(file);
        final missing = en.keys.where((k) => !arb.containsKey(k)).toList();
        expect(missing, isEmpty, reason: '$file missing: $missing');
        final empty = arb.entries
            .where(
              (e) => e.value is String && (e.value as String).trim().isEmpty,
            )
            .map((e) => e.key)
            .toList();
        expect(empty, isEmpty, reason: '$file empty: $empty');
      });
    }

    test('es values are not the English fallback for translated keys', () {
      final es = _arb('intl_es.arb');
      // Keys that were missing from es and rendered English on screen.
      for (final key in [
        'favouritesLabel',
        'trendsEnergyCompositionLabel',
        'addMealSnapMealLabel',
        'supplementLabel',
        'quickAddAmountLabel',
      ]) {
        expect(es[key], isNot(en[key]), reason: '$key still English in es');
      }
    });
  });

  testWidgets('feedback screen renders Spanish, not English', (tester) async {
    await tester.pumpWidget(
      _wrap(const Locale('es'), const FeedbackScreen(fromPage: 'Ajustes')),
    );
    await tester.pump();
    // Let the PackageInfo 3s timeout timer expire.
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Comentarios y ayuda'), findsOneWidget);
    expect(find.text('Feedback & help'), findsNothing);
    expect(find.text('Preguntas frecuentes'), findsOneWidget);
  });

  testWidgets('disclaimer consent renders Spanish, not English', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const Locale('es'),
        const DisclaimerConsentScreen(nextRoute: '/main'),
      ),
    );
    await tester.pump();
    expect(find.text('Antes de empezar'), findsOneWidget);
    expect(find.text('Before you start'), findsNothing);
    expect(find.text('Aceptar y continuar'), findsOneWidget);
  });

  test('feedback mailto carries Spanish category labels', () {
    final uri = buildFeedbackMailto(
      category: FeedbackCategory.bug,
      message: 'hola',
      appVersion: 'BUILD x',
      fromPage: 'Ajustes',
      locale: const Locale('es'),
    );
    final decoded = Uri.decodeFull(uri.toString());
    expect(decoded, contains('comentarios'));
    expect(decoded, contains('Categoría'));
  });
}
