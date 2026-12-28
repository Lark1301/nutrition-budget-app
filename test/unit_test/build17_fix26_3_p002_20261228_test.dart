// fix26.3 P0-02 only: paste/supplement selector+ratio, immediate
// field rescale, unknown contribution names, weekly [0,2) wording.
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/fix23_rules.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/drained_basis_selector.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_contribution_sheet.dart';

void main() {
  test('BUILD stamp fix26.3', () {
    expect(AppConst.buildTag, '20261227-17.fix26.3');
  });

  test('field rescale factor + text incl LOD marker', () {
    expect(
      drainedRescaleFactor(current: 'total', pick: 'drained', ratio: 70),
      closeTo(100 / 70, 1e-9),
    );
    expect(
      drainedRescaleFactor(current: 'drained', pick: 'total', ratio: 70),
      closeTo(0.7, 1e-9),
    );
    expect(drainedRescaleFactor(current: 'total', pick: 'total', ratio: 70), 1);
    expect(
      drainedRescaleFactor(current: 'total', pick: 'drained', ratio: null),
      1,
    );
    expect(scaleDrainedFieldText('20', 100 / 70), '28.571');
    expect(scaleDrainedFieldText('<0.7', 100 / 70), '<1');
    expect(scaleDrainedFieldText('', 2), '');
    expect(scaleDrainedFieldText('0', 2), '0');
  });

  test('unknown contribution lines name the unknown item', () {
    final lines = unknownContributionLinesZh(['金枪鱼 100g', '米饭 200g'], '镉');
    expect(lines, hasLength(2));
    expect(lines.first, contains('金枪鱼'));
    expect(lines.first, contains('镉未知'));
    expect(lines.first, contains('不按0计'));
  });

  test('LOD interval wording [0, 2) same daily and weekly avg', () {
    expect(lodRangeText(2, 2, 'µg', upperOpen: true), contains('[0, 2)µg'));
    expect(lodRangeText(2, 2, 'µg', upperOpen: true), isNot(contains('0–<2')));
    // Weekly headline: interval once, 日均 caliber, no duplicate
    // old-style range appended.
    final r = NutrientResult(
      nutrientId: 'cadmium',
      total: 14,
      lowerBudget: null,
      upperBudget: 70,
      lowerStrength: null,
      upperStrength: null,
      scope: SourceScope.allSources,
      pureUpperLimit: true,
      upperLimitKind: UpperLimitKind.bounded,
      referencePointBudget: null,
      status: BudgetStatus.ok,
      missingRecords: 0,
      note: null,
      validDays: 7,
      recordedDays: 7,
    );
    final h = budgetHeadlineZh(
      r,
      weekly: true,
      percentLabelBase: '占参考',
      lodIntervalWidth: 14,
      lodUpperOpen: true,
    );
    expect(h.amountText, contains('日均 [0, 2)µg'));
    expect('检出限区间'.allMatches(h.amountText).length, lessThanOrEqualTo(1));
    expect(h.amountText, isNot(contains('0–<2')));
  });
}
