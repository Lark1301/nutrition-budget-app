import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/calc/precision_display.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/core/utils/calc/food_library.dart';

void main() {
  test('rounded difference matches diary/guard (3300.6-2720.4=581)', () {
    expect(roundedDisplayDifference(3300.6, 2720.4), 581);
    expect(roundedDisplayDifference(3301, 2720), 581);
  });
  test('rounded parts sum to rounded total', () {
    final p = roundedDisplayParts([0.4, 0.4]);
    expect(p.fold<int>(0, (a, b) => a + b), 1);
    expect(roundedDisplayParts([2720.4, 0.4]).fold<int>(0, (a, b) => a + b),
        (2720.4 + 0.4).round());
  });
  test('macro grams round not truncate', () {
    expect(macroGramDisplay(99.9), 100);
    expect(macroGramDisplay(100.9), 101);
  });
  test('share percents sum 100', () {
    expect(sharePercents([1, 1, 1]).fold<int>(0, (a, b) => a + b), 100);
    expect(sharePercents([0, 0, 0]), [0, 0, 0]);
  });
  test('local library carries dual-source traceability (fix26.82)', () {
    final e = foodLibraryPhaseA.firstWhere((x) => x.nameEs.contains('arroz de grano largo'));
    final m = mealFromFoodLibraryEntry(e);
    // fix26.83: Ciqual-matched entries carry the dual-source code.
    expect(m.backendSource, 'local_library_ciqual');
    // Brands name the Ciqual match; USDA description stays on the
    // entry for the nutrients Ciqual does not report.
    expect(m.brands, contains('Ciqual 2025 #${e.ciqualCode}'));
    expect(m.brands, contains('USDA'));
    expect(e.usdaDescription, isNotEmpty);
    expect(m.nutriments.energyKcal100, e.nutrientsPer100g['energy']);
  });
  test('attribution lines cover OFF ODbL USDA CC0 BLS CC BY, CIQUAL claimed (fix26.82)', () {
    final s = foodDataAttributionLines.join('\n');
    expect(s, contains('Open Food Facts'));
    expect(s, contains('ODbL'));
    expect(s, contains('SR Legacy 2018-04'));
    expect(s, contains('CC0'));
    expect(s, contains('CC BY 4.0'));
    expect(s, contains('Ciqual'));
    expect(s, contains('ANSES Ciqual 2025'));
    expect(s, contains('Etalab 2.0'));
  });
  test('BUILD three places fix26.51', () {
    for (final f in [
      'lib/core/utils/app_const.dart',
      'lib/features/diary/presentation/widgets/panel_compute_cache.dart',
      'web/index.html',
    ]) {
      expect(File(f).readAsStringSync(), contains('20261227-17.fix26.51'), reason: f);
    }
  });
}
