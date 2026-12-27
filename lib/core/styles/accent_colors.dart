import 'package:flutter/material.dart';

/// Seventeen hand-picked accent colours that read well as circular
/// swatches: the default low-saturation slate first (the accent screen
/// treats `first` as the no-custom-accent default), then NutriTier Sky
/// blue — the icon/logo colour, kept as an option but no longer the
/// default (GY 2026-12-26) — pastels, then warm/vivid alternatives. The
/// upstream green family is deliberately absent (a custom hue can still
/// be picked freely). Shared by the Settings accent-colour screen and
/// the onboarding "Other options" page.
const List<Color> accentPresetColors = <Color>[
  Color(0xFF475569), // default slate (matches AppPalette.light accent)
  Color(0xFF1573E0), // NutriTier Sky blue (icon colour, optional)
  Color(0xFF7AB8FF), // pastel sky
  Color(0xFF5B8DEF), // cornflower
  Color(0xFF4FB3D9), // pastel cyan-blue
  Color(0xFFB8A7E8), // pastel lavender
  Color(0xFF8E24AA), // violet
  Color(0xFF3949AB), // indigo
  Color(0xFFF2A7C3), // pastel pink
  Color(0xFFEC407A), // pink
  Color(0xFFD81B60), // magenta
  Color(0xFFE53935), // red
  Color(0xFFFF6F61), // coral
  Color(0xFFFB8C00), // orange
  Color(0xFFFFB300), // amber
  Color(0xFFFDD835), // yellow
  Color(0xFFF6C6A5), // pastel peach
];
