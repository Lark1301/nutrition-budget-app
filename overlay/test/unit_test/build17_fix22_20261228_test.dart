// fix22: R038 contribution ranking keeps salt/sodium provenance,
// R042 bare oil names are not drinking water.
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_contribution_sheet.dart';

MealEntity _meal(String name, MealNutrimentsEntity n, {String unit = 'g'}) =>
    MealEntity(
      code: null, name: name, brands: null, url: null,
      mealQuantity: '100', mealUnit: unit, servingQuantity: null,
      servingUnit: null, servingSize: null,
      source: MealSourceEntity.custom, nutriments: n,
    );

IntakeEntity _intake(MealEntity m, {double amount = 100, String unit = 'g'}) =>
    IntakeEntity(
      id: 'x-${m.name}', unit: unit, amount: amount,
      type: IntakeTypeEntity.lunch, meal: m,
      dateTime: DateTime(2026, 12, 28, 12),
    );

MealNutrimentsEntity _salt(String? basis) => MealNutrimentsEntity(
      energyKcal100: 100, carbohydrates100: null, fat100: null,
      proteins100: null, sugars100: null, saturatedFat100: null,
      fiber100: null, sodium100: 5000, salt100: 10,
      saltSodiumBasis: basis,
    );

void main() {
  test('BUILD stamp fix22', () {
    expect(AppConst.buildTag, '20261227-17.fix22');
  });

  group('R038 ranking provenance', () {
    for (final (basis, note) in [
      (SaltSodium.basisSalt, '按所选盐计'),
      (SaltSodium.basisSodium, '按所选钠计'),
      (null, '尚未选择'),
    ]) {
      test('basis $basis note survives into ranking', () {
        final d = budgetMeasuredDetailsFromIntakes(
          [_intake(_meal('f21salt', _salt(basis)), amount: 10)],
          'sodium', SourceScope.allSources,
        );
        final rows = nutrientContributionRanking(d, null);
        expect(rows.single.basisLabel, contains('盐/钠标签不一致'));
        expect(rows.single.basisLabel, contains('盐原值'));
        expect(rows.single.basisLabel, contains('钠原值'));
        expect(rows.single.basisLabel, contains(note));
      });
    }
    test('chosen salt 10g counts 400mg', () {
      final d = budgetMeasuredDetailsFromIntakes(
        [_intake(_meal('f21salt', _salt(SaltSodium.basisSalt)), amount: 10)],
        'sodium', SourceScope.allSources,
      );
      expect(d.details.single.value, closeTo(400, 0.001));
    });
  });

  group('R042 bare oil names', () {
    test('oil variants ratio 0, sauces/veg not oil', () {
      for (final n in ['油', 'f21油', '黄油', 'butter', 'mantequilla', 'oil', '食用油 10ml']) {
        expect(beverageWaterRatio(n), 0, reason: n);
      }
      expect(beverageWaterRatio('酱油'), isNot(0));
      expect(beverageWaterRatio('牛油果'), isNot(0));
      expect(beverageWaterRatio('矿泉水'), 1);
    });
    test('10ml bare oil adds no drinking volume or water', () {
      final oil = _intake(
        _meal('油', MealNutrimentsEntity(
          energyKcal100: 900, carbohydrates100: null, fat100: 100,
          proteins100: null, sugars100: null, saturatedFat100: null,
          fiber100: null,
        ), unit: 'ml'),
        amount: 10, unit: 'ml',
      );
      final t = beverageWaterTotals([oil]);
      expect(t.liquidVolumeMl, 0);
      expect(t.waterContentMl, 0);
      expect(mealLiquidWaterMl([oil]), 0);
    });
  });
}
