import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/nutrient_bar_colors.dart';

/// Glass bar (GY 2027-01-01 UI recommendation package, superseding
/// the 2026-12-25/26 identity-colour scheme): 12dp high, measured
/// body one blue with a static vertical gradient + soft highlight
/// over the top third. A measured over-limit excess paints an
/// orange-red tail at the right end (width = excess share of the
/// total, capped so the blue body stays visible); the estimate
/// segment stays matte hatched with no highlight, so measured
/// (glossy) vs estimate (matte) reads as texture, not just hue.
/// The border and 100% tick stay neutral. No seven-level ticks
/// here; the graded scale lives in the 1-7 level panel.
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

/// Over-limit tail width (GY 2027-01-01): only a measured excess
/// in an alarm/soft-cap state paints a tail. Width is the excess
/// share of the measured total ((frac-1)/frac of the track, so
/// 110% -> ~9% tail, 200% -> 50%), at least 6dp so a small excess
/// stays visible, at most 60% so the blue body never disappears.
double glassBarTailWidth({
  required double measuredFraction,
  required double width,
  required NutrientAlarmState state,
}) {
  if (state != NutrientAlarmState.alarm &&
      state != NutrientAlarmState.softCap) {
    return 0;
  }
  if (measuredFraction <= 1 || width <= 0) return 0;
  final share = (measuredFraction - 1) / measuredFraction;
  return (width * share).clamp(6.0, width * 0.6);
}

class NutrientGlassBar extends StatelessWidget {
  /// Measured fraction of the bound (may exceed 1; clamped).
  final double measuredFraction;

  /// Estimate fraction appended after the measured segment.
  final double estimateFraction;

  final String nutrientId;
  final VoidCallback? onTap;

  /// Display state: alarm/soft-cap with a measured excess paints
  /// the orange-red tail; every other state keeps the blue body
  /// (estimate-over reads via hatch + short label, never a tail).
  final NutrientAlarmState state;

  const NutrientGlassBar({
    super.key,
    required this.measuredFraction,
    this.estimateFraction = 0,
    required this.nutrientId,
    this.onTap,
    this.state = NutrientAlarmState.ok,
  });

  static const double height = 12;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final body = nutrientBarBodyColor(brightness);
    final tail = nutrientBarTailColor(state, brightness);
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
        final tailW = tail == null
            ? 0.0
            : glassBarTailWidth(
                measuredFraction: measuredFraction,
                width: width,
                state: state,
              ).clamp(0.0, measuredW);
        final bodyW = measuredW - tailW;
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
                    if (bodyW > 0)
                      Container(
                        width: bodyW,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color.lerp(body, Colors.white, 0.28)!,
                              body,
                              Color.lerp(body, Colors.black, 0.14)!,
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
                    if (tailW > 0 && tail != null)
                      Container(
                        width: tailW,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color.lerp(tail, Colors.white, 0.22)!,
                              tail,
                              Color.lerp(tail, Colors.black, 0.14)!,
                            ],
                            stops: const [0, 0.45, 1],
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
