import 'dart:convert';

import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';

/// Parsing of a pasted nutrition label: either the JSON an external AI
/// returned for a label photo, or plain OCR text (e.g. from an iOS
/// Shortcut running on-device text extraction). Everything is normalised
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
  'Muse',
];

/// Fixed prompt copied for the chosen AI. Asks for JSON only, per-100
/// values, null instead of guesses.
String nutritionLabelAiPrompt(String provider) =>
    '请读取我接下来发的这张食品营养标签照片，只输出一个 JSON 对象，不要任何解释文字、不要 Markdown 代码块。'
    '所有营养数值换算成每 100g（液体为每 100ml）的含量；标签上看不清或没有的字段填 null，不要猜。'
    'JSON 字段固定为：{"name":"产品名","brand":"品牌","barcode":"条码数字或null","unit":"g或ml",'
    '"per100":{"energyKcal":能量千卡,"energyKj":能量千焦,"fat":脂肪g,"saturatedFat":饱和脂肪g,'
    '"transFat":反式脂肪g,"carbohydrates":碳水化合物g,"sugars":糖g,"fiber":膳食纤维g,'
    '"protein":蛋白质g,"salt":盐g,"sodiumMg":钠mg,"potassiumMg":钾mg,"calciumMg":钙mg,'
    '"magnesiumMg":镁mg,"phosphorusMg":磷mg,"ironMg":铁mg,"zincMg":锌mg,'
    '"cholesterolMg":胆固醇mg,"vitaminCMg":维生素C mg,"vitaminDUg":维生素D µg,"dryResidueMg":干残渣mg,"bicarbonateMg":碳酸氢盐mg,"chlorideMg":氯化物mg}}。矿泉水标签若为mg/L，先除以10换算成每100ml再填。'
    '数值只写数字，不要带单位。';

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
    this.warnings = const [],
  });

  bool get hasAnyNutrient =>
      energyKcal100 != null ||
      carbohydrates100 != null ||
      fat100 != null ||
      proteins100 != null ||
      sugars100 != null ||
      salt100 != null ||
      sodiumMg100 != null ||
      potassiumMg100 != null ||
      calciumMg100 != null ||
      magnesiumMg100 != null ||
      phosphorusMg100 != null ||
      ironMg100 != null ||
      zincMg100 != null ||
      dryResidueMg100 != null ||
      bicarbonateMg100 != null ||
      chlorideMg100 != null;

  /// Merge onto [base] (the product being supplemented): parsed values
  /// win, everything else keeps the base value so supplementing never
  /// wipes nutrients the label paste did not mention.
  MealNutrimentsEntity toNutriments({MealNutrimentsEntity? base}) {
    final b = base ?? MealNutrimentsEntity.empty();
    // salt (g) = sodium (g) x 2.5; cross-fill when only one is known.
    var salt = salt100 ?? b.salt100;
    var sodium = sodiumMg100 ?? b.sodium100;
    salt ??= sodium == null ? null : sodium * 2.5 / 1000;
    sodium ??= salt == null ? null : salt * 400;
    return MealNutrimentsEntity(
      energyKcal100:
          energyKcal100 ??
          (energyKj100 == null ? b.energyKcal100 : energyKj100! / 4.184),
      carbohydrates100: carbohydrates100 ?? b.carbohydrates100,
      fat100: fat100 ?? b.fat100,
      proteins100: proteins100 ?? b.proteins100,
      sugars100: sugars100 ?? b.sugars100,
      saturatedFat100: saturatedFat100 ?? b.saturatedFat100,
      fiber100: fiber100 ?? b.fiber100,
      monounsaturatedFat100: b.monounsaturatedFat100,
      polyunsaturatedFat100: b.polyunsaturatedFat100,
      transFat100: transFat100 ?? b.transFat100,
      cholesterol100: cholesterolMg100 ?? b.cholesterol100,
      sodium100: sodium,
      salt100: salt,
      potassium100: potassiumMg100 ?? b.potassium100,
      magnesium100: magnesiumMg100 ?? b.magnesium100,
      calcium100: calciumMg100 ?? b.calcium100,
      iron100: ironMg100 ?? b.iron100,
      zinc100: zincMg100 ?? b.zinc100,
      phosphorus100: phosphorusMg100 ?? b.phosphorus100,
      vitaminA100: b.vitaminA100,
      vitaminC100: vitaminCMg100 ?? b.vitaminC100,
      vitaminD100: vitaminDUg100 ?? b.vitaminD100,
      vitaminB6100: b.vitaminB6100,
      vitaminB12100: b.vitaminB12100,
      niacin100: b.niacin100,
      dryResidue100: dryResidueMg100 ?? b.dryResidue100,
      bicarbonate100: bicarbonateMg100 ?? b.bicarbonate100,
      chloride100: chlorideMg100 ?? b.chloride100,
    );
  }
}

/// Parse pasted label text/JSON. Never throws; an unrecognisable paste
/// returns a label with no nutrients and a warning saying so.
ParsedNutritionLabel parseNutritionLabelPaste(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) {
    return const ParsedNutritionLabel(warnings: ['粘贴内容为空']);
  }
  final json = _tryExtractJson(trimmed);
  if (json != null) return _parseJsonMap(json);
  return _parseText(trimmed);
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
  void absorb(Map map) {
    for (final entry in map.entries) {
      final key = entry.key.toString();
      final value = entry.value;
      if (value is Map) {
        absorb(value);
      } else {
        flat.putIfAbsent(_normKey(key), () => value);
      }
    }
  }

  absorb(decoded);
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

ParsedNutritionLabel _parseJsonMap(Map<String, Object?> flat) {
  double? num(List<String> keys) {
    for (final key in keys) {
      final value = flat[_normKey(key)];
      final parsed = _toDouble(value);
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
  kcal ??= kjOut == null ? null : kjOut / 4.184;

  return ParsedNutritionLabel(
    name: str(['name', 'productName', 'product_name', 'nombre', '名称', '产品名']),
    brands: str(['brand', 'brands', 'marca', '品牌']),
    barcode: barcodeRaw?.replaceAll(RegExp(r'\D'), ''),
    unit: unitRaw == 'ml' || unitRaw == 'l'
        ? 'ml'
        : (unitRaw == 'g' ? 'g' : null),
    energyKcal100: kcal,
    energyKj100: kjOut ?? (kcal == null ? null : kcal * 4.184),
    carbohydrates100: num([
      'carbohydrates',
      'carbs',
      'hidratos',
      'hidratosDeCarbono',
      'carbohydrates_100g',
      '碳水',
      '碳水化合物',
    ]),
    sugars100: num(['sugars', 'sugar', 'azucares', 'sugars_100g', '糖']),
    fat100: num(['fat', 'grasas', 'fat_100g', '脂肪']),
    saturatedFat100: num([
      'saturatedFat',
      'grasasSaturadas',
      'saturated',
      'saturated-fat_100g',
      '饱和脂肪',
    ]),
    transFat100: num(['transFat', 'grasasTrans', '反式脂肪']),
    fiber100: num([
      'fiber',
      'fibre',
      'fibra',
      'fibraAlimentaria',
      'fiber_100g',
      '膳食纤维',
      '纤维',
    ]),
    proteins100: num([
      'protein',
      'proteins',
      'proteinas',
      'proteins_100g',
      '蛋白质',
      '蛋白',
    ]),
    salt100: num(['salt', 'sal', 'salt_100g', '盐']),
    sodiumMg100: num(['sodiumMg', 'sodium', 'sodio', '钠']),
    potassiumMg100: num(['potassiumMg', 'potassium', 'potasio', '钾']),
    calciumMg100: num(['calciumMg', 'calcium', 'calcio', '钙']),
    magnesiumMg100: num(['magnesiumMg', 'magnesium', 'magnesio', '镁']),
    phosphorusMg100: num(['phosphorusMg', 'phosphorus', 'fosforo', '磷']),
    ironMg100: num(['ironMg', 'iron', 'hierro', '铁']),
    zincMg100: num(['zincMg', 'zinc', 'cinc', '锌']),
    cholesterolMg100: num([
      'cholesterolMg',
      'cholesterol',
      'colesterol',
      '胆固醇',
    ]),
    vitaminCMg100: num(['vitaminCMg', 'vitaminC', 'vitaminaC', '维生素C']),
    vitaminDUg100: num(['vitaminDUg', 'vitaminD', 'vitaminaD', '维生素D']),
    dryResidueMg100: num(['dryResidueMg', 'dryResidue', 'residuoSeco', '干残渣']),
    bicarbonateMg100: num([
      'bicarbonateMg',
      'bicarbonate',
      'bicarbonatos',
      '碳酸氢盐',
    ]),
    chlorideMg100: num(['chlorideMg', 'chloride', 'cloruros', '氯化物']),
  );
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
    'saturadas',
    'ácidos grasos saturados',
    'acidos grasos saturados',
    'saturated fat',
    'saturates',
    '饱和脂肪',
    '饱和脂肪酸',
  ],
  'transFat': ['grasas trans', 'trans fat', '反式脂肪'],
  'fat': ['grasas', 'grasa', 'fat', '脂肪'],
  'sugars': [
    'de los cuales azúcares',
    'de los cuales azucares',
    'azúcares',
    'azucares',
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
  'vitaminDUg': ['vitamina d', 'vitamin d', '维生素d', '维d'],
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

ParsedNutritionLabel _parseText(String input) {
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
  kcal ??= kj == null ? null : kj / 4.184;
  kj ??= kcal == null ? null : kcal * 4.184;

  // OCR of mineral-water labels is messy: leader dots, bullets and
  // ellipses between name and value ("Magnesio (Mg) • …17,7",
  // "Cloruros (Cl) . .29,2"), and the value sometimes lands alone on
  // the line before or after its name ("68.1\nCalcio (Ca).").
  final lines = lower.split('\n');
  double? loneNumberOnLine(String line) {
    final match = RegExp(
      r'^[\s.·•…\-–—:=<>~≈]*(trazas|trace|微量|\d[\d.,]*)'
      r'[\s.·•…\-–—:=<>~≈]*(?:mg|g|µg|ug)?[\s.·•…]*$',
    ).firstMatch(line.trim());
    return match == null ? null : _parseNumberToken(match.group(1)!);
  }

  double? field(String key) {
    for (final label in _textLabels[key]!) {
      // Number (or "trazas") right after the label, allowing :, =, <, ~,
      // leader dots/bullets, "de los cuales" remnants and OCR spacing.
      // The lookahead stops plain "grasas" from stealing the
      // saturated-fat value, and "sal" from matching inside other words.
      // Separators only between label and number, so a missing value
      // cannot steal the next nutrient's number.
      final pattern = RegExp(
        '${RegExp.escape(label)}(?![a-záéíóúñ])'
        r'(?:\s*\([^)]*\))?(?:\s*a\s*\d+\s*°?c)?(?:\s*de los cuales)?'
        r'[\s.·•…\-–—:=<>~≈]*'
        r'(trazas|trace|微量|\d[\d.,]*)',
      );
      final match = pattern.firstMatch(lower);
      if (match != null) return _parseNumberToken(match.group(1)!);
      // Value alone on the line before/after the name line.
      for (var i = 0; i < lines.length; i++) {
        if (!lines[i].contains(label)) continue;
        if (i > 0) {
          final before = loneNumberOnLine(lines[i - 1]);
          if (before != null) return before;
        }
        if (i + 1 < lines.length) {
          final after = loneNumberOnLine(lines[i + 1]);
          if (after != null) return after;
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
    'vitaminDUg': field('vitaminDUg'),
    'dryResidueMg': field('dryResidueMg'),
    'bicarbonateMg': field('bicarbonateMg'),
    'chlorideMg': field('chlorideMg'),
  };

  // Basis: per 100 g/ml is the EU default. If the paste only gives
  // per-serving values with a serving weight, scale to per-100.
  final per100 = RegExp(r'(por|per|每)\s*100\s*(g|ml|克|毫升)?').hasMatch(lower);
  if (!per100) {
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
      warnings.add('标签为每份 ${servingGrams.toStringAsFixed(0)}g/ml，已换算为每100g/ml');
    }
  }

  // Mineral-water composition is per litre (mg/L, sometimes OCR'd as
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
    if (scaledAny) warnings.add('标签为 mg/L，已除以10换算为每100ml');
  }

  // Sodium on EU labels is sometimes in grams; a value under 10 with a
  // "g" right after it is grams, convert to mg.
  var sodiumMg = values['sodiumMg'];
  if (sodiumMg != null && sodiumMg < 10) {
    final sodiumGram = RegExp(
      r'(?:sodio|sodium|钠)\s*[:=]?\s*\d[\d.,]*\s*g\b',
    ).hasMatch(lower);
    if (sodiumGram) sodiumMg = sodiumMg * 1000;
  }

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
    warnings: warnings,
  );
  if (!label.hasAnyNutrient) {
    return ParsedNutritionLabel(
      name: label.name,
      barcode: label.barcode,
      unit: label.unit,
      warnings: [...warnings, '没有识别到营养数值，请检查粘贴内容，或在下方表单手动填写（可填 0）'],
    );
  }
  return label;
}
