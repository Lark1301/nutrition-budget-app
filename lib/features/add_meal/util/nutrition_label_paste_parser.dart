import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/util/vitamin_e_iu.dart';

/// Parsing of a pasted nutrition label: either the JSON an external AI
/// returned for a label photo, or plain label text pasted as-is
/// (tolerated as a fallback when the AI reply is not clean JSON).
/// Everything is normalised
/// to per-100 g / per-100 ml, which is what [MealNutrimentsEntity] stores.
///
/// The parser is deliberately tolerant: code fences around JSON, nested
/// `per100`/`nutriments` objects, decimal commas, Spanish label words
/// (energía/grasas/hidratos/proteínas/sal…), English and Chinese labels,
/// `key: value` / `key=value` lines, and energy given only in kJ.

/// AI assistants the user can pick in the paste-label screen. The app
/// never calls them itself: the user sends the label photo plus
/// [nutritionLabelAiPrompt] in that assistant and pastes the JSON back.
const nutritionLabelAiProviders = <String>[
  'Gemini',
  'Claude',
  'Grok',
  'DeepSeek',
  '豆包',
  'ChatGPT',
  'Luces',
];

/// Display name for an AI provider chip/snackbar (row27 tail): the
/// stored/selected value stays the provider's own name; only its
/// rendering localises — 豆包 reads Doubao outside Chinese.
String nutritionLabelAiProviderLabel(String provider, Locale locale) =>
    provider == '豆包'
    ? uiText(locale, zh: '豆包', hant: '豆包', es: 'Doubao', en: 'Doubao')
    : provider;

/// Fixed prompt copied for the chosen AI. Asks for JSON only, per-100
/// values, null instead of guesses.
String nutritionLabelAiPrompt(String provider) =>
    '请读取我接下来发的这张食品营养标签照片，只输出一个 JSON 对象，不要任何解释文字、不要 Markdown 代码块。'
    '所有营养数值换算成每 100g（液体为每 100ml）的含量；标签上写明的数值是实测。标签没有但可按该食物典型成分估算的指标（如牛奶的钾、B2、B12），填估算值并把字段名列入 estimatedNutrients 数组声明为估算；无法估算或看不清的填 null，不要把估算冒充标签实测。'
    'JSON 字段固定为：{"name":"产品名","brand":"品牌","barcode":"条码或null","unit":"g或ml",'
    '"per100":{"energyKcal":能量千卡,"energyKj":能量千焦,"fat":脂肪g,"saturatedFat":饱和脂肪g,'
    '"transFat":反式脂肪g,"carbohydrates":碳水化合物g,"sugars":糖g,"fiber":膳食纤维g,'
    '"protein":蛋白质g,"salt":盐g,"sodiumMg":钠mg,"potassiumMg":钾mg,"calciumMg":钙mg,'
    '"magnesiumMg":镁mg,"phosphorusMg":磷mg,"ironMg":铁mg,"zincMg":锌mg,'
    '"cholesterolMg":胆固醇mg,"vitaminCMg":维生素C mg,"vitaminDUg":维生素D µg,"dryResidueMg":干残渣mg,"bicarbonateMg":碳酸氢盐mg,"chlorideMg":氯化物mg},'
    '"estimatedNutrients":["估算字段名，如potassiumMg","vitaminB2"]}。矿泉水标签若为mg/L，先除以10换算成每100ml再填。'
    '数值只写数字，不要带单位。补剂标签若为每片/每粒剂量，数值按每片填并加字段"perDose":true、"doseLabel":"每片"；'
    '维生素K1/K2、D2/D3分开填入per100的vitaminK1Ug、vitaminK2Ug、vitaminD2Ug、vitaminD3Ug（µg），'
    '标签写明添加糖/游离糖时分别填入per100的extra对象addedSugars/freeSugars（g，不要互相冒充）；其他维生素/矿物质按budget id填入per100的extra对象，如{"vitaminB1":1.1,"iodine":150}，单位用该营养素常用单位（维生素B1/B2 mg、B12/K/D µg、碘/硒 µg、其余矿物质 mg）。';

/// Restaurant-mode prompt: photograph the whole plate with a reference
/// object, split it into ingredients with gram ranges, mark every
/// number as an estimate. The reply keeps the same JSON shape as the
/// label prompt (plus items/servingGrams/estimated) so the same parser
/// and confirmation form handle it; the user confirms the portion
/// before anything is logged.
String restaurantMealAiPrompt(String provider) =>
    '请看我接下来发的这张餐厅整盘菜照片。照片里请以筷子/手/餐盘直径等参照物估算份量；'
    '把整盘拆成食材逐项估克重，每项给克重区间（gramsRange，如[80,120]）和中位克重（grams），'
    '全部数值都是估算，不要装作精确。只输出一个 JSON 对象，不要解释文字、不要 Markdown 代码块，estimatedNutrients 数组列出全部填了数值的字段名声明为估算，字段固定为：'
    '{"name":"【估算】菜名","estimated":true,"servingGrams":整盘总克重中位估计,'
    '"items":[{"name":"食材名","grams":中位克重,"gramsRange":[下限,上限],'
    '"per100":{"energyKcal":每100g能量,"fat":脂肪g,"carbohydrates":碳水g,"protein":蛋白质g,"fiber":纤维g,"salt":盐g}}],'
    '"per100":{"energyKcal":整盘每100g能量,"fat":脂肪g,"saturatedFat":饱和脂肪g,"carbohydrates":碳水g,'
    '"sugars":糖g,"fiber":纤维g,"protein":蛋白质g,"salt":盐g,"sodiumMg":钠mg}}。'
    '看不清的字段填 null，不要编造精确值；我会在录入前弹窗确认实际份量（吃了多少克）再入账，估算份量不会自动填入。';

/// Portion-estimate prompt (step 2 of the label flow, same method as
/// the restaurant plate): the user sends a food photo plus this prompt
/// to an AI they chose, copies the JSON back, and the app parses it
/// into an [AiPortionEstimate]. The estimate is only ever shown in a
/// confirmation dialog — never auto-filled into the portion field.
String portionEstimateAiPrompt(
  String provider, {
  String? foodName,
  String unit = 'g',
}) =>
    '请看我接下来发的这张食物照片'
    '${foodName == null || foodName.trim().isEmpty ? '' : '（食物是「${foodName.trim()}」）'}'
    '，以筷子/手/餐盘直径/包装大小等参照物，估算我实际要吃的这一份份量。'
    '这是估算，不要装作精确。只输出一个 JSON 对象，不要解释文字、不要 Markdown 代码块，字段固定为：'
    '{"estimated":true,"portionGrams":单值估计,"portionRangeGrams":[下限,上限],"unit":"$unit"}。'
    'portionGrams 只写数字（单位 $unit，不要带单位文字）；看不清就把区间放宽，不要编造精确值。'
    '我会在录入前弹窗确认实际份量再入账，估算不会自动填入。';

/// An AI portion estimate parsed from a pasted reply: one suggested
/// value plus an optional reference range and, for a whole plate, the
/// per-item breakdown lines. It carries no authority by itself — the
/// UI shows it in a dialog and only a user-confirmed (or hand-typed)
/// value ever reaches the portion field, where it counts as the
/// user's own reported amount.
class AiPortionEstimate {
  /// Suggested single value in g (or ml for liquids), null when the
  /// paste carried no usable number.
  final double? grams;
  final double? rangeLow;
  final double? rangeHigh;

  /// 'g' or 'ml' when the reply said which, else null.
  final String? unit;

  /// Whole-plate breakdown lines ("米饭 约200g（180–220g）"), empty
  /// for a single-food estimate.
  final List<String> itemLines;

  const AiPortionEstimate({
    this.grams,
    this.rangeLow,
    this.rangeHigh,
    this.unit,
    this.itemLines = const [],
  });

  bool get hasValue => grams != null;

  /// One-tap "agree and fill" is only offered inside this range;
  /// outside it the dialog asks for a hand-typed value instead.
  bool get inPlausibleRange =>
      grams != null &&
      grams! >= 1 &&
      grams! <= 3000 &&
      (rangeLow == null || grams! >= rangeLow!) &&
      (rangeHigh == null || grams! <= rangeHigh!);
}

/// Parse a pasted portion-estimate reply. Accepts the JSON shape from
/// [portionEstimateAiPrompt], the restaurant shape (servingGrams /
/// items with grams + gramsRange), and a bare "约250g" / "200–300g"
/// text fallback. Never throws.
AiPortionEstimate parseAiPortionEstimate(
  String input, {
  Locale locale = const Locale('zh'),
}) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) return const AiPortionEstimate();
  final flat = _tryExtractJson(trimmed);
  if (flat == null) {
    final range = RegExp(
      r'(\d+(?:[.,]\d+)?)\s*[-–~～]\s*(\d+(?:[.,]\d+)?)\s*(g|ml|克|毫升)',
      caseSensitive: false,
    ).firstMatch(trimmed);
    if (range != null) {
      final low = _toDouble(range.group(1));
      final high = _toDouble(range.group(2));
      return AiPortionEstimate(
        grams: (low != null && high != null) ? (low + high) / 2 : null,
        rangeLow: low,
        rangeHigh: high,
        unit: _portionUnit(range.group(3)),
      );
    }
    final single = RegExp(
      r'(\d+(?:[.,]\d+)?)\s*(g|ml|克|毫升)',
      caseSensitive: false,
    ).firstMatch(trimmed);
    if (single != null) {
      return AiPortionEstimate(
        grams: _toDouble(single.group(1)),
        unit: _portionUnit(single.group(2)),
      );
    }
    return const AiPortionEstimate();
  }
  double? grams;
  String? gramsKey;
  for (final key in const [
    'portionGrams',
    'servingGrams',
    'totalGrams',
    'grams',
    'portion',
    'amountGrams',
    '份量克重',
    '估算克重',
    '克重',
    '份量',
  ]) {
    grams = _toDouble(flat[_normKey(key)]);
    if (grams != null) {
      gramsKey = key;
      break;
    }
  }
  var (rangeLow, rangeHigh, rangeFromItems) = _portionRangeFromFlat(flat);
  final itemLines = _portionItemLines(flat, locale);
  // A servingGrams synthesised from items by _tryExtractJson is
  // already grams (marked there); an explicit one rides in the
  // declared unit.
  var gramsFromItems =
      gramsKey == 'servingGrams' &&
      flat['__synthesizedservinggrams'] == true;
  if (grams == null && itemLines.isNotEmpty) {
    // Items-only reply: the plate total is the sum of the items, and
    // the reference range is the sum of the item ranges.
    var total = 0.0;
    var low = 0.0;
    var high = 0.0;
    var sawRange = false;
    for (final item in _portionItems(flat)) {
      final itemGrams = _toDouble(item['grams']);
      if (itemGrams == null || itemGrams <= 0) continue;
      total += itemGrams;
      final (itemLow, itemHigh) = _portionRangeValue(item['gramsRange']);
      if (itemLow != null && itemHigh != null) {
        sawRange = true;
        low += itemLow;
        high += itemHigh;
      } else {
        low += itemGrams;
        high += itemGrams;
      }
    }
    if (total > 0) {
      grams = total;
      gramsFromItems = true;
      if (sawRange && rangeLow == null) {
        rangeLow = low;
        rangeHigh = high;
        rangeFromItems = true;
      }
    }
  }
  final unitRaw = flat[_normKey('unit')]?.toString();
  final factor = _portionUnitFactor(unitRaw);
  // fix26.63: item grams are already grams — a declared kg/l/oz
  // unit scales the explicit serving/range only, never the
  // items-synthesised total (250 g of items must not become
  // 250 kg under unit:"kg").
  final gramsFactor = gramsFromItems ? 1.0 : factor;
  final rangeFactor = rangeFromItems ? 1.0 : factor;
  return AiPortionEstimate(
    grams: grams == null ? null : grams * gramsFactor,
    rangeLow: rangeLow == null ? null : rangeLow * rangeFactor,
    rangeHigh: rangeHigh == null ? null : rangeHigh * rangeFactor,
    unit: _portionUnit(unitRaw),
    itemLines: itemLines,
  );
}

double _portionUnitFactor(String? raw) {
  final unit = raw?.trim().toLowerCase();
  if (unit == 'kg' || unit == 'l' || unit == '升' || unit == '公斤') return 1000;
  if (unit == 'oz' || unit == '盎司') return 28.349523125;
  return 1;
}

String? _portionUnit(String? raw) {
  final unit = raw?.trim().toLowerCase();
  if (unit == null || unit.isEmpty) return null;
  if (unit == 'ml' || unit == 'l' || unit == '毫升' || unit == '升') return 'ml';
  if (unit == 'g' ||
      unit == '克' ||
      unit == 'kg' ||
      unit == '公斤' ||
      unit == 'oz' ||
      unit == '盎司')
    return 'g';
  return null;
}

/// [low, high] from a range value: a two-element list or a
/// "200-300" string; (null, null) when absent or unusable.
(double?, double?) _portionRangeValue(Object? raw) {
  double? low;
  double? high;
  if (raw is List && raw.length >= 2) {
    low = _toDouble(raw[0]);
    high = _toDouble(raw[1]);
  } else if (raw is String) {
    final match = RegExp(
      r'(\d+(?:[.,]\d+)?)\s*[-–~～]\s*(\d+(?:[.,]\d+)?)',
    ).firstMatch(raw);
    if (match != null) {
      low = _toDouble(match.group(1));
      high = _toDouble(match.group(2));
    }
  }
  if (low == null || high == null || low <= 0 || high <= 0) {
    return (null, null);
  }
  return low <= high ? (low, high) : (high, low);
}

/// Range plus its source: `fromItems` ranges are sums of item
/// grams — already grams, so the portion-unit factor must never
/// scale them (fix26.63); an explicit range rides in the declared
/// unit and scales with it.
(double?, double?, bool) _portionRangeFromFlat(Map<String, Object?> flat) {
  for (final key in const [
    'portionRangeGrams',
    'gramsRange',
    'rangeGrams',
    'portionRange',
    'range',
    '区间',
  ]) {
    final (low, high) = _portionRangeValue(flat[_normKey(key)]);
    if (low != null) return (low, high, false);
  }
  // Items-only plate: reference range is the sum of the item ranges
  // (items without a range contribute their single value to both).
  var low = 0.0;
  var high = 0.0;
  var sawRange = false;
  for (final item in _portionItems(flat)) {
    final grams = _toDouble(item['grams']);
    if (grams == null || grams <= 0) continue;
    final (itemLow, itemHigh) = _portionRangeValue(item['gramsRange']);
    if (itemLow != null && itemHigh != null) {
      sawRange = true;
      low += itemLow;
      high += itemHigh;
    } else {
      low += grams;
      high += grams;
    }
  }
  return sawRange ? (low, high, true) : (null, null, true);
}

List<Map> _portionItems(Map<String, Object?> flat) {
  final raw = flat[_normKey('items')];
  if (raw is! List) return const [];
  return raw.whereType<Map>().toList();
}

/// Display lines for a whole-plate item breakdown, shared by the
/// portion dialog in both the label step-2 and restaurant flows.
List<String> _portionItemLines(Map<String, Object?> flat, Locale locale) {
  final lines = <String>[];
  for (final item in _portionItems(flat)) {
    final grams = _toDouble(item['grams']);
    if (grams == null || grams <= 0) continue;
    final rawName = item['name']?.toString().trim();
    final name = (rawName == null || rawName.isEmpty)
        ? uiText(
            locale,
            zh: '食材',
            hant: '食材',
            es: 'ingrediente',
            en: 'ingredient',
          )
        : rawName;
    final (low, high) = _portionRangeValue(item['gramsRange']);
    final g = grams.toStringAsFixed(0);
    final rangeZh = (low != null && high != null)
        ? '（${low.toStringAsFixed(0)}–${high.toStringAsFixed(0)}g）'
        : '';
    final rangeLatin = (low != null && high != null)
        ? ' (${low.toStringAsFixed(0)}–${high.toStringAsFixed(0)} g)'
        : '';
    lines.add(
      uiText(
        locale,
        zh: '$name 约${g}g$rangeZh',
        hant: '$name 約${g}g$rangeZh',
        es: '$name aprox. $g g$rangeLatin',
        en: '$name approx. $g g$rangeLatin',
      ),
    );
  }
  return lines;
}

/// True for plain water products (Agua Auchan, mineral water, 矿泉水…),
/// whose macros are genuinely 0 even when the database record omits them.
bool looksLikeWater(String? name, [String? brands]) {
  final text = '${name ?? ''} ${brands ?? ''}'.toLowerCase();
  if (text.trim().isEmpty) return false;
  // Flavoured/sparkling-with-sugar drinks are not plain water.
  if (RegExp(
    r'refresco|gaseosa|soda|cola|zumo|jugo|juice|bebida|drink|'
    r'汽水|果汁|饮料|苏打水.*糖',
  ).hasMatch(text)) {
    return false;
  }
  return RegExp(
    r'\bagua\b|\bwater\b|eau min|wasser|矿泉水|纯净水|饮用水|泉水',
  ).hasMatch(text);
}

class ParsedNutritionLabel {
  final String? name;
  final String? brands;
  final String? barcode;

  /// 'g' or 'ml' when the label says which, else null.
  final String? unit;

  /// Energy exactly as printed on the label: each field is null when
  /// the label did not give that unit. The counterpart is never
  /// synthesised here (88 kcal must not turn the printed 371 kJ into a
  /// converted 368.192); conversion happens only for display/storage
  /// when just one unit was given.
  final double? energyKcal100;
  final double? energyKj100;
  final double? carbohydrates100;
  final double? sugars100;
  final double? fat100;
  final double? saturatedFat100;
  final double? transFat100;
  final double? fiber100;
  final double? proteins100;
  final double? salt100;
  final double? sodiumMg100;
  final double? potassiumMg100;
  final double? calciumMg100;
  final double? magnesiumMg100;
  final double? phosphorusMg100;
  final double? ironMg100;
  final double? zincMg100;
  final double? cholesterolMg100;
  final double? vitaminCMg100;
  final double? vitaminDUg100;
  final double? dryResidueMg100;
  final double? bicarbonateMg100;
  final double? chlorideMg100;

  /// Nutrients without a dedicated field above, keyed by budget
  /// nutrientId (vitaminK2, vitaminD3, vitaminB1, iodine…) in canonical
  /// units, same per-100 (or per-dose, see [perDose]) basis as the rest.
  final Map<String, double> extraNutrients100;

  /// True when the label gives a per-tablet/capsule dose (e.g.
  /// "Dose giornaliera: 1 Compressa") instead of per-100 values. The
  /// numbers are then per 1 tablet = 1 entry unit; the confirmation
  /// screen labels this and converts on save.
  final bool perDose;
  final String? doseLabel;

  /// Restaurant-mode estimate: every number is an estimate and the
  /// portion must be confirmed before logging.
  final bool estimated;

  /// Budget nutrientIds declared estimated (user/AI), e.g. milk
  /// potassium the label never printed. These values must not be
  /// counted as measured.
  final Set<String> estimatedNutrientIds;

  /// Estimated total grams of the serving/plate, when known. This is
  /// an AI estimate only: the UI must show it in the confirmation
  /// dialog and never auto-fill the portion field from it.
  final double? servingGrams;

  /// Reference range for [servingGrams], when the reply gave one.
  final double? servingRangeLow;
  final double? servingRangeHigh;
  final double? drainedNetGrams;
  final double? drainedGrams;

  /// Whole-plate item breakdown lines for the confirmation dialog.
  final List<String> portionItemLines;

  /// Human-readable notes (scaling applied, fields not found…).
  final List<String> warnings;

  const ParsedNutritionLabel({
    this.name,
    this.brands,
    this.barcode,
    this.unit,
    this.energyKcal100,
    this.energyKj100,
    this.carbohydrates100,
    this.sugars100,
    this.fat100,
    this.saturatedFat100,
    this.transFat100,
    this.fiber100,
    this.proteins100,
    this.salt100,
    this.sodiumMg100,
    this.potassiumMg100,
    this.calciumMg100,
    this.magnesiumMg100,
    this.phosphorusMg100,
    this.ironMg100,
    this.zincMg100,
    this.cholesterolMg100,
    this.vitaminCMg100,
    this.vitaminDUg100,
    this.dryResidueMg100,
    this.bicarbonateMg100,
    this.chlorideMg100,
    this.extraNutrients100 = const {},
    this.perDose = false,
    this.doseLabel,
    this.estimated = false,
    this.estimatedNutrientIds = const {},
    this.servingGrams,
    this.servingRangeLow,
    this.servingRangeHigh,
    this.drainedNetGrams,
    this.drainedGrams,
    this.portionItemLines = const [],
    this.warnings = const [],
  });

  bool get hasAnyNutrient =>
      energyKcal100 != null ||
      energyKj100 != null ||
      carbohydrates100 != null ||
      fat100 != null ||
      proteins100 != null ||
      sugars100 != null ||
      saturatedFat100 != null ||
      transFat100 != null ||
      fiber100 != null ||
      salt100 != null ||
      sodiumMg100 != null ||
      potassiumMg100 != null ||
      calciumMg100 != null ||
      magnesiumMg100 != null ||
      phosphorusMg100 != null ||
      ironMg100 != null ||
      zincMg100 != null ||
      cholesterolMg100 != null ||
      vitaminCMg100 != null ||
      vitaminDUg100 != null ||
      dryResidueMg100 != null ||
      bicarbonateMg100 != null ||
      chlorideMg100 != null ||
      extraNutrients100.isNotEmpty;

  /// Merge onto [base] (the product being supplemented): parsed values
  /// win, everything else keeps the base value so supplementing never
  /// wipes nutrients the label paste did not mention.
  MealNutrimentsEntity toNutriments({MealNutrimentsEntity? base}) {
    final b = base ?? MealNutrimentsEntity.empty();
    final values = nutrientValuesFromEntity(b);
    void put(String id, double? value) {
      if (value != null) values[id] = value;
    }

    put(
      'energy',
      energyKcal100 ?? (energyKj100 == null ? null : energyKj100! / 4.184),
    );
    put('carbohydrates', carbohydrates100);
    put('fat', fat100);
    put('protein', proteins100);
    put('sugars', sugars100);
    put('saturatedFat', saturatedFat100);
    put('transFat', transFat100);
    put('fibre', fiber100);
    put('salt', salt100);
    put('sodium', sodiumMg100);
    put('potassium', potassiumMg100);
    put('calcium', calciumMg100);
    put('magnesium', magnesiumMg100);
    put('phosphorus', phosphorusMg100);
    put('iron', ironMg100);
    put('zinc', zincMg100);
    put('cholesterol', cholesterolMg100);
    put('vitaminC', vitaminCMg100);
    put('vitaminD', vitaminDUg100);
    put('dryResidue', dryResidueMg100);
    put('bicarbonate', bicarbonateMg100);
    put('chloride', chlorideMg100);
    // Extra nutrients (K2, D2/D3, B1…) override the base by id; legacy
    // ids arriving through the extra map land on their dedicated slots
    // via the catalog mapping.
    for (final entry in extraNutrients100.entries) {
      values[entry.key] = entry.value;
    }
    // A generic vitamin D total that merely restates D2+D3 from the
    // base must not mask a freshly parsed D3 (or vice versa): when the
    // paste gave a split form, drop the inherited generic total so the
    // catalog mapping recomputes it as the split sum.
    if (vitaminDUg100 == null &&
        (extraNutrients100.containsKey('vitaminD2') ||
            extraNutrients100.containsKey('vitaminD3'))) {
      values['vitaminD'] = null;
    }
    // fix26.27: a pasted declared total already contains its
    // D2/D3 split; canonical storage keeps only the unspecified
    // remainder, else judgement (remainder + D2 + D3) would
    // double-count the split. Total <= split: no remainder.
    if (vitaminDUg100 != null) {
      final dSplit =
          (extraNutrients100['vitaminD2'] ?? 0) +
          (extraNutrients100['vitaminD3'] ?? 0);
      if (dSplit > 0) {
        final remainder = vitaminDUg100! - dSplit;
        values['vitaminD'] = remainder > 0 ? remainder : null;
      }
    }
    // Marks: declared estimates from this paste win; a nutrient the
    // paste supplied WITHOUT declaring it estimated is measured
    // again; untouched nutrients keep the base mark.
    final supplied = <String>{
      if (energyKcal100 != null || energyKj100 != null) 'energy',
      if (carbohydrates100 != null) 'carbohydrates',
      if (fat100 != null) 'fat',
      if (proteins100 != null) 'protein',
      if (sugars100 != null) 'sugars',
      if (saturatedFat100 != null) 'saturatedFat',
      if (transFat100 != null) 'transFat',
      if (fiber100 != null) 'fibre',
      if (salt100 != null) 'salt',
      if (sodiumMg100 != null) 'sodium',
      if (potassiumMg100 != null) 'potassium',
      if (calciumMg100 != null) 'calcium',
      if (magnesiumMg100 != null) 'magnesium',
      if (phosphorusMg100 != null) 'phosphorus',
      if (ironMg100 != null) 'iron',
      if (zincMg100 != null) 'zinc',
      if (cholesterolMg100 != null) 'cholesterol',
      if (vitaminCMg100 != null) 'vitaminC',
      if (vitaminDUg100 != null) 'vitaminD',
      if (dryResidueMg100 != null) 'dryResidue',
      if (bicarbonateMg100 != null) 'bicarbonate',
      if (chlorideMg100 != null) 'chloride',
      ...extraNutrients100.keys,
    };
    final marks = <String>{...?b.estimatedNutrientIds, ...estimatedNutrientIds}
      ..removeWhere(
        (id) => supplied.contains(id) && !estimatedNutrientIds.contains(id),
      );
    // fix26.2: LOD markers from this paste (cadmium:"<1") must
    // ride explicitly — the form-global default stripped them,
    // so the confirmation form showed bare 1 and saved measured.
    // Base markers survive for nutrients this paste did not supply.
    final lodIds = <String>{
      for (final k in extraNutrients100.keys)
        if (k.startsWith('lod:')) k.substring(4),
      for (final k in (b.extraNutrients100?.keys ?? const <String>[]))
        if (k.startsWith('lod:') &&
            !extraNutrients100.containsKey(k.substring(4)))
          k.substring(4),
    };
    final lodOpenIds = <String>{
      for (final k in extraNutrients100.keys)
        if (k.startsWith('lodOpen:')) k.substring(8),
      for (final k in (b.extraNutrients100?.keys ?? const <String>[]))
        if (k.startsWith('lodOpen:') &&
            !extraNutrients100.containsKey(k.substring(8)))
          k.substring(8),
    };
    return nutrimentsFromNutrientValues(
      values,
      base: b,
      estimatedIds: marks,
      lodIds: lodIds,
      lodOpenIds: lodOpenIds,
      // A freshly pasted salt/sodium pair needs its own choice
      // (P1-01): an old basis chosen for different printed values
      // must not silently decide the new pair. '' clears it; the
      // form notice / save dialog then prompts. A paste that
      // mentions neither twin keeps the base choice.
      saltSodiumBasis: (salt100 != null || sodiumMg100 != null) ? '' : null,
    );
  }
}

/// Parse pasted label text/JSON. Never throws; an unrecognisable paste
/// returns a label with no nutrients and a warning saying so.
/// Vitamin E IU parse context (fix22): entry decides the
/// unknown-form default (food 0.67 / supplement 0.45); [used]
/// records that an IU value was converted so the result can
/// mark vitamin E estimated and note the caliber.
class _VitEIuCtx {
  final bool supplementEntry;
  final Locale locale;
  bool used = false;
  _VitEIuCtx(this.supplementEntry, this.locale);
  String get note {
    final iuNote = vitaminEIuNote(
      locale,
      VitaminEForm.unknown,
      supplementEntry: supplementEntry,
    );
    return uiText(
      locale,
      zh: '维生素E以IU录入：$iuNote，已标估算；标签注明天然/合成时可在表单改形态重算',
      hant: '維生素E以IU錄入：$iuNote，已標估算；標籤註明天然/合成時可在表單改形態重算',
      es: 'Vitamina E en IU: $iuNote, marcada como estimación; si la etiqueta indica natural/sintético, cambia la forma en el formulario para recalcular',
      en: 'Vitamin E entered in IU: $iuNote, marked as estimate; if the label states natural/synthetic, change the form in the form to recalculate',
    );
  }
}

/// [locale] localises the user-facing [ParsedNutritionLabel.warnings]
/// (and portion item lines) only; parsing itself is locale-blind.
/// Defaults to Simplified Chinese so existing callers/tests keep
/// their wording — the paste screen passes the UI locale.
ParsedNutritionLabel parseNutritionLabelPaste(
  String input, {
  bool supplementEntry = false,
  Locale locale = const Locale('zh'),
}) {
  final vitE = _VitEIuCtx(supplementEntry, locale);
  final trimmed = input.trim();
  if (trimmed.isEmpty) {
    return ParsedNutritionLabel(
      warnings: [
        uiText(
          locale,
          zh: '粘贴内容为空',
          hant: '貼上內容為空',
          es: 'El contenido pegado está vacío',
          en: 'The pasted content is empty',
        ),
      ],
    );
  }
  final json = _tryExtractJson(trimmed);
  if (json != null) return _parseJsonMap(json, vitE, locale);
  return _parseText(trimmed, vitE, locale);
}

// ---------------------------------------------------------------- JSON

Map<String, Object?>? _tryExtractJson(String input) {
  var text = input
      .replaceAll(RegExp(r'```(?:json)?', caseSensitive: false), '')
      .trim();
  // AI replies sometimes wrap the object in prose; take the outermost
  // {...} or [...] span.
  final start = text.indexOf(RegExp(r'[\{\[]'));
  if (start < 0) return null;
  final end = text.lastIndexOf(RegExp(r'[\}\]]'));
  if (end <= start) return null;
  text = text.substring(start, end + 1);
  Object? decoded;
  try {
    decoded = jsonDecode(text);
  } catch (_) {
    return null;
  }
  if (decoded is List) {
    decoded = decoded.whereType<Map>().firstOrNull;
  }
  if (decoded is! Map) return null;
  // Flatten one level of nesting (per100 / nutriments / product …) so
  // key lookup does not care where the AI put the values.
  final flat = <String, Object?>{};
  void absorb(Map map, {String prefix = ''}) {
    for (final entry in map.entries) {
      final key = entry.key.toString();
      final value = entry.value;
      if (value is Map) {
        // fix26.26: a nested fortifiedAmount(s) object declares the
        // fortified part per nutrient; flattening must keep the
        // parent, or its magnesium collides with (and is dropped
        // behind) the total magnesium (Workers sample 2026-12-29).
        final norm = _normKey(key);
        absorb(
          value,
          prefix:
              const {
                'fortifiedamount',
                'fortifiedamounts',
                'fortified',
              }.contains(norm)
              ? 'fortifiedamount:'
              : prefix,
        );
      } else {
        flat.putIfAbsent('$prefix${_normKey(key)}', () => value);
        flat.putIfAbsent('__orig__$prefix${_normKey(key)}', () => key);
      }
    }
  }

  // Restaurant mode: when the reply only breaks the plate into items
  // (each with grams + per100), synthesise the whole-plate per100 as
  // the gram-weighted mean and the total serving grams, so the rest
  // of the pipeline sees the usual shape. All values stay estimates.
  var synthesizedServingGrams = false;
  if (decoded['per100'] == null && decoded['items'] is List) {
    final items = (decoded['items'] as List).whereType<Map>().toList();
    var totalGrams = 0.0;
    final weighted = <String, double>{};
    for (final item in items) {
      final grams = _toDouble(item['grams']);
      final per100 = item['per100'];
      if (grams == null || grams <= 0 || per100 is! Map) continue;
      totalGrams += grams;
      for (final entry in per100.entries) {
        final value = _toDouble(entry.value);
        if (value == null) continue;
        weighted.update(
          entry.key.toString(),
          (sum) => sum + value * grams,
          ifAbsent: () => value * grams,
        );
      }
    }
    if (totalGrams > 0) {
      decoded['per100'] = {
        for (final entry in weighted.entries)
          entry.key: entry.value / totalGrams,
      };
      // fix26.63: mark the synthesised total — it is already
      // grams, so a declared kg/l/oz unit must not scale it again
      // downstream. An explicit servingGrams keeps riding in the
      // declared unit and is not marked.
      synthesizedServingGrams = !decoded.containsKey('servingGrams');
      decoded.putIfAbsent('servingGrams', () => totalGrams);
      decoded.putIfAbsent('estimated', () => true);
    }
  }

  absorb(decoded);
  if (synthesizedServingGrams) {
    flat['__synthesizedservinggrams'] = true;
  }
  return flat;
}

String _normKey(String key) => key
    .toLowerCase()
    .replaceAll(RegExp(r'[\s_\-./()（）]'), '')
    .replaceAll('á', 'a')
    .replaceAll('é', 'e')
    .replaceAll('í', 'i')
    .replaceAll('ó', 'o')
    .replaceAll('ú', 'u');

/// DFE double-count guard (BUILD-14): when a paste carries both
/// a DFE total (`folateDFE`, as labels print "680 µg DFE") and
/// the synthetic folic-acid part ("400 µg folic acid"), storage
/// must keep only the food part (total - 1.7 x synthetic, floor
/// 0) — the adapter re-adds 1.7 x synthetic for judgement, so
/// storing the total verbatim judged 680 + 680 = 1360. Mutates
/// [extra]; returns a user-facing note when it deducted.
String? _deductFolateDfeTotal(Map<String, double> extra, Locale locale) {
  final total = extra['folateDFE'];
  final synthetic = extra['folicAcidSynthetic'] ?? 0;
  final fortifiedG = extra['folate5MthfFortified'] ?? 0;
  final supplementS = extra['folate5MthfSupplement'] ?? 0;
  if (total == null || synthetic + fortifiedG + supplementS <= 0) {
    return null;
  }
  final food = folateFoodPartFromDfeTotal(
    total,
    synthetic,
    fortified5Mthf: fortifiedG,
    supplement5Mthf: supplementS,
  );
  extra['folateDFE'] = food;
  String fmt(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
  return uiText(
    locale,
    zh: '叶酸DFE总量 ${fmt(total)}µg 与合成叶酸/5-MTHF 并存：已按总量-1.7×(合成+强化5-MTHF+补剂5-MTHF)扣减，食物叶酸存 ${fmt(food)}µg，避免双计；若 ${fmt(total)} 本就是食物叶酸（不含合成），请在表单改回',
    hant: '葉酸DFE總量 ${fmt(total)}µg 與合成葉酸/5-MTHF 並存：已按總量-1.7×(合成+強化5-MTHF+補劑5-MTHF)扣減，食物葉酸存 ${fmt(food)}µg，避免雙計；若 ${fmt(total)} 本就是食物葉酸（不含合成），請在表單改回',
    es: 'Folato DFE total ${fmt(total)} µg junto a ácido fólico sintético/5-MTHF: se descontó total-1.7×(sintético+5-MTHF fortificado+5-MTHF de suplemento) y se guarda folato alimentario ${fmt(food)} µg para no contar doble; si ${fmt(total)} ya era folato alimentario (sin sintético), corrígelo en el formulario',
    en: 'Folate DFE total ${fmt(total)} µg alongside synthetic folic acid/5-MTHF: deducted total-1.7×(synthetic+fortified 5-MTHF+supplement 5-MTHF), storing food folate ${fmt(food)} µg to avoid double counting; if ${fmt(total)} was already food folate (no synthetic), change it back in the form',
  );
}

/// fix26.7: unknown paste keys are named, never silently dropped.
List<String> _unknownJsonKeys(Map<String, Object?> flat) {
  final known = <String>{
    for (final k in const [
      'name',
      'productName',
      'product_name',
      'nombre',
      '名称',
      '产品名',
      'brand',
      'brands',
      'marca',
      '品牌',
      'barcode',
      'ean',
      'code',
      'codigo',
      '条码',
      '条形码',
      'unit',
      'unidad',
      '单位',
      'per100',
      'nutriments',
      'extra',
      'items',
      'energyKj',
      'energiaKj',
      'kj',
      'energy_kj_100g',
      '千焦',
      'energyKcal',
      'energiaKcal',
      'kcal',
      'calories',
      'energy_kcal_100g',
      '热量',
      '能量千卡',
      'energy',
      'energia',
      'valorEnergetico',
      '能量',
      'carbohydrates',
      'carbs',
      'hidratos',
      'hidratosDeCarbono',
      'carbohydrates_100g',
      '碳水',
      '碳水化合物',
      'sugars',
      'sugar',
      'azucares',
      'sugars_100g',
      '糖',
      'fat',
      'grasas',
      'fat_100g',
      '脂肪',
      'saturatedFat',
      'grasasSaturadas',
      'saturated',
      'saturated-fat_100g',
      '饱和脂肪',
      'transFat',
      'grasasTrans',
      '反式脂肪',
      'fiber',
      'fibre',
      'fibra',
      'fibraAlimentaria',
      'fiber_100g',
      '膳食纤维',
      '纤维',
      'protein',
      'proteins',
      'proteinas',
      'proteins_100g',
      '蛋白质',
      '蛋白',
      'salt',
      'sal',
      'salt_100g',
      '盐',
      'sodiumMg',
      'sodium',
      'sodio',
      '钠',
      'potassiumMg',
      'potassium',
      'potasio',
      '钾',
      'calciumMg',
      'calcium',
      'calcio',
      '钙',
      'magnesiumMg',
      'magnesium',
      'magnesio',
      '镁',
      'phosphorusMg',
      'phosphorus',
      'fosforo',
      '磷',
      'ironMg',
      'iron',
      'hierro',
      '铁',
      'zincMg',
      'zinc',
      'cinc',
      '锌',
      'cholesterolMg',
      'cholesterol',
      'colesterol',
      '胆固醇',
      'vitaminCMg',
      'vitaminC',
      'vitaminaC',
      '维生素C',
      'vitaminDUg',
      'vitaminD',
      'vitaminaD',
      '维生素D',
      'dryResidueMg',
      'dryResidue',
      'residuoSeco',
      '干残渣',
      'bicarbonateMg',
      'bicarbonate',
      'bicarbonatos',
      '碳酸氢盐',
      'chlorideMg',
      'chloride',
      'cloruros',
      '氯化物',
      'estimated',
      'estimatedNutrients',
      'estimatedNutrientIds',
      'estimatedFields',
      'perDose',
      'perTablet',
      'doseLabel',
      'dose',
      '每片剂量',
      'portionGrams',
      'servingGrams',
      'totalGrams',
      'grams',
      '整盘克重',
      'portion',
      'amountGrams',
      '份量克重',
      '估算克重',
      '克重',
      '份量',
      'portionRangeGrams',
      'gramsRange',
      'rangeGrams',
      'portionRange',
      'range',
      '区间',
      'gramsRange',
      '净含量',
      '净含量g',
      'netWeight',
      'net_weight',
      'netWeightG',
      'net_weight_g',
      'net',
      'pesoNeto',
      'peso neto',
      'pesoNetoG',
      'drainedNetGrams',
      'totalWeight',
      'packageWeight',
      '沥干重',
      '沥干重量',
      '沥干重g',
      'drainedWeight',
      'drained_weight',
      'drainedWeightG',
      'drained_weight_g',
      'drained',
      'pesoEscurrido',
      'peso escurrido',
      'pesoEscurridoG',
      'drainedGrams',
      'drainedRatio',
      'drainedBasis',
    ])
      _normKey(k),
    ..._jsonExtraKeys.keys,
    for (final d in nutrientFieldCatalog) _normKey(d.id),
  };
  bool isKnown(String key) {
    if (known.contains(key)) return true;
    for (final suffix in const ['mcg', 'mg', 'ug', 'g']) {
      if (key.length > suffix.length &&
          key.endsWith(suffix) &&
          known.contains(key.substring(0, key.length - suffix.length))) {
        return true;
      }
    }
    return key.startsWith('fortified');
  }

  return [
    for (final key in flat.keys)
      if (!key.startsWith('__orig__') && !isKnown(key))
        (flat['__orig__$key']?.toString() ?? key),
  ];
}

ParsedNutritionLabel _parseJsonMap(
  Map<String, Object?> flat,
  _VitEIuCtx vitE,
  Locale locale,
) {
  // [nutrientId] is the catalog id whose canonical unit a string
  // value's unit suffix converts to ("calciumMg": "0.12 g" is
  // 120 mg, not 0.12 mg). Without it the bare number is taken as-is
  // (energy, serving grams).
  double? num(List<String> keys, [String? nutrientId]) {
    for (final key in keys) {
      final value = flat[_normKey(key)];
      final parsed = nutrientId == null
          ? _toDouble(value)
          : _valueWithUnit(value, nutrientId, vitE);
      if (parsed != null) return parsed;
    }
    return null;
  }

  String? str(List<String> keys) {
    for (final key in keys) {
      final value = flat[_normKey(key)];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return null;
  }

  final unitRaw = str(['unit', 'unidad', '单位'])?.toLowerCase();
  final barcodeRaw = str(['barcode', 'ean', 'code', 'codigo', '条码', '条形码']);
  final kj = num(['energyKj', 'energiaKj', 'kj', 'energy_kj_100g', '千焦']);
  var kcal = num([
    'energyKcal',
    'energiaKcal',
    'kcal',
    'calories',
    'energy_kcal_100g',
    '热量',
    '能量千卡',
  ]);
  // A bare "energy"/"energia" is kcal unless implausibly large, in which
  // case the AI almost certainly meant kJ.
  final bareEnergy = num(['energy', 'energia', 'valorEnergetico', '能量']);
  double? kjOut = kj;
  if (kcal == null && bareEnergy != null) {
    if (bareEnergy > 1000 && kjOut == null) {
      kjOut = bareEnergy;
    } else {
      kcal = bareEnergy;
    }
  }
  // Keep label values only: no synthesised counterpart (see
  // [ParsedNutritionLabel.energyKcal100]).

  final carbohydrates = num([
    'carbohydrates',
    'carbs',
    'hidratos',
    'hidratosDeCarbono',
    'carbohydrates_100g',
    '碳水',
    '碳水化合物',
  ], 'carbohydrates');
  final sugars = num([
    'sugars',
    'sugar',
    'azucares',
    'sugars_100g',
    '糖',
  ], 'sugars');
  final fat = num(['fat', 'grasas', 'fat_100g', '脂肪'], 'fat');
  final saturatedFat = num([
    'saturatedFat',
    'grasasSaturadas',
    'saturated',
    'saturated-fat_100g',
    '饱和脂肪',
  ], 'saturatedFat');
  final transFat = num(['transFat', 'grasasTrans', '反式脂肪'], 'transFat');
  final fiber = num([
    'fiber',
    'fibre',
    'fibra',
    'fibraAlimentaria',
    'fiber_100g',
    '膳食纤维',
    '纤维',
  ], 'fibre');
  final protein = num([
    'protein',
    'proteins',
    'proteinas',
    'proteins_100g',
    '蛋白质',
    '蛋白',
  ], 'protein');
  final salt = num(['salt', 'sal', 'salt_100g', '盐'], 'salt');
  final sodiumMg = num(['sodiumMg', 'sodium', 'sodio', '钠'], 'sodium');
  final extra = _extraFromJson(flat, vitE);
  final folateDeductionNote = _deductFolateDfeTotal(extra, locale);
  final estimatedAll =
      _truthy(flat[_normKey('estimated')]) ||
      (str(['name', 'productName', '名称'])?.contains('估算') ?? false);
  final declaredEstimated = _estimatedIdsFromJson(flat);
  final drainedNet = num([
    '净含量',
    '净含量g',
    'netWeight',
    'net_weight',
    'netWeightG',
    'net_weight_g',
    'net',
    'pesoNeto',
    'peso neto',
    'pesoNetoG',
    'drainedNetGrams',
    'totalWeight',
    'packageWeight',
  ]);
  final drained = num([
    '沥干重',
    '沥干重量',
    '沥干重g',
    'drainedWeight',
    'drained_weight',
    'drainedWeightG',
    'drained_weight_g',
    'drained',
    'pesoEscurrido',
    'peso escurrido',
    'pesoEscurridoG',
    'drainedGrams',
  ]);
  final unknownKeys = _unknownJsonKeys(flat);
  // fix26.79 (Orion row1): a dose unit in `unit` （粒/comprimido…)
  // or a doseLabel alone also declares the per-dose basis;
  // without the explicit flag it used to drop to per-100g.
  final doseUnitRaw = unitRaw?.trim();
  final doseLabelRaw = str(['doseLabel', 'dose', '每片剂量']);
  final perDose =
      _truthy(flat[_normKey('perDose')]) ||
      _truthy(flat[_normKey('perTablet')]) ||
      const {
        '粒',
        '颗',
        '顆',
        '片',
        '份',
        '胶囊',
        'tablet',
        'capsule',
        'comprimido',
        'cápsula',
        'capsula',
        'softgel',
        // fix26.80: generic dose unit declared in `unit` itself.
        'unidad',
        'unit',
        '单位',
        '單位',
      }.contains(doseUnitRaw) ||
      // fix26.81: counted unit phrase in `unit` itself
      // ("1 unidad", "por 1 unidad"); count 1 only — a JSON
      // count above 1 is not folded here (see audit).
      (doseUnitRaw != null &&
          RegExp(
            r'^(?:(?:por|cada|per|each)\s+)?(?:1(?:[.,]0+)?|una?|one)\s+'
            r'(?:unidad(?:es)?|units?|comprimidos?|cápsulas?|capsulas?|'
            r'tablets?|capsules?|softgels?|片|粒|颗|顆|份|胶囊|膠囊|单位|單位)$',
          ).hasMatch(doseUnitRaw)) ||
      (doseLabelRaw != null &&
          RegExp(
            r'每\s*(片|粒|颗|顆|份|胶囊|膠囊|单位|單位)|comprimido|cápsula|capsula|tablet|capsule|softgel|(?:por|cada)\s+unidad(?:es)?\b|(?:per|each)\s+units?\b|\bunidad\b|\bunit\b',
          ).hasMatch(doseLabelRaw.toLowerCase()));

  // fix26.63 (main-frame kg): an explicit serving/range rides in
  // the declared unit — unit:"kg" with servingGrams 0.25 is 250 g,
  // not 0.25 g with the unit dropped. Scale by the same portion
  // factor the portion-estimate path uses, and report the base
  // unit through _portionUnit. The items-synthesised total/range
  // are already grams and are marked/skipped, never re-scaled.
  final portionFactor = _portionUnitFactor(unitRaw);
  double? servingRaw;
  String? servingKey;
  for (final key in const [
    'portionGrams',
    'servingGrams',
    'totalGrams',
    'grams',
    '整盘克重',
  ]) {
    servingRaw = num([key]);
    if (servingRaw != null) {
      servingKey = key;
      break;
    }
  }
  final servingFromItems =
      servingKey == 'servingGrams' &&
      flat['__synthesizedservinggrams'] == true;
  final servingGrams = servingRaw == null
      ? null
      : servingRaw * (servingFromItems ? 1.0 : portionFactor);
  final (rangeLowRaw, rangeHighRaw, rangeFromItems) =
      _portionRangeFromFlat(flat);
  final rangeFactor = rangeFromItems ? 1.0 : portionFactor;

  return ParsedNutritionLabel(
    name: str(['name', 'productName', 'product_name', 'nombre', '名称', '产品名']),
    brands: str(['brand', 'brands', 'marca', '品牌']),
    barcode: barcodeRaw?.replaceAll(RegExp(r'\D'), ''),
    unit: _portionUnit(unitRaw),
    energyKcal100: kcal,
    energyKj100: kjOut,
    carbohydrates100: carbohydrates,
    sugars100: sugars,
    fat100: fat,
    saturatedFat100: saturatedFat,
    transFat100: transFat,
    fiber100: fiber,
    proteins100: protein,
    salt100: salt,
    sodiumMg100: sodiumMg,
    potassiumMg100: num([
      'potassiumMg',
      'potassium',
      'potasio',
      '钾',
    ], 'potassium'),
    calciumMg100: num(['calciumMg', 'calcium', 'calcio', '钙'], 'calcium'),
    magnesiumMg100: num([
      'magnesiumMg',
      'magnesium',
      'magnesio',
      '镁',
    ], 'magnesium'),
    phosphorusMg100: num([
      'phosphorusMg',
      'phosphorus',
      'fosforo',
      '磷',
    ], 'phosphorus'),
    ironMg100: num(['ironMg', 'iron', 'hierro', '铁'], 'iron'),
    zincMg100: num(['zincMg', 'zinc', 'cinc', '锌'], 'zinc'),
    cholesterolMg100: num([
      'cholesterolMg',
      'cholesterol',
      'colesterol',
      '胆固醇',
    ], 'cholesterol'),
    vitaminCMg100: num([
      'vitaminCMg',
      'vitaminC',
      'vitaminaC',
      '维生素C',
    ], 'vitaminC'),
    vitaminDUg100: num([
      'vitaminDUg',
      'vitaminD',
      'vitaminaD',
      '维生素D',
    ], 'vitaminD'),
    dryResidueMg100: num([
      'dryResidueMg',
      'dryResidue',
      'residuoSeco',
      '干残渣',
    ], 'dryResidue'),
    bicarbonateMg100: num([
      'bicarbonateMg',
      'bicarbonate',
      'bicarbonatos',
      '碳酸氢盐',
    ], 'bicarbonate'),
    chlorideMg100: num([
      'chlorideMg',
      'chloride',
      'cloruros',
      '氯化物',
    ], 'chloride'),
    extraNutrients100: extra,
    perDose: perDose,
    doseLabel:
        _canonicalDoseLabel(doseLabelRaw) ??
        (perDose ? _canonicalDoseLabel(doseUnitRaw) ?? '每片' : null),
    estimated: estimatedAll,
    estimatedNutrientIds: {
      ...(estimatedAll && declaredEstimated.isEmpty
          ? _allPresentNutrientIds(flat, extra)
          : declaredEstimated),
      if (vitE.used) 'vitaminE',
    },
    servingGrams: servingGrams,
    servingRangeLow: rangeLowRaw == null ? null : rangeLowRaw * rangeFactor,
    servingRangeHigh: rangeHighRaw == null
        ? null
        : rangeHighRaw * rangeFactor,
    drainedNetGrams: drainedNet,
    drainedGrams: drained,
    portionItemLines: _portionItemLines(flat, locale),
    warnings: [
      if (vitE.used) vitE.note,
      ?folateDeductionNote,
      ?_saltSodiumConflictWarning(salt, sodiumMg, locale),
      if (perDose)
        uiText(
          locale,
          zh: '每片剂量：数值按1片=1录入单位录入，请在确认页核对',
          hant: '每片劑量：數值按1片=1錄入單位錄入，請在確認頁核對',
          es: 'Dosis por comprimido: valores por 1 comprimido = 1 unidad de registro; compruébalo en la confirmación',
          en: 'Per-tablet dose: values are per 1 tablet = 1 entry unit; check on the confirmation page',
        ),
      if (_truthy(flat[_normKey('estimated')]))
        uiText(
          locale,
          zh: '餐厅模式估算：全部营养数值为估算；份量经弹窗确认或手动填入后再保存',
          hant: '餐廳模式估算：全部營養數值為估算；份量經彈窗確認或手動填入後再儲存',
          es: 'Estimación de restaurante: todos los valores son estimaciones; confirma la porción en el diálogo o escríbela a mano antes de guardar',
          en: 'Restaurant-mode estimate: all nutrient values are estimates; confirm the portion in the dialog or type it by hand before saving',
        ),
      if (unknownKeys.isNotEmpty)
        uiText(
          locale,
          zh: '未识别字段（已忽略，请核对）：${unknownKeys.join('、')}',
          hant: '未識別欄位（已忽略，請核對）：${unknownKeys.join('、')}',
          es: 'Campos no reconocidos (ignorados, revísalos): ${unknownKeys.join(', ')}',
          en: 'Unrecognised fields (ignored, please check): ${unknownKeys.join(', ')}',
        ),
      ..._plausibilityWarnings({
        'carbohydrates': carbohydrates,
        'sugars': sugars,
        'fat': fat,
        'saturatedFat': saturatedFat,
        'transFat': transFat,
        'fiber': fiber,
        'protein': protein,
        'salt': salt,
        'alcohol': extra['alcohol'],
        'addedSugars': extra['addedSugars'],
      'freeSugars': extra['freeSugars'],
      }, perDose: perDose, locale: locale),
    ],
  );
}

/// Gram-valued macros (plus alcohol) that can never exceed 100 g in
/// 100 g/ml of food. A value above that is a misread (the
/// classic sample read 906 g); flag it loudly so the confirmation
/// screen blocks saving until the user checks the label. Per-dose
/// (per-tablet) values are exempt: their basis is not per-100.
String _gramMacroLabel(Locale locale, String id) => switch (id) {
  'carbohydrates' => uiText(
    locale,
    zh: '碳水化合物',
    hant: '碳水化合物',
    es: 'carbohidratos',
    en: 'carbohydrates',
  ),
  'sugars' => uiText(locale, zh: '糖', hant: '糖', es: 'azúcar', en: 'sugar'),
  'addedSugars' => uiText(
    locale,
    zh: '添加糖',
    hant: '添加糖',
    es: 'azúcar añadido',
    en: 'added sugar',
  ),
  'freeSugars' => uiText(
    locale,
    zh: '游离糖',
    hant: '遊離糖',
    es: 'azúcares libres',
    en: 'free sugars',
  ),
  'fat' => uiText(locale, zh: '脂肪', hant: '脂肪', es: 'grasa', en: 'fat'),
  'saturatedFat' => uiText(
    locale,
    zh: '饱和脂肪',
    hant: '飽和脂肪',
    es: 'grasa saturada',
    en: 'saturated fat',
  ),
  'transFat' => uiText(
    locale,
    zh: '反式脂肪',
    hant: '反式脂肪',
    es: 'grasa trans',
    en: 'trans fat',
  ),
  'fiber' => uiText(locale, zh: '膳食纤维', hant: '膳食纖維', es: 'fibra', en: 'fibre'),
  'protein' => uiText(
    locale,
    zh: '蛋白质',
    hant: '蛋白質',
    es: 'proteína',
    en: 'protein',
  ),
  'salt' => uiText(locale, zh: '盐', hant: '鹽', es: 'sal', en: 'salt'),
  'alcohol' => uiText(
    locale,
    zh: '酒精',
    hant: '酒精',
    es: 'alcohol',
    en: 'alcohol',
  ),
  _ => id,
};

/// P1-01: a pasted label whose salt and sodium disagree beyond
/// rounding. Both printed values are kept; the confirmation form
/// prompts the user to verify and choose which one counts.
String? _saltSodiumConflictWarning(
  double? saltG,
  double? sodiumMg,
  Locale locale,
) {
  if (!SaltSodium.hasConflict(sodiumMg: sodiumMg, saltG: saltG)) {
    return null;
  }
  String fmt(double v) =>
      v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
  final saltText = fmt(saltG!);
  final fromSalt = fmt(SaltSodium.sodiumMgFromSaltG(saltG));
  final sodiumText = fmt(sodiumMg!);
  return uiText(
    locale,
    zh: '⚠ 盐与钠不一致：盐 ${saltText}g≈钠 ${fromSalt}mg，标签钠 ${sodiumText}mg。请核对标签，并在表单里选按盐还是按钠计（两个原值都保留，只算一个）',
    hant: '⚠ 鹽與鈉不一致：鹽 ${saltText}g≈鈉 ${fromSalt}mg，標籤鈉 ${sodiumText}mg。請核對標籤，並在表單裡選按鹽還是按鈉計（兩個原值都保留，只算一個）',
    es: '⚠ Sal y sodio no coinciden: sal ${saltText}g ≈ sodio ${fromSalt}mg, sodio en etiqueta ${sodiumText}mg. Revisa la etiqueta y elige en el formulario si cuenta la sal o el sodio (se guardan ambos valores, cuenta uno)',
    en: '⚠ Salt and sodium disagree: salt ${saltText}g ≈ sodium ${fromSalt}mg, label sodium ${sodiumText}mg. Check the label and choose in the form whether salt or sodium counts (both originals are kept, only one counts)',
  );
}

List<String> _plausibilityWarnings(
  Map<String, double?> gramValues, {
  required bool perDose,
  required Locale locale,
}) {
  if (perDose) return const [];
  final warnings = <String>[];
  for (final entry in gramValues.entries) {
    final value = entry.value;
    if (value == null || value <= 100) continue;
    final label = _gramMacroLabel(locale, entry.key);
    final shown = value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toString();
    warnings.add(
      uiText(
        locale,
        zh: '⚠ 合理性拦截：$label ${shown}g 超过每100g/ml的上限100g，请核对标签/识别结果（改到≤100g后才能保存）',
        hant: '⚠ 合理性攔截：$label ${shown}g 超過每100g/ml的上限100g，請核對標籤/識別結果（改到≤100g後才能儲存）',
        es: '⚠ Control de plausibilidad: $label ${shown}g supera el máximo de 100 g por 100 g/ml; revisa la etiqueta o el reconocimiento (corrige a ≤100 g para poder guardar)',
        en: '⚠ Plausibility block: $label ${shown}g exceeds the 100 g per 100 g/ml maximum; check the label/recognition (fix to ≤100 g before saving)',
      ),
    );
  }
  return warnings;
}

bool _truthy(Object? value) =>
    value == true ||
    (value is String &&
        ['true', 'yes', '是', '1'].contains(value.toLowerCase()));

/// JSON keys (normalised) that carry a catalog nutrient without a
/// dedicated [ParsedNutritionLabel] field, or a split form of one.
const _jsonExtraKeys = <String, String>{
  'vitamink1': 'vitaminK1',
  'vitamink1ug': 'vitaminK1',
  'k1': 'vitaminK1',
  'vitamink2': 'vitaminK2',
  'vitamink2ug': 'vitaminK2',
  'k2': 'vitaminK2',
  'menaquinone': 'vitaminK2',
  'menachinone': 'vitaminK2',
  'vitamind': 'vitaminD',
  'vitamindug': 'vitaminD',
  'vitamind2': 'vitaminD2',
  'vitamind2ug': 'vitaminD2',
  'd2': 'vitaminD2',
  'ergocalciferol': 'vitaminD2',
  'vitamind3': 'vitaminD3',
  'vitamind3ug': 'vitaminD3',
  'd3': 'vitaminD3',
  'cholecalciferol': 'vitaminD3',
  'colecalciferolo': 'vitaminD3',
  'vitaminb1': 'vitaminB1',
  'thiamine': 'vitaminB1',
  'tiamina': 'vitaminB1',
  'vitaminb2': 'vitaminB2',
  'riboflavin': 'vitaminB2',
  'vitaminb6': 'vitaminB6',
  'pyridoxine': 'vitaminB6',
  'vitaminb12': 'vitaminB12',
  'vitaminb12ug': 'vitaminB12',
  'vitamine': 'vitaminE',
  'tocopherol': 'vitaminE',
  'vitamina': 'vitaminAPreformed',
  'retinol': 'vitaminAPreformed',
  'folate': 'folateDFE',
  'folatedfe': 'folateDFE',
  'folicacid': 'folicAcidSynthetic',
  // fix26.79 (Orion row13): JSON keys in zh/hant/es were dropped
  // with an unrecognised-field warning while the same words in
  // pasted text mapped. Same semantics as the text aliases:
  // 叶酸 = synthetic folic acid, 叶酸盐/folato = DFE total.
  '叶酸': 'folicAcidSynthetic',
  '葉酸': 'folicAcidSynthetic',
  '合成叶酸': 'folicAcidSynthetic',
  '合成葉酸': 'folicAcidSynthetic',
  'acidofolico': 'folicAcidSynthetic',
  '叶酸盐': 'folateDFE',
  '葉酸鹽': 'folateDFE',
  'folato': 'folateDFE',
  'biotin': 'biotin',
  'pantothenicacid': 'pantothenicAcid',
  'niacin': 'niacinNE',
  'niacina': 'niacinNE',
  '烟酸': 'niacinNE',
  '菸酸': 'niacinNE',
  'nicotinamide': 'nicotinamide',
  'nicotinamida': 'nicotinamide',
  '烟酰胺': 'nicotinamide',
  '菸鹼醯胺': 'nicotinamide',
  'choline': 'choline',
  'caffeine': 'caffeine',
  'caffeinemg': 'caffeine',
  'cafeina': 'caffeine',
  'cafeinmg': 'caffeine',
  '咖啡因': 'caffeine',
  'alcohol': 'alcohol',
  'copper': 'copper',
  'coppermg': 'copper',
  'cobre': 'copper',
  '铜': 'copper',
  'dha': 'dha',
  'dhamg': 'dha',
  'epa': 'epa',
  'epamg': 'epa',
  'betacarotene': 'betaCarotene',
  'betacaroteneug': 'betaCarotene',
  'otherprovitamina': 'otherProvitaminA',
  'otherprovitaminacarotenoids': 'otherProvitaminA',
  'alphacarotene': 'otherProvitaminA',
  'betacryptoxanthin': 'otherProvitaminA',
  '5mthf': 'folate5MthfSupplement',
  '5mthfsupplement': 'folate5MthfSupplement',
  'folate5mthfsupplementug': 'folate5MthfSupplement',
  '5mthffortified': 'folate5MthfFortified',
  'folate5mthffortifiedug': 'folate5MthfFortified',
  'vitaminefreealpha': 'vitaminEFreeAlpha',
  'freealphatocopherol': 'vitaminEFreeAlpha',
  'manganese': 'manganese',
  'molybdenum': 'molybdenum',
  'iodine': 'iodine',
  'selenium': 'selenium',
  'fluoride': 'fluoride',
  'addedsugars': 'addedSugars',
  // fix26.78 (row10): reported free sugars keep their own key;
  // free ⊇ added, never relabelled as addedSugars.
  'freesugars': 'freeSugars',
  'freesugar': 'freeSugars',
  '游离糖': 'freeSugars',
  '遊離糖': 'freeSugars',
  'azucareslibres': 'freeSugars',
  'azucarlibre': 'freeSugars',
  'omega3epadha': 'omega3EpaDha',
  'epadha': 'omega3EpaDha',
  'linoleicacid': 'linoleicAcid',
  'alphalinolenicacid': 'alphaLinolenicAcid',
  'carotenoids': 'carotenoids',
  'water': 'water',
  'monounsaturatedfat': 'monounsaturatedFat',
  'polyunsaturatedfat': 'polyunsaturatedFat',
  'sulfite': 'sulfite',
  'sulfitemg': 'sulfite',
  'sulphite': 'sulfite',
  // fix26.43 (row24): Spanish label spellings were dropped.
  'sulfito': 'sulfite',
  'sulfitos': 'sulfite',
  '亚硫酸盐': 'sulfite',
  'phytate': 'phytate',
  'chromium': 'chromium',
  'nitrite': 'nitrite',
  'nitritemg': 'nitrite',
  'nitrito': 'nitrite',
  'nitritos': 'nitrite',
  'cadmium': 'cadmium',
  'lead': 'lead',
  'methylmercury': 'methylmercury',
  'inorganicarsenic': 'inorganicArsenic',
  'acrylamide': 'acrylamide',
  'waterml': 'water',
};

/// Declared estimated ids from `estimatedNutrients: [...]`
/// (aliases like potassiumMg normalised to budget ids).
Set<String> _estimatedIdsFromJson(Map<String, Object?> flat) {
  final raw =
      flat[_normKey('estimatedNutrients')] ??
      flat[_normKey('estimatedNutrientIds')] ??
      flat[_normKey('estimatedFields')];
  if (raw is List) return normalizeEstimatedNutrientIds(raw);
  if (raw is String) {
    return normalizeEstimatedNutrientIds(raw.split(RegExp(r'[,，、\s]+')));
  }
  return const {};
}

/// Restaurant mode with no explicit list: every supplied nutrient
/// is an estimate.
Set<String> _allPresentNutrientIds(
  Map<String, Object?> flat,
  Map<String, double> extra,
) {
  final ids = <String>{...extra.keys};
  const fieldIds = <String, String>{
    'energyKcal': 'energy',
    'fat': 'fat',
    'saturatedFat': 'saturatedFat',
    'transFat': 'transFat',
    'carbohydrates': 'carbohydrates',
    'sugars': 'sugars',
    'fiber': 'fibre',
    'protein': 'protein',
    'salt': 'salt',
    'sodiumMg': 'sodium',
    'potassiumMg': 'potassium',
    'calciumMg': 'calcium',
    'magnesiumMg': 'magnesium',
    'phosphorusMg': 'phosphorus',
    'ironMg': 'iron',
    'zincMg': 'zinc',
    'cholesterolMg': 'cholesterol',
    'vitaminCMg': 'vitaminC',
    'vitaminDUg': 'vitaminD',
  };
  fieldIds.forEach((key, id) {
    if (_toDouble(flat[_normKey(key)]) != null) ids.add(id);
  });
  return normalizeEstimatedNutrientIds(ids);
}

Map<String, double> _extraFromJson(
  Map<String, Object?> flat,
  _VitEIuCtx vitE, {
  bool includeLegacy = false,
}) {
  final extra = <String, double>{};
  // A nested "extra" object was flattened into the same map by
  // _tryExtractJson, so plain key lookup covers both shapes. Bare
  // catalog ids (vitaminK2, iodine…) are accepted as-is.
  final catalogIds = {
    for (final def in nutrientFieldCatalog) _normKey(def.id): def.id,
  };
  for (final entry in flat.entries) {
    // fix24: AI JSON convention keys carry unit suffixes
    // (caffeineMg, copperMg, seleniumUg...); strip and retry
    // so they are not silently dropped (retest: 咖啡因/铜导入
    // 未解析）. Bare-number values are already canonical.
    var key = entry.key;
    // fix25 independent fortification amount:
    // "fortifiedAmount:magnesium" / "fortifiedMagnesiumMg" declare
    // the fortified part of the total (adapter splits it out).
    String? fortifiedId;
    if (key.startsWith('fortifiedamount:')) {
      fortifiedId = key.substring('fortifiedamount:'.length);
      key = fortifiedId;
    } else if (key.startsWith('fortified') && key.length > 9) {
      final rest = key.substring(9);
      if (_jsonExtraKeys.containsKey(rest) ||
          catalogIds.containsKey(rest) ||
          _jsonExtraKeys.containsKey('${rest}mg')) {
        fortifiedId = rest;
        key = rest;
      }
    }
    if (!_jsonExtraKeys.containsKey(key) && !catalogIds.containsKey(key)) {
      for (final suffix in const ['mcg', 'mg', 'ug', 'g']) {
        if (key.length > suffix.length && key.endsWith(suffix)) {
          final stripped = key.substring(0, key.length - suffix.length);
          if (_jsonExtraKeys.containsKey(stripped) ||
              catalogIds.containsKey(stripped)) {
            key = stripped;
            break;
          }
        }
      }
    }
    final id = _jsonExtraKeys[key] ?? catalogIds[key];
    if (id == null) continue;
    // fix26.25: a fortified-part declaration for a legacy-slot
    // nutrient (magnesium/calcium/iron…) must not be dropped by
    // the legacy skip below — the total rides its dedicated
    // field, the part rides extra['fortifiedAmount:<id>'].
    if (!includeLegacy &&
        fortifiedId == null &&
        legacyNutrientFieldIds.contains(id)) {
      // Split/legacy vitamins still ride the extra map when they have
      // no dedicated parser field (B6/B12/A/niacinNE do have slots on
      // the entity; the catalog mapping routes them there).
      if (!const {
        'vitaminB6',
        'vitaminB12',
        'vitaminAPreformed',
        'niacinNE',
      }.contains(id)) {
        continue;
      }
    }
    final value = _valueWithUnit(entry.value, id, vitE);
    if (value != null) {
      if (fortifiedId != null) {
        extra.putIfAbsent('fortifiedAmount:$id', () => value);
        continue;
      }
      extra.putIfAbsent(id, () => value);
      // fix25: "<X" / "≤X" string values are detection-limit
      // intervals, not plain amounts — carry the interval markers
      // (same keys as form/CSV paths) so import does not silently
      // count the upper bound as a measured amount.
      final raw = entry.value;
      if (raw is String) {
        final t = raw.trim();
        if (t.startsWith('<') || t.startsWith('≤')) {
          extra.putIfAbsent('lod:$id', () => value);
          if (t.startsWith('<')) extra.putIfAbsent('lodOpen:$id', () => 1);
        }
      }
    }
  }
  return extra;
}

/// fix25: shared extra-nutrient extraction for the settings JSON
/// meal importer, which previously read only kcal/macros and
/// silently dropped caffeineMg/copperMg/"<X" etc. (fix24 retest:
/// paste import did not count them on either site, while the
/// add-meal paste parser already handled the aliases). [entry] is
/// one decoded JSON object; nested maps (per100/nutrients/extra)
/// are flattened like the paste path. Values are returned as
/// given (canonical units); the caller scales portion totals to
/// per-100. LOD markers ride along as lod:/lodOpen: keys.
Map<String, double> extraNutrientsFromJsonEntry(Map<dynamic, dynamic> entry) {
  final flat = <String, Object?>{};
  void absorb(Map<dynamic, dynamic> map, {String prefix = ''}) {
    for (final e in map.entries) {
      final value = e.value;
      if (value is Map) {
        final norm = _normKey(e.key.toString());
        absorb(
          value,
          prefix:
              const {
                'fortifiedamount',
                'fortifiedamounts',
                'fortified',
              }.contains(norm)
              ? 'fortifiedamount:'
              : prefix,
        );
      } else {
        flat.putIfAbsent('$prefix${_normKey(e.key.toString())}', () => value);
      }
    }
  }

  absorb(entry);
  // includeLegacy: the importer has no dedicated-field parser of
  // its own, so sodiumMg/potassiumMg/... must come through here
  // and be routed to entity slots by the caller.
  return _extraFromJson(flat, _VitEIuCtx(false, const Locale('zh')), includeLegacy: true);
}

/// Unit spellings accepted after a number, longest first so `mg`
/// never reads as `g` and `ml` never truncates the number before it.
/// Shared by the JSON-string, supplement-scan and text-field paths.
const _unitAlternation =
    r'毫克|微克|毫升|千克|公斤|克|升|µg|μg|mcg|ug|mg|kg|ml|cl|dl|iu|ui|grams?|gramos?|gr|g|l';

/// Normalise a unit spelling to one token: g / mg / µg / kg /
/// ml / cl / dl / l / iu. Null for absent/unknown (already canonical).
String? _normaliseUnit(String? unit) => switch (unit?.toLowerCase()) {
  'g' || 'gr' || 'gram' || 'grams' || 'gramo' || 'gramos' || '克' => 'g',
  'mg' || '毫克' => 'mg',
  'µg' || 'μg' || 'mcg' || 'ug' || '微克' => 'µg',
  'kg' || '千克' || '公斤' => 'kg',
  'ml' || '毫升' => 'ml',
  'cl' => 'cl',
  'dl' => 'dl',
  'l' || '升' => 'l',
  'iu' || 'ui' => 'iu',
  _ => null,
};

/// A JSON value that may carry its unit ("200 µg", "2000 IU", "0.2 mg",
/// "0.12 g" for a mg field) converted to the nutrient's canonical
/// unit. Bare numbers are already canonical.
double? _valueWithUnit(Object? raw, String nutrientId, _VitEIuCtx vitE) {
  if (raw is num) return raw.toDouble();
  if (raw is! String) return null;
  final lowered = raw.trim().toLowerCase();
  if (lowered.startsWith('trazas') ||
      lowered.startsWith('trace') ||
      lowered == '微量') {
    return 0;
  }
  final match = RegExp(
    '(\\d[\\d.,]*)\\s*($_unitAlternation)?(?![a-zà-ÿ])',
    caseSensitive: false,
  ).firstMatch(raw.trim());
  if (match == null) return null;
  final amount = _parseNumberToken(match.group(1)!);
  if (amount == null) return null;
  return _convertUnit(amount, match.group(2), nutrientId, vitE);
}

/// Convert [amount] given in [unit] to [nutrientId]'s canonical unit.
/// IU factors: vitamin D 40 IU = 1 µg, vitamin A 1 IU = 0.3 µg RE,
/// vitamin E by entry default (food 0.67 / supplement 0.45 mg,
/// estimate caliber, fix22). Volume units convert to the canonical
/// mL (water), or via 1 ml ≈ 1 g for mass-canonical nutrients.
/// Unknown/absent unit = already canonical.
double _convertUnit(
  double amount,
  String? unit,
  String nutrientId,
  _VitEIuCtx vitE,
) {
  final canonical = nutrientFieldCatalog
      .firstWhere((def) => def.id == nutrientId)
      .unit;
  final isMicro = canonical.startsWith('µg');
  final isMg = canonical.startsWith('mg');
  final isGram = canonical == 'g';
  final isMl = canonical == 'mL';
  // Grams represented by [amount] in a mass unit, or null.
  double? grams = switch (_normaliseUnit(unit)) {
    'µg' => amount / 1000000,
    'mg' => amount / 1000,
    'g' => amount,
    'kg' => amount * 1000,
    _ => null,
  };
  final millilitres = switch (_normaliseUnit(unit)) {
    'ml' => amount,
    'cl' => amount * 10,
    'dl' => amount * 100,
    'l' => amount * 1000,
    _ => null,
  };
  // Same unit as canonical: no conversion, and no float round-trip
  // ("锌3.97mg" must stay 3.97, not 3.9700000000000006).
  final normalised = _normaliseUnit(unit);
  if ((normalised == 'mg' && isMg) ||
      (normalised == 'g' && isGram) ||
      (normalised == 'µg' && isMicro) ||
      (normalised == 'ml' && isMl)) {
    return amount;
  }
  // Snap binary float noise from the scaling (0.12 g -> 120 mg).
  double snap(double v) => double.parse(v.toStringAsPrecision(12));
  if (millilitres != null) {
    if (isMl) return snap(millilitres);
    grams = millilitres; // 1 ml ≈ 1 g for label purposes.
  }
  if (grams != null) {
    if (isMicro) return snap(grams * 1000000);
    if (isMg) return snap(grams * 1000);
    if (isGram) return snap(grams);
    if (isMl)
      return snap(grams); // mass given for a volume nutrient: 1 g ≈ 1 ml.
    return amount;
  }
  if (_normaliseUnit(unit) == 'iu') {
    if (nutrientId.startsWith('vitaminD')) return amount / 40;
    if (nutrientId == 'vitaminAPreformed') return amount * 0.3;
    // Beta-carotene IU (supplement label): 1 IU = 0.6 ug
    // beta-carotene; never store the IU number as ug.
    if (nutrientId == 'betaCarotene') return amount * 0.6;
    if (nutrientId == 'vitaminE') {
      vitE.used = true;
      return vitaminEIuToMg(
        amount,
        VitaminEForm.unknown,
        supplementEntry: vitE.supplementEntry,
      );
    }
  }
  return amount;
}

double? _toDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return _parseNumberToken(value);
  return null;
}

/// "12,5" / "1.234,5" / "<0,5" / "12.5 g" → double. "trazas" (trace) → 0.
double? _parseNumberToken(String raw) {
  final text = raw.trim().toLowerCase();
  if (text.isEmpty || text == 'null' || text == '-' || text == '—') {
    return null;
  }
  if (text.startsWith('trazas') || text.startsWith('trace') || text == '微量') {
    return 0;
  }
  final match = RegExp(r'\d[\d.,]*').firstMatch(text);
  if (match == null) return null;
  var token = match.group(0)!;
  // fix26: grouped thousands 1,500 / 1.500 / 1,500,000 are not
  // decimals (sodium 1,500mg was read as 1.5). A leading zero group
  // is never thousands grouping: 0.014 is a decimal (fix26.82,
  // Ciqual trace values such as alpha-linolenic acid 0.014g were
  // read as 14).
  if (RegExp(r'^[1-9]\d{0,2}([.,]\d{3})+$').hasMatch(token)) {
    return double.tryParse(token.replaceAll(RegExp(r'[.,]'), ''));
  }
  if (token.contains(',') && token.contains('.')) {
    // 1.234,5 → thousands dot, decimal comma.
    token = token.replaceAll('.', '').replaceAll(',', '.');
  } else if (token.contains(',')) {
    token = token.replaceAll(',', '.');
  }
  return double.tryParse(token);
}

// ---------------------------------------------------------------- text

/// Label words per field, most specific first. Spanish EU labels first
/// (the common case here), then English, then Chinese.
const _textLabels = <String, List<String>>{
  'saturatedFat': [
    'grasas saturadas',
    'de las cuales saturadas',
    'dos quais saturados',
    'saturadas',
    'saturados',
    'ácidos grasos saturados',
    'acidos grasos saturados',
    'saturated fat',
    'saturates',
    '饱和脂肪',
    '饱和脂肪酸',
  ],
  'transFat': ['grasas trans', 'trans fat', '反式脂肪'],
  'fat': ['grasas', 'grasa', 'lípidos', 'lipidos', 'fat', '脂肪'],
  'sugars': [
    'de los cuales azúcares',
    'de los cuales azucares',
    'dos quais açúcares',
    'dos quais açucares',
    'azúcares',
    'azucares',
    'açúcares',
    'açucares',
    'sugars',
    'sugar',
    '糖',
  ],
  'carbohydrates': [
    'hidratos de carbono',
    'hidratos',
    'carbohydrates',
    'carbohydrate',
    'carbs',
    '碳水化合物',
    '碳水',
  ],
  'fiber': ['fibra alimentaria', 'fibra', 'fibre', 'fiber', '膳食纤维', '纤维'],
  'protein': ['proteínas', 'proteinas', 'proteína', 'protein', '蛋白质', '蛋白'],
  'salt': ['sal', 'salt', '盐', '食盐'],
  'sodiumMg': ['sodio', 'sodium', '钠'],
  'potassiumMg': ['potasio', 'potassium', '钾'],
  'calciumMg': ['calcio', 'calcium', '钙'],
  'magnesiumMg': ['magnesio', 'magnesium', '镁'],
  'phosphorusMg': ['fósforo', 'fosforo', 'phosphorus', '磷'],
  'ironMg': ['hierro', 'iron', '铁'],
  'zincMg': ['cinc', 'zinc', '锌'],
  'cholesterolMg': ['colesterol', 'cholesterol', '胆固醇'],
  'vitaminCMg': ['vitamina c', 'vitamin c', '维生素c', '维c'],
  'dryResidueMg': [
    'residuo seco',
    'residuo',
    'dry residue',
    'total dissolved solids',
    '干残渣',
  ],
  'bicarbonateMg': ['bicarbonatos', 'bicarbonato', 'bicarbonate', '碳酸氢盐'],
  'chlorideMg': ['cloruros', 'cloruro', 'chloride', '氯化物'],
};

// ------------------------------------------------------- supplement scan

/// Multilingual nutrient names for the tolerant supplement scan:
/// budget nutrientId -> aliases (Chinese / English / Spanish /
/// Italian). Longest/most specific forms first; the scan matches whole
/// aliases and pairs each with its nearest number+unit, so a value on
/// the line before or after its name (column shuffle in pasted text) still lands
/// on the right nutrient. This is one generic mechanism, not a patch
/// per label.
const _supplementAliases = <String, List<String>>{
  'dha': ['dha', 'docosahexaenoic'],
  'epa': ['epa', 'eicosapentaenoic'],
  'sulfite': [
    'sulfites',
    'sulfite',
    'sulphites',
    'sulphite',
    '亚硫酸盐',
    'sulfitos',
    'sulfito',
  ],
  'phytate': ['phytate', 'phytic acid', '植酸'],
  'chromium': ['chromium', 'cromo', '铬'],
  'betaCarotene': ['beta-carotene', 'betacarotene', 'β-胡萝卜素', 'β胡萝卜素'],
  'otherProvitaminA': [
    'other provitamin a',
    'alpha-carotene',
    'beta-cryptoxanthin',
    '其他维a原',
    'α-胡萝卜素',
    'β-隐黄质',
  ],
  'nitrite': ['nitrites', 'nitrite', '亚硝酸盐', 'nitritos', 'nitrito'],
  'cadmium': ['cadmium', '镉'],
  'lead': ['lead', '铅'],
  'methylmercury': ['methylmercury', '甲基汞'],
  'inorganicArsenic': ['inorganic arsenic', '无机砷'],
  'acrylamide': ['acrylamide', '丙烯酰胺'],
  'vitaminK2': [
    'vitamina k2',
    'vitamin k2',
    '维生素k2',
    '维k2',
    'menachinone',
    'menaquinone',
    'menaquinona',
    '甲基萘醌',
    'mk-7',
    'mk7',
    'k2',
  ],
  'vitaminK1': [
    'vitamina k1',
    'vitamin k1',
    '维生素k1',
    '维k1',
    'fillochinone',
    'phylloquinone',
    'filoquinona',
    '叶绿醌',
    'k1',
  ],
  'vitaminD3': [
    'vitamina d3',
    'vitamin d3',
    '维生素d3',
    '维d3',
    'colecalciferolo',
    'cholecalciferol',
    'colecalciferol',
    '胆钙化醇',
    'd3',
  ],
  'vitaminD2': [
    'vitamina d2',
    'vitamin d2',
    '维生素d2',
    '维d2',
    'ergocalciferolo',
    'ergocalciferol',
    '麦角钙化醇',
    'd2',
  ],
  'vitaminD': ['vitamina d', 'vitamin d', '维生素d', '维d'],
  'vitaminB1': [
    'vitamina b1',
    'vitamin b1',
    '维生素b1',
    'tiamina',
    'thiamine',
    '硫胺素',
    'b1',
  ],
  'vitaminB2': [
    'vitamina b2',
    'vitamin b2',
    '维生素b2',
    'riboflavina',
    'riboflavin',
    '核黄素',
    'b2',
  ],
  'vitaminB6': [
    'vitamina b6',
    'vitamin b6',
    '维生素b6',
    'piridossina',
    'pyridoxine',
    'piridoxina',
    '吡哆醇',
    'b6',
  ],
  'vitaminB12': [
    'vitamina b12',
    'vitamin b12',
    '维生素b12',
    'cianocobalamina',
    'cyanocobalamin',
    'cobalamina',
    '钴胺素',
    'b12',
  ],
  'vitaminE': [
    'vitamina e',
    'vitamin e',
    '维生素e',
    'tocoferolo',
    'tocopherol',
    'tocoferol',
    '生育酚',
  ],
  'vitaminAPreformed': [
    'vitamina a',
    'vitamin a',
    '维生素a',
    'retinolo',
    'retinol',
    '视黄醇',
  ],
  'vitaminC': [
    'vitamina c',
    'vitamin c',
    '维生素c',
    'acido ascorbico',
    'ácido ascórbico',
    'ascorbic acid',
    '抗坏血酸',
  ],
  'folicAcidSynthetic': ['acido folico', 'ácido fólico', 'folic acid', '叶酸'],
  'folateDFE': ['folato', 'folate', '叶酸盐'],
  'biotin': ['biotina', 'biotin', '生物素', 'vitamina b7', 'vitamin b7'],
  'pantothenicAcid': [
    'acido pantotenico',
    'ácido pantoténico',
    'pantothenic acid',
    '泛酸',
    'vitamina b5',
    'vitamin b5',
  ],
  'nicotinamide': ['nicotinamide', 'nicotinamida', '烟酰胺'],
  'niacinNE': ['niacina', 'niacin', '烟酸', 'vitamina b3', 'vitamin b3'],
  'choline': ['colina', 'choline', '胆碱'],
  'copper': ['rame', 'cobre', 'copper', '铜'],
  // fix26.39 row20: phosphorus rides a dedicated field, but its
  // token must be claimed here too — unclaimed, "磷 800mg DHA
  // 500mg" let DHA steal the 800 (equal distance, unstable sort).
  // Routed back to the dedicated field below, never extra.
  'phosphorus': ['fósforo', 'fosforo', 'phosphorus', '磷'],
  'manganese': ['manganese', 'manganeso', '锰'],
  'molybdenum': ['molibdeno', 'molybdenum', '钼'],
  'iodine': ['iodio', 'yodo', 'iodine', '碘'],
  'selenium': ['selenio', 'selenium', '硒'],
  'fluoride': ['fluoro', 'fluoride', '氟'],
  'caffeine': ['caffeina', 'cafeína', 'caffeine', '咖啡因'],
  // No 'alcohol' here on purpose: the generic nearest-number scan
  // would claim a value for ingredient mentions such as "vinagre de
  // alcohol". Alcohol is read only from a nutrition-table row by
  // [_scanAlcoholRow].
  'omega3EpaDha': ['epa+dha', 'epa + dha', 'omega-3', 'omega 3', '欧米伽3'],
  'monounsaturatedFat': [
    '单不饱和脂肪酸',
    '单不饱和脂肪',
    'grasas monoinsaturadas',
    'monoinsaturadas',
    'monounsaturated fat',
    'monounsaturated',
  ],
  'polyunsaturatedFat': [
    '多不饱和脂肪酸',
    '多不饱和脂肪',
    'grasas poliinsaturadas',
    'poliinsaturadas',
    'polyunsaturated fat',
    'polyunsaturated',
  ],
  'linoleicAcid': [
    '亚油酸',
    'ácido linoleico',
    'acido linoleico',
    'linoleic acid',
  ],
  'alphaLinolenicAcid': [
    'α-亚麻酸',
    'a-亚麻酸',
    '亚麻酸',
    'ácido alfa-linolénico',
    'alpha-linolenic acid',
  ],
  'carotenoids': ['类胡萝卜素', '胡萝卜素', 'carotenoides', 'carotenoids'],
  'water': ['水分', '含水量', 'water', 'agua', '水'],
  'addedSugars': [
    'zuccheri aggiunti',
    'azúcares añadidos',
    'added sugars',
    'added sugar',
    '添加糖',
  ],
  // fix26.78 (row10): printed free sugars (Orion ZZ糖 游离糖10
  // read as unknown) — own storage key, adapter folds by max.
  'freeSugars': [
    'zuccheri liberi',
    'azúcares libres',
    'azúcar libre',
    'free sugars',
    'free sugar',
    '游离糖',
    '遊離糖',
  ],
};

class _NumberToken {
  final int start;
  final int end;
  final double amount;
  final String? unit;

  /// fix26.42 (row23): detection-limit spelling before the
  /// number — true = "<X" open, false = "≤X" closed, null = plain.
  final bool? lodOpen;
  const _NumberToken(
    this.start,
    this.end,
    this.amount,
    this.unit, {
    this.lodOpen,
  });
}

/// Pair nutrient aliases with their nearest number in [lower] (already
/// lower-cased paste text). Returns nutrientId -> canonical-unit value.
///
/// Rules that keep column shuffles honest:
///  * a number with an explicit unit (µg/mcg/mg/g/IU/UI) beats a bare
///    number, and a µg value beats the parenthetical IU restatement;
///  * percentages (NRV %) are never taken as amounts;
///  * digits inside the alias itself (the 3 in D3, 12 in B12) and dose
///    counts ("1 Compressa") are not amounts;
///  * each number is claimed by at most one nutrient — the closest
///    alias wins, so "200 µg / Vitamina K2 / 50 µg / Vitamina D3"
///    pairs in order instead of both grabbing 200.
Map<String, double> _scanSupplementNutrients(String lower, _VitEIuCtx vitE) {
  final text = lower.replaceAll('μ', 'µ');
  // Alias occurrences (start, end, id). Word-boundary-ish: the alias
  // must not be glued to other letters/digits on either side, except
  // Chinese aliases which stand alone naturally.
  final aliases = <(int, int, String)>[];
  for (final entry in _supplementAliases.entries) {
    for (final alias in entry.value) {
      var from = 0;
      while (true) {
        final at = text.indexOf(alias, from);
        if (at < 0) break;
        final end = at + alias.length;
        final beforeOk =
            at == 0 || !RegExp(r'[a-zà-ÿ0-9]').hasMatch(text[at - 1]);
        final afterOk =
            end >= text.length ||
            !RegExp(r'[a-zà-ÿ]').hasMatch(text[end]) ||
            // fix26: glued unit suffix key (caffeineMg: 80)
            RegExp(
              r'^(mcg|mg|ug|µg|ml|g)(?![a-zà-ÿ])',
            ).hasMatch(text.substring(end)) ||
            // "vitamina d3" must not also count as generic vitamin D.
            (entry.key == 'vitaminD' && RegExp(r'[0-9]').hasMatch(text[end])
                ? false
                : true);
        // Generic vitamin D: a following 2/3 naming D2/D3 excludes it,
        // but a glued value （维生素D0.0µg, 维生素D25µg) does not.
        final digitAfterOk =
            entry.key != 'vitaminD' ||
            end >= text.length ||
            !RegExp(r'[23]').hasMatch(text[end]) ||
            (end + 1 < text.length &&
                RegExp(r'[0-9.]').hasMatch(text[end + 1]));
        // Bare 水 must not fire inside 碳水化合物 (carbohydrates).
        final waterOk =
            alias != '水' ||
            !((at > 0 && text[at - 1] == '碳') ||
                (end < text.length && text[end] == '化'));
        // "维生素D25µg" is generic vitamin D with a glued 25 µg
        // value, not D2 with 5 µg: a D2/D3 alias immediately
        // followed by another digit is the generic-D mention plus
        // its amount, so the split alias must not claim it. (A real
        // D2/D3 mention has a separator before its amount.)
        final splitDigitOk =
            (entry.key != 'vitaminD2' && entry.key != 'vitaminD3') ||
            end >= text.length ||
            !RegExp(r'[0-9]').hasMatch(text[end]);
        if (beforeOk && afterOk && digitAfterOk && waterOk && splitDigitOk) {
          aliases.add((at, end, entry.key));
        }
        from = at + 1;
      }
    }
  }
  if (aliases.isEmpty) return const {};
  // Drop alias occurrences fully inside a longer one (k2 inside
  // "vitamina k2" is the same mention, not a second nutrient).
  aliases.sort((a, b) => (b.$2 - b.$1).compareTo(a.$2 - a.$1));
  final keptAliases = <(int, int, String)>[];
  for (final alias in aliases) {
    final inside = keptAliases.any(
      (kept) => alias.$1 >= kept.$1 && alias.$2 <= kept.$2,
    );
    if (!inside) keptAliases.add(alias);
  }

  // Number tokens with optional unit. The unit table includes
  // ml/cl/dl/l (water) and the digit lookahead stops backtracking
  // from truncating "500ml" to a bare "50".
  final tokens = <_NumberToken>[];
  final tokenPattern = RegExp(
    '(?<![a-zà-ÿ0-9.,])(\\d[\\d.,]*)\\s*($_unitAlternation|%)?(?![a-zà-ÿ0-9])',
  );
  for (final match in tokenPattern.allMatches(text)) {
    final amount = _parseNumberToken(match.group(1)!);
    if (amount == null) continue;
    final unit = match.group(2);
    if (unit == '%') continue; // NRV percentage, not an amount.
    // Digits inside an alias (D3, B12, MK-7) are not amounts.
    if (keptAliases.any((a) => match.start >= a.$1 && match.start < a.$2)) {
      continue;
    }
    // Dose counts and pack sizes are not amounts.
    final after = text.substring(
      match.end,
      (match.end + 16).clamp(0, text.length),
    );
    if (RegExp(
      r'^\s*(compresse?|capsule|cápsulas?|tablets?|片|粒| capsule| softgel)',
    ).hasMatch(after)) {
      continue;
    }
    // fix26.42 (row23): "<1µg" / "≤5µg" is an interval, not a
    // measured point — carry the marker through pairing.
    var before = match.start - 1;
    while (before >= 0 && text[before] == ' ') {
      before--;
    }
    final lodOpen = before < 0
        ? null
        : text[before] == '<'
        ? true
        : text[before] == '≤'
        ? false
        : null;
    tokens.add(
      _NumberToken(match.start, match.end, amount, unit, lodOpen: lodOpen),
    );
  }
  for (final alias in keptAliases) {
    final rest = text.substring(alias.$2);
    final glued = RegExp(
      '^(\\d[\\d.,]*)\\s*($_unitAlternation)(?![a-zà-ÿ0-9])',
    ).firstMatch(rest);
    if (glued == null) continue;
    final amount = _parseNumberToken(glued.group(1)!);
    if (amount == null) continue;
    if (tokens.any((t) => t.start == alias.$2)) continue;
    tokens.add(
      _NumberToken(alias.$2, alias.$2 + glued.end, amount, glued.group(2)),
    );
  }
  if (tokens.isEmpty) return const {};

  // Candidate pairings scored by distance; explicit units and µg
  // (over the IU restatement) get a head start.
  final candidates = <(double, String, _NumberToken)>[];
  for (final alias in keptAliases) {
    for (final token in tokens) {
      final distance = token.start >= alias.$2
          ? token.start - alias.$2
          : alias.$1 - token.end;
      if (distance < 0 || distance > 80) continue;
      var score = distance.toDouble();
      // fix26.39 row20: a value before the alias on the SAME line
      // belongs to the previous item ("磷 800mg DHA 500mg" let DHA
      // steal 800; "copperMg: 1.2 dhaMg: 500" let DHA steal 1.2).
      // Across a line break it is the column shuffle and stays
      // claimable at full strength.
      if (token.end <= alias.$1 &&
          !text.substring(token.end, alias.$1).contains('\n')) {
        score += 20;
      }
      // A value before the alias across a list separator belongs to
      // the previous item in a dense comma list; across a line break
      // it is the column shuffle and stays claimable.
      if (token.end <= alias.$1 &&
          RegExp(r'[,，;；、]').hasMatch(text.substring(token.end, alias.$1))) {
        score += 20;
      }
      if (token.unit == null) score += 40;
      if (token.unit == 'iu' || token.unit == 'ui') score += 6;
      // A value on a neighbouring line is the classic column shuffle;
      // allow it, but prefer same-line pairings.
      final between = text.substring(
        alias.$2 <= token.start ? alias.$2 : token.end,
        alias.$2 <= token.start ? token.start : alias.$1,
      );
      if (between.contains('\n')) score += 10;
      candidates.add((score, alias.$3, token));
    }
  }
  candidates.sort((a, b) => a.$1.compareTo(b.$1));
  final result = <String, double>{};
  final claimed = <_NumberToken>{};
  for (final (_, id, token) in candidates) {
    if (result.containsKey(id) || claimed.contains(token)) continue;
    final converted = _convertUnit(token.amount, token.unit, id, vitE);
    result[id] = converted;
    if (token.lodOpen != null && converted > 0) {
      result['lod:$id'] = converted;
      if (token.lodOpen!) result['lodOpen:$id'] = 1;
    }
    claimed.add(token);
  }
  return result;
}

/// Canonical stored dose label for a declared JSON doseLabel.
/// Known phrases in any acceptance language fold to the Chinese
/// basis word the rest of the app reads （每片/每胶囊/每粒/每份/
/// 每单位）; an unrecognised custom label is kept verbatim.
/// Specific units win over the generic unidad/unit.
String? _canonicalDoseLabel(String? raw) {
  if (raw == null) return null;
  final lower = raw.toLowerCase();
  if (RegExp(r'胶囊|膠囊|cápsula|capsula|capsule|softgel').hasMatch(lower)) {
    return '每胶囊';
  }
  if (RegExp(r'comprimido|tablet|片').hasMatch(lower)) return '每片';
  if (RegExp(r'粒|颗|顆').hasMatch(lower)) return '每粒';
  if (RegExp(r'份|porción|porcion|serving').hasMatch(lower)) return '每份';
  if (RegExp(r'单位|單位|\bunidad(?:es)?\b|\bunits?\b').hasMatch(lower)) {
    return '每单位';
  }
  return raw;
}

/// Per-tablet/capsule dose basis, e.g. "Dose giornaliera: 1
/// Compressa", "per tablet", "每片". Returns (perDose, tabletsPerDose,
/// label).
(bool, double, String?) _detectDoseBasis(String lower) {
  final patterns = <(RegExp, String)>[
    (
      RegExp(
        r'dose giornaliera\s*[:：]?\s*(\d+(?:[.,]\d+)?)?\s*(compresse?|capsule|softgel)?',
      ),
      '每日剂量',
    ),
    (
      RegExp(
        r'dosis diaria\s*[:：]?\s*(\d+(?:[.,]\d+)?)?\s*(comprimidos?|cápsulas?)?',
      ),
      '每日剂量',
    ),
    (
      RegExp(
        r'(?:per|each)\s+(?:(\d+(?:[.,]\d+)?|one)\s+)?'
        r'(?:capsule|softgel)s?\b',
      ),
      '每胶囊',
    ),
    (
      RegExp(
        r'(?:per|each)\s+(?:(\d+(?:[.,]\d+)?|one)\s+)?'
        r'(tablet|compressa)s?\b',
      ),
      '每片',
    ),
    (
      RegExp(r'per\s+(?:(\d+(?:[.,]\d+)?|una?)\s+)?capsula\b'),
      '每胶囊',
    ),
    (
      RegExp(r'per\s+(?:(\d+(?:[.,]\d+)?|una?)\s+)?compressa\b'),
      '每片',
    ),
    // fix26.79 (Orion row1): Spanish labels read "por comprimido /
    // por cápsula" — undetected, the dose basis dropped to per-100g
    // on the detail table. fix26.81: the counted form is just as
    // common ("POR 1 UNIDAD", "por 1 comprimido"); an explicit
    // count N folds values back to per-unit via tabletsPerDose.
    (
      RegExp(
        r'(?:por|cada)(?:\s+cada)?\s+'
        r'(?:(\d+(?:[.,]\d+)?|una?)\s+)?comprimidos?\b',
      ),
      '每片',
    ),
    (
      RegExp(
        r'(?:por|cada)(?:\s+cada)?\s+'
        r'(?:(\d+(?:[.,]\d+)?|una?)\s+)?(?:cápsulas?|capsulas?)\b',
      ),
      '每胶囊',
    ),
    // fix26.80: complete generic phrase only — "por/cada unidad",
    // "per/each unit", 每单位. Bare "unidad" (ingredient or
    // serving mention, "1 unidad de huevo") invents no basis;
    // the counted phrase must still carry por/cada/per/each/每.
    (
      RegExp(
        r'(?:por|cada)(?:\s+cada)?\s+'
        r'(?:(\d+(?:[.,]\d+)?|una?)\s+)?unidad(?:es)?\b',
      ),
      '每单位',
    ),
    (
      RegExp(r'(?:per|each)\s+(?:(\d+(?:[.,]\d+)?|one)\s+)?units?\b'),
      '每单位',
    ),
    (RegExp(r'每\s*(?:(\d+(?:[.,]\d+)?)\s*)?(?:单位|單位)'), '每单位'),
    (RegExp(r'每\s*(?:(\d+(?:[.,]\d+)?)\s*)?(?:胶囊|膠囊)'), '每胶囊'),
    (RegExp(r'每\s*(?:(\d+(?:[.,]\d+)?)\s*)?(片|粒|颗|顆)'), '每片'),
    (
      RegExp(r'(?:daily dose|dose per day)\s*[:：]?\s*(\d+(?:[.,]\d+)?)?'),
      '每日剂量',
    ),
    (RegExp(r'contenuto per dose|per dose|por dosis|每份剂量'), '每份剂量'),
  ];
  for (final (pattern, label) in patterns) {
    final match = pattern.firstMatch(lower);
    if (match == null) continue;
    var count = 1.0;
    for (var i = 1; i <= match.groupCount; i++) {
      final parsed = match.group(i) == null
          ? null
          : _parseNumberToken(match.group(i)!);
      if (parsed != null && parsed > 0) {
        count = parsed;
        break;
      }
    }
    return (true, count, label);
  }
  return (false, 1, null);
}

/// Alcohol from a nutrition-table row only: the label word must
/// start a row (line start or after a ;/| separator, optionally as a
/// "de los cuales" sub-row) with its amount right after it. Ingredient
/// mentions — "vinagre de alcohol", "alcohol" in an ingredient list
/// followed by a comma — never match, so they cannot invent an
/// alcohol value from a neighbouring number. "% vol" (drink strength,
/// not a nutrition row) is skipped too.
double? _scanAlcoholRow(String lower) {
  final pattern = RegExp(
    r'(?:^|[;\n|•·])\s*[-–—]?\s*'
    r'(?:de los cuales\s+|de las cuales\s+|dos quais\s+|其中\s*)?'
    r'(?:alcohol|álcool|alcool|alcol|酒精)'
    r'\s*[:=]?\s*(trazas|trace|微量|\d[\d.,]*)\s*(g|gr|%)?',
    multiLine: true,
  );
  for (final match in pattern.allMatches(lower)) {
    if (match.group(2) == '%') {
      final after = lower.substring(
        match.end,
        (match.end + 8).clamp(0, lower.length),
      );
      if (RegExp(r'^\s*vol').hasMatch(after)) continue;
    }
    return _parseNumberToken(match.group(1)!);
  }
  return null;
}

/// Catalog nutrientId (canonical unit source) for each dedicated
/// text field, so a unit suffix converts instead of being dropped:
/// "钙 0.12g" is 120 mg, "盐 500mg" is 0.5 g.
const _textFieldNutrientIds = <String, String>{
  'carbohydrates': 'carbohydrates',
  'sugars': 'sugars',
  'fat': 'fat',
  'saturatedFat': 'saturatedFat',
  'transFat': 'transFat',
  'fiber': 'fibre',
  'protein': 'protein',
  'salt': 'salt',
  'sodiumMg': 'sodium',
  'potassiumMg': 'potassium',
  'calciumMg': 'calcium',
  'magnesiumMg': 'magnesium',
  'phosphorusMg': 'phosphorus',
  'ironMg': 'iron',
  'zincMg': 'zinc',
  'cholesterolMg': 'cholesterol',
  'vitaminCMg': 'vitaminC',
  'dryResidueMg': 'dryResidue',
  'bicarbonateMg': 'bicarbonate',
  'chlorideMg': 'chloride',
};

/// True when the [label] occurrence at [start] in [text] (already
/// lower-cased) is merely the tail of a longer label belonging to a
/// different nutrient — 糖 inside 添加糖 (added sugars, not total
/// sugars), 脂肪 inside 饱和脂肪/单不饱和脂肪， "sugars" inside
/// "added sugars". The longer label's own scan claims that value;
/// the shorter field must not also take it.
bool _isTailOfLongerLabel(String text, int start, String label, String key) {
  final ownerId = _textFieldNutrientIds[key] ?? key;
  bool tailOf(String longer, String longerOwnerId) {
    final l = longer.toLowerCase();
    return l.length > label.length &&
        l.endsWith(label) &&
        longerOwnerId != ownerId &&
        start >= l.length - label.length &&
        text.substring(
              start - (l.length - label.length),
              start + label.length,
            ) ==
            l;
  }

  for (final entry in _textLabels.entries) {
    final entryOwner = _textFieldNutrientIds[entry.key] ?? entry.key;
    for (final longer in entry.value) {
      if (tailOf(longer, entryOwner)) return true;
    }
  }
  for (final entry in _supplementAliases.entries) {
    for (final longer in entry.value) {
      if (tailOf(longer, entry.key)) return true;
    }
  }
  return false;
}

/// fix26.26: fortified-part declarations in pasted label text.
/// Returns extra keys `fortifiedAmount:<id>` (per-100 canonical).
Map<String, double> _scanFortifiedText(String lower, _VitEIuCtx vitE) {
  const aliases = <String, List<String>>{
    'magnesium': ['magnesio', 'magnesium', '镁'],
    'calcium': ['calcio', 'calcium', '钙'],
    'iron': ['hierro', 'iron', '铁'],
    'zinc': ['zinc', '锌'],
    'copper': ['cobre', 'copper', '铜'],
    'iodine': ['yodo', 'iodine', '碘'],
    'selenium': ['selenio', 'selenium', '硒'],
    'phosphorus': ['fósforo', 'fosforo', 'phosphorus', '磷'],
    'vitaminC': ['vitamina c', 'vitamin c', '维生素c'],
    'vitaminD': ['vitamina d', 'vitamin d', '维生素d'],
  };
  final result = <String, double>{};
  for (final entry in aliases.entries) {
    for (final alias in entry.value) {
      final a = RegExp.escape(alias);
      final tail =
          '[\\s.·•…\\-–—:=<>~≈]*(\\d[\\d.,]*)\\s*($_unitAlternation)?'
          '(?![a-zà-ÿ0-9])';
      final patterns = [
        // Magnesio fortificado 250 mg / 镁强化 250 mg
        RegExp('$a\\s*(?:fortificad[oa]|fortified|强化(?:量)?)$tail'),
        // 其中强化镁 250 mg / fortified magnesium 250 mg
        RegExp(
          '(?:其中)?(?:强化(?:量)?|fortified|fortificad[oa]\\s+en|'
          'cantidad\\s+fortificada\\s+de)\\s*$a$tail',
        ),
      ];
      for (final pattern in patterns) {
        final match = pattern.firstMatch(lower);
        if (match == null) continue;
        final amount = _parseNumberToken(match.group(1)!);
        if (amount == null) continue;
        result['fortifiedAmount:${entry.key}'] = _convertUnit(
          amount,
          match.group(2),
          entry.key,
          vitE,
        );
      }
    }
  }
  return result;
}

ParsedNutritionLabel _parseText(String input, _VitEIuCtx vitE, Locale locale) {
  final warnings = <String>[];
  final lower = input.toLowerCase();

  // Energy: prefer an explicit "350 kcal"; also capture "1464 kJ".
  double? kcal;
  double? kj;
  final kcalMatch = RegExp(r'(\d[\d.,]*)\s*kcal').firstMatch(lower);
  if (kcalMatch != null) kcal = _parseNumberToken(kcalMatch.group(1)!);
  final kjMatch = RegExp(r'(\d[\d.,]*)\s*kj\b').firstMatch(lower);
  if (kjMatch != null) kj = _parseNumberToken(kjMatch.group(1)!);
  if (kcal == null && kj == null) {
    // "energía: 350" / "能量 350" with no unit: kcal unless huge.
    final bare = RegExp(
      r'(?:energ[ií]a|valor energ[eé]tico|energy|能量|热量)\s*[:=]?\s*(\d[\d.,]*)',
    ).firstMatch(lower);
    if (bare != null) {
      final value = _parseNumberToken(bare.group(1)!);
      if (value != null && value > 1000) {
        kj = value;
      } else {
        kcal = value;
      }
    }
  }
  // Keep label values only: a printed "371 kJ (88 kcal)" stays
  // 371/88; conversion is a display/storage concern when only one
  // unit was given (see [ParsedNutritionLabel.energyKcal100]).

  // Pasted mineral-water labels are messy: leader dots, bullets and
  // ellipses between name and value ("Magnesio (Mg) • …17,7",
  // "Cloruros (Cl) . .29,2"), and the value sometimes lands alone on
  // the line before or after its name ("68.1\nCalcio (Ca).").
  final lines = lower.split('\n');
  // A lone value line, with its unit suffix when written ("0.12g"
  // under a calcium heading is 120 mg, not 0.12 mg). A lone
  // percentage is an NRV figure, never an amount.
  (double, String?)? loneNumberOnLine(String line) {
    final match = RegExp(
      '^[\\s.·•…\\-–—:=<>~≈]*(trazas|trace|微量|\\d[\\d.,]*)'
      '[\\s.·•…\\-–—:=<>~≈]*($_unitAlternation|%)?[\\s.·•…]*\$',
    ).firstMatch(line.trim());
    if (match == null || match.group(2) == '%') return null;
    final amount = _parseNumberToken(match.group(1)!);
    return amount == null ? null : (amount, match.group(2));
  }

  // Parent/sub-row structure of EU labels: sugars is a sub-row of
  // carbohydrates, saturated/trans fat of fat. Column shuffles
  // can drop the parent value onto the line after the sub-row label
  // ("Hidratos de carbono / de los cuales azúcares / 3.0g" — the 3.0
  // is the carbohydrates, not the sugars). Generic rule, no
  // per-label patch: a value separated from its sub-row label by a
  // line break belongs to the still-valueless parent row above it
  // (first pending row wins); a value on the sub-row's own line
  // stays with the sub-row.
  const parentOfSubRow = <String, String>{
    'sugars': 'carbohydrates',
    'saturatedFat': 'fat',
    'transFat': 'fat',
  };
  const subRowsOfParent = <String, List<String>>{
    'carbohydrates': ['sugars'],
    'fat': ['saturatedFat', 'transFat'],
  };
  final lineStarts = <int>[];
  var offset = 0;
  for (final line in lines) {
    lineStarts.add(offset);
    offset += line.length + 1;
  }

  /// True when [parentKey]'s label sits above [valueStart] with no
  /// number of its own in between (basis/parenthetical noise aside),
  /// i.e. the parent row is still waiting for its value and a loose
  /// number at [valueStart] is that value, not a sub-row's.
  bool parentClaimsValue(String parentKey, int valueStart) {
    var bestEnd = -1;
    for (final label in _textLabels[parentKey]!) {
      var from = 0;
      while (true) {
        final at = lower.indexOf(label, from);
        if (at < 0 || at >= valueStart) break;
        final end = at + label.length;
        final boundaryOk =
            end >= lower.length ||
            !RegExp(r'[a-záéíóúñç]').hasMatch(lower[end]);
        if (boundaryOk && end <= valueStart && end > bestEnd) {
          bestEnd = end;
        }
        from = at + 1;
      }
    }
    if (bestEnd < 0) return false;
    final between = lower.substring(bestEnd, valueStart);
    if ('\n'.allMatches(between).length > 3) return false;
    final cleaned = between
        .replaceAll(RegExp(r'\([^)]*\)'), ' ')
        .replaceAll(RegExp(r'(por|per|每)\s*100\s*(g|ml|克|毫升)?'), ' ');
    return !RegExp(r'\d').hasMatch(cleaned);
  }

  bool isSubRowLine(String line, String parentKey) {
    final trimmed = line.replaceFirst(RegExp(r'^[\s.·•…\-–—]+'), '');
    if (RegExp(
      r'^(de los cuales|de las cuales|dos quais|das quais|of which|其中)',
    ).hasMatch(trimmed)) {
      return true;
    }
    for (final sub in subRowsOfParent[parentKey] ?? const <String>[]) {
      for (final label in _textLabels[sub]!) {
        if (line.contains(label)) return true;
      }
    }
    return false;
  }

  double? field(String key) {
    final parentKey = parentOfSubRow[key];
    final nutrientId = _textFieldNutrientIds[key]!;
    double convert((double, String?) value) =>
        _convertUnit(value.$1, value.$2, nutrientId, vitE);
    for (final label in _textLabels[key]!) {
      // Number (or "trazas") right after the label, allowing :, =, <, ~,
      // leader dots/bullets, "de los cuales" remnants and loose spacing.
      // The lookahead stops plain "grasas" from stealing the
      // saturated-fat value, and "sal" from matching inside other words.
      // Separators only between label and number, so a missing value
      // cannot steal the next nutrient's number. The unit suffix is
      // captured and converted ("钙 0.12g" → 120 mg); a % suffix is an
      // NRV figure, not an amount, and is skipped.
      final pattern = RegExp(
        '${RegExp.escape(label)}(?![a-záéíóúñç])'
        r'(?:\s*\([^)]*\))?(?:\s*a\s*\d+\s*°?c)?(?:\s*de los cuales)?'
        r'[\s.·•…\-–—:=<>~≈]*'
        '(trazas|trace|微量|\\d[\\d.,]*)\\s*($_unitAlternation|%)?(?![a-zà-ÿ0-9])',
      );
      for (final match in pattern.allMatches(lower)) {
        if (_isTailOfLongerLabel(lower, match.start, label, key)) {
          continue; // e.g. 糖 inside 添加糖: not total sugars.
        }
        if (match.group(2) == '%') continue;
        final valueStart =
            // lastIndexOf: a parenthetical "(100g)" before the value
            // may contain the same digits; the value itself is last.
            match.start + match.group(0)!.lastIndexOf(match.group(1)!);
        final crossesLine = lower
            .substring(match.start, valueStart)
            .contains('\n');
        if (parentKey != null &&
            crossesLine &&
            parentClaimsValue(parentKey, valueStart)) {
          continue; // Loose value belongs to the pending parent row.
        }
        final amount = _parseNumberToken(match.group(1)!);
        if (amount == null) continue;
        return convert((amount, match.group(2)));
      }
      // Value alone on the line before/after the name line. The name
      // occurrence must not be the tail of a longer label either
      // （添加糖 on its own line is not the total-sugars row).
      bool lineHasLabel(int i) {
        var from = 0;
        while (true) {
          final at = lines[i].indexOf(label, from);
          if (at < 0) return false;
          if (!_isTailOfLongerLabel(lower, lineStarts[i] + at, label, key)) {
            return true;
          }
          from = at + 1;
        }
      }

      for (var i = 0; i < lines.length; i++) {
        if (!lineHasLabel(i)) continue;
        if (i > 0) {
          final before = loneNumberOnLine(lines[i - 1]);
          if (before != null &&
              !(parentKey != null &&
                  parentClaimsValue(parentKey, lineStarts[i - 1]))) {
            return convert(before);
          }
        }
        if (i + 1 < lines.length) {
          final after = loneNumberOnLine(lines[i + 1]);
          if (after != null &&
              !(parentKey != null &&
                  parentClaimsValue(parentKey, lineStarts[i + 1]))) {
            return convert(after);
          }
        }
        // Parent row whose value landed after its sub-row label
        // line(s): skip those lines and take the loose number.
        if (subRowsOfParent.containsKey(key)) {
          for (var j = i + 1; j < lines.length && j <= i + 3; j++) {
            final lone = loneNumberOnLine(lines[j]);
            if (lone != null) return convert(lone);
            if (!isSubRowLine(lines[j], key)) break;
          }
        }
      }
    }
    return null;
  }

  var values = <String, double?>{
    'carbohydrates': field('carbohydrates'),
    'sugars': field('sugars'),
    'fat': field('fat'),
    'saturatedFat': field('saturatedFat'),
    'transFat': field('transFat'),
    'fiber': field('fiber'),
    'protein': field('protein'),
    'salt': field('salt'),
    'sodiumMg': field('sodiumMg'),
    'potassiumMg': field('potassiumMg'),
    'calciumMg': field('calciumMg'),
    'magnesiumMg': field('magnesiumMg'),
    'phosphorusMg': field('phosphorusMg'),
    'ironMg': field('ironMg'),
    'zincMg': field('zincMg'),
    'cholesterolMg': field('cholesterolMg'),
    'vitaminCMg': field('vitaminCMg'),
    'vitaminDUg': null,
    'dryResidueMg': field('dryResidueMg'),
    'bicarbonateMg': field('bicarbonateMg'),
    'chlorideMg': field('chlorideMg'),
  };

  // Supplement scan: multilingual names paired with their nearest
  // number+unit (handles µg/mcg/IU/UI and line shuffles). Split
  // forms (K1/K2, D2/D3) and nutrients without a dedicated field ride
  // extraNutrients100; generic D/C fill their dedicated fields.
  final scanned = _scanSupplementNutrients(lower, vitE);
  final extra = <String, double>{};
  for (final entry in scanned.entries) {
    switch (entry.key) {
      case 'vitaminD':
        values['vitaminDUg'] ??= entry.value;
      case 'vitaminC':
        values['vitaminCMg'] ??= entry.value;
      case 'phosphorus':
        // fix26.39 row20: claimed in the scan only so a neighbour
        // alias cannot steal its token; storage is the dedicated
        // field, same as the field() read above.
        values['phosphorusMg'] ??= entry.value;
      default:
        extra[entry.key] = entry.value;
    }
  }
  // fix26.42 (row23): dedicated-field LOD spelling in text
  // ("钠 <500mg") — field() reads the upper bound; without this
  // the interval marker was lost and it saved as measured.
  for (final e in _textFieldNutrientIds.entries) {
    final value = values[e.key];
    if (value == null || value <= 0) continue;
    for (final label in _textLabels[e.key] ?? const <String>[]) {
      final m = RegExp(
        '${RegExp.escape(label)}(?![a-záéíóúñç])'
        r'[\s.·•…\-–—:=~≈]*(<|≤)\s*(\d[\d.,]*)\s*'
        '($_unitAlternation)?(?![a-zà-ÿ0-9])',
      ).firstMatch(lower);
      if (m == null) continue;
      final amount = _parseNumberToken(m.group(2)!);
      if (amount == null) continue;
      final converted = _convertUnit(amount, m.group(3), e.value, vitE);
      if ((converted - value).abs() > value.abs() * 1e-6 + 1e-9) continue;
      extra['lod:${e.value}'] = value;
      if (m.group(1) == '<') extra['lodOpen:${e.value}'] = 1;
      break;
    }
  }
  // fix26.26: fortified-part text rows ("Magnesio fortificado
  // 250 mg", "其中强化镁 250 mg") declare part of the total; the
  // supplement scan above may claim the part as the nutrient
  // itself, so drop a legacy duplicate equal to the part (the
  // total rides its dedicated field).
  for (final e in _scanFortifiedText(lower, vitE).entries) {
    extra[e.key] = e.value;
    final id = e.key.substring('fortifiedAmount:'.length);
    if (extra[id] == e.value) extra.remove(id);
  }
  // Alcohol only from a nutrition-table row, never from ingredient
  // mentions such as "vinagre de alcohol".
  final alcohol = _scanAlcoholRow(lower);
  if (alcohol != null) extra['alcohol'] = alcohol;
  // A bare "Vitamina K" does not say K1 or K2 — never guess the form.
  if (!extra.containsKey('vitaminK1') &&
      !extra.containsKey('vitaminK2') &&
      RegExp(
        r'vitamina k(?![12])|vitamin k(?![12])|维生素k(?![12])',
      ).hasMatch(lower)) {
    warnings.add(
      uiText(
        locale,
        zh: '标签只写维生素K，未注明K1/K2，未自动归类，请在表单里手动填到K1或K2',
        hant: '標籤只寫維生素K，未註明K1/K2，未自動歸類，請在表單裡手動填到K1或K2',
        es: 'La etiqueta solo dice vitamina K, sin K1/K2; no se clasificó automáticamente, rellena K1 o K2 a mano en el formulario',
        en: 'The label only says vitamin K, without K1/K2; not classified automatically — fill in K1 or K2 by hand in the form',
      ),
    );
  }

  // Per-tablet dose basis ("Dose giornaliera: 1 Compressa"): values
  // are per dose, not per 100. One tablet = one entry unit; a dose of
  // N tablets is folded back to per-tablet so quantity = tablet count.
  final (doseBasis, tabletsPerDose, doseLabel) = _detectDoseBasis(lower);
  final per100 = RegExp(r'(por|per|每)\s*100\s*(g|ml|克|毫升)?').hasMatch(lower);
  final perDose = doseBasis && !per100;
  if (perDose) {
    if (tabletsPerDose > 1) {
      values = values.map(
        (k, v) => MapEntry(k, v == null ? null : v / tabletsPerDose),
      );
      extra.updateAll(
        (k, v) => k.startsWith('lodOpen:') ? v : v / tabletsPerDose,
      );
      if (kcal != null) kcal = kcal / tabletsPerDose;
      if (kj != null) kj = kj / tabletsPerDose;
    }
    // Stored doseLabel stays the Chinese basis word; only this
    // warning renders it in the UI language.
    final doseDisplay = switch (doseLabel ?? '每片') {
      '每片' => uiText(
        locale,
        zh: '每片',
        hant: '每片',
        es: 'por comprimido',
        en: 'per tablet',
      ),
      '每胶囊' => uiText(
        locale,
        zh: '每胶囊',
        hant: '每膠囊',
        es: 'por cápsula',
        en: 'per capsule',
      ),
      '每粒' => uiText(
        locale,
        zh: '每粒',
        hant: '每粒',
        es: 'por unidad',
        en: 'per dose',
      ),
      '每单位' => uiText(
        locale,
        zh: '每单位',
        hant: '每單位',
        es: 'por unidad',
        en: 'per unit',
      ),
      '每份剂量' => uiText(
        locale,
        zh: '每份剂量',
        hant: '每份劑量',
        es: 'por porción',
        en: 'per serving',
      ),
      '每日剂量' => uiText(
        locale,
        zh: '每日剂量',
        hant: '每日劑量',
        es: 'dosis diaria',
        en: 'daily dose',
      ),
      final other => other,
    };
    warnings.add(
      uiText(
        locale,
        zh: '检测到每片剂量（$doseDisplay）：数值按1片=1录入单位录入，确认页已标注，添加时数量填片数',
        hant: '偵測到每片劑量（$doseDisplay）：數值按1片=1錄入單位錄入，確認頁已標註，添加時數量填片數',
        es: 'Dosis por comprimido detectada ($doseDisplay): valores por 1 comprimido = 1 unidad de registro, marcado en la confirmación; al añadir, la cantidad es el número de comprimidos',
        en: 'Per-tablet dose detected ($doseDisplay): values are per 1 tablet = 1 entry unit, marked on the confirmation page; when adding, quantity is the tablet count',
      ),
    );
  }

  // Basis: per 100 g/ml is the EU default. If the paste only gives
  // per-serving values with a serving weight, scale to per-100.
  if (!per100 && !perDose) {
    final serving = RegExp(
      r'(?:raci[oó]n|serving|porci[oó]n|每份|一份)[^\d]{0,20}(\d[\d.,]*)\s*(g|ml|克|毫升)',
    ).firstMatch(lower);
    final servingGrams = serving == null
        ? null
        : _parseNumberToken(serving.group(1)!);
    if (servingGrams != null && servingGrams > 0 && servingGrams != 100) {
      final factor = 100 / servingGrams;
      kcal = kcal == null ? null : kcal * factor;
      kj = kj == null ? null : kj * factor;
      values = values.map((k, v) => MapEntry(k, v == null ? null : v * factor));
      extra.updateAll((k, v) => k.startsWith('lodOpen:') ? v : v * factor);
      final servingText = servingGrams.toStringAsFixed(0);
      warnings.add(
        uiText(
          locale,
          zh: '标签为每份 ${servingText}g/ml，已换算为每100g/ml',
          hant: '標籤為每份 ${servingText}g/ml，已換算為每100g/ml',
          es: 'La etiqueta es por porción de $servingText g/ml; convertido a por 100 g/ml',
          en: 'The label is per $servingText g/ml serving; converted to per 100 g/ml',
        ),
      );
    }
  }

  // Mineral-water composition is per litre (mg/L, sometimes pasted as
  // a truncated "(mg/"); storage is per 100 ml, so divide by 10.
  final perLitre = RegExp(
    r'mg\s*/\s*l\b|mg\s*/\s*\)|composici[oó]n qu[ií]mica|por litro|每升',
  ).hasMatch(lower);
  if (perLitre) {
    const mineralKeys = [
      'sodiumMg',
      'potassiumMg',
      'calciumMg',
      'magnesiumMg',
      'phosphorusMg',
      'ironMg',
      'zincMg',
      'dryResidueMg',
      'bicarbonateMg',
      'chlorideMg',
    ];
    var scaledAny = false;
    for (final key in mineralKeys) {
      final value = values[key];
      if (value != null) {
        values[key] = value / 10;
        scaledAny = true;
      }
    }
    for (final key in const [
      'copper',
      'manganese',
      'molybdenum',
      'iodine',
      'selenium',
      'fluoride',
    ]) {
      if (extra.containsKey(key)) {
        extra[key] = extra[key]! / 10;
        scaledAny = true;
      }
    }
    if (scaledAny) {
      warnings.add(
        uiText(
          locale,
          zh: '标签为 mg/L，已除以10换算为每100ml',
          hant: '標籤為 mg/L，已除以10換算為每100ml',
          es: 'La etiqueta está en mg/L; dividido entre 10 a por 100 ml',
          en: 'The label is in mg/L; divided by 10 to per 100 ml',
        ),
      );
    }
  }

  // Sodium given in grams ("sodio 0,4 g") is already converted to
  // mg by field()'s unit-suffix handling, like every other field.
  final sodiumMg = values['sodiumMg'];

  // Plausibility gate on the final per-100 values (after serving /
  // per-litre scaling): no macro or alcohol can exceed 100 g/100 g.
  warnings.addAll(
    _plausibilityWarnings({
      'carbohydrates': values['carbohydrates'],
      'sugars': values['sugars'],
      'fat': values['fat'],
      'saturatedFat': values['saturatedFat'],
      'transFat': values['transFat'],
      'fiber': values['fiber'],
      'protein': values['protein'],
      'salt': values['salt'],
      'alcohol': extra['alcohol'],
      'addedSugars': extra['addedSugars'],
      'freeSugars': extra['freeSugars'],
    }, perDose: perDose, locale: locale),
  );

  // DFE total + synthetic part coexisting (BUILD-14): deduct
  // after all basis scaling so the stored food part is on the
  // same basis as the synthetic part it was derived from.
  final folateDeductionNote = _deductFolateDfeTotal(extra, locale);
  if (folateDeductionNote != null) warnings.add(folateDeductionNote);
  final saltSodiumWarning = _saltSodiumConflictWarning(
    values['salt'],
    sodiumMg,
    locale,
  );
  if (saltSodiumWarning != null) warnings.add(saltSodiumWarning);

  // Name: "Nombre: X" / "名称：X", else the first line when it carries
  // no digits and is not a nutrition heading.
  String? name;
  final nameMatch = RegExp(
    r'(?:nombre|name|名称|产品名)\s*[:：]\s*([^\n]+)',
    caseSensitive: false,
  ).firstMatch(input);
  if (nameMatch != null) {
    name = nameMatch.group(1)!.trim();
  } else {
    // Only the first lines can be a product name; later digit-free
    // lines are addresses/manufacturer text on mineral-water labels.
    for (final line in input.split('\n').take(3)) {
      final candidate = line.trim();
      if (candidate.isEmpty) continue;
      if (RegExp(
        r'informaci|nutricional|nutrition|营养成分|valores|composici|qu[ií]mica',
        caseSensitive: false,
      ).hasMatch(candidate)) {
        continue;
      }
      if (!RegExp(r'\d').hasMatch(candidate) && candidate.length <= 80) {
        name = candidate;
      }
      break;
    }
  }

  final barcodeMatch = RegExp(r'\b(\d{8,14})\b').firstMatch(input);
  final unit =
      RegExp(r'100\s*ml|por\s*100\s*ml|每\s*100\s*毫升').hasMatch(lower) ||
          perLitre
      ? 'ml'
      : (RegExp(r'100\s*g\b|每\s*100\s*克').hasMatch(lower) ? 'g' : null);

  final label = ParsedNutritionLabel(
    name: name,
    barcode: barcodeMatch?.group(1),
    unit: unit,
    energyKcal100: kcal,
    energyKj100: kj,
    carbohydrates100: values['carbohydrates'],
    sugars100: values['sugars'],
    fat100: values['fat'],
    saturatedFat100: values['saturatedFat'],
    transFat100: values['transFat'],
    fiber100: values['fiber'],
    proteins100: values['protein'],
    salt100: values['salt'],
    sodiumMg100: sodiumMg,
    potassiumMg100: values['potassiumMg'],
    calciumMg100: values['calciumMg'],
    magnesiumMg100: values['magnesiumMg'],
    phosphorusMg100: values['phosphorusMg'],
    ironMg100: values['ironMg'],
    zincMg100: values['zincMg'],
    cholesterolMg100: values['cholesterolMg'],
    vitaminCMg100: values['vitaminCMg'],
    vitaminDUg100: values['vitaminDUg'],
    dryResidueMg100: values['dryResidueMg'],
    bicarbonateMg100: values['bicarbonateMg'],
    chlorideMg100: values['chlorideMg'],
    extraNutrients100: extra,
    perDose: perDose,
    doseLabel: perDose ? (doseLabel ?? '每片') : null,
    estimated:
        (name?.contains('估算') ?? false) || RegExp(r'餐厅|整盘|估算').hasMatch(lower),
    estimatedNutrientIds: {if (vitE.used) 'vitaminE'},
    warnings: [...warnings, if (vitE.used) vitE.note],
  );
  if (!label.hasAnyNutrient) {
    return ParsedNutritionLabel(
      name: label.name,
      barcode: label.barcode,
      unit: label.unit,
      warnings: [
        ...warnings,
        uiText(
          locale,
          zh: '没有识别到营养数值，请检查粘贴内容，或在下方表单手动填写（可填 0）',
          hant: '沒有識別到營養數值，請檢查貼上內容，或在下方表單手動填寫（可填 0）',
          es: 'No se reconocieron valores nutricionales; revisa el contenido pegado o rellena el formulario de abajo a mano (puedes poner 0)',
          en: 'No nutrient values recognised; check the pasted content, or fill in the form below by hand (0 is allowed)',
        ),
      ],
    );
  }
  return label;
}

/// fix25 drained-weight default (GY 2026-12-28): edible liquid
/// (soup/drink) defaults to total weight incl. liquid; generally
/// inedible liquid (canned in brine/oil) defaults to drained
/// per-100g. Explicit label text （沥干/drained) wins. Returns
/// 'drained' or 'total'; the UI shows it as an editable
/// assumption, never a silent fact.
String drainedBasisDefault(String label) {
  final t = label.toLowerCase();
  if (t.contains('沥干') || t.contains('drained') || t.contains('escurrido')) {
    return 'drained';
  }
  // fix26.1: edible-liquid foods default to total weight even
  // when canned (GY ruling); inedible-liquid defaults drained.
  // Oil is eaten with the food (GY 2026-12-28): oil-packed
  // defaults to total incl. oil, ahead of canned/tuna words.
  const edibleLiquid = [
    '汤',
    '粥',
    'soup',
    'sopa',
    'caldo',
    'stew',
    '油浸',
    'in oil',
    'en aceite',
    '橄榄油',
  ];
  if (edibleLiquid.any(t.contains)) return 'total';
  const inedible = [
    '罐头',
    '盐水',
    '卤水',
    '金枪鱼',
    '沙丁鱼',
    '橄榄',
    '泡菜',
    'canned',
    'in brine',
    'tuna',
    'sardine',
    'olives',
    'en conserva',
    'en salmuera',
    'atún',
    'atun',
  ];
  if (inedible.any(t.contains)) return 'drained';
  return 'total';
}
