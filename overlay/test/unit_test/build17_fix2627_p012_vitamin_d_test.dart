// fix26.27 row12 P1-A18 vitamin D: total + D2/D3 split same record
// must count once. Canonical storage: vitaminD100 = unspecified
// remainder; judgement = remainder + D2 + D3 (EFSA equal). Declared
// totals arriving via paste/import normalize to the remainder.
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_groups_form.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';

IntakeEntity _intake(MealNutrimentsEntity n, {double amount = 100}) =>
    IntakeEntity(
      id: 'd$amount',
      unit: 'g',
      amount: amount,
      type: IntakeTypeEntity.supplement,
      dateTime: DateTime(2026, 12, 29, 12),
      meal: MealEntity(
        code: null,
        name: '维D补剂',
        brands: null,
        url: null,
        mealQuantity: '100',
        mealUnit: 'g',
        servingQuantity: null,
        servingUnit: null,
        servingSize: null,
        source: MealSourceEntity.custom,
        nutriments: n,
      ),
    );

MealNutrimentsEntity _n({double? total, Map<String, double>? extra}) =>
    MealNutrimentsEntity(
      energyKcal100: 100,
      carbohydrates100: 10,
      fat100: 1,
      proteins100: 5,
      sugars100: 1,
      saturatedFat100: 0.5,
      fiber100: 1,
      vitaminD100: total,
      extraNutrients100: extra,
    );

void main() {
  test('remainder + D2 + D3 judged once at EFSA-equal sum', () {
    // Stored remainder 10 + D2 20 + D3 30 = 60 (build15 lock).
    final intake = _intake(_n(total: 10, extra: {'vitaminD2': 20, 'vitaminD3': 30}));
    expect(budgetRecordFromIntake(intake).amounts['vitaminD'], 60);
    final split = vitaminSplitTotals([intake]);
    expect(split.d2Ug, 20);
    expect(split.d3Ug, 30);
    expect(split.dUnspecifiedUg, 10);
    expect(split.dTotalEfsaUg, 60);
    // ignore: deprecated_member_use_from_same_package
    expect(split.potencyEstimateUg, 60);
    expect(vitaminD2PotencyNoteZh, contains('0.55'));
  });

  test('paste declared total containing split does not double-count', () {
    // Label: total D 60 µg of which D2 20 + D3 30 (remainder 10).
    final parsed = parseNutritionLabelPaste(
      '{"name":"QA-D","energyKcal":100,"vitaminDUg":60,'
      '"vitaminD2Ug":20,"vitaminD3Ug":30}',
    );
    final n = parsed.toNutriments();
    expect(n.vitaminD100, 10);
    final intake = _intake(n);
    expect(budgetRecordFromIntake(intake).amounts['vitaminD'], 60);
    expect(vitaminSplitTotals([intake]).dTotalEfsaUg, 60);
    // Form reopen shows parent total 60, resave keeps remainder 10.
    final controllers = createNutrientControllers(n);
    addTearDown(() => disposeNutrientControllers(controllers));
    expect(controllers['vitaminD']!.text, '60.0');
    final rebuilt = nutrimentsFromNutrientValues(
      readNutrientControllers(controllers),
    );
    expect(rebuilt.vitaminD100, 10);
    expect(rebuilt.extraNutrients100?['vitaminD2'], 20);
    expect(rebuilt.extraNutrients100?['vitaminD3'], 30);
  });

  test('paste total equal to split stores no remainder', () {
    final parsed = parseNutritionLabelPaste(
      '{"name":"QA-D2","energyKcal":100,"vitaminDUg":50,'
      '"vitaminD2Ug":20,"vitaminD3Ug":30}',
    );
    final n = parsed.toNutriments();
    expect(n.vitaminD100, isNull);
    expect(
      budgetRecordFromIntake(_intake(n)).amounts['vitaminD'],
      50,
    );
  });

  test('IU conversion 40 IU = 1 µg for total/D2/D3', () {
    for (final id in ['vitaminD', 'vitaminD2', 'vitaminD3']) {
      expect(nutrientEntryToCanonical(id, 4000, 'IU', 'µg'), 100);
      expect(nutrientEntryToCanonical(id, 400, 'IU', 'µg'), 10);
    }
    final parsed = parseNutritionLabelPaste(
      '维生素D3 1000 IU\n能量 100 kcal',
    );
    expect(parsed.extraNutrients100['vitaminD3'], 25);
  });

  test('split only and total only both count once', () {
    expect(
      budgetRecordFromIntake(
        _intake(_n(extra: {'vitaminD3': 25})),
      ).amounts['vitaminD'],
      25,
    );
    expect(
      budgetRecordFromIntake(_intake(_n(total: 25))).amounts['vitaminD'],
      25,
    );
  });
}
