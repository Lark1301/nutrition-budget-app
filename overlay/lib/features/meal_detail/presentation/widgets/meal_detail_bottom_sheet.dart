import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_intake_usecase.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/serving_label_localizer.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/core/utils/navigation_predicates.dart';
import 'package:opennutritracker/features/add_meal/presentation/log_tray.dart';
import 'package:opennutritracker/features/add_meal/presentation/screens/paste_nutrition_label_screen.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/add_meal/util/portion_unit.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/calendar_day_bloc.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/diary_bloc.dart';
import 'package:opennutritracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:opennutritracker/features/meal_detail/presentation/bloc/meal_detail_bloc.dart';
import 'package:opennutritracker/features/meal_detail/util/quick_serving_option.dart';
import 'package:opennutritracker/features/insights/borrowed_logic.dart';
import 'package:opennutritracker/generated/l10n.dart';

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

  /// Single-page layout (batch 1, 2026-12-25): the screen places
  /// [portionSection] inside its scrolling body and [actionBar] in
  /// `Scaffold.bottomNavigationBar`, so the portion controls scroll
  /// with the nutrition table instead of a persistent drawer covering
  /// it. Both sections share this widget's state (submitting,
  /// portion-estimate mark); the submit logic is unchanged. Without a
  /// builder the two sections stack in one column (widget tests).
  final Widget Function(
    BuildContext context,
    Widget portionSection,
    Widget actionBar,
  )?
  builder;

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
    this.builder,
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

  /// Portion-reference estimate (borrowed feature 3): the amount
  /// came from a hand/bowl anchor, so the whole entry is marked
  /// estimated on submit, never measured.
  bool _portionEstimated = false;

  /// Household spec chosen from the dropdown for a local-library food
  /// （碗/汤匙/茶匙/杯， grams per one, marked estimated). While set, the
  /// quantity field counts specs (2 × 碗） and every change is
  /// dispatched as grams/ml, so storage and the bloc only ever see the
  /// base unit. Cleared when a plain unit or chip is chosen.
  ({String id, String label, double grams, String baseUnit})? _spec;

  @override
  void initState() {
    super.initState();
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
        // Keyboard up: keep the quantity field (and the summary
        // right below it) visible in the single-page scroll.
        final fieldContext = _quantityFocusNode.context;
        if (fieldContext != null) {
          Scrollable.ensureVisible(
            fieldContext,
            alignment: 0.15,
            duration: const Duration(milliseconds: 250),
          );
        }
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
    final spec = _spec;
    if (spec != null) {
      final count = double.tryParse(
        widget.quantityTextController.text.replaceAll(',', '.'),
      );
      if (count == null) return;
      widget.onQuantityOrUnitChanged(
        _formatQuantity(count * spec.grams),
        spec.baseUnit,
      );
      return;
    }
    widget.onQuantityOrUnitChanged(
      widget.quantityTextController.text,
      widget.selectedUnit,
    );
  }

  /// Local-library household specs. Weights are typical household
  /// anchors, not this food's measured serving, so picking one marks
  /// the whole entry estimated (same rule as portion references).
  /// Countable specs （个） are only offered where the food itself
  /// carries that data (egg piece / serving / backend portions) —
  /// a generic 个 weight would be invented per food.
  List<({String id, String label, double grams, String baseUnit})>
  get _householdSpecs {
    final code = widget.product.code ?? '';
    if (!code.startsWith('library:')) return const [];
    if (widget.product.isLiquid) {
      return const [
        (id: 'spec-cup', label: '杯（≈250ml，估算）', grams: 250, baseUnit: 'ml'),
        (id: 'spec-tbsp-ml', label: '汤匙（≈15ml，估算）', grams: 15, baseUnit: 'ml'),
        (id: 'spec-tsp-ml', label: '茶匙（≈5ml，估算）', grams: 5, baseUnit: 'ml'),
      ];
    }
    return const [
      (id: 'spec-bowl', label: '碗（≈250g，估算）', grams: 250, baseUnit: 'g'),
      (id: 'spec-tbsp', label: '汤匙（≈15g，估算）', grams: 15, baseUnit: 'g'),
      (id: 'spec-tsp', label: '茶匙（≈5g，估算）', grams: 5, baseUnit: 'g'),
    ];
  }

  void _onSpecSelected(
    ({String id, String label, double grams, String baseUnit}) spec,
  ) {
    setState(() {
      _spec = spec;
      _portionEstimated = true;
    });
    // Quantity becomes a spec count; start at one spec.
    widget.quantityTextController.removeListener(_onQuantityChanged);
    widget.quantityTextController.text = '1';
    widget.quantityTextController.addListener(_onQuantityChanged);
    widget.onQuantityOrUnitChanged(_formatQuantity(spec.grams), spec.baseUnit);
  }

  void _onQuickServingSelected(QuickServingOption option) {
    if (_spec != null) setState(() => _spec = null);
    final quantityText = _formatQuantity(option.quantity);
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

  String _formatQuantity(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    final productMissingRequiredInfo = _hasRequiredProductInfoMissing();
    final logTray = widget.logTray;
    final addsToList = _addsToList;
    final canSubmit = !productMissingRequiredInfo && !_submitting;
    final missingFieldsText = _missingRequiredProductInfo().join('、');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    // Quick-quantity presets — one tap to a common portion instead of
    // typing. Uses the food's own serving when it has one and 100 g
    // for solids.
    final quickOptions = productMissingRequiredInfo
        ? const <QuickServingOption>[]
        : quickServingOptionsFor(widget.product, S.of(context).gramUnit);
    final specs = _householdSpecs;
    final dropdownValue = _spec?.id ?? widget.selectedUnit;
    // 「加入列表」改名「先攒一餐」(GY 2026-12-25); other locales keep
    // the existing translation.
    final addToListText = Localizations.localeOf(context).languageCode == 'zh'
        ? '先攒一餐'
        : S.of(context).addToListLabel;

    final portionSection = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                enabled: !productMissingRequiredInfo,
                controller: widget.quantityTextController,
                focusNode: _quantityFocusNode,
                onTap: _selectAllQuantityText,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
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
            Expanded(
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                itemHeight: null,
                isDense: false,
                initialValue: dropdownValue,
                key: ValueKey(dropdownValue),
                decoration: InputDecoration(
                  border: const OutlineInputBorder(
                    borderRadius: Dimens.borderRadiusM,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  labelText: S.of(context).unitLabel,
                ),
                items: <DropdownMenuItem<String>>[
                  // Backend portions, each with its gram weight
                  // (Cronometer-style spec dropdown). Index 0 keeps
                  // the bare `serving` value storage already knows.
                  if (widget.product.portions.isNotEmpty &&
                      !(isWholeEggFoodName(widget.product.name) &&
                          widget.product.servingQuantity != 1))
                    for (var i = 0; i < widget.product.portions.length; i++)
                      DropdownMenuItem(
                        value: portionUnit(i),
                        child: Text(
                          '${widget.product.portions[i].label}'
                          '（${_formatQuantity(widget.product.portions[i].gramWeight)}g）',
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                      )
                  // #629: a serving the app cannot scale is a no-op
                  // dressed as a unit.
                  else if (isWholeEggFoodName(widget.product.name) &&
                      widget.product.servingQuantity != 1)
                    DropdownMenuItem(
                      value: UnitDropdownItem.piece.toString(),
                      child: const Text(
                        '颗（1颗≈50g）',
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    )
                  else if (widget.product.scalableServingQuantity != null)
                    _getServingDropdownItem(context),
                  // Local-library household specs （估算）.
                  for (final spec in specs)
                    DropdownMenuItem(
                      value: spec.id,
                      child: Text(
                        spec.label,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  if (widget.product.isSolid ||
                      !widget.product.isLiquid && !widget.product.isSolid)
                    ..._getSolidUnitDropdownItems(context),
                  if (widget.product.isLiquid ||
                      !widget.product.isLiquid && !widget.product.isSolid)
                    ..._getLiquidUnitDropdownItems(context),
                  ..._getOtherDropdownItems(context),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  for (final spec in specs) {
                    if (spec.id == value) {
                      _onSpecSelected(spec);
                      return;
                    }
                  }
                  if (_spec != null) {
                    // Leaving a spec: the field held a spec count,
                    // rewrite it as the base amount it stood for so
                    // the number beside the new unit stays true.
                    final count = double.tryParse(
                      widget.quantityTextController.text.replaceAll(',', '.'),
                    );
                    final grams = (count ?? 1) * _spec!.grams;
                    setState(() => _spec = null);
                    widget.quantityTextController.removeListener(
                      _onQuantityChanged,
                    );
                    widget.quantityTextController.text = _formatQuantity(grams);
                    widget.quantityTextController.addListener(
                      _onQuantityChanged,
                    );
                    widget.onQuantityOrUnitChanged(
                      widget.quantityTextController.text,
                      value,
                    );
                    return;
                  }
                  widget.onQuantityOrUnitChanged(
                    widget.quantityTextController.text,
                    value,
                  );
                },
              ),
            ),
          ],
        ),
        // Chips: one horizontally scrolling row each, never a Wrap
        //铺满 (batch 1). Quick presets first, portion references
        // second with their estimate label.
        if (quickOptions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: Dimens.spacing12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final option in quickOptions) ...[
                    Semantics(
                      identifier: 'meal-detail-chip-${option.id}',
                      child: ActionChip(
                        label: Text(option.label),
                        onPressed: () => _onQuickServingSelected(option),
                      ),
                    ),
                    const SizedBox(width: Dimens.spacing8),
                  ],
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: Dimens.spacing12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                const Chip(label: Text('份量参考（估算）')),
                const SizedBox(width: Dimens.spacing8),
                for (final ref in portionReferences) ...[
                  ActionChip(
                    label: Text(ref.label),
                    onPressed: () {
                      setState(() {
                        _portionEstimated = true;
                        _spec = null;
                      });
                      final text = _formatQuantity(ref.amount);
                      widget.quantityTextController.removeListener(
                        _onQuantityChanged,
                      );
                      widget.quantityTextController.text = text;
                      widget.quantityTextController.addListener(
                        _onQuantityChanged,
                      );
                      widget.onQuantityOrUnitChanged(text, ref.unit);
                    },
                  ),
                  const SizedBox(width: Dimens.spacing8),
                ],
              ],
            ),
          ),
        ),
        if (_portionEstimated)
          const Padding(
            padding: EdgeInsets.only(top: Dimens.spacing4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('份量为估算，整条按估算标记，不进实测判定'),
            ),
          ),
        // Missing-data warning + supplement entry live in the body
        // now (was inside the drawer), visible without scrolling
        // past the table.
        if (productMissingRequiredInfo) ...[
          const SizedBox(height: Dimens.spacing12),
          Text(
            '数据库缺少：$missingFieldsText。'
            '补齐后即可添加（没有的填 0，水类默认 0），'
            '并存为自定义食物，下次扫同一条码优先用这一版。',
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
                label: const Text('手动补充营养信息（可填 0）'),
              ),
            ),
          ),
        ],
      ],
    );

    // Fixed-height action bar (~64-72dp + SafeArea): main button,
    // plus 先攒一餐 beside it while the tray is still empty.
    final actionBar = Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: palette.border, width: Dimens.hairline),
        ),
        color: palette.surface,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: SizedBox(
            height: 52,
            child: Row(
              children: [
                if (logTray != null && !addsToList) ...[
                  Expanded(
                    child: Semantics(
                      identifier: 'meal-detail-add-to-list',
                      child: OutlinedButton.icon(
                        onPressed: canSubmit
                            ? () => onAddButtonPressed(context, toList: true)
                            : null,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          shape: const RoundedRectangleBorder(
                            borderRadius: Dimens.borderRadiusM,
                          ),
                        ),
                        icon: const Icon(Icons.playlist_add_rounded),
                        label: Text(
                          addToListText,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: Dimens.spacing12),
                ],
                Expanded(
                  flex: 2,
                  child: Semantics(
                    identifier: 'meal-detail-add',
                    child: FilledButton.icon(
                      onPressed: canSubmit
                          ? () =>
                                onAddButtonPressed(context, toList: _addsToList)
                          : null,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        shape: const RoundedRectangleBorder(
                          borderRadius: Dimens.borderRadiusM,
                        ),
                      ),
                      icon: const Icon(Icons.add_rounded),
                      label: Text(
                        addsToList ? addToListText : S.of(context).addLabel,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final builder = widget.builder;
    if (builder != null) return builder(context, portionSection, actionBar);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: portionSection,
        ),
        actionBar,
      ],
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
    final quantity = double.tryParse(quantityText);

    if (quantity == null || quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${S.of(context).quantityLabel} must be greater than 0',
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
            '${S.of(context).quantityLabel} seems unrealistically high',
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
      logTray.add(
        LogTrayItem(
          meal: _portionEstimated
              ? mealWithAllNutrientsEstimated(widget.product)
              : widget.product,
          unit: storedBaseUnit(state.selectedUnit),
          amount: double.parse(
            state.totalQuantityConverted.replaceAll(',', '.'),
          ),
          // A household spec keeps its own wording （2 × 碗（≈250g，
          // 估算）); the stored amount is already grams/ml above.
          amountLabel: _spec != null
              ? '${_formatQuantity(quantity)} × ${_spec!.label}'
              : logTrayAmountLabel(
                  context,
                  quantity,
                  state.selectedUnit,
                  widget.product,
                ),
        ),
      );
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(S.of(context).logTrayAddedLabel)));
      // Back to the list, past the scanner too when that is how the user
      // came: it replaced itself with this screen.
      Navigator.of(
        context,
      ).popUntil(namedRouteOrFirst(NavigationOptions.addMealRoute));
      return;
    }

    // The refreshes below only see the intake once it is stored, which
    // can wait for the tracked-day lock (#1317).
    await widget.mealDetailBloc.addIntake(
      context,
      widget.mealDetailBloc.state.selectedUnit,
      widget.mealDetailBloc.state.totalQuantityConverted,
      widget.intakeTypeEntity,
      _portionEstimated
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
    // Show snackbar and return to dashboard
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(S.of(context).infoAddedIntakeLabel)));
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

  // #212: Show confirmation dialog for duplicate meals
  Future<bool?> _showDuplicateDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(S.of(context).warningLabel),
          content: Text(S.of(context).duplicateMealDialogContent),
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

  DropdownMenuItem<String> _getServingDropdownItem(BuildContext context) {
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
    final eggLabel = !isEgg
        ? null
        : widget.product.scalableServingQuantity == null
        ? '颗（1颗≈50g）'
        : widget.product.servingQuantity == 1
        ? '颗（每颗基准）'
        : (servingSize != null && servingSize.contains('颗')
              ? servingSize
              : '颗（约${widget.product.servingQuantity?.toStringAsFixed(0)}g）');
    // Serving labels are stored in English (see MealEntity._spServingLabel);
    // translate the common household units at display time.
    final servingLabel =
        eggLabel ??
        ((servingSize != null && servingSize.trim().isNotEmpty)
            ? localizeServingLabel(S.of(context), servingSize)
            : '${S.of(context).servingLabel} (${widget.product.servingQuantity} ${widget.product.servingUnit})');
    // The label is the food's own text, in grams or millilitres (#1368).
    final servingText = widget.usesImperialUnits
        ? imperialServingLabel(S.of(context), servingLabel)
        : servingLabel;
    return DropdownMenuItem(
      value: UnitDropdownItem.serving.toString(),
      // The serving's weight ends the text; at a large font it wraps
      // rather than being cut off.
      child: Text(servingText, overflow: TextOverflow.ellipsis, maxLines: 3),
    );
  }

  List<DropdownMenuItem<String>> _getSolidUnitDropdownItems(
    BuildContext context,
  ) {
    return [
      DropdownMenuItem(
        value: UnitDropdownItem.g.toString(),
        child: Text(
          S.of(context).gramUnit,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ),
      DropdownMenuItem(
        value: UnitDropdownItem.oz.toString(),
        child: Text(
          S.of(context).ozUnit,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ),
    ];
  }

  List<DropdownMenuItem<String>> _getLiquidUnitDropdownItems(
    BuildContext context,
  ) {
    // Liquids can be weighed or measured: g, ml and L are separate
    // options (1 L = 1000 ml at density ~1), never a combined ml/L.
    // g only for a known liquid — an unknown food already gets g
    // from the solid list and a duplicate value breaks the dropdown.
    return [
      if (widget.product.isLiquid && !widget.product.isSolid)
        DropdownMenuItem(
          value: UnitDropdownItem.g.toString(),
          child: Text(
            S.of(context).gramUnit,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      DropdownMenuItem(
        value: UnitDropdownItem.ml.toString(),
        child: Text(
          S.of(context).milliliterUnit,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ),
      DropdownMenuItem(
        value: UnitDropdownItem.l.toString(),
        child: Text(
          S.of(context).literUnit,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ),
      DropdownMenuItem(
        value: UnitDropdownItem.flOz.toString(),
        child: Text(
          S.of(context).flOzUnit,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ),
    ];
  }

  List<DropdownMenuItem<String>> _getOtherDropdownItems(BuildContext context) {
    return [
      DropdownMenuItem(
        value: UnitDropdownItem.gml.toString(),
        child: Text(
          "${S.of(context).notAvailableLabel} (${S.of(context).gramMilliliterUnit})",
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ),
    ];
  }
}
