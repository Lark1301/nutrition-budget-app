import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';

// BUILD-17 残项组A (2026-12-27): 1) free-sugar estimate stripe vs
// known-floor percent, 3) fibre 38 vs EFSA 25 dual denominator,
// 9) nicotinic-acid 524% denominator wording.

NutrientResult _r({
  required String id,
  required double total,
  double? lower,
  double? upper,
  int missing = 0,
  int windowDays = 1,
  int validDays = 1,
  int knownRecords = 1,
  int windowRecords = 1,
  Map<DateTime, double> perDay = const {},
  SourceScope scope = SourceScope.allSources,
}) => NutrientResult(
  nutrientId: id,
  total: total,
  lowerBudget: lower,
  upperBudget: upper,
  lowerStrength: lower == null ? null : BudgetStrength.official,
  upperStrength: upper == null ? null : BudgetStrength.official,
  scope: scope,
  pureUpperLimit: upper != null && lower == null,
  upperLimitKind: upper == null
      ? UpperLimitKind.noUpperLimitSafe
      : UpperLimitKind.bounded,
  referencePointBudget: null,
  status: BudgetStatus.ok,
  missingRecords: missing,
  note: null,
  windowDays: windowDays,
  validDays: validDays,
  knownRecordCount: knownRecords,
  inScopeRecordCount: windowRecords,
  windowRecordCount: windowRecords,
  perDayTotals: perDay,
  highestDayTotal: perDay.isEmpty
      ? null
      : perDay.values.reduce((a, b) => a > b ? a : b),
  highestDay: perDay.isEmpty ? null : perDay.keys.first,
);

BudgetEstimate _est(double total, DateTime day) => BudgetEstimate(total, 1, [
  BudgetEstimateDetail(
    foodName: '估算样本',
    amountLabel: '100g',
    sourceLabel: '类别比例',
    basisLabel: '固定输入',
    value: total,
    day: day,
  ),
]);

BudgetHeadline _h(
  NutrientResult r, {
  bool weekly = false,
  BudgetEstimate? estimate,
}) => budgetHeadlineZh(
  r,
  weekly: weekly,
  estimate: estimate,
  percentLabelBase: budgetPercentLabel(const Locale('zh'), r),
);

void main() {
  final d1 = DateTime(2026, 12, 21);
  final d2 = DateTime(2026, 12, 22);

  group('残项1 游离糖斜纹与%互斥', () {
    test('周表已知下界0% + 大估算: 无斜纹段, %与条形同为已知下界', () {
      final r = _r(
        id: 'addedSugars',
        total: 0,
        upper: 350, // 周总量界, 日均界50g
        missing: 3,
        windowDays: 7,
        validDays: 2,
        knownRecords: 2,
        windowRecords: 5,
        perDay: {d1: 0, d2: 0},
      );
      final h = _h(r, weekly: true, estimate: _est(300, d1));
      expect(h.percentValue, '0%');
      expect(h.measuredFraction, 0);
      expect(h.estimateFraction, 0, reason: '估算不得画成近满斜纹');
      expect(h.amountText, contains('估算另计周合计'));
      expect(h.amountText, contains('条形与%只计已知下界'));
    });

    test('周表全未知 + 估算: 不画条、不给%', () {
      final r = _r(
        id: 'addedSugars',
        total: 0,
        upper: 350,
        missing: 5,
        windowDays: 7,
        validDays: 0,
        knownRecords: 0,
        windowRecords: 5,
      );
      final h = _h(r, weekly: true, estimate: _est(300, d1));
      expect(h.showBar, isFalse);
      expect(h.percentValue, isNull);
      expect(h.estimateFraction, 0);
      expect(h.amountText, contains('至少 0'));
    });

    test('日表已知10% + 估算: 条形只到已知10%', () {
      final r = _r(id: 'addedSugars', total: 5, upper: 50, missing: 1);
      final h = _h(r, estimate: _est(40, d1));
      expect(h.percentValue, '10%');
      expect(h.measuredFraction, closeTo(0.1, 1e-9));
      expect(h.estimateFraction, 0);
    });

    test('非游离糖估算斜纹保留 (回归)', () {
      final r = _r(id: 'saturatedFat', total: 10, upper: 20, missing: 1);
      final h = _h(r, estimate: _est(5, d1));
      expect(h.estimateFraction, closeTo(0.25, 1e-9));
      expect(h.amountText, contains('含估算'));
    });
  });

  group('残项3 纤维单母 EFSA 25', () {
    test('日/周界标签标注机构人群, 38只作参考不双判定', () {
      final daily = _r(id: 'fibre', total: 14.6, lower: 25);
      final label = budgetBoundLabelZh(daily);
      expect(label, contains('25'));
      expect(label, contains('EFSA成人AI'));
      expect(label, contains('生效参考'));
      expect(label, contains('38g只作参考，不双判定'));

      final weekly = _r(
        id: 'fibre',
        total: 100,
        lower: 175,
        windowDays: 7,
        validDays: 5,
      );
      final wLabel = budgetWeeklyBoundLabelZh(weekly);
      expect(wLabel, contains('25'));
      expect(wLabel, contains('EFSA成人AI'));
      expect(wLabel, contains('/天'));
    });

    test('定义表生效值仍25/175且note单母', () {
      final d = defaultDailyLevelDefinitions
          .expand((l) => l.nutrients)
          .firstWhere((n) => n.nutrientId == 'fibre');
      expect(d.lower?.amount, 25);
      expect(d.note, contains('唯一判定母'));
      final w = defaultWeeklyLevelDefinitions
          .expand((l) => l.nutrients)
          .firstWhere((n) => n.nutrientId == 'fibre');
      expect(w.lower?.amount, 175);
      expect(w.note, contains('不双判定'));
    });
  });

  group('残项9 烟酸524%分母说明', () {
    test('52.4mg/10mg: %标签与行内注明补剂形式UL与NE待核', () {
      final r = _r(
        id: 'nicotinicAcid',
        total: 52.4,
        upper: 10,
        scope: SourceScope.supplementAndFortified,
      );
      expect(budgetPercentLabel(const Locale('zh'), r), '占补剂烟酸UL');
      final h = _h(r);
      expect(h.percentValue, '524%');
      expect(h.amountText, contains('EFSA UL'));
      expect(h.amountText, contains('只计补剂+强化食品中的烟酸形式'));
      expect(h.amountText, contains('普通食物NE不计'));
      expect(h.amountText, contains('未分型NE待核、不计入此比例'));
    });

    test('定义note同口径', () {
      final n = defaultDailyLevelDefinitions
          .expand((l) => l.nutrients)
          .firstWhere((n) => n.nutrientId == 'nicotinicAcid');
      expect(n.upper?.amount, 10);
      expect(n.note, contains('未分型NE待核'));
      expect(n.note, contains('不是全来源烟酸超量'));
    });
  });
}
