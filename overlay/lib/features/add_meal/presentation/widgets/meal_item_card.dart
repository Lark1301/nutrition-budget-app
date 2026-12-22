import 'package:auto_size_text/auto_size_text.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:opennutritracker/core/data/data_source/custom_meal_data_source.dart';
import 'package:opennutritracker/core/presentation/widgets/app_card.dart';
import 'package:opennutritracker/core/presentation/widgets/meal_value_unit_text.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/off_const.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/features/add_meal/data/dto/sp/sp_const.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/log_tray.dart';
import 'package:opennutritracker/features/add_meal/presentation/add_meal_type.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/favourite_toggle_button.dart';
import 'package:opennutritracker/features/add_meal/util/food_emoji_resolver.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/meal_detail/meal_detail_screen.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:opennutritracker/core/utils/extensions.dart';

class MealItemCard extends StatelessWidget {
  final DateTime day;
  final AddMealType addMealType;
  final MealEntity mealEntity;
  final bool usesImperialUnits;
  final String? favouriteSemanticsIdentifier;

  /// The add-food screen's "To log" list. With one, opening the food adds
  /// to it instead of logging, and [onQuickAdd] answers the +.
  final LogTray? logTray;

  /// What the + does when there is a list: add the food at its default
  /// amount without opening it. Null keeps the + opening the detail screen.
  final VoidCallback? onQuickAdd;

  /// Called after the user deletes this own-library entry from the
  /// card (long press / three-dot menu), so the list can refresh.
  final VoidCallback? onDeleted;

  const MealItemCard({
    super.key,
    required this.day,
    required this.mealEntity,
    required this.addMealType,
    required this.usesImperialUnits,
    this.favouriteSemanticsIdentifier,
    this.logTray,
    this.onQuickAdd,
    this.onDeleted,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    final accent = Theme.of(context).colorScheme.primary;
    final isRecipe = mealEntity.source == MealSourceEntity.recipe;
    // Colored emoji is reserved for FDC base-food items where the head
    // noun reliably identifies the food ("Milk, fluid, nonfat..." → milk).
    // OFF products are branded, so a head-noun match would often be
    // misleading; they keep the outline icon as a placeholder.
    final emoji =
        (mealEntity.thumbnailImageUrl == null &&
            mealEntity.source == MealSourceEntity.fdc)
        ? resolveFoodEmoji(mealEntity.name)
        : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Dimens.spacing8),
      child: GestureDetector(
        // Long press an own entry to delete it (GY 2026-12-22 23:25).
        onLongPress: isDeletableOwnMeal(mealEntity)
            ? () => _confirmDelete(context)
            : null,
        child: AppCard(
          onTap: () => _onItemPressed(context),
          padding: const EdgeInsets.all(Dimens.spacing12),
          child: Row(
            children: [
              _buildThumbnail(context, palette, accent, isRecipe, emoji),
              const SizedBox(width: Dimens.spacing16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AutoSizeText.rich(
                      TextSpan(
                        text: mealEntity.name ?? "?",
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: palette.textStrong,
                            ),
                        children: [
                          TextSpan(
                            text: ' ${mealEntity.brands ?? ""}',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: palette.textMuted),
                          ),
                        ],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: Dimens.spacing4),
                    _buildSubtitle(context, palette, accent, isRecipe),
                  ],
                ),
              ),
              const SizedBox(width: Dimens.spacing8),
              // A builder row leaves the identifier out and its list carries
              // one (AGENTS.md, "Dynamic lists"); the add-item sheet's fixed
              // recent rows pass their own.
              FavouriteToggleButton(
                meal: mealEntity,
                semanticsIdentifier: favouriteSemanticsIdentifier,
              ),
              if (isDeletableOwnMeal(mealEntity))
                PopupMenuButton<String>(
                  key: const Key('own-meal-menu'),
                  icon: Icon(Icons.more_vert_rounded, color: palette.textMuted),
                  onSelected: (value) {
                    if (value == 'delete') _confirmDelete(context);
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'delete', child: Text('删除我的条目')),
                  ],
                ),
              Semantics(
                identifier: 'meal-item-add',
                child: IconButton(
                  style: IconButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    backgroundColor: accent,
                    shape: const RoundedRectangleBorder(
                      borderRadius: Dimens.borderRadiusM,
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 24),
                  onPressed: onQuickAdd ?? () => _onItemPressed(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Delete this own-library entry after confirmation. Diary
  /// records are snapshots and stay untouched (GY 2026-12-22 23:25).
  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('删除我的条目？'),
        content: Text(
          '「${mealEntity.name ?? ''}」将从我的食物库删除。'
          '日记里已记录的条目不受影响。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            key: const Key('own-meal-delete-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await locator<CustomMealDataSource>().deleteCustomMeal(
      mealEntity.code ?? mealEntity.name ?? '',
    );
    onDeleted?.call();
  }

  Widget _buildThumbnail(
    BuildContext context,
    AppPalette palette,
    Color accent,
    bool isRecipe,
    String? emoji,
  ) {
    final radius = BorderRadius.circular(Dimens.radiusM);
    if (mealEntity.thumbnailImageUrl != null) {
      return ClipRRect(
        borderRadius: radius,
        child: CachedNetworkImage(
          cacheManager: locator<CacheManager>(),
          fit: BoxFit.cover,
          width: Dimens.mealThumb,
          height: Dimens.mealThumb,
          imageUrl: mealEntity.thumbnailImageUrl ?? "",
        ),
      );
    }
    return Container(
      width: Dimens.mealThumb,
      height: Dimens.mealThumb,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: radius,
        color: isRecipe ? accent.withValues(alpha: 0.16) : palette.surfaceMuted,
      ),
      child: emoji != null
          ? ExcludeSemantics(
              child: Text(emoji, style: const TextStyle(fontSize: 30)),
            )
          : Icon(
              isRecipe ? Icons.menu_book_rounded : Icons.restaurant_rounded,
              size: 26,
              color: isRecipe ? accent : palette.textMuted,
            ),
    );
  }

  Widget _buildSubtitle(
    BuildContext context,
    AppPalette palette,
    Color accent,
    bool isRecipe,
  ) {
    if (isRecipe) {
      return _labelChip(
        context,
        S.of(context).additionalInfoLabelRecipe,
        background: accent.withValues(alpha: 0.16),
        foreground: accent,
      );
    }

    // Remote foods carry their database of origin; show it as a muted chip
    // (Open Food Facts, BLS, FDC SR Legacy...) so users can tell sources
    // apart. OFF products may additionally have a package quantity — keep
    // it visible next to the chip.
    final sourceLabel = _sourceLabel();
    final chip = sourceLabel != null
        ? _labelChip(
            context,
            sourceLabel,
            background: palette.textMuted.withValues(alpha: 0.12),
            foreground: palette.textMuted,
          )
        : null;
    final quantity = mealEntity.mealQuantity != null
        ? MealValueUnitText(
            value: mealEntity.mealQuantity?.toLenientDoubleOrNull() ?? 0,
            meal: mealEntity,
            usesImperialUnits: usesImperialUnits,
          )
        : null;

    // All-empty entry (feedback 30): completeness is labelled in
    // the result list itself, before the user picks it.
    final emptyWarning = mealHasNoNutritionData(mealEntity)
        ? _labelChip(
            context,
            '无营养数据（全0）',
            background: Theme.of(context).colorScheme.errorContainer,
            foreground: Theme.of(context).colorScheme.onErrorContainer,
          )
        : null;
    // Origin badge (GY 2026-12-22 23:25): own entries get a filled
    // accent 「我的」 badge, library originals a muted 「食物库」 one —
    // distinguishable at a glance, not only by the brands text.
    final origin = mealOriginBadge(mealEntity);
    final originBadge = origin == null
        ? null
        : _labelChip(
            context,
            origin,
            background: origin == '我的'
                ? accent
                : palette.textMuted.withValues(alpha: 0.12),
            foreground: origin == '我的'
                ? Theme.of(context).colorScheme.onPrimary
                : palette.textMuted,
          );
    final parts = <Widget>[
      if (originBadge != null) Flexible(child: originBadge),
      if (emptyWarning != null) Flexible(child: emptyWarning),
      if (chip != null) Flexible(child: chip),
      if (quantity != null) Flexible(child: quantity),
    ];
    if (parts.isEmpty) return const SizedBox();
    if (parts.length == 1) return parts.single;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < parts.length; i++) ...[
          if (i > 0) const SizedBox(width: Dimens.spacing8),
          parts[i],
        ],
      ],
    );
  }

  /// Database-of-origin label: the Supabase backend source (BLS, FDC SR
  /// Legacy...) when known, Open Food Facts for OFF products, null for the
  /// user's own custom meals.
  String? _sourceLabel() {
    final backendLabel = SPConst.foodSourceShortNames[mealEntity.backendSource];
    if (backendLabel != null) return backendLabel;
    if (mealEntity.source == MealSourceEntity.off) {
      return OFFConst.offSourceName;
    }
    return null;
  }

  Widget _labelChip(
    BuildContext context,
    String label, {
    required Color background,
    required Color foreground,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimens.spacing8,
        vertical: Dimens.spacing4,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: Dimens.borderRadiusS,
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  void _onItemPressed(BuildContext context) {
    Navigator.of(context).pushNamed(
      NavigationOptions.mealDetailRoute,
      arguments: MealDetailScreenArguments(
        mealEntity,
        addMealType.getIntakeType(),
        day,
        usesImperialUnits,
        logTray: logTray,
      ),
    );
  }
}
