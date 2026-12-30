import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';

/// Glass identity bar (GY 2026-12-25/26): 12dp high, static
/// vertical gradient + a soft highlight over the top third of the
/// measured segment only. The estimate segment stays matte with a
/// sparse diagonal hatch and no highlight, so measured (glossy) vs
/// estimate (matte) reads as a texture difference, not just hue.
/// Status never recolours the fill, the border, or the 100% budget
/// tick (GY 2026-12-26: the coloured number is signal enough) —
/// this widget takes no state at all, so the frame cannot change
/// colour. No seven-level ticks here; the graded scale lives in
/// the 1-7 level panel.
/// Display scale for no-bound rows (BUILD-13): alcohol has no
/// safe amount and cholesterol no EFSA cap, so a full-width bar
/// for any nonzero amount read as "at the limit". The bar scales
/// against a REFERENCE amount (alcohol 20g, cholesterol 300mg —
/// display references only, never limits), clamped at full
/// width. BUILD-15 removed the alcohol 20g reference wording
/// from the row text; only cholesterol still labels its
/// reference.
double noBoundReferenceFraction(String nutrientId, double total) {
  final reference = switch (nutrientId) {
    'alcohol' => 20.0,
    'cholesterol' => 300.0,
    _ => null,
  };
  if (reference == null) return total > 0 ? 1.0 : 0.0;
  return (total / reference).clamp(0.0, 1.0);
}

/// Row-text reference wording. Alcohol's 20g reference line was
/// removed in BUILD-15 (the bar still scales against it; the row
/// no longer prints it). Cholesterol keeps its labelled 300mg
/// reference.
String? noBoundReferenceLabelZh(String nutrientId) => switch (nutrientId) {
  'cholesterol' => '无官方上限，条长参照300mg（非上限）',
  _ => null,
};

/// Locale-aware twin (fix26.48, row27): es/en rows never show
/// the Chinese reference wording; Traditional gets its own.
String? noBoundReferenceLabel(Locale locale, String nutrientId) {
  if (nutrientId != 'cholesterol') return null;
  return budgetPanelText(
    locale,
    '无官方上限，条长参照300mg（非上限）',
    'sin tope oficial, barra referida a 300 mg (no es un tope)',
    'no official cap, bar scaled to 300 mg reference (not a cap)',
    hant: '無官方上限，條長參照300mg（非上限）',
  );
}

/// Segment widths for [NutrientGlassBar] (BUILD-17 P1,
/// audit-20261227-16 item 12): the matte estimate hatch NEVER fills
/// the track. An estimate/unknown row whose estimate reaches or
/// passes the bound used to hatch edge-to-edge and read as "at the
/// limit"; now the hatch end stops short of the 100% tick, leaving
/// track visible, so full-width always means measured. The hatch
/// still shows the estimate proportion below that cap; the exact
/// estimate amount and missing-item count stay in the row text
/// (panel side). A measured segment may fill the track — that is a
/// real measured total at/over the bound.
({double measured, double estimate}) glassBarSegmentWidths({
  required double measuredFraction,
  required double estimateFraction,
  required double width,
}) {
  final measured = measuredFraction.clamp(0.0, 1.0) * width;
  if (estimateFraction <= 0 || measured >= width) {
    return (measured: measured, estimate: 0);
  }
  // Reserve the last stretch of track (at least the tick zone) so
  // hatch can never touch the end: 8% of the track, min 10dp,
  // but never more than half of a very narrow bar.
  final reserve = (width * 0.08).clamp(10.0, width / 2);
  final hatchEndCap = width - reserve;
  final combined =
      (measuredFraction + estimateFraction).clamp(0.0, 1.0) * width;
  final hatchEnd = combined < hatchEndCap ? combined : hatchEndCap;
  final estimate = (hatchEnd - measured).clamp(0.0, width);
  return (measured: measured, estimate: estimate);
}

class NutrientGlassBar extends StatelessWidget {
  /// Measured fraction of the bound (may exceed 1; clamped).
  final double measuredFraction;

  /// Estimate fraction appended after the measured segment.
  final double estimateFraction;

  final String nutrientId;
  final VoidCallback? onTap;

  const NutrientGlassBar({
    super.key,
    required this.measuredFraction,
    this.estimateFraction = 0,
    required this.nutrientId,
    this.onTap,
  });

  static const double height = 12;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final identity = nutrientIdentityColor(nutrientId, brightness);
    final track = theme.colorScheme.surfaceContainerHighest;
    final estimateColor = brightness == Brightness.dark
        ? NutrientStateColors.estimateDark
        : NutrientStateColors.estimateLight;

    final bar = LayoutBuilder(
      builder: (context, constraints) {
        // Border eats into the track; fractions use the inner width
        // or a full bar overflows the Row by the border width. The
        // border is always the neutral outline, whatever the state.
        const borderWidth = 0.5;
        final width = constraints.maxWidth - borderWidth * 2;
        final segments = glassBarSegmentWidths(
          measuredFraction: measuredFraction,
          estimateFraction: estimateFraction,
          width: width,
        );
        final measuredW = segments.measured;
        final estimateW = segments.estimate;
        return Container(
          height: height,
          decoration: BoxDecoration(
            color: track,
            borderRadius: BorderRadius.circular(height / 2),
            border: Border.all(
              color: theme.colorScheme.outlineVariant,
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
                // 100% budget line: a neutral tick at the right end
                // of the track, same colour in every state.
                Positioned(
                  right: 1,
                  top: 1,
                  bottom: 1,
                  child: Container(
                    width: 2,
                    color: theme.colorScheme.onSurfaceVariant.withValues(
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

/// Amount fraction + percentage on their own line under the
/// nutrient name (GY 2026-12-26): the fraction (e.g.
/// `2,379 / 2,000 mg`) in muted text, the percentage bold in the
/// state colour — the only place status colour shows. Nothing
/// truncates: a long fraction wraps in full instead of
/// ellipsising (the one-line layout hid bound text behind …).
/// Right-aligned under the name (GY 2026-12-26).
/// No per-row 含估算 label: the panel legend already explains
/// the matte hatch means estimate.
class NutrientAmountLine extends StatelessWidget {
  final String amountText;

  /// Optional muted qualifier before the percentage, e.g. 占上限.
  final String? percentLabel;
  final String? percentValue;
  final NutrientAlarmState state;

  const NutrientAmountLine({
    super.key,
    required this.amountText,
    this.percentLabel,
    this.percentValue,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final percentColor =
        nutrientStateNumberColor(state, theme.brightness) ??
        theme.colorScheme.onSurface;
    // Right-edge estimate-label clipping (BUILD-12 batch C): the
    // old Wrap sized itself to its children, so a long
    // measured+estimate amount at large text scales could push
    // the percentage flush against (or past) the card edge,
    // where the card's rounded clip ate its right glyphs. Now
    // the percentage is a fixed trailing child that can never be
    // pushed out, the amount is Flexible and wraps inside the
    // remaining width (never ellipsised), and the whole line
    // keeps an 8dp right inset inside the card padding.
    // fix26.6: stack amount over percent — side-by-side Row with
    // centered percent collided with wrapped amount lines
    // (weekly sodium row screenshot).
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            amountText,
            textAlign: TextAlign.right,
            softWrap: true,
            overflow: TextOverflow.visible,
            style: TextStyle(color: muted),
          ),
          if (percentValue != null)
            Text.rich(
              TextSpan(
                children: [
                  if (percentLabel != null)
                    TextSpan(
                      // fix26.10: 'of range top16%' read crowded.
                      text: '$percentLabel ',
                      style: TextStyle(color: muted),
                    ),
                  TextSpan(
                    text: percentValue,
                    style: TextStyle(
                      color: percentColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.right,
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
        ],
      ),
    );
  }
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
