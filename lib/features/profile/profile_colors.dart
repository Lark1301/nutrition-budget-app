import 'package:flutter/material.dart';
import 'package:opennutritracker/core/domain/entity/user_bmi_entity.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';

/// 「我的」页配色定版 (GY 2026-12-26 23:42, build12):
/// colour is reserved for the BMI circle, the row icons and the Add
/// button; text and the bottom bar stay slate-neutral. Values are the
/// finalised table in profile-page-colors-20261226.md — fixed colours,
/// deliberately NOT following the user accent picker, and scoped to
/// the profile page / bottom bar so the global [AppPalette] (and every
/// other page) is untouched.
abstract final class ProfileColors {
  // Page / card / text.
  static const canvasLight = Color(0xFFFBFAF7);
  static const canvasDark = Color(0xFF12161A);
  static const cardLight = Color(0xFFFFFFFF);
  static const cardDark = Color(0xFF1C2228);
  static const titleLight = Color(0xFF232A2E);
  static const titleDark = Color(0xFFECF0F3);
  static const subtitleLight = Color(0xFF56655C);
  static const subtitleDark = Color(0xFFA7B4BC);

  // Bottom bar: selected slate, unselected = subtitle colour.
  static const navSelectedLight = Color(0xFF475569);
  static const navSelectedDark = Color(0xFFB9C4CE);

  // Add button: NutriTier Sky.
  static const addBackgroundLight = Color(0xFF1573E0);
  static const addSymbolLight = Color(0xFFFFFFFF);
  static const addBackgroundDark = Color(0xFF5AA5F5);
  static const addSymbolDark = Color(0xFF0B1D33);

  static Color canvas(bool dark) => dark ? canvasDark : canvasLight;
  static Color card(bool dark) => dark ? cardDark : cardLight;
  static Color title(bool dark) => dark ? titleDark : titleLight;
  static Color subtitle(bool dark) => dark ? subtitleDark : subtitleLight;
  static Color navSelected(bool dark) =>
      dark ? navSelectedDark : navSelectedLight;
  static Color addBackground(bool dark) =>
      dark ? addBackgroundDark : addBackgroundLight;
  static Color addSymbol(bool dark) => dark ? addSymbolDark : addSymbolLight;

  /// The profile page's palette: the table's canvas/card/text/slate
  /// over the app palette's remaining roles (border, shadow, macros).
  static AppPalette palette(bool dark) {
    final base = dark ? AppPalette.dark : AppPalette.light;
    return AppPalette(
      brightness: base.brightness,
      canvas: canvas(dark),
      surface: card(dark),
      surfaceMuted: base.surfaceMuted,
      border: base.border,
      shadow: base.shadow,
      accent: navSelected(dark),
      onAccent: base.onAccent,
      carbsColor: base.carbsColor,
      fatColor: base.fatColor,
      proteinColor: base.proteinColor,
      textStrong: title(dark),
      textMuted: subtitle(dark),
    );
  }
}

/// One BMI band's circle colours (fill / border / value text).
class BmiBandColors {
  final Color fill;
  final Color border;
  final Color value;
  const BmiBandColors(this.fill, this.border, this.value);
}

/// BMI circle colours by band. Overweight orange / obesity red are the
/// BMI health-status exception: circle only, classification text stays
/// neutral. Obesity classes I–III share the 肥胖 band.
BmiBandColors bmiBandColors(UserNutritionalStatus status, bool dark) {
  switch (status) {
    case UserNutritionalStatus.underWeight: // 偏瘦
      return dark
          ? const BmiBandColors(
              Color(0xFF14303F),
              Color(0xFF4FB0E3),
              Color(0xFFBFE4F7),
            )
          : const BmiBandColors(
              Color(0xFFE3F2FA),
              Color(0xFF1A78AE),
              Color(0xFF0F4A6E),
            );
    case UserNutritionalStatus.normalWeight: // 正常
      return dark
          ? const BmiBandColors(
              Color(0xFF172F21),
              Color(0xFF6DBA87),
              Color(0xFFC4E8D0),
            )
          : const BmiBandColors(
              Color(0xFFE6F2EA),
              Color(0xFF3F8B5A),
              Color(0xFF235235),
            );
    case UserNutritionalStatus.preObesity: // 超重
      return dark
          ? const BmiBandColors(
              Color(0xFF3A2610),
              Color(0xFFE59A4A),
              Color(0xFFFAD9B5),
            )
          : const BmiBandColors(
              Color(0xFFFCEEDF),
              Color(0xFFB85C0A),
              Color(0xFF7A3A00),
            );
    case UserNutritionalStatus.obesityClassI: // 肥胖
    case UserNutritionalStatus.obesityClassII:
    case UserNutritionalStatus.obesityClassIII:
      return dark
          ? const BmiBandColors(
              Color(0xFF3D1C21),
              Color(0xFFF77282),
              Color(0xFFFFD0D5),
            )
          : const BmiBandColors(
              Color(0xFFFDE8EA),
              Color(0xFFD92D45),
              Color(0xFF8E1526),
            );
  }
}

/// One profile row's icon tint (icon / chip background).
class ProfileRowTint {
  final Color icon;
  final Color background;
  const ProfileRowTint(this.icon, this.background);
}

/// The five tinted rows of the finalised table; every other row uses
/// [neutral] slate so colour stays reserved as the table intends.
abstract final class ProfileRowTints {
  static ProfileRowTint activity(bool dark) => dark
      ? const ProfileRowTint(Color(0xFF8FCBA2), Color(0xFF1D2F25))
      : const ProfileRowTint(Color(0xFF2C6B43), Color(0xFFE6F2EA));
  static ProfileRowTint goal(bool dark) => dark
      ? const ProfileRowTint(Color(0xFFCDA2F5), Color(0xFF2D2339))
      : const ProfileRowTint(Color(0xFF7B2CBF), Color(0xFFF3E9FC));
  static ProfileRowTint weeklyRate(bool dark) => dark
      ? const ProfileRowTint(Color(0xFFB9C4CE), Color(0xFF2A3138))
      : const ProfileRowTint(Color(0xFF475569), Color(0xFFE9ECF0));
  static ProfileRowTint weight(bool dark) => dark
      ? const ProfileRowTint(Color(0xFF8CC8EC), Color(0xFF1A2D3B))
      : const ProfileRowTint(Color(0xFF0F5F94), Color(0xFFE5F1FB));
  static ProfileRowTint targetWeight(bool dark) => dark
      ? const ProfileRowTint(Color(0xFFD9BD6A), Color(0xFF302A18))
      : const ProfileRowTint(Color(0xFF6F5200), Color(0xFFF6F0DC));

  /// Slate neutral for rows the table does not tint (same pair as the
  /// weekly-rate row, which is itself the slate row).
  static ProfileRowTint neutral(bool dark) => weeklyRate(dark);
}
