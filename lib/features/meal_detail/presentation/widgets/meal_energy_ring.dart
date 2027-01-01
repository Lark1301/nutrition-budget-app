import 'dart:math' as math;
import 'package:opennutritracker/core/l10n/ui_text.dart';

import 'package:flutter/material.dart';
import 'package:opennutritracker/core/presentation/widgets/caliber_fold.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/utils/calc/precision_display.dart';
import 'package:opennutritracker/core/utils/energy_display.dart';
import 'package:opennutritracker/core/utils/extensions.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/meal_detail_nutriments_table.dart';

/// Energy-share ring: protein / net carbs / fiber / fat / alcohol
/// (alcohol segment BUILD-12, appended last so the existing order
/// is unchanged — same append rule as the trends stack).
/// Energy factors 4 / 4 / 2 / 9 / 7 kcal per gram. A macro the food lacks
/// (null) is omitted from the ring, never drawn as zero. All gram values
/// are the current-portion totals, so the ring centre and legend follow
/// quantity/unit changes live (shares themselves are portion-invariant).
///
/// Colours are the shared [MacroColors] five-colour set (GY
/// 2026-12-26 21:52) and segments are glass (audit item 5): a
/// static highlight stripe along the outer edge plus an inner
/// shade, no BackdropFilter. Adjacent segments are separated by
/// a 2px track-colour gap and the legend carries text labels, so
/// neighbouring hues never rely on colour alone. The ring has no
/// estimate segment; matte hatch remains the estimate texture in
/// the nutrient panel, so glossy here always means measured.
class MealEnergyRing extends StatelessWidget {
  final double totalKcal;

  /// False when the food's energy is unknown: the centre shows
  /// the missing placeholder, never a misleading 0 kcal.
  final bool energyKnown;
  final double? proteinG;
  final double? carbsG;
  final double? fiberG;
  final double? fatG;

  /// Alcohol grams in the current portion (from
  /// `extraNutrients100['alcohol']`, the budget adapter's canonical
  /// slot — same source as the trends stack). Null = unknown, the
  /// segment is omitted, never drawn as zero.
  final double? alcoholG;
  final String proteinLabel;
  final String carbsLabel;
  final String fiberLabel;
  final String fatLabel;
  final String alcoholLabel;

  const MealEnergyRing({
    super.key,
    required this.totalKcal,
    this.energyKnown = true,
    required this.proteinG,
    required this.carbsG,
    required this.fiberG,
    required this.fatG,
    required this.alcoholG,
    required this.proteinLabel,
    required this.carbsLabel,
    required this.fiberLabel,
    required this.fatLabel,
    required this.alcoholLabel,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    final netCarbsG = (carbsG == null)
        ? null
        : math.max(0.0, carbsG! - (fiberG ?? 0));
    final brightness = isDark ? Brightness.dark : Brightness.light;
    final segments = <(String, double?, double, Color)>[
      (proteinLabel, proteinG, 4, MacroColors.protein(brightness)),
      (carbsLabel, netCarbsG, 4, MacroColors.carbs(brightness)),
      (fiberLabel, fiberG, 2, MacroColors.fibre(brightness)),
      (fatLabel, fatG, 9, MacroColors.fat(brightness)),
      (alcoholLabel, alcoholG, 7, MacroColors.alcohol(brightness)),
    ];
    final totalEnergy = segments.fold<double>(
      0,
      (sum, s) => sum + (s.$2 == null ? 0 : s.$2! * s.$3),
    );
    if (totalEnergy <= 0) return const SizedBox.shrink();
    // Row28: largest-remainder percents sum to 100.
    final percents = sharePercents(
        [for (final s in segments) s.$2 == null ? 0 : s.$2! * s.$3]);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 120,
          height: 120,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(120, 120),
                painter: _RingPainter(segments, totalEnergy, palette.border),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    // fix26.41 (row22): centre follows the display
                    // energy unit like every other surface; storage
                    // stays kcal.
                    energyKnown
                        ? EnergyDisplay.formatValue(context, totalKcal)
                        : missingNutrientPlaceholder,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    EnergyDisplay.usesKj(context) ? 'kJ' : 'kcal',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: palette.textMuted),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 24),
        // Flexible so the long share-basis note wraps instead of
        // overflowing the row on narrow screens / large fonts.
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Alcohol is an optional extra most foods do not carry:
              // unknown alcohol gets no legend row at all (unlike the
              // four macros, whose missing placeholder is deliberate),
              // so ordinary foods do not gain a permanent "酒精 —".
              for (final (segIndex, s) in segments.indexed)
                if (!(s.$1 == alcoholLabel && alcoholG == null))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            // Same glass read as the ring segment.
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color.lerp(s.$4, Colors.white, 0.38)!,
                                s.$4,
                                Color.lerp(s.$4, Colors.black, 0.14)!,
                              ],
                              stops: const [0, 0.5, 1],
                            ),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          s.$2 == null
                              ? '${s.$1} $missingNutrientPlaceholder'
                              : '${s.$1} ${s.$2!.roundToPrecision(1)} g'
                                    ' · ${_shareLabel(s.$2! * s.$3 / totalEnergy * 100, percents[segIndex])}',
                        ),
                      ],
                    ),
                  ),
              // Percent basis stated (Orion BUILD-17): the legend
              // % is each macro's share of macro energy
              // (4/4/2/9/7 kcal/g), not of the day or the plan.
              // fix26.76: background caliber prose folds behind
              // the shared CaliberFold, original verbatim; legend
              // grams/% stay visible.
              CaliberFold(
                semanticsId: 'meal-detail-ring-fold',
                child: Text(
                  uiText(
                    Localizations.localeOf(context),
                    zh: '% 为占宏量供能比（蛋白/碳水 4、纤维 2、脂肪 9、酒精 7 kcal/g）',
                    hant: '% 為佔宏量供能比（蛋白/碳水 4、纖維 2、脂肪 9、酒精 7 kcal/g）',
                    es: '% = parte de la energía de macros (4/4/2/9/7 kcal/g)',
                    en: '% = share of macro energy (protein/carbs 4, fibre 2, fat 9, alcohol 7 kcal/g)',
                  ),
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: palette.textMuted),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Share label: a present macro under 0.5% is '<1%', never '0%'
/// (0% reads as absent); an explicit zero stays '0%'.
String _shareLabel(double pct, int rounded) =>
    pct > 0 && pct < 0.5 ? '<1%' : '$rounded%';

class _RingPainter extends CustomPainter {
  final List<(String, double?, double, Color)> segments;
  final double totalEnergy;
  final Color trackColor;

  _RingPainter(this.segments, this.totalEnergy, this.trackColor);

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 14.0;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = trackColor;
    canvas.drawArc(arcRect, 0, math.pi * 2, false, track);
    // 2px gap between adjacent segments (GY 2026-12-26
    // five-colour set): at the centreline radius, 2px of arc is
    // 2 / radius radians; each segment is inset by half the gap
    // on both sides so the track colour shows through. A single
    // segment stays a full ring. Order is unchanged.
    final drawn = segments.where((s) => s.$2 != null && s.$2! > 0).length;
    final centrelineRadius = (size.width - stroke) / 2;
    final gapAngle = drawn > 1 ? 2 / centrelineRadius : 0.0;
    var start = -math.pi / 2;
    for (final s in segments) {
      if (s.$2 == null || s.$2! <= 0) continue;
      final fullSweep = s.$2! * s.$3 / totalEnergy * math.pi * 2;
      // Never let the gap swallow a tiny segment entirely.
      final inset = math.min(gapAngle / 2, fullSweep / 4);
      final sweep = fullSweep - inset * 2;
      start += inset;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt
        ..color = s.$4;
      canvas.drawArc(arcRect, start, sweep, false, paint);
      // Glass: static highlight stripe along the outer third and a
      // soft shade along the inner edge (audit item 5). Radii are
      // offset from the segment centreline; no BackdropFilter.
      const highlightWidth = 4.5;
      final highlightRect = arcRect.inflate(
        stroke / 2 - highlightWidth / 2 - 1,
      );
      canvas.drawArc(
        highlightRect,
        start,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = highlightWidth
          ..strokeCap = StrokeCap.butt
          ..color = Colors.white.withValues(alpha: 0.35),
      );
      const shadeWidth = 3.0;
      final shadeRect = arcRect.deflate(stroke / 2 - shadeWidth / 2 - 0.5);
      canvas.drawArc(
        shadeRect,
        start,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = shadeWidth
          ..strokeCap = StrokeCap.butt
          ..color = Colors.black.withValues(alpha: 0.10),
      );
      start += sweep + inset;
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.segments != segments ||
      old.totalEnergy != totalEnergy ||
      old.trackColor != trackColor;
}
