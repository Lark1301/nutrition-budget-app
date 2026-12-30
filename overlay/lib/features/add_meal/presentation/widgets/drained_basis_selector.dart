import 'dart:async';

import 'package:flutter/material.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';

/// fix26.1: stored basis wins (0=total is a real choice, not
/// absent); only absent falls back to the name default
/// (edible liquid -> total, inedible -> drained).
String drainedBasisPickFor(Map<String, double>? extra, String name) {
  final stored = extra?['drainedBasis'];
  if (stored != null) return stored > 0 ? 'drained' : 'total';
  return drainedBasisDefault(name);
}

bool drainedBasisIsAssumed(Map<String, double>? extra) =>
    extra?['drainedBasis'] == null || (extra?['drainedBasisAssumed'] ?? 0) > 0;

/// Drained grams per 100 g total weight, when the label/user
/// supplied it. Null = unknown; no factor is invented.
/// fix26.6 GY: user enters label net + drained grams; app
/// computes ratio. Either missing/invalid -> null, never invented.
double? drainedRatioFromGrams(double? netGrams, double? drainedGrams) {
  if (netGrams == null || drainedGrams == null) return null;
  if (netGrams <= 0 || drainedGrams <= 0 || drainedGrams >= netGrams) {
    return null;
  }
  return drainedGrams / netGrams * 100;
}

double? drainedRatioOf(Map<String, double>? extra) {
  final r = extra?['drainedRatio'];
  return (r != null && r > 0 && r < 100) ? r : null;
}

MealNutrimentsEntity _scaled(MealNutrimentsEntity n, double f) {
  double? s(double? v) => v == null ? null : v * f;
  const markers = {
    'drainedBasis',
    'drainedBasisAssumed',
    'drainedRatio',
    'drainedNetGrams',
    'drainedGrams',
  };
  return MealNutrimentsEntity(
    energyKcal100: s(n.energyKcal100),
    carbohydrates100: s(n.carbohydrates100),
    fat100: s(n.fat100),
    proteins100: s(n.proteins100),
    sugars100: s(n.sugars100),
    saturatedFat100: s(n.saturatedFat100),
    fiber100: s(n.fiber100),
    monounsaturatedFat100: s(n.monounsaturatedFat100),
    polyunsaturatedFat100: s(n.polyunsaturatedFat100),
    transFat100: s(n.transFat100),
    cholesterol100: s(n.cholesterol100),
    sodium100: s(n.sodium100),
    salt100: s(n.salt100),
    potassium100: s(n.potassium100),
    magnesium100: s(n.magnesium100),
    calcium100: s(n.calcium100),
    iron100: s(n.iron100),
    zinc100: s(n.zinc100),
    phosphorus100: s(n.phosphorus100),
    vitaminA100: s(n.vitaminA100),
    vitaminC100: s(n.vitaminC100),
    vitaminD100: s(n.vitaminD100),
    vitaminB6100: s(n.vitaminB6100),
    vitaminB12100: s(n.vitaminB12100),
    niacin100: s(n.niacin100),
    dryResidue100: s(n.dryResidue100),
    bicarbonate100: s(n.bicarbonate100),
    chloride100: s(n.chloride100),
    extraNutrients100: n.extraNutrients100 == null
        ? null
        : {
            for (final e in n.extraNutrients100!.entries)
              e.key: (markers.contains(e.key) || e.key.startsWith('lodOpen:'))
                  ? e.value
                  : e.value * f,
          },
    estimatedNutrientIds: n.estimatedNutrientIds,
    saltSodiumBasis: n.saltSodiumBasis,
  );
}

/// Apply a user pick (fix26.2): marker+ratio persisted, assumption
/// cleared, and when the basis actually changes and the drained
/// ratio is known, every per-100 value is rescaled by the factor
/// (total->drained x100/ratio, drained->total x ratio/100), so
/// detail/edit totals really recalculate. Same-basis re-pick
/// never rescales twice. Unknown ratio: marker only, no invented
/// factor. Caller setState()s / saves the returned meal.
/// fix26.3: factor to rescale field values when the basis pick
/// changes (1 = no change / ratio unknown, never invented).
double drainedRescaleFactor({
  required String current,
  required String pick,
  required double? ratio,
}) {
  if (current == pick || ratio == null || ratio <= 0 || ratio >= 100) {
    return 1;
  }
  return pick == 'drained' ? 100 / ratio : ratio / 100;
}

/// Scale one form field's text by [factor], preserving a
/// detection-limit prefix (<1 / ≤1) and blank=unknown.
String scaleDrainedFieldText(String text, double factor) {
  final t = text.trim();
  if (t.isEmpty || factor == 1) return text;
  final prefix = (t.startsWith('<') || t.startsWith('≤')) ? t[0] : '';
  final v = double.tryParse(
    t.substring(prefix.length).trim().replaceAll(',', '.'),
  );
  if (v == null) return text;
  final scaled = v * factor;
  var s = scaled.toStringAsFixed(3);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  return '$prefix$s';
}

/// fix26.4 single source for form rescaling: field values are
/// always derived from the ORIGIN caliber by one applied factor.
/// transition() returns the relative factor to apply to the
/// current field texts for any (pick, ratio) — order of picking
/// vs typing the ratio (incl. digit-by-digit "7"->"70" and later
/// ratio corrections) cannot double-scale or strand values.
class DrainedBasisFormState {
  DrainedBasisFormState({required this.originBasis});
  final String originBasis;
  double _applied = 1;
  String _fieldsBasis = '';
  String get fieldsBasis => _fieldsBasis.isEmpty ? originBasis : _fieldsBasis;

  double transition(String pick, double? ratio) {
    final desired = drainedRescaleFactor(
      current: originBasis,
      pick: pick,
      ratio: ratio,
    );
    final relative = desired / _applied;
    _applied = desired;
    // Fields only read against [pick] once a real factor was
    // applied, or the pick is the origin caliber itself.
    _fieldsBasis = (desired != 1 || pick == originBasis) ? pick : originBasis;
    return relative;
  }
}

MealEntity applyDrainedBasis(
  MealEntity meal,
  String pick, {
  double? drainedRatio,
  double? drainedNetGrams,
  double? drainedGrams,
}) {
  final extra = meal.nutriments.extraNutrients100;
  final current = drainedBasisPickFor(extra, meal.name ?? '');
  final ratio = (drainedRatio != null && drainedRatio > 0 && drainedRatio < 100)
      ? drainedRatio
      : drainedRatioOf(extra);
  var nutriments = meal.nutriments;
  if (pick != current && ratio != null) {
    nutriments = _scaled(
      nutriments,
      pick == 'drained' ? 100 / ratio : ratio / 100,
    );
  }
  nutriments = nutriments.copyWith(
    extraNutrients100: <String, double>{
      ...?nutriments.extraNutrients100,
      'drainedBasis': pick == 'drained' ? 1.0 : 0.0,
      'drainedRatio': ?ratio,
      'drainedNetGrams': ?drainedNetGrams,
      'drainedGrams': ?drainedGrams,
    }..remove('drainedBasisAssumed'),
  );
  return MealEntity(
    code: meal.code,
    name: meal.name,
    brands: meal.brands,
    thumbnailImageUrl: meal.thumbnailImageUrl,
    mainImageUrl: meal.mainImageUrl,
    url: meal.url,
    mealQuantity: meal.mealQuantity,
    mealUnit: meal.mealUnit,
    servingQuantity: meal.servingQuantity,
    servingUnit: meal.servingUnit,
    servingSize: meal.servingSize,
    nutriments: nutriments,
    source: meal.source,
    backendSource: meal.backendSource,
    machineTranslatedName: meal.machineTranslatedName,
    servingSizeIsLocalized: meal.servingSizeIsLocalized,
    portions: meal.portions,
    portionsUnavailable: meal.portionsUnavailable,
    localImagePath: meal.localImagePath,
    detailed: meal.detailed,
  );
}

/// fix26: shared drained/total basis selector (paste/edit/quick-add).
/// fix26.2: optional drained-ratio entry (g drained per 100 g
/// total) so a basis switch can rescale numerics by the factor.
class DrainedBasisSelector extends StatefulWidget {
  final String name;
  final String? pick;
  final ValueChanged<String> onChanged;
  final double? drainedRatio;
  final ValueChanged<double?>? onRatioChanged;
  final double? drainedNetGrams;
  final double? drainedGrams;
  final void Function(double?, double?)? onGramsChanged;
  const DrainedBasisSelector({
    super.key,
    required this.name,
    required this.pick,
    required this.onChanged,
    this.drainedRatio,
    this.onRatioChanged,
    this.drainedNetGrams,
    this.drainedGrams,
    this.onGramsChanged,
  });
  @override
  State<DrainedBasisSelector> createState() => _DrainedBasisSelectorState();
}

class _DrainedBasisSelectorState extends State<DrainedBasisSelector> {
  late final _netController = TextEditingController(
    text: _fmt(widget.drainedNetGrams),
  );
  late final _drainedController = TextEditingController(
    text: _fmt(widget.drainedGrams),
  );
  Timer? _debounce;
  final _netFocus = FocusNode();
  final _drainedFocus = FocusNode();

  static String _fmt(double? v) =>
      v == null ? '' : v.toStringAsFixed(v % 1 == 0 ? 0 : 1);

  double? get _net =>
      double.tryParse(_netController.text.trim().replaceAll(',', '.'));
  double? get _drained =>
      double.tryParse(_drainedController.text.trim().replaceAll(',', '.'));
  double? get _ratio => drainedRatioFromGrams(_net, _drained);

  @override
  void initState() {
    super.initState();
    for (final f in [_netFocus, _drainedFocus]) {
      f.addListener(() {
        if (!f.hasFocus) _emit();
      });
    }
  }

  void _emit() {
    _debounce?.cancel();
    // Missing either gram value: ratio unknown, never invented.
    // Old stored drainedRatio stays compatible via widget value
    // until both grams are entered.
    if (_netController.text.trim().isEmpty &&
        _drainedController.text.trim().isEmpty) {
      return;
    }
    widget.onGramsChanged?.call(_net, _drained);
    widget.onRatioChanged?.call(_ratio);
  }

  void _changed() {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 800), _emit);
  }

  @override
  void didUpdateWidget(DrainedBasisSelector old) {
    super.didUpdateWidget(old);
    // fix26.7: paste-filled grams must show (controllers were init-only).
    if (widget.drainedNetGrams != old.drainedNetGrams) {
      _netController.text = _fmt(widget.drainedNetGrams);
    }
    if (widget.drainedGrams != old.drainedGrams) {
      _drainedController.text = _fmt(widget.drainedGrams);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _netFocus.dispose();
    _drainedFocus.dispose();
    _netController.dispose();
    _drainedController.dispose();
    super.dispose();
  }

  Widget _gramsField(
    TextEditingController c,
    FocusNode f,
    String label,
    String id,
  ) {
    return Semantics(
      identifier: id,
      child: TextField(
        controller: c,
        focusNode: f,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          contentPadding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
        ),
        onChanged: (_) => _changed(),
        onEditingComplete: _emit,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ratio = _ratio ?? widget.drainedRatio;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          identifier: 'drained-basis-selector',
          child: SegmentedButton<String>(
            segments: [
              ButtonSegment(
                value: 'total',
                label: Text(
                  uiText(
                    Localizations.localeOf(context),
                    zh: '含液体总重',
                    hant: '含液體總重',
                    es: 'Total c/ líquido',
                    en: 'Total incl. liquid',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ButtonSegment(
                value: 'drained',
                label: Text(
                  uiText(
                    Localizations.localeOf(context),
                    zh: '沥干重',
                    hant: '瀝乾重',
                    es: 'Escurrido',
                    en: 'Drained',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
            selected: {widget.pick ?? drainedBasisDefault(widget.name)},
            onSelectionChanged: (s) => widget.onChanged(s.first),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.pick == null
              ? uiText(
                  Localizations.localeOf(context),
                  zh: '每100口径为默认假设（可食液体按总重、不可食按沥干），标签明示时请改选。',
                  hant: '每100口徑為預設假設（可食液體按總重、不可食按瀝乾），標籤明示時請改選。',
                  es: 'La base por 100 es una suposición por defecto (líquido comestible por peso total; no comestible, escurrido). Cámbiala si la etiqueta lo indica.',
                  en: 'The per-100 basis is a default assumption (edible liquid by total weight, inedible drained). Change it if the label says otherwise.',
                )
              : uiText(
                  Localizations.localeOf(context),
                  zh: '每100口径已按你的选择（标签明示优先）。',
                  hant: '每100口徑已按你的選擇（標籤明示優先）。',
                  es: 'Base por 100 según tu elección (la etiqueta manda).',
                  en: 'Per-100 basis set by your choice (label wording wins).',
                ),
          softWrap: true,
        ),
        if (widget.onRatioChanged != null) ...[
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, c) {
              final net = _gramsField(
                _netController,
                _netFocus,
                uiText(
                  Localizations.localeOf(context),
                  zh: '净含量 g',
                  hant: '淨含量 g',
                  es: 'Peso neto g',
                  en: 'Net weight g',
                ),
                'drained-net-grams-input',
              );
              final dr = _gramsField(
                _drainedController,
                _drainedFocus,
                uiText(
                  Localizations.localeOf(context),
                  zh: '沥干重 g',
                  hant: '瀝乾重 g',
                  es: 'Peso escurrido g',
                  en: 'Drained weight g',
                ),
                'drained-grams-input',
              );
              return c.maxWidth < 360
                  ? Column(children: [net, const SizedBox(height: 8), dr])
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: net),
                        const SizedBox(width: 12),
                        Expanded(child: dr),
                      ],
                    );
            },
          ),
          const SizedBox(height: 4),
          Text(
            ratio == null
                ? uiText(
                    Localizations.localeOf(context),
                    zh: '标签有净含量和沥干重才填；缺一不编沥干率',
                    hant: '標籤有淨含量和瀝乾重才填；缺一不編瀝乾率',
                    es: 'Rellena solo si la etiqueta da peso neto y escurrido; sin uno no se inventa la proporción.',
                    en: 'Fill in only if the label gives net and drained weights; with either missing no ratio is invented.',
                  )
                : uiText(
                    Localizations.localeOf(context),
                    zh: '沥干率 ${ratio.toStringAsFixed(1)} g/100g总重（自动算）',
                    hant: '瀝乾率 ${ratio.toStringAsFixed(1)} g/100g總重（自動算）',
                    es: 'Proporción escurrida: ${ratio.toStringAsFixed(1)} g/100 g total (calculada)',
                    en: 'Drained ratio: ${ratio.toStringAsFixed(1)} g/100 g total (calculated)',
                  ),
            softWrap: true,
          ),
        ],
      ],
    );
  }
}
