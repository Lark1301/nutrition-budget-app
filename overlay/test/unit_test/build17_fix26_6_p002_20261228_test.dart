import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/fix23_rules.dart';
import 'package:opennutritracker/core/utils/calc/quantity_unit_converter.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/drained_basis_selector.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_glass_bar.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';

NutrientResult _r(double total, {int missing = 1}) => NutrientResult(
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
  missingRecords: missing,
  note: null,
  validDays: 3,
  recordedDays: 3,
  weeklyCumulative: true,
);

void main() {
  test('BUILD fix26.6', () => expect(AppConst.buildTag, '20261227-17.fix26.6'));

  test('interval semantics pure measured / pure LOD / mixed', () {
    expect(lodTotalIntervalText(4, 0, 'µg'), '4µg');
    expect(lodTotalIntervalText(0, 2, 'µg', upperOpen: true), '[0, 2)µg');
    expect(lodTotalIntervalText(4, 2, 'µg', upperOpen: true), '[4, 6)µg');
    final mixed = budgetHeadlineZh(
      _r(6),
      weekly: true,
      percentLabelBase: '占上限',
      lodIntervalWidth: 2,
      lodUpperOpen: true,
    );
    expect(mixed.amountText, contains('[4, 6)µg'));
    expect(mixed.amountText, isNot(contains('已知至少 6')));
    expect(mixed.amountText, isNot(contains('[0,')));
    final pure = budgetHeadlineZh(
      _r(2),
      weekly: true,
      percentLabelBase: '占上限',
      lodIntervalWidth: 2,
      lodUpperOpen: true,
    );
    expect(pure.amountText, contains('[0, 2)µg'));
    expect(pure.amountText, isNot(contains('已知至少 2')));
  });

  test('quantity unit switch roundtrip no drift 100g', () {
    final m = QuantitySwitchMemory();
    final oz = m.convert('100', 'g', 'oz');
    expect(oz, '3.53');
    expect(m.convert(oz!, 'oz', 'g'), '100');
    // Edited oz value converts for real, no snap-back.
    expect(m.convert('4', 'oz', 'g'), '113.398');
  });

  test('drained grams ratio + protein basis roundtrip', () {
    expect(drainedRatioFromGrams(185, 130), closeTo(70.27027, 1e-4));
    expect(drainedRatioFromGrams(null, 130), isNull);
    expect(drainedRatioFromGrams(185, null), isNull);
    expect(drainedRatioFromGrams(0, 130), isNull);
    final s = DrainedBasisFormState(originBasis: 'drained');
    var protein = 25.0;
    protein *= s.transition('total', 70);
    expect(protein, closeTo(17.5, 1e-9));
    protein *= s.transition('drained', 70);
    expect(protein, closeTo(25, 1e-9));
    expect(protein * 65 / 100, closeTo(16.25, 1e-9));
  });

  testWidgets('selector net/drained grams auto ratio 70.3', (t) async {
    double? ratio;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DrainedBasisSelector(
            name: '盐水金枪鱼',
            pick: 'drained',
            onChanged: (_) {},
            drainedRatio: null,
            onRatioChanged: (r) => ratio = r,
          ),
        ),
      ),
    );
    await t.enterText(find.bySemanticsLabel('净含量 g'), '185');
    await t.enterText(find.bySemanticsLabel('沥干重 g'), '130');
    await t.pump(const Duration(milliseconds: 900));
    expect(ratio, closeTo(70.27027, 1e-4));
    expect(find.textContaining('70.3'), findsWidgets);
    expect(t.takeException(), isNull);
  });

  testWidgets('amount line percent does not overlap wrapped amount', (t) async {
    t.view.physicalSize = const Size(320, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: NutrientAmountLine(
            amountText:
                '有效日均 已知至少 4400mg（≈盐11.0g）（另有1项真未知，实际可能更高）· 最高日 1月20日 4400mg · 覆盖（有有效值）3/7天 / <2000mg/天',
            percentLabel: '已知至少占上限',
            percentValue: '220%',
            state: NutrientAlarmState.alarm,
          ),
        ),
      ),
    );
    final amount = t.getRect(find.textContaining('有效日均'));
    final pct = t.getRect(find.textContaining('220%'));
    expect(pct.top, greaterThanOrEqualTo(amount.bottom - 1));
    expect(t.takeException(), isNull);
  });
}
