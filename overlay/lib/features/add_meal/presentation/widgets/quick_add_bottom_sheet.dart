import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import 'package:opennutritracker/core/utils/custom_text_input_formatter.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/domain/usecase/add_intake_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/add_tracked_day_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_kcal_goal_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_macro_goal_usecase.dart';
import 'package:opennutritracker/core/utils/calc/unit_calc.dart';
import 'package:opennutritracker/core/utils/energy_unit_provider.dart';
import 'package:opennutritracker/core/utils/id_generator.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/core/utils/sheet_bottom_inset.dart';
import 'package:opennutritracker/core/utils/tracked_day_lock.dart';
import 'package:opennutritracker/features/add_meal/presentation/log_tray.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/calendar_day_bloc.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/diary_bloc.dart';
import 'package:opennutritracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

class QuickAddBottomSheet extends StatefulWidget {
  final IntakeTypeEntity intakeType;
  final DateTime day;

  /// The add-food screen's "To log" list. Once it has items, the entry goes
  /// on the list and the sheet closes, instead of logging and leaving for
  /// home — which would drop everything already on the list. While it is
  /// empty the entry is logged at once, as before the list existed, and a
  /// second button puts it on the list instead (#1520). A food still on its
  /// way onto the list counts as an item (see [LogTray.collects]).
  final LogTray? logTray;

  /// Always put the entry on [logTray], never log it on its own. For a
  /// caller with unsaved foods of its own that are not on the list yet —
  /// the review screen, whose batch joins the list only when confirmed —
  /// which logging on its own would leave and lose.
  final bool addsToListOnly;

  const QuickAddBottomSheet({
    super.key,
    required this.intakeType,
    required this.day,
    this.logTray,
    this.addsToListOnly = false,
  });

  @override
  State<QuickAddBottomSheet> createState() => _QuickAddBottomSheetState();
}

class _QuickAddBottomSheetState extends State<QuickAddBottomSheet> {
  final _log = Logger('QuickAddBottomSheet');

  final _titleController = TextEditingController();
  final _energyController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();
  final _proteinController = TextEditingController();
  final _amountController = TextEditingController(text: '100');
  // Mineral label fields (mg, same basis as the rest of the form).
  final _sodiumController = TextEditingController();
  final _calciumController = TextEditingController();
  final _magnesiumController = TextEditingController();
  final _potassiumController = TextEditingController();
  final _ironController = TextEditingController();
  final _zincController = TextEditingController();
  final _dryResidueController = TextEditingController();
  final _bicarbonateController = TextEditingController();
  final _chlorideController = TextEditingController();

  bool _saving = false;

  /// False: values are totals for this entry (the original Quick Add
  /// meaning). True: values are per 100 g/ml as printed on a label —
  /// mineral-water labels give mg/L, so per 100 ml = mg/L / 10.
  bool _per100 = false;

  /// Entry amount unit: 'g', 'ml' or 'l' as separate options.
  String _unit = 'g';

  @override
  void initState() {
    super.initState();
    _titleController.addListener(_onRequiredFieldChanged);
    _energyController.addListener(_onRequiredFieldChanged);
    _amountController.addListener(_onRequiredFieldChanged);
    // Live salt-equivalent helper under the sodium field.
    _sodiumController.addListener(_onRequiredFieldChanged);
    // The button reads "Add" or "Add to list" from the list's state, which
    // a food arriving from a + changes while the sheet is open.
    widget.logTray?.addListener(_onTrayChanged);
  }

  @override
  void dispose() {
    widget.logTray?.removeListener(_onTrayChanged);
    _titleController.removeListener(_onRequiredFieldChanged);
    _energyController.removeListener(_onRequiredFieldChanged);
    _titleController.dispose();
    _energyController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _proteinController.dispose();
    _amountController.dispose();
    _sodiumController.dispose();
    _calciumController.dispose();
    _magnesiumController.dispose();
    _potassiumController.dispose();
    _ironController.dispose();
    _zincController.dispose();
    _dryResidueController.dispose();
    _bicarbonateController.dispose();
    _chlorideController.dispose();
    super.dispose();
  }

  void _onRequiredFieldChanged() => setState(() {});

  void _onTrayChanged() => setState(() {});

  double? _parsed(TextEditingController c) {
    final raw = c.text.trim().replaceAll(',', '.');
    if (raw.isEmpty) return null;
    final value = double.tryParse(raw);
    if (value == null || value < 0) return null;
    return value;
  }

  bool get _canSubmit {
    final energy = _parsed(_energyController);
    final amount = _parsed(_amountController);
    final hasTitle = _titleController.text.trim().isNotEmpty;
    // 0 kcal is a real entry (mineral water, most supplements), so
    // the button only needs a title, an energy value (0 allowed)
    // and a positive amount.
    return !_saving &&
        hasTitle &&
        energy != null &&
        amount != null &&
        amount > 0;
  }

  /// Amount in the base unit nutriments are stored against:
  /// grams or millilitres (1 L = 1000 ml, density ~1).
  double get _amountBase {
    final amount = _parsed(_amountController) ?? 100;
    return _unit == 'l' ? amount * 1000 : amount;
  }

  String get _storedUnit => _unit == 'l' ? 'ml' : _unit;

  /// Whether the main button adds to the list rather than logging.
  bool get _addsToList {
    final logTray = widget.logTray;
    return logTray != null && (widget.addsToListOnly || logTray.collects);
  }

  Future<void> _onSubmit({bool toList = false}) async {
    if (!_canSubmit) return;
    setState(() => _saving = true);

    final usesKj = context.read<EnergyUnitProvider>().usesKilojoules;
    final enteredEnergy = _parsed(_energyController)!;
    final kcal = usesKj ? UnitCalc.kjToKcal(enteredEnergy) : enteredEnergy;
    final carbs = _parsed(_carbsController);
    final fat = _parsed(_fatController);
    final protein = _parsed(_proteinController);
    final title = _titleController.text.trim();

    try {
      final intake = _buildIntake(
        kcal: kcal,
        carbs: carbs,
        fat: fat,
        protein: protein,
        title: title,
      );
      final logTray = widget.logTray;
      // Asked again, not taken from the press: a food that reached the list
      // since must not be left behind by logging on its own.
      if (logTray != null && (toList || _addsToList)) {
        logTray.add(
          LogTrayItem(
            meal: intake.meal,
            unit: intake.unit,
            amount: intake.amount,
            amountLabel: S.of(context).quickAddCardLabel,
          ),
        );
        Navigator.of(context).pop();
        return;
      }
      // The entry and its row together, so no reconciliation counts the
      // entry before the row has it (#1317).
      final saved = await withTrackedDayLockOnProfile(() async {
        await locator<AddIntakeUsecase>().addIntake(intake);
        await _updateTrackedDay(intake);
        return true;
      });
      if (saved != true) {
        if (mounted) setState(() => _saving = false);
        return;
      }

      locator<HomeBloc>().add(const LoadItemsEvent());
      locator<DiaryBloc>().add(const LoadDiaryYearEvent());
      locator<CalendarDayBloc>().add(RefreshCalendarDayEvent());

      if (!mounted) return;
      final mealTypeLabel = _intakeTypeLabel(context, widget.intakeType);
      final scaffoldMessenger = ScaffoldMessenger.of(context);
      // Resolve the localized message before navigating: the push below
      // removes every route (including this sheet's), so reading from
      // context afterwards would be looking up a deactivated widget.
      final addedMessage = S.of(context).quickAddAddedSnack(mealTypeLabel);
      Navigator.of(
        context,
        rootNavigator: true,
      ).pushNamedAndRemoveUntil(NavigationOptions.mainRoute, (route) => false);
      scaffoldMessenger.showSnackBar(SnackBar(content: Text(addedMessage)));
    } catch (e, st) {
      _log.severe('Quick Add save failed', e, st);
      Sentry.captureException(e, stackTrace: st);
      if (!mounted) return;
      setState(() => _saving = false);
    }
  }

  IntakeEntity _buildIntake({
    required double kcal,
    required double? carbs,
    required double? fat,
    required double? protein,
    required String title,
  }) {
    // Nutriments are stored per 100 g/ml. In per-100 mode the typed
    // values already are; in total mode they are scaled by the entry
    // amount so totals math returns exactly what was typed. With the
    // default 100 g amount this is the original Quick Add behaviour.
    final amountBase = _amountBase;
    double? per100(double? value) =>
        value == null ? null : (_per100 ? value : value * 100 / amountBase);
    final nutriments = MealNutrimentsEntity(
      energyKcal100: per100(kcal),
      carbohydrates100: per100(carbs),
      fat100: per100(fat),
      proteins100: per100(protein),
      sugars100: null,
      saturatedFat100: null,
      fiber100: null,
      // Sodium is canonical; no salt value is stored alongside it,
      // so nothing double-counts (salt is a display conversion).
      sodium100: per100(_parsed(_sodiumController)),
      calcium100: per100(_parsed(_calciumController)),
      magnesium100: per100(_parsed(_magnesiumController)),
      potassium100: per100(_parsed(_potassiumController)),
      iron100: per100(_parsed(_ironController)),
      zinc100: per100(_parsed(_zincController)),
      dryResidue100: per100(_parsed(_dryResidueController)),
      bicarbonate100: per100(_parsed(_bicarbonateController)),
      chloride100: per100(_parsed(_chlorideController)),
    );
    final meal = MealEntity(
      code: IdGenerator.getUniqueID(),
      name: title,
      url: null,
      mealQuantity: amountBase.toString(),
      mealUnit: _storedUnit,
      servingQuantity: null,
      servingUnit: _storedUnit,
      servingSize: '',
      nutriments: nutriments,
      source: MealSourceEntity.custom,
    );
    return IntakeEntity(
      id: IdGenerator.getUniqueID(),
      unit: _storedUnit,
      amount: amountBase,
      type: widget.intakeType,
      meal: meal,
      dateTime: widget.day,
    );
  }

  Future<void> _updateTrackedDay(IntakeEntity intake) async {
    final addTrackedDay = locator<AddTrackedDayUsecase>();
    final hasTrackedDay = await addTrackedDay.hasTrackedDay(widget.day);
    if (!hasTrackedDay) {
      final kcalGoal = await locator<GetKcalGoalUsecase>().getKcalGoal();
      final macroGoal = locator<GetMacroGoalUsecase>();
      await addTrackedDay.addNewTrackedDayIfAbsent(
        widget.day,
        kcalGoal,
        await macroGoal.getCarbsGoal(kcalGoal),
        await macroGoal.getFatsGoal(kcalGoal),
        await macroGoal.getProteinsGoal(kcalGoal),
      );
    }
    await addTrackedDay.addDayCaloriesTracked(widget.day, intake.totalKcal);
    await addTrackedDay.addDayMacrosTracked(
      widget.day,
      carbsTracked: intake.totalCarbsGram,
      fatTracked: intake.totalFatsGram,
      proteinTracked: intake.totalProteinsGram,
    );
  }

  String _intakeTypeLabel(BuildContext context, IntakeTypeEntity type) {
    switch (type) {
      case IntakeTypeEntity.breakfast:
        return S.of(context).breakfastLabel;
      case IntakeTypeEntity.lunch:
        return S.of(context).lunchLabel;
      case IntakeTypeEntity.dinner:
        return S.of(context).dinnerLabel;
      case IntakeTypeEntity.snack:
        return S.of(context).snackLabel;
      case IntakeTypeEntity.supplement:
        return S.of(context).supplementLabel;
    }
  }

  @override
  Widget build(BuildContext context) {
    final usesKj = context.watch<EnergyUnitProvider>().usesKilojoules;
    final s = S.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: sheetBottomInset(context)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                s.quickAddBottomSheetTitle,
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
            ),
            _field(
              controller: _titleController,
              identifier: 'quick-add-title',
              label: s.quickAddTitleHint,
              isRequired: true,
              numeric: false,
              autofocus: true,
            ),
            Semantics(
              identifier: 'quick-add-basis',
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text(s.quickAddBasisTotalLabel),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text(s.quickAddBasisPer100Label),
                  ),
                ],
                selected: {_per100},
                onSelectionChanged: (selection) =>
                    setState(() => _per100 = selection.first),
              ),
            ),
            if (_per100) ...[
              const SizedBox(height: 8),
              Text(
                s.quickAddPer100Hint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _field(
                    controller: _amountController,
                    identifier: 'quick-add-amount',
                    label: s.quickAddAmountLabel,
                    isRequired: true,
                    numeric: true,
                  ),
                ),
                const SizedBox(width: 12),
                Semantics(
                  identifier: 'quick-add-unit',
                  child: SegmentedButton<String>(
                    segments: [
                      ButtonSegment(value: 'g', label: Text(s.gramUnit)),
                      ButtonSegment(value: 'ml', label: Text(s.milliliterUnit)),
                      ButtonSegment(value: 'l', label: Text(s.literUnit)),
                    ],
                    selected: {_unit},
                    onSelectionChanged: (selection) =>
                        setState(() => _unit = selection.first),
                    showSelectedIcon: false,
                  ),
                ),
              ],
            ),
            _field(
              controller: _energyController,
              identifier: 'quick-add-energy',
              label: usesKj
                  ? s.quickAddEnergyLabelKj
                  : s.quickAddEnergyLabelKcal,
              isRequired: true,
              numeric: true,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _field(
                    controller: _carbsController,
                    identifier: 'quick-add-carbs',
                    label: s.quickAddCarbsHint,
                    isRequired: false,
                    numeric: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _field(
                    controller: _fatController,
                    identifier: 'quick-add-fat',
                    label: s.quickAddFatHint,
                    isRequired: false,
                    numeric: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _field(
                    controller: _proteinController,
                    identifier: 'quick-add-protein',
                    label: s.quickAddProteinHint,
                    isRequired: false,
                    numeric: true,
                  ),
                ),
              ],
            ),
            ExpansionTile(
              title: Text(s.quickAddMineralsHint),
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(top: 4),
              children: [
                _field(
                  controller: _sodiumController,
                  identifier: 'quick-add-sodium',
                  label: '${s.sodiumLabel} (mg)',
                  isRequired: false,
                  numeric: true,
                  helperText: _sodiumSaltHelper(),
                ),
                _field(
                  controller: _calciumController,
                  identifier: 'quick-add-calcium',
                  label: '${s.calciumLabel} (mg)',
                  isRequired: false,
                  numeric: true,
                ),
                _field(
                  controller: _magnesiumController,
                  identifier: 'quick-add-magnesium',
                  label: '${s.magnesiumLabel} (mg)',
                  isRequired: false,
                  numeric: true,
                ),
                _field(
                  controller: _potassiumController,
                  identifier: 'quick-add-potassium',
                  label: '${s.potassiumLabel} (mg)',
                  isRequired: false,
                  numeric: true,
                ),
                _field(
                  controller: _dryResidueController,
                  identifier: 'quick-add-dry-residue',
                  label: '${s.dryResidueLabel} (mg)',
                  isRequired: false,
                  numeric: true,
                ),
                _field(
                  controller: _bicarbonateController,
                  identifier: 'quick-add-bicarbonate',
                  label: '${s.bicarbonateLabel} (mg)',
                  isRequired: false,
                  numeric: true,
                ),
                _field(
                  controller: _chlorideController,
                  identifier: 'quick-add-chloride',
                  label: '${s.chlorideLabel} (mg)',
                  isRequired: false,
                  numeric: true,
                ),
                _field(
                  controller: _ironController,
                  identifier: 'quick-add-iron',
                  label: '${s.ironLabel} (mg)',
                  isRequired: false,
                  numeric: true,
                ),
                _field(
                  controller: _zincController,
                  identifier: 'quick-add-zinc',
                  label: '${s.zincLabel} (mg)',
                  isRequired: false,
                  numeric: true,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Semantics(
              identifier: 'quick-add-submit',
              child: FilledButton(
                onPressed: _canSubmit
                    ? () => _onSubmit(toList: _addsToList)
                    : null,
                child: _saving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        _addsToList ? s.addToListLabel : s.quickAddSubmitLabel,
                      ),
              ),
            ),
            if (widget.logTray != null && !_addsToList) ...[
              const SizedBox(height: 8),
              Semantics(
                identifier: 'quick-add-add-to-list',
                child: OutlinedButton(
                  onPressed: _canSubmit ? () => _onSubmit(toList: true) : null,
                  child: Text(s.addToListLabel),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Sodium is canonical; salt is only its display conversion
  /// (salt g = sodium mg x 2.5 / 1000), never stored or accumulated
  /// a second time.
  String? _sodiumSaltHelper() {
    final sodiumMg = _parsed(_sodiumController);
    if (sodiumMg == null) return null;
    final saltG = sodiumMg * 2.5 / 1000;
    final salt = saltG.toStringAsFixed(3).replaceAll(RegExp(r'\.?0+$'), '');
    return '≈ $salt g salt';
  }

  Widget _field({
    required TextEditingController controller,
    required String identifier,
    required String label,
    required bool isRequired,
    required bool numeric,
    bool autofocus = false,
    String? helperText,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        identifier: identifier,
        child: TextField(
          controller: controller,
          autofocus: autofocus,
          keyboardType: numeric
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          inputFormatters: numeric
              ? CustomTextInputFormatter.doubleOnly()
              : null,
          decoration: InputDecoration(
            labelText: isRequired ? '$label *' : label,
            helperText: helperText,
            border: const OutlineInputBorder(),
          ),
        ),
      ),
    );
  }
}
