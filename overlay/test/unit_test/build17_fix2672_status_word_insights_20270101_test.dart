import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
// fix26.72: standalone 无记录/不适用/未知 status words (guardline
// right-end) must not leak Chinese into en/es (was 无recorded).
void main() {
  test('status words localise whole, no CJK leak en/es', () {
    for (final zh in ['无记录', '不适用', '未知']) {
      for (final loc in [const Locale('en'), const Locale('es')]) {
        final t = budgetHeadlineText(loc, zh);
        expect(RegExp(r'[\u4e00-\u9fff]').hasMatch(t), isFalse, reason: '$zh $loc -> $t');
      }
    }
    expect(budgetHeadlineText(const Locale('en'), '无记录'), 'no records');
    expect(budgetHeadlineText(const Locale('es'), '无记录'), 'sin registros');
    expect(budgetHeadlineText(const Locale('en'), '不适用'), 'not applicable');
    expect(budgetHeadlineText(const Locale('es'), '不适用'), 'no aplica');
    // zh verbatim, hant glyph-converted
    expect(budgetHeadlineText(const Locale('zh'), '无记录'), '无记录');
    expect(budgetHeadlineText(const Locale('zh', 'TW'), '无记录'), '無記錄');
  });
}
