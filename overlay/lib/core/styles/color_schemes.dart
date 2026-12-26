import 'package:flutter/material.dart';

///
/// Low-saturation slate default accent + pastel static schemes, mirroring
/// [AppPalette] (the live theme source). Kept for callers that need a plain
/// [ColorScheme] without a palette; values must stay in step with
/// app_palette.dart. NutriTier Sky blue #1573E0 is the icon/logo colour
/// only and no longer appears here; the upstream deep-green scheme is
/// likewise gone.
///
const lightColorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF475569),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFE2E4E7),
  onPrimaryContainer: Color(0xFF252B28),
  secondary: Color(0xFF6A5ACD),
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFF0E9FB),
  onSecondaryContainer: Color(0xFF3D2E7A),
  tertiary: Color(0xFFB83A6B),
  onTertiary: Color(0xFFFFFFFF),
  tertiaryContainer: Color(0xFFFDE8F1),
  onTertiaryContainer: Color(0xFF5C1030),
  error: Color(0xFFBA1A1A),
  errorContainer: Color(0xFFFFDAD6),
  onError: Color(0xFFFFFFFF),
  onErrorContainer: Color(0xFF410002),
  surface: Color(0xFFFFFFFF),
  onSurface: Color(0xFF252B28),
  surfaceContainerHighest: Color(0xFFF0EEE7),
  onSurfaceVariant: Color(0xFF5A655E),
  outline: Color(0xFF757D76),
  onInverseSurface: Color(0xFFF2F0EA),
  inverseSurface: Color(0xFF252B28),
  inversePrimary: Color(0xFFB9C4CE),
  shadow: Color(0xFF000000),
  surfaceTint: Color(0xFF475569),
  outlineVariant: Color(0xFFDFDAD0),
  scrim: Color(0xFF000000),
);

const darkColorScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFFB9C4CE),
  onPrimary: Color(0xFF232A30),
  primaryContainer: Color(0xFF4A4F51),
  onPrimaryContainer: Color(0xFFF2F0EA),
  secondary: Color(0xFFC4B5FD),
  onSecondary: Color(0xFF1E1440),
  secondaryContainer: Color(0xFF2E2A4A),
  onSecondaryContainer: Color(0xFFE4DEFB),
  tertiary: Color(0xFFF9A8C9),
  onTertiary: Color(0xFF2E0A1A),
  tertiaryContainer: Color(0xFF3D2436),
  onTertiaryContainer: Color(0xFFFBDCE8),
  error: Color(0xFFFFB4AB),
  errorContainer: Color(0xFF93000A),
  onError: Color(0xFF690005),
  onErrorContainer: Color(0xFFFFDAD6),
  surface: Color(0xFF1F2220),
  onSurface: Color(0xFFF2F0EA),
  surfaceContainerHighest: Color(0xFF2B2F2C),
  onSurfaceVariant: Color(0xFFB9BEB5),
  outline: Color(0xFF9AA39B),
  onInverseSurface: Color(0xFF252B28),
  inverseSurface: Color(0xFFF2F0EA),
  inversePrimary: Color(0xFF475569),
  shadow: Color(0xFF000000),
  surfaceTint: Color(0xFFB9C4CE),
  outlineVariant: Color(0xFF3C423E),
  scrim: Color(0xFF000000),
);
