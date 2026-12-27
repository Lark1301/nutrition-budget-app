import 'package:flutter/material.dart';
import 'package:opennutritracker/features/profile/profile_colors.dart';

/// Icon tints for the five Units & Energy rows (BUILD-16), following
/// the BUILD-14 profile-page tint implementation: each row gets an
/// icon colour on a soft chip background, as a light/dark pair, and
/// every pair clears 3:1 contrast (asserted in
/// build16_settings_tints_test). Height and body weight reuse the
/// profile page's height/weight hues so the same concept keeps the
/// same colour across pages; food units, energy and the default
/// weight/volume row take hues kept apart from those two and from
/// the BMI warning orange/red (green / terracotta / indigo).
abstract final class SettingsRowTints {
  /// 食物单位 — green (kitchen/food).
  static ProfileRowTint foodUnits(bool dark) => dark
      ? const ProfileRowTint(Color(0xFF8FCBA2), Color(0xFF1D2F25))
      : const ProfileRowTint(Color(0xFF2C6B43), Color(0xFFE6F2EA));

  /// 身高单位 — plum, same pair as the profile height row.
  static ProfileRowTint heightUnits(bool dark) => ProfileRowTints.height(dark);

  /// 体重单位 — blue, same pair as the profile weight row.
  static ProfileRowTint bodyWeightUnit(bool dark) =>
      ProfileRowTints.weight(dark);

  /// 能量单位 — muted terracotta for the flame, kept clear of the
  /// saturated warning orange/red band.
  static ProfileRowTint energyUnit(bool dark) => dark
      ? const ProfileRowTint(Color(0xFFF0B48F), Color(0xFF372015))
      : const ProfileRowTint(Color(0xFF9A4416), Color(0xFFFBE9DE));

  /// 默认重量/体积（默认原始食物单位）— indigo for the ruler.
  static ProfileRowTint defaultRawFoodUnits(bool dark) => dark
      ? const ProfileRowTint(Color(0xFFADA8E6), Color(0xFF1D1B37))
      : const ProfileRowTint(Color(0xFF4636B8), Color(0xFFE7E5F6));
}
