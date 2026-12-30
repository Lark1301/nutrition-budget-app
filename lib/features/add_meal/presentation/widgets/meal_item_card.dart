import 'package:auto_size_text/auto_size_text.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:opennutritracker/core/data/data_source/custom_meal_data_source.dart';
import 'package:opennutritracker/core/data/data_source/recipe_data_source.dart';
import 'package:opennutritracker/core/domain/usecase/delete_recipe_usecase.dart';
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

String _t(
  BuildContext context, {
  required String zh,
  required String hant,
  required String es,
  required String en,
}) =>
    uiText(Localizations.localeOf(context), zh: zh, hant: hant, es: es, en: en);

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

  /// What deleting this card can actually reach (audit 2026-12-22
  /// §8 fake deletes): a recipe card must delete the recipe itself,
  /// not the custom box; an own entry surviving only as a history /
  /// favourite snapshot has no template to delete and must say so
  /// instead of pretending. Existence is checked against the boxes
  /// at build time, so after a template is deleted and the list
  /// refreshes, the resurfacing snapshot card switches to the
  /// explicit not-deletable state. When the data sources are not
  /// wired (widget tests, early startup) the previous behaviour —
  /// own entries deletable — is kept.
  _OwnMealDeleteState get _deleteState {
    if (!isDeletableOwnMeal(mealEntity)) {
      return _OwnMealDeleteState.notOwn;
    }
    if (mealEntity.source == MealSourceEntity.recipe) {
      final code = mealEntity.code;
      if (code == null) return _OwnMealDeleteState.snapshotOnly;
      if (!locator.isRegistered<RecipeDataSource>()) {
        return _OwnMealDeleteState.deletableRecipe;
      }
      return locator<RecipeDataSource>().getRecipeById(code) != null
          ? _OwnMealDeleteState.deletableRecipe
          : _OwnMealDeleteState.snapshotOnly;
    }
    if (!locator.isRegistered<CustomMealDataSource>()) {
      return _OwnMealDeleteState.deletableTemplate;
    }
    final key = mealEntity.code ?? mealEntity.name ?? '';
    final exists = locator<CustomMealDataSource>().getAllCustomMeals().any(
      (m) => (m.code ?? m.name) == key,
    );
    return exists
        ? _OwnMealDeleteState.deletableTemplate
        : _OwnMealDeleteState.snapshotOnly;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    final accent = Theme.of(context).colorScheme.primary;
    final isRecipe = mealEntity.source == MealSourceEntity.recipe;
    final deleteState = _deleteState;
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
        // Long press an own entry to delete it (GY 2026-12-22 23:25);
        // a snapshot-only own entry explains why it cannot be deleted.
        onLongPress: switch (deleteState) {
          _OwnMealDeleteState.notOwn => null,
          _OwnMealDeleteState.snapshotOnly => () => _showSnapshotOnlyDialog(
            context,
          ),
          _ => () => _confirmDelete(context, deleteState),
        },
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
              if (deleteState != _OwnMealDeleteState.notOwn)
                PopupMenuButton<String>(
                  key: const Key('own-meal-menu'),
                  icon: Icon(Icons.more_vert_rounded, color: palette.textMuted),
                  onSelected: (value) {
                    if (value == 'delete') {
                      _confirmDelete(context, deleteState);
                    }
                  },
                  itemBuilder: (context) => [
                    if (deleteState == _OwnMealDeleteState.snapshotOnly)
                      PopupMenuItem<String>(
                        value: 'snapshot-only',
                        enabled: false,
                        child: Text(
                          _t(
                            context,
                            zh: '仅历史/收藏快照，无模板可删',
                            hant: '僅歷史/收藏快照，無模板可刪',
                            es: 'Solo copia en historial/favoritos',
                            en: 'History/favourite snapshot only — no template to delete',
                          ),
                        ),
                      )
                    else
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Text(
                          deleteState == _OwnMealDeleteState.deletableRecipe
                              ? _t(
                                  context,
                                  zh: '删除食谱',
                                  hant: '刪除食譜',
                                  es: 'Eliminar receta',
                                  en: 'Delete recipe',
                                )
                              : _t(
                                  context,
                                  zh: '删除我的条目',
                                  hant: '刪除我的條目',
                                  es: 'Eliminar mi alimento',
                                  en: 'Delete my entry',
                                ),
                        ),
                      ),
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

  /// Delete this own entry after confirmation: the recipe itself
  /// for a recipe card, the custom-box template otherwise. Diary
  /// records are snapshots and stay untouched (GY 2026-12-22
  /// 23:25) — the wording says a logged/starred snapshot may still
  /// surface afterwards, so the delete never looks fake when it
  /// does (audit §8).
  Future<void> _confirmDelete(
    BuildContext context,
    _OwnMealDeleteState deleteState,
  ) async {
    final isRecipe = deleteState == _OwnMealDeleteState.deletableRecipe;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          isRecipe
              ? _t(
                  dialogContext,
                  zh: '删除食谱？',
                  hant: '刪除食譜？',
                  es: '¿Eliminar receta?',
                  en: 'Delete recipe?',
                )
              : _t(
                  dialogContext,
                  zh: '删除我的条目？',
                  hant: '刪除我的條目？',
                  es: '¿Eliminar mi alimento?',
                  en: 'Delete my entry?',
                ),
        ),
        content: Text(
          isRecipe
              ? _t(
                  dialogContext,
                  zh: '「${mealEntity.name ?? ''}」食谱本体将删除。日记里已记录的条目不受影响；若已收藏，收藏中会保留最后快照。',
                  hant:
                      '「${mealEntity.name ?? ''}」食譜本體將刪除。日記裡已記錄的條目不受影響；若已收藏，收藏中會保留最後快照。',
                  es: 'Se eliminará la receta «${mealEntity.name ?? ''}». Los registros del diario no cambian; el favorito conserva su copia.',
                  en: 'The recipe "${mealEntity.name ?? ''}" will be deleted. Diary entries are unaffected; a favourite keeps its last snapshot.',
                )
              : _t(
                  dialogContext,
                  zh: '「${mealEntity.name ?? ''}」将从我的食物库删除模板。日记里已记录的条目不受影响；若曾记录或收藏，搜索/最近/收藏中仍可能以快照出现，快照无模板可删。',
                  hant:
                      '「${mealEntity.name ?? ''}」將從我的食物庫刪除模板。日記裡已記錄的條目不受影響；若曾記錄或收藏，搜尋/最近/收藏中仍可能以快照出現，快照無模板可刪。',
                  es: 'Se eliminará la plantilla de «${mealEntity.name ?? ''}». Los registros del diario no cambian; puede seguir apareciendo como copia.',
                  en: 'The template for "${mealEntity.name ?? ''}" will be deleted. Diary entries are unaffected; it may still appear as a snapshot.',
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              _t(
                dialogContext,
                zh: '取消',
                hant: '取消',
                es: 'Cancelar',
                en: 'Cancel',
              ),
            ),
          ),
          FilledButton(
            key: const Key('own-meal-delete-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              _t(
                dialogContext,
                zh: '删除',
                hant: '刪除',
                es: 'Eliminar',
                en: 'Delete',
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (isRecipe) {
      final code = mealEntity.code ?? '';
      if (locator.isRegistered<DeleteRecipeUseCase>()) {
        await locator<DeleteRecipeUseCase>().delete(code);
      } else {
        await locator<RecipeDataSource>().deleteRecipe(code);
      }
    } else {
      await locator<CustomMealDataSource>().deleteCustomMeal(
        mealEntity.code ?? mealEntity.name ?? '',
      );
    }
    onDeleted?.call();
  }

  /// Explicit not-deletable state for an own entry that survives
  /// only as a history/favourite snapshot (audit §8).
  Future<void> _showSnapshotOnlyDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          _t(
            dialogContext,
            zh: '无模板可删',
            hant: '無模板可刪',
            es: 'Sin plantilla que eliminar',
            en: 'No template to delete',
          ),
        ),
        content: Text(
          _t(
            dialogContext,
            zh: '「${mealEntity.name ?? ''}」只剩日记/收藏里的快照，我的食物库里没有它的模板，所以没有可删的模板。日记记录不会被删除；收藏可在星标处取消。',
            hant:
                '「${mealEntity.name ?? ''}」只剩日記/收藏裡的快照，我的食物庫裡沒有它的模板，所以沒有可刪的模板。日記記錄不會被刪除；收藏可在星標處取消。',
            es: '«${mealEntity.name ?? ''}» solo existe como copia en el diario/favoritos; no hay plantilla que eliminar.',
            en: '"${mealEntity.name ?? ''}" only exists as a diary/favourite snapshot; there is no template to delete.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              _t(
                dialogContext,
                zh: '知道了',
                hant: '知道了',
                es: 'Entendido',
                en: 'Got it',
              ),
            ),
          ),
        ],
      ),
    );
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
      // A recipe is the user's own entry too: show 我的 beside the
      // recipe chip so the badge matches its deletability (§9).
      return Wrap(
        spacing: Dimens.spacing8,
        runSpacing: Dimens.spacing4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _labelChip(
            context,
            _t(context, zh: '我的', hant: '我的', es: 'Mío', en: 'Mine'),
            background: accent,
            foreground: Theme.of(context).colorScheme.onPrimary,
          ),
          _labelChip(
            context,
            S.of(context).additionalInfoLabelRecipe,
            background: accent.withValues(alpha: 0.16),
            foreground: accent,
          ),
        ],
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
            _t(
              context,
              zh: '无营养数据（全0）',
              hant: '無營養資料（全0）',
              es: 'Sin datos nutricionales (todo 0)',
              en: 'No nutrition data (all zero)',
            ),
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
            origin == '我的'
                ? _t(context, zh: '我的', hant: '我的', es: 'Mío', en: 'Mine')
                : _t(
                    context,
                    zh: '食物库',
                    hant: '食物庫',
                    es: 'Base de alimentos',
                    en: 'Food library',
                  ),
            background: origin == '我的'
                ? accent
                : palette.textMuted.withValues(alpha: 0.12),
            foreground: origin == '我的'
                ? Theme.of(context).colorScheme.onPrimary
                : palette.textMuted,
          );
    final parts = <Widget>[
      if (originBadge != null) originBadge,
      if (emptyWarning != null) emptyWarning,
      if (chip != null) chip,
      if (quantity != null) quantity,
    ];
    if (parts.isEmpty) return const SizedBox();
    if (parts.length == 1) return parts.single;
    // Wrap, not equal-share Flexible in a Row: with the quantity part
    // present each chip was squeezed to a third of the column, below
    // its text width, and the ellipsis rendered nothing — empty
    // capsules on supplement cards (GY 2026-12-26 build16). Chips keep
    // intrinsic width and wrap to a second line instead.
    return Wrap(
      spacing: Dimens.spacing8,
      runSpacing: Dimens.spacing4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: parts,
    );
  }

  /// Database-of-origin label: the Supabase backend source (BLS, FDC SR
  /// Legacy...) when known, Open Food Facts for OFF products, null for the
  /// user's own custom meals.
  String? _sourceLabel() {
    final backendLabel = SPConst.foodSourceShortNames[mealEntity.backendSource];
    if (backendLabel != null) return backendLabel;
    if (mealEntity.backendSource != null &&
        mealEntity.backendSource!.isNotEmpty) {
      return mealEntity.backendSource;
    }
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    // Translucent tints sit on the card surface; judge contrast against
    // the blended colour the text actually rests on, and swap in a
    // readable foreground when the pairing misses WCAG AA.
    final effectiveBackground = background.a < 1
        ? Color.alphaBlend(background, palette.surface)
        : background;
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
          color: AppPalette.readableForeground(foreground, effectiveBackground),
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

/// See [MealItemCard._deleteState].
enum _OwnMealDeleteState {
  notOwn,
  deletableTemplate,
  deletableRecipe,
  snapshotOnly,
}
