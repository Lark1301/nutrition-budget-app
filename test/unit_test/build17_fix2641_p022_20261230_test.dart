import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/energy_unit_provider.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/budget_levels/budget_summary_cards.dart';
import 'package:opennutritracker/features/insights/borrowed_logic.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/meal_energy_ring.dart';
import 'package:provider/provider.dart';

IntakeEntity _intake(
  DateTime d, {
  double energy = 100,
  bool estimated = false,
}) => IntakeEntity(
  id: 'qa${d.toIso8601String()}',
  unit: 'g',
  amount: 100,
  type: IntakeTypeEntity.breakfast,
  dateTime: d,
  meal: MealEntity(
    code: null,
    name: 'QA2641',
    url: null,
    mealQuantity: '100',
    mealUnit: 'g',
    servingQuantity: 100,
    servingUnit: 'g',
    servingSize: '',
    nutriments: MealNutrimentsEntity(
      energyKcal100: energy,
      carbohydrates100: 10,
      fat100: 5,
      proteins100: 8,
      sugars100: null,
      saturatedFat100: null,
      fiber100: null,
      estimatedNutrientIds: estimated ? const ['energy'] : null,
    ),
    source: MealSourceEntity.custom,
  ),
);

Widget _ring(bool kj) => ChangeNotifierProvider(
  key: ValueKey(kj),
  create: (_) => EnergyUnitProvider(usesKilojoules: kj),
  child: const MaterialApp(
    home: Scaffold(
      body: MealEnergyRing(
        totalKcal: 100,
        proteinG: 10,
        carbsG: 10,
        fiberG: 0,
        fatG: 5,
        alcoholG: null,
        proteinLabel: '蛋白质',
        carbsLabel: '碳水',
        fiberLabel: '纤维',
        fatLabel: '脂肪',
        alcoholLabel: '酒精',
      ),
    ),
  ),
);

void main() {
  testWidgets('meal energy ring centre follows kJ display unit', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_ring(true));
    expect(find.text('418'), findsOneWidget);
    expect(find.text('kJ'), findsOneWidget);
    expect(find.text('100'), findsNothing);
    await tester.pumpWidget(_ring(false));
    expect(find.text('100'), findsOneWidget);
    expect(find.text('kcal'), findsOneWidget);
  });

  test('insights trend display converts energy only, units explicit', () {
    expect(trendDisplayValue(100, 'energy', useKj: true), closeTo(418.4, 1e-9));
    expect(trendDisplayUnit('energy', useKj: true), 'kJ');
    expect(trendDisplayValue(100, 'energy', useKj: false), 100);
    expect(trendDisplayUnit('energy', useKj: false), 'kcal');
    expect(trendDisplayValue(50, 'protein', useKj: true), 50);
    expect(trendDisplayUnit('protein', useKj: true), 'g');
    expect(trendDisplayUnit('sodium', useKj: true), 'mg');
  });

  test('insights CSV energy column labelled canonical kcal', () {
    final csv = intakesToCsv([
      _intake(DateTime(2026, 12, 29, 8)),
      _intake(DateTime(2026, 12, 29, 9), estimated: true),
    ]);
    final lines = csv.split('\n');
    final header = lines.first.split(',');
    expect(header, contains('energy_kcal'));
    expect(header, isNot(contains('energy')));
    expect(lines[1].split(',')[header.indexOf('energy_kcal')], '100.00');
    expect(lines[2], contains('energy_kcal=100.00'));
  });

  test('weekly energy summary buckets by logical day', () {
    // 02:00 on the 29th belongs to logical 28th under a 04:00 start;
    // anchor is the logical 28th, so it is inside the window and the
    // highest day reads 28th, not 29th.
    final s = weeklyEnergySummaryFromIntakes(
      [_intake(DateTime(2026, 12, 29, 2))],
      DateTime(2026, 12, 28),
      dayStartOffsetMinutes: 240,
    );
    expect(s.coveredDays, 1);
    expect(s.highestDay, DateTime(2026, 12, 28));
    expect(s.dailyAverageKcal, 100);
    // kJ text conversion unchanged.
    expect(
      weeklyEnergySummaryText(const Locale('zh'), s, useKj: true),
      contains('418 kJ'),
    );
  });

  test('BUILD fix26.41 three places', () {
    for (final p in [
      'lib/core/utils/app_const.dart',
      'lib/features/diary/presentation/widgets/panel_compute_cache.dart',
      'web/index.html',
    ]) {
      expect(File(p).readAsStringSync(), contains('20261227-17.fix26.41'));
    }
  });
}
