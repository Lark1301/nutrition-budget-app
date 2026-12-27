import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:opennutritracker/core/domain/entity/user_bmi_entity.dart';
import 'package:opennutritracker/features/profile/profile_colors.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/extensions.dart';
import 'package:opennutritracker/core/presentation/sources_screen.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/bmi_info_screen.dart';
import 'package:opennutritracker/generated/l10n.dart';

class BMIOverview extends StatelessWidget {
  final double bmiValue;
  final UserNutritionalStatus nutritionalStatus;

  const BMIOverview({
    super.key,
    required this.bmiValue,
    required this.nutritionalStatus,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Finalised profile colours (build12): fixed per BMI band, not the
    // accent/error roles — see profile_colors.dart.
    final band = bmiBandColors(nutritionalStatus, isDark);
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(Dimens.spacing32),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: band.fill,
            border: Border.all(color: band.border, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${bmiValue.roundToPrecision(1)}',
                style: text.displaySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: band.value,
                ),
              ),
              Text(
                S.of(context).bmiLabel,
                style: text.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: ProfileColors.subtitle(isDark),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Dimens.spacing16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: AutoSizeText(
                nutritionalStatus.getName(context),
                maxLines: 1,
                minFontSize: 14,
                overflow: TextOverflow.ellipsis,
                style: text.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: ProfileColors.title(isDark),
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(width: Dimens.spacing4),
            InkWell(
              borderRadius: Dimens.borderRadiusS,
              // Opens the transparency screen showing the BMI formula with
              // the user's own numbers and the full WHO classification —
              // richer than the static dialog this icon used to show.
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const BmiInfoScreen()),
              ),
              child: Padding(
                padding: const EdgeInsets.all(Dimens.spacing4),
                child: Icon(
                  Icons.help_outline_rounded,
                  size: 22,
                  color: ProfileColors.subtitle(isDark),
                ),
              ),
            ),
            InkWell(
              borderRadius: Dimens.borderRadiusS,
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SourcesScreen())),
              child: Tooltip(
                message: S.of(context).sourcesIconTooltip,
                child: Padding(
                  padding: const EdgeInsets.all(Dimens.spacing4),
                  child: Icon(
                    Icons.info_outline_rounded,
                    size: 22,
                    color: ProfileColors.subtitle(isDark),
                  ),
                ),
              ),
            ),
          ],
        ),
        Text(
          S
              .of(context)
              .nutritionalStatusRiskLabel(
                nutritionalStatus.getRiskStatus(context),
              ),
          style: text.titleMedium?.copyWith(
            color: ProfileColors.subtitle(isDark),
          ),
        ),
      ],
    );
  }
}
