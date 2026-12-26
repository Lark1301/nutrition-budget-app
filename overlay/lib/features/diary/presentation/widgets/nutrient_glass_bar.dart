import 'package:flutter/material.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';

/// Glass identity bar (GY 2026-12-25/26): 12dp high, static
/// vertical gradient + a soft highlight over the top third of the
/// measured segment only. The estimate segment stays matte with a
/// sparse diagonal hatch and no highlight, so measured (glossy) vs
/// estimate (matte) reads as a texture difference, not just hue.
/// Status never recolours the fill; it draws the border and the
/// 100% budget tick at the right end (no seven-level ticks here —
/// the graded scale lives in the 1-7 level panel).
class NutrientGlassBar extends StatelessWidget {
  /// Measured fraction of the bound (may exceed 1; clamped).
  final double measuredFraction;

  /// Estimate fraction appended after the measured segment.
  final double estimateFraction;

  final String nutrientId;
  final NutrientAlarmState state;
  final VoidCallback? onTap;

  const NutrientGlassBar({
    super.key,
    required this.measuredFraction,
    this.estimateFraction = 0,
    required this.nutrientId,
    required this.state,
    this.onTap,
  });

  static const double height = 12;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final identity = nutrientIdentityColor(nutrientId, brightness);
    final stateColor = nutrientStateNumberColor(state, brightness);
    final track = theme.colorScheme.surfaceContainerHighest;
    final estimateColor = brightness == Brightness.dark
        ? NutrientStateColors.estimateDark
        : NutrientStateColors.estimateLight;

    final bar = LayoutBuilder(
      builder: (context, constraints) {
        // Border eats into the track; fractions use the inner width
        // or a full bar overflows the Row by the border width.
        final borderWidth = stateColor == null ? 0.5 : 1.2;
        final width = constraints.maxWidth - borderWidth * 2;
        final measuredW = measuredFraction.clamp(0.0, 1.0) * width;
        final combinedW =
            (measuredFraction + estimateFraction).clamp(0.0, 1.0) * width;
        final estimateW = (combinedW - measuredW).clamp(0.0, width);
        return Container(
          height: height,
          decoration: BoxDecoration(
            color: track,
            borderRadius: BorderRadius.circular(height / 2),
            border: Border.all(
              color: stateColor ?? theme.colorScheme.outlineVariant,
              width: borderWidth,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(height / 2),
            child: Stack(
              children: [
                Row(
                  children: [
                    if (measuredW > 0)
                      Container(
                        width: measuredW,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color.lerp(identity, Colors.white, 0.28)!,
                              identity,
                              Color.lerp(identity, Colors.black, 0.14)!,
                            ],
                            stops: const [0, 0.45, 1],
                          ),
                        ),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: Container(
                            height: height / 3,
                            color: Colors.white.withValues(alpha: 0.16),
                          ),
                        ),
                      ),
                    if (estimateW > 0)
                      SizedBox(
                        width: estimateW,
                        child: CustomPaint(
                          painter: _MatteHatchPainter(estimateColor),
                          size: Size(estimateW, height),
                        ),
                      ),
                  ],
                ),
                // 100% budget line: a tick at the right end of the
                // track, state-coloured when over / estimate-over.
                Positioned(
                  right: 1,
                  top: 1,
                  bottom: 1,
                  child: Container(
                    width: 2,
                    color:
                        stateColor ??
                        theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.45,
                        ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (onTap == null) return bar;
    return Semantics(
      identifier: 'nutrient-bar-$nutrientId',
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(height / 2),
        child: bar,
      ),
    );
  }
}

/// Sparse matte hatch for the estimate segment: wide spacing so it
/// reads as "different kind of number" at 12dp height, no gloss.
class _MatteHatchPainter extends CustomPainter {
  final Color color;
  const _MatteHatchPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = color.withValues(alpha: 0.18),
    );
    final stripe = Paint()
      ..color = color.withValues(alpha: 0.75)
      ..strokeWidth = 1.5;
    for (var x = -size.height; x < size.width; x += 9) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        stripe,
      );
    }
  }

  @override
  bool shouldRepaint(_MatteHatchPainter old) => old.color != color;
}

/// Dashed vertical guide for parent/child nutrient rows.
class DashedGuide extends StatelessWidget {
  final double height;
  const DashedGuide({super.key, this.height = 18});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(1, height),
      painter: _DashedLinePainter(
        Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color;
  const _DashedLinePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var y = 0.0; y < size.height; y += 6) {
      canvas.drawLine(
        Offset(0, y),
        Offset(0, (y + 3).clamp(0, size.height)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter old) => old.color != color;
}
