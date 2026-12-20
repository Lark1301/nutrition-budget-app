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

  /// Per-100 nutrient fields other than energy, keyed by field id.
  final Map<String, TextEditingController> _fields = {
    for (final id in _fieldDefs.keys) id: TextEditingController(),
  };

  static const _fieldDefs = <String, String>{
    'carbohydrates': '碳水化合物 (g)',
    'sugars': '糖 (g)',
    'fat': '脂肪 (g)',
    'saturatedFat': '饱和脂肪 (g)',
    'fiber': '膳食纤维 (g)',
    'protein': '蛋白质 (g)',
    'salt': '盐 (g)',
    'sodiumMg': '钠 (mg)',
    'transFat': '反式脂肪 (g)',
    'cholesterolMg': '胆固醇 (mg)',
    'potassiumMg': '钾 (mg)',
    'calciumMg': '钙 (mg)',
    'magnesiumMg': '镁 (mg)',
    'phosphorusMg': '磷 (mg)',
    'ironMg': '铁 (mg)',
    'zincMg': '锌 (mg)',
    'vitaminCMg': '维生素C (mg)',
    'vitaminDUg': '维生素D (µg)',
    'dryResidueMg': '干残渣 (mg)',
    'bicarbonateMg': '碳酸氢盐 (mg)',
    'chlorideMg': '氯化物 (mg)',
  };

  static const _coreFields = [
    'carbohydrates',
    'sugars',
    'fat',
    'saturatedFat',
    'fiber',
    'protein',
    'salt',
  ];

  String _provider = nutritionLabelAiProviders.first;
  String _unit = 'g';
  List<String> _warnings = const [];
  bool _parsed = false;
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
    for (final controller in _fields.values) {
      controller.dispose();
    }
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
    _fields['carbohydrates']!.text = _fieldText(n.carbohydrates100);
    _fields['sugars']!.text = _fieldText(n.sugars100);
    _fields['fat']!.text = _fieldText(n.fat100);
    _fields['saturatedFat']!.text = _fieldText(n.saturatedFat100);
    _fields['fiber']!.text = _fieldText(n.fiber100);
    _fields['protein']!.text = _fieldText(n.proteins100);
    _fields['salt']!.text = _fieldText(n.salt100);
    _fields['sodiumMg']!.text = _fieldText(n.sodium100);
    _fields['transFat']!.text = _fieldText(n.transFat100);
    _fields['cholesterolMg']!.text = _fieldText(n.cholesterol100);
    _fields['potassiumMg']!.text = _fieldText(n.potassium100);
    _fields['calciumMg']!.text = _fieldText(n.calcium100);
    _fields['magnesiumMg']!.text = _fieldText(n.magnesium100);
    _fields['phosphorusMg']!.text = _fieldText(n.phosphorus100);
    _fields['ironMg']!.text = _fieldText(n.iron100);
    _fields['zincMg']!.text = _fieldText(n.zinc100);
    _fields['vitaminCMg']!.text = _fieldText(n.vitaminC100);
    _fields['vitaminDUg']!.text = _fieldText(n.vitaminD100);
    _fields['dryResidueMg']!.text = _fieldText(n.dryResidue100);
    _fields['bicarbonateMg']!.text = _fieldText(n.bicarbonate100);
    _fields['chlorideMg']!.text = _fieldText(n.chloride100);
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
      ClipboardData(text: nutritionLabelAiPrompt(_provider)),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '提示词已复制。去 $_provider 粘贴提示词并上传营养标签照片，'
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
    // Required four: a blank field keeps the existing value when
    // there is one (never clears a custom food's data), otherwise it
    // is an explicit 0 — the user is confirming this form, so nothing
    // stays locked as "missing".
    double required(double? value, double? baseValue) =>
        value ?? baseValue ?? 0;
    final salt = _number(_fields['salt']!) ?? base.salt100;
    var sodium = _number(_fields['sodiumMg']!) ?? base.sodium100;
    sodium ??= salt == null ? null : salt * 400;
    return MealEntity(
      code: code,
      name: _nameController.text.trim(),
      brands: _brandsController.text.trim().isEmpty
          ? initial?.brands
          : _brandsController.text.trim(),
      thumbnailImageUrl: initial?.thumbnailImageUrl,
      mainImageUrl: initial?.mainImageUrl,
      url: initial?.url,
      mealQuantity: initial?.mealQuantity,
      mealUnit: _unit,
      servingQuantity: initial?.servingQuantity,
      servingUnit: _unit,
      servingSize: initial?.servingSize,
      nutriments: MealNutrimentsEntity(
        energyKcal100: required(_number(_kcalController), base.energyKcal100),
        carbohydrates100: required(
          _number(_fields['carbohydrates']!),
          base.carbohydrates100,
        ),
        fat100: required(_number(_fields['fat']!), base.fat100),
        proteins100: required(_number(_fields['protein']!), base.proteins100),
        sugars100: _number(_fields['sugars']!) ?? base.sugars100,
        saturatedFat100:
            _number(_fields['saturatedFat']!) ?? base.saturatedFat100,
        fiber100: _number(_fields['fiber']!) ?? base.fiber100,
        monounsaturatedFat100: base.monounsaturatedFat100,
        polyunsaturatedFat100: base.polyunsaturatedFat100,
        transFat100: _number(_fields['transFat']!) ?? base.transFat100,
        cholesterol100:
            _number(_fields['cholesterolMg']!) ?? base.cholesterol100,
        sodium100: sodium,
        salt100: salt ?? (sodium == null ? null : sodium * 2.5 / 1000),
        potassium100: _number(_fields['potassiumMg']!) ?? base.potassium100,
        magnesium100: _number(_fields['magnesiumMg']!) ?? base.magnesium100,
        calcium100: _number(_fields['calciumMg']!) ?? base.calcium100,
        iron100: _number(_fields['ironMg']!) ?? base.iron100,
        zinc100: _number(_fields['zincMg']!) ?? base.zinc100,
        phosphorus100: _number(_fields['phosphorusMg']!) ?? base.phosphorus100,
        vitaminA100: base.vitaminA100,
        vitaminC100: _number(_fields['vitaminCMg']!) ?? base.vitaminC100,
        vitaminD100: _number(_fields['vitaminDUg']!) ?? base.vitaminD100,
        vitaminB6100: base.vitaminB6100,
        vitaminB12100: base.vitaminB12100,
        niacin100: base.niacin100,
        dryResidue100: _number(_fields['dryResidueMg']!) ?? base.dryResidue100,
        bicarbonate100:
            _number(_fields['bicarbonateMg']!) ?? base.bicarbonate100,
        chloride100: _number(_fields['chlorideMg']!) ?? base.chloride100,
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
          for (final id in _coreFields) ...[
            const SizedBox(height: Dimens.spacing12),
            _numberField(_fields[id]!, _fieldDefs[id]!),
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
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text('更多营养素'),
            children: [
              for (final id in _fieldDefs.keys.where(
                (id) => !_coreFields.contains(id),
              )) ...[
                _numberField(_fields[id]!, _fieldDefs[id]!),
                const SizedBox(height: Dimens.spacing12),
              ],
            ],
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
          '方式二（AI）：选一个 AI，复制固定提示词，去该 AI 里粘贴提示词并上传标签照片，'
          '把它返回的 JSON 粘回本页。本 app 不调用 AI、不上传照片。',
        ),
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
            label: Text('复制给 $_provider 的提示词'),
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
