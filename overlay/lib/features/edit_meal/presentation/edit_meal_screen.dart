import 'dart:async';
import 'dart:math' as math;

import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logging/logging.dart';
import 'package:opennutritracker/core/data/data_source/custom_meal_data_source.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:opennutritracker/core/presentation/widgets/app_card.dart';
import 'package:opennutritracker/core/presentation/widgets/user_image_picker_tile.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/barcode_validator.dart';
import 'package:opennutritracker/core/utils/user_image_storage.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/unit_calc.dart';
import 'package:opennutritracker/core/utils/custom_text_input_formatter.dart';
import 'package:opennutritracker/core/utils/energy_unit_provider.dart';
import 'package:opennutritracker/core/utils/extensions.dart';
import 'package:opennutritracker/core/utils/food_name_validator.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/core/utils/numeric_input_guard.dart';
import 'package:opennutritracker/core/utils/navigation_predicates.dart';
import 'package:opennutritracker/features/add_meal/presentation/log_tray.dart';
import 'package:opennutritracker/features/add_meal/presentation/screens/paste_nutrition_label_screen.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_groups_form.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/drained_basis_selector.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/add_meal/util/per_dose.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/edit_meal/presentation/bloc/edit_meal_bloc.dart';
import 'package:opennutritracker/features/edit_meal/presentation/widgets/default_meal_image.dart';
import 'package:opennutritracker/features/meal_detail/meal_detail_screen.dart';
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

/// (zh, hant, es, en) display nouns for a stored per-dose unit
/// （粒/片/份/胶囊/tablet/capsule). Display only — the stored
/// unit value is never rewritten.
(String, String, String, String) _doseUnitNouns(String stored) =>
    switch (stored) {
      '片' || 'tablet' => ('片', '片', 'comprimido', 'tablet'),
      '胶囊' || 'capsule' => ('胶囊', '膠囊', 'cápsula', 'capsule'),
      '份' => ('份', '份', 'porción', 'serving'),
      _ => ('粒', '粒', 'unidad', 'dose'),
    };

String _doseUnitLabel(BuildContext context, String stored) {
  final n = _doseUnitNouns(stored);
  return _t(context, zh: n.$1, hant: n.$2, es: n.$3, en: n.$4);
}

/// Display label for a nutrient-controller key (catalog id or
/// `fortifiedAmount:<id>`), for validation messages.
String _nutrientFieldLabel(BuildContext context, String id) {
  const prefix = 'fortifiedAmount:';
  final locale = Localizations.localeOf(context);
  if (id.startsWith(prefix)) {
    final name = budgetNutrientName(locale, id.substring(prefix.length));
    return _t(
      context,
      zh: '强化量（$name）',
      hant: '強化量（$name）',
      es: 'Cantidad fortificada ($name)',
      en: 'Fortified amount ($name)',
    );
  }
  return budgetNutrientName(locale, id);
}

class EditMealScreen extends StatefulWidget {
  const EditMealScreen({super.key});

  @override
  State<EditMealScreen> createState() => _EditMealScreenState();
}

class _EditMealScreenState extends State<EditMealScreen> {
  final log = Logger('EditMealScreen');
  late MealEntity _mealEntity;
  late DateTime _day;
  late IntakeTypeEntity _intakeTypeEntity;
  late bool _usesImperialUnits;
  LogTray? _logTray;

  late bool _editOnly;

  /// Diary entry this edit came from, when opened via a diary item's
  /// Edit action. Saving rewrites that one entry's meal snapshot with
  /// the edited food (GY 2026-12-22); same-name history is untouched.
  String? _intakeId;

  late EditMealBloc _editMealBloc;

  /// Tracks the active form view (#232). Hydrated from ConfigDBO once the
  /// bloc finishes loading, and persisted back whenever the user toggles.
  CustomMealFormMode _formMode = CustomMealFormMode.simple;
  bool _formModeHydrated = false;

  final _nameTextController = TextEditingController();
  final _brandsTextController = TextEditingController();
  final _barcodeTextController = TextEditingController();
  final _mealQuantityTextController = TextEditingController();
  final _servingQuantityTextController = TextEditingController();
  final _baseQuantityTextController = TextEditingController();
  final _kcalTextController = TextEditingController();
  final _carbsTextController = TextEditingController();
  final _fatTextController = TextEditingController();
  final _proteinTextController = TextEditingController();
  // Advanced-mode micronutrient controllers (#232 follow-up: all 10 panel nutrients)
  final _fiberTextController = TextEditingController();
  final _saturatedFatTextController = TextEditingController();
  final _sugarsTextController = TextEditingController();
  final _sodiumTextController = TextEditingController();
  final _calciumTextController = TextEditingController();
  final _ironTextController = TextEditingController();
  final _potassiumTextController = TextEditingController();
  final _magnesiumTextController = TextEditingController();
  final _vitaminDTextController = TextEditingController();
  final _vitaminB12TextController = TextEditingController();
  final _dryResidueTextController = TextEditingController();
  final _bicarbonateTextController = TextEditingController();
  final _chlorideTextController = TextEditingController();

  /// Full grouped catalog form (macro/mineral/vitamin/other, K1/K2 and
  /// D2/D3 separate), keyed by budget nutrientId. The individual
  /// controllers above mirror their catalog fields at save time.
  final Map<String, TextEditingController> _nutrientControllers =
      createNutrientControllers(null);

  /// Declared-estimate nutrientIds for this food (toggle in the
  /// grouped form); seeded from the meal, saved back with it.
  Set<String> _estimatedIds = {};

  /// P1-01 chosen counting basis for a conflicting printed
  /// salt/sodium pair (form notice / save dialog).
  String? _saltSodiumBasis;
  String? _drainedBasisPick;
  double? _drainedRatio;
  double? _drainedNetGrams, _drainedGrams;
  // fix26.6 imperial roundtrip guard: original metric texts +
  // imperial display texts; unedited save keeps metric exact.
  String? _origMealQtyMetric, _origServingQtyMetric;
  String? _dispMealQtyImperial, _dispServingQtyImperial;

  /// Caliber field values currently read against (fix26.3):
  /// pick change rescales fields immediately; save must not
  /// rescale again.
  String? _drainedFieldsBasis;

  DrainedBasisFormState? _drainedForm;

  void _applyDrainedTransition() {
    final pick = _drainedBasisPick;
    if (pick == null) return;
    _drainedForm ??= DrainedBasisFormState(
      originBasis: drainedBasisPickFor(
        _mealEntity.nutriments.extraNutrients100,
        _mealEntity.name ?? '',
      ),
    );
    final factor = _drainedForm!.transition(
      pick,
      _drainedRatio ?? drainedRatioOf(_mealEntity.nutriments.extraNutrients100),
    );
    _drainedFieldsBasis = _drainedForm!.fieldsBasis;
    if (factor != 1) {
      for (final c in _allNutrientControllers) {
        c.text = scaleDrainedFieldText(c.text, factor);
      }
    }
  }

  void _onDrainedPick(String pick) {
    setState(() {
      _drainedBasisPick = pick;
      _applyDrainedTransition();
    });
  }

  void _onDrainedRatio(double? ratio) {
    setState(() {
      _drainedRatio = ratio;
      _applyDrainedTransition();
    });
  }

  // g, ml and L are separate options; g/ml stays the unknown-unit
  // fallback at index 2 (existing code references it by index).
  final _units = ['g', 'ml', 'g/ml', 'l'];
  String? selectedUnit;
  bool _isTotal = false;
  // Default on so behaviour matches what existing users are used to — the
  // meal is saved to their custom list unless they actively untick the box.
  // #249 adds the *option* to skip the save; it does not change the default.
  bool _saveForLater = true;

  late List<ButtonSegment<String>> _mealUnitButtonSegment;

  // didChangeDependencies is called on every dependency change, including
  // ones triggered by Navigator pops returning from sub-pages (the barcode
  // scanner among them). Without this guard the controllers would get
  // re-seeded from _mealEntity.code on every return, wiping a value the
  // user just scanned into the field.
  bool _initialised = false;

  String baseQuantity = "100";

  /// P0-01 (fix14): per-dose supplement basis （粒/片/份） when this
  /// form edits a per-tablet entry. Form values then read as
  /// per-dose amounts (stored x100), quantity 1 = 1 dose, and the
  /// detail screen defaults to 1 dose — never 100 g.
  String? _perDoseUnit;
  MealEntity? _perDoseMeal;

  List<TextEditingController> get _allNutrientControllers => [
    _kcalTextController,
    _carbsTextController,
    _fatTextController,
    _proteinTextController,
    _fiberTextController,
    _sugarsTextController,
    _sodiumTextController,
    _calciumTextController,
    _ironTextController,
    _potassiumTextController,
    _magnesiumTextController,
    _vitaminDTextController,
    _vitaminB12TextController,
    _dryResidueTextController,
    _bicarbonateTextController,
    _chlorideTextController,
    ..._nutrientControllers.values,
  ];

  /// Stored per-100 fields hold per-dose x100; the form shows the
  /// label's per-dose figure, so seeded controllers divide by 100
  /// and saving with base quantity 1 multiplies back.
  void _divideNutrientControllersBy100() {
    for (final c in _allNutrientControllers) {
      final v = double.tryParse(c.text.trim().replaceAll(',', '.'));
      if (v == null) continue;
      var text = (v / 100).toStringAsFixed(6);
      if (text.contains('.')) {
        text = text
            .replaceFirst(RegExp(r'0+$'), '')
            .replaceFirst(RegExp(r'\.$'), '');
      }
      c.text = text;
    }
  }

  /// Tracks the unit the energy field was last rendered in, so that when
  /// the user flips between kcal and kJ in Settings mid-edit we can
  /// re-display the same underlying energy in the new unit. `null` until
  /// the first build seeds the field.
  bool? _lastRenderedUsesKj;

  // #64 follow-up: user-attached photo for a custom meal. Mirrors
  // _mealEntity.localImagePath but is held separately so the picker
  // can update the on-screen preview before the parent entity is
  // rebuilt at save time.
  String? _localImagePath;
  bool _localImageCleared = false;

  @override
  void initState() {
    super.initState();
    // Initialize once, not during build.
    _editMealBloc = locator<EditMealBloc>();
    _editMealBloc.add(InitializeEditMealEvent());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;

    final args =
        ModalRoute.of(context)?.settings.arguments as EditMealScreenArguments;
    _mealEntity = args.mealEntity;
    // Supplementing a database product whose barcode already has a
    // custom version edits that custom version instead, so saving can
    // never overwrite or clear the user's existing custom food (or
    // records logged from it) with database values.
    if (_mealEntity.source != MealSourceEntity.custom &&
        _mealEntity.code != null &&
        isBarcodeFormatValid(_mealEntity.code!)) {
      try {
        final existing = locator<CustomMealDataSource>()
            .getAllCustomMeals()
            .where((dbo) => dbo.code == _mealEntity.code)
            .firstOrNull;
        if (existing != null) {
          _mealEntity = MealEntity.fromMealDBO(existing);
        }
      } catch (_) {
        // No custom-meal store registered (tests): edit as given.
      }
    }
    _day = args.day;
    _intakeTypeEntity = args.intakeTypeEntity;
    _usesImperialUnits = args.usesImperialUnits;
    _editOnly = args.editOnly;
    _intakeId = args.intakeId;
    _logTray = args.logTray;

    _nameTextController.text = _mealEntity.name ?? "";
    _brandsTextController.text = _mealEntity.brands ?? "";
    // MealEntity.code is dual-purpose: it carries a real product barcode for
    // OFF / FDC scans, but for custom meals MealEntity.empty() seeds it with
    // an internal UUID that the user should never see in the Barcode input.
    // Only show codes that actually look like a retail barcode (8–14 digits);
    // anything else means there isn't a user-visible barcode yet.
    final existingCode = _mealEntity.code;
    _barcodeTextController.text =
        (existingCode != null && isBarcodeFormatValid(existingCode))
        ? existingCode
        : "";
    _mealQuantityTextController.text =
        _mealEntity.mealQuantity?.withDotDecimal() ?? "";
    _servingQuantityTextController.text = _mealEntity.servingQuantity
        .toStringOrEmpty();
    // Seed the energy field in the user's currently-selected unit (#177
    // follow-up). Storage stays kcal — we only translate at the edges.
    final usesKjOnLoad = Provider.of<EnergyUnitProvider>(
      context,
      listen: false,
    ).usesKilojoules;
    _kcalTextController.text = _formatStoredKcalForDisplay(
      _mealEntity.nutriments.energyKcal100,
      usesKjOnLoad,
    );
    _lastRenderedUsesKj = usesKjOnLoad;
    _carbsTextController.text = _mealEntity.nutriments.carbohydrates100
        .toStringOrEmpty();
    _fatTextController.text = _mealEntity.nutriments.fat100.toStringOrEmpty();
    _proteinTextController.text = _mealEntity.nutriments.proteins100
        .toStringOrEmpty();
    _fiberTextController.text = _mealEntity.nutriments.fiber100
        .toStringOrEmpty();
    _saturatedFatTextController.text = _mealEntity.nutriments.saturatedFat100
        .toStringOrEmpty();
    _sugarsTextController.text = _mealEntity.nutriments.sugars100
        .toStringOrEmpty();
    _sodiumTextController.text = _mealEntity.nutriments.sodium100
        .toStringOrEmpty();
    _calciumTextController.text = _mealEntity.nutriments.calcium100
        .toStringOrEmpty();
    _ironTextController.text = _mealEntity.nutriments.iron100.toStringOrEmpty();
    _potassiumTextController.text = _mealEntity.nutriments.potassium100
        .toStringOrEmpty();
    _magnesiumTextController.text = _mealEntity.nutriments.magnesium100
        .toStringOrEmpty();
    _vitaminDTextController.text = _mealEntity.nutriments.vitaminD100
        .toStringOrEmpty();
    _vitaminB12TextController.text = _mealEntity.nutriments.vitaminB12100
        .toStringOrEmpty();
    _dryResidueTextController.text = _mealEntity.nutriments.dryResidue100
        .toStringOrEmpty();
    _bicarbonateTextController.text = _mealEntity.nutriments.bicarbonate100
        .toStringOrEmpty();
    _chlorideTextController.text = _mealEntity.nutriments.chloride100
        .toStringOrEmpty();
    fillNutrientControllers(_nutrientControllers, _mealEntity.nutriments);
    _perDoseUnit = perDoseUnitOf(_mealEntity);
    if (_perDoseUnit == null) {
      // fix18 C1: show the basis the values are read against.
      // Stored nutriments are per-100 and the save path already
      // treated a blank base as 100; leaving it blank hid the
      // basis (1 g/ml proxy supplement reopened with no basis
      // and B6 reading 500 with no context).
      _baseQuantityTextController.text = '100';
      baseQuantity = '100';
    }
    if (_perDoseUnit != null) {
      _perDoseMeal = normalizePerDoseMeal(_mealEntity);
      _mealQuantityTextController.text = '1';
      _servingQuantityTextController.text = '1';
      _baseQuantityTextController.text = '1';
      baseQuantity = '1';
      _divideNutrientControllersBy100();
    }
    _estimatedIds = {...?_mealEntity.nutriments.estimatedNutrientIds};
    _saltSodiumBasis = _mealEntity.nutriments.saltSodiumBasis;
    // Sodium helper shows the salt equivalent live (display only).
    _nutrientControllers['sodium']!.addListener(() {
      if (mounted) setState(() {});
    });
    _localImagePath = _mealEntity.localImagePath;
    // Plain water whose record omits macros: they stay unknown
    // (P0-05). Name-based inference must not write an explicit 0
    // the label never printed; unknown macros save and log fine.
    selectedUnit = _switchButtonUnit(_mealEntity.mealUnit);

    // Convert meal size to imperial units if necessary (never for
    // per-dose entries: 1 粒 is 1 粒 in every unit system).
    if (_usesImperialUnits && _perDoseUnit == null) {
      _origMealQtyMetric = _mealQuantityTextController.text;
      _origServingQtyMetric = _servingQuantityTextController.text;
      _mealQuantityTextController.text = _convertToImperial(
        _mealQuantityTextController.text,
        _mealEntity.mealUnit ?? "0",
      );
      _servingQuantityTextController.text = _convertToImperial(
        _servingQuantityTextController.text,
        _mealEntity.mealUnit ?? "0",
      );
      _dispMealQtyImperial = _mealQuantityTextController.text;
      _dispServingQtyImperial = _servingQuantityTextController.text;
    }

    _mealUnitButtonSegment = [
      ButtonSegment(
        value: _units[0],
        label: Text(
          _usesImperialUnits ? S.of(context).ozUnit : S.of(context).gramUnit,
        ),
      ),
      ButtonSegment(
        value: _units[1],
        label: Text(
          _usesImperialUnits
              ? S.of(context).flOzUnit
              : S.of(context).milliliterUnit,
        ),
      ),
      ButtonSegment(value: _units[3], label: Text(S.of(context).literUnit)),
      ButtonSegment(
        value: _units[2],
        label: Text(S.of(context).gramMilliliterUnit),
      ),
    ];
  }

  @override
  void dispose() {
    _nameTextController.dispose();
    _brandsTextController.dispose();
    _barcodeTextController.dispose();
    _mealQuantityTextController.dispose();
    _servingQuantityTextController.dispose();
    _baseQuantityTextController.dispose();
    _kcalTextController.dispose();
    _carbsTextController.dispose();
    _fatTextController.dispose();
    _proteinTextController.dispose();
    disposeNutrientControllers(_nutrientControllers);
    // Do not close _editMealBloc here if provided as a singleton by locator.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch the energy-unit provider so the form reacts when the user
    // flips between kcal and kJ in Settings while this screen is open.
    final usesKj = context.watch<EnergyUnitProvider>().usesKilojoules;
    _maybeReinterpretKcalField(usesKj);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    return SafeArea(
      child: Scaffold(
        backgroundColor: palette.canvas,
        appBar: AppBar(
          backgroundColor: palette.canvas,
          surfaceTintColor: Colors.transparent,
          toolbarHeight: MediaQuery.textScalerOf(context).scale(kToolbarHeight),
          title: Text(
            S.of(context).editMealLabel,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Dimens.spacing16,
                0,
                Dimens.spacing16,
                0,
              ),
              child: Semantics(
                identifier: 'edit-meal-save',
                child: FilledButton(
                  onPressed: () => _onSavePressed(_usesImperialUnits),
                  style: FilledButton.styleFrom(
                    shape: const RoundedRectangleBorder(
                      borderRadius: Dimens.borderRadiusM,
                    ),
                  ),
                  child: Text(S.of(context).buttonSaveLabel),
                ),
              ),
            ),
          ],
        ),
        body: BlocBuilder<EditMealBloc, EditMealState>(
          bloc: _editMealBloc,
          builder: (BuildContext context, EditMealState state) {
            if (state is EditMealLoadingState) {
              return _getLoadingContent();
            } else if (state is EditMealLoadedState) {
              if (!_formModeHydrated) {
                _formMode = _mealEntity.source == MealSourceEntity.custom
                    ? state.formMode
                    : CustomMealFormMode.advanced;
                _formModeHydrated = true;
              }
              return _getLoadedContent(state.usesImperialUnits, usesKj);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  /// Re-interpret whatever the user has typed in the energy field when
  /// the active energy unit changes mid-edit. The current text is
  /// interpreted as the previously-rendered unit, converted to the new
  /// unit, and written back so the displayed quantity matches the new
  /// unit suffix. We round to one decimal place to keep the field tidy.
  void _maybeReinterpretKcalField(bool usesKj) {
    if (_lastRenderedUsesKj == null || _lastRenderedUsesKj == usesKj) {
      _lastRenderedUsesKj = usesKj;
      return;
    }
    final current = parseLenientDouble(_kcalTextController.text);
    if (current != null) {
      final converted = usesKj
          ? UnitCalc.kcalToKj(current)
          : UnitCalc.kjToKcal(current);
      _kcalTextController.text = double.parse(
        converted.toStringAsFixed(1),
      ).toStringOrEmpty();
    }
    _lastRenderedUsesKj = usesKj;
  }

  /// Convert a stored kcal value into the string the user should see in
  /// the energy field, given the active unit. One decimal place is
  /// plenty for an input field; saving rounds back to kcal anyway.
  String _formatStoredKcalForDisplay(double? storedKcal, bool usesKj) {
    if (storedKcal == null) return "";
    final display = usesKj ? UnitCalc.kcalToKj(storedKcal) : storedKcal;
    return double.parse(display.toStringAsFixed(1)).toStringOrEmpty();
  }

  Widget _getLoadingContent() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _getLoadedContent(bool usesImperialUnits, bool usesKj) {
    final isSimple = _formMode == CustomMealFormMode.simple;
    final energyUnitSuffix = usesKj ? 'kJ' : 'kcal';
    // The mass unit every Advanced field is read in, following the unit
    // selector (now the first Advanced field) so the labels and the per-100
    // helper all track the user's choice (#495).
    final unitSuffix = _perDoseUnit != null
        ? _doseUnitLabel(context, _perDoseUnit!)
        : _massUnitSuffix(context);
    final doseNouns = _perDoseUnit == null
        ? null
        : _doseUnitNouns(_perDoseUnit!);
    final String advancedHelper = doseNouns != null
        ? _t(
            context,
            zh: '每${doseNouns.$1}含量',
            hant: '每${doseNouns.$2}含量',
            es: 'Contenido por ${doseNouns.$3}',
            en: 'Content per ${doseNouns.$4}',
          )
        : _isTotal
        ? S.of(context).mealNutrientsTotalLabel
        : S
              .of(context)
              .mealNutrientsPerQtyLabel(_getDisplayQuantity(), unitSuffix);
    final String energyHelper = isSimple
        ? S.of(context).customMealFormSimpleFieldHelper(energyUnitSuffix)
        : advancedHelper;
    final String macroHelper = isSimple
        ? S.of(context).customMealFormSimpleFieldHelper('g')
        : advancedHelper;
    // perQtyHelper is the advanced-mode helper, passed to the micronutrient fields.
    final String? perQtyHelper = isSimple ? null : advancedHelper;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Custom meals get the same picker tile recipes use — a single
        // tappable circle with an overlay camera icon, "Add a photo"
        // text beneath, and a bottom-sheet for the action choice.
        // OFF / FDC entries keep the existing remote-image avatar:
        // they cannot have a user-attached photo, so showing the
        // picker affordance would be misleading.
        if (_mealEntity.source == MealSourceEntity.custom)
          Center(
            child: UserImagePickerTile(
              kind: UserImageKind.meal,
              imagePath: _localImagePath,
              onPickFromGallery: () => _onPickMealImage(ImageSource.gallery),
              onTakePhoto: () => _onPickMealImage(ImageSource.camera),
              onRemove: _onRemoveMealImage,
            ),
          )
        else
          Center(child: _buildRemoteMealImage()),
        const SizedBox(height: 24),
        // Simple / Advanced toggle (#232). The reporter wanted to log a
        // homemade meal as "name + per-serving macros" without the per-100g
        // scaffolding; the advanced view keeps the precise path for users
        // who care about base quantities and serving math.
        if (_mealEntity.source == MealSourceEntity.custom) ...[
          Text(
            S.of(context).customMealFormModeLabel,
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: 8),
          Semantics(
            identifier: 'edit-meal-mode-toggle',
            child: SegmentedButton<CustomMealFormMode>(
              segments: [
                ButtonSegment(
                  value: CustomMealFormMode.simple,
                  label: Text(S.of(context).customMealFormSimple),
                ),
                ButtonSegment(
                  value: CustomMealFormMode.advanced,
                  label: Text(S.of(context).customMealFormAdvanced),
                ),
              ],
              selected: {_formMode},
              onSelectionChanged: (Set<CustomMealFormMode> selection) {
                final newMode = selection.first;
                setState(() {
                  _formMode = newMode;
                });
                _editMealBloc.setFormMode(newMode);
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isSimple
                ? S.of(context).customMealFormSimpleHelp
                : S.of(context).customMealFormAdvancedHelp,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
        ],
        const SizedBox(height: 8),
        Semantics(
          identifier: 'edit-meal-drained-selector',
          child: DrainedBasisSelector(
            name: _mealEntity.name ?? '',
            pick:
                _drainedBasisPick ??
                (drainedBasisIsAssumed(_mealEntity.nutriments.extraNutrients100)
                    ? null
                    : drainedBasisPickFor(
                        _mealEntity.nutriments.extraNutrients100,
                        _mealEntity.name ?? '',
                      )),
            onChanged: _onDrainedPick,
            drainedRatio:
                _drainedRatio ??
                drainedRatioOf(_mealEntity.nutriments.extraNutrients100),
            onRatioChanged: _onDrainedRatio,
            drainedNetGrams:
                _drainedNetGrams ??
                _mealEntity.nutriments.extraNutrients100?['drainedNetGrams'],
            drainedGrams:
                _drainedGrams ??
                _mealEntity.nutriments.extraNutrients100?['drainedGrams'],
            onGramsChanged: (n, d) => setState(() {
              _drainedNetGrams = n;
              _drainedGrams = d;
            }),
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _nameTextController,
          decoration: InputDecoration(
            labelText: S.of(context).mealNameLabel,
            floatingLabelBehavior: FloatingLabelBehavior.always,
            contentPadding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
            border: const UnderlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: Dimens.borderRadiusM,
            ),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: Dimens.borderRadiusM,
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: Dimens.borderRadiusM,
            ),
          ),
          keyboardType: TextInputType.text,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _brandsTextController,
          decoration: InputDecoration(
            labelText: S.of(context).mealBrandsLabel,
            floatingLabelBehavior: FloatingLabelBehavior.always,
            contentPadding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
            border: const UnderlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: Dimens.borderRadiusM,
            ),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: Dimens.borderRadiusM,
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: Dimens.borderRadiusM,
            ),
          ),
          keyboardType: TextInputType.text,
        ),
        const SizedBox(height: 16),
        // Optional barcode (#167). Lets the user attach a code to a custom
        // meal so a future scan recalls the saved version directly without
        // round-tripping through Open Food Facts.
        Semantics(
          identifier: 'edit-meal-barcode-input',
          child: TextFormField(
            controller: _barcodeTextController,
            decoration: InputDecoration(
              labelText: S.of(context).customMealBarcodeLabel,
              hintText: S.of(context).customMealBarcodeHint,
              floatingLabelBehavior: FloatingLabelBehavior.always,
              contentPadding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
              border: const UnderlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: Dimens.borderRadiusM,
              ),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: Dimens.borderRadiusM,
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: Dimens.borderRadiusM,
              ),
              suffixIcon: Semantics(
                identifier: 'edit-meal-barcode-scan',
                child: IconButton(
                  tooltip: S.of(context).customMealBarcodeScanButton,
                  icon: const Icon(Icons.barcode_reader),
                  onPressed: _scanBarcodeIntoField,
                ),
              ),
            ),
            keyboardType: TextInputType.number,
          ),
        ),
        // Advanced mode: quantity, unit, base-qty, and per/total toggle.
        // Simple mode omits these — the user types totals for one serving
        // and the scaffolding is hidden to reduce cognitive load (#232).
        if (!isSimple) ...[
          const SizedBox(height: 32),
          // Unit first: every quantity and nutrition value below is entered
          // in this unit, so choosing it up front keeps the form consistent
          // and lets the labels and per-100 helper reflect it (#495).
          Semantics(
            identifier: 'edit-meal-unit-selector',
            child: SegmentedButton<String>(
              segments: _mealUnitButtonSegment,
              selected: {selectedUnit ?? _units[2]},
              onSelectionChanged: (Set<String> newSelection) {
                setState(() {
                  selectedUnit = newSelection.first;
                });
              },
            ),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _mealQuantityTextController,
            inputFormatters: CustomTextInputFormatter.doubleOnly(
              maxDecimals: 4,
            ),
            decoration: InputDecoration(
              labelText: '${S.of(context).mealSizeLabel} ($unitSuffix)',
              floatingLabelBehavior: FloatingLabelBehavior.always,
              contentPadding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
              border: const UnderlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: Dimens.borderRadiusM,
              ),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: Dimens.borderRadiusM,
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: Dimens.borderRadiusM,
              ),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _servingQuantityTextController,
            inputFormatters: CustomTextInputFormatter.doubleOnly(
              maxDecimals: 4,
            ),
            decoration: InputDecoration(
              labelText:
                  '${S.of(context).servingSizeLabelMetric} ($unitSuffix)',
              floatingLabelBehavior: FloatingLabelBehavior.always,
              contentPadding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
              border: const UnderlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: Dimens.borderRadiusM,
              ),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: Dimens.borderRadiusM,
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: Dimens.borderRadiusM,
              ),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _baseQuantityTextController,
            inputFormatters: CustomTextInputFormatter.doubleOnly(
              maxDecimals: 4,
            ),
            decoration: InputDecoration(
              labelText: '${S.of(context).baseQuantityLabel} ($unitSuffix)',
              floatingLabelBehavior: FloatingLabelBehavior.always,
              contentPadding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
              border: const UnderlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: Dimens.borderRadiusM,
              ),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: Dimens.borderRadiusM,
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: Dimens.borderRadiusM,
              ),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 48),
          Semantics(
            identifier: 'edit-meal-nutrients-mode',
            child: SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(
                    S
                        .of(context)
                        .mealNutrientsPerQtyLabel(
                          _getDisplayQuantity(),
                          unitSuffix,
                        ),
                  ),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(S.of(context).mealNutrientsTotalLabel),
                ),
              ],
              selected: {_isTotal},
              onSelectionChanged: (Set<bool> newSelection) {
                final toTotal = newSelection.first;
                if (toTotal == _isTotal) return;
                // fix18 C1: switching 每100/总量 must rescale the
                // typed values, or the same figure is re-read
                // against the other basis (B6 500mg per-100 read
                // as a 500mg total, saved x100). Refuse when the
                // portion/base needed for the factor is missing.
                final factor = basisRescaleFactor(
                  toTotal: toTotal,
                  mealQty: double.tryParse(
                    _mealQuantityTextController.text.trim().replaceAll(
                      ',',
                      '.',
                    ),
                  ),
                  baseQty: double.tryParse(
                    _baseQuantityTextController.text.trim().replaceAll(
                      ',',
                      '.',
                    ),
                  ),
                );
                if (factor == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        _t(
                          context,
                          zh: '先填份量与营养基准，才能切换每100/总量（数值会按比例换算）。',
                          hant: '先填份量與營養基準，才能切換每100/總量（數值會按比例換算）。',
                          es: 'Rellena primero la cantidad y la base nutricional para cambiar entre por 100 y total (los valores se reescalan).',
                          en: 'Fill in the quantity and nutrient basis first to switch between per-100 and total (values are rescaled).',
                        ),
                      ),
                    ),
                  );
                  return;
                }
                setState(() {
                  for (final c in _allNutrientControllers) {
                    final v = double.tryParse(
                      c.text.trim().replaceAll(',', '.'),
                    );
                    if (v == null) continue;
                    c.text = formatRescaledValue(v * factor);
                  }
                  _isTotal = toTotal;
                });
              },
            ),
          ),
        ],
        const SizedBox(height: 16),
        Semantics(
          identifier: 'edit-meal-paste-label',
          child: OutlinedButton.icon(
            onPressed: _openPasteLabel,
            icon: const Icon(Icons.content_paste_rounded),
            label: Text(
              _t(
                context,
                zh: '拍照粘贴营养标签解析（AI JSON / 估分量）',
                hant: '拍照貼上營養標籤解析（AI JSON / 估分量）',
                es: 'Etiqueta nutricional (foto/pegar, AI JSON / estimar porción)',
                en: 'Nutrition label (photo/paste, AI JSON / estimate portion)',
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (doseNouns != null) ...[
          Text(
            _t(
              context,
              zh: '每${doseNouns.$1}基准（补剂）：下方数值是每${doseNouns.$1}含量，数量 1 = 1${doseNouns.$1}，保存后详情默认 1${doseNouns.$1}，不按克计。',
              hant:
                  '每${doseNouns.$2}基準（補劑）：下方數值是每${doseNouns.$2}含量，數量 1 = 1${doseNouns.$2}，保存後詳情預設 1${doseNouns.$2}，不按克計。',
              es: 'Base por ${doseNouns.$3} (suplemento): los valores siguientes son por ${doseNouns.$3}; cantidad 1 = 1 ${doseNouns.$3}; al guardar, el detalle usa 1 ${doseNouns.$3} por defecto, no gramos.',
              en: 'Per-${doseNouns.$4} basis (supplement): the values below are per ${doseNouns.$4}; quantity 1 = 1 ${doseNouns.$4}; after saving the detail defaults to 1 ${doseNouns.$4}, not grams.',
            ),
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
        ],
        Text(
          _t(
            context,
            zh: '能量、碳水、脂肪、蛋白质留空=未知（不按 0 保存），确为 0 请填 0；未知也可添加。',
            hant: '能量、碳水、脂肪、蛋白質留空=未知（不按 0 保存），確為 0 請填 0；未知也可添加。',
            es: 'Energía, carbohidratos, grasa y proteína vacíos = desconocido (no se guarda como 0); escribe 0 si es cero. Lo desconocido también se puede añadir.',
            en: 'Blank energy/carbs/fat/protein = unknown (not saved as 0); type 0 if truly zero. Unknown values can still be added.',
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _kcalTextController,
          inputFormatters: CustomTextInputFormatter.doubleOnly(maxDecimals: 4),
          decoration: InputDecoration(
            labelText: '${S.of(context).mealEnergyLabel} ($energyUnitSuffix)',
            helperText: energyHelper,
            floatingLabelBehavior: FloatingLabelBehavior.always,
            contentPadding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
            // Filled style keeps the floated label inside the box
            // (outline border straddles/cuts it, GY 2026-12-22).
            border: const UnderlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: Dimens.borderRadiusM,
            ),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: Dimens.borderRadiusM,
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: Dimens.borderRadiusM,
            ),
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _carbsTextController,
          inputFormatters: CustomTextInputFormatter.doubleOnly(maxDecimals: 4),
          decoration: InputDecoration(
            labelText: S.of(context).mealCarbsLabel,
            helperText: macroHelper,
            floatingLabelBehavior: FloatingLabelBehavior.always,
            contentPadding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
            // Filled style keeps the floated label inside the box
            // (outline border straddles/cuts it, GY 2026-12-22).
            border: const UnderlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: Dimens.borderRadiusM,
            ),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: Dimens.borderRadiusM,
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: Dimens.borderRadiusM,
            ),
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _fatTextController,
          inputFormatters: CustomTextInputFormatter.doubleOnly(maxDecimals: 4),
          decoration: InputDecoration(
            labelText: S.of(context).mealFatLabel,
            helperText: macroHelper,
            floatingLabelBehavior: FloatingLabelBehavior.always,
            contentPadding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
            // Filled style keeps the floated label inside the box
            // (outline border straddles/cuts it, GY 2026-12-22).
            border: const UnderlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: Dimens.borderRadiusM,
            ),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: Dimens.borderRadiusM,
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: Dimens.borderRadiusM,
            ),
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _proteinTextController,
          inputFormatters: CustomTextInputFormatter.doubleOnly(maxDecimals: 4),
          decoration: InputDecoration(
            labelText: S.of(context).mealProteinLabel,
            helperText: macroHelper,
            floatingLabelBehavior: FloatingLabelBehavior.always,
            contentPadding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
            // Filled style keeps the floated label inside the box
            // (outline border straddles/cuts it, GY 2026-12-22).
            border: const UnderlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: Dimens.borderRadiusM,
            ),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: Dimens.borderRadiusM,
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: Dimens.borderRadiusM,
            ),
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        if (!isSimple) ...[
          const SizedBox(height: 32),
          Text(
            _t(
              context,
              zh: '全部营养素（分组）',
              hant: '全部營養素（分組）',
              es: 'Todos los nutrientes (por grupos)',
              en: 'All nutrients (grouped)',
            ),
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            _t(
              context,
              zh: '与1–7级守线定义对齐（64项）：宏量/矿物质/维生素/其他分组折叠，K1与K2、D2与D3分开填；留空=未知，不会按0算。盐/钠按标签原值填，只算一次；两值不一致会提示核对选用。',
              hant:
                  '與1–7級守線定義對齊（64項）：宏量/礦物質/維生素/其他分組摺疊，K1與K2、D2與D3分開填；留空=未知，不會按0算。鹽/鈉按標籤原值填，只算一次；兩值不一致會提示核對選用。',
              es: 'Alineado con los niveles 1–7 (64 campos): macros/minerales/vitaminas/otros en grupos plegables; K1 y K2, D2 y D3 por separado; vacío = desconocido, nunca 0. Sal/sodio según la etiqueta, cuentan una vez; si no coinciden se pedirá elegir.',
              en: 'Aligned with the level 1–7 definitions (64 fields): macros/minerals/vitamins/other in folded groups; K1 vs K2 and D2 vs D3 separate; blank = unknown, never counted as 0. Salt/sodium as printed, counted once; a mismatch prompts a choice.',
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _importNutrientsFromExisting,
            icon: const Icon(Icons.library_books_outlined),
            label: Text(
              _t(
                context,
                zh: '从已有食物/食物库导入全部营养素',
                hant: '從已有食物/食物庫匯入全部營養素',
                es: 'Importar todos los nutrientes de un alimento existente',
                en: 'Import all nutrients from an existing food',
              ),
            ),
          ),
          const SizedBox(height: 8),
          NutrientGroupsForm(
            controllers: _nutrientControllers,
            excludeIds: const {'energy', 'carbohydrates', 'fat', 'protein'},
            helperText: perQtyHelper,
            estimatedIds: _estimatedIds,
            onEstimatedChanged: (ids) => _estimatedIds = ids,
            saltSodiumBasis: _saltSodiumBasis,
            onSaltSodiumBasisChanged: (basis) =>
                setState(() => _saltSodiumBasis = basis),
            supplementEntry: _intakeTypeEntity == IntakeTypeEntity.supplement,
          ),
        ],
        if (!_editOnly) ...[
          const SizedBox(height: 24),
          _SaveForLaterField(
            value: _saveForLater,
            onChanged: (newValue) {
              setState(() {
                _saveForLater = newValue;
              });
            },
          ),
        ],
      ],
    );
  }

  String _getDisplayQuantity() {
    final text = _baseQuantityTextController.text;
    return text.isEmpty ? baseQuantity : text;
  }

  /// The unit shown in the Advanced-mode field labels and the per-100
  /// helper. It follows the unit selector (the first Advanced field) and the
  /// user's metric/imperial setting, built from the existing localized unit
  /// tokens so locales like uk/zh keep their own notation (#495).
  String _massUnitSuffix(BuildContext context) {
    final s = S.of(context);
    final unit = selectedUnit ?? _units[2];
    if (_usesImperialUnits) {
      switch (unit) {
        case 'g':
          return s.ozUnit;
        case 'ml':
          return s.flOzUnit;
        case 'g/ml':
          // fix26.9: g/ml values stay metric; label must not claim oz.
          return s.gramMilliliterUnit;
        default:
          return '${s.ozUnit}/${s.flOzUnit}';
      }
    }
    switch (unit) {
      case 'g':
        return s.gramUnit;
      case 'ml':
        return s.milliliterUnit;
      case 'l':
        return s.literUnit;
      default:
        return s.gramMilliliterUnit;
    }
  }

  /// Set while a save runs, so a second tap on Save before the first one has
  /// navigated away does nothing. A second run would build the meal again
  /// from the same pre-edit [_mealEntity]: after a barcode clear that is a
  /// fresh internal id matching no entry, and the library got a copy.
  bool _saving = false;

  Future<void> _onSavePressed(bool usesImperialUnits) async {
    if (_saving) return;
    _saving = true;
    try {
      await _save(usesImperialUnits);
    } finally {
      _saving = false;
    }
  }

  Future<void> _save(bool usesImperialUnits) async {
    try {
      // Validate meal name: non-empty and contains at least one letter (#211, #214)
      if (!FoodNameValidator.isValid(_nameTextController.text)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.of(context).mealNameValidationError)),
        );
        return;
      }

      // fix18 C4: non-numeric nutrient input ("<1" detection
      // limit spellings etc.) blocks saving explicitly instead
      // of silently dropping to unknown. Blank stays unknown,
      // explicit 0 stays 0.
      final invalidField = firstInvalidNumericField({
        _t(context, zh: '能量', hant: '能量', es: 'Energía', en: 'Energy'):
            _kcalTextController.text,
        _t(context, zh: '碳水', hant: '碳水', es: 'Carbohidratos', en: 'Carbs'):
            _carbsTextController.text,
        _t(context, zh: '脂肪', hant: '脂肪', es: 'Grasa', en: 'Fat'):
            _fatTextController.text,
        _t(context, zh: '蛋白质', hant: '蛋白質', es: 'Proteína', en: 'Protein'):
            _proteinTextController.text,
        _t(context, zh: '份量', hant: '份量', es: 'Cantidad', en: 'Quantity'):
            _mealQuantityTextController.text,
        _t(
          context,
          zh: '每份量',
          hant: '每份量',
          es: 'Cantidad por ración',
          en: 'Serving quantity',
        ): _servingQuantityTextController.text,
        _t(
          context,
          zh: '营养基准',
          hant: '營養基準',
          es: 'Base nutricional',
          en: 'Nutrient basis',
        ): _baseQuantityTextController.text,
        for (final e in _nutrientControllers.entries)
          _nutrientFieldLabel(context, e.key): e.value.text,
      });
      if (invalidField != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _t(
                context,
                zh: '「$invalidField」不是数值：低于检出限写法（如 <1）暂不支持，请填确切数值、明确的0，或留空表示未知。未保存。',
                hant:
                    '「$invalidField」不是數值：低於檢出限寫法（如 <1）暫不支援，請填確切數值、明確的0，或留空表示未知。未保存。',
                es: '«$invalidField» no es un número: la notación bajo límite de detección (p. ej. <1) aún no se admite; escribe un valor exacto, un 0 explícito o déjalo vacío (desconocido). No guardado.',
                en: '"$invalidField" is not a number: below-detection-limit notation (e.g. <1) is not supported yet; enter an exact value, an explicit 0, or leave blank for unknown. Not saved.',
              ),
            ),
          ),
        );
        return;
      }

      // Validate barcode shape if the user typed or scanned one (#167).
      // Empty is fine — the field is optional. 8-14 digits required;
      // EAN-13 check digit must verify for codes of that exact length.
      final rawBarcode = _barcodeTextController.text.trim();
      if (rawBarcode.isNotEmpty) {
        if (!isBarcodeFormatValid(rawBarcode)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(S.of(context).customMealBarcodeInvalid)),
          );
          return;
        }
        if (!isEan13CheckDigitValid(rawBarcode)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(S.of(context).barcodeInvalidEan13CheckDigit),
            ),
          );
          return;
        }
      }

      MealEntity newMealEntity;
      if (_formMode == CustomMealFormMode.simple) {
        // Simple mode (#232): the user typed totals for one serving. Convert
        // kJ → kcal if needed, then store using baseQuantity="100" so the
        // entered values land in the per-100g fields without scaling.
        // The earlier "1" here meant factorTo100g resolved to 100, which
        // silently multiplied every typed value by 100 on save — 100 kcal
        // round-tripped to 10000 kcal once the meal was reloaded.
        final usesKjOnSave = Provider.of<EnergyUnitProvider>(
          context,
          listen: false,
        ).usesKilojoules;
        final enteredEnergyRaw = parseLenientDouble(_kcalTextController.text);
        final kcalTextForSimple = (enteredEnergyRaw != null && usesKjOnSave)
            ? UnitCalc.kjToKcal(enteredEnergyRaw).toStringAsFixed(1)
            : _kcalTextController.text;
        // P0-05: blank macro fields stay unknown (null), never an
        // explicit 0 — oil/meat/egg-white users who mean zero type
        // 0, and that explicit 0 is kept. Unknown macros no longer
        // lock logging in meal detail, so blank is safe to save.
        newMealEntity = _editMealBloc.createNewMealEntity(
          _perDoseMeal ?? _mealEntity,
          _nameTextController.text,
          _brandsTextController.text,
          _perDoseUnit != null ? "1" : "100",
          _perDoseUnit != null ? "1" : "100",
          _perDoseUnit != null ? "1" : "100",
          _perDoseUnit ?? _units[2], // g/ml
          kcalTextForSimple,
          _carbsTextController.text,
          _fatTextController.text,
          _proteinTextController.text,
          barcodeOverride: rawBarcode,
          localImagePathOverride: _localImagePath,
          clearLocalImagePath: _localImageCleared && _localImagePath == null,
        );
      } else {
        // Advanced mode: validate nutritional consistency (#213).
        final baseQty =
            parseLenientDouble(_baseQuantityTextController.text) ?? 100.0;
        // A litre base is 1000 ml for plausibility checks: values
        // typed per litre (640 kcal/L milk) must not be judged
        // against a base of 1.
        final effectiveBaseQty = selectedUnit == 'l' ? baseQty * 1000 : baseQty;
        // The energy field is rendered in the user's active unit (#177
        // follow-up). Parse it as that unit and immediately fold it back
        // to kcal — every downstream check, every persisted value, and
        // every comparison expects kcal.
        final usesKjOnSave = Provider.of<EnergyUnitProvider>(
          context,
          listen: false,
        ).usesKilojoules;
        final enteredEnergyRaw = parseLenientDouble(_kcalTextController.text);
        final enteredKcal = enteredEnergyRaw == null
            ? null
            : (usesKjOnSave
                  ? double.parse(
                      UnitCalc.kjToKcal(enteredEnergyRaw).toStringAsFixed(1),
                    )
                  : enteredEnergyRaw);
        final enteredCarbs = parseLenientDouble(_carbsTextController.text);
        final enteredFat = parseLenientDouble(_fatTextController.text);
        final enteredProtein = parseLenientDouble(_proteinTextController.text);

        for (final entry in {
          _t(context, zh: '碳水', hant: '碳水', es: 'Carbohidratos', en: 'Carbs'):
              enteredCarbs,
          _t(context, zh: '脂肪', hant: '脂肪', es: 'Grasa', en: 'Fat'): enteredFat,
          _t(context, zh: '蛋白质', hant: '蛋白質', es: 'Proteína', en: 'Protein'):
              enteredProtein,
        }.entries) {
          if (_perDoseUnit == null &&
              entry.value != null &&
              entry.value! > effectiveBaseQty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  _t(
                    context,
                    zh: '${entry.key}不能超过营养基准（${baseQty}g/ml）',
                    hant: '${entry.key}不能超過營養基準（${baseQty}g/ml）',
                    es: '${entry.key} no puede superar la base ($baseQty g/ml)',
                    en: '${entry.key} cannot exceed base quantity (${baseQty}g/ml)',
                  ),
                ),
              ),
            );
            return;
          }
        }

        if (_perDoseUnit == null &&
            enteredCarbs != null &&
            enteredFat != null &&
            enteredProtein != null) {
          final totalMacros = enteredCarbs + enteredFat + enteredProtein;
          if (totalMacros > effectiveBaseQty * 1.05) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  _t(
                    context,
                    zh: '宏量总和（${totalMacros.toStringAsFixed(1)}g）超过营养基准（${baseQty.toStringAsFixed(0)}g）',
                    hant:
                        '宏量總和（${totalMacros.toStringAsFixed(1)}g）超過營養基準（${baseQty.toStringAsFixed(0)}g）',
                    es: 'Los macros totales (${totalMacros.toStringAsFixed(1)} g) superan la base (${baseQty.toStringAsFixed(0)} g)',
                    en: 'Total macros (${totalMacros.toStringAsFixed(1)}g) exceed base quantity (${baseQty.toStringAsFixed(0)}g)',
                  ),
                ),
              ),
            );
            return;
          }
        }

        if (_perDoseUnit == null &&
            enteredKcal != null &&
            enteredKcal > effectiveBaseQty * 9) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _t(
                  context,
                  zh: '能量值对${baseQty.toStringAsFixed(0)}g/ml来说似乎过高',
                  hant: '能量值對${baseQty.toStringAsFixed(0)}g/ml來說似乎過高',
                  es: 'La energía parece demasiado alta para ${baseQty.toStringAsFixed(0)} g/ml',
                  en: 'Kcal value seems too high for ${baseQty.toStringAsFixed(0)}g/ml',
                ),
              ),
            ),
          );
          return;
        }

        // Atwater consistency check (#213): warn if entered kcal
        // disagrees with the macro-implied energy by more than 5%.
        // Non-blocking. BUILD-13: alcohol (7 kcal/g) and fibre
        // (2 kcal/g, netted out of carbs) count — wine and
        // high-fibre foods used to false-alarm on every save.
        if (enteredKcal != null &&
            enteredCarbs != null &&
            enteredFat != null &&
            enteredProtein != null) {
          final enteredFibre =
              parseLenientDouble(_nutrientControllers['fibre']?.text) ?? 0;
          final enteredAlcohol =
              parseLenientDouble(_nutrientControllers['alcohol']?.text) ?? 0;
          final netCarbs = enteredCarbs - enteredFibre;
          final expectedKcal =
              4 * (netCarbs > 0 ? netCarbs : 0) +
              2 * enteredFibre +
              4 * enteredProtein +
              9 * enteredFat +
              7 * enteredAlcohol;
          final delta = (enteredKcal - expectedKcal).abs();
          final ceiling = math.max(enteredKcal.abs(), expectedKcal.abs());
          if (ceiling > 0 && delta > 0.05 * ceiling) {
            final shouldSaveAnyway = await _showAtwaterWarningDialog();
            if (!mounted) return;
            if (shouldSaveAnyway != true) {
              return;
            }
          }
        }

        // Convert meal size back to metric units if necessary
        final mealUnitForConversion =
            selectedUnit ?? _mealEntity.mealUnit ?? '0';
        final mealQuantity = usesImperialUnits
            ? (_mealQuantityTextController.text == _dispMealQtyImperial &&
                      _origMealQtyMetric != null
                  ? _origMealQtyMetric!
                  : _convertToMetric(
                      _mealQuantityTextController.text,
                      mealUnitForConversion,
                    ))
            : _mealQuantityTextController.text;
        // The serving quantity is loaded and edited in imperial too (see the
        // initial _convertToImperial above), so it has to fold back to metric
        // on save the same way the meal size does — otherwise an imperial
        // serving value is stored raw into a metric field and drifts further
        // on every reopen (#495).
        final servingQuantity = usesImperialUnits
            ? (_servingQuantityTextController.text == _dispServingQtyImperial &&
                      _origServingQtyMetric != null
                  ? _origServingQtyMetric!
                  : _convertToMetric(
                      _servingQuantityTextController.text,
                      mealUnitForConversion,
                    ))
            : _servingQuantityTextController.text;

        // Convert total → per-base-qty if in total input mode. kcalText
        // uses the already-kcal-folded value so kJ entries are persisted
        // in kcal regardless of the display unit.
        String kcalText = enteredKcal == null
            ? _kcalTextController.text
            : enteredKcal.toStringOrEmpty();
        String carbsText = _carbsTextController.text;
        String fatText = _fatTextController.text;
        String proteinText = _proteinTextController.text;
        // Legacy fields mirror the grouped catalog form.
        // fix19: convert the entered text from the field's selected
        // entry unit to canonical before saving — raw text stored
        // 10000 IU vitamin D3 as 10000 µg (parent 250 + D3 10000 =
        // 10250 on reopen). Same conversion readNutrientControllers
        // applies on the quick-add/paste paths.
        String catalogText(String id) {
          final text = _nutrientControllers[id]!.text;
          final v = double.tryParse(text.trim().replaceAll(',', '.'));
          if (v == null) return text;
          final def = nutrientFieldCatalog.firstWhere((d) => d.id == id);
          final entry = nutrientEntryUnits[id] ?? def.unit;
          if (entry == def.unit) return text;
          return nutrientEntryToCanonical(id, v, entry, def.unit).toString();
        }

        String fiberText = catalogText('fibre');
        String saturatedFatText = catalogText('saturatedFat');
        String sugarsText = catalogText('sugars');
        String sodiumText = catalogText('sodium');
        String calciumText = catalogText('calcium');
        String ironText = catalogText('iron');
        String potassiumText = catalogText('potassium');
        String magnesiumText = catalogText('magnesium');
        String vitaminDText = catalogText('vitaminD');
        String vitaminB12Text = catalogText('vitaminB12');
        String dryResidueText = catalogText('dryResidue');
        String bicarbonateText = catalogText('bicarbonate');
        String chlorideText = catalogText('chloride');
        final nutrientTexts = <String, String>{
          for (final def in nutrientFieldCatalog)
            if (!const {
              'energy',
              'carbohydrates',
              'fat',
              'protein',
            }.contains(def.id))
              def.id: catalogText(def.id),
          // fix26.25 (row11): fortified-part fields ride the
          // same texts map under their storage key.
          for (final id in fortifiedAmountNutrientIds)
            'fortifiedAmount:$id':
                _nutrientControllers['fortifiedAmount:$id']?.text ?? '',
        };
        if (_isTotal) {
          final mealQty = double.tryParse(mealQuantity) ?? 0.0;
          final baseQtyForConversion =
              parseLenientDouble(_baseQuantityTextController.text) ?? 100.0;
          if (mealQty > 0) {
            String convertTotal(String text) {
              final v = double.tryParse(text);
              if (v == null) return text;
              return ((v / mealQty) * baseQtyForConversion).toString();
            }

            kcalText = convertTotal(kcalText);
            carbsText = convertTotal(carbsText);
            fatText = convertTotal(fatText);
            proteinText = convertTotal(proteinText);
            fiberText = convertTotal(fiberText);
            saturatedFatText = convertTotal(saturatedFatText);
            sugarsText = convertTotal(sugarsText);
            sodiumText = convertTotal(sodiumText);
            calciumText = convertTotal(calciumText);
            ironText = convertTotal(ironText);
            potassiumText = convertTotal(potassiumText);
            magnesiumText = convertTotal(magnesiumText);
            vitaminDText = convertTotal(vitaminDText);
            vitaminB12Text = convertTotal(vitaminB12Text);
            dryResidueText = convertTotal(dryResidueText);
            bicarbonateText = convertTotal(bicarbonateText);
            chlorideText = convertTotal(chlorideText);
            nutrientTexts.updateAll((_, text) => convertTotal(text));
          }
        }

        // Store litres as millilitres (1 L = 1000 ml): quantities
        // and base quantity scale by 1000, nutriment values stay as
        // typed per base quantity, so per-100ml math is unchanged.
        String scaleLitres(String text) {
          if (selectedUnit != 'l') return text;
          final v = double.tryParse(text.replaceAll(',', '.'));
          return v == null ? text : (v * 1000).toString();
        }

        newMealEntity = _editMealBloc.createNewMealEntity(
          _perDoseMeal ?? _mealEntity,
          _nameTextController.text,
          _brandsTextController.text,
          _perDoseUnit != null ? '1' : scaleLitres(mealQuantity),
          _perDoseUnit != null ? '1' : scaleLitres(servingQuantity),
          _perDoseUnit != null
              ? '1'
              : scaleLitres(
                  _baseQuantityTextController.text.isEmpty
                      ? '100'
                      : _baseQuantityTextController.text,
                ),
          _perDoseUnit ?? (selectedUnit == 'l' ? 'ml' : selectedUnit),
          kcalText,
          carbsText,
          fatText,
          proteinText,
          fiberText: fiberText,
          saturatedFatText: saturatedFatText,
          sugarsText: sugarsText,
          sodiumText: sodiumText,
          calciumText: calciumText,
          ironText: ironText,
          potassiumText: potassiumText,
          magnesiumText: magnesiumText,
          vitaminDText: vitaminDText,
          vitaminB12Text: vitaminB12Text,
          dryResidueText: dryResidueText,
          bicarbonateText: bicarbonateText,
          chlorideText: chlorideText,
          nutrientTexts: nutrientTexts,
          estimatedIds: _estimatedIds,
          saltSodiumBasis: _saltSodiumBasis,
          barcodeOverride: rawBarcode,
          localImagePathOverride: _localImagePath,
          clearLocalImagePath: _localImageCleared && _localImagePath == null,
        );
      }

      // P1-01: a conflicting printed salt/sodium pair with no
      // choice yet prompts here (simple mode never shows the
      // pair; advanced users may have skipped the form notice).
      // Both originals stay stored; only the chosen one counts.
      if (_drainedBasisPick != null || _drainedRatio != null) {
        // fix26.2: same applyDrainedBasis as detail — basis switch
        // with a known ratio rescales per-100 numerics by factor.
        // Preserve the original stored basis first so the switch
        // is measured from it, not the name default.
        final origBasis =
            _drainedFieldsBasis != null &&
                _drainedFieldsBasis == _drainedBasisPick
            ? (_drainedBasisPick == 'drained' ? 1.0 : 0.0)
            : _mealEntity.nutriments.extraNutrients100?['drainedBasis'];
        if (origBasis != null &&
            newMealEntity.nutriments.extraNutrients100?['drainedBasis'] ==
                null) {
          newMealEntity = mealWithNutriments(
            newMealEntity,
            newMealEntity.nutriments.copyWith(
              extraNutrients100: {
                ...?newMealEntity.nutriments.extraNutrients100,
                'drainedBasis': origBasis,
              },
            ),
          );
        }
        newMealEntity = applyDrainedBasis(
          newMealEntity,
          _drainedBasisPick ??
              drainedBasisPickFor(
                newMealEntity.nutriments.extraNutrients100,
                newMealEntity.name ?? '',
              ),
          drainedRatio: _drainedRatio,
          drainedNetGrams: _drainedNetGrams,
          drainedGrams: _drainedGrams,
        );
      }
      final builtNutriments = newMealEntity.nutriments;
      if (SaltSodium.normalizeBasis(_saltSodiumBasis) == null &&
          SaltSodium.hasConflict(
            sodiumMg: builtNutriments.sodium100,
            saltG: builtNutriments.salt100,
          )) {
        final chosen = await showSaltSodiumConflictDialog(
          context,
          saltG: builtNutriments.salt100!,
          sodiumMg: builtNutriments.sodium100!,
        );
        if (!mounted) return;
        if (chosen == null) return; // back to verify/correct
        _saltSodiumBasis = chosen;
        newMealEntity = mealWithNutriments(
          newMealEntity,
          builtNutriments.copyWith(saltSodiumBasis: chosen),
        );
      }

      // Persist custom meal template (#267). Skipped for one-off entries
      // (#249) when the user has turned off "Save for next time" — the
      // intake itself is still logged below, but no template is kept.
      // A barcode product (or any edited database product) always
      // persists as the custom version, so the next scan of that
      // barcode uses the supplemented values.
      final shouldPersistTemplate =
          _editOnly ||
          _saveForLater ||
          isBarcodeFormatValid(rawBarcode) ||
          _mealEntity.source != MealSourceEntity.custom;
      var savedMealEntity = newMealEntity;
      if (newMealEntity.source == MealSourceEntity.custom &&
          shouldPersistTemplate) {
        // Editing an existing food (any entry path) saves a new own
        // entry beside the original (GY 2026-12-22 23:21); a brand-new
        // custom food (placeholder with no name) saves as itself.
        savedMealEntity = await _editMealBloc.saveCustomMeal(
          newMealEntity,
          previous: _mealEntity,
          asNewEntry: (_mealEntity.name ?? '').isNotEmpty,
        );
      }

      // Editing from a diary entry syncs that one entry: its snapshot
      // becomes the edited food and the day totals follow (GY
      // 2026-12-22). History with the same name is not rewritten.
      if (_editOnly && _intakeId != null) {
        await _editMealBloc.syncEditedMealToIntake(
          intakeId: _intakeId!,
          meal: savedMealEntity,
        );
      }

      if (!mounted) return;
      if (_editOnly) {
        Navigator.of(context).pop();
      } else {
        Navigator.of(context).pushNamedAndRemoveUntil(
          NavigationOptions.mealDetailRoute,
          namedRouteOrFirst(NavigationOptions.addMealRoute),
          arguments: MealDetailScreenArguments(
            savedMealEntity,
            _intakeTypeEntity,
            _day,
            usesImperialUnits,
            logTray: _logTray,
          ),
        );
      }
    } catch (exception, stacktrace) {
      log.warning("Error while creating new meal entity");
      Sentry.captureException(exception, stackTrace: stacktrace);

      if (!mounted) return;
      // fix26.26: the original error stays visible (Pages sample
      // was undiagnosable behind the generic toast) and the form
      // is retained, so retry re-runs the same save.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${S.of(context).errorMealSave} ($exception)'),
          duration: const Duration(seconds: 10),
          action: SnackBarAction(
            label: S.of(context).retryLabel,
            onPressed: () => _onSavePressed(usesImperialUnits),
          ),
        ),
      );
    }
  }

  /// Paste a nutrition label (AI JSON from a label photo), parse it,
  /// and fill this form from the confirmed values.
  Future<void> _openPasteLabel() async {
    final filled = await Navigator.of(context).push<MealEntity>(
      MaterialPageRoute(
        builder: (_) =>
            PasteNutritionLabelScreen(initialMeal: _mealEntity, fillOnly: true),
      ),
    );
    if (filled == null || !mounted) return;
    final usesKj = Provider.of<EnergyUnitProvider>(
      context,
      listen: false,
    ).usesKilojoules;
    setState(() {
      if (filled.name != null && filled.name!.isNotEmpty) {
        _nameTextController.text = filled.name!;
      }
      if (filled.brands != null) _brandsTextController.text = filled.brands!;
      if (filled.code != null && isBarcodeFormatValid(filled.code!)) {
        _barcodeTextController.text = filled.code!;
      }
      selectedUnit = _switchButtonUnit(filled.mealUnit);
      // P0-01 (fix14): 填入表单 must carry the dose basis and the
      // 1-dose quantities, not just nutrient values — dropping them
      // left a blank serving that defaulted to 100 g in detail.
      _perDoseUnit = perDoseUnitOf(filled);
      _perDoseMeal = _perDoseUnit == null ? null : normalizePerDoseMeal(filled);
      if (_perDoseUnit != null) {
        _mealQuantityTextController.text = '1';
        _servingQuantityTextController.text = '1';
        _baseQuantityTextController.text = '1';
        baseQuantity = '1';
      } else {
        // fix18 C1: filled values are per-100; a leftover 总量
        // mode or typed base would rescale them on save.
        _isTotal = false;
        _baseQuantityTextController.text = '100';
        baseQuantity = '100';
        if (filled.mealQuantity != null) {
          _mealQuantityTextController.text = filled.mealQuantity!;
        }
        if (filled.servingQuantity != null) {
          _servingQuantityTextController.text = filled.servingQuantity
              .toStringOrEmpty();
        }
      }
      _kcalTextController.text = _formatStoredKcalForDisplay(
        filled.nutriments.energyKcal100,
        usesKj,
      );
      _lastRenderedUsesKj = usesKj;
      _carbsTextController.text = filled.nutriments.carbohydrates100
          .toStringOrEmpty();
      _fatTextController.text = filled.nutriments.fat100.toStringOrEmpty();
      _proteinTextController.text = filled.nutriments.proteins100
          .toStringOrEmpty();
      _fiberTextController.text = filled.nutriments.fiber100.toStringOrEmpty();
      _saturatedFatTextController.text = filled.nutriments.saturatedFat100
          .toStringOrEmpty();
      _sugarsTextController.text = filled.nutriments.sugars100
          .toStringOrEmpty();
      _sodiumTextController.text = filled.nutriments.sodium100
          .toStringOrEmpty();
      _calciumTextController.text = filled.nutriments.calcium100
          .toStringOrEmpty();
      _ironTextController.text = filled.nutriments.iron100.toStringOrEmpty();
      _potassiumTextController.text = filled.nutriments.potassium100
          .toStringOrEmpty();
      _magnesiumTextController.text = filled.nutriments.magnesium100
          .toStringOrEmpty();
      _vitaminDTextController.text = filled.nutriments.vitaminD100
          .toStringOrEmpty();
      _vitaminB12TextController.text = filled.nutriments.vitaminB12100
          .toStringOrEmpty();
      _dryResidueTextController.text = filled.nutriments.dryResidue100
          .toStringOrEmpty();
      _bicarbonateTextController.text = filled.nutriments.bicarbonate100
          .toStringOrEmpty();
      _chlorideTextController.text = filled.nutriments.chloride100
          .toStringOrEmpty();
      fillNutrientControllers(_nutrientControllers, filled.nutriments);
      if (_perDoseUnit != null) _divideNutrientControllersBy100();
      _estimatedIds = {...?filled.nutriments.estimatedNutrientIds};
      _saltSodiumBasis = filled.nutriments.saltSodiumBasis;
    });
  }

  /// Push a lightweight `MobileScanner` page that returns the first product
  /// barcode it sees, then drop the value into the barcode TextField. The
  /// scan-time validator on the field handles bad codes (8–14 digits,
  /// EAN-13 check digit) — we don't double-validate here so the user can
  /// see and edit the raw scanned value before saving.

  /// Import all nutrients from an existing custom food or the local
  /// food library, overwriting this form's nutrient values only
  /// (name/brands/barcode untouched, nothing written back to any
  /// external library). Confirm before overwriting (GY 2026-12-22).
  Future<void> _importNutrientsFromExisting() async {
    final queryController = TextEditingController(
      text: _nameTextController.text,
    );
    List<MealEntity> resultsFor(String q) {
      final library = searchLocalFoodLibrary(
        q,
        limit: 20,
        locale: Localizations.localeOf(context),
      );
      var custom = <MealEntity>[];
      try {
        custom = locator<CustomMealDataSource>()
            .getAllCustomMeals()
            .map(MealEntity.fromMealDBO)
            .where(
              (m) =>
                  q.trim().isEmpty ||
                  (m.name ?? '').toLowerCase().contains(
                    q.trim().toLowerCase(),
                  ) ||
                  (m.brands ?? '').toLowerCase().contains(
                    q.trim().toLowerCase(),
                  ),
            )
            .toList();
      } catch (_) {}
      return rankCompleteMealsFirst([...custom, ...library]);
    }

    final picked = await showDialog<MealEntity>(
      context: context,
      builder: (dialogContext) {
        var results = resultsFor(queryController.text);
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(
              _t(
                context,
                zh: '导入营养素（数据最全在前）',
                hant: '匯入營養素（資料最全在前）',
                es: 'Importar nutrientes (más completos primero)',
                en: 'Import nutrients (most complete first)',
              ),
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: queryController,
                    decoration: InputDecoration(
                      hintText: _t(
                        context,
                        zh: '搜索已有食物/食物库，如 鸡蛋 / huevo',
                        hant: '搜尋已有食物/食物庫，如 雞蛋 / huevo',
                        es: 'Buscar alimento existente, p. ej. huevo / 鸡蛋',
                        en: 'Search existing foods, e.g. egg / huevo / 鸡蛋',
                      ),
                    ),
                    onChanged: (q) =>
                        setDialogState(() => results = resultsFor(q)),
                  ),
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: results.length,
                      itemBuilder: (context, i) {
                        final m = results[i];
                        return ListTile(
                          title: Text(
                            m.name ??
                                _t(
                                  context,
                                  zh: '未命名',
                                  hant: '未命名',
                                  es: 'Sin nombre',
                                  en: 'Unnamed',
                                ),
                          ),
                          subtitle: Text(
                            '${m.brands ?? ''} · ${_t(context, zh: '已填${mealNutrientCompleteness(m)}项营养素', hant: '已填${mealNutrientCompleteness(m)}項營養素', es: '${mealNutrientCompleteness(m)} nutrientes rellenados', en: '${mealNutrientCompleteness(m)} nutrients filled')}',
                          ),
                          onTap: () => Navigator.of(dialogContext).pop(m),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(
                  _t(
                    context,
                    zh: '取消',
                    hant: '取消',
                    es: 'Cancelar',
                    en: 'Cancel',
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (picked == null || !mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          _t(
            dialogContext,
            zh: '覆盖当前营养素？',
            hant: '覆蓋目前營養素？',
            es: '¿Sobrescribir los nutrientes actuales?',
            en: 'Overwrite current nutrients?',
          ),
        ),
        content: Text(
          _t(
            dialogContext,
            zh: '用「${picked.name ?? '未命名'}」的全部营养素覆盖本页数值（名称/品牌/条码不变，只改本地记录）。',
            hant: '用「${picked.name ?? '未命名'}」的全部營養素覆蓋本頁數值（名稱/品牌/條碼不變，只改本地記錄）。',
            es: 'Sobrescribir los valores de esta página con todos los nutrientes de «${picked.name ?? 'Sin nombre'}» (nombre/marca/código sin cambios; solo el registro local).',
            en: "Overwrite this page's values with all nutrients from \"${picked.name ?? 'Unnamed'}\" (name/brand/barcode unchanged; local record only).",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              _t(context, zh: '取消', hant: '取消', es: 'Cancelar', en: 'Cancel'),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              _t(
                dialogContext,
                zh: '覆盖导入',
                hant: '覆蓋匯入',
                es: 'Sobrescribir e importar',
                en: 'Overwrite and import',
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    // fix14: never pour per-100g food values into a per-dose form
    // (they would be saved x100 as per-capsule amounts).
    if (_perDoseUnit != null && !isPerDoseMeal(picked)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              context,
              zh: '每粒基准下只能导入补剂（每粒）记录，普通食物的每100g数值不能直接套用。',
              hant: '每粒基準下只能匯入補劑（每粒）記錄，普通食物的每100g數值不能直接套用。',
              es: 'Con base por unidad solo se pueden importar suplementos (por unidad); los valores por 100 g de alimentos normales no se pueden aplicar directamente.',
              en: 'On a per-dose basis only supplement (per-dose) records can be imported; ordinary per-100g food values cannot be applied directly.',
            ),
          ),
        ),
      );
      return;
    }
    final n = picked.nutriments;
    final usesKj = Provider.of<EnergyUnitProvider>(
      context,
      listen: false,
    ).usesKilojoules;
    setState(() {
      // Imported values are per-100; reset the base quantity so a
      // previously typed base does not rescale them on save.
      _baseQuantityTextController.text = _perDoseUnit != null ? '1' : '100';
      baseQuantity = _perDoseUnit != null ? '1' : '100';
      _isTotal = false;
      _kcalTextController.text = _formatStoredKcalForDisplay(
        n.energyKcal100,
        usesKj,
      );
      _carbsTextController.text = n.carbohydrates100.toStringOrEmpty();
      _fatTextController.text = n.fat100.toStringOrEmpty();
      _proteinTextController.text = n.proteins100.toStringOrEmpty();
      _fiberTextController.text = n.fiber100.toStringOrEmpty();
      _saturatedFatTextController.text = n.saturatedFat100.toStringOrEmpty();
      _sugarsTextController.text = n.sugars100.toStringOrEmpty();
      _sodiumTextController.text = n.sodium100.toStringOrEmpty();
      _calciumTextController.text = n.calcium100.toStringOrEmpty();
      _ironTextController.text = n.iron100.toStringOrEmpty();
      _potassiumTextController.text = n.potassium100.toStringOrEmpty();
      _magnesiumTextController.text = n.magnesium100.toStringOrEmpty();
      _vitaminDTextController.text = n.vitaminD100.toStringOrEmpty();
      _vitaminB12TextController.text = n.vitaminB12100.toStringOrEmpty();
      _dryResidueTextController.text = n.dryResidue100.toStringOrEmpty();
      _bicarbonateTextController.text = n.bicarbonate100.toStringOrEmpty();
      _chlorideTextController.text = n.chloride100.toStringOrEmpty();
      fillNutrientControllers(_nutrientControllers, n);
      if (_perDoseUnit != null) _divideNutrientControllersBy100();
      _estimatedIds = {...?n.estimatedNutrientIds};
      _saltSodiumBasis = n.saltSodiumBasis;
    });
  }

  Future<void> _scanBarcodeIntoField() async {
    log.fine('Opening edit-meal barcode scanner');
    final navigator = Navigator.of(context);
    final result = await navigator.push<String?>(
      MaterialPageRoute(builder: (_) => const _EditMealBarcodeScanPage()),
    );
    log.fine('Edit-meal barcode scanner returned: $result');
    if (result == null) return;
    if (!mounted) return;
    setState(() {
      _barcodeTextController.text = result;
    });
    log.fine(
      'Barcode text controller after set: ${_barcodeTextController.text}',
    );
  }

  Widget _buildRemoteMealImage() {
    return ClipOval(
      child: CachedNetworkImage(
        cacheManager: locator<CacheManager>(),
        width: 120,
        height: 120,
        placeholder: (context, string) => const DefaultMealImage(),
        errorWidget: (context, exception, stacktrace) =>
            const DefaultMealImage(),
        fit: BoxFit.cover,
        imageUrl: _mealEntity.mainImageUrl ?? "",
      ),
    );
  }

  Future<void> _onPickMealImage(ImageSource source) async {
    // For custom meals the entity's `code` is a stable UUID seeded at
    // MealEntity.empty() time; we use it as the photo's filename so a
    // re-edit of the same meal lands at the same on-disk slug. If the
    // user has typed a real barcode into the code field, fall back to
    // the entity's original code rather than the in-progress text — the
    // photo identity is the meal, not the barcode.
    final ownerId = _mealEntity.code;
    if (ownerId == null) return;
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: source);
      if (picked == null) return;
      final relative = await UserImageStorage.importFrom(
        kind: UserImageKind.meal,
        ownerId: ownerId,
        sourcePath: picked.path,
      );
      // Bust the in-memory Image.file cache so the new picture shows up
      // immediately instead of redrawing previous bytes for this path.
      FileImage(File(await UserImageStorage.absolutePath(relative))).evict();
      if (!mounted) return;
      setState(() {
        _localImagePath = relative;
        _localImageCleared = false;
      });
    } catch (e, st) {
      // Pick / encode failure is rare; surfacing a SnackBar from inside
      // the picker flow felt noisier than the failure deserves. The user
      // can simply tap the picker again.
      log.warning('Failed to pick meal image', e, st);
    }
  }

  Future<void> _onRemoveMealImage() async {
    final current = _localImagePath;
    if (current == null) return;
    await UserImageStorage.delete(current);
    if (!mounted) return;
    setState(() {
      _localImagePath = null;
      _localImageCleared = true;
    });
  }

  Future<bool?> _showAtwaterWarningDialog() {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(S.of(dialogContext).inconsistentNutritionWarningTitle),
          content: Text(S.of(dialogContext).inconsistentNutritionWarningBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(S.of(dialogContext).inconsistentNutritionWarningEdit),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                S.of(dialogContext).inconsistentNutritionWarningSaveAnyway,
              ),
            ),
          ],
        );
      },
    );
  }

  String? _switchButtonUnit(String? unit) {
    if (!_units.contains(unit)) {
      return _units[2]; // Default to g/ml
    }
    return unit;
  }

  String _convertToImperial(String value, String unit) {
    final double quantityValue = parseLenientDouble(value) ?? 0.0;
    switch (unit) {
      case 'g':
        return (UnitCalc.gToOz(quantityValue)).toStringAsFixed(2);
      case 'ml':
        return (UnitCalc.mlToFlOz(quantityValue)).toStringAsFixed(2);
      default:
        return value;
    }
  }

  String _convertToMetric(String value, String unit) {
    final double quantityValue = parseLenientDouble(value) ?? 0.0;
    switch (unit) {
      case 'g':
        return (UnitCalc.ozToG(quantityValue)).toStringAsFixed(2);
      case 'ml':
        return (UnitCalc.flOzToMl(quantityValue)).toStringAsFixed(2);
      default:
        return value;
    }
  }
}

class EditMealScreenArguments {
  final DateTime day;
  final MealEntity mealEntity;
  final IntakeTypeEntity intakeTypeEntity;
  final bool usesImperialUnits;
  final bool editOnly;

  /// The diary entry being edited, when opened from one. Saving
  /// rewrites that entry's meal snapshot with the edited food.
  final String? intakeId;

  /// The add-food screen's "To log" list, handed on to the detail screen a
  /// new food opens in so that it adds there instead of logging.
  final LogTray? logTray;

  EditMealScreenArguments(
    this.day,
    this.mealEntity,
    this.intakeTypeEntity,
    this.usesImperialUnits, {
    this.editOnly = false,
    this.logTray,
    this.intakeId,
  });
}

/// "Save for next time" toggle shown on the create-and-log path (#249).
/// Defaults to off: the intake is logged today, and the user opts in here
/// to also keep the meal as a reusable template in the custom-meal list.
/// Leaving it off is the right call for one-off entries like a friend's
/// homemade dish or a restaurant meal that won't come back round.
class _SaveForLaterField extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SaveForLaterField({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? AppPalette.dark : AppPalette.light;
    return AppCard(
      color: palette.surfaceMuted,
      onTap: () => onChanged(!value),
      padding: const EdgeInsets.fromLTRB(
        Dimens.spacing8,
        Dimens.spacing12,
        Dimens.spacing16,
        Dimens.spacing12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            identifier: 'edit-meal-save-for-later',
            child: Checkbox(
              value: value,
              onChanged: (newValue) => onChanged(newValue ?? false),
            ),
          ),
          const SizedBox(width: Dimens.spacing4),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: Dimens.spacing12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.recipeSaveForLaterLabel,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: Dimens.spacing4),
                  Text(
                    s.recipeSaveForLaterDescription,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: palette.textMuted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Minimal camera page used by [_EditMealScreenState._scanBarcodeIntoField].
/// Pops itself with the first product barcode it detects, or returns null
/// when the user taps the back button. We keep this private to the edit-meal
/// flow rather than reusing the full ScannerScreen because that screen runs
/// its own lookup-and-route logic that wouldn't fit a "give me the raw
/// string" use case.
class _EditMealBarcodeScanPage extends StatefulWidget {
  const _EditMealBarcodeScanPage();

  @override
  State<_EditMealBarcodeScanPage> createState() =>
      _EditMealBarcodeScanPageState();
}

class _EditMealBarcodeScanPageState extends State<_EditMealBarcodeScanPage>
    with WidgetsBindingObserver {
  static final _log = Logger('EditMealBarcodeScan');
  final MobileScannerController _controller = MobileScannerController();
  bool _done = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_controller.value.hasCameraPermission) return;
    switch (state) {
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        unawaited(_controller.stop());
      case AppLifecycleState.resumed:
        unawaited(_controller.start());
      case AppLifecycleState.inactive:
        break;
    }
  }

  void _onDetect(BarcodeCapture capture) {
    _log.fine(
      'onDetect: ${capture.barcodes.length} barcodes; '
      'types=${capture.barcodes.map((b) => b.type.name).toList()}; '
      'rawValues=${capture.barcodes.map((b) => b.rawValue).toList()}',
    );
    if (_done) return;
    for (final b in capture.barcodes) {
      // Accept any non-null raw value. ML Kit's type classifier is reliable
      // for QR / data-matrix but sometimes labels a valid retail barcode as
      // `BarcodeType.unknown` depending on print quality and camera angle —
      // filtering strictly by `BarcodeType.product` was silently dropping
      // those. The save-time validator on the edit-meal screen does the
      // real "is this a valid barcode" check.
      final raw = b.rawValue;
      if (raw != null && raw.isNotEmpty) {
        _log.fine('Popping with rawValue=$raw (type=${b.type.name})');
        _done = true;
        Navigator.of(context).pop(raw);
        return;
      }
    }
  }

  Future<void> _enterManually() async {
    final controller = TextEditingController();
    final submitted = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          _t(
            dialogContext,
            zh: '手动输入条码',
            hant: '手動輸入條碼',
            es: 'Escribir código a mano',
            en: 'Type barcode manually',
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.text,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            hintText: _t(
              dialogContext,
              zh: '数字或字母数字条码',
              hant: '數字或字母數字條碼',
              es: 'Código numérico o alfanumérico',
              en: 'Numeric or alphanumeric barcode',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              _t(context, zh: '取消', hant: '取消', es: 'Cancelar', en: 'Cancel'),
            ),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(
              _t(dialogContext, zh: '确定', hant: '確定', es: 'Aceptar', en: 'OK'),
            ),
          ),
        ],
      ),
    );
    if (submitted == null || submitted.isEmpty || !mounted) return;
    _done = true;
    Navigator.of(context).pop(submitted);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(S.of(context).customMealBarcodeScanButton)),
      body: Column(
        children: [
          Expanded(
            child: MobileScanner(
              controller: _controller,
              onDetect: _onDetect,
              errorBuilder: (context, error) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    _t(
                      context,
                      zh: '相机扫码不可用（iOS Safari 扫码受限）。请改手动输入条码。',
                      hant: '相機掃碼不可用（iOS Safari 掃碼受限）。請改手動輸入條碼。',
                      es: 'La cámara no puede escanear (limitado en iOS Safari). Escribe el código a mano.',
                      en: 'Camera scanning is unavailable (limited on iOS Safari). Type the barcode manually instead.',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _t(
                    context,
                    zh: '扫码无反应？请改手动输入条码。',
                    hant: '掃碼無反應？請改手動輸入條碼。',
                    es: '¿No escanea? Escribe el código a mano.',
                    en: 'Scanner not responding? Type the barcode manually instead.',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Semantics(
                  identifier: 'edit-meal-barcode-manual',
                  child: FilledButton.icon(
                    onPressed: _enterManually,
                    icon: const Icon(Icons.keyboard_rounded),
                    label: Text(
                      _t(
                        context,
                        zh: '手动输入条码',
                        hant: '手動輸入條碼',
                        es: 'Escribir código a mano',
                        en: 'Type barcode manually',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
