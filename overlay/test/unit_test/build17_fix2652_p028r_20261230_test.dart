import 'dart:io';
import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/daily_kcal_overview.dart';

void main() {
  test('D2 equal tray/current 0.4: parts by index, breakdown sums', () {
    final s = mealDetailTrayBreakdownText(
      locale: const Locale('zh'),
      loggedKcal: 0,
      trayKcal: 0.4,
      trayCount: 1,
      currentKcal: 0.4,
    );
    // parts [0,1,0]: 待记 1 + 本次 0 = 本餐待加 1, never 1+1 != 1.
    expect(s, contains('本餐待加 1'));
    expect(s, contains('待记 1（1项）+ 本次 0'));
    expect(s, contains('加入后全天合计 1 kcal'));
  });
  test('D2 equal logged/tray/current do not alias', () {
    final s = mealDetailTrayBreakdownText(
      locale: const Locale('en'),
      loggedKcal: 0.4,
      trayKcal: 0.4,
      trayCount: 1,
      currentKcal: 0.4,
    );
    // parts [1,0,0]
    expect(s, contains('Day logged 1'));
    expect(s, contains('queued 0 (1) + this 0'));
    expect(s, contains('day total after adding 1 kcal'));
  });
  test('D2 demo equal logged/current by index', () {
    final s = mealDetailTrayBreakdownText(
      locale: const Locale('zh'),
      loggedKcal: 0.4,
      trayKcal: 0,
      trayCount: 0,
      currentKcal: 0.4,
      demoMode: true,
    );
    expect(s, contains('示例已记 1 + 本次 0'));
  });
  test('BUILD three places fix26.52', () {
    for (final f in [
      'lib/core/utils/app_const.dart',
      'lib/features/diary/presentation/widgets/panel_compute_cache.dart',
      'web/index.html',
    ]) {
      expect(File(f).readAsStringSync(), contains('20261227-17.fix26.52'),
          reason: f);
    }
  });
}
