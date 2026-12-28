// fix26.2 P0-02 only: paste "<1" full chain, drained numeric
// rescale by ratio factor, unknown-list wording vs explicit 0.
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/drained_basis_selector.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_groups_form.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';

MealEntity _meal({Map<String, double>? extra}) => MealEntity(
  code: 'qa-p002-2',
  name: '金枪鱼罐头（水浸）',
  url: null,
  mealQuantity: '100',
  mealUnit: 'g',
  servingQuantity: 100,
  servingUnit: 'g',
  servingSize: '100g',
  nutriments: MealNutrimentsEntity(
    energyKcal100: 100,
    carbohydrates100: 0,
    fat100: 10,
    proteins100: 20,
    sugars100: 0,
    saturatedFat100: 2,
    fiber100: 0,
    sodium100: 350,
    extraNutrients100: extra,
  ),
  source: MealSourceEntity.custom,
);

IntakeEntity _intake(String name, Map<String, double>? extra) => IntakeEntity(
  id: name,
  unit: 'g',
  amount: 100,
  type: IntakeTypeEntity.breakfast,
  meal: MealEntity(
    code: null,
    name: name,
    url: null,
    mealQuantity: null,
    mealUnit: 'g',
    servingQuantity: null,
    servingUnit: 'g',
    servingSize: null,
    nutriments: MealNutrimentsEntity.empty().copyWith(extraNutrients100: extra),
    source: MealSourceEntity.custom,
  ),
  dateTime: DateTime(2026, 12, 28),
);

void main() {
  test('BUILD stamp fix26.2', () {
    expect(AppConst.buildTag, '20261227-17.fix26.2');
  });

  test(
    '1 paste cadmium:"<1" confirmation form keeps <, save interval, round-trip',
    () {
      final parsed = parseNutritionLabelPaste(
        '{"name":"QA镉罐头","kcal":100,"protein":20,"carbs":0,"fat":0,'
        '"cadmium":"<1"}',
      );
      final merged = parsed.toNutriments();
      expect(merged.extraNutrients100?['cadmium'], 1);
      expect(merged.extraNutrients100?['lod:cadmium'], 1);
      expect(merged.extraNutrients100?['lodOpen:cadmium'], 1);
      // Confirmation form backfill must show "<1", not bare 1.
      final controllers = createNutrientControllers(null);
      addTearDown(() => disposeNutrientControllers(controllers));
      fillNutrientControllers(controllers, merged);
      expect(controllers['cadmium']!.text, '<1.0');
      // Save read-back keeps the interval (detectionLimitParse chain).
      final values = readNutrientControllers(controllers);
      final saved = nutrimentsFromNutrientValues(values, base: merged);
      expect(saved.extraNutrients100?['cadmium'], 1);
      expect(saved.extraNutrients100?['lod:cadmium'], 1);
      expect(saved.extraNutrients100?['lodOpen:cadmium'], 1);
      // Reopen round-trip still "<1".
      fillNutrientControllers(controllers, saved);
      expect(controllers['cadmium']!.text, '<1.0');
    },
  );

  test('2 drained switch rescales numerics by ratio factor and persists', () {
    // Label per 100g total; drained ratio 70g/100g.
    final total = _meal(extra: const {'drainedBasis': 0, 'cadmium': 0.7});
    final drained = applyDrainedBasis(total, 'drained', drainedRatio: 70);
    // factor 100/70: protein 20 -> 28.571..., energy 100 -> 142.857
    expect(drained.nutriments.proteins100, closeTo(20 * 100 / 70, 1e-9));
    expect(drained.nutriments.energyKcal100, closeTo(100 * 100 / 70, 1e-9));
    expect(drained.nutriments.sodium100, closeTo(350 * 100 / 70, 1e-9));
    expect(
      drained.nutriments.extraNutrients100?['cadmium'],
      closeTo(1.0, 1e-9),
    );
    expect(drained.nutriments.extraNutrients100?['drainedBasis'], 1);
    expect(drained.nutriments.extraNutrients100?['drainedRatio'], 70);
    // Persisted round-trip keeps basis+ratio+scaled values.
    final restored = MealNutrimentsEntity.extraNutrientsFromJson(
      drained.nutriments.extraNutrientsToJson(),
    );
    expect(drainedBasisPickFor(restored, drained.name ?? ''), 'drained');
    expect(restored?['drainedRatio'], 70);
    // Switching back with stored ratio restores original numerics.
    final back = applyDrainedBasis(drained, 'total');
    expect(back.nutriments.proteins100, closeTo(20, 1e-9));
    expect(back.nutriments.energyKcal100, closeTo(100, 1e-9));
    expect(back.nutriments.extraNutrients100?['drainedBasis'], 0);
    // Same-basis re-pick must not rescale again.
    final again = applyDrainedBasis(drained, 'drained');
    expect(again.nutriments.proteins100, closeTo(20 * 100 / 70, 1e-9));
  });

  test('3 unknown list wording distinguishes unknown from explicit 0', () {
    final missing = budgetMissingDetailsFromIntakes(
      [
        _intake('未知镉食物', null),
        _intake('明确零镉食物', const {'cadmium': 0}),
      ],
      'cadmium',
      SourceScope.allSources,
    );
    expect(missing.length, 1);
    expect(missing.single, contains('未知镉食物'));
    final label = budgetMissingDetailLabelZh(missing.single, '镉');
    expect(label, contains('未知'));
    expect(label, contains('不按0'));
    expect(label, contains('明确0'));
  });
}
