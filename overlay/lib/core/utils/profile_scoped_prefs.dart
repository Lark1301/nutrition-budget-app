/// fix26.53 R036: combo meals are personal log-derived data, so
/// their SharedPreferences key is scoped to the owning profile.
/// The legacy global 'combo_meals_v1' key is intentionally not
/// migrated: its owner is unknown and adopting it into whichever
/// profile opens Insights first would leak it across profiles.
String comboMealsPrefsKey(String profileId) => 'combo_meals_v2_$profileId';
