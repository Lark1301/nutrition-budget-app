import 'package:flutter/material.dart';
import 'package:opennutritracker/features/profile/profile_colors.dart';

/// Icon tints for EVERY Settings row (BUILD-17 P1, audit-20261227-16
/// item 10: full-page inventory, not just the five Units & Energy
/// rows BUILD-16 coloured). Each row gets an icon colour on a soft
/// chip background as a light/dark pair; every pair clears 3:1
/// contrast in both brightnesses (asserted for the whole table in
/// build17_p1_settings_undo_bar_test). Rows in the same group take
/// different hues so the group scans by colour; a hue may repeat in
/// a later group. Height/body-weight reuse the profile page's
/// height/weight hues so the same concept keeps the same colour
/// across pages. The delete row is the one red pair — destructive
/// action, same signal as its title colour; no other row uses the
/// warning orange/red band.
abstract final class SettingsRowTints {
  // Hue families (light icon/bg, dark icon/bg).
  static ProfileRowTint _teal(bool dark) => dark
      ? const ProfileRowTint(Color(0xFF7DD3C8), Color(0xFF14332E))
      : const ProfileRowTint(Color(0xFF0F766E), Color(0xFFE0F2F1));
  static ProfileRowTint _sky(bool dark) => dark
      ? const ProfileRowTint(Color(0xFF7DD3FC), Color(0xFF0C2D3F))
      : const ProfileRowTint(Color(0xFF0369A1), Color(0xFFE0F2FE));
  static ProfileRowTint _violet(bool dark) => dark
      ? const ProfileRowTint(Color(0xFFC4B5FD), Color(0xFF2A1B4A))
      : const ProfileRowTint(Color(0xFF6D28D9), Color(0xFFEDE9FE));
  static ProfileRowTint _rose(bool dark) => dark
      ? const ProfileRowTint(Color(0xFFF9A8D4), Color(0xFF3A1626))
      : const ProfileRowTint(Color(0xFFBE185D), Color(0xFFFCE7F3));
  static ProfileRowTint _amber(bool dark) => dark
      ? const ProfileRowTint(Color(0xFFFCD34D), Color(0xFF33240A))
      : const ProfileRowTint(Color(0xFF92400E), Color(0xFFFEF3C7));
  static ProfileRowTint _lime(bool dark) => dark
      ? const ProfileRowTint(Color(0xFFBEF264), Color(0xFF26330F))
      : const ProfileRowTint(Color(0xFF4D7C0F), Color(0xFFECFCCB));
  static ProfileRowTint _slate(bool dark) => dark
      ? const ProfileRowTint(Color(0xFFCBD5E1), Color(0xFF26303C))
      : const ProfileRowTint(Color(0xFF475569), Color(0xFFE2E8F0));
  static ProfileRowTint _brown(bool dark) => dark
      ? const ProfileRowTint(Color(0xFFE7C39A), Color(0xFF33241A))
      : const ProfileRowTint(Color(0xFF7C4A21), Color(0xFFF5E9DC));
  static ProfileRowTint _fuchsia(bool dark) => dark
      ? const ProfileRowTint(Color(0xFFF0ABFC), Color(0xFF35113A))
      : const ProfileRowTint(Color(0xFFA21CAF), Color(0xFFFAE8FF));
  static ProfileRowTint _cyan(bool dark) => dark
      ? const ProfileRowTint(Color(0xFF67E8F9), Color(0xFF0B2E3A))
      : const ProfileRowTint(Color(0xFF0E7490), Color(0xFFCFFAFE));
  static ProfileRowTint _green(bool dark) => dark
      ? const ProfileRowTint(Color(0xFF8FCBA2), Color(0xFF1D2F25))
      : const ProfileRowTint(Color(0xFF2C6B43), Color(0xFFE6F2EA));
  static ProfileRowTint _indigo(bool dark) => dark
      ? const ProfileRowTint(Color(0xFFADA8E6), Color(0xFF1D1B37))
      : const ProfileRowTint(Color(0xFF4636B8), Color(0xFFE7E5F6));

  // Units & Energy (BUILD-16 five, unchanged values).
  static ProfileRowTint foodUnits(bool dark) => _green(dark);
  static ProfileRowTint heightUnits(bool dark) => ProfileRowTints.height(dark);
  static ProfileRowTint bodyWeightUnit(bool dark) =>
      ProfileRowTints.weight(dark);
  static ProfileRowTint energyUnit(bool dark) => dark
      ? const ProfileRowTint(Color(0xFFF0B48F), Color(0xFF372015))
      : const ProfileRowTint(Color(0xFF9A4416), Color(0xFFFBE9DE));
  static ProfileRowTint defaultRawFoodUnits(bool dark) => _indigo(dark);

  // Goals.
  static ProfileRowTint kcalGoalInfo(bool dark) => _teal(dark);
  static ProfileRowTint kcalAdjustment(bool dark) => _brown(dark);
  static ProfileRowTint macroSplit(bool dark) => _violet(dark);
  static ProfileRowTint perMealShare(bool dark) => _rose(dark);
  static ProfileRowTint nutrientGoals(bool dark) => _lime(dark);
  static ProfileRowTint dayBoundary(bool dark) => _sky(dark);

  // Display.
  static ProfileRowTint showActivity(bool dark) => _lime(dark);
  static ProfileRowTint showMealMacros(bool dark) => _amber(dark);
  static ProfileRowTint showMicronutrients(bool dark) => _violet(dark);
  static ProfileRowTint showAi(bool dark) => _fuchsia(dark);
  static ProfileRowTint nutrientVisibility(bool dark) => _teal(dark);

  // Appearance.
  static ProfileRowTint theme(bool dark) => _amber(dark);
  static ProfileRowTint accentColour(bool dark) => _fuchsia(dark);
  static ProfileRowTint language(bool dark) => _sky(dark);

  // Notifications.
  static ProfileRowTint notifications(bool dark) => _amber(dark);
  static ProfileRowTint notificationTime(bool dark) => _sky(dark);

  // Data.
  static ProfileRowTint foodSources(bool dark) => _teal(dark);
  static ProfileRowTint healthSync(bool dark) => _rose(dark);
  static ProfileRowTint importCustomFood(bool dark) => _lime(dark);
  static ProfileRowTint pasteImportFood(bool dark) => _green(dark);
  static ProfileRowTint fullBackup(bool dark) => _indigo(dark);
  static ProfileRowTint competitorImport(bool dark) => _brown(dark);
  static ProfileRowTint exportImport(bool dark) => _slate(dark);
  static ProfileRowTint clearCache(bool dark) => _cyan(dark);
  static ProfileRowTint deleteAllData(bool dark) => dark
      ? const ProfileRowTint(Color(0xFFFCA5A5), Color(0xFF3A1616))
      : const ProfileRowTint(Color(0xFFB91C1C), Color(0xFFFEE2E2));

  // About.
  static ProfileRowTint privacy(bool dark) => _slate(dark);
  static ProfileRowTint disclaimer(bool dark) => _brown(dark);
  static ProfileRowTint sources(bool dark) => _teal(dark);
  static ProfileRowTint feedback(bool dark) => _sky(dark);
  static ProfileRowTint replayGuide(bool dark) => _amber(dark);
  static ProfileRowTint about(bool dark) => _violet(dark);

  // Advanced.
  static ProfileRowTint aiAssistKey(bool dark) => _fuchsia(dark);

  /// Every row tint by row name, for the full-page contrast /
  /// completeness test. Adding a Settings row means adding its
  /// tint here and on the tile — the source-scan test counts both.
  static const Map<String, ProfileRowTint Function(bool)> all = {
    'foodUnits': foodUnits,
    'heightUnits': heightUnits,
    'bodyWeightUnit': bodyWeightUnit,
    'energyUnit': energyUnit,
    'defaultRawFoodUnits': defaultRawFoodUnits,
    'kcalGoalInfo': kcalGoalInfo,
    'kcalAdjustment': kcalAdjustment,
    'macroSplit': macroSplit,
    'perMealShare': perMealShare,
    'nutrientGoals': nutrientGoals,
    'dayBoundary': dayBoundary,
    'showActivity': showActivity,
    'showMealMacros': showMealMacros,
    'showMicronutrients': showMicronutrients,
    'showAi': showAi,
    'nutrientVisibility': nutrientVisibility,
    'theme': theme,
    'accentColour': accentColour,
    'language': language,
    'notifications': notifications,
    'notificationTime': notificationTime,
    'foodSources': foodSources,
    'healthSync': healthSync,
    'importCustomFood': importCustomFood,
    'pasteImportFood': pasteImportFood,
    'fullBackup': fullBackup,
    'competitorImport': competitorImport,
    'exportImport': exportImport,
    'clearCache': clearCache,
    'deleteAllData': deleteAllData,
    'privacy': privacy,
    'disclaimer': disclaimer,
    'sources': sources,
    'feedback': feedback,
    'replayGuide': replayGuide,
    'about': about,
    'aiAssistKey': aiAssistKey,
  };
}
