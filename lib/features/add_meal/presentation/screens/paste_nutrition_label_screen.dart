import 'package:flutter/material.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:flutter/services.dart';
import 'package:opennutritracker/core/data/data_source/custom_meal_data_source.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/barcode_validator.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/unit_calc.dart';
import 'package:opennutritracker/core/utils/id_generator.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/core/utils/numeric_input_guard.dart';
import 'package:opennutritracker/core/utils/navigation_predicates.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/util/per_dose.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/log_tray.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/drained_basis_selector.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_groups_form.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/ul_warning_lines.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/edit_meal/presentation/bloc/edit_meal_bloc.dart';
import 'package:opennutritracker/features/meal_detail/meal_detail_screen.dart';

/// Paste-a-nutrition-label screen, also used as the supplement form for
/// a barcode product whose database record is missing macros.
///
/// Two ways in:
///  * [initialMeal] set — supplement/edit that product (name, barcode and
///    known nutrients prefilled, missing macros editable; blank
///    stays unknown (null), an explicit 0 stays 0). Saving stores
///    a custom version under
///    the same barcode, so the next scan of that barcode uses it.
///  * [initialMeal] null — paste the JSON an external AI returned for
///    a label photo (step 1), parse it into the same editable form,
///    optionally estimate the portion the same way (step 2, photo +
///    prompt to the user's own AI, JSON back, confirmation dialog —
///    never auto-filled), confirm, save as a custom food. Restaurant
///    whole-plate mode uses the same photo + prompt + paste channel.
///
/// With [fillOnly] the screen pops the built [MealEntity] instead of
/// saving, so the edit-meal form can fill its fields from a paste.
class PasteNutritionLabelScreen extends StatefulWidget {
  final MealEntity? initialMeal;
  final DateTime? day;
  final IntakeTypeEntity? intakeTypeEntity;
  final bool usesImperialUnits;
  final LogTray? logTray;
  final bool fillOnly;

  const PasteNutritionLabelScreen({
    super.key,
    this.initialMeal,
    this.day,
    this.intakeTypeEntity,
    this.usesImperialUnits = false,
    this.logTray,
    this.fillOnly = false,
  });

  @override
  State<PasteNutritionLabelScreen> createState() =>
      _PasteNutritionLabelScreenState();
}

class _PasteNutritionLabelScreenState extends State<PasteNutritionLabelScreen> {
  final _pasteController = TextEditingController();
  final _nameController = TextEditingController();
  final _brandsController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _kcalController = TextEditingController();
  final _kjController = TextEditingController();

  /// This serving's portion (g/ml), typed by hand or filled only
  /// after the user agrees in the AI-estimate dialog. Empty means no
  /// portion was confirmed; nothing is ever auto-filled here.
  final _portionController = TextEditingController();
  final _portionFocusNode = FocusNode();

  /// Paste box for the step-2 portion-estimate JSON.
  final _portionPasteController = TextEditingController();

  /// Per-100 nutrient fields other than energy: the full grouped
  /// catalog (macro / mineral / vitamin / other, K1/K2 and D2/D3
  /// separate), keyed by budget nutrientId.
  final Map<String, TextEditingController> _fields = createNutrientControllers(
    null,
  );

  String _provider = nutritionLabelAiProviders.first;
  String _unit = 'g';
  List<String> _warnings = const [];
  bool _parsed = false;

  /// fix26.21: exact paste-box text last parsed into the form.
  /// Saving with unparsed text in the box used to drop every
  /// pasted nutrient silently (salt/sodium included, no conflict
  /// dialog); _save now parses first when the box differs.
  String? _lastParsedPasteText;

  /// Per-tablet dose basis from the paste: form values are per tablet
  /// (1 tablet = 1 entry unit) and are converted on save.
  bool _perDose = false;
  String? _doseLabel;

  /// Restaurant-mode estimate: nutrient values are estimates. The
  /// AI's plate/portion grams are kept only as a dialog reference
  /// ([_aiPortionEstimate]) until the user confirms a portion.
  bool _estimated = false;
  AiPortionEstimate? _aiPortionEstimate;

  /// Declared-estimate nutrientIds for the grouped form (the
  /// per-row 「估算」 chips). Seeded from the initial meal, replaced
  /// by a paste's declared marks, toggled by the user, and passed
  /// to the built meal on save. BUILD-12 fix: this state did not
  /// exist — the form's chips toggled internal state nobody read,
  /// and _buildMeal preserved only the base meal's marks, so a
  /// newly created custom food (empty base) saved every value as
  /// measured no matter what was marked estimated.
  Set<String> _estimatedIds = {};

  /// P1-01 chosen counting basis for a conflicting printed
  /// salt/sodium pair; seeded from the initial meal, reset by a
  /// paste that supplies either twin, chosen in the form notice
  /// or the save dialog.
  String? _saltSodiumBasis;

  /// Where the portion value came from: 'aiConfirmed' (AI estimate
  /// the user agreed to fill in) or 'manual' (hand-typed, including
  /// editing an agreed value afterwards). Either way the portion is
  /// the user's own reported amount and counts as measured; the
  /// marker is kept for provenance (shown expandable in the form and
  /// stored in the serving-size label), never as an estimate mark.
  String? _portionSource;

  /// True while the agree button writes the portion field, so the
  /// manual-edit listener does not reclassify it as hand-typed.
  bool _fillingPortionFromAi = false;

  /// Paste mode: nutrition label vs restaurant whole-plate estimate.
  bool _restaurantMode = false;
  bool _saving = false;
  bool _syncingEnergy = false;

  /// The user picked a basis (per-dose / per-100) by hand; the
  /// supplement-entry default must not override that choice on paste.
  bool _basisTouchedByUser = false;

  /// fix25 drained basis: null = use name-based default
  /// (assumption, shown); user pick overrides (label wins).
  String? _drainedBasisPick;
  double? _drainedRatio;
  double? _drainedNetGrams, _drainedGrams;

  /// Caliber the field values currently read against; a pick
  /// change rescales fields immediately (fix26.3), save only
  /// persists marker+ratio, never rescales a second time.
  String? _drainedFieldsBasis;

  DrainedBasisFormState? _drainedForm;

  void _applyDrainedTransition() {
    final pick = _drainedBasisPick;
    if (pick == null) return;
    _drainedForm ??= DrainedBasisFormState(
      originBasis:
          _drainedFieldsBasis ?? drainedBasisDefault(_nameController.text),
    );
    final factor = _drainedForm!.transition(pick, _drainedRatio);
    _drainedFieldsBasis = _drainedForm!.fieldsBasis;
    if (factor != 1) {
      for (final c in _fields.values) {
        c.text = scaleDrainedFieldText(c.text, factor);
      }
      _kcalController.text = _fields['energy']!.text;
      _plausibilityErrors = _computePlausibilityErrors();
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

  /// Red plausibility errors (macro/alcohol > 100 g per 100 g/ml);
  /// saving is blocked while any exist.
  List<String> _plausibilityErrors = const [];

  bool get _isSupplement => widget.initialMeal != null;

  /// Entered from the 加补剂 (supplement) entry for a new food: the
  /// default basis is per tablet/capsule/serving, not per 100 g/ml.
  /// With an [PasteNutritionLabelScreen.initialMeal] the stored
  /// values are already per-100, so the default does not apply.
  bool get _supplementEntryDefault =>
      widget.intakeTypeEntity == IntakeTypeEntity.supplement &&
      widget.initialMeal == null;

  /// The meal this form edits. Normally [PasteNutritionLabelScreen.initialMeal],
  /// but when supplementing a database product whose barcode already
  /// has a custom version, that custom version becomes the base — so
  /// saving can never overwrite or clear the user's existing custom
  /// food (or any records logged from it) with database values.
  MealEntity? _effectiveInitial;

  @override
  void initState() {
    super.initState();
    if (_supplementEntryDefault) {
      _perDose = true;
      _doseLabel = '每片';
    }
    _effectiveInitial = _resolveEffectiveInitial();
    final meal = _effectiveInitial;
    if (meal != null) {
      _nameController.text = meal.name ?? '';
      _brandsController.text = meal.brands ?? '';
      final code = meal.code;
      if (code != null && isBarcodeFormatValid(code)) {
        _barcodeController.text = code;
      }
      _unit = meal.isLiquid ? 'ml' : 'g';
      _estimatedIds = {...?meal.nutriments.estimatedNutrientIds};
      if (meal.servingSize?.contains('AI估算') ?? false) {
        _portionSource = 'aiConfirmed';
      }
      _saltSodiumBasis = meal.nutriments.saltSodiumBasis;
      _drainedRatio = drainedRatioOf(meal.nutriments.extraNutrients100);
      _drainedNetGrams = meal.nutriments.extraNutrients100?['drainedNetGrams'];
      _drainedGrams = meal.nutriments.extraNutrients100?['drainedGrams'];
      if (!drainedBasisIsAssumed(meal.nutriments.extraNutrients100)) {
        _drainedBasisPick = drainedBasisPickFor(
          meal.nutriments.extraNutrients100,
          meal.name ?? '',
        );
      }
      _drainedFieldsBasis = drainedBasisPickFor(
        meal.nutriments.extraNutrients100,
        meal.name ?? '',
      );
      _fillFromNutriments(meal.nutriments);
      // Plain water: unit defaults to ml, but missing macros stay
      // unknown (P0-05) — name-based inference must not write an
      // explicit 0 the label never printed. The explicit
      // "这是水 / 缺失项全填 0" button remains for the user to say so.
      if (looksLikeWater(meal.name, meal.brands)) {
        _unit = 'ml';
      }
    }
    _portionController.addListener(() {
      if (_fillingPortionFromAi || !mounted) return;
      final source = _portionController.text.trim().isEmpty ? null : 'manual';
      if (source != _portionSource) {
        setState(() => _portionSource = source);
      }
    });
    _kcalController.addListener(() => _syncEnergy(fromKcal: true));
    _kjController.addListener(() => _syncEnergy(fromKcal: false));
    for (final id in _gramMacroFieldLabels.keys) {
      _fields[id]?.addListener(_refreshPlausibility);
    }
    // Live UL warning lines above the save button (BUILD-14):
    // any nutrient/portion edit can move the candidate across
    // a cap, so the parent rebuilds with the form.
    for (final controller in _fields.values) {
      controller.addListener(_refreshUlWarning);
    }
    _portionController.addListener(_refreshUlWarning);
  }

  void _refreshUlWarning() {
    if (mounted) setState(() {});
  }

  void _refreshPlausibility() {
    if (!mounted) return;
    final errors = _computePlausibilityErrors();
    if (errors.join('\n') != _plausibilityErrors.join('\n')) {
      setState(() => _plausibilityErrors = errors);
    }
  }

  MealEntity? _resolveEffectiveInitial() {
    final initial = widget.initialMeal;
    if (initial == null || initial.source == MealSourceEntity.custom) {
      return initial;
    }
    final code = initial.code;
    if (code == null || !isBarcodeFormatValid(code)) return initial;
    try {
      final existing = locator<CustomMealDataSource>()
          .getAllCustomMeals()
          .where((dbo) => dbo.code == code)
          .firstOrNull;
      if (existing != null) return MealEntity.fromMealDBO(existing);
    } catch (_) {
      // No custom-meal store registered (tests): fall back to initial.
    }
    return initial;
  }

  @override
  void dispose() {
    _pasteController.dispose();
    _nameController.dispose();
    _brandsController.dispose();
    _barcodeController.dispose();
    _kcalController.dispose();
    _kjController.dispose();
    _portionController.dispose();
    _portionFocusNode.dispose();
    _portionPasteController.dispose();
    disposeNutrientControllers(_fields);
    super.dispose();
  }

  /// Manual edit of one energy field converts the other, rounded to
  /// a whole number (labels print integers; a converted 368.192 kJ
  /// helps nobody). Values filled from a parsed label are set with
  /// [_syncingEnergy] held, so a label printing both units keeps
  /// both printed values untouched.
  void _syncEnergy({required bool fromKcal}) {
    if (_syncingEnergy) return;
    _syncingEnergy = true;
    try {
      if (fromKcal) {
        final kcal = double.tryParse(_kcalController.text.replaceAll(',', '.'));
        _kjController.text = kcal == null
            ? ''
            : UnitCalc.kcalToKj(kcal).round().toString();
      } else {
        final kj = double.tryParse(_kjController.text.replaceAll(',', '.'));
        _kcalController.text = kj == null
            ? ''
            : UnitCalc.kjToKcal(kj).round().toString();
      }
    } finally {
      _syncingEnergy = false;
    }
  }

  static String _trimNumber(double value) => (value == value.roundToDouble()
      ? value.toInt().toString()
      : double.parse(value.toStringAsFixed(3)).toString());

  static String _fieldText(double? value) =>
      value == null ? '' : _trimNumber(value);

  void _fillFromNutriments(MealNutrimentsEntity n) {
    _syncingEnergy = true;
    _kcalController.text = _fieldText(n.energyKcal100);
    // Stored energy is kcal only, so this kJ is a conversion: round
    // it. A parsed label that printed its own kJ overrides this with
    // the printed value in [_applyParsed].
    _kjController.text = n.energyKcal100 == null
        ? ''
        : UnitCalc.kcalToKj(n.energyKcal100!).round().toString();
    _syncingEnergy = false;
    fillNutrientControllers(_fields, n);
    _fields['energy']!.text = _fieldText(n.energyKcal100);
  }

  void _fillMissingRequiredWithZero() {
    if (_kcalController.text.trim().isEmpty) {
      _syncingEnergy = true;
      _kcalController.text = '0';
      _kjController.text = '0';
      _syncingEnergy = false;
    }
    for (final id in ['carbohydrates', 'fat', 'protein']) {
      if (_fields[id]!.text.trim().isEmpty) _fields[id]!.text = '0';
    }
  }

  void _applyParsed(ParsedNutritionLabel parsed) {
    setState(() {
      _parsed = true;
      _warnings = parsed.warnings;
      // A per-dose label wins; otherwise a basis the user picked by
      // hand stands, and failing that the supplement-entry default
      // (per tablet) applies.
      _perDose =
          parsed.perDose ||
          (_basisTouchedByUser && _perDose) ||
          (_supplementEntryDefault && !_basisTouchedByUser);
      if (parsed.doseLabel != null) {
        _doseLabel = parsed.doseLabel;
      } else if (_perDose) {
        _doseLabel ??= '每片';
      }
      _estimated = parsed.estimated;
      // The AI's portion/plate grams are a reference for the
      // confirmation dialog only — never written into the portion
      // field here.
      _aiPortionEstimate = parsed.servingGrams == null
          ? null
          : AiPortionEstimate(
              grams: parsed.servingGrams,
              rangeLow: parsed.servingRangeLow,
              rangeHigh: parsed.servingRangeHigh,
              unit: parsed.unit,
              itemLines: parsed.portionItemLines,
            );
      if (parsed.name != null && parsed.name!.isNotEmpty) {
        _nameController.text = parsed.name!;
      }
      if (parsed.brands != null && parsed.brands!.isNotEmpty) {
        _brandsController.text = parsed.brands!;
      }
      if (parsed.barcode != null && parsed.barcode!.isNotEmpty) {
        _barcodeController.text = parsed.barcode!;
      }
      if (parsed.unit != null) _unit = parsed.unit!;
      if (parsed.drainedNetGrams != null || parsed.drainedGrams != null) {
        _drainedNetGrams = parsed.drainedNetGrams;
        _drainedGrams = parsed.drainedGrams;
        _drainedRatio = drainedRatioFromGrams(_drainedNetGrams, _drainedGrams);
      }
      // Parsed values win; fields the paste did not mention keep what
      // the form already holds (supplementing must not wipe data).
      final merged = parsed.toNutriments(base: _effectiveInitial?.nutriments);
      // The paste's declared marks (incl. restaurant-mode
      // all-estimated) become the form's marks, so the chips show
      // them and saving keeps them (BUILD-12).
      _estimatedIds = {...?merged.estimatedNutrientIds};
      _saltSodiumBasis = merged.saltSodiumBasis;
      _fillFromNutriments(merged);
      // Energy as printed: both units on the label show both printed
      // values (371 kJ stays 371, never a converted 368.192); only
      // one unit printed converts the other, rounded.
      if (parsed.energyKcal100 != null || parsed.energyKj100 != null) {
        _syncingEnergy = true;
        _kcalController.text = parsed.energyKcal100 != null
            ? _fieldText(parsed.energyKcal100)
            : UnitCalc.kjToKcal(parsed.energyKj100!).round().toString();
        _kjController.text = parsed.energyKj100 != null
            ? _fieldText(parsed.energyKj100)
            : UnitCalc.kcalToKj(parsed.energyKcal100!).round().toString();
        _syncingEnergy = false;
        _fields['energy']!.text = _kcalController.text;
      }
      // No name-based zero fill (P0-05): a pasted water label that
      // omits macros leaves them unknown until the user fills 0
      // explicitly (button below) or the label prints it.
      _plausibilityErrors = _computePlausibilityErrors();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          parsed.hasAnyNutrient
              ? '已解析并填入下方表单，请核对后保存'
              : '没有识别到营养数值，可在下方表单手动填写（可填 0）',
        ),
      ),
    );
    final estimate = _aiPortionEstimate;
    if (estimate != null && estimate.hasValue && !_perDose) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _confirmAiPortionEstimate(estimate);
      });
    }
  }

  /// Show the AI portion estimate in its confirmation dialog. Only
  /// an explicit agree fills the portion field (marked
  /// 'aiConfirmed'); choosing manual entry just focuses the field.
  /// Either way the portion then counts as the user's own reported
  /// amount (measured), not as an estimate.
  Future<void> _confirmAiPortionEstimate(AiPortionEstimate estimate) async {
    final agreed = await showAiPortionEstimateDialog(
      context,
      estimate,
      unit: estimate.unit ?? _unit,
    );
    if (!mounted) return;
    if (agreed != null) {
      _fillingPortionFromAi = true;
      _portionController.text = _trimNumber(agreed);
      _fillingPortionFromAi = false;
      setState(() {
        _aiPortionEstimate = estimate;
        _portionSource = 'aiConfirmed';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '已填入份量 ${_trimNumber(agreed)}${estimate.unit ?? _unit}'
            '（AI 估算、你已确认，按自报份量处理，可再手动改）',
          ),
        ),
      );
    } else {
      _portionFocusNode.requestFocus();
    }
  }

  /// Step 2 (label flow): copy the portion-estimate prompt for the
  /// selected AI; the user sends a food photo with it.
  Future<void> _copyPortionPrompt() async {
    await Clipboard.setData(
      ClipboardData(
        text: portionEstimateAiPrompt(
          _provider,
          foodName: _nameController.text,
          unit: _unit,
        ),
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '估分量提示词已复制。去 $_provider 粘贴并上传食物照片'
          '（带筷子/手等参照物），复制返回的 JSON，回到本页点「粘贴解析估分量」',
        ),
      ),
    );
  }

  /// Clipboard read with a hard timeout: on web the clipboard
  /// permission can hang forever (Orion cloud-browser recheck,
  /// BUILD 20261226-8), which must never block parsing text the
  /// user already put in the box.
  Future<String> _readClipboardText() async {
    try {
      final data = await Clipboard.getData(
        Clipboard.kTextPlain,
      ).timeout(const Duration(seconds: 2));
      return data?.text ?? '';
    } catch (_) {
      return '';
    }
  }

  /// Step 2 paste: box text first — if the step-2 box already has
  /// text it is parsed as-is and the clipboard is not read at all.
  /// Only an empty box falls back to the clipboard (2 s timeout).
  /// The estimate is shown in the confirmation dialog; the portion
  /// field itself is not touched until the user agrees.
  Future<void> _pasteAndParsePortion() async {
    final boxText = _portionPasteController.text;
    final String text;
    if (boxText.trim().isNotEmpty) {
      text = boxText;
    } else {
      text = await _readClipboardText();
      if (!mounted) return;
      if (text.trim().isNotEmpty) _portionPasteController.text = text;
    }
    if (text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('估分量框和剪贴板都是空的：先把 AI 返回的 JSON 粘进估分量框，或复制后再点'),
        ),
      );
      return;
    }
    final estimate = parseAiPortionEstimate(text);
    if (!estimate.hasValue) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('没有解析到估算份量，请确认粘贴的是 AI 返回的 JSON，或手动填写份量')),
      );
      return;
    }
    setState(() => _aiPortionEstimate = estimate);
    await _confirmAiPortionEstimate(estimate);
  }

  /// Gram-valued fields that can never exceed 100 g per 100 g/ml.
  static const _gramMacroFieldLabels = <String, String>{
    'carbohydrates': '碳水化合物',
    'sugars': '糖',
    'addedSugars': '添加糖',
    'fat': '脂肪',
    'saturatedFat': '饱和脂肪',
    'transFat': '反式脂肪',
    'fibre': '膳食纤维',
    'protein': '蛋白质',
    'salt': '盐',
    'alcohol': '酒精',
  };

  /// Plausibility gate: on a per-100 basis any macro/alcohol above
  /// 100 g is a misread (e.g. 906 g) and must be checked before
  /// saving. Per-dose (per-tablet) values are exempt.
  List<String> _computePlausibilityErrors() {
    if (_perDose) return const [];
    final errors = <String>[];
    for (final entry in _gramMacroFieldLabels.entries) {
      final controller = _fields[entry.key];
      if (controller == null) continue;
      final value = _number(controller);
      if (value == null || value <= 100) continue;
      final shown = value == value.roundToDouble()
          ? value.toStringAsFixed(0)
          : _trimNumber(value);
      errors.add(
        '⚠ 合理性拦截：${entry.value} ${shown}g 超过每100$_unit的上限100g，'
        '请核对标签/识别结果（改到≤100g后才能保存）',
      );
    }
    return errors;
  }

  /// The single paste-and-parse action: box text first — text
  /// already in the box is parsed as-is and the clipboard is not
  /// read at all. Only an empty box falls back to the clipboard
  /// (2 s timeout, see [_readClipboardText]).
  Future<void> _pasteAndParse() async {
    try {
      await _pasteAndParseInner();
    } catch (e) {
      // fix26: parse/apply failure must not grey-screen the page.
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('解析失败，未改动表单：$e')));
    }
  }

  Future<void> _pasteAndParseInner() async {
    final boxText = _pasteController.text;
    if (boxText.trim().isNotEmpty) {
      _lastParsedPasteText = boxText;
      _applyParsed(
        parseNutritionLabelPaste(
          boxText,
          supplementEntry:
              widget.intakeTypeEntity == IntakeTypeEntity.supplement,
        ),
      );
      return;
    }
    final clipboardText = await _readClipboardText();
    if (!mounted) return;
    if (clipboardText.trim().isNotEmpty) {
      _pasteController.text = clipboardText;
      _lastParsedPasteText = clipboardText;
      _applyParsed(
        parseNutritionLabelPaste(
          clipboardText,
          supplementEntry:
              widget.intakeTypeEntity == IntakeTypeEntity.supplement,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('输入框和剪贴板都是空的：先把 AI 返回的 JSON 粘进上方框，或复制后再点'),
        ),
      );
    }
  }

  Future<void> _copyPrompt() async {
    await Clipboard.setData(
      ClipboardData(
        text: _restaurantMode
            ? restaurantMealAiPrompt(_provider)
            : nutritionLabelAiPrompt(_provider),
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _restaurantMode
              ? '餐厅模式提示词已复制。去 $_provider 粘贴并上传整盘照片'
                    '（带筷子/手等参照物），复制返回的 JSON，回到本页点「粘贴并解析」'
              : '提示词已复制。去 $_provider 粘贴提示词并上传营养标签照片，'
                    '复制返回的 JSON，回到本页点「粘贴并解析」',
        ),
      ),
    );
  }

  double? _number(TextEditingController controller) =>
      double.tryParse(controller.text.trim().replaceAll(',', '.'));

  MealEntity _buildMeal() {
    final initial = _effectiveInitial;
    final barcode = _barcodeController.text.trim();
    // A valid barcode is the identity: the custom version is stored
    // under it and wins the next scan. Without one, keep the original
    // custom id or mint a new one.
    final code = isBarcodeFormatValid(barcode)
        ? barcode
        : (initial != null && initial.source == MealSourceEntity.custom
              ? initial.code
              : IdGenerator.getUniqueID());
    final base = initial?.nutriments ?? MealNutrimentsEntity.empty();
    // Catalog values from the grouped form; blank keeps the base
    // value (supplementing never wipes) and, with no base value,
    // stays unknown (null) — P0-05: blank must never be written
    // as an explicit 0. A typed/pasted 0 is a real value and is
    // kept as 0. Unknown macros no longer lock adding (meal
    // detail logs them as unknown, totals count known values).
    final values = nutrientValuesFromEntity(base);
    final formValues = readNutrientControllers(
      _fields,
      excludeIds: const {'energy'},
    );
    for (final entry in formValues.entries) {
      if (entry.value != null) values[entry.key] = entry.value;
    }
    values['energy'] = _number(_kcalController) ?? base.energyKcal100;
    // Per-tablet dose: the form shows per-tablet amounts and quantity
    // 1 must mean 1 tablet, so stored per-100 values are x100 and the
    // serving is 1 entry unit. The confirmation banner says so.
    if (_perDose) {
      values.updateAll((_, v) => v == null ? null : v * 100);
    }
    final name = _nameController.text.trim();
    // Portion: only what the user typed or agreed to fill in. An
    // unconfirmed AI estimate never reaches the meal, and a
    // confirmed/typed portion is the user's own reported amount —
    // it carries no estimate mark (nutrient estimate marks are
    // untouched). Provenance rides in the serving-size label.
    final portion = _perDose ? null : _number(_portionController);
    final portionLabel = portion == null
        ? null
        : (_portionSource == 'aiConfirmed'
              ? '份量${_trimNumber(portion)}$_unit（AI估算·用户确认）'
              : (_estimated
                    ? '整盘${_trimNumber(portion)}$_unit（用户确认份量）'
                    : null));
    return MealEntity(
      code: code,
      name: _estimated && !name.contains('估算') ? '【估算】$name' : name,
      brands: _brandsController.text.trim().isEmpty
          ? initial?.brands
          : _brandsController.text.trim(),
      thumbnailImageUrl: initial?.thumbnailImageUrl,
      mainImageUrl: initial?.mainImageUrl,
      url: initial?.url,
      mealQuantity: _perDose
          ? '1'
          : (portion == null ? initial?.mealQuantity : _trimNumber(portion)),
      // P0-01 (fix14): the dose basis rides in the unit fields
      // （粒/片/份）, never 'g' — a 'g' unit made the detail screen
      // default to 100 g, a 100x dose candidate.
      mealUnit: _perDose ? doseUnitFromLabel(_doseLabel) : _unit,
      servingQuantity: _perDose ? 1 : (portion ?? initial?.servingQuantity),
      servingUnit: _perDose ? doseUnitFromLabel(_doseLabel) : _unit,
      servingSize: _perDose
          ? '1${doseUnitFromLabel(_doseLabel)}'
          : (portionLabel ?? initial?.servingSize),
      nutriments: () {
        final built = nutrimentsFromNutrientValues(
          values,
          base: base,
          estimatedIds: _estimatedIds,
          saltSodiumBasis: _saltSodiumBasis,
        );
        final basis = _drainedBasisPick ?? drainedBasisDefault(name);
        return built.copyWith(
          extraNutrients100: {
            ...?built.extraNutrients100,
            'drainedBasis': basis == 'drained' ? 1 : 0,
            'drainedBasisAssumed': _drainedBasisPick == null ? 1 : 0,
            if (_drainedRatio != null &&
                _drainedRatio! > 0 &&
                _drainedRatio! < 100)
              'drainedRatio': _drainedRatio!,
            'drainedNetGrams': ?_drainedNetGrams,
            'drainedGrams': ?_drainedGrams,
          },
        );
      }(),
      source: MealSourceEntity.custom,
      localImagePath: initial?.localImagePath,
      detailed: true,
    );
  }

  Future<void> _save() async {
    if (_saving) return;
    // fix26.21: never save past unparsed paste-box text — parse it
    // into the form first so pasted salt/sodium (and the conflict
    // choice below) are not silently dropped.
    final boxText = _pasteController.text;
    if (boxText.trim().isNotEmpty && boxText != _lastParsedPasteText) {
      _lastParsedPasteText = boxText;
      _applyParsed(
        parseNutritionLabelPaste(
          boxText,
          supplementEntry:
              widget.intakeTypeEntity == IntakeTypeEntity.supplement,
        ),
      );
    }
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请填写产品名称')));
      return;
    }
    // fix18 C4: "<1"-style detection-limit input blocks saving
    // explicitly instead of silently dropping to unknown.
    final invalidField = firstInvalidNumericField({
      '能量': _kcalController.text,
      '能量(kJ)': _kjController.text,
      '份量': _portionController.text,
      for (final e in _fields.entries) e.key: e.value.text,
    });
    if (invalidField != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '「$invalidField」不是数值：低于检出限写法（如 <1）暂不支持，'
            '请填确切数值、明确的0，或留空表示未知。未保存。',
          ),
        ),
      );
      return;
    }
    final barcode = _barcodeController.text.trim();
    if (barcode.isNotEmpty && !isBarcodeFormatValid(barcode)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('条码应为 8–14 位数字，或留空')));
      return;
    }
    final plausibilityErrors = _computePlausibilityErrors();
    setState(() => _plausibilityErrors = plausibilityErrors);
    if (plausibilityErrors.isNotEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(plausibilityErrors.first)));
      return;
    }
    if (_effectiveInitial == null && isBarcodeFormatValid(barcode)) {
      try {
        final existing = locator<CustomMealDataSource>()
            .getAllCustomMeals()
            .where((dbo) => dbo.code == barcode)
            .firstOrNull;
        if (existing != null) {
          _effectiveInitial = MealEntity.fromMealDBO(existing);
          // The swapped-in custom version's estimate marks must
          // survive the save too: union, never silently downgrade
          // an estimate to measured (BUILD-12).
          _estimatedIds = {
            ..._estimatedIds,
            ...?_effectiveInitial!.nutriments.estimatedNutrientIds,
          };
          _saltSodiumBasis ??= _effectiveInitial!.nutriments.saltSodiumBasis;
        }
      } catch (_) {
        // No custom-meal store registered (tests): save as new.
      }
    }
    // P1-01: a conflicting printed salt/sodium pair must be
    // verified and chosen before saving — never silently resolved
    // to one twin. Both originals are kept either way.
    final candidate = _buildMeal();
    final cn = candidate.nutriments;
    if (SaltSodium.normalizeBasis(_saltSodiumBasis) == null &&
        SaltSodium.hasConflict(sodiumMg: cn.sodium100, saltG: cn.salt100)) {
      final chosen = await showSaltSodiumConflictDialog(
        context,
        saltG: cn.salt100!,
        sodiumMg: cn.sodium100!,
      );
      if (!mounted) return;
      if (chosen == null) return; // back to verify/correct
      setState(() => _saltSodiumBasis = chosen);
    }
    final meal = _buildMeal();
    if (widget.fillOnly) {
      Navigator.of(context).pop(meal);
      return;
    }
    setState(() => _saving = true);
    try {
      await locator<EditMealBloc>().saveCustomMeal(
        meal,
        previous: _effectiveInitial,
      );
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        // fix26.26: original error visible, form retained, retry
        // re-runs the same save (Pages sample 2026-12-29).
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('保存失败，未保存，请重试 ($e)'),
            duration: const Duration(seconds: 10),
            action: SnackBarAction(label: '重试', onPressed: _save),
          ),
        );
      }
      return;
    }
    if (!mounted) return;
    final day = widget.day;
    final intakeType = widget.intakeTypeEntity;
    if (day != null && intakeType != null) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        NavigationOptions.mealDetailRoute,
        namedRouteOrFirst(NavigationOptions.addMealRoute),
        arguments: MealDetailScreenArguments(
          meal,
          intakeType,
          day,
          widget.usesImperialUnits,
          logTray: widget.logTray,
        ),
      );
    } else {
      Navigator.of(context).pop(meal);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).brightness == Brightness.dark
        ? AppPalette.dark
        : AppPalette.light;
    return Scaffold(
      backgroundColor: palette.canvas,
      appBar: AppBar(
        backgroundColor: palette.canvas,
        title: Text(
          '${uiText(Localizations.localeOf(context), zh: _isSupplement ? '补充营养信息' : '拍照粘贴营养标签', hant: _isSupplement ? '補充營養資訊' : '拍照貼上營養標籤', es: _isSupplement ? 'Completar nutrición' : 'Etiqueta nutricional (foto/pegar)', en: _isSupplement ? 'Fill in nutrition' : 'Nutrition label (photo/paste)')}'
          '${widget.day == null ? '' : ' · ${uiTargetDayLabel(Localizations.localeOf(context), day: widget.day!)}'}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(Dimens.spacing16),
        children: [
          if (_isSupplement) ...[
            Text(
              '数据库缺少这个产品的部分营养数据。在下方补齐（标签没写的留空=未知，'
              '确为 0 才填 0），保存后存为自定义食物，下次扫同一条码优先用这一版。',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: Dimens.spacing16),
          ],
          _buildPasteSection(context),
          const SizedBox(height: Dimens.spacing24),
          Text(
            _perDose ? '确认（每片/粒/份）' : '确认（每 100$_unit）',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: Dimens.spacing8),
          Text(
            _supplementEntryDefault
                ? '从补剂入口进入：默认按每片/粒/份录入（下方可改基准）。'
                      '以下数值可改；留空=未知（不按 0 算），确为 0 请填 0；未知也可添加。'
                : '以下数值可改；留空=未知（不按 0 算），确为 0 请填 0；未知也可添加，合计只算已知并标未知。',
          ),
          const SizedBox(height: Dimens.spacing16),
          _textField(_nameController, '产品名称', identifier: 'paste-label-name'),
          const SizedBox(height: Dimens.spacing12),
          _textField(_brandsController, '品牌（可空）'),
          const SizedBox(height: Dimens.spacing12),
          _textField(
            _barcodeController,
            '条码数字（可空，填了下次扫码优先用这一版）',
            keyboardType: TextInputType.number,
            identifier: 'paste-label-barcode',
          ),
          if (!_perDose) ...[
            const SizedBox(height: Dimens.spacing12),
            Semantics(
              identifier: 'paste-label-portion',
              child: TextField(
                controller: _portionController,
                focusNode: _portionFocusNode,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: '本次份量（$_unit，可空；手动填或经第二步弹窗同意填入）',
                  helperText: 'AI 估算不会自动填入；你填入/同意的份量按自报份量（实测）处理',
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            if (_portionSource != null)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: const Text('份量来源'),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _portionSource == 'aiConfirmed'
                          ? '份量经 AI 估算、由你确认填入；按自报份量（实测）参与判定，'
                                '不进估算合计。来源标记保留在此与份量标签中，可展开核对。'
                          : '份量由你手动填写（自报，实测），不进估算合计。',
                    ),
                  ),
                ],
              ),
          ],
          const SizedBox(height: Dimens.spacing12),
          Semantics(
            identifier: 'paste-label-unit',
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'dose', label: Text('每片/粒/份')),
                ButtonSegment(value: 'g', label: Text('每 100g')),
                ButtonSegment(value: 'ml', label: Text('每 100ml')),
              ],
              selected: {_perDose ? 'dose' : _unit},
              onSelectionChanged: (selection) => setState(() {
                _basisTouchedByUser = true;
                if (selection.first == 'dose') {
                  _perDose = true;
                  _doseLabel ??= '每片';
                } else {
                  _perDose = false;
                  _unit = selection.first;
                }
                _plausibilityErrors = _computePlausibilityErrors();
              }),
            ),
          ),
          ...[
            const SizedBox(height: Dimens.spacing8),
            // fix26.5: supplement (per-dose) entry also gets the
            // drained selector — a supplement in liquid still has
            // a total/drained caliber; pick rescales fields.
            DrainedBasisSelector(
              name: _nameController.text,
              pick: _drainedBasisPick,
              onChanged: _onDrainedPick,
              drainedRatio: _drainedRatio,
              onRatioChanged: _onDrainedRatio,
              drainedNetGrams: _drainedNetGrams,
              drainedGrams: _drainedGrams,
              onGramsChanged: (n, d) => setState(() {
                _drainedNetGrams = n;
                _drainedGrams = d;
              }),
            ),
          ],
          const SizedBox(height: Dimens.spacing12),
          Row(
            children: [
              Expanded(
                child: _numberField(
                  _kcalController,
                  '能量 (kcal)',
                  identifier: 'paste-label-kcal',
                ),
              ),
              const SizedBox(width: Dimens.spacing12),
              Expanded(
                child: _numberField(
                  _kjController,
                  '能量 (kJ)',
                  identifier: 'paste-label-kj',
                ),
              ),
            ],
          ),
          const SizedBox(height: Dimens.spacing4),
          const Text(
            '标签同时给出 kcal 与 kJ 时按标签原值显示；只填一个时另一个自动换算并取整'
            '（1 kcal = 4.184 kJ）。',
          ),
          if (_perDose) ...[
            const SizedBox(height: Dimens.spacing12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(Dimens.spacing12),
                child: Text(
                  '每片/粒/份基准（${_doseLabel ?? '每片'}）：下方数值是每片/粒/份含量，'
                  '已按 1片/粒/份 = 1录入单位处理。保存后添加时数量填片/粒/份数'
                  '（1 = 1片，2 = 2片）。若标签其实是每100g/ml，在上方改基准。',
                ),
              ),
            ),
          ],
          if (_estimated) ...[
            const SizedBox(height: Dimens.spacing12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(Dimens.spacing12),
                child: Text(
                  '餐厅模式估算：全部营养数值为估算'
                  '${_aiPortionEstimate?.grams == null ? '' : '，AI 估整盘约 ${_aiPortionEstimate!.grams!.toStringAsFixed(0)}g（未自动填入份量）'}。'
                  '请经弹窗同意或手动填入实际份量（吃了多少克）后再保存入账，名称已标【估算】；'
                  '你确认的份量按自报份量处理，营养数值仍为估算。',
                ),
              ),
            ),
          ],
          const SizedBox(height: Dimens.spacing12),
          Semantics(
            identifier: 'paste-label-water-zero',
            child: OutlinedButton.icon(
              onPressed: () => setState(_fillMissingRequiredWithZero),
              icon: const Icon(Icons.water_drop_rounded),
              label: const Text('这是水 / 缺失项全填 0'),
            ),
          ),
          const SizedBox(height: Dimens.spacing12),
          NutrientGroupsForm(
            controllers: _fields,
            excludeIds: const {'energy'},
            helperText: _perDose ? '每片/粒/份含量' : '每 100$_unit',
            estimatedIds: _estimatedIds,
            onEstimatedChanged: (ids) => _estimatedIds = ids,
            saltSodiumBasis: _saltSodiumBasis,
            onSaltSodiumBasisChanged: (basis) =>
                setState(() => _saltSodiumBasis = basis),
            supplementEntry:
                widget.intakeTypeEntity == IntakeTypeEntity.supplement,
          ),
          if (_plausibilityErrors.isNotEmpty) ...[
            const SizedBox(height: Dimens.spacing16),
            for (final error in _plausibilityErrors)
              Padding(
                padding: const EdgeInsets.only(bottom: Dimens.spacing4),
                child: Text(
                  error,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
          const SizedBox(height: Dimens.spacing16),
          // UL reminder before saving (BUILD-14): candidate is
          // the confirmed portion, else one tablet (per-dose
          // values are stored x100, so 1 g-equivalent = 1
          // tablet), else 100 g/ml. Queued tray items count.
          // Saving stays enabled; meal detail re-warns with
          // the final quantity.
          if (!widget.fillOnly &&
              widget.day != null &&
              widget.intakeTypeEntity != null)
            UlWarningLines(
              day: widget.day!,
              candidates: [
                (
                  meal: _buildMeal(),
                  grams: _number(_portionController) ?? (_perDose ? 1 : 100),
                  isSupplement:
                      widget.intakeTypeEntity == IntakeTypeEntity.supplement,
                ),
              ],
              queuedIntakes: ulQueuedIntakesFromTray(
                widget.logTray,
                type: widget.intakeTypeEntity!,
                day: widget.day!,
              ),
              isSupplement:
                  widget.intakeTypeEntity == IntakeTypeEntity.supplement,
              intakeType: widget.intakeTypeEntity!,
            ),
          Semantics(
            identifier: 'paste-label-save',
            child: FilledButton.icon(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: Dimens.spacing16),
              ),
              icon: const Icon(Icons.save_rounded),
              label: Text(
                widget.fillOnly
                    ? '填入表单'
                    : (_isSupplement ? '保存为自定义食物并继续添加' : '保存为自定义食物'),
              ),
            ),
          ),
          const SizedBox(height: Dimens.spacing32),
        ],
      ),
    );
  }

  Widget _buildPasteSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '粘贴解析（拍照后）',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: Dimens.spacing12),
        Semantics(
          identifier: 'paste-label-mode',
          child: SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                value: false,
                icon: Icon(Icons.label_rounded),
                label: Text('营养标签'),
              ),
              ButtonSegment(
                value: true,
                icon: Icon(Icons.restaurant_rounded),
                label: Text('餐厅模式（整盘估算）'),
              ),
            ],
            selected: {_restaurantMode},
            onSelectionChanged: (selection) =>
                setState(() => _restaurantMode = selection.first),
          ),
        ),
        const SizedBox(height: Dimens.spacing12),
        if (!_restaurantMode) ...[
          Text(
            '第一步（AI 读标签）：\n'
            '1. 在下方选一个 AI，点「复制给 $_provider 的提示词」；\n'
            '2. 打开该 AI，粘贴提示词并上传营养标签照片；\n'
            '3. 复制它返回的 JSON；\n'
            '4. 回到本页点「粘贴并解析」，核对下方表单。\n'
            '第二步（AI 估分量，可选）：标签只给每 100$_unit 的营养表，'
            '吃了多少用同样方法估——在本页下方第二步卡复制估分量提示词，'
            '发食物照片给同一个 AI，复制 JSON 回来粘贴解析，'
            '弹窗明示估算值后由你手动填或同意填入份量（不自动填）。\n'
            '本 app 内不上传照片、不调用 AI；照片只发给你自己选的 AI。',
          ),
        ] else ...[
          Text(
            '餐厅模式（整盘估算）步骤，与标签流程同一方法：'
            '照片+提示词发给你自选的 AI，复制 JSON 回来粘贴解析。\n'
            '1. 拍照：整盘入镜，带参照物（筷子/手/餐盘直径），尽量俯拍；\n'
            '2. 在下方选一个 AI，点「复制餐厅模式提示词给 $_provider」；\n'
            '3. 打开该 AI，上传整盘照片并粘贴提示词，发送；\n'
            '4. 复制 AI 返回的 JSON；\n'
            '5. 回到本页点「粘贴并解析」，营养数值填入下方表单（全部为估算）；\n'
            '6. 份量不自动填：弹窗明示 AI 估的整盘克重与各食材克重，'
            '由你手动填或点同意填入实际吃的克数，确认后再保存入账。\n'
            '本 app 内不上传照片，照片只发给你自己选的 AI。',
          ),
        ],
        const SizedBox(height: Dimens.spacing12),
        Wrap(
          spacing: Dimens.spacing8,
          runSpacing: Dimens.spacing8,
          children: [
            for (final provider in nutritionLabelAiProviders)
              Semantics(
                identifier: 'paste-label-ai-$provider',
                child: ChoiceChip(
                  label: Text(provider),
                  selected: _provider == provider,
                  onSelected: (_) => setState(() => _provider = provider),
                ),
              ),
          ],
        ),
        const SizedBox(height: Dimens.spacing12),
        Semantics(
          identifier: 'paste-label-copy-prompt',
          child: OutlinedButton.icon(
            onPressed: _copyPrompt,
            icon: const Icon(Icons.copy_rounded),
            label: Text(
              _restaurantMode ? '复制餐厅模式提示词给 $_provider' : '复制给 $_provider 的提示词',
            ),
          ),
        ),
        const SizedBox(height: Dimens.spacing12),
        Semantics(
          identifier: 'paste-label-paste-input',
          child: TextField(
            controller: _pasteController,
            minLines: 4,
            maxLines: 8,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              hintText: '把 AI 返回的 JSON 粘贴到这里；框空时点下方按钮读剪贴板',
            ),
          ),
        ),
        const SizedBox(height: Dimens.spacing12),
        Semantics(
          identifier: 'paste-label-parse',
          child: FilledButton.icon(
            onPressed: _pasteAndParse,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: Dimens.spacing16),
            ),
            icon: const Icon(Icons.content_paste_rounded),
            label: const Text('粘贴并解析（优先解析框内文本，框空才读剪贴板）'),
          ),
        ),
        if (_parsed && _warnings.isNotEmpty) ...[
          const SizedBox(height: Dimens.spacing8),
          for (final warning in _warnings)
            Text(
              warning,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
        if (!_restaurantMode && !_perDose) ...[
          const SizedBox(height: Dimens.spacing16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Dimens.spacing12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '第二步：AI 估分量（可选）',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: Dimens.spacing8),
                  Text(
                    '1. 点下方按钮复制估分量提示词；'
                    '2. 去 $_provider 粘贴并上传食物照片（带筷子/手等参照物）；'
                    '3. 复制返回的 JSON，回到本页点「粘贴解析估分量」。'
                    '弹窗会明示此为 AI 估算，不会自动填入份量——'
                    '你可以手动填，或点同意填入；填入后按自报份量（实测）处理。',
                  ),
                  const SizedBox(height: Dimens.spacing12),
                  Semantics(
                    identifier: 'paste-label-copy-portion-prompt',
                    child: OutlinedButton.icon(
                      onPressed: _copyPortionPrompt,
                      icon: const Icon(Icons.copy_rounded),
                      label: Text('复制估分量提示词给 $_provider'),
                    ),
                  ),
                  const SizedBox(height: Dimens.spacing12),
                  Semantics(
                    identifier: 'paste-label-portion-paste-input',
                    child: TextField(
                      controller: _portionPasteController,
                      minLines: 2,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: '把 AI 返回的估分量 JSON 粘贴到这里；框空时点下方按钮读剪贴板',
                      ),
                    ),
                  ),
                  const SizedBox(height: Dimens.spacing12),
                  Semantics(
                    identifier: 'paste-label-parse-portion',
                    child: FilledButton.icon(
                      onPressed: _pasteAndParsePortion,
                      icon: const Icon(Icons.scale_rounded),
                      label: const Text('粘贴解析估分量（弹窗确认后才填入）'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _textField(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    String? identifier,
  }) {
    final field = TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
    return identifier == null
        ? field
        : Semantics(identifier: identifier, child: field);
  }

  Widget _numberField(
    TextEditingController controller,
    String label, {
    String? identifier,
  }) {
    return _textField(
      controller,
      label,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      identifier: identifier,
    );
  }
}

/// Confirmation dialog for an AI portion estimate (label step 2 and
/// restaurant whole-plate share this). The estimate is stated plainly
/// as an AI estimate and is NOT auto-filled: the user either types
/// the portion by hand or taps the agree button, which names the
/// exact value being filled in. A confirmed/typed portion then
/// counts as the user's own reported amount (measured), while the
/// estimate itself never enters any total. Values outside
/// 1–3000 g/ml get no agree button — manual entry only.
///
/// Returns the agreed grams, or null for manual entry / dismissal.
Future<double?> showAiPortionEstimateDialog(
  BuildContext context,
  AiPortionEstimate estimate, {
  String unit = 'g',
}) {
  final grams = estimate.grams;
  final shownUnit = estimate.unit ?? unit;
  String fmt(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);
  return showDialog<double>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('AI 估算份量'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (grams != null)
            Text(
              '约 ${fmt(grams)}$shownUnit',
              style: Theme.of(
                dialogContext,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          if (estimate.rangeLow != null && estimate.rangeHigh != null)
            Text(
              '参考区间 ${fmt(estimate.rangeLow!)}–'
              '${fmt(estimate.rangeHigh!)}$shownUnit',
            ),
          if (estimate.itemLines.isNotEmpty) ...[
            const SizedBox(height: Dimens.spacing8),
            for (final line in estimate.itemLines) Text(line),
          ],
          const SizedBox(height: Dimens.spacing8),
          const Text(
            '此为 AI 估算，可能不准。估算值尚未填入份量：'
            '你可以手动填写实际份量，或同意把上面的估算值填入。'
            '手动填入或同意填入后，都按你自报的份量（实测）处理，'
            '不进估算合计；填入后仍可再手动改。',
          ),
          if (grams != null && !estimate.inPlausibleRange) ...[
            const SizedBox(height: Dimens.spacing8),
            Text(
              '⚠ 估算值 ${fmt(grams)}$shownUnit 超出合理范围'
              '（1–3000$shownUnit），不提供一键填入，请手动填写实际份量。',
              style: TextStyle(
                color: Theme.of(dialogContext).colorScheme.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
      actions: [
        Semantics(
          identifier: 'ai-portion-manual',
          child: OutlinedButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('手动填写'),
          ),
        ),
        if (grams != null && estimate.inPlausibleRange)
          Semantics(
            identifier: 'ai-portion-agree',
            child: FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(grams),
              child: Text('同意填入 ${fmt(grams)}$shownUnit'),
            ),
          ),
      ],
    ),
  );
}
