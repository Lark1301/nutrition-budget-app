import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/calc/fix23_rules.dart';

void main() {
  final entries = [(date: DateTime(2026, 12, 29), kg: 70.0)];

  String label(String code) => resolveLockedWeight(
    entries: entries,
    day: DateTime(2026, 12, 30),
    profileKg: 80,
    today: DateTime(2026, 12, 30),
    languageCode: code,
  ).$2;

  test('full locale strings resolve to their language, not fallback', () {
    // Pages fix26.49: Traditional UI showed the Spanish weight line.
    // Callers pass Locale.toString() forms; every shipped form must
    // land on its own language.
    for (final code in ['zh_Hant', 'zh_Hant_TW', 'zh_TW', 'zh-Hant', 'zh_HK']) {
      expect(label(code), contains('體重 70.0kg'), reason: code);
      expect(label(code), isNot(contains('Peso')), reason: code);
    }
    expect(label('es_ES'), contains('Peso 70.0 kg'));
    expect(label('en_US'), contains('Weight 70.0 kg'));
    expect(label('zh_CN'), contains('体重 70.0kg'));
    expect(label('zh'), contains('体重 70.0kg'));
  });

  test('panels reload async labels when locale changes', () {
    // The weight label is baked into the panels' cached future;
    // switching language must invalidate it, else the previous
    // language's line survives under the new UI language.
    for (final path in [
      'lib/features/diary/presentation/widgets/budget_level_panel.dart',
      'lib/features/diary/presentation/widgets/daily_nutrient_panel.dart',
    ]) {
      final src = File(path).readAsStringSync();
      expect(src, contains('_loadedLocale'), reason: path);
      expect(src, contains('locale != _loadedLocale'), reason: path);
    }
  });

  test('BUILD three places fix26.50', () {
    for (final path in [
      'lib/core/utils/app_const.dart',
      'lib/features/diary/presentation/widgets/panel_compute_cache.dart',
      'web/index.html',
    ]) {
      expect(
        File(path).readAsStringSync(),
        contains('20261227-17.fix26.50'),
        reason: path,
      );
    }
  });
}
