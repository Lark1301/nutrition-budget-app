import 'package:flutter/material.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';

/// Panel visual scheme (GY 2027-01-01 UI recommendation package,
/// superseding scheme A 2026-12-25/26 and its "bar colour never
/// changes" rule): the measured bar body is one blue for every
/// nutrient; a measured over-limit excess shows as an orange-red
/// tail segment at the right end (red for a true official-limit
/// alarm, deep orange over a soft cap), and the fraction/percent
/// numbers take the same state colour. Status is derived from
/// [NutrientAlarmState] — never from comparing colours. The
/// identity-colour map below remains for trends/energy/water.
///
/// Number rules (unchanged from the 2026-12-22 table): measured
/// true over-limit / alcohol present = red; protein over its soft
/// cap = deep orange; at/above 80% of an upper bound = orange
/// warning; measured within bound but measured+estimate over =
/// deep orange (estimate never alarms red — judgement is measured
/// only).
enum NutrientAlarmState {
  /// Measured true (official) upper-limit excess, or alcohol
  /// present. Promoted into the visible panel rows.
  alarm,

  /// Measured at/above 80% of an upper bound, not yet over.
  warning,

  /// Over a non-official bound (protein soft cap, reference caps).
  softCap,

  /// Measured within bound, but measured+estimate exceeds it.
  /// Deep-orange number, never red, never promoted as alarm.
  estimateOver,

  /// Lower-is-better nutrient present (e.g. cholesterol): shown,
  /// never worded safe, not an alarm.
  lowerIsBetter,

  /// Reserved for a future user-set reminder line (GY 2026-12-26):
  /// enum value only, no feature returns it yet.
  customReminder,

  /// No status signal on the number.
  ok,
}

/// Status judgement for display, split out of the colour function.
/// [combinedTotal] is measured+estimate; it only feeds
/// [NutrientAlarmState.estimateOver]. Every other state is decided
/// by the measured total / engine status alone.
NutrientAlarmState nutrientAlarmState(
  NutrientResult r, {
  double? combinedTotal,
}) {
  // P1-07: external soft reference with the switch off never
  // colours the number — no soft-cap, warning or estimate-over
  // signal from a reference the user has not opted to judge by.
  if (r.softReference && !r.softReferenceOn) {
    return NutrientAlarmState.ok;
  }
  // Alcohol: any measured amount alarms (estimate never counts).
  if (r.nutrientId == 'alcohol') {
    return r.total > 0 ? NutrientAlarmState.alarm : NutrientAlarmState.ok;
  }
  if (r.status == BudgetStatus.over) {
    final soft =
        r.upperStrength != null && r.upperStrength != BudgetStrength.official;
    return soft ? NutrientAlarmState.softCap : NutrientAlarmState.alarm;
  }
  final upper = r.upperBudget;
  final combined = combinedTotal ?? r.total;
  // fix26.43 (row24): a daily-rule row in the weekly table (nitrite)
  // is judged by its highest day; the week sum must never drive the
  // estimate-over/warning colour (4mg x 7 days is not near 4.9mg/day).
  final measuredCaliber = r.dailyRuleInWeekly
      ? (r.highestDayTotal ?? 0)
      : r.total;
  // P1-08/P1-05: estimate-inclusive crossing is estimateOver
  // （可能超过）, including exactly reaching a strict bound
  // (sodium <2000mg: combined == 2000 already fails the strict
  // line). Measured already over returned alarm/softCap above.
  final strict = r.upperComparator == BudgetComparator.lt;
  if (upper != null &&
      upper > 0 &&
      (strict ? measuredCaliber < upper : measuredCaliber <= upper) &&
      (combined > upper + upper.abs() * 1e-9 ||
          (strict && (combined - upper).abs() <= upper.abs() * 1e-9))) {
    return NutrientAlarmState.estimateOver;
  }
  if (r.status == BudgetStatus.warning ||
      (upper != null &&
          upper > 0 &&
          r.pureUpperLimit &&
          measuredCaliber >= upper * BudgetEngine.warningThreshold &&
          measuredCaliber <= upper)) {
    return NutrientAlarmState.warning;
  }
  if (r.status == BudgetStatus.lowerIsBetter) {
    return r.total > 0
        ? NutrientAlarmState.lowerIsBetter
        : NutrientAlarmState.ok;
  }
  return NutrientAlarmState.ok;
}

/// Number colours per state, light and dark. Dark red is
/// brightened to the #E86A5E level (>= 4.5:1 on a dark card); the
/// light red #C23B2E only reaches 2.88:1 there.
abstract final class NutrientStateColors {
  static const alarmLight = Color(0xFFC23B2E);
  static const alarmDark = Color(0xFFE86A5E);
  static const warningLight = Color(0xFFB45309);
  static const warningDark = Color(0xFFF0A35E);
  static const softCapLight = Color(0xFFC24E00);
  static const softCapDark = Color(0xFFF08A4B);
  static const customReminderLight = Color(0xFF6D4FB8);
  static const customReminderDark = Color(0xFFB39DDB);

  /// Estimate segment: matte blue-purple hatch ground/stripe.
  static const estimateLight = Color(0xFF6C5CE7);
  static const estimateDark = Color(0xFF9A8FE0);

  /// Measured bar body: one blue for every nutrient
  /// (GY 2027-01-01). Light keeps >= 3:1 against the light track
  /// (#E9EDEA); dark is brightened toward white for the dark
  /// track (#2A3138), locked by contrast test.
  static const barBodyLight = Color(0xFF2F7FB8);
  static const barBodyDark = Color(0xFF6FA8CC);
}

/// Measured bar body colour for [brightness].
Color nutrientBarBodyColor(Brightness brightness) =>
    brightness == Brightness.dark
    ? NutrientStateColors.barBodyDark
    : NutrientStateColors.barBodyLight;

/// Over-limit tail colour, or null when the state has no tail
/// (only a measured excess over an official limit / soft cap
/// paints a tail; estimate-over keeps hatch + short label).
Color? nutrientBarTailColor(NutrientAlarmState state, Brightness brightness) {
  final dark = brightness == Brightness.dark;
  return switch (state) {
    NutrientAlarmState.alarm =>
      dark ? NutrientStateColors.alarmDark : NutrientStateColors.alarmLight,
    NutrientAlarmState.softCap =>
      dark ? NutrientStateColors.softCapDark : NutrientStateColors.softCapLight,
    _ => null,
  };
}

/// Colour for the amount/percentage number; null means "keep the
/// theme text colour" (ok state).
Color? nutrientStateNumberColor(
  NutrientAlarmState state,
  Brightness brightness,
) {
  final dark = brightness == Brightness.dark;
  return switch (state) {
    NutrientAlarmState.alarm =>
      dark ? NutrientStateColors.alarmDark : NutrientStateColors.alarmLight,
    NutrientAlarmState.warning =>
      dark ? NutrientStateColors.warningDark : NutrientStateColors.warningLight,
    NutrientAlarmState.softCap ||
    NutrientAlarmState.estimateOver ||
    NutrientAlarmState.lowerIsBetter =>
      dark ? NutrientStateColors.softCapDark : NutrientStateColors.softCapLight,
    NutrientAlarmState.customReminder =>
      dark
          ? NutrientStateColors.customReminderDark
          : NutrientStateColors.customReminderLight,
    NutrientAlarmState.ok => null,
  };
}

/// Identity colours (light values; dark mode brightens by mixing
/// toward white, see [nutrientIdentityColor]). The five macros
/// (protein / carbohydrates / fat / alcohol / fibre) read
/// [MacroColors] directly — GY's five-colour set finalised
/// 2026-12-26 21:52, one hex on light and dark, each >= 3:1
/// against both tracks (light #E9EDEA, dark #2A3138) — so panel
/// fills, trends stack and energy ring share one definition.
/// The remaining nutrients keep the pastel label family GY picked
/// 2026-12-26 — sodium sky blue, added sugars pale yellow,
/// saturated fat pale pink — each darkened so the fill keeps
/// >= 3:1 against a light track (#E9EDEA reference), and follow
/// their family at low saturation. Energy is the exception
/// (BUILD-12 batch C): its old pale green #448A47 (hue ~123°)
/// read as the fibre green #3F8B5A (hue ~141°), so it is now
/// terracotta #BD6B42 (hue ~20°, 121° away from fibre), picked
/// in the narrow luminance band that keeps >= 3:1 against BOTH
/// tracks as a single hex: 3.32:1 on light #E9EDEA and 3.35:1
/// on dark #2A3138 (script-computed, locked by test).
const Map<String, Color> _identityLight = {
  // The six default-visible rows.
  'sodium': Color(0xFF2F7FB8),
  'addedSugars': Color(0xFFA67C00),
  'saturatedFat': Color(0xFFB84A6E),
  'energy': Color(0xFFBD6B42),
  // Five macros: MacroColors five-colour set (GY 2026-12-26
  // 21:52), same hex light/dark, >= 3:1 on both tracks.
  'protein': MacroColors.proteinLight,
  'fibre': MacroColors.fibreLight,
  'fat': MacroColors.fatLight,
  'transFat': Color(0xFF9A5F73),
  'carbohydrates': MacroColors.carbsLight,
  'water': Color(0xFF357FA6),
  'cholesterol': Color(0xFF8E5570),
  'alcohol': MacroColors.alcoholLight,
  'caffeine': Color(0xFF7A5A43),
  // Fatty acids: teal-green family.
  'linoleicAcid': Color(0xFF4E8A7A),
  'alphaLinolenicAcid': Color(0xFF4E8A6B),
  'omega3EpaDha': Color(0xFF3F7F8A),
  // Minerals: slate / earth family.
  'potassium': Color(0xFF4E7A8A),
  'calcium': Color(0xFF5B74A8),
  'iron': Color(0xFFA85A3F),
  'magnesium': Color(0xFF6B8A5E),
  'zinc': Color(0xFF6E7F96),
  'copper': Color(0xFFA86A44),
  'manganese': Color(0xFF8A6E96),
  'molybdenum': Color(0xFF707A8A),
  'phosphorus': Color(0xFF7A7A4E),
  'iodine': Color(0xFF5E6EA8),
  'selenium': Color(0xFF8A7A4E),
  'fluoride': Color(0xFF4E8A96),
  'chloride': Color(0xFF4E7A96),
  'bicarbonate': Color(0xFF557A8C),
  'dryResidue': Color(0xFF8A7A6E),
  'salt': Color(0xFF3E6E96),
  // Vitamins: warm-to-cool low-saturation spread.
  'vitaminAPreformed': Color(0xFFB87333),
  'carotenoids': Color(0xFFB07A2E),
  'vitaminC': Color(0xFF8A7A24),
  'vitaminD': Color(0xFF96742A),
  'vitaminD2': Color(0xFF96742A),
  'vitaminD3': Color(0xFF96742A),
  'vitaminE': Color(0xFF7A8A4E),
  'vitaminK1': Color(0xFF4E8A5E),
  'vitaminK2': Color(0xFF5E7A5E),
  'vitaminB1': Color(0xFF5E74A8),
  'vitaminB2': Color(0xFF6E6EA8),
  'vitaminB6': Color(0xFF7A5EA8),
  'vitaminB12': Color(0xFF8A5E96),
  'niacinNE': Color(0xFF5E8A96),
  'nicotinamide': Color(0xFF5E8A96),
  'nicotinicAcid': Color(0xFF4E7A8A),
  'pantothenicAcid': Color(0xFF557A8C),
  'biotin': Color(0xFF5E7A8C),
  'folateDFE': Color(0xFF5E8A6B),
  'folicAcidSynthetic': Color(0xFF4E7A5E),
  'choline': Color(0xFF8A6E7A),
  // Contaminants: muted grey-brown, never identity-bright.
  'methylmercury': Color(0xFF7A6E62),
  'cadmium': Color(0xFF77685E),
  'inorganicArsenic': Color(0xFF6E6258),
  'lead': Color(0xFF625E66),
  'acrylamide': Color(0xFF7A6A54),
  'polycyclicAromaticHydrocarbons': Color(0xFF5E5A54),
  'nitrite': Color(0xFF7A5E62),
  'sulfite': Color(0xFF6E6A54),
};

const _identityFallback = Color(0xFF6E7F96);

/// Fixed identity fill for [nutrientId]. Dark mode mixes the light
/// value toward white so it stays readable on a dark track; the
/// hue (the identity) does not change with status or theme.
Color nutrientIdentityColor(String nutrientId, Brightness brightness) {
  // The five macros are MacroColors on both brightnesses (one hex
  // per nutrient, GY 2026-12-26 21:52), never the white-mix.
  final macro = switch (nutrientId) {
    'protein' => MacroColors.protein(brightness),
    'carbohydrates' => MacroColors.carbs(brightness),
    'fat' => MacroColors.fat(brightness),
    'alcohol' => MacroColors.alcohol(brightness),
    'fibre' => MacroColors.fibre(brightness),
    _ => null,
  };
  if (macro != null) return macro;
  final base = _identityLight[nutrientId] ?? _identityFallback;
  if (brightness == Brightness.light) return base;
  return Color.lerp(base, Colors.white, 0.38)!;
}

/// All identity colours, for contrast tests.
Map<String, Color> get nutrientIdentityColorsLight =>
    Map.unmodifiable(_identityLight);
