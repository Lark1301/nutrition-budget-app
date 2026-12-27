import 'package:flutter/material.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart'
    show FreeSugarsLowerBound, freeSugarsLowerBoundFromIntakes;
import 'package:opennutritracker/core/utils/calc/budget_labels.dart'
    show isTraditionalChinese;

/// BUILD-16 summary cards hosted under the budget panel on the
/// 守线 page. The panel itself (daily/weekly toggle, tier rows)
/// is untouched: these cards only read the same intakes.
///
/// * Free-sugars lower bound (T3): the BUILD-15 helper
///   [freeSugarsLowerBoundFromIntakes] was computed but never
///   shown. It is a hard floor, not an estimate: reported added
///   sugars count in full, juice/honey/syrup total sugars count
///   in full, and a record carrying both takes the max — so it
///   never double-counts against the added-sugars row.
/// * Rolling-7-day energy summary: daily average (7-day total
///   / 7, the same basis the weekly table states), the highest
///   day, and how many of the 7 days carry any record, so a
///   thin week cannot read as a light week.

String _fmtGrams(double v) {
  final rounded = (v * 10).round() / 10;
  return rounded == rounded.roundToDouble()
      ? rounded.toStringAsFixed(0)
      : rounded.toStringAsFixed(1);
}

/// "已确认游离糖至少 Xg，另有N项未知" in the shipped locales.
String freeSugarsLowerBoundText(Locale locale, FreeSugarsLowerBound bound) {
  final grams = _fmtGrams(bound.knownGrams);
  final unknown = bound.unknownRecords;
  final hant = locale.languageCode == 'zh' && isTraditionalChinese(locale);
  return switch (locale.languageCode) {
    'zh' when hant =>
      '本日已確認游離糖至少 ${grams}g'
          '${unknown > 0 ? '，另有$unknown項未知（實際可能更高）' : '，無未知項'}',
    'zh' =>
      '本日已确认游离糖至少 ${grams}g'
          '${unknown > 0 ? '，另有$unknown项未知（实际可能更高）' : '，无未知项'}',
    'es' =>
      'Azúcares libres confirmados hoy: al menos $grams g'
          '${unknown > 0 ? ', con $unknown registros desconocidos (puede ser más)' : ', sin registros desconocidos'}',
    _ =>
      'Confirmed free sugars today: at least $grams g'
          '${unknown > 0 ? ', plus $unknown unknown item(s) (may be higher)' : ', no unknown items'}',
  };
}

/// Rolling-7-day energy summary over [anchor]-6 .. [anchor]
/// (calendar days, mirroring the panel's weekly window filter).
class WeeklyEnergySummary {
  final double totalKcal;

  /// 7-day total / 7 — the weekly table's stated basis.
  final double dailyAverageKcal;
  final DateTime? highestDay;
  final double highestDayKcal;

  /// Days of the 7 carrying at least one record.
  final int coveredDays;

  const WeeklyEnergySummary({
    required this.totalKcal,
    required this.dailyAverageKcal,
    required this.highestDay,
    required this.highestDayKcal,
    required this.coveredDays,
  });
}

WeeklyEnergySummary weeklyEnergySummaryFromIntakes(
  List<IntakeEntity> intakes,
  DateTime anchor,
) {
  final anchorDay = DateTime(anchor.year, anchor.month, anchor.day);
  final windowStart = anchorDay.subtract(const Duration(days: 6));
  final perDay = <DateTime, double>{};
  for (final intake in intakes) {
    final day = DateTime(
      intake.dateTime.year,
      intake.dateTime.month,
      intake.dateTime.day,
    );
    if (day.isBefore(windowStart) || day.isAfter(anchorDay)) continue;
    perDay[day] = (perDay[day] ?? 0) + intake.totalKcal;
  }
  var total = 0.0;
  DateTime? highestDay;
  var highestKcal = 0.0;
  final days = perDay.keys.toList()..sort();
  for (final day in days) {
    final kcal = perDay[day]!;
    total += kcal;
    if (highestDay == null || kcal > highestKcal) {
      highestDay = day;
      highestKcal = kcal;
    }
  }
  return WeeklyEnergySummary(
    totalKcal: total,
    dailyAverageKcal: total / 7,
    highestDay: highestDay,
    highestDayKcal: highestKcal,
    coveredDays: perDay.length,
  );
}

/// "日均 X kcal · 最高日 M月D日 Y kcal · 覆盖 N/7 天".
String weeklyEnergySummaryText(Locale locale, WeeklyEnergySummary summary) {
  String n(double v) => v.toStringAsFixed(0);
  final avg = n(summary.dailyAverageKcal);
  final covered = summary.coveredDays;
  final day = summary.highestDay;
  final hant = locale.languageCode == 'zh' && isTraditionalChinese(locale);
  if (day == null) {
    return switch (locale.languageCode) {
      'zh' when hant => '近7天無記錄 · 覆蓋 0/7 天',
      'zh' => '近7天无记录 · 覆盖 0/7 天',
      'es' => 'Sin registros en 7 días · cobertura 0/7 días',
      _ => 'No records in the last 7 days · coverage 0/7 days',
    };
  }
  final highest = n(summary.highestDayKcal);
  return switch (locale.languageCode) {
    'zh' when hant =>
      '日均 $avg kcal · 最高日 ${day.month}月${day.day}日 $highest kcal'
          ' · 覆蓋 $covered/7 天',
    'zh' =>
      '日均 $avg kcal · 最高日 ${day.month}月${day.day}日 $highest kcal'
          ' · 覆盖 $covered/7 天',
    'es' =>
      'Media diaria $avg kcal · día máximo ${day.day}/${day.month} '
          '$highest kcal · cobertura $covered/7 días',
    _ =>
      'Daily average $avg kcal · highest day ${day.month}/${day.day} '
          '$highest kcal · coverage $covered/7 days',
  };
}

/// The two cards, stacked. [dayIntakes] feeds the free-sugars
/// floor; [weekIntakes] (rolling 7 days ending on [anchor])
/// feeds the weekly summary. A null [weekIntakes] (still
/// loading / load failed) shows only the free-sugars card
/// rather than a fabricated zero week.
class BudgetSummaryCards extends StatelessWidget {
  final List<IntakeEntity> dayIntakes;
  final List<IntakeEntity>? weekIntakes;
  final DateTime anchor;

  const BudgetSummaryCards({
    super.key,
    required this.dayIntakes,
    required this.weekIntakes,
    required this.anchor,
  });

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final hant = locale.languageCode == 'zh' && isTraditionalChinese(locale);
    String tr(String zh, String hantText, String es, String en) =>
        switch (locale.languageCode) {
          'zh' => hant ? hantText : zh,
          'es' => es,
          _ => en,
        };
    final bound = freeSugarsLowerBoundFromIntakes(dayIntakes);
    final week = weekIntakes;
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          identifier: 'budget-free-sugars-lower-bound',
          child: Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(Dimens.spacing16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(
                      'T3 游离糖下界',
                      'T3 遊離糖下界',
                      'T3 Azúcares libres (mínimo)',
                      'T3 Free sugars (lower bound)',
                    ),
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: Dimens.spacing4),
                  Text(freeSugarsLowerBoundText(locale, bound)),
                  const SizedBox(height: Dimens.spacing4),
                  Text(
                    tr(
                      '下界不是估算：已报添加糖全计，果汁/蜂蜜/糖浆的全糖全计，'
                          '同一条两者都有取较大者，不与添加糖重复计。',
                      '下界不是估算：已報添加糖全計，果汁/蜂蜜/糖漿的全糖全計，'
                          '同一條兩者都有取較大者，不與添加糖重複計。',
                      'Es un mínimo, no una estimación: los azúcares '
                          'añadidos declarados cuentan enteros, igual que '
                          'todo el azúcar de zumo/miel/jarabe; si un '
                          'registro trae ambos se toma el mayor, sin '
                          'contar dos veces.',
                      'A floor, not an estimate: reported added sugars '
                          'count in full, as do all sugars in juice / '
                          'honey / syrup; a record with both takes the '
                          'larger, never double-counted.',
                    ),
                    style: text.bodySmall?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (week != null) ...[
          const SizedBox(height: Dimens.spacing8),
          Semantics(
            identifier: 'budget-weekly-energy-summary',
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(Dimens.spacing16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr(
                        '近7天能量（滚动）',
                        '近7天能量（滾動）',
                        'Energía, últimos 7 días',
                        'Energy, rolling 7 days',
                      ),
                      style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: Dimens.spacing4),
                    Text(
                      weeklyEnergySummaryText(
                        locale,
                        weeklyEnergySummaryFromIntakes(week, anchor),
                      ),
                    ),
                    const SizedBox(height: Dimens.spacing4),
                    Text(
                      tr(
                        '日均按7天总量÷7，与周表口径一致；覆盖天数少时日均会偏低。',
                        '日均按7天總量÷7，與週表口徑一致；覆蓋天數少時日均會偏低。',
                        'La media es el total de 7 días ÷ 7, como en la '
                            'tabla semanal; con pocos días cubiertos sale '
                            'más baja.',
                        'Daily average is the 7-day total ÷ 7, as in the '
                            'weekly table; fewer covered days pull it down.',
                      ),
                      style: text.bodySmall?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
