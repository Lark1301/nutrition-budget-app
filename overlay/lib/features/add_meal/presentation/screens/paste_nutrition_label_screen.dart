import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:opennutritracker/core/data/data_source/custom_meal_data_source.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/barcode_validator.dart';
import 'package:opennutritracker/core/utils/calc/unit_calc.dart';
import 'package:opennutritracker/core/utils/extensions.dart';
import 'package:opennutritracker/core/utils/id_generator.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/core/utils/navigation_predicates.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/log_tray.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_groups_form.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/edit_meal/presentation/bloc/edit_meal_bloc.dart';
import 'package:opennutritracker/features/meal_detail/meal_detail_screen.dart';

/// Paste-a-nutrition-label screen, also used as the supplement form for
/// a barcode product whose database record is missing macros.
///
/// Two ways in:
///  * [initialMeal] set — supplement/edit that product (name, barcode and
///    known nutrients prefilled, missing macros editable, 0 allowed,
///    plain water defaults to 0). Saving stores a custom version under
///    the same barcode, so the next scan of that barcode uses it.
///  * [initialMeal] null — paste OCR text (iOS Shortcut, on-device) or
///    the JSON an external AI returned for a label photo, parse it into
///    the same editable form, confirm, save as a custom food.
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

  /// Per-tablet dose basis from the paste: form values are per tablet
  /// (1 tablet = 1 entry unit) and are converted on save.
  bool _perDose = false;
  String? _doseLabel;

  /// Restaurant-mode estimate + estimated plate grams to confirm.
  bool _estimated = false;
  Set<String> _estimatedIds = {};
  double? _servingGrams;

  /// Paste mode: nutrition label vs restaurant whole-plate estimate.
  bool _restaurantMode = false;
  bool _saving = false;
  bool _syncingEnergy = false;

  /// The user picked a basis (per-dose / per-100) by hand; the
  /// supplement-entry default must not override that choice on paste.
  bool _basisTouchedByUser = false;

  /// Last clipboard text this screen pasted into the box, so the
  /// merged paste-and-parse button can tell a fresh clipboard from
  /// text the user edited in the box by hand.
  String? _lastClipboardText;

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
      _fillFromNutriments(meal.nutriments);
      // Plain water with missing macros: they are 0, not unknown, so
      // prefill 0 instead of leaving the add button locked.
      if (looksLikeWater(meal.name, meal.brands)) {
        _fillMissingRequiredWithZero();
        _unit = 'ml';
      }
    }
    _kcalController.addListener(() => _syncEnergy(fromKcal: true));
    _kjController.addListener(() => _syncEnergy(fromKcal: false));
    for (final id in _gramMacroFieldLabels.keys) {
      _fields[id]?.addListener(_refreshPlausibility);
    }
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

  static String _trimNumber(double value) =>
      double.parse(value.toStringAsFixed(3)).toStringOrEmpty();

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
    _estimatedIds = {...?n.estimatedNutrientIds};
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
      _servingGrams = parsed.servingGrams;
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
      // Parsed values win; fields the paste did not mention keep what
      // the form already holds (supplementing must not wipe data).
      final merged = parsed.toNutriments(base: _effectiveInitial?.nutriments);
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
      if (looksLikeWater(_nameController.text, _brandsController.text)) {
        _fillMissingRequiredWithZero();
      }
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

  /// The single paste-and-parse action: clipboard content is pasted
  /// and parsed automatically; with an empty clipboard the text
  /// already in the box is parsed. Text the user edited in the box
  /// by hand (differs from what this screen last pasted) is parsed
  /// as-is instead of being overwritten by a stale clipboard.
  Future<void> _pasteAndParse() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final clipboardText = data?.text ?? '';
    if (!mounted) return;
    final boxText = _pasteController.text;
    final boxEditedByHand =
        boxText.trim().isNotEmpty && boxText != _lastClipboardText;
    if (clipboardText.trim().isNotEmpty && !boxEditedByHand) {
      _lastClipboardText = clipboardText;
      _pasteController.text = clipboardText;
      _applyParsed(parseNutritionLabelPaste(clipboardText));
    } else if (boxText.trim().isNotEmpty) {
      _applyParsed(parseNutritionLabelPaste(boxText));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('剪贴板和输入框都是空的：先复制 OCR 文本/JSON，或在上方框里粘贴')),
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
        : (initial != null &&
                  initial.source == MealSourceEntity.custom &&
                  !(initial.code?.startsWith('library:') ?? false)
              ? initial.code
              : IdGenerator.getUniqueID());
    final base = initial?.nutriments ?? MealNutrimentsEntity.empty();
    // Catalog values from the grouped form; blank keeps the base
    // value (supplementing never wipes), required four fall back to
    // an explicit 0 so nothing stays locked as "missing".
    final values = nutrientValuesFromEntity(base);
    final formValues = readNutrientControllers(
      _fields,
      excludeIds: const {'energy'},
    );
    for (final entry in formValues.entries) {
      if (entry.value != null) values[entry.key] = entry.value;
    }
    values['energy'] = _number(_kcalController) ?? base.energyKcal100 ?? 0;
    for (final id in const ['carbohydrates', 'fat', 'protein']) {
      values[id] ??= 0;
    }
    // Per-tablet dose: the form shows per-tablet amounts and quantity
    // 1 must mean 1 tablet, so stored per-100 values are x100 and the
    // serving is 1 entry unit. The confirmation banner says so.
    if (_perDose) {
      values.updateAll((_, v) => v == null ? null : v * 100);
    }
    final name = _nameController.text.trim();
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
          : (_servingGrams?.toString() ?? initial?.mealQuantity),
      mealUnit: _unit,
      servingQuantity: _perDose
          ? 1
          : (_servingGrams ?? initial?.servingQuantity),
      servingUnit: _unit,
      servingSize: _perDose
          ? '1片'
          : (_estimated && _servingGrams != null
                ? '整盘约${_servingGrams!.toStringAsFixed(0)}g（估算）'
                : initial?.servingSize),
      nutriments: nutrimentsFromNutrientValues(
        values,
        base: base,
        estimatedIds: _estimatedIds,
      ),
      source: MealSourceEntity.custom,
      localImagePath: initial?.localImagePath,
      detailed: true,
    );
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请填写产品名称')));
      return;
    }
    final barcode = _barcodeController.text.trim();
    if (barcode.isNotEmpty && !isBarcodeFormatValid(barcode)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('条码应为 6–20 位字母或数字，或留空')));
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
        }
      } catch (_) {
        // No custom-meal store registered (tests): save as new.
      }
    }
    var meal = _buildMeal();
    if (widget.fillOnly) {
      Navigator.of(context).pop(meal);
      return;
    }
    setState(() => _saving = true);
    try {
      // Supplementing an existing food saves a new own entry beside
      // the original (GY 2026-12-22 23:21), any entry path.
      meal = await locator<EditMealBloc>().saveCustomMeal(
        meal,
        previous: _effectiveInitial,
        asNewEntry: _effectiveInitial != null,
      );
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('保存失败，请重试')));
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
        title: Text(_isSupplement ? '补充营养信息' : '拍照粘贴营养标签'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(Dimens.spacing16),
        children: [
          if (_isSupplement) ...[
            Text(
              '数据库缺少这个产品的部分营养数据。在下方补齐（没有的填 0，'
              '水类已默认 0），保存后存为自定义食物，下次扫同一条码优先用这一版。',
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
                      '以下数值可改；能量、碳水、脂肪、蛋白质留空将按 0 保存，不会锁死添加。'
                : '以下数值可改；能量、碳水、脂肪、蛋白质留空将按 0 保存，不会锁死添加。',
          ),
          const SizedBox(height: Dimens.spacing16),
          _textField(_nameController, '产品名称', identifier: 'paste-label-name'),
          const SizedBox(height: Dimens.spacing12),
          _textField(_brandsController, '品牌（可空）'),
          const SizedBox(height: Dimens.spacing12),
          _textField(
            _barcodeController,
            '条码（可空，支持字母，填了下次扫码优先用这一版）',
            keyboardType: TextInputType.text,
            identifier: 'paste-label-barcode',
          ),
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
                  '餐厅模式估算：全部数值为估算'
                  '${_servingGrams == null ? '' : '，整盘约 ${_servingGrams!.toStringAsFixed(0)}g'}。'
                  '请确认实际份量（吃了多少克）后再保存入账，名称已标【估算】。',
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
          const Text(
            '方式一（免费、本机 OCR；快捷指令仅用于标签 OCR，餐厅模式不用）：\n'
            'iOS 快捷指令（一次性建好）：\n'
            '1. 打开「快捷指令」App → 右上角「+」新建；\n'
            '2. 添加动作「拍照」（或「选择照片」）；\n'
            '3. 添加动作「从图像中提取文本」；\n'
            '4. 添加动作「拷贝到剪贴板」，保存并命名（如「营养标签OCR」）；\n'
            '5. 运行时对准营养成分表拍照，文字在本机识别并复制；\n'
            '6. 回到本页点下方「粘贴并解析」。\n'
            '安卓（Google Lens / 相册识别）：\n'
            '1. 打开 Google Lens（或在相册打开标签照片 →「Lens / 识别文字」）；\n'
            '2. 对准/选中营养成分表区域，点「文字」；\n'
            '3. 全选识别出的文字 →「复制」；\n'
            '4. 回到本页点下方「粘贴并解析」。',
          ),
          const SizedBox(height: Dimens.spacing8),
          Text(
            '方式二（AI 读标签）：\n'
            '1. 在下方选一个 AI，点「复制给 $_provider 的提示词」；\n'
            '2. 打开该 AI，粘贴提示词并上传营养标签照片；\n'
            '3. 复制它返回的 JSON；\n'
            '4. 回到本页点「粘贴并解析」，核对下方表单后保存。\n'
            '本 app 内不上传照片、不调用 AI；照片只发给你自己选的 AI'
            '（方式二），或只在本机识别（方式一）。',
          ),
        ] else ...[
          Text(
            '餐厅模式（整盘估算）步骤：\n'
            '1. 拍照：整盘入镜，带参照物（筷子/手/餐盘直径），尽量俯拍；\n'
            '2. 在下方选一个 AI，点「复制餐厅模式提示词给 $_provider」；\n'
            '3. 打开该 AI，上传整盘照片并粘贴提示词，发送；\n'
            '4. 复制 AI 返回的 JSON；\n'
            '5. 回到本页点「粘贴并解析」，数值填入下方表单；\n'
            '6. 确认份量：核对整盘克重和你实际吃的克数，改好后再保存入账'
            '（全部数值为估算）。\n'
            '注意：快捷指令仅用于标签 OCR，餐厅模式不用快捷指令；'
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
              hintText: _restaurantMode
                  ? 'AI 返回的 JSON 会从剪贴板自动粘贴到这里，也可手动粘贴'
                  : 'OCR 文本 / AI 返回的 JSON 会从剪贴板自动粘贴到这里，也可手动粘贴',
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
            label: const Text('粘贴并解析（有剪贴板内容自动粘贴，否则解析框内文本）'),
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
