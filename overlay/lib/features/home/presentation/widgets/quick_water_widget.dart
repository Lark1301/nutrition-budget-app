import 'package:flutter/material.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/calc/unit_calc.dart';
import 'package:opennutritracker/features/home/presentation/widgets/log_water_dialog.dart';
import 'package:opennutritracker/generated/l10n.dart';

/// #32: hydration chip that sits next to the weight chip on the home
/// screen. Reads `waterMlToday` and `waterGoalMl` from `HomeLoadedState`
/// so it stays consistent with whatever logical day the rest of the
/// home view is using.
///
/// Caliber (BUILD-17 residual 2, drinking vs total water): the chip
/// numerator is drinking-source water only — quick-water entries
/// plus meal liquids converted at their water-content ratio (milk
/// 87%, pure water 100%) — and its goal is a *drinking* goal. The
/// budget page's water row is *total* water (food moisture
/// included) against the EFSA total-water AI (2.0 L women /
/// 2.5 L men). Two denominators on nearby screens read as a
/// contradiction unless each says which it is, so the chip names
/// its caliber and goal source inline: the seed goal is the EFSA
/// total-water AI minus the ~20% food-moisture share (see
/// ConfigEntity.waterGoalFemaleMl / waterGoalMaleMl), a stored
/// override is the user's own drinking goal.
class QuickWaterWidget extends StatelessWidget {
  final int waterMlToday;
  final int waterGoalMl;
  // #1306: water is a food volume, so it follows the food unit preference.
  final bool usesImperialUnits;

  /// True when [waterGoalMl] is the user's stored override rather
  /// than the EFSA-derived seed, so the caption credits the right
  /// source instead of claiming an EFSA derivation for a custom
  /// number.
  final bool waterGoalIsCustom;

  const QuickWaterWidget({
    super.key,
    required this.waterMlToday,
    required this.waterGoalMl,
    this.usesImperialUnits = false,
    this.waterGoalIsCustom = false,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final locale = Localizations.localeOf(context);
    final amounts = usesImperialUnits
        ? s.waterChipLabelFlOz(
            UnitCalc.mlToFlOz(waterMlToday.toDouble()).round(),
            UnitCalc.mlToFlOz(waterGoalMl.toDouble()).round(),
          )
        : s.waterChipLabel(waterMlToday, waterGoalMl);
    final label =
        '${uiText(locale, zh: '饮水', hant: '飲水', es: 'Bebida', en: 'Drinking')} $amounts';
    final caption = waterGoalIsCustom
        ? uiText(
            locale,
            zh: '液体折算水量，不含食物水分；目标为自设饮水目标。守线总水行含食物水分（EFSA AI），口径不同',
            hant: '液體折算水量，不含食物水分；目標為自設飲水目標。守線總水行含食物水分（EFSA AI），口徑不同',
            es: 'Agua de bebidas (por contenido), sin humedad de alimentos; meta propia. La fila de agua total incluye alimentos (EFSA)',
            en: 'Beverage water content, excl. food moisture; goal is your own drinking goal. The Limits total-water row incl. food (EFSA AI) differs',
          )
        : uiText(
            locale,
            zh: '液体折算水量，不含食物水分；目标=EFSA总水AI减食物水分约20%。守线总水行含食物水分，口径不同',
            hant: '液體折算水量，不含食物水分；目標=EFSA總水AI減食物水分約20%。守線總水行含食物水分，口徑不同',
            es: 'Agua de bebidas (por contenido), sin humedad de alimentos; meta = IA total EFSA menos ~20% de alimentos. La fila de agua total incluye alimentos',
            en: 'Beverage water content, excl. food moisture; goal = EFSA total-water AI minus ~20% food moisture. The Limits total-water row incl. food differs',
          );
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    final accent = Theme.of(context).colorScheme.primary;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      identifier: 'home-water-chip',
      label: '$label. $caption',
      child: Material(
        color: Colors.transparent,
        borderRadius: Dimens.borderRadiusM,
        child: InkWell(
          borderRadius: Dimens.borderRadiusM,
          onTap: () => _showDialog(context),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 340),
            padding: const EdgeInsets.symmetric(
              horizontal: Dimens.spacing12,
              vertical: Dimens.spacing8,
            ),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: Dimens.borderRadiusM,
              border: Border.all(color: palette.border, width: Dimens.hairline),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.water_drop_rounded,
                    size: 18,
                    color: palette.protein,
                  ),
                ),
                const SizedBox(width: Dimens.spacing8),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: textTheme.labelLarge?.copyWith(
                          color: palette.textStrong,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        caption,
                        style: textTheme.bodySmall?.copyWith(
                          color: palette.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: Dimens.spacing4),
                Semantics(
                  identifier: 'home-water-edit',
                  container: true,
                  child: Icon(Icons.add_rounded, size: 18, color: accent),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (_) => LogWaterDialog(usesImperialUnits: usesImperialUnits),
    );
  }
}
