import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/utils/extensions.dart';
import 'package:opennutritracker/features/meal_detail/presentation/widgets/meal_detail_nutriments_table.dart';

/// Energy-share ring: protein / net carbs / fiber / fat.
/// Energy factors 4 / 4 / 2 / 9 kcal per gram. A macro the food lacks
/// (null) is omitted from the ring, never drawn as zero. All gram values
/// are the current-portion totals, so the ring centre and legend follow
/// quantity/unit changes live (shares themselves are portion-invariant).
class MealEnergyRing extends StatelessWidget {
  final double totalKcal;
  final double? proteinG;
  final double? carbsG;
  final double? fiberG;
  final double? fatG;
  final String proteinLabel;
  final String carbsLabel;
  final String fiberLabel;
  final String fatLabel;

  const MealEnergyRing({
    super.key,
    required this.totalKcal,
    required this.proteinG,
    required this.carbsG,
    required this.fiberG,
    required this.fatG,
    required this.proteinLabel,
    required this.carbsLabel,
    required this.fiberLabel,
    required this.fatLabel,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    final netCarbsG = (carbsG == null)
        ? null
        : math.max(0.0, carbsG! - (fiberG ?? 0));
    final segments = <(String, double?, double, Color)>[
      (proteinLabel, proteinG, 4, palette.protein),
      (carbsLabel, netCarbsG, 4, palette.carbs),
      (fiberLabel, fiberG, 2, const Color(0xFF9B8BD4)),
      (fatLabel, fatG, 9, palette.fat),
    ];
    final totalEnergy = segments.fold<double>(
      0,
      (sum, s) => sum + (s.$2 == null ? 0 : s.$2! * s.$3),
    );
    if (totalEnergy <= 0) return const SizedBox.shrink();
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
                    totalKcal.round().toString(),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'kcal',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: palette.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 24),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final s in segments)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: s.$4,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      s.$2 == null
                          ? '${s.$1} $missingNutrientPlaceholder'
                          : '${s.$1} ${s.$2!.roundToPrecision(1)} g'
                                ' · ${(s.$2! * s.$3 / totalEnergy * 100).round()}%',
                    ),
                  ],
                ),
              ),
            Text(
              '纤维按 2 kcal/g',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: palette.textMuted),
            ),
          ],
        ),
      ],
    );
  }
}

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
    var start = -math.pi / 2;
    for (final s in segments) {
      if (s.$2 == null || s.$2! <= 0) continue;
      final sweep = s.$2! * s.$3 / totalEnergy * math.pi * 2;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt
        ..color = s.$4;
      canvas.drawArc(arcRect, start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.segments != segments || old.totalEnergy != totalEnergy;
}
