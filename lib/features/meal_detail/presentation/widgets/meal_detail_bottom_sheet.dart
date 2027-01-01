import 'package:opennutritracker/core/presentation/main_tab_request.dart';
import 'package:opennutritracker/core/utils/extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_intake_usecase.dart';
import 'package:opennutritracker/core/presentation/widgets/wheel_selector.dart';
import 'package:opennutritracker/core/utils/calc/quantity_unit_converter.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/serving_label_localizer.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/core/utils/navigation_predicates.dart';
import 'package:opennutritracker/features/add_meal/presentation/log_tray.dart';
import 'package:opennutritracker/features/add_meal/presentation/screens/paste_nutrition_label_screen.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/add_meal/util/per_dose.dart';
import 'package:opennutritracker/features/add_meal/util/portion_unit.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/core/presentation/widgets/undo_snackbar.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/calendar_day_bloc.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/diary_bloc.dart';
import 'package:opennutritracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:opennutritracker/features/meal_detail/presentation/bloc/meal_detail_bloc.dart';
import 'package:opennutritracker/features/meal_detail/util/meal_quantity_converter.dart';
import 'package:opennutritracker/features/meal_detail/util/quick_serving_option.dart';
import 'package:opennutritracker/features/insights/borrowed_logic.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';

String _t(
  BuildContext context, {
  required String zh,
  required String hant,
  required String es,
  required String en,
}) =>
    uiText(Localizations.localeOf(context), zh: zh, hant: hant, es: es, en: en);

class MealDetailBottomSheet extends StatefulWidget {
  final MealEntity product;
  final DateTime day;
  final IntakeTypeEntity intakeTypeEntity;
  final TextEditingController quantityTextController;
  final MealDetailBloc mealDetailBloc;

  final String selectedUnit;

  /// Whether the user chose imperial food units, which the serving entry's
  /// label follows like every other amount on the screen.
  final bool usesImperialUnits;

  final Function(String?, String?) onQuantityOrUnitChanged;

  /// The add-food screen's "To log" list, when the sheet was opened from it.
  ///
  /// While the list is empty the main button still logs this food at once,
  /// as it did before the list existed, and a second button starts a list
  /// instead (#1520). Once the list has items, the main button adds to it.
  final LogTray? logTray;
  final bool embedded;

  const MealDetailBottomSheet({
    super.key,
    required this.product,
    required this.day,
    required this.intakeTypeEntity,
    required this.quantityTextController,
    required this.onQuantityOrUnitChanged,
    required this.mealDetailBloc,
    required this.selectedUnit,
    this.usesImperialUnits = false,
    this.logTray,
    this.embedded = false,
  });

  @override
  State<MealDetailBottomSheet> createState() => _MealDetailBottomSheetState();
}

class _MealDetailBottomSheetState extends State<MealDetailBottomSheet> {
  final _quantityFocusNode = FocusNode();

  /// Set from the first tap on Add until its submission ends. The save can
  /// wait for the tracked-day lock (#1317) with the sheet still open, and
  /// a second tap would pass the duplicate check again and log the meal
  /// twice.
  bool _submitting = false;
  final _switchMemory = QuantitySwitchMemory();

  /// fix26.63 unedited-confirm guard: the last quantity this sheet
  /// itself put in the field (opening value, quick-serving chip,
  /// portion reference, unit switch), with its exact value. The
  /// field reads to two decimals, so confirming that text unedited
  /// must store the exact amount, not the rounded reading parsed
  /// back — the same guard the edit dialog carries.
  String? _guardText;
  String? _guardUnit;
  double? _guardQuantity;

  void _armGuard(String text, String unit, double quantity) {
    _guardText = text;
    _guardUnit = unit;
    _guardQuantity = quantity;
  }

  /// Exact base amount when the field still shows the guarded
  /// quantity (unedited, or only unit-switched to its rounded
  /// reading); null when the user really edited it, so the bloc's
  /// converted total stands.
  double? _guardedAmountGrams(String quantityText) {
    final guardText = _guardText;
    final guardUnit = _guardUnit;
    final guardQuantity = _guardQuantity;
    if (guardText == null || guardUnit == null || guardQuantity == null) {
      return null;
    }
    final selectedUnit = widget.mealDetailBloc.state.selectedUnit;
    final originalGrams = convertQuantityToBaseUnit(
      guardQuantity,
      guardUnit,
      widget.product,
    );
    if (quantityText.trim() == guardText && selectedUnit == guardUnit) {
      return originalGrams;
    }
    final originalDisplay = canonicalGramsToQuantity(
      originalGrams,
      selectedUnit,
      servingGrams: widget.product.scalableServingQuantity,
      pieceGrams: eggPieceGrams,
    );
    if (originalDisplay != null &&
        formatQuantityForEdit(originalDisplay, selectedUnit) ==
            quantityText.trim()) {
      return quantityFromEditedDisplay(
            quantityText,
            selectedUnit,
            originalGrams: originalGrams,
            servingGrams: widget.product.scalableServingQuantity,
            pieceGrams: eggPieceGrams,
          ) ??
          originalGrams;
    }
    return null;
  }

  /// Portion-reference estimate (borrowed feature 3): the amount
  /// came from a hand/bowl anchor, so the whole entry is marked
  /// estimated on submit, never measured.
  bool _portionEstimated = false;

  /// Volume unit chosen for a gram-based liquid (local library):
  /// ml->g at density ~1 is an estimate, so the entry is marked
  /// estimated on submit like a portion-reference amount. Records
  /// already liquid by unit convert exactly and stay measured.
  bool get _volumeDensityEstimated =>
      !widget.product.isLiquid &&
      isLiquidFoodName(widget.product.name, widget.product.brands) &&
      (widget.selectedUnit == UnitDropdownItem.ml.toString() ||
          widget.selectedUnit == UnitDropdownItem.l.toString() ||
          widget.selectedUnit == UnitDropdownItem.flOz.toString());

  @override
  void initState() {
    super.initState();
    final opening = parseLenientDouble(
      widget.quantityTextController.text.replaceAll(',', '.'),
    );
    if (opening != null) {
      _armGuard(
        widget.quantityTextController.text.trim(),
        widget.selectedUnit,
        opening,
      );
    }
    widget.quantityTextController.addListener(_onQuantityChanged);
    _quantityFocusNode.addListener(_onQuantityFocusChanged);
    // "Add" or "Add to list" follows the list, which a food arriving from
    // a + on the add-food screen changes while this sheet is open.
    widget.logTray?.addListener(_onTrayChanged);
  }

  @override
  void dispose() {
    widget.logTray?.removeListener(_onTrayChanged);
    _quantityFocusNode.removeListener(_onQuantityFocusChanged);
    _quantityFocusNode.dispose();
    widget.quantityTextController.removeListener(_onQuantityChanged);
    super.dispose();
  }

  void _onTrayChanged() => setState(() {});

  /// Whether Add puts the food on the list rather than logging it: the list
  /// holds something or a food is on its way onto it (LogTray.collects).
  bool get _addsToList {
    final logTray = widget.logTray;
    return logTray != null && logTray.collects;
  }

  void _onQuantityFocusChanged() {
    if (_quantityFocusNode.hasFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_quantityFocusNode.hasFocus) return;
        _selectAllQuantityText();
      });
    }
  }

  void _selectAllQuantityText() {
    final text = widget.quantityTextController.text;
    widget.quantityTextController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: text.length,
    );
  }

  void _onQuantityChanged() {
    widget.onQuantityOrUnitChanged(
      widget.quantityTextController.text,
      widget.selectedUnit,
    );
  }

  /// Switching unit converts the number (audit item five) through
  /// canonical grams: 200 g -> 7.05 oz, 250 ml -> 0.25 l.
  /// Volume <-> mass is density ~1, labelled estimate below the
  /// field. Unscalable units keep the typed number.
  void _onUnitChanged(String value) {
    if (value == widget.selectedUnit) return;
    final current = double.tryParse(
      widget.quantityTextController.text.trim().replaceAll(',', '.'),
    );
    double? servingGramsFor(String unit) {
      if (isPortionUnit(unit) && widget.product.portions.isNotEmpty) {
        final index = effectivePortionIndex(unit);
        if (index < widget.product.portions.length) {
          return widget.product.portions[index].gramWeight;
        }
      }
      return widget.product.scalableServingQuantity;
    }

    final converted = current == null
        ? null
        : _switchMemory.convert(
            widget.quantityTextController.text,
            widget.selectedUnit,
            value,
            servingGrams:
                servingGramsFor(widget.selectedUnit) ?? servingGramsFor(value),
            pieceGrams: eggPieceGrams,
          );
    final text = converted ?? widget.quantityTextController.text;
    // fix26.63: a unit switch of the guarded quantity keeps the
    // exact amount behind the rounded reading; any other switch
    // re-arms on the number now showing.
    final exactSwitched =
        _guardQuantity != null &&
            widget.quantityTextController.text.trim() == _guardText &&
            widget.selectedUnit == _guardUnit
        ? convertQuantityBetweenUnits(
            _guardQuantity!,
            widget.selectedUnit,
            value,
            servingGrams:
                servingGramsFor(widget.selectedUnit) ?? servingGramsFor(value),
            pieceGrams: eggPieceGrams,
          )
        : null;
    final shown = parseLenientDouble(text.replaceAll(',', '.'));
    if (exactSwitched != null) {
      _armGuard(text.trim(), value, exactSwitched);
    } else if (shown != null) {
      _armGuard(text.trim(), value, shown);
    }
    if (text != widget.quantityTextController.text) {
      // Detach like the quick-serving chips: the write would echo
      // the new number back with the OLD unit first.
      widget.quantityTextController.removeListener(_onQuantityChanged);
      widget.quantityTextController.text = text;
      widget.quantityTextController.addListener(_onQuantityChanged);
    }
    widget.onQuantityOrUnitChanged(text, value);
  }

  void _onQuickServingSelected(QuickServingOption option) {
    final quantityText = _formatQuantity(option.quantity, option.unit);
    _armGuard(quantityText, option.unit, option.quantity);
    // Detach the change listener before the programmatic write, otherwise
    // setting the controller's text fires _onQuantityChanged with the OLD
    // unit before the callback below applies option.unit — so every chip
    // tap emitted a stale-unit UpdateKcalEvent (100 g briefly computed as
    // 100 servings) before landing on the right one.
    widget.quantityTextController.removeListener(_onQuantityChanged);
    widget.quantityTextController.text = quantityText;
    widget.quantityTextController.addListener(_onQuantityChanged);
    widget.onQuantityOrUnitChanged(quantityText, option.unit);
  }

  String _formatQuantity(double value, String unit) =>
      formatQuantityForEdit(value, unit);

  @override
  Widget build(BuildContext context) {
    final productMissingRequiredInfo = _hasRequiredProductInfoMissing();
    final logTray = widget.logTray;
    final addsToList = _addsToList;
    // P0-05: unknown macros are logged as unknown (null), never
    // forced to an explicit 0 to unlock adding. The warning below
    // still names what is missing and offers supplementing;
    // totals count known values and the panel marks the unknown.
    final canSubmit = !_submitting;
    final missingFieldsText = _missingRequiredProductInfo().join(
      _t(context, zh: '、', hant: '、', es: ', ', en: ', '),
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    Widget buildContent(BuildContext context) {
      // Quick-quantity presets — one tap to a common portion instead of
      // typing. Uses the food's own serving when it has one and 100 g
      // for solids. Computed once so the collection-if below can drop
      // the row entirely when nothing applies (no orphan SizedBox).
      // P0-01 (fix14): per-dose supplements get no 100 g shortcut
      // and no hand/bowl portion references — quantity is doses.
      final perDose = isPerDoseMeal(widget.product);
      final quickOptions = quickServingOptionsFor(
        widget.product,
        S.of(context).gramUnit,
      ).where((o) => !perDose || o.id != '100g').toList();
      final unitOptions = _unitOptions(context);
      return Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: palette.border, width: Dimens.hairline),
          ),
          color: palette.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(Dimens.radiusL),
            topRight: Radius.circular(Dimens.radiusL),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Wrap(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 32.0, 16.0, 8.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: widget.quantityTextController,
                            focusNode: _quantityFocusNode,
                            onTap: _selectAllQuantityText,
                            keyboardType: TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'^\d+([.,]\d{0,2})?$'),
                              ),
                            ],
                            decoration: InputDecoration(
                              border: const OutlineInputBorder(
                                borderRadius: Dimens.borderRadiusM,
                              ),
                              labelText: S.of(context).quantityLabel,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16.0),
                        // Unit wheel with a light tick per detent
                        // (GY 2026-12-26), replacing the dropdown;
                        // visible units stay tappable. Selector UI
                        // only: the choice is reported through the
                        // existing onQuantityOrUnitChanged exactly as
                        // the dropdown reported it — quantity
                        // conversion stays with that callback's owner.
                        Expanded(
                          flex: 2,
                          child: WheelOptionSelector<String>(
                            key: const Key('meal-detail-unit'),
                            semanticIdentifier: 'meal-detail-unit-wheel',
                            options: [
                              for (final option in unitOptions) option.$1,
                            ],
                            labels: [
                              for (final option in unitOptions) option.$2,
                            ],
                            selected: widget.selectedUnit,
                            onChanged: _onUnitChanged,
                          ),
                        ),
                      ],
                    ),
                    if (quickOptions.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: Dimens.spacing12),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Wrap(
                            spacing: Dimens.spacing8,
                            children: [
                              for (final option in quickOptions)
                                Semantics(
                                  identifier: 'meal-detail-chip-${option.id}',
                                  child: ActionChip(
                                    label: Text(option.label),
                                    onPressed: () =>
                                        _onQuickServingSelected(option),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    if (!perDose)
                      Padding(
                        padding: const EdgeInsets.only(top: Dimens.spacing12),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              Chip(
                                label: Text(
                                  _t(
                                    context,
                                    zh: '份量参考（估算）',
                                    hant: '份量參考（估算）',
                                    es: 'Porciones de referencia (estimadas)',
                                    en: 'Portion references (estimated)',
                                  ),
                                ),
                              ),
                              for (final ref in portionReferences)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    left: Dimens.spacing8,
                                  ),
                                  child: ActionChip(
                                    label: Text(
                                      ref.labelFor(
                                        Localizations.localeOf(
                                          context,
                                        ).languageCode,
                                        traditional: uiIsTraditionalChinese(
                                          Localizations.localeOf(context),
                                        ),
                                      ),
                                    ),
                                    onPressed: () {
                                      setState(() => _portionEstimated = true);
                                      final text = _formatQuantity(
                                        ref.amount,
                                        ref.unit,
                                      );
                                      _armGuard(text, ref.unit, ref.amount);
                                      widget.quantityTextController
                                          .removeListener(_onQuantityChanged);
                                      widget.quantityTextController.text = text;
                                      widget.quantityTextController.addListener(
                                        _onQuantityChanged,
                                      );
                                      widget.onQuantityOrUnitChanged(
                                        text,
                                        ref.unit,
                                      );
                                    },
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    if (_portionEstimated)
                      Padding(
                        padding: const EdgeInsets.only(top: Dimens.spacing4),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _t(
                              context,
                              zh: '份量为估算，整条按估算标记，不进实测判定',
                              hant: '份量為估算，整條按估算標記，不進實測判定',
                              es: 'Porción estimada: todo el registro se marca estimado y no entra en el juicio medido',
                              en: 'Estimated portion: the whole entry is marked estimate and stays out of the measured judgement',
                            ),
                          ),
                        ),
                      ),
                    if (_volumeDensityEstimated)
                      Padding(
                        padding: const EdgeInsets.only(top: Dimens.spacing4),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _t(
                              context,
                              zh: '按密度≈1估算：1ml≈1g，整条按估算标记',
                              hant: '按密度≈1估算：1ml≈1g，整條按估算標記',
                              es: 'Estimado con densidad ≈1: 1 ml ≈ 1 g; registro marcado estimado',
                              en: 'Estimated at density ≈1: 1 ml ≈ 1 g; entry marked estimate',
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: Dimens.spacing16),
                    Semantics(
                      identifier: 'meal-detail-add',
                      child: SizedBox(
                        width: double.infinity, // Make button full width
                        child: FilledButton.icon(
                          onPressed: canSubmit
                              ? () => onAddButtonPressed(
                                  context,
                                  toList: _addsToList,
                                )
                              : null,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: Dimens.spacing16,
                            ),
                            shape: const RoundedRectangleBorder(
                              borderRadius: Dimens.borderRadiusM,
                            ),
                          ),
                          icon: const Icon(Icons.add_rounded),
                          label: Text(
                            addsToList
                                ? S.of(context).addToListLabel
                                : S.of(context).addLabel,
                          ),
                        ),
                      ),
                    ),
                    if (logTray != null && !addsToList)
                      Padding(
                        padding: const EdgeInsets.only(top: Dimens.spacing8),
                        child: Semantics(
                          identifier: 'meal-detail-add-to-list',
                          child: SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: canSubmit
                                  ? () => onAddButtonPressed(
                                      context,
                                      toList: true,
                                    )
                                  : null,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: Dimens.spacing12,
                                ),
                                shape: const RoundedRectangleBorder(
                                  borderRadius: Dimens.borderRadiusM,
                                ),
                              ),
                              icon: const Icon(Icons.playlist_add_rounded),
                              label: Text(S.of(context).addToListLabel),
                            ),
                          ),
                        ),
                      ),
                    if (productMissingRequiredInfo) ...[
                      const SizedBox(height: Dimens.spacing12),
                      Text(
                        _t(
                          context,
                          zh: '数据库缺少：$missingFieldsText。这些项按未知添加（不按 0 算，合计只算已知）；也可先手动补充（标签没写的留空，确为 0 才填 0），补充后存为自定义食物，下次扫同一条码优先用这一版。',
                          hant:
                              '資料庫缺少：$missingFieldsText。這些項按未知添加（不按 0 算，合計只算已知）；也可先手動補充（標籤沒寫的留空，確為 0 才填 0），補充後存為自訂食物，下次掃同一條碼優先用這一版。',
                          es: 'Falta en la base de datos: $missingFieldsText. Se añade como desconocido (no como 0; los totales cuentan lo conocido), o complétalo a mano (vacío = desconocido, 0 solo si es cero) y se guardará como alimento propio para este código.',
                          en: 'Missing from the database: $missingFieldsText. It will be added as unknown (not 0; totals count known values), or fill it in first (blank = unknown, 0 only when truly zero) to save a custom version for this barcode.',
                        ),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      const SizedBox(height: Dimens.spacing8),
                      Semantics(
                        identifier: 'meal-detail-supplement-missing',
                        child: SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => PasteNutritionLabelScreen(
                                    initialMeal: widget.product,
                                    day: widget.day,
                                    intakeTypeEntity: widget.intakeTypeEntity,
                                    usesImperialUnits: widget.usesImperialUnits,
                                    logTray: widget.logTray,
                                  ),
                                ),
                              );
                            },
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                vertical: Dimens.spacing16,
                              ),
                            ),
                            icon: const Icon(Icons.edit_note_rounded),
                            label: Text(
                              _t(
                                context,
                                zh: '手动补充营养信息（留空=未知）',
                                hant: '手動補充營養資訊（留空=未知）',
                                es: 'Completar nutrición a mano (vacío = desconocido)',
                                en: 'Fill in nutrition manually (blank = unknown)',
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (widget.embedded) return buildContent(context);
    return BottomSheet(
      elevation: 0,
      onClosing: () {},
      enableDrag: false,
      builder: buildContent,
    );
  }

  bool _hasRequiredProductInfoMissing() =>
      _missingRequiredProductInfo().isNotEmpty;

  /// The labels of the required values the product lacks, so the warning
  /// can say which one is missing (#1474).
  List<String> _missingRequiredProductInfo() {
    final productNutriments = widget.product.nutriments;
    final s = S.of(context);
    return [
      if (productNutriments.energyKcal100 == null) s.energyLabel,
      if (productNutriments.carbohydrates100 == null) s.carbohydrateLabel,
      if (productNutriments.fat100 == null) s.fatLabel,
      if (productNutriments.proteins100 == null) s.proteinLabel,
    ];
  }

  /// Logs the food, or with [toList] puts it on the add-food screen's list.
  Future<void> onAddButtonPressed(
    BuildContext context, {
    bool toList = false,
  }) async {
    // Checked here, not only through the disabled button: a second tap
    // can land before the rebuild that disables it.
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      await _submit(context, toList: toList);
    } finally {
      // A save that succeeds leaves the sheet; a rejected quantity, a
      // cancelled duplicate or a failed save lets the user try again.
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _submit(BuildContext context, {required bool toList}) async {
    // Validate quantity (#209, #210)
    final quantityText = widget.quantityTextController.text.replaceAll(
      ',',
      '.',
    );
    final quantity = parseLenientDouble(quantityText);

    if (quantity == null || quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            uiText(
              Localizations.localeOf(context),
              zh: '${S.of(context).quantityLabel}必须大于 0',
              hant: '${S.of(context).quantityLabel}必須大於 0',
              es: '${S.of(context).quantityLabel} debe ser mayor que 0',
              en: '${S.of(context).quantityLabel} must be greater than 0',
            ),
          ),
        ),
      );
      return;
    }

    // Reasonable maximum limit per meal (#210)
    if (quantity > 10000) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            uiText(
              Localizations.localeOf(context),
              zh: '${S.of(context).quantityLabel}大得不合理，请检查',
              hant: '${S.of(context).quantityLabel}大得不合理，請檢查',
              es: '${S.of(context).quantityLabel} parece demasiado alta',
              en: '${S.of(context).quantityLabel} seems unrealistically high',
            ),
          ),
        ),
      );
      return;
    }

    // Check for duplicate additions (#212)
    final isDuplicate = await _checkForDuplicate(context);
    if (!context.mounted) return;
    if (isDuplicate) {
      final shouldAdd = await _showDuplicateDialog(context);
      if (!context.mounted) return;
      if (shouldAdd != true) return;
    }

    final logTray = widget.logTray;
    // Asked again rather than taken from the press: a food can reach the
    // list during the checks above, and logging on its own would leave it.
    if (logTray != null && (toList || logTray.collects)) {
      // Onto the list, with exactly what `addIntake` below would have been
      // given; the add-food screen writes it when the list is logged.
      final state = widget.mealDetailBloc.state;
      final trayItem = LogTrayItem(
        meal: _portionEstimated || _volumeDensityEstimated
            ? mealWithAllNutrientsEstimated(widget.product)
            : widget.product,
        unit: storedBaseUnit(state.selectedUnit),
        amount:
            _guardedAmountGrams(quantityText) ??
            double.parse(state.totalQuantityConverted.replaceAll(',', '.')),
        amountLabel: logTrayAmountLabel(
          context,
          quantity,
          state.selectedUnit,
          widget.product,
        ),
      );
      logTray.add(trayItem);
      // BUILD-17 P1: tray adds get the same 5s undo bar.
      showUndoableSnackBar(
        ScaffoldMessenger.of(context),
        message: S.of(context).logTrayAddedLabel,
        undoneMessage: uiUndoQueuedText(Localizations.localeOf(context)),
        onUndo: () async => logTray.removeAll([trayItem]),
      );
      // Back to the list, past the scanner too when that is how the user
      // came: it replaced itself with this screen.
      Navigator.of(
        context,
      ).popUntil(namedRouteOrFirst(NavigationOptions.addMealRoute));
      return;
    }

    // The refreshes below only see the intake once it is stored, which
    // can wait for the tracked-day lock (#1317).
    final created = await widget.mealDetailBloc.addIntake(
      context,
      widget.mealDetailBloc.state.selectedUnit,
      _guardedAmountGrams(quantityText)?.toString() ??
          widget.mealDetailBloc.state.totalQuantityConverted,
      widget.intakeTypeEntity,
      _portionEstimated || _volumeDensityEstimated
          ? mealWithAllNutrientsEstimated(widget.product)
          : widget.product,
      widget.day,
    );

    // Refresh Home Page
    locator<HomeBloc>().add(const LoadItemsEvent());

    // Refresh Diary Page - Pass the day to preserve selection (#154)
    locator<DiaryBloc>().add(const LoadDiaryYearEvent());
    locator<CalendarDayBloc>().add(const RefreshCalendarDayEvent());

    if (!context.mounted) return;
    // BUILD-17 P1: adding gets the same 5s undo bar as deleting.
    final messenger = ScaffoldMessenger.of(context);
    final undoContext = context;
    showUndoableSnackBar(
      messenger,
      message: S.of(context).infoAddedIntakeLabel,
      undoneMessage: uiUndoAddText(
        Localizations.localeOf(context),
        created.meal.name ?? uiEntryFallback(Localizations.localeOf(context)),
      ),
      onUndo: () async {
        await locator<CalendarDayBloc>().deleteIntakeItem(
          undoContext,
          created,
          created.dateTime,
        );
        locator<HomeBloc>().add(const LoadItemsEvent());
        locator<DiaryBloc>().add(const LoadDiaryYearEvent());
        locator<CalendarDayBloc>().add(const RefreshCalendarDayEvent());
      },
    );
    // Land on the diary tab, where the entry now sits, even if
    // adding started from the budget page FAB (BUILD 20261226-11;
    // MainScreen listener half pending, see main_tab_request.dart).
    MainTabRequest.requestDiaryTab();
    Navigator.of(
      context,
    ).popUntil(namedRouteOrFirst(NavigationOptions.mainRoute));
  }

  // #212: Check if this meal was already added today for the same meal type
  Future<bool> _checkForDuplicate(BuildContext context) async {
    final getIntakeUsecase = locator<GetIntakeUsecase>();
    final List<IntakeEntity> todayIntakes;

    switch (widget.intakeTypeEntity) {
      case IntakeTypeEntity.breakfast:
        todayIntakes = await getIntakeUsecase.getBreakfastIntakeByDay(
          widget.day,
        );
        break;
      case IntakeTypeEntity.lunch:
        todayIntakes = await getIntakeUsecase.getLunchIntakeByDay(widget.day);
        break;
      case IntakeTypeEntity.dinner:
        todayIntakes = await getIntakeUsecase.getDinnerIntakeByDay(widget.day);
        break;
      case IntakeTypeEntity.snack:
        todayIntakes = await getIntakeUsecase.getSnackIntakeByDay(widget.day);
        break;
      case IntakeTypeEntity.supplement:
        todayIntakes = await getIntakeUsecase.getSupplementIntakeByDay(
          widget.day,
        );
        break;
    }

    // Check if meal with same code or name already exists
    return todayIntakes.any(
      (intake) =>
          (widget.product.code != null &&
              intake.meal.code == widget.product.code) ||
          (widget.product.name != null &&
              intake.meal.name == widget.product.name),
    );
  }

  String _mealLabel(BuildContext context) => switch (widget.intakeTypeEntity) {
    IntakeTypeEntity.breakfast => S.of(context).breakfastLabel,
    IntakeTypeEntity.lunch => S.of(context).lunchLabel,
    IntakeTypeEntity.dinner => S.of(context).dinnerLabel,
    IntakeTypeEntity.snack => S.of(context).snackLabel,
    IntakeTypeEntity.supplement => S.of(context).supplementLabel,
  };

  // #212: Show confirmation dialog for duplicate meals
  Future<bool?> _showDuplicateDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(S.of(context).warningLabel),
          // Astra D-11: name the selected date and meal — the
          // old copy always said "today", wrong on a backfill.
          content: Text(
            uiText(
              Localizations.localeOf(context),
              zh: '${widget.day.month}月${widget.day.day}日${_mealLabel(context)}已有这项食物，仍要添加吗？',
              hant:
                  '${widget.day.month}月${widget.day.day}日${_mealLabel(context)}已有這項食物，仍要添加嗎？',
              es: 'Este alimento ya está en ${_mealLabel(context)} del ${widget.day.day}/${widget.day.month}. ¿Añadirlo otra vez?',
              en: 'This food is already in ${_mealLabel(context)} on ${widget.day.day}/${widget.day.month}. Add it again?',
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(S.of(context).dialogCancelLabel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(S.of(context).addLabel),
            ),
          ],
        );
      },
    );
  }

  /// (value, label) pairs for the unit wheel, in the same order and
  /// with the same conditions the old dropdown used.
  List<(String, String)> _unitOptions(BuildContext context) {
    // P0-01 (fix14): a per-dose supplement is counted in doses
    // only — offering g/ml here is how 100 g became the default.
    final doseUnit = perDoseUnitOf(widget.product);
    if (doseUnit != null) {
      return [
        (
          UnitDropdownItem.serving.toString(),
          _doseUnitLabel(context, doseUnit),
        ),
      ];
    }
    return [
      // #629: a serving the app cannot scale is a no-op dressed as a unit.
      if (isWholeEggFoodName(widget.product.name) &&
          widget.product.servingQuantity != 1)
        (
          UnitDropdownItem.piece.toString(),
          _t(
            context,
            zh: '颗（1颗≈50g）',
            hant: '顆（1顆≈50g）',
            es: 'pieza (1 pieza ≈ 50 g)',
            en: 'piece (1 piece ≈ 50 g)',
          ),
        )
      else if (widget.product.scalableServingQuantity != null)
        (UnitDropdownItem.serving.toString(), _servingUnitLabel(context)),
      if (widget.product.isSolid ||
          !widget.product.isLiquid && !widget.product.isSolid)
        ..._solidUnitOptions(context),
      // GY 2026-12-26: local-library liquids (milk/juice/oil) carry
      // mealUnit 'g', so name-matched liquids also offer ml/l. Stored
      // base stays grams; ml converts at density ~1, labelled estimate
      // above.
      if (widget.product.isLiquid ||
          !widget.product.isLiquid && !widget.product.isSolid ||
          isLiquidFoodName(widget.product.name, widget.product.brands))
        ..._liquidUnitOptions(context),
      (
        UnitDropdownItem.gml.toString(),
        '${S.of(context).notAvailableLabel} (${S.of(context).gramMilliliterUnit})',
      ),
    ];
  }

  String _servingUnitLabel(BuildContext context) {
    // Custom meals are seeded from MealEntity.empty(), which carries an empty
    // servingSize string rather than null. An empty (or whitespace-only)
    // description should fall through to the constructed label so the option
    // doesn't render blank — otherwise '' wins over the ?? fallback (#495).
    final servingSize = widget.product.servingSize;
    // Whole eggs (feedback 31): the unit is the piece, labelled
    // honestly. A per-dose egg entry (servingQuantity 1, values
    // already per piece) shows its dose label as 颗, never g; an
    // egg with no serving data counts 1 piece = about 50 g.
    final isEgg = isWholeEggFoodName(widget.product.name);
    // Display only: the stored servingSize （如 1颗（约50g）) is the
    // internal egg marker and stays as stored; only its label is
    // translated here.
    final eggGrams = widget.product.servingQuantity?.toStringAsFixed(0);
    final eggLabel = !isEgg
        ? null
        : widget.product.scalableServingQuantity == null
        ? _t(
            context,
            zh: '颗（1颗≈50g）',
            hant: '顆（1顆≈50g）',
            es: 'pieza (1 pieza ≈ 50 g)',
            en: 'piece (1 piece ≈ 50 g)',
          )
        : widget.product.servingQuantity == 1
        ? _t(
            context,
            zh: '颗（每颗基准）',
            hant: '顆（每顆基準）',
            es: 'pieza (base por pieza)',
            en: 'piece (per-piece basis)',
          )
        : (servingSize != null && servingSize.contains('颗')
              ? _t(
                  context,
                  zh: servingSize,
                  hant: '1顆（約${eggGrams}g）',
                  es: '1 pieza (≈$eggGrams g)',
                  en: '1 piece (≈$eggGrams g)',
                )
              : _t(
                  context,
                  zh: '颗（约${eggGrams}g）',
                  hant: '顆（約${eggGrams}g）',
                  es: 'pieza (≈$eggGrams g)',
                  en: 'piece (≈$eggGrams g)',
                ));
    // Serving labels are stored in English (see MealEntity._spServingLabel);
    // translate the common household units at display time.
    final servingLabel =
        eggLabel ??
        ((servingSize != null && servingSize.trim().isNotEmpty)
            ? localizeServingLabel(S.of(context), servingSize)
            : '${S.of(context).servingLabel} (${widget.product.servingQuantity} ${perDoseUnitOf(widget.product) != null ? _doseUnitLabel(context, perDoseUnitOf(widget.product)!) : widget.product.servingUnit})');
    // The label is the food's own text, in grams or millilitres (#1368).
    final servingText = widget.usesImperialUnits
        ? imperialServingLabel(S.of(context), servingLabel)
        : servingLabel;
    return servingText;
  }

  /// Display word for a stored per-dose unit; storage untouched.
  String _doseUnitLabel(BuildContext context, String doseUnit) =>
      switch (doseUnit) {
        '片' || 'tablet' => _t(
          context,
          zh: '片',
          hant: '片',
          es: 'comprimido',
          en: 'tablet',
        ),
        '胶囊' || 'capsule' => _t(
          context,
          zh: '胶囊',
          hant: '膠囊',
          es: 'cápsula',
          en: 'capsule',
        ),
        '份' => _t(context, zh: '份', hant: '份', es: 'porción', en: 'serving'),
        _ => _t(context, zh: '粒', hant: '粒', es: 'unidad', en: 'dose'),
      };

  List<(String, String)> _solidUnitOptions(BuildContext context) {
    return [
      (UnitDropdownItem.g.toString(), S.of(context).gramUnit),
      (UnitDropdownItem.oz.toString(), S.of(context).ozUnit),
    ];
  }

  List<(String, String)> _liquidUnitOptions(BuildContext context) {
    // Liquids can be weighed or measured: g, ml and L are separate
    // options (1 L = 1000 ml at density ~1), never a combined ml/L.
    // g only for a known liquid — an unknown food already gets g
    // from the solid list and a duplicate value breaks the selector.
    return [
      if (widget.product.isLiquid && !widget.product.isSolid)
        (UnitDropdownItem.g.toString(), S.of(context).gramUnit),
      (UnitDropdownItem.ml.toString(), S.of(context).milliliterUnit),
      (UnitDropdownItem.l.toString(), S.of(context).literUnit),
      (UnitDropdownItem.flOz.toString(), S.of(context).flOzUnit),
    ];
  }
}
