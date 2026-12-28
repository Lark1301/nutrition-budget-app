import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/presentation/widgets/edit_dialog.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/quantity_unit_converter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/drained_basis_selector.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_contribution_sheet.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

NutrientResult _r(double total, {BudgetDataState? state}) => NutrientResult(
  nutrientId: 'cadmium',
  total: total,
  lowerBudget: null,
  upperBudget: 150,
  lowerStrength: null,
  upperStrength: null,
  scope: SourceScope.allSources,
  pureUpperLimit: true,
  upperLimitKind: UpperLimitKind.bounded,
  referencePointBudget: null,
  status: BudgetStatus.ok,
  missingRecords: 1,
  note: null,
  validDays: 3,
  recordedDays: 3,
  weeklyCumulative: true,
);

void main() {
  test('BUILD fix26.7', () => expect(AppConst.buildTag, '20261227-17.fix26.7'));

  test('every interval surface uses [measured, measured+width)', () {
    for (final weekly in [false, true]) {
      final h = budgetHeadlineZh(
        _r(6),
        weekly: weekly,
        percentLabelBase: '占上限',
        lodIntervalWidth: 4,
        lodUpperOpen: true,
      );
      expect(h.amountText, contains('[2, 6)µg'), reason: 'weekly=$weekly');
      expect(h.amountText, isNot(contains('已知至少 6')));
      expect(h.amountText, isNot(contains('[0,')));
    }
    final unknown = budgetHeadlineZh(
      _r(4),
      weekly: true,
      percentLabelBase: '占上限',
      lodIntervalWidth: 4,
      lodUpperOpen: true,
    );
    expect(unknown.amountText, contains('[0, 4)µg'));
    expect(unknown.amountText, isNot(contains('已知至少 4')));
  });

  test('contribution LOD row is interval, unknown rows named', () {
    const detail = BudgetEstimateDetail(
      foodName: 'F-cd',
      amountLabel: '100g',
      sourceLabel: '标签实测',
      basisLabel: '每100g <1µg × 100g',
      value: 1,
      lodUpperBound: true,
    );
    final rows = nutrientContributionRanking(
      const BudgetEstimate(1, 1, [detail]),
      null,
    );
    expect(rows.single.valueLabel('µg'), '[0, 1)µg');
    expect(unknownContributionLinesZh(['F-unk 100g'], '镉'), [
      '· F-unk 100g 镉未知（未标注，不按0计；明确0不会列入）',
    ]);
  });

  test('paste net/drained aliases zh/en/es + unknown key named', () {
    for (final json in [
      '{"name":"x","protein":25,"净含量":185,"沥干重":130,"unknownCol123":5}',
      '{"name":"x","protein":25,"netWeight":185,"drainedWeight":130}',
      '{"name":"x","protein":25,"peso neto":185,"peso escurrido":130}',
      '{"name":"x","protein":25,"net_weight_g":185,"drained_weight_g":130}',
    ]) {
      final p = parseNutritionLabelPaste(json);
      expect(p.drainedNetGrams, 185, reason: json);
      expect(p.drainedGrams, 130, reason: json);
      expect(
        drainedRatioFromGrams(p.drainedNetGrams, p.drainedGrams),
        closeTo(70.27027, 1e-4),
      );
    }
    final p = parseNutritionLabelPaste(
      '{"name":"x","protein":25,"unknownCol123":5}',
    );
    expect(p.warnings.join('\n'), contains('unknownCol123'));
    expect(p.warnings.join('\n'), contains('未识别'));
  });

  test('six drained entries source inventory', () {
    final files = {
      'quick':
          'lib/features/add_meal/presentation/widgets/quick_add_bottom_sheet.dart',
      'paste/supplement/manual':
          'lib/features/add_meal/presentation/screens/paste_nutrition_label_screen.dart',
      'detail': 'lib/features/meal_detail/meal_detail_screen.dart',
      'edit-meal': 'lib/features/edit_meal/presentation/edit_meal_screen.dart',
      'diary-edit': 'lib/core/presentation/widgets/edit_dialog.dart',
    };
    for (final e in files.entries) {
      expect(
        File(e.value).readAsStringSync(),
        contains('DrainedBasisSelector('),
        reason: e.key,
      );
    }
  });

  test('imperial switch memory all quantity paths', () {
    for (final unit in ['oz', 'fl.oz']) {
      final m = QuantitySwitchMemory();
      final imperial = m.convert('100', 'g', unit);
      expect(m.convert(imperial!, unit, 'g'), '100');
    }
    // Unedited rounded imperial display snaps to nearest gram only
    // when it is the rounded display of that gram value.
    expect(quantityFromEditedDisplay('3.53', 'oz', originalGrams: 100), 100);
    expect(
      quantityFromEditedDisplay('3.60', 'oz', originalGrams: 100),
      closeTo(102.0582, 1e-4),
    );
  });

  testWidgets('diary edit dialog has drained selector, narrow no overlap', (
    t,
  ) async {
    t.view.physicalSize = const Size(320, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final meal = MealEntity(
      code: 'x',
      name: '盐水豆',
      mealQuantity: '100',
      mealUnit: 'g',
      url: null,
      servingQuantity: 100,
      servingUnit: 'g',
      servingSize: '100g',
      nutriments: MealNutrimentsEntity(
        energyKcal100: 200,
        carbohydrates100: 0,
        fat100: 10,
        proteins100: 25,
        sugars100: 0,
        saturatedFat100: 0,
        fiber100: 0,
        sodium100: 700,
        extraNutrients100: const {
          'drainedBasis': 1,
          'drainedRatio': 70,
          'drainedNetGrams': 185,
          'drainedGrams': 130,
        },
      ),
      source: MealSourceEntity.custom,
    );
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.supportedLocales,
        home: Scaffold(
          body: EditDialog(
            intakeEntity: IntakeEntity(
              id: '1',
              unit: 'g',
              amount: 100,
              type: IntakeTypeEntity.lunch,
              meal: meal,
              dateTime: DateTime(2027, 1, 24),
            ),
            usesImperialUnits: true,
          ),
        ),
      ),
    );
    await t.pump();
    expect(find.bySemanticsLabel('净含量 g'), findsOneWidget);
    expect(find.textContaining('70.3'), findsWidgets);
    expect(t.takeException(), isNull);
  });

  testWidgets('selector syncs pasted grams and narrow layout', (t) async {
    t.view.physicalSize = const Size(320, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Widget w(double? n, double? d) => MaterialApp(
      home: Scaffold(
        body: DrainedBasisSelector(
          name: '盐水金枪鱼罐头',
          pick: 'drained',
          onChanged: (_) {},
          drainedRatio: null,
          onRatioChanged: (_) {},
          drainedNetGrams: n,
          drainedGrams: d,
          onGramsChanged: (_, _) {},
        ),
      ),
    );
    await t.pumpWidget(w(null, null));
    await t.pumpWidget(w(185, 130));
    await t.pump();
    expect(find.text('185'), findsOneWidget);
    expect(find.text('130'), findsOneWidget);
    expect(find.textContaining('70.3'), findsWidgets);
    expect(t.takeException(), isNull);
  });
}
