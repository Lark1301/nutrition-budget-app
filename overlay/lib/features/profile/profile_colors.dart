import 'package:flutter/material.dart';
import 'package:opennutritracker/core/domain/entity/user_bmi_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_gender_entity.dart';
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

/// Row icon tints. The first five are the finalised build12 table;
/// the lower-half rows (weight history … recipes, plus the calorie
/// taper switch) were added in BUILD-14 P1-A so the whole page reads
/// consistently. Hues are kept apart from the upper five and from
/// the BMI warning orange/red: teal / indigo / cyan / plum / olive /
/// lavender / cocoa / wine. Every icon/background pair clears 3:1
/// contrast in both themes (asserted in profile_row_tints_test).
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

  // ---- Lower half (BUILD-14 P1-A) ----

  /// 体重历史 — teal (activity is green, weight is blue).
  static ProfileRowTint weightHistory(bool dark) => dark
      ? const ProfileRowTint(Color(0xFFA8E6E1), Color(0xFF1B3735))
      : const ProfileRowTint(Color(0xFF1B7E76), Color(0xFFE5F5F4));

  /// 断食 — indigo (goal is violet, weight is blue).
  static ProfileRowTint fasting(bool dark) => dark
      ? const ProfileRowTint(Color(0xFFADA8E6), Color(0xFF1D1B37))
      : const ProfileRowTint(Color(0xFF4636B8), Color(0xFFE7E5F6));

  /// 饮水 — cyan (brighter and greener than the weight row's blue).
  static ProfileRowTint water(bool dark) => dark
      ? const ProfileRowTint(Color(0xFFA8D9E6), Color(0xFF1B3137))
      : const ProfileRowTint(Color(0xFF0A7C86), Color(0xFFE4F2F7));

  /// 身高 — plum.
  static ProfileRowTint height(bool dark) => dark
      ? const ProfileRowTint(Color(0xFFE6A8D1), Color(0xFF371B2E))
      : const ProfileRowTint(Color(0xFF7E1B5D), Color(0xFFF5E5F0));

  /// 年龄 — olive (target weight is gold, activity is green).
  static ProfileRowTint age(bool dark) => dark
      ? const ProfileRowTint(Color(0xFFCCE6A8), Color(0xFF2B371B))
      : const ProfileRowTint(Color(0xFF4F7517), Color(0xFFEEF5E5));

  /// 性别 — lavender chip; the icon itself keeps the gender colour
  /// (see [genderIconColor]), so this pair's icon colour is only a
  /// fallback for a plain icon.
  static ProfileRowTint gender(bool dark) => dark
      ? const ProfileRowTint(Color(0xFFC39BD3), Color(0xFF262033))
      : const ProfileRowTint(Color(0xFF8E44AD), Color(0xFFF1EAF7));

  /// 食谱 — cocoa (warm brown, kept clear of the warning orange/red).
  static ProfileRowTint recipes(bool dark) => dark
      ? const ProfileRowTint(Color(0xFFE6C2A8), Color(0xFF37261B))
      : const ProfileRowTint(Color(0xFF7E441B), Color(0xFFF5ECE5));

  /// 热量递减开关 — muted wine.
  static ProfileRowTint calorieTaper(bool dark) => dark
      ? const ProfileRowTint(Color(0xFFE6A8AD), Color(0xFF371B1D))
      : const ProfileRowTint(Color(0xFF8C2B3A), Color(0xFFF7E8EA));

  /// Slate neutral for rows the table does not tint (same pair as the
  /// weekly-rate row, which is itself the slate row).
  static ProfileRowTint neutral(bool dark) => weeklyRate(dark);
}

/// Gender icon colour on the [ProfileRowTints.gender] chip. Dark mode
/// keeps the original pastel gender colours (they clear 3:1 on the
/// deep lavender chip); on the pale light chip the pastels would sit
/// at ~1.5:1, so light mode uses a deeper shade of the same hue.
Color genderIconColor(UserGenderEntity gender, bool dark) {
  if (dark) return gender.getColor();
  return switch (gender) {
    UserGenderEntity.male => const Color(0xFF14749E),
    UserGenderEntity.female => const Color(0xFFC2436B),
    UserGenderEntity.nonBinary => const Color(0xFF8E44AD),
  };
}
