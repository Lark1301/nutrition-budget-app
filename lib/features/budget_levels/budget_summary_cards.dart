import 'package:flutter/material.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart'
    show FreeSugarsLowerBound;
import 'package:opennutritracker/core/utils/calc/budget_labels.dart'
    show isTraditionalChinese;
import 'package:opennutritracker/core/utils/calc/day_boundary_calc.dart';
import 'package:opennutritracker/core/utils/energy_display.dart';

/// BUILD-16 summary cards hosted under the budget panel on the
/// 守线 page. The panel itself (daily/weekly toggle, tier rows)
/// is untouched: these cards only read the same intakes.
///
/// * Free sugars live in ONE place since BUILD-17: the T3
///   游离糖（已知下界）row itself (known floor + unknown count,
///   estimate listed separately). The BUILD-16 duplicate lower-
///   bound card under the panel is removed — two presentations
///   of the same quantity read as a contradiction (24.4/71.1g
///   beside 至少0g).
/// * Rolling-7-day energy summary: VALID-day average (total /
///   days with records — unrecorded days never dilute it,
///   Astra A20), the highest day, and coverage N/7; below 7/7
///   the full-week average is explicitly pending.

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
/// (logical days under [dayStartOffsetMinutes], mirroring the
/// panel's weekly window filter — fix26.41 row22: this used to
/// re-bucket by calendar day, so a 02:00 entry under a 04:00 day
/// start counted on a different day here than in the panel).
class WeeklyEnergySummary {
  final double totalKcal;

  /// Total / covered days (valid-day average). 0 only when no
  /// day is covered; the text then says no records, never 0 avg.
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
  DateTime anchor, {
  int dayStartOffsetMinutes = 0,
}) {
  final anchorDay = DateTime(anchor.year, anchor.month, anchor.day);
  final windowStart = anchorDay.subtract(const Duration(days: 6));
  final perDay = <DateTime, double>{};
  for (final intake in intakes) {
    final day = DayBoundaryCalc.logicalDayOfMinutes(
      intake.dateTime,
      dayStartOffsetMinutes,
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
    dailyAverageKcal: perDay.isEmpty ? 0 : total / perDay.length,
    highestDay: highestDay,
    highestDayKcal: highestKcal,
    coveredDays: perDay.length,
  );
}

/// "有记录日均 X kcal · 最高日 M月D日 Y kcal · 覆盖 N/7 天
/// （完整周均值待定）".
String weeklyEnergySummaryText(
  Locale locale,
  WeeklyEnergySummary summary, {
  bool useKj = false,
}) {
  // Display-only conversion (fix16), storage stays kcal.
  String n(double v) => (useKj ? v * 4.184 : v).toStringAsFixed(0);
  final unit = useKj ? 'kJ' : 'kcal';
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
  final pending = covered < 7;
  return switch (locale.languageCode) {
    'zh' when hant =>
      '有記錄日均 $avg $unit · 最高日 ${day.month}月${day.day}日 $highest $unit'
          ' · 覆蓋 $covered/7 天${pending ? '（完整週均值待定）' : ''}',
    'zh' =>
      '有记录日均 $avg $unit · 最高日 ${day.month}月${day.day}日 $highest $unit'
          ' · 覆盖 $covered/7 天${pending ? '（完整周均值待定）' : ''}',
    'es' =>
      'Media de días registrados $avg $unit · día máximo '
          '${day.day}/${day.month} $highest $unit · cobertura '
          '$covered/7 días${pending ? ' (media semanal completa pendiente)' : ''}',
    _ =>
      'Recorded-day average $avg $unit · highest day '
          '${day.month}/${day.day} $highest $unit · coverage '
          '$covered/7 days${pending ? ' (full-week average pending)' : ''}',
  };
}

/// The weekly card. [dayIntakes] is retained for call-site
/// compatibility (free sugars moved into the T3 row, BUILD-17);
/// [weekIntakes] (rolling 7 days ending on [anchor]) feeds the
/// weekly summary. A null [weekIntakes] (still loading / load
/// failed) shows nothing rather than a fabricated zero week.
class BudgetSummaryCards extends StatelessWidget {
  final List<IntakeEntity> dayIntakes;
  final List<IntakeEntity>? weekIntakes;
  final DateTime anchor;
  final int dayStartOffsetMinutes;

  const BudgetSummaryCards({
    super.key,
    required this.dayIntakes,
    required this.weekIntakes,
    required this.anchor,
    this.dayStartOffsetMinutes = 0,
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
    final week = weekIntakes;
    if (week == null) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Semantics(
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
                style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: Dimens.spacing4),
              Text(
                weeklyEnergySummaryText(
                  locale,
                  weeklyEnergySummaryFromIntakes(
                    week,
                    anchor,
                    dayStartOffsetMinutes: dayStartOffsetMinutes,
                  ),
                  useKj: EnergyDisplay.usesKj(context),
                ),
              ),
              const SizedBox(height: Dimens.spacing4),
              Text(
                tr(
                  '有记录日均按有记录天数平均，未记录日不拉低均值；覆盖不足7/7时完整周均值待定。',
                  '有記錄日均按有記錄天數平均，未記錄日不拉低均值；覆蓋不足7/7時完整週均值待定。',
                  'La media promedia solo los días registrados; '
                      'los días sin registro no la bajan. Con '
                      'cobertura menor de 7/7 la media semanal completa queda pendiente.',
                  'The average covers recorded days only; '
                      'unrecorded days never pull it down. Below 7/7 coverage the full-week average is pending.',
                ),
                style: text.bodySmall?.copyWith(color: muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
