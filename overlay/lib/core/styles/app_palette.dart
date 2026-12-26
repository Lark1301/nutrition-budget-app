import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The palette behind the calm friendly-flat redesign.
///
/// A warm near-white canvas with neutral warm-grey tints carries the app;
/// depth comes from hairline borders and soft shadows, not colour. There
/// is no theme colour spread across the UI (GY 2026-12-26): NutriTier Sky
/// blue #1573E0 is the icon/logo (ouroboros) colour only, like WhatsApp
/// green, and stays available in the accent picker but is not the default.
/// The default [accent] is a low-saturation slate (Cronometer-like clinical
/// neutral), user-overridable via the accent picker / Material You; a
/// stored user accent is never migrated. Colour identity lives in the
/// pastel family instead: lavender/pink containers (see [colorScheme]),
/// the fixed macro colours ([MacroColors]) and the nutrient
/// panel's pastel identity fills.
/// The one definition of the macro colours: the five-colour set
/// finalised by GY 2026-12-26 21:52 — protein #1F8FCE, carbs
/// #AA6B14, fat #F24157, alcohol #A648F1, fibre #3F8B5A — one
/// hex per nutrient, the SAME on light and dark. Each of the five
/// keeps >= 3:1 against both panel tracks (light #E9EDEA, dark
/// #2A3138; measured minimum 3.02:1), so the nutrient panel's
/// identity fills for these five read these constants too — no
/// surface keeps its own copy. [AppPalette] (merged page), the
/// trends stacked bars, the meal energy ring, the macro split
/// dialog and the panel identity fills all share this definition
/// (see nutrient_bar_colors.dart). Adjacent segments in stacked
/// bars / the energy ring are separated by a 2px track-colour gap
/// plus text legend labels, so neighbouring hues never rely on
/// colour alone.
abstract final class MacroColors {
  static const proteinLight = Color(0xFF1F8FCE);
  static const proteinDark = Color(0xFF1F8FCE); // same hex, dark
  static const carbsLight = Color(0xFFAA6B14);
  static const carbsDark = Color(0xFFAA6B14); // same hex, dark
  static const fatLight = Color(0xFFF24157);
  static const fatDark = Color(0xFFF24157); // same hex, dark
  static const alcoholLight = Color(0xFFA648F1);
  static const alcoholDark = Color(0xFFA648F1); // same hex, dark
  static const fibreLight = Color(0xFF3F8B5A);
  static const fibreDark = Color(0xFF3F8B5A); // same hex, dark

  static Color protein(Brightness b) =>
      b == Brightness.dark ? proteinDark : proteinLight;
  static Color carbs(Brightness b) =>
      b == Brightness.dark ? carbsDark : carbsLight;
  static Color fat(Brightness b) => b == Brightness.dark ? fatDark : fatLight;
  static Color fibre(Brightness b) =>
      b == Brightness.dark ? fibreDark : fibreLight;
  static Color alcohol(Brightness b) =>
      b == Brightness.dark ? alcoholDark : alcoholLight;
}

class AppPalette {
  final Brightness brightness;
  final Color canvas; // scaffold background
  final Color surface; // cards / sheets
  final Color surfaceMuted; // secondary fills, track backgrounds
  final Color border; // hairline outline
  final Color shadow; // soft shadow colour
  final Color accent; // the one vivid colour (overridable)
  final Color onAccent;
  final Color carbsColor;
  final Color fatColor;
  final Color proteinColor;
  final Color textStrong;
  final Color textMuted;

  const AppPalette({
    required this.brightness,
    required this.canvas,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.shadow,
    required this.accent,
    required this.onAccent,
    required this.carbsColor,
    required this.fatColor,
    required this.proteinColor,
    required this.textStrong,
    required this.textMuted,
  });

  Color get carbs => carbsColor;
  Color get fat => fatColor;
  Color get protein => proteinColor;

  static const light = AppPalette(
    brightness: Brightness.light,
    // Warm-neutral canvas/surfaceMuted/border (no blue tint). Identity
    // bar fills keep >= 3.19:1 against surfaceMuted as track.
    canvas: Color(0xFFFBFAF7),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF0EEE7),
    border: Color(0xFFDFDAD0),
    shadow: Color(0x14252B28),
    // Default accent: deep slate #475569 (HSL saturation 0.19 vs Sky
    // blue's 0.83). White-on-accent and accent-as-text on surface are
    // both 7.58:1, on canvas 7.26:1, on primaryContainer 5.95:1 (AA).
    accent: Color(0xFF475569),
    onAccent: Color(0xFFFFFFFF),
    carbsColor: MacroColors.carbsLight,
    fatColor: MacroColors.fatLight,
    proteinColor: MacroColors.proteinLight,
    textStrong: Color(0xFF252B28),
    // 6.07:1 on surface, 5.82:1 on canvas, 5.23:1 on surfaceMuted: AA.
    textMuted: Color(0xFF5A655E),
  );

  static const dark = AppPalette(
    brightness: Brightness.dark,
    // Neutral warm-charcoal surfaces (no navy tint). Panel status
    // numbers keep >= 5.09:1 on surface; identity fills >= 4.78:1
    // against surfaceMuted as track.
    canvas: Color(0xFF161816),
    surface: Color(0xFF1F2220),
    surfaceMuted: Color(0xFF2B2F2C),
    border: Color(0xFF3C423E),
    shadow: Color(0x33000000),
    // Light slate #B9C4CE: 9.06:1 as text on surface, 10.07:1 on
    // canvas; onAccent #232A30 on it is 8.20:1 — well past WCAG AA.
    accent: Color(0xFFB9C4CE),
    onAccent: Color(0xFF232A30),
    carbsColor: MacroColors.carbsDark,
    fatColor: MacroColors.fatDark,
    proteinColor: MacroColors.proteinDark,
    textStrong: Color(0xFFF2F0EA),
    // 8.48:1 on surface, 7.18:1 on surfaceMuted: AA for body text.
    textMuted: Color(0xFFB9BEB5),
  );

  /// Returns a copy with the accent swapped for [newAccent] (accent picker or a
  /// harmonized Material You primary). The neutral canvas, surfaces and macro
  /// colours are untouched, so only the one vivid role follows the user.
  /// The text colour on the accent comes from [readableOn].
  AppPalette withAccent(Color newAccent) {
    final onNew = readableOn(newAccent);
    return AppPalette(
      brightness: brightness,
      canvas: canvas,
      surface: surface,
      surfaceMuted: surfaceMuted,
      border: border,
      shadow: shadow,
      accent: newAccent,
      onAccent: onNew,
      carbsColor: carbsColor,
      fatColor: fatColor,
      proteinColor: proteinColor,
      textStrong: textStrong,
      textMuted: textMuted,
    );
  }

  /// The text or icon colour for content drawn on [background]: whichever of
  /// white or the warm dark ink gives the higher WCAG contrast ratio. When
  /// neither reaches AA (4.5:1), as on red, teal, blue and pink, pure black
  /// replaces the ink: white or black always reaches at least 4.58:1.
  static Color readableOn(Color background) {
    const darkInk = Color(0xFF20201C);
    const black = Color(0xFF000000);
    final white = _contrastRatio(Colors.white, background);
    final ink = _contrastRatio(darkInk, background);
    if (math.max(white, ink) >= 4.5) {
      return white >= ink ? Colors.white : darkInk;
    }
    return white >= _contrastRatio(black, background) ? Colors.white : black;
  }

  /// [foreground] kept when it already meets WCAG AA (4.5:1) on
  /// [background], otherwise replaced by [readableOn]. Label capsules
  /// route through this so no foreground/background pairing — accent,
  /// error container, muted tint, user-picked accent — can render
  /// text the colour of its capsule (GY 2026-12-26 build16 report).
  static Color readableForeground(Color foreground, Color background) {
    return _contrastRatio(foreground, background) >= 4.5
        ? foreground
        : readableOn(background);
  }

  /// WCAG 2.x contrast ratio between two opaque colours.
  static double _contrastRatio(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
  }

  ColorScheme get colorScheme => ColorScheme(
    brightness: brightness,
    primary: accent,
    onPrimary: onAccent,
    // Pastel tint of the accent (selected chips/cards, avatar, logo disc)
    // with strong text on it, instead of a second block of vivid colour.
    // With the default slate this is #E2E4E7 light / #4A4F51 dark;
    // accent-as-text (selected nav label) on it is 5.95:1 / 4.69:1.
    // Dark alpha 0.28 (was 0.32, which put the old Sky label at 3.86:1).
    primaryContainer: Color.alphaBlend(
      accent.withValues(alpha: brightness == Brightness.light ? 0.16 : 0.28),
      surface,
    ),
    onPrimaryContainer: textStrong,
    secondary: proteinColor,
    onSecondary: readableOn(proteinColor),
    // Pastel lavender / pink containers: NutriTier's secondary signature,
    // fixed whatever accent is picked. textStrong on them is >11:1 light,
    // >9:1 dark.
    secondaryContainer: brightness == Brightness.light
        ? const Color(0xFFF0E9FB)
        : const Color(0xFF2E2A4A),
    onSecondaryContainer: textStrong,
    tertiary: carbsColor,
    onTertiary: readableOn(carbsColor),
    tertiaryContainer: brightness == Brightness.light
        ? const Color(0xFFFDE8F1)
        : const Color(0xFF3D2436),
    onTertiaryContainer: textStrong,
    error: brightness == Brightness.light
        ? const Color(0xFFC4453A)
        : const Color(0xFFFFB4AB),
    onError: brightness == Brightness.light
        ? Colors.white
        : const Color(0xFF690005),
    // Explicit container pair, pastel pink with dark-red text in both
    // modes (>7:1). Left unset, ColorScheme falls back to error/onError,
    // so a future error-colour change could silently pair a capsule
    // background with same-colour text.
    errorContainer: brightness == Brightness.light
        ? const Color(0xFFF9DEDC)
        : const Color(0xFFF2B8B5),
    onErrorContainer: const Color(0xFF690005),
    surface: surface,
    onSurface: textStrong,
    surfaceContainerLowest: canvas,
    surfaceContainerLow: canvas,
    surfaceContainer: surfaceMuted,
    surfaceContainerHigh: surfaceMuted,
    surfaceContainerHighest: surfaceMuted,
    onSurfaceVariant: textMuted,
    outline: border,
    outlineVariant: border,
    surfaceTint: Colors.transparent,
    shadow: shadow,
  );
}
