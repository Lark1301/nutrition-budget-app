import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/utils/calc/precision_display.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart'
    show isTraditionalChinese;
import 'package:opennutritracker/core/utils/energy_display.dart';
import 'package:opennutritracker/generated/l10n.dart';

/// Day-total line for the meal-detail / add preview header
/// (BUILD-15): the target date and meal are always explicit, so a
/// backfilled entry never reads as "today". Today shows its date
/// too — 今日（12月27日）·早餐总计 — a past target day is marked
/// 补记12月25日·晚餐总计, a future day just carries its date.
/// [isToday] is the logical-day verdict (day-start offset aware,
/// resolved by the screen); [dayTotalLabel] is the existing
/// localised "Day total: c / g" string, kept as the tail for
/// locales without a dedicated template here.
String mealDetailDayTotalText({
  required Locale locale,
  required DateTime targetDay,
  required String mealLabel,
  required bool isToday,
  required DateTime now,
  required String consumed,
  required String goal,
  required String dayTotalLabel,
}) {
  final isPast =
      !isToday &&
      DateTime(
        targetDay.year,
        targetDay.month,
        targetDay.day,
      ).isBefore(DateTime(now.year, now.month, now.day));
  switch (locale.languageCode) {
    case 'zh':
      final hant = isTraditionalChinese(locale);
      final date = '${targetDay.month}月${targetDay.day}日';
      // Astra D-12: the figure is the projected DAY total, not
      // the meal's — "午餐总计" misread as a meal subtotal.
      final total = hant ? '加入後全天合計' : '加入后全天合计';
      final head = isToday
          ? '${hant ? '今日' : '今日'}（$date）·$mealLabel·$total'
          : isPast
          ? '${hant ? '補記' : '补记'}$date·$mealLabel·$total'
          : '$date·$mealLabel·$total';
      return '$head：$consumed / $goal';
    case 'es':
      final date = '${targetDay.day}/${targetDay.month}';
      final head = isToday
          ? 'Hoy ($date) · $mealLabel · total del día tras añadir'
          : isPast
          ? 'Registro atrasado $date · $mealLabel · total del día tras añadir'
          : '$date · $mealLabel · total del día tras añadir';
      return '$head: $consumed / $goal';
    case 'en':
      final date = DateFormat.MMMd('en').format(targetDay);
      final head = isToday
          ? 'Today ($date) · $mealLabel · day total after adding'
          : isPast
          ? 'Backfill $date · $mealLabel · day total after adding'
          : '$date · $mealLabel · day total after adding';
      return '$head: $consumed / $goal';
    default:
      final date = DateFormat.MMMd(locale.toLanguageTag()).format(targetDay);
      return '$date · $mealLabel — $dayTotalLabel';
  }
}

/// Whole-meal trial line (BUILD-16): logged + queued tray +
/// this selection -> projected day total, so the tray ("待记")
/// is never invisible in the detail header. The current food is
/// not in the tray yet when its detail is open, so the three
/// parts never double-count.
String mealDetailTrayBreakdownText({
  required Locale locale,
  required double loggedKcal,
  required double trayKcal,
  required int trayCount,
  required double currentKcal,
  bool demoMode = false,
  bool useKj = false,
}) {
  // Display-only conversion (fix16), storage stays kcal.
  // Row28: parts rounded so they sum to the rounded total.
  final conv = useKj ? 4.184 : 1.0;
  final parts = roundedDisplayParts(
      [loggedKcal * conv, trayKcal * conv, currentKcal * conv]);
  String n(double v) => v == loggedKcal
      ? '${parts[0]}'
      : v == trayKcal
          ? '${parts[1]}'
          : v == currentKcal
              ? '${parts[2]}'
              : (v * conv).round().toString();
  final unit = useKj ? 'kJ' : 'kcal';
  // Meal subtotal still to add (tray + this selection), listed
  // separately from the projected day total (Astra D-12: the
  // 2974 figure is the day, not the meal).
  final hant = locale.languageCode == 'zh' && isTraditionalChinese(locale);
  if (demoMode) {
    // Sample logged total must not read as the real day: the
    // first real record clears the demo (P0-01).
    return switch (locale.languageCode) {
      'zh' when hant =>
        '示例已記 ${n(loggedKcal)} + 本次 ${n(currentKcal)}'
            ' → 示例合計 ${'${parts[0] + parts[1] + parts[2]}'} $unit（加入真實記錄後示例清除，不計入真實合計）',
      'zh' =>
        '示例已记 ${n(loggedKcal)} + 本次 ${n(currentKcal)}'
            ' → 示例合计 ${'${parts[0] + parts[1] + parts[2]}'} $unit（加入真实记录后示例清除，不计入真实合计）',
      'es' =>
        'Ejemplo registrado ${n(loggedKcal)} + esto ${n(currentKcal)}'
            ' → total de ejemplo ${'${parts[0] + parts[1] + parts[2]}'} $unit (el ejemplo se borra al registrar de verdad)',
      _ =>
        'Sample logged ${n(loggedKcal)} + this ${n(currentKcal)}'
            ' → sample total ${'${parts[0] + parts[1] + parts[2]}'} $unit (sample clears on first real record)',
    };
  }
  return switch (locale.languageCode) {
    'zh' when hant =>
      '全天已記 ${n(loggedKcal)} + 本餐待加 ${'${parts[1] + parts[2]}'}'
          '（待記 ${n(trayKcal)}（$trayCount項）+ 本次 ${n(currentKcal)}）'
          ' → 加入後全天合計 ${'${parts[0] + parts[1] + parts[2]}'} $unit',
    'zh' =>
      '全天已记 ${n(loggedKcal)} + 本餐待加 ${'${parts[1] + parts[2]}'}'
          '（待记 ${n(trayKcal)}（$trayCount项）+ 本次 ${n(currentKcal)}）'
          ' → 加入后全天合计 ${'${parts[0] + parts[1] + parts[2]}'} $unit',
    'es' =>
      'Día registrado ${n(loggedKcal)} + comida por añadir '
          '${'${parts[1] + parts[2]}'} (en espera ${n(trayKcal)} ($trayCount) '
          '+ esto ${n(currentKcal)}) → total del día tras añadir '
          '${'${parts[0] + parts[1] + parts[2]}'} $unit',
    _ =>
      'Day logged ${n(loggedKcal)} + meal to add ${'${parts[1] + parts[2]}'} '
          '(queued ${n(trayKcal)} ($trayCount) + this '
          '${n(currentKcal)}) → day total after adding '
          '${'${parts[0] + parts[1] + parts[2]}'} $unit',
  };
}

class DailyKcalOverview extends StatelessWidget {
  final double dayKcalConsumed;
  final double dayKcalGoal;
  final double currentSelectionKcal;

  /// Queued log-tray ("待记") energy and item count (BUILD-16).
  /// Zero keeps the pre-existing header exactly.
  final double trayKcal;
  final int trayCount;

  /// The day this add/detail targets (BUILD-15). Null keeps the
  /// pre-existing plain day-total label.
  final DateTime? targetDay;
  final IntakeTypeEntity? intakeType;

  /// Logical-today verdict for [targetDay] (day-start offset
  /// aware). Null falls back to a plain calendar comparison.
  final bool? targetIsToday;

  /// Demo/sample mode: the logged total is sample data and is
  /// labelled as such, never as the real day total.
  final bool demoMode;

  const DailyKcalOverview({
    super.key,
    required this.dayKcalConsumed,
    required this.dayKcalGoal,
    required this.currentSelectionKcal,
    this.trayKcal = 0,
    this.trayCount = 0,
    this.targetDay,
    this.intakeType,
    this.targetIsToday,
    this.demoMode = false,
  });

  String _mealLabel(BuildContext context) => switch (intakeType) {
    IntakeTypeEntity.breakfast => S.of(context).breakfastLabel,
    IntakeTypeEntity.lunch => S.of(context).lunchLabel,
    IntakeTypeEntity.dinner => S.of(context).dinnerLabel,
    IntakeTypeEntity.snack => S.of(context).snackLabel,
    IntakeTypeEntity.supplement => S.of(context).supplementLabel,
    null => '',
  };

  @override
  Widget build(BuildContext context) {
    if (dayKcalGoal <= 0) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    final accent = Theme.of(context).colorScheme.primary;
    final textTheme = Theme.of(context).textTheme;

    final projected = dayKcalConsumed + trayKcal + currentSelectionKcal;

    final consumedFactor = (dayKcalConsumed / dayKcalGoal).clamp(0.0, 1.0);
    final projectedFactor = (projected / dayKcalGoal).clamp(0.0, 1.0);

    final hasLiveSelection = currentSelectionKcal > 0;

    final consumedText = projected.toStringAsFixed(0);
    final goalText = dayKcalGoal.toStringAsFixed(0);
    final dayTotalLabel = S
        .of(context)
        .mealDetailDayTotalLabel(consumedText, goalText);
    final now = DateTime.now();
    var dayTotalText = targetDay == null
        ? dayTotalLabel
        : mealDetailDayTotalText(
            locale: Localizations.localeOf(context),
            targetDay: targetDay!,
            mealLabel: _mealLabel(context),
            isToday:
                targetIsToday ??
                (targetDay!.year == now.year &&
                    targetDay!.month == now.month &&
                    targetDay!.day == now.day),
            now: now,
            consumed: consumedText,
            goal: goalText,
            dayTotalLabel: dayTotalLabel,
          );
    if (demoMode) {
      final locale = Localizations.localeOf(context);
      dayTotalText += uiText(
        locale,
        zh: '（示例数据）',
        hant: '（示例資料）',
        es: ' (datos de ejemplo)',
        en: ' (sample data)',
      );
    }

    return Container(
      color: palette.surface,
      padding: const EdgeInsets.fromLTRB(
        Dimens.spacing16,
        Dimens.spacing8,
        Dimens.spacing16,
        Dimens.spacing8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(Dimens.radiusS),
            child: SizedBox(
              height: 8,
              child: Stack(
                children: [
                  Container(color: palette.surfaceMuted),
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: projectedFactor,
                    child: Container(color: accent.withValues(alpha: 0.45)),
                  ),
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: consumedFactor,
                    child: Container(color: accent),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Dimens.spacing8),
          // The explicit date·meal head must never ellipsise away
          // inside the fixed-height bottom bar: scale down instead.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              dayTotalText,
              maxLines: 1,
              style: textTheme.labelLarge?.copyWith(
                color: accent,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          if (trayCount > 0) ...[
            const SizedBox(height: Dimens.spacing4),
            // Same line slot as the selection label below, so the
            // fixed-height header does not grow; scale down rather
            // than ellipsise the numbers away.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                mealDetailTrayBreakdownText(
                  locale: Localizations.localeOf(context),
                  loggedKcal: dayKcalConsumed,
                  trayKcal: trayKcal,
                  trayCount: trayCount,
                  currentKcal: currentSelectionKcal,
                  demoMode: demoMode,
                  useKj: EnergyDisplay.usesKj(context),
                ),
                maxLines: 1,
                style: textTheme.labelSmall?.copyWith(color: palette.textMuted),
                textAlign: TextAlign.center,
              ),
            ),
          ] else if (hasLiveSelection) ...[
            const SizedBox(height: Dimens.spacing4),
            Text(
              S
                  .of(context)
                  .mealDetailCurrentSelectionLabel(
                    currentSelectionKcal.toStringAsFixed(0),
                  ),
              style: textTheme.labelSmall?.copyWith(color: palette.textMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
