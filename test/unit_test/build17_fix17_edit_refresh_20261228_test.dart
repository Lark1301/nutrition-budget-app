// fix17 (P1-A13 edit-refresh rollback): editing a logged
// supplement's B6 11→5 mg saved to storage, but the diary list and
// panels kept the pre-edit intake list, so the day total stayed
// 13.0 mg until an amount edit happened to reload. Root cause was
// the missing reload after the editor returns — the panel cache
// fingerprint already covers nutrient values. These tests pin:
// (1) an edited nutrient/amount/estimated-mark changes the
// fingerprint and forces recompute with the new total, and
// (2) the intake-card edit path reloads diary/home/trends after
// the editor pops (source guard, same style as stamp tests).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/panel_compute_cache.dart';

IntakeEntity _intake({
  String id = 'supp',
  double amount = 100,
  double? b6,
  List<String>? estimated,
}) => IntakeEntity(
  id: id,
  unit: 'g',
  amount: amount,
  type: IntakeTypeEntity.supplement,
  dateTime: DateTime(2026, 12, 28, 8),
  meal: MealEntity(
    code: null,
    name: 'QA B6 supplement',
    url: null,
    mealQuantity: null,
    mealUnit: 'g',
    servingQuantity: null,
    servingUnit: null,
    servingSize: null,
    source: MealSourceEntity.custom,
    nutriments: MealNutrimentsEntity(
      energyKcal100: 0,
      carbohydrates100: null,
      fat100: null,
      proteins100: null,
      sugars100: null,
      saturatedFat100: null,
      fiber100: null,
      vitaminB6100: b6,
      estimatedNutrientIds: estimated,
    ),
  ),
);

double _b6Total(List<IntakeEntity> intakes) => intakes.fold(
  0,
  (sum, i) => sum + (i.meal.nutriments.vitaminB6100 ?? 0) * i.amount / 100,
);

void main() {
  test('BUILD stamp is fix18 (includes fix17+fix16)', () {
    expect(AppConst.buildTag, '20261227-17.fix24');
    expect(panelComputeBuildTag, AppConst.buildTag);
    final index = File('web/index.html').readAsStringSync();
    expect(index, contains("var BUILD = '${AppConst.buildTag}'"));
  });

  group('edited record invalidates the panel cache', () {
    final food = _intake(id: 'food', b6: 2);
    final before = [food, _intake(b6: 11)];
    final afterNutrientEdit = [food, _intake(b6: 5)];

    test('B6 11→5 changes fingerprint; total 13.0→7.0 recomputes', () {
      final memo = PanelComputeMemo<double>();
      String keyFor(List<IntakeEntity> list) => panelComputeKey(
        panel: 'dailyNutrientPanel',
        weekly: false,
        anchor: DateTime(2026, 12, 28),
        records: intakeListFingerprint(list),
      );
      expect(memo.get(keyFor(before), () => _b6Total(before)), 13.0);
      // Same list again: cache hit, no recompute.
      expect(memo.get(keyFor(before), () => _b6Total(before)), 13.0);
      expect(memo.computeCount, 1);
      // Edited snapshot (what a reload delivers): miss + new total.
      expect(
        memo.get(keyFor(afterNutrientEdit), () => _b6Total(afterNutrientEdit)),
        7.0,
      );
      expect(memo.computeCount, 2);
    });

    test('amount edit and estimated-mark edit also miss', () {
      final base = intakeListFingerprint(before);
      expect(
        intakeListFingerprint([food, _intake(b6: 5, amount: 50)]),
        isNot(base),
      );
      expect(
        intakeListFingerprint([
          food,
          _intake(b6: 11, estimated: const ['vitaminB6']),
        ]),
        isNot(base),
      );
    });
  });

  test('intake-card edit reloads diary/home/trends on return', () {
    final source = File(
      'lib/features/home/presentation/widgets/intake_vertical_list.dart',
    ).readAsStringSync();
    final editAt = source.indexOf('onEdit: () async');
    expect(editAt, greaterThanOrEqualTo(0), reason: 'edit awaits editor');
    final after = source.substring(editAt, editAt + 2200);
    expect(after, contains('await Navigator.of(context).pushNamed'));
    expect(after, contains('RefreshCalendarDayEvent'));
    expect(after, contains('LoadDiaryYearEvent'));
    expect(after, contains('updateHomePage'));
    expect(after, contains('RefreshTrendsEvent'));
  });

  test('home amount edit reloads diary surfaces too', () {
    final source = File(
      'lib/features/home/home_page.dart',
    ).readAsStringSync();
    final at = source.indexOf('void onIntakeItemTapped');
    final after = source.substring(at, at + 900);
    expect(after, contains('RefreshCalendarDayEvent'));
    expect(after, contains('LoadDiaryYearEvent'));
  });
}
