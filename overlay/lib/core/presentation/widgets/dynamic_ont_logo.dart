import 'package:flutter/material.dart';

/// NutriTier ouroboros logo (top-left of the home app bar).
///
/// The artwork is the same PNG as the app icon. Do NOT go back to
/// rendering `assets/icon/ont_logo_square.svg` with flutter_svg: that
/// SVG is a blue rounded rect plus an embedded base64 PNG, and
/// flutter_svg does not render embedded raster `<image>` elements —
/// only the blue rect showed, i.e. a plain blue square (GY spotted
/// this on the web build 2026-12-26).
class DynamicOntLogo extends StatelessWidget {
  const DynamicOntLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: Image.asset(
        'assets/icon/ont_logo_square_color_back_1024x1024.png',
        fit: BoxFit.cover,
      ),
    );
  }
}
