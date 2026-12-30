import 'package:opennutritracker/core/presentation/main_tab_request.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import 'package:opennutritracker/core/utils/custom_text_input_formatter.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/domain/usecase/add_intake_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/add_tracked_day_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_kcal_goal_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_macro_goal_usecase.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/unit_calc.dart';
import 'package:opennutritracker/core/utils/energy_unit_provider.dart';
import 'package:opennutritracker/core/utils/id_generator.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/core/utils/numeric_input_guard.dart';
import 'package:opennutritracker/core/utils/navigation_predicates.dart';
import 'package:opennutritracker/core/utils/sheet_bottom_inset.dart';
import 'package:opennutritracker/core/utils/tracked_day_lock.dart';
import 'package:opennutritracker/features/add_meal/presentation/log_tray.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_groups_form.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/drained_basis_selector.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/ul_warning_lines.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/core/presentation/widgets/undo_snackbar.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/calendar_day_bloc.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/diary_bloc.dart';
import 'package:opennutritracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

String _t(
  BuildContext context, {
  required String zh,
  required String hant,
  required String es,
  required String en,
}) =>
    uiText(Localizations.localeOf(context), zh: zh, hant: hant, es: es, en: en);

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

  /// Full grouped catalog fields (macro/mineral/vitamin/other),
  /// same basis as the rest of the form.
  final Map<String, TextEditingController> _nutrientControllers =
      createNutrientControllers(null);

  bool _saving = false;
  Set<String> _estimatedIds = {};

  /// P1-01 chosen counting basis for a conflicting salt/sodium pair.
  String? _saltSodiumBasis;
  String? _drainedBasisPick;
  double? _drainedRatio;
  double? _drainedNetGrams, _drainedGrams;
  DrainedBasisFormState? _drainedForm;

  void _applyDrainedTransition() {
    final pick = _drainedBasisPick;
    if (pick == null) return;
    _drainedForm ??= DrainedBasisFormState(
      originBasis: drainedBasisDefault(_titleController.text),
    );
    final factor = _drainedForm!.transition(pick, _drainedRatio);
    if (factor != 1) {
      for (final c in [
        _energyController,
        _carbsController,
        _fatController,
        _proteinController,
        ..._nutrientControllers.values,
      ]) {
        c.text = scaleDrainedFieldText(c.text, factor);
      }
    }
  }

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
    // Live salt-equivalent helper under the sodium field, and
    // live UL warning lines (BUILD-14): any nutrient edit can
    // move the candidate across a cap.
    for (final controller in _nutrientControllers.values) {
      controller.addListener(_onRequiredFieldChanged);
    }
    // The button reads "Add" or "Add to list" from the list's state, which
    // a food arriving from a + changes while the sheet is open.
    widget.logTray?.addListener(_onTrayChanged);
  }

  @override
  void dispose() {
    widget.logTray?.removeListener(_onTrayChanged);
    _titleController.removeListener(_onRequiredFieldChanged);
    _energyController.removeListener(_onRequiredFieldChanged);
    for (final controller in _nutrientControllers.values) {
      controller.removeListener(_onRequiredFieldChanged);
    }
    _titleController.dispose();
    _energyController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _proteinController.dispose();
    _amountController.dispose();
    disposeNutrientControllers(_nutrientControllers);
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

  /// fix18 C4: non-numeric nutrient input ("<1" etc.) blocks
  /// submit instead of silently dropping to unknown.
  // Field labels are shown in the invalid-number message below,
  // so they follow the UI language; catalog ids pass through.
  String? get _invalidNumericField => firstInvalidNumericField({
    _t(context, zh: '能量', hant: '能量', es: 'Energía', en: 'Energy'):
        _energyController.text,
    _t(context, zh: '碳水', hant: '碳水', es: 'Carbohidratos', en: 'Carbohydrates'):
        _carbsController.text,
    _t(context, zh: '脂肪', hant: '脂肪', es: 'Grasa', en: 'Fat'):
        _fatController.text,
    _t(context, zh: '蛋白质', hant: '蛋白質', es: 'Proteína', en: 'Protein'):
        _proteinController.text,
    _t(context, zh: '份量', hant: '份量', es: 'Porción', en: 'Portion'):
        _amountController.text,
    for (final e in _nutrientControllers.entries) e.key: e.value.text,
  });

  bool get _canSubmit {
    if (_invalidNumericField != null) return false;
    final amount = _parsed(_amountController);
    final hasTitle = _titleController.text.trim().isNotEmpty;
    // P0-05: energy left blank is unknown (null), not 0, and does
    // not block logging; an explicit 0 kcal (mineral water, most
    // supplements) is kept as 0. Only a title and a positive
    // amount are required.
    return !_saving && hasTitle && amount != null && amount > 0;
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

    // P1-01: prompt on a conflicting salt/sodium pair before
    // saving; both originals are kept, only the chosen counts.
    final pair = saltSodiumFromControllers(_nutrientControllers);
    if (SaltSodium.normalizeBasis(_saltSodiumBasis) == null &&
        SaltSodium.hasConflict(sodiumMg: pair.sodiumMg, saltG: pair.saltG)) {
      final chosen = await showSaltSodiumConflictDialog(
        context,
        saltG: pair.saltG!,
        sodiumMg: pair.sodiumMg!,
      );
      if (!mounted) return;
      if (chosen == null) {
        setState(() => _saving = false);
        return;
      }
      _saltSodiumBasis = chosen;
    }

    final usesKj = context.read<EnergyUnitProvider>().usesKilojoules;
    final enteredEnergy = _parsed(_energyController);
    final kcal = enteredEnergy == null
        ? null
        : (usesKj ? UnitCalc.kjToKcal(enteredEnergy) : enteredEnergy);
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
      // P1-09: load the entry's day, not whatever day the diary
      // last showed — saving to a picked past day must land back
      // on that day's diary, never bounce to today.
      locator<CalendarDayBloc>().add(LoadCalendarDayEvent(widget.day));

      if (!mounted) return;
      final mealTypeLabel = _intakeTypeLabel(context, widget.intakeType);
      final scaffoldMessenger = ScaffoldMessenger.of(context);
      // Resolve the localized message before navigating: the push below
      // removes every route (including this sheet's), so reading from
      // context afterwards would be looking up a deactivated widget.
      final addedMessage = S.of(context).quickAddAddedSnack(mealTypeLabel);
      // P1-09: pop back to the EXISTING main route (like every
      // other add flow) and ask the diary to open on the entry's
      // day. pushNamedAndRemoveUntil recreated MainScreen +
      // DiaryPage, whose picked date reset to today.
      MainTabRequest.requestDiaryTab(day: widget.day);
      Navigator.of(
        context,
        rootNavigator: true,
      ).popUntil(namedRouteOrFirst(NavigationOptions.mainRoute));
      // BUILD-17 P1: adding gets the same 5s undo bar as deleting.
      final undoContext = context;
      showUndoableSnackBar(
        scaffoldMessenger,
        message: addedMessage,
        undoneMessage: uiUndoAddText(
          Localizations.localeOf(context),
          intake.meal.name ?? uiEntryFallback(Localizations.localeOf(context)),
        ),
        onUndo: () async {
          await locator<CalendarDayBloc>().deleteIntakeItem(
            undoContext,
            intake,
            intake.dateTime,
          );
          locator<HomeBloc>().add(const LoadItemsEvent());
          locator<DiaryBloc>().add(const LoadDiaryYearEvent());
          locator<CalendarDayBloc>().add(const RefreshCalendarDayEvent());
        },
      );
    } catch (e, st) {
      _log.severe('Quick Add save failed', e, st);
      Sentry.captureException(e, stackTrace: st);
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              context,
              zh: '保存失败，未记录，请重试',
              hant: '保存失敗，未記錄，請重試',
              es: 'No se guardó; inténtalo de nuevo',
              en: 'Save failed, not logged — please retry',
            ),
          ),
        ),
      );
    }
  }

  IntakeEntity _buildIntake({
    required double? kcal,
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
    final values = readNutrientControllers(
      _nutrientControllers,
      excludeIds: const {'energy', 'carbohydrates', 'fat', 'protein'},
    );
    values['energy'] = kcal;
    values['carbohydrates'] = carbs;
    values['fat'] = fat;
    values['protein'] = protein;
    values.updateAll((_, v) => per100(v));
    var nutriments = nutrimentsFromNutrientValues(
      values,
      estimatedIds: _estimatedIds,
      saltSodiumBasis: _saltSodiumBasis,
    );
    nutriments = nutriments.copyWith(
      extraNutrients100: {
        ...?nutriments.extraNutrients100,
        'drainedBasis':
            (_drainedBasisPick ?? drainedBasisDefault(title)) == 'drained'
            ? 1
            : 0,
        if (_drainedBasisPick == null) 'drainedBasisAssumed': 1,
        if (_drainedRatio != null && _drainedRatio! > 0 && _drainedRatio! < 100)
          'drainedRatio': _drainedRatio!,
        'drainedNetGrams': ?_drainedNetGrams,
        'drainedGrams': ?_drainedGrams,
      },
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

  /// UL-warning candidate from the current form values
  /// (BUILD-14), or null while the amount is not usable yet.
  /// Title/energy are not required for the warning: a supplement
  /// typed before its name still warns.
  UlCandidate? _ulCandidate(BuildContext context) {
    final amount = _parsed(_amountController);
    if (amount == null || amount <= 0) return null;
    try {
      final usesKj = context.read<EnergyUnitProvider>().usesKilojoules;
      final enteredEnergy = _parsed(_energyController);
      final intake = _buildIntake(
        kcal: enteredEnergy == null
            ? null
            : (usesKj ? UnitCalc.kjToKcal(enteredEnergy) : enteredEnergy),
        carbs: _parsed(_carbsController),
        fat: _parsed(_fatController),
        protein: _parsed(_proteinController),
        title: _titleController.text.trim().isEmpty
            ? 'quick-add'
            : _titleController.text.trim(),
      );
      return (
        meal: intake.meal,
        grams: intake.amount,
        isSupplement: widget.intakeType == IntakeTypeEntity.supplement,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final usesKj = context.watch<EnergyUnitProvider>().usesKilojoules;
    final s = S.of(context);
    final ulCandidate = _ulCandidate(context);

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
              isRequired: false,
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
            Text(
              _t(
                context,
                zh: '全部营养素（分组折叠，与1–7级守线对齐，K1/K2、D2/D3分开）',
                hant: '全部營養素（分組摺疊，與1–7級守線對齊，K1/K2、D2/D3分開）',
                es: 'Todos los nutrientes (grupos plegables, niveles 1–7)',
                en: 'All nutrients (grouped, aligned with tiers 1–7)',
              ),
            ),
            DrainedBasisSelector(
              name: _titleController.text,
              pick: _drainedBasisPick,
              onChanged: (v) => setState(() {
                _drainedBasisPick = v;
                _applyDrainedTransition();
              }),
              drainedRatio: _drainedRatio,
              onRatioChanged: (r) => setState(() {
                _drainedRatio = r;
                _applyDrainedTransition();
              }),
              drainedNetGrams: _drainedNetGrams,
              drainedGrams: _drainedGrams,
              onGramsChanged: (n, d) => setState(() {
                _drainedNetGrams = n;
                _drainedGrams = d;
              }),
            ),
            NutrientGroupsForm(
              controllers: _nutrientControllers,
              excludeIds: const {'energy', 'carbohydrates', 'fat', 'protein'},
              estimatedIds: _estimatedIds,
              onEstimatedChanged: (ids) => _estimatedIds = ids,
              saltSodiumBasis: _saltSodiumBasis,
              onSaltSodiumBasisChanged: (basis) =>
                  setState(() => _saltSodiumBasis = basis),
              supplementEntry: widget.intakeType == IntakeTypeEntity.supplement,
            ),
            const SizedBox(height: 16),
            // UL reminder in the form before submit (BUILD-14),
            // counting queued tray items; never blocks saving.
            if (ulCandidate != null)
              UlWarningLines(
                day: widget.day,
                candidates: [ulCandidate],
                queuedIntakes: ulQueuedIntakesFromTray(
                  widget.logTray,
                  type: widget.intakeType,
                  day: widget.day,
                ),
                isSupplement: widget.intakeType == IntakeTypeEntity.supplement,
                intakeType: widget.intakeType,
              ),
            if (_invalidNumericField != null) ...[
              Text(
                _t(
                  context,
                  zh: '「$_invalidNumericField」不是数值：低于检出限写法（如 <1）暂不支持，'
                      '请填确切数值、明确的0，或留空表示未知。',
                  hant: '「$_invalidNumericField」不是數值：低於檢出限寫法（如 <1）暫不支援，'
                      '請填確切數值、明確的0，或留空表示未知。',
                  es: '«$_invalidNumericField» no es un número: formatos como <1 no se '
                      'admiten; escribe un valor exacto, un 0 explícito o déjalo '
                      'vacío (desconocido).',
                  en: '“$_invalidNumericField” is not a number: below-detection '
                      'formats (e.g. <1) are not supported; enter an exact value, '
                      'an explicit 0, or leave blank for unknown.',
                ),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: 8),
            ],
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
