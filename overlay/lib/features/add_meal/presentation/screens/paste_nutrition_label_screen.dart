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
  double? _servingGrams;

  /// Paste mode: nutrition label vs restaurant whole-plate estimate.
  bool _restaurantMode = false;
  bool _saving = false;
  bool _syncingEnergy = false;

  bool get _isSupplement => widget.initialMeal != null;

  /// The meal this form edits. Normally [PasteNutritionLabelScreen.initialMeal],
  /// but when supplementing a database product whose barcode already
  /// has a custom version, that custom version becomes the base — so
  /// saving can never overwrite or clear the user's existing custom
  /// food (or any records logged from it) with database values.
  MealEntity? _effectiveInitial;

  @override
  void initState() {
    super.initState();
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

  void _syncEnergy({required bool fromKcal}) {
    if (_syncingEnergy) return;
    _syncingEnergy = true;
    try {
      if (fromKcal) {
        final kcal = double.tryParse(_kcalController.text.replaceAll(',', '.'));
        _kjController.text = kcal == null
            ? ''
            : _trimNumber(UnitCalc.kcalToKj(kcal));
      } else {
        final kj = double.tryParse(_kjController.text.replaceAll(',', '.'));
        _kcalController.text = kj == null
            ? ''
            : _trimNumber(UnitCalc.kjToKcal(kj));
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
    _kjController.text = n.energyKcal100 == null
        ? ''
        : _trimNumber(UnitCalc.kcalToKj(n.energyKcal100!));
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
      _perDose = parsed.perDose;
      _doseLabel = parsed.doseLabel;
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
      if (looksLikeWater(_nameController.text, _brandsController.text)) {
        _fillMissingRequiredWithZero();
      }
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

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text ?? '';
    if (!mounted) return;
    if (text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('剪贴板是空的')));
      return;
    }
    _pasteController.text = text;
    _applyParsed(parseNutritionLabelPaste(text));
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
                    '（带筷子/手等参照物），再把返回的 JSON 粘回本页'
              : '提示词已复制。去 $_provider 粘贴提示词并上传营养标签照片，'
                    '再把返回的 JSON 粘回本页',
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
      nutriments: nutrimentsFromNutrientValues(values, base: base),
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
      ).showSnackBar(const SnackBar(content: Text('条码应为 8–14 位数字，或留空')));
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
            '确认（每 100$_unit）',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: Dimens.spacing8),
          const Text('以下数值可改；能量、碳水、脂肪、蛋白质留空将按 0 保存，不会锁死添加。'),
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
          const SizedBox(height: Dimens.spacing12),
          Semantics(
            identifier: 'paste-label-unit',
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'g', label: Text('每 100g')),
                ButtonSegment(value: 'ml', label: Text('每 100ml')),
              ],
              selected: {_unit},
              onSelectionChanged: (selection) =>
                  setState(() => _unit = selection.first),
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
          const Text('kcal 与 kJ 自动换算（1 kcal = 4.184 kJ），填任意一个即可。'),
          if (_perDose) ...[
            const SizedBox(height: Dimens.spacing12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(Dimens.spacing12),
                child: Text(
                  '每片剂量（${_doseLabel ?? '每片'}）：下方数值是每片含量，'
                  '已按 1片 = 1录入单位处理。保存后添加时数量填片数'
                  '（1 = 1片，2 = 2片）。',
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
            helperText: _perDose ? '每片含量' : '每 100$_unit',
          ),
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
        const SizedBox(height: Dimens.spacing8),
        const Text(
          '方式一（免费、本机）：iPhone「快捷指令」新建一条：拍照（或选择照片）→ '
          '「从图像中提取文本」→「拷贝到剪贴板」。运行它拍营养标签，文字在本机识别、'
          '不上传、不收费；回到本页点「从剪贴板粘贴并解析」。',
        ),
        const SizedBox(height: Dimens.spacing8),
        const Text(
          '方式二（AI）：选一个 AI，复制固定提示词，去该 AI 里粘贴提示词并上传照片，'
          '把它返回的 JSON 粘回本页。本 app 不调用 AI、不上传照片。',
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
        if (_restaurantMode) ...[
          const SizedBox(height: Dimens.spacing8),
          const Text(
            '拍整盘并带参照物（筷子/手/餐盘直径），AI 拆食材估克重并给区间，'
            '全部标估算；解析后请确认实际份量（吃了多少克）再入账。',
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
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: '粘贴快捷指令 OCR 文本，或 AI 返回的 JSON',
            ),
          ),
        ),
        const SizedBox(height: Dimens.spacing12),
        Row(
          children: [
            Expanded(
              child: Semantics(
                identifier: 'paste-label-parse',
                child: FilledButton.icon(
                  onPressed: () => _applyParsed(
                    parseNutritionLabelPaste(_pasteController.text),
                  ),
                  icon: const Icon(Icons.auto_fix_high_rounded),
                  label: const Text('解析并填入表单'),
                ),
              ),
            ),
            const SizedBox(width: Dimens.spacing12),
            Expanded(
              child: Semantics(
                identifier: 'paste-label-clipboard',
                child: OutlinedButton.icon(
                  onPressed: _pasteFromClipboard,
                  icon: const Icon(Icons.content_paste_rounded),
                  label: const Text('从剪贴板粘贴并解析'),
                ),
              ),
            ),
          ],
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
