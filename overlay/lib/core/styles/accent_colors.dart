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

/// Display names for [accentPresetColors], same order
/// (zh, hant, es, en) — all four shipped languages, so no ARB
/// key is missing for these. The settings accent row and the
/// accent picker show the current colour by name + swatch — a
/// bare swatch left users unable to tell which colour was
/// selected (audit-20261227-17 residual item 5). Fallback,
/// stated plainly: a locale outside zh/hant/es gets the English
/// name; a free-picked custom colour has no name and callers
/// show its hex instead.
const List<(String, String, String, String)> accentPresetNames = [
  ('默认石板灰', '預設石板灰', 'Gris pizarra (predeterminado)', 'Default slate'),
  (
    'NutriTier Sky 蓝',
    'NutriTier Sky 藍',
    'Azul NutriTier Sky',
    'NutriTier Sky blue',
  ),
  ('粉蓝', '粉藍', 'Celeste pastel', 'Pastel sky'),
  ('矢车菊蓝', '矢車菊藍', 'Azul aciano', 'Cornflower'),
  ('青蓝', '青藍', 'Cian azulado', 'Pastel cyan-blue'),
  ('薰衣草紫', '薰衣草紫', 'Lavanda pastel', 'Pastel lavender'),
  ('紫罗兰', '紫羅蘭', 'Violeta', 'Violet'),
  ('靛蓝', '靛藍', 'Índigo', 'Indigo'),
  ('粉红', '粉紅', 'Rosa pastel', 'Pastel pink'),
  ('玫粉', '玫粉', 'Rosa', 'Pink'),
  ('品红', '品紅', 'Magenta', 'Magenta'),
  ('红', '紅', 'Rojo', 'Red'),
  ('珊瑚红', '珊瑚紅', 'Coral', 'Coral'),
  ('橙', '橙', 'Naranja', 'Orange'),
  ('琥珀黄', '琥珀黃', 'Ámbar', 'Amber'),
  ('黄', '黃', 'Amarillo', 'Yellow'),
  ('蜜桃粉', '蜜桃粉', 'Melocotón pastel', 'Pastel peach'),
];

/// Name of [color] when it is a preset, in [locale]'s language;
/// null for a free-picked custom colour (caller shows its hex).
String? accentPresetName(Color color, Locale locale) {
  final index = accentPresetColors.indexWhere(
    (c) => c.toARGB32() == color.toARGB32(),
  );
  if (index < 0) return null;
  final names = accentPresetNames[index];
  final hant =
      locale.languageCode == 'zh' &&
      (locale.scriptCode == 'Hant' ||
          const {'TW', 'HK', 'MO'}.contains(locale.countryCode));
  return switch (locale.languageCode) {
    'zh' => hant ? names.$2 : names.$1,
    'es' => names.$3,
    _ => names.$4,
  };
}

/// `#RRGGBB` for a stored accent value.
String accentHex(int argb) =>
    '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
