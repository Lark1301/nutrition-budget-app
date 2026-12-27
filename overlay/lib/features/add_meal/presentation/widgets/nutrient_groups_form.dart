import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/custom_text_input_formatter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/util/nutrient_plausibility.dart';

String _t(
  BuildContext context, {
  required String zh,
  required String hant,
  required String es,
  required String en,
}) =>
    uiText(Localizations.localeOf(context), zh: zh, hant: hant, es: es, en: en);

/// Controllers for every catalog field, keyed by nutrientId. Screens
/// own the map (create via [createNutrientControllers], dispose via
/// [disposeNutrientControllers]) so the same grouped form can sit in
/// the paste-label confirmation, the edit-meal form and quick-add.
/// Selected entry unit per nutrientId (GY 2026-12-22 unit choice):
/// g/mg/µg and ml/l convert automatically to the canonical stored
/// unit, so a label in mg never needs manual ÷1000. Reset whenever
/// controllers are created/refilled.
final Map<String, String> nutrientEntryUnits = {};

const _massFactors = {'g': 1.0, 'mg': 0.001, 'µg': 0.000001};
const _volumeFactors = {'ml': 1.0, 'mL': 1.0, 'l': 1000.0, 'L': 1000.0};

/// Selectable entry units for a canonical [unit]; empty = fixed.
List<String> selectableUnitsFor(String unit) {
  if (_massFactors.containsKey(unit)) return const ['g', 'mg', 'µg'];
  if (_volumeFactors.containsKey(unit)) return const ['ml', 'l'];
  if (unit == 'kcal') return const ['kcal', 'kJ'];
  return const [];
}

double _toCanonical(double v, String from, String canonical) {
  if (from == canonical) return v;
  if (_massFactors.containsKey(from) && _massFactors.containsKey(canonical)) {
    return v * _massFactors[from]! / _massFactors[canonical]!;
  }
  if (_volumeFactors.containsKey(from) &&
      _volumeFactors.containsKey(canonical)) {
    return v * _volumeFactors[from]! / _volumeFactors[canonical]!;
  }
  if (from == 'kJ' && canonical == 'kcal') return v / 4.184;
  if (from == 'kcal' && canonical == 'kJ') return v * 4.184;
  return v;
}

/// Catalog values as the form displays them. Storage keeps vitaminD
/// as the unspecified remainder only (D2/D3 in extra), but the parent
/// field shows the TOTAL (remainder + D2 + D3) — filling it with the
/// bare remainder made the capture step clamp a remainder smaller
/// than the split to 0 and lose it (audit 2026-12-22 §12). An explicit
/// preformed vitamin A held only in extra (food-library entries) is
/// shown too; the catalog mapping would otherwise overwrite it with
/// the null legacy slot.
Map<String, double?> _displayValues(MealNutrimentsEntity n) {
  final values = nutrientValuesFromEntity(n);
  final dParts = [values['vitaminD'], values['vitaminD2'], values['vitaminD3']];
  if (dParts.any((v) => v != null)) {
    values['vitaminD'] = dParts.fold<double>(0, (sum, v) => sum + (v ?? 0));
  }
  values['vitaminAPreformed'] ??= n.extraNutrients100?['vitaminAPreformed'];
  // Folate parent shows the DFE TOTAL (food part + 1.7 x
  // synthetic), like labels print it; storage keeps the food
  // part only and readNutrientControllers deducts back
  // (BUILD-14 double-count guard).
  final folateFood = values['folateDFE'];
  final folateSynthetic = values['folicAcidSynthetic'];
  if (folateFood != null || folateSynthetic != null) {
    values['folateDFE'] = folateDfeTotal(folateFood ?? 0, folateSynthetic ?? 0);
  }
  return values;
}

Map<String, TextEditingController> createNutrientControllers(
  MealNutrimentsEntity? initial,
) {
  nutrientEntryUnits.clear();
  final values = initial == null
      ? const <String, double?>{}
      : _displayValues(initial);
  return {
    for (final def in nutrientFieldCatalog)
      def.id: TextEditingController(text: formatNutrientValue(values[def.id])),
  };
}

void disposeNutrientControllers(
  Map<String, TextEditingController> controllers,
) {
  for (final controller in controllers.values) {
    controller.dispose();
  }
}

/// Refill [controllers] from [n] (parsed paste / reopened meal). Fields
/// the entity does not know become blank, never 0.
void fillNutrientControllers(
  Map<String, TextEditingController> controllers,
  MealNutrimentsEntity n,
) {
  nutrientEntryUnits.clear();
  final values = _displayValues(n);
  for (final def in nutrientFieldCatalog) {
    controllers[def.id]?.text = formatNutrientValue(values[def.id]);
  }
}

/// Read the form back as catalog values. Blank = unknown (null), an
/// explicit 0 stays 0. [excludeIds] are omitted entirely so partial
/// forms preserve those nutrients from the base entity.
Map<String, double?> readNutrientControllers(
  Map<String, TextEditingController> controllers, {
  Set<String> excludeIds = const {},
}) {
  final values = <String, double?>{
    for (final def in nutrientFieldCatalog)
      if (!excludeIds.contains(def.id))
        def.id: () {
          final v = double.tryParse(
            (controllers[def.id]?.text ?? '').trim().replaceAll(',', '.'),
          );
          if (v == null) return null;
          return _toCanonical(
            v,
            nutrientEntryUnits[def.id] ?? def.unit,
            def.unit,
          );
        }(),
  };
  // Parent shows the total; storage keeps only the unspecified
  // remainder so D2/D3 are never counted twice. A parent value
  // SMALLER than the split cannot be a total containing it, so it is
  // the unspecified remainder itself and is kept, never dropped
  // (audit 2026-12-22 §12: remainder < split was clamped away).
  final dSplit = (values['vitaminD2'] ?? 0) + (values['vitaminD3'] ?? 0);
  if (dSplit > 0 && values['vitaminD'] != null) {
    final total = values['vitaminD']!;
    values['vitaminD'] = total > dSplit
        ? total - dSplit
        : total < dSplit
        ? total
        : null;
  }
  // Folate parent is the DFE total; storage is the food part
  // (BUILD-14). Deduct 1.7 x synthetic so the adapter's
  // synthesis does not count the synthetic part twice. Only
  // when both fields were supplied: a lone parent value with
  // no synthetic part is already the food part (= total).
  final folateSynthetic = values['folicAcidSynthetic'];
  if (folateSynthetic != null &&
      folateSynthetic > 0 &&
      values['folateDFE'] != null) {
    values['folateDFE'] = folateFoodPartFromDfeTotal(
      values['folateDFE']!,
      folateSynthetic,
    );
  }
  return values;
}

/// Parent -> children (GY 2026-12-22): children default folded
/// under the parent, parent auto-sums children, counted once.
/// vitaminD = unspecified + D2 + D3 (stored vitaminD is the
/// unspecified remainder only, adapter adds the split);
/// niacinNE = tryptophan part + nicotinamide + nicotinic acid;
/// sodium <-> salt is a unit conversion (sodium canonical);
/// folateDFE parent is the DFE total = food part + 1.7 x
/// synthetic folic acid (storage keeps the food part);
/// vitamin A preformed/carotenoids are grouped only (different
/// units, never summed).
const nutrientParentChildren = <String, List<String>>{
  // Salt is the parent (labels print sal); sodium is its child,
  // auto-converted (salt = sodium x 2.5), judgement still on sodium.
  'salt': ['sodium'],
  'vitaminAPreformed': ['carotenoids'],
  'vitaminD': ['vitaminD2', 'vitaminD3'],
  'niacinNE': ['nicotinamide', 'nicotinicAcid'],
  'folateDFE': ['folicAcidSynthetic'],
};

final nutrientChildParent = <String, String>{
  for (final e in nutrientParentChildren.entries)
    for (final c in e.value) c: e.key,
};

String formatNutrientValue(double? value) {
  if (value == null) return '';
  return double.parse(value.toStringAsFixed(4)).toString();
}

/// The 1–7 level nutrient entry form: macro / mineral / vitamin / other
/// groups, each collapsible so the form never becomes one long wall.
/// Macro starts open (the fields most labels carry); the rest start
/// folded and show how many of their fields already hold a value.
class NutrientGroupsForm extends StatefulWidget {
  final Map<String, TextEditingController> controllers;

  /// Fields rendered elsewhere on the host screen (energy, carbs…).
  final Set<String> excludeIds;

  /// Helper under every field, e.g. the per-100 basis note.
  final String? helperText;

  /// NutrientIds whose value is a declared estimate, not measured.
  final Set<String> estimatedIds;

  /// Called with the full mark set whenever a toggle changes.
  final ValueChanged<Set<String>>? onEstimatedChanged;

  const NutrientGroupsForm({
    super.key,
    required this.controllers,
    this.excludeIds = const {},
    this.helperText,
    this.estimatedIds = const {},
    this.onEstimatedChanged,
  });

  @override
  State<NutrientGroupsForm> createState() => _NutrientGroupsFormState();
}

class _NutrientGroupsFormState extends State<NutrientGroupsForm> {
  late Set<String> _estimatedIds;
  final Map<String, String> _units = {};

  Map<String, TextEditingController> get controllers => widget.controllers;
  Set<String> get excludeIds => widget.excludeIds;
  String? get helperText => widget.helperText;

  /// Salt and sodium are one quantity in two units (salt = sodium
  /// x 2.5): marking either as estimated marks both, otherwise the
  /// unmarked twin was judged as measured (audit 2026-12-22 §12).
  static Set<String> _linkSaltSodium(Set<String> ids) {
    final out = {...ids};
    if (out.contains('salt') || out.contains('sodium')) {
      out.addAll(const ['salt', 'sodium']);
    }
    return out;
  }

  @override
  void initState() {
    super.initState();
    _estimatedIds = _linkSaltSodium(widget.estimatedIds);
  }

  @override
  void didUpdateWidget(NutrientGroupsForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    // External refill (paste parse / reopened meal) replaces marks.
    final incoming = _linkSaltSodium(widget.estimatedIds);
    if (oldWidget.estimatedIds != widget.estimatedIds &&
        !_sameSet(_estimatedIds, incoming)) {
      _estimatedIds = incoming;
      _restsCaptured = false; // external refill: recapture remainders
    }
  }

  bool _sameSet(Set<String> a, Set<String> b) =>
      a.length == b.length && a.containsAll(b);

  void _toggleEstimated(String id, bool estimated) {
    setState(() {
      // Salt/sodium toggle together (one quantity, two units).
      final ids = (id == 'salt' || id == 'sodium')
          ? const ['salt', 'sodium']
          : [id];
      if (estimated) {
        _estimatedIds.addAll(ids);
      } else {
        _estimatedIds.removeAll(ids);
      }
    });
    widget.onEstimatedChanged?.call({..._estimatedIds});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: Dimens.spacing8),
          child: Text(
            _t(
              context,
              zh: '标签没写、靠估算填的数值，点该行右侧「估算」标记：估算值不算实测、不参与判定，单独另计。',
              hant: '標籤沒寫、靠估算填的數值，點該行右側「估算」標記：估算值不算實測、不參與判定，單獨另計。',
              es: 'Para valores no impresos en la etiqueta y estimados, marca «estimado» a la derecha: no cuentan como medidos ni entran en el juicio.',
              en: 'For values not on the label that you estimate, tap the Estimate mark on the right: estimates are not measured values and never enter the judgement.',
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        for (final group in NutrientFieldGroup.values)
          _buildGroup(context, group),
      ],
    );
  }

  static final _canonicalUnits = {
    for (final def in nutrientFieldCatalog) def.id: def.unit,
  };

  /// Field value in the canonical stored unit, honouring the entry
  /// unit the user picked for that field — parent/child sync must
  /// not add mg to µg raw (audit 2026-12-22 §12).
  double? _val(String id) {
    final raw = double.tryParse(
      (controllers[id]?.text ?? '').trim().replaceAll(',', '.'),
    );
    if (raw == null) return null;
    final canonical = _canonicalUnits[id] ?? '';
    return _toCanonical(raw, nutrientEntryUnits[id] ?? canonical, canonical);
  }

  /// Write a canonical-unit value back into a field, expressed in
  /// that field's selected entry unit.
  void _writeVal(String id, double? canonicalValue) {
    if (canonicalValue == null) {
      controllers[id]?.text = '';
      return;
    }
    final canonical = _canonicalUnits[id] ?? '';
    final entry = nutrientEntryUnits[id] ?? canonical;
    controllers[id]?.text = formatNutrientValue(
      _toCanonical(canonicalValue, canonical, entry),
    );
  }

  // Unspecified remainders captured so parent = remainder + children.
  double _dRest = 0;
  double _niacinRest = 0;
  // Food-folate part behind the DFE-total parent field.
  double _folateRest = 0;
  // The user typed the DFE total themselves (label order:
  // total first, synthetic part second). While set, editing
  // the synthetic part keeps the typed total and re-derives
  // the food part, instead of stacking 1.7x on top of a total
  // that already contains it.
  bool _folateTotalTyped = false;
  bool _restsCaptured = false;

  void _captureRests() {
    final dSplit = (_val('vitaminD2') ?? 0) + (_val('vitaminD3') ?? 0);
    final dTotal = _val('vitaminD');
    // Parent is filled with the total (remainder + split). A parent
    // value smaller than the split is a bare remainder that reached
    // the form without the total conversion — keep it as the
    // remainder instead of clamping it to 0 and losing it.
    _dRest = dTotal == null
        ? 0
        : dTotal >= dSplit
        ? dTotal - dSplit
        : dTotal;
    final nSplit = (_val('nicotinamide') ?? 0) + (_val('nicotinicAcid') ?? 0);
    final nTotal = _val('niacinNE');
    _niacinRest = nTotal == null
        ? 0
        : (nSplit > 0 ? (nTotal - nSplit).clamp(0, double.infinity) : nTotal);
    final folateTotal = _val('folateDFE');
    final folateSynthetic = _val('folicAcidSynthetic') ?? 0;
    _folateRest = folateTotal == null
        ? 0
        : folateSynthetic > 0
        ? folateFoodPartFromDfeTotal(folateTotal, folateSynthetic)
        : folateTotal;
    _restsCaptured = true;
    _syncParent('vitaminD');
    _syncParent('niacinNE');
    _syncParent('folateDFE');
  }

  void _syncParent(String parent) {
    if (parent == 'vitaminD') {
      final total =
          _dRest + (_val('vitaminD2') ?? 0) + (_val('vitaminD3') ?? 0);
      _writeVal('vitaminD', total > 0 ? total : null);
    } else if (parent == 'niacinNE') {
      final total =
          _niacinRest +
          (_val('nicotinamide') ?? 0) +
          (_val('nicotinicAcid') ?? 0);
      _writeVal('niacinNE', total > 0 ? total : null);
    } else if (parent == 'folateDFE') {
      final total = folateDfeTotal(
        _folateRest,
        _val('folicAcidSynthetic') ?? 0,
      );
      _writeVal('folateDFE', total > 0 ? total : null);
    }
  }

  void _onFieldChanged(String id) {
    if (!_restsCaptured) _captureRests();
    switch (id) {
      case 'vitaminD2':
      case 'vitaminD3':
        _syncParent('vitaminD');
      case 'vitaminD':
        final split = (_val('vitaminD2') ?? 0) + (_val('vitaminD3') ?? 0);
        _dRest = ((_val('vitaminD') ?? 0) - split).clamp(0, double.infinity);
      case 'nicotinamide':
      case 'nicotinicAcid':
        _syncParent('niacinNE');
      case 'niacinNE':
        final split =
            (_val('nicotinamide') ?? 0) + (_val('nicotinicAcid') ?? 0);
        _niacinRest = ((_val('niacinNE') ?? 0) - split).clamp(
          0,
          double.infinity,
        );
      case 'folicAcidSynthetic':
        final typedTotal = _val('folateDFE');
        final synthetic = _val('folicAcidSynthetic') ?? 0;
        if (_folateTotalTyped &&
            typedTotal != null &&
            typedTotal >= 1.7 * synthetic) {
          _folateRest = folateFoodPartFromDfeTotal(typedTotal, synthetic);
        } else {
          _syncParent('folateDFE');
        }
      case 'folateDFE':
        _folateTotalTyped = true;
        _folateRest = folateFoodPartFromDfeTotal(
          _val('folateDFE') ?? 0,
          _val('folicAcidSynthetic') ?? 0,
        );
      case 'sodium':
        final v = _val('sodium');
        _writeVal('salt', v == null ? null : v * 2.5 / 1000);
      case 'salt':
        final v = _val('salt');
        _writeVal('sodium', v == null ? null : v * 400);
    }
    setState(() {});
  }

  Widget _buildField(BuildContext context, NutrientFieldDef def) {
    // Top padding: the floating label straddles the field's top border,
    // half of it above the box. Without headroom the ExpansionTile (and
    // the previous field) clips it — first-row and saturated-fat labels
    // showed cut in half on device (GY 2026-12-22).
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: Dimens.spacing12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Semantics(
              identifier: 'nutrient-field-${def.id}',
              child: TextFormField(
                controller: controllers[def.id],
                inputFormatters: CustomTextInputFormatter.doubleOnly(
                  maxDecimals: 4,
                ),
                onChanged: (_) => _onFieldChanged(def.id),
                decoration: InputDecoration(
                  labelText: budgetNutrientName(
                    Localizations.localeOf(context),
                    def.id,
                  ),
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  contentPadding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
                  suffixIcon: selectableUnitsFor(def.unit).isEmpty
                      ? null
                      : DropdownButton<String>(
                          // Canonical 'mL'/'L' must match item values.
                          value: (_units[def.id] ?? def.unit).toLowerCase(),
                          underline: const SizedBox.shrink(),
                          items: [
                            for (final u in selectableUnitsFor(def.unit))
                              DropdownMenuItem(value: u, child: Text(u)),
                          ],
                          onChanged: (u) {
                            if (u == null) return;
                            setState(() {
                              _units[def.id] = u;
                              nutrientEntryUnits[def.id] = u;
                            });
                          },
                        ),
                  suffixText: selectableUnitsFor(def.unit).isEmpty
                      ? def.unit
                      : null,
                  errorText:
                      isImpossiblePer100(
                        double.tryParse(
                          (controllers[def.id]?.text ?? '').replaceAll(
                            ',',
                            '.',
                          ),
                        ),
                        _units[def.id] ?? def.unit,
                      )
                      ? _t(
                          context,
                          zh: '超过100g/100g，不可能值，数据异常',
                          hant: '超過100g/100g，不可能值，資料異常',
                          es: 'Más de 100 g/100 g: imposible, dato erróneo',
                          en: 'Over 100 g/100 g — impossible value',
                        )
                      : null,
                  helperText: helperText,
                  // Filled style: with an outline border the floated
                  // label straddles the top edge and reads as cut in
                  // half (GY 2026-12-22); underline border keeps the
                  // label fully inside the filled box.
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
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
            ),
          ),
          const SizedBox(width: Dimens.spacing8),
          Semantics(
            identifier: 'nutrient-estimated-toggle-${def.id}',
            child: FilterChip(
              label: Text(
                _t(
                  context,
                  zh: '估算',
                  hant: '估算',
                  es: 'Estimado',
                  en: 'Estimate',
                ),
              ),
              selected: _estimatedIds.contains(def.id),
              onSelected: (selected) => _toggleEstimated(def.id, selected),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroup(BuildContext context, NutrientFieldGroup group) {
    if (!_restsCaptured) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_restsCaptured) setState(_captureRests);
      });
    }
    final defs = nutrientFieldCatalog
        .where((def) => def.group == group && !excludeIds.contains(def.id))
        .toList();
    if (defs.isEmpty) return const SizedBox.shrink();
    final filled = defs
        .where((def) => (controllers[def.id]?.text.trim() ?? '').isNotEmpty)
        .length;
    NutrientFieldDef? byId(String id) {
      for (final d in defs) {
        if (d.id == id) return d;
      }
      return null;
    }

    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      initiallyExpanded: group == NutrientFieldGroup.macro,
      title: Text(
        switch (group) {
          NutrientFieldGroup.macro => _t(
            context,
            zh: '宏量与能量',
            hant: '宏量與能量',
            es: 'Macros y energía',
            en: 'Macros & energy',
          ),
          NutrientFieldGroup.mineral => _t(
            context,
            zh: '矿物质',
            hant: '礦物質',
            es: 'Minerales',
            en: 'Minerals',
          ),
          NutrientFieldGroup.vitamin => _t(
            context,
            zh: '维生素',
            hant: '維生素',
            es: 'Vitaminas',
            en: 'Vitamins',
          ),
          NutrientFieldGroup.other => _t(
            context,
            zh: '其他（咖啡因/酒精/污染物等）',
            hant: '其他（咖啡因/酒精/污染物等）',
            es: 'Otros (cafeína/alcohol/contaminantes)',
            en: 'Other (caffeine/alcohol/contaminants)',
          ),
        },
        style: Theme.of(
          context,
        ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        filled == 0
            ? _t(
                context,
                zh: '共 ${defs.length} 项，未填',
                hant: '共 ${defs.length} 項，未填',
                es: '${defs.length} campos, sin rellenar',
                en: '${defs.length} fields, none filled',
              )
            : _t(
                context,
                zh: '已填 $filled / ${defs.length} 项',
                hant: '已填 $filled / ${defs.length} 項',
                es: 'Rellenados $filled / ${defs.length}',
                en: 'Filled $filled / ${defs.length}',
              ),
        style: Theme.of(context).textTheme.bodySmall,
      ),
      children: [
        for (final def in defs)
          if (!nutrientChildParent.containsKey(def.id)) ...[
            _buildField(context, def),
            if (nutrientParentChildren[def.id] != null)
              ExpansionTile(
                tilePadding: const EdgeInsets.only(left: 16),
                initiallyExpanded: false,
                title: Text(
                  def.id == 'vitaminAPreformed'
                      ? _t(
                          context,
                          zh: '子项（类胡萝卜素，单独计不汇总）',
                          hant: '子項（類胡蘿蔔素，單獨計不彙總）',
                          es: 'Subcampo (carotenoides, aparte)',
                          en: 'Sub-field (carotenoids, counted separately)',
                        )
                      : def.id == 'salt'
                      ? _t(
                          context,
                          zh: '子项（钠，自动换算，判定看钠，只算一次）',
                          hant: '子項（鈉，自動換算，判定看鈉，只算一次）',
                          es: 'Subcampo (sodio, conversión automática, cuenta una vez)',
                          en: 'Sub-field (sodium, auto-converted, counted once)',
                        )
                      : def.id == 'folateDFE'
                      ? _t(
                          context,
                          zh: '子项（合成叶酸，父项=食物叶酸+合成×1.7，只算一次；旧记录若总量与合成并存曾双计，编辑时核对）',
                          hant:
                              '子項（合成葉酸，父項=食物葉酸+合成×1.7，只算一次；舊記錄若總量與合成並存曾雙計，編輯時核對）',
                          es: 'Subcampo (ácido fólico sintético; total = folato + sintético×1.7, una vez)',
                          en: 'Sub-field (synthetic folic acid; total = food folate + synthetic×1.7, counted once)',
                        )
                      : _t(
                          context,
                          zh: '子项（默认折叠，父项自动汇总，只算一次）',
                          hant: '子項（預設摺疊，父項自動彙總，只算一次）',
                          es: 'Subcampos (plegados; el padre suma, cuenta una vez)',
                          en: 'Sub-fields (folded; parent totals them, counted once)',
                        ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                children: [
                  for (final childId in nutrientParentChildren[def.id]!)
                    if (byId(childId) != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: _buildField(context, byId(childId)!),
                      ),
                ],
              ),
          ],
      ],
    );
  }
}
