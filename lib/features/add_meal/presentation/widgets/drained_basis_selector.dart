import 'dart:async';

import 'package:flutter/material.dart';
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
double? drainedRatioOf(Map<String, double>? extra) {
  final r = extra?['drainedRatio'];
  return (r != null && r > 0 && r < 100) ? r : null;
}

MealNutrimentsEntity _scaled(MealNutrimentsEntity n, double f) {
  double? s(double? v) => v == null ? null : v * f;
  const markers = {'drainedBasis', 'drainedBasisAssumed', 'drainedRatio'};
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
  const DrainedBasisSelector({
    super.key,
    required this.name,
    required this.pick,
    required this.onChanged,
    this.drainedRatio,
    this.onRatioChanged,
  });
  @override
  State<DrainedBasisSelector> createState() => _DrainedBasisSelectorState();
}

class _DrainedBasisSelectorState extends State<DrainedBasisSelector> {
  late final TextEditingController _ratioController = TextEditingController(
    text: widget.drainedRatio == null
        ? ''
        : widget.drainedRatio!.toStringAsFixed(
            widget.drainedRatio! % 1 == 0 ? 0 : 1,
          ),
  );

  Timer? _ratioDebounce;
  final FocusNode _ratioFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    // Emit the settled ratio on focus loss, not per keystroke:
    // "7" on the way to "70" must not persist/rescale as ratio 7.
    _ratioFocus.addListener(() {
      if (!_ratioFocus.hasFocus) _emitRatio();
    });
  }

  void _emitRatio() {
    _ratioDebounce?.cancel();
    widget.onRatioChanged?.call(
      double.tryParse(_ratioController.text.trim().replaceAll(',', '.')),
    );
  }

  @override
  void didUpdateWidget(DrainedBasisSelector old) {
    super.didUpdateWidget(old);
    if (widget.drainedRatio != old.drainedRatio &&
        !_ratioFocus.hasFocus) {
      _ratioController.text = widget.drainedRatio == null
          ? ''
          : widget.drainedRatio!.toStringAsFixed(
              widget.drainedRatio! % 1 == 0 ? 0 : 1,
            );
    }
  }

  @override
  void dispose() {
    _ratioDebounce?.cancel();
    _ratioFocus.dispose();
    _ratioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          identifier: 'drained-basis-selector',
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'total',
                label: Text(
                  '含液体总重',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ButtonSegment(
                value: 'drained',
                label: Text(
                  '沥干重',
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
              ? '每100口径为默认假设（可食液体按总重、不可食按沥干），标签明示时请改选。'
              : '每100口径已按你的选择（标签明示优先）。',
          softWrap: true,
        ),
        const SizedBox(height: 8),
        if (widget.onRatioChanged != null)
          Semantics(
            identifier: 'drained-ratio-input',
            child: TextField(
              controller: _ratioController,
              focusNode: _ratioFocus,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: '沥干率 g/100g总重',
                helperText: '标签有才填；填了改选时按因子重算，不填不臆造',
                helperMaxLines: 2,
              ),
              onChanged: (_) {
                _ratioDebounce?.cancel();
                _ratioDebounce = Timer(
                  const Duration(milliseconds: 800),
                  _emitRatio,
                );
              },
              onEditingComplete: _emitRatio,
            ),
          ),
      ],
    );
  }
}
