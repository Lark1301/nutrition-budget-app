import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/custom_text_input_formatter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_groups_form.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/budget_level_panel.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/daily_nutrient_panel.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_glass_bar.dart';

IntakeEntity _intake(MealNutrimentsEntity n, {String name = 'test'}) =>
    IntakeEntity(
      id: 't1',
      unit: 'g',
      amount: 100,
      type: IntakeTypeEntity.breakfast,
      dateTime: DateTime(2026, 12, 22, 8),
      meal: MealEntity(
        code: null,
        name: name,
        url: null,
        mealQuantity: null,
        mealUnit: 'g',
        servingQuantity: null,
        servingUnit: null,
        servingSize: null,
        source: MealSourceEntity.custom,
        nutriments: n,
      ),
    );

NutrientResult _r({
  String id = 'sodium',
  double total = 0,
  double? lower,
  double? upper = 2000,
  BudgetStatus status = BudgetStatus.over,
  BudgetStrength? upperStrength = BudgetStrength.official,
  UpperLimitKind kind = UpperLimitKind.bounded,
}) => NutrientResult(
  nutrientId: id,
  total: total,
  lowerBudget: lower,
  upperBudget: upper,
  lowerStrength: BudgetStrength.official,
  upperStrength: upperStrength,
  scope: SourceScope.allSources,
  pureUpperLimit: upper != null && lower == null,
  upperLimitKind: kind,
  referencePointBudget: null,
  status: status,
  missingRecords: 0,
  note: null,
);

void main() {
  group('item2 state enum logic (scheme A)', () {
    test('sodium over upper = alarm', () {
      expect(nutrientAlarmState(_r(total: 2660)), NutrientAlarmState.alarm);
    });
    test('alcohol any amount alarms, zero ok', () {
      expect(
        nutrientAlarmState(
          _r(
            id: 'alcohol',
            total: 5,
            upper: null,
            status: BudgetStatus.lowerIsBetter,
          ),
        ),
        NutrientAlarmState.alarm,
      );
      expect(
        nutrientAlarmState(
          _r(
            id: 'alcohol',
            total: 0,
            upper: null,
            status: BudgetStatus.lowerIsBetter,
          ),
        ),
        NutrientAlarmState.ok,
      );
    });
    test('protein soft cap, near limit warning', () {
      expect(
        nutrientAlarmState(
          _r(
            id: 'protein',
            total: 200,
            upper: 116,
            upperStrength: BudgetStrength.reference,
          ),
        ),
        NutrientAlarmState.softCap,
      );
      expect(
        nutrientAlarmState(_r(total: 1900, status: BudgetStatus.warning)),
        NutrientAlarmState.warning,
      );
    });
    test('lower bands carry no signal; B1 ok', () {
      NutrientResult ca(double t) => _r(
        id: 'calcium',
        total: t,
        lower: 1000,
        upper: null,
        status: BudgetStatus.belowTarget,
      );
      expect(nutrientAlarmState(ca(300)), NutrientAlarmState.ok);
      expect(nutrientAlarmState(ca(650)), NutrientAlarmState.ok);
      expect(nutrientAlarmState(ca(1100)), NutrientAlarmState.ok);
      expect(
        nutrientAlarmState(
          _r(
            id: 'vitaminB1',
            total: 5,
            lower: 1.1,
            upper: null,
            status: BudgetStatus.noUpperLimitSafe,
            kind: UpperLimitKind.noUpperLimitSafe,
          ),
        ),
        NutrientAlarmState.ok,
      );
    });
  });

  group('item7 biotin', () {
    test('biotin never counts as missing (library gap)', () {
      final intakes = [
        _intake(
          const MealNutrimentsEntity(
            energyKcal100: 100,
            carbohydrates100: 10,
            fat100: 5,
            proteins100: 5,
            sugars100: 1,
            saturatedFat100: 1,
            fiber100: 1,
          ),
        ),
      ];
      expect(
        budgetMissingDetailsFromIntakes(
          intakes,
          'biotin',
          SourceScope.allSources,
        ),
        isEmpty,
      );
    });
  });

  group('item8 decimals', () {
    test('0.075 accepted with maxDecimals 4', () {
      final formatters = CustomTextInputFormatter.doubleOnly(maxDecimals: 4);
      var value = const TextEditingValue(text: '0.07');
      for (final f in formatters) {
        value = f.formatEditUpdate(
          value,
          const TextEditingValue(text: '0.075'),
        );
      }
      expect(value.text, '0.075');
    });
  });

  group('item9 parent-child no double count', () {
    test('read controllers: vitaminD total 5 with D3 2 stores rest 3', () {
      final controllers = createNutrientControllers(null);
      controllers['vitaminD']!.text = '5';
      controllers['vitaminD3']!.text = '2';
      final values = readNutrientControllers(controllers);
      expect(values['vitaminD'], 3);
      expect(values['vitaminD3'], 2);
      final entity = nutrimentsFromNutrientValues(values);
      expect(entity.vitaminD100, 3);
      expect(entity.extraNutrients100?['vitaminD3'], 2);
      disposeNutrientControllers(controllers);
    });
    test('D3 only: stored total stays null, adapter sums once', () {
      final entity = nutrimentsFromNutrientValues({
        for (final d in nutrientFieldCatalog) d.id: null,
        'vitaminD3': 2.0,
      });
      expect(entity.vitaminD100, isNull);
      final records = budgetRecordsFromIntakes([_intake(entity)]);
      expect(records.first.amounts['vitaminD'], 2);
    });
    test('parent-children map covers D/niacin/salt/vitaminA', () {
      expect(nutrientParentChildren['vitaminD'], ['vitaminD2', 'vitaminD3']);
      expect(nutrientParentChildren['niacinNE'], [
        'nicotinamide',
        'nicotinicAcid',
      ]);
      expect(nutrientParentChildren['salt'], ['sodium']); // GY 2026-12-22 盐父钠子
      expect(nutrientParentChildren['vitaminAPreformed'], ['carotenoids']);
    });
  });

  group('item10 search completeness ranking', () {
    MealEntity meal(String name, MealNutrimentsEntity n) => MealEntity(
      code: null,
      name: name,
      url: null,
      mealQuantity: null,
      mealUnit: 'g',
      servingQuantity: null,
      servingUnit: null,
      servingSize: null,
      source: MealSourceEntity.custom,
      nutriments: n,
    );
    test('most complete first', () {
      final sparse = meal(
        'sparse',
        const MealNutrimentsEntity(
          energyKcal100: 100,
          carbohydrates100: 10,
          fat100: 5,
          proteins100: 5,
          sugars100: null,
          saturatedFat100: null,
          fiber100: null,
        ),
      );
      final full = meal(
        'full',
        const MealNutrimentsEntity(
          energyKcal100: 100,
          carbohydrates100: 10,
          fat100: 5,
          proteins100: 5,
          sugars100: 1,
          saturatedFat100: 1,
          fiber100: 1,
          sodium100: 10,
          calcium100: 20,
          extraNutrients100: {'vitaminK1': 3},
        ),
      );
      final ranked = rankCompleteMealsFirst([sparse, full]);
      expect(ranked.first.name, 'full');
      expect(
        mealNutrientCompleteness(full),
        greaterThan(mealNutrientCompleteness(sparse)),
      );
    });
    test('library egg search returns complete egg first', () {
      final results = searchLocalFoodLibrary('鸡蛋');
      expect(results.first.name, contains('鸡蛋'));
      expect(mealNutrientCompleteness(results.first), greaterThan(20));
    });
  });

  group('item11 import overwrite (fill controllers)', () {
    test('library egg fills dirty Huevos controllers completely', () {
      final controllers = createNutrientControllers(null);
      controllers['fat']!.text = '475.5';
      final egg = searchLocalFoodLibrary('huevo crudo').first;
      fillNutrientControllers(controllers, egg.nutriments);
      expect(double.parse(controllers['fat']!.text), closeTo(9.51, 0.01));
      expect(
        double.parse(controllers['cholesterol']!.text),
        closeTo(372, 0.01),
      );
      disposeNutrientControllers(controllers);
    });
  });

  testWidgets(
    'item1+6 daily panel six defaults + red promoted, alcohol bar exists',
    (tester) async {
      final intake = _intake(
        const MealNutrimentsEntity(
          energyKcal100: 100,
          carbohydrates100: 10,
          fat100: 5,
          proteins100: 5,
          sugars100: 1,
          saturatedFat100: 1,
          fiber100: 1,
          sodium100: 3000,
          extraNutrients100: {'alcohol': 10, 'cholesterol': 100},
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: DailyNutrientPanel(
                intakes: [intake],
                selectedDay: DateTime(2026, 12, 22),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('今日营养素（EFSA）'), findsOneWidget);
      // GY 2026-12-24: no whole-panel collapse. Six defaults show,
      // alarm-red rows (sodium over, alcohol present) are promoted,
      // the rest sit behind 显示更多.
      expect(find.textContaining('酒精'), findsWidgets);
      expect(find.textContaining('显示更多'), findsOneWidget);
      // Glass identity bars exist incl. no-bound alcohol row; fill
      // colour is identity, alarm shows only in the number colour
      // (GY 2026-12-26: bar frame never recolours).
      expect(find.byType(NutrientGlassBar), findsWidgets);
      expect(NutrientGlassBar.height, 12);
      final amountLines = tester
          .widgetList<NutrientAmountLine>(find.byType(NutrientAmountLine))
          .toList();
      expect(
        amountLines.any((l) => l.state == NutrientAlarmState.alarm),
        isTrue,
        reason: 'sodium/alcohol over-limit must carry alarm state',
      );
    },
  );

  testWidgets('item5 budget row details default collapsed', (tester) async {
    final intake = _intake(
      const MealNutrimentsEntity(
        energyKcal100: 200,
        carbohydrates100: 20,
        fat100: 10,
        proteins100: 5,
        sugars100: 2,
        saturatedFat100: 3,
        fiber100: 2,
        sodium100: 3000,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: BudgetLevelPanel(
              intakes: [intake],
              selectedDay: DateTime(2026, 12, 22),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byIcon(Icons.info_outline_rounded), findsWidgets);
    expect(find.textContaining('点按查看实测来源'), findsNothing);
    expect(find.textContaining('超上限'), findsNothing);
  });
}
