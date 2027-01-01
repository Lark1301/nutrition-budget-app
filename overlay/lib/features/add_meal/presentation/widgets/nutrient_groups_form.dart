import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/fix24_rules.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/presentation/widgets/caliber_fold.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/custom_text_input_formatter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/util/nutrient_plausibility.dart';
import 'package:opennutritracker/features/add_meal/util/vitamin_e_iu.dart';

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

/// IU entry factors to the canonical unit (fix16), only where the
/// factor is form-independent: vitamin D (total/D2/D3) 40 IU =
/// 1 µg; preformed vitamin A (retinol) 1 IU = 0.3 µg RE.
/// Vitamin E IU (fix22, GY ruling) is form-dependent — natural
/// 0.67 / synthetic 0.45 mg per IU, unknown defaults by entry
/// (food 0.67, supplement 0.45) — see vitamin_e_iu.dart; the
/// form choice lives in [vitaminEEntryForm]. Carotenoids still
/// get no IU option.
const iuToCanonicalFactors = <String, double>{
  'vitaminD': 1 / 40,
  'vitaminD2': 1 / 40,
  'vitaminD3': 1 / 40,
  'vitaminAPreformed': 0.3,
};

/// Selectable entry units for one nutrient field: mass/volume/
/// energy units plus IU where [iuToCanonicalFactors] defines it.
/// Vitamin E IU form/entry context for the live form (fix22).
/// Globals like [nutrientEntryUnits] so readNutrientControllers
/// converts with the same factor the form displayed.
VitaminEForm vitaminEEntryForm = VitaminEForm.unknown;
bool vitaminESupplementEntry = false;

List<String> selectableUnitsForNutrient(String id, String unit) {
  final base = selectableUnitsFor(unit);
  if (id == 'vitaminE') return [...base, 'IU'];
  if (!iuToCanonicalFactors.containsKey(id)) return base;
  return [
    ...(base.isEmpty ? [unit] : base),
    'IU',
  ];
}

/// Convert an entered [v] in [from] unit to [canonical] (or back,
/// when [from] is canonical and [canonical] is the entry unit).
/// Storage always stays canonical (µg for vitamin D); IU is an
/// entry/display unit only, old data untouched.
double _toCanonical(
  double v,
  String from,
  String canonical, {
  String? nutrientId,
}) {
  if (from == canonical) return v;
  if (nutrientId == 'vitaminE' && (from == 'IU' || canonical == 'IU')) {
    final f = vitaminEIuFactor(
      vitaminEEntryForm,
      supplementEntry: vitaminESupplementEntry,
    );
    return from == 'IU' ? v * f : v / f;
  }
  final iuFactor = iuToCanonicalFactors[nutrientId];
  if (iuFactor != null && from == 'IU') return v * iuFactor;
  if (iuFactor != null && canonical == 'IU') return v / iuFactor;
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

/// Public conversion for tests/hosts: entered value in [from]
/// unit to the nutrient's canonical stored unit.
double nutrientEntryToCanonical(
  String nutrientId,
  double v,
  String from,
  String canonical,
) => _toCanonical(v, from, canonical, nutrientId: nutrientId);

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
  final folateG = values['folate5MthfFortified'];
  final folateS = values['folate5MthfSupplement'];
  if (folateFood != null ||
      folateSynthetic != null ||
      folateG != null ||
      folateS != null) {
    values['folateDFE'] = folateDfeTotal(
      folateFood ?? 0,
      folateSynthetic ?? 0,
      fortified5Mthf: folateG ?? 0,
      supplement5Mthf: folateS ?? 0,
    );
  }
  return values;
}

Map<String, TextEditingController> createNutrientControllers(
  MealNutrimentsEntity? initial,
) {
  nutrientEntryUnits.clear();
  nutrientLodIds.clear();
  nutrientLodOpenIds.clear();
  vitaminEEntryForm = VitaminEForm.unknown;
  final values = initial == null
      ? const <String, double?>{}
      : _displayValues(initial);
  return {
    for (final def in nutrientFieldCatalog)
      def.id: TextEditingController(text: formatNutrientValue(values[def.id])),
    // fix26.25 (row11): independent fortified-part fields.
    for (final id in fortifiedAmountNutrientIds)
      'fortifiedAmount:$id': TextEditingController(
        text: formatNutrientValue(
          initial?.extraNutrients100?['fortifiedAmount:$id'],
        ),
      ),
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
  vitaminEEntryForm = VitaminEForm.unknown;
  final values = _displayValues(n);
  for (final def in nutrientFieldCatalog) {
    // fix26.1: reopening an LOD interval shows "<X"/"≤X", not
    // the bare upper bound (which would resave as measured).
    final lodWidth = n.extraNutrients100?['lod:${def.id}'];
    final v = values[def.id];
    controllers[def.id]?.text = lodWidth != null && lodWidth > 0 && v != null
        ? '${(n.extraNutrients100?['lodOpen:${def.id}'] ?? 0) > 0 ? '<' : '≤'}${formatNutrientValue(v)}'
        : formatNutrientValue(v);
  }
  for (final id in fortifiedAmountNutrientIds) {
    controllers['fortifiedAmount:$id']?.text = formatNutrientValue(
      n.extraNutrients100?['fortifiedAmount:$id'],
    );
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
          final text = (controllers[def.id]?.text ?? '').trim().replaceAll(
            ',',
            '.',
          );
          // fix23/24 LOD interval "<X"/"≤X": store upper bound,
          // mark id and open/closed endpoint.
          final lod = detectionLimitParse(text);
          if (lod != null) {
            nutrientLodIds.add(def.id);
            if (lod.open) {
              nutrientLodOpenIds.add(def.id);
            } else {
              nutrientLodOpenIds.remove(def.id);
            }
          } else {
            nutrientLodIds.remove(def.id);
            nutrientLodOpenIds.remove(def.id);
          }
          final v = lod?.upper ?? double.tryParse(text);
          if (v == null) return null;
          return _toCanonical(
            v,
            nutrientEntryUnits[def.id] ?? def.unit,
            def.unit,
            nutrientId: def.id,
          );
        }(),
  };
  // fix26.25: fortified-part fields ride values under their
  // storage key; blank = clear the declaration.
  for (final id in fortifiedAmountNutrientIds) {
    if (excludeIds.contains(id)) continue;
    final text = (controllers['fortifiedAmount:$id']?.text ?? '')
        .trim()
        .replaceAll(',', '.');
    values['fortifiedAmount:$id'] = double.tryParse(text);
  }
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
  final folateSynthetic = values['folicAcidSynthetic'] ?? 0;
  final folateG = values['folate5MthfFortified'] ?? 0;
  final folateS = values['folate5MthfSupplement'] ?? 0;
  if (folateSynthetic + folateG + folateS > 0 &&
      values['folateDFE'] != null) {
    values['folateDFE'] = folateFoodPartFromDfeTotal(
      values['folateDFE']!,
      folateSynthetic,
      fortified5Mthf: folateG,
      supplement5Mthf: folateS,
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
  'folateDFE': [
    'folicAcidSynthetic',
    'folate5MthfFortified',
    'folate5MthfSupplement',
  ],
};

final nutrientChildParent = <String, String>{
  for (final e in nutrientParentChildren.entries)
    for (final c in e.value) c: e.key,
};

String formatNutrientValue(double? value) {
  if (value == null) return '';
  return double.parse(value.toStringAsFixed(4)).toString();
}

/// The salt/sodium pair currently in [controllers] (canonical
/// units), for hosts validating before save (P1-01).
({double? saltG, double? sodiumMg}) saltSodiumFromControllers(
  Map<String, TextEditingController> controllers,
) {
  final values = readNutrientControllers(controllers);
  return (saltG: values['salt'], sodiumMg: values['sodium']);
}

/// P1-01 prompt: the label's salt and sodium disagree beyond
/// rounding. Both printed values are kept as entered; the user
/// verifies against the label and chooses which one counts.
/// Returns SaltSodium.basisSalt / basisSodium, or null when the
/// user goes back to correct the fields instead.
Future<String?> showSaltSodiumConflictDialog(
  BuildContext context, {
  required double saltG,
  required double sodiumMg,
}) {
  String fmt(double v) =>
      v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
  final fromSalt = SaltSodium.sodiumMgFromSaltG(saltG);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(
        _t(
          ctx,
          zh: '盐与钠不一致，请核对标签',
          hant: '鹽與鈉不一致，請核對標籤',
          es: 'Sal y sodio no coinciden: verifica la etiqueta',
          en: 'Salt and sodium disagree — check the label',
        ),
      ),
      content: Text(
        _t(
          ctx,
          zh: '标签盐 ${fmt(saltG)}g 换算钠约 ${fmt(fromSalt)}mg，但标签钠是 ${fmt(sodiumMg)}mg（盐=钠×2.5）。两个原值都会保留，只按你选的一个计入，不会双算。选错可回来改。',
          hant:
              '標籤鹽 ${fmt(saltG)}g 換算鈉約 ${fmt(fromSalt)}mg，但標籤鈉是 ${fmt(sodiumMg)}mg（鹽=鈉×2.5）。兩個原值都會保留，只按你選的一個計入，不會雙算。選錯可回來改。',
          es: 'La sal de la etiqueta (${fmt(saltG)} g) equivale a unos ${fmt(fromSalt)} mg de sodio, pero el sodio impreso es ${fmt(sodiumMg)} mg (sal = sodio × 2,5). Ambos valores se conservan; solo cuenta el que elijas, sin doble conteo.',
          en: 'Label salt ${fmt(saltG)} g converts to about ${fmt(fromSalt)} mg sodium, but the printed sodium is ${fmt(sodiumMg)} mg (salt = sodium × 2.5). Both printed values are kept; only the one you choose counts, never both.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(
            _t(
              ctx,
              zh: '回去核对修改',
              hant: '回去核對修改',
              es: 'Volver y corregir',
              en: 'Go back and fix',
            ),
          ),
        ),
        Semantics(
          identifier: 'salt-sodium-choose-salt',
          child: TextButton(
            onPressed: () => Navigator.of(ctx).pop(SaltSodium.basisSalt),
            child: Text(
              _t(
                ctx,
                zh: '按盐计',
                hant: '按鹽計',
                es: 'Contar por la sal',
                en: 'Count by salt',
              ),
            ),
          ),
        ),
        Semantics(
          identifier: 'salt-sodium-choose-sodium',
          child: FilledButton(
            onPressed: () => Navigator.of(ctx).pop(SaltSodium.basisSodium),
            child: Text(
              _t(
                ctx,
                zh: '按钠计',
                hant: '按鈉計',
                es: 'Contar por el sodio',
                en: 'Count by sodium',
              ),
            ),
          ),
        ),
      ],
    ),
  );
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

  /// P1-01: chosen counting basis for a conflicting printed
  /// salt/sodium pair ('salt' / 'sodium'), null = not chosen yet.
  final String? saltSodiumBasis;

  /// Called when the user picks a basis in the conflict notice.
  final ValueChanged<String?>? onSaltSodiumBasisChanged;

  /// True when entered through the supplement entry: vitamin E
  /// IU unknown-form default is synthetic 0.45 (food entry:
  /// natural 0.67). Fortified foods follow the entry used.
  final bool supplementEntry;

  const NutrientGroupsForm({
    super.key,
    required this.controllers,
    this.excludeIds = const {},
    this.helperText,
    this.estimatedIds = const {},
    this.onEstimatedChanged,
    this.saltSodiumBasis,
    this.onSaltSodiumBasisChanged,
    this.supplementEntry = false,
  });

  @override
  State<NutrientGroupsForm> createState() => _NutrientGroupsFormState();
}

class _NutrientGroupsFormState extends State<NutrientGroupsForm> {
  late Set<String> _estimatedIds;
  String? _saltSodiumBasis;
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
    _saltSodiumBasis = widget.saltSodiumBasis;
    vitaminESupplementEntry = widget.supplementEntry;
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
    if (oldWidget.saltSodiumBasis != widget.saltSodiumBasis) {
      _saltSodiumBasis = widget.saltSodiumBasis;
    }
    vitaminESupplementEntry = widget.supplementEntry;
  }

  void _chooseSaltSodiumBasis(String basis) {
    setState(() => _saltSodiumBasis = basis);
    widget.onSaltSodiumBasisChanged?.call(basis);
  }

  /// P1-01 conflict notice, shown at the top of the form whenever
  /// the entered/printed salt and sodium disagree beyond
  /// rounding — the mineral group (and the sodium child) start
  /// folded, so a notice buried there would never be seen. Both
  /// values stay as entered; the chips choose which one counts.
  Widget? _saltSodiumConflictNotice(BuildContext context) {
    if (excludeIds.contains('salt') && excludeIds.contains('sodium')) {
      return null;
    }
    final saltG = _val('salt');
    final sodiumMg = _val('sodium');
    if (saltG == null ||
        sodiumMg == null ||
        !SaltSodium.hasConflict(sodiumMg: sodiumMg, saltG: saltG)) {
      return null;
    }
    String fmt(double v) =>
        v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
    final fromSalt = SaltSodium.sodiumMgFromSaltG(saltG);
    final palette = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: Dimens.spacing12),
      padding: const EdgeInsets.all(Dimens.spacing12),
      decoration: BoxDecoration(
        color: palette.errorContainer,
        borderRadius: Dimens.borderRadiusM,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _t(
              context,
              zh: '盐与钠不一致，请核对标签：盐 ${fmt(saltG)}g≈钠 ${fmt(fromSalt)}mg，标签钠 ${fmt(sodiumMg)}mg。两个原值都保留，只按所选一个计入，不双算。',
              hant:
                  '鹽與鈉不一致，請核對標籤：鹽 ${fmt(saltG)}g≈鈉 ${fmt(fromSalt)}mg，標籤鈉 ${fmt(sodiumMg)}mg。兩個原值都保留，只按所選一個計入，不雙算。',
              es: 'Sal y sodio no coinciden, verifica la etiqueta: sal ${fmt(saltG)} g ≈ sodio ${fmt(fromSalt)} mg, sodio impreso ${fmt(sodiumMg)} mg. Ambos se conservan; solo cuenta el elegido.',
              en: 'Salt and sodium disagree — check the label: salt ${fmt(saltG)} g ≈ sodium ${fmt(fromSalt)} mg, printed sodium ${fmt(sodiumMg)} mg. Both are kept; only the chosen one counts.',
            ),
            style: TextStyle(color: palette.onErrorContainer),
          ),
          const SizedBox(height: Dimens.spacing8),
          Wrap(
            spacing: Dimens.spacing8,
            children: [
              Semantics(
                identifier: 'salt-sodium-basis-salt',
                child: ChoiceChip(
                  label: Text(
                    _t(
                      context,
                      zh: '按盐计',
                      hant: '按鹽計',
                      es: 'Por la sal',
                      en: 'By salt',
                    ),
                  ),
                  selected: _saltSodiumBasis == SaltSodium.basisSalt,
                  onSelected: (_) =>
                      _chooseSaltSodiumBasis(SaltSodium.basisSalt),
                ),
              ),
              Semantics(
                identifier: 'salt-sodium-basis-sodium',
                child: ChoiceChip(
                  label: Text(
                    _t(
                      context,
                      zh: '按钠计',
                      hant: '按鈉計',
                      es: 'Por el sodio',
                      en: 'By sodium',
                    ),
                  ),
                  selected: _saltSodiumBasis == SaltSodium.basisSodium,
                  onSelected: (_) =>
                      _chooseSaltSodiumBasis(SaltSodium.basisSodium),
                ),
              ),
            ],
          ),
        ],
      ),
    );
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
        // fix26.75: estimate instruction folds behind the
        // shared CaliberFold (original verbatim, default
        // hidden), same rule as guardline/diary/trends.
        Padding(
          padding: const EdgeInsets.only(bottom: Dimens.spacing8),
          child: CaliberFold(
            semanticsId: 'addfood-estimate-fold',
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
        ),
        ?_saltSodiumConflictNotice(context),
        for (final group in NutrientFieldGroup.values)
          _buildGroup(context, group),
        _buildFortifiedSection(context),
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
    return _toCanonical(
      raw,
      nutrientEntryUnits[id] ?? canonical,
      canonical,
      nutrientId: id,
    );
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
      _toCanonical(canonicalValue, canonical, entry, nutrientId: id),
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
    final folateParts =
        (_val('folicAcidSynthetic') ?? 0) +
        (_val('folate5MthfFortified') ?? 0) +
        (_val('folate5MthfSupplement') ?? 0);
    _folateRest = folateTotal == null
        ? 0
        : folateParts > 0
        ? folateFoodPartFromDfeTotal(
            folateTotal,
            _val('folicAcidSynthetic') ?? 0,
            fortified5Mthf: _val('folate5MthfFortified') ?? 0,
            supplement5Mthf: _val('folate5MthfSupplement') ?? 0,
          )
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
        fortified5Mthf: _val('folate5MthfFortified') ?? 0,
        supplement5Mthf: _val('folate5MthfSupplement') ?? 0,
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
      case 'folate5MthfFortified':
      case 'folate5MthfSupplement':
        final typedTotal = _val('folateDFE');
        final parts =
            (_val('folicAcidSynthetic') ?? 0) +
            (_val('folate5MthfFortified') ?? 0) +
            (_val('folate5MthfSupplement') ?? 0);
        if (_folateTotalTyped &&
            typedTotal != null &&
            typedTotal >= 1.7 * parts) {
          _folateRest = folateFoodPartFromDfeTotal(
            typedTotal,
            _val('folicAcidSynthetic') ?? 0,
            fortified5Mthf: _val('folate5MthfFortified') ?? 0,
            supplement5Mthf: _val('folate5MthfSupplement') ?? 0,
          );
        } else {
          _syncParent('folateDFE');
        }
      case 'folateDFE':
        _folateTotalTyped = true;
        _folateRest = folateFoodPartFromDfeTotal(
          _val('folateDFE') ?? 0,
          _val('folicAcidSynthetic') ?? 0,
          fortified5Mthf: _val('folate5MthfFortified') ?? 0,
          supplement5Mthf: _val('folate5MthfSupplement') ?? 0,
        );
      case 'sodium':
      case 'salt':
        // P1-01: never overwrite the twin. Salt and sodium are
        // stored exactly as printed/entered; the derived
        // equivalent shows as helper text, counting derives the
        // missing twin, and a conflicting pair prompts for a
        // choice (notice above / dialog on save) instead of one
        // printed value silently replacing the other.
        break;
    }
    setState(() {});
  }

  /// Derived equivalent for the salt/sodium fields (P1-01): the
  /// twin is shown as a conversion, never written into its field
  /// or into storage as if the label had printed it.
  String? _saltSodiumHelper(BuildContext context, String id) {
    if (id != 'salt' && id != 'sodium') return null;
    final saltG = _val('salt');
    final sodiumMg = _val('sodium');
    String fmt(double v) =>
        v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
    if (id == 'salt' && saltG != null && sodiumMg == null) {
      return _t(
        context,
        zh: '≈钠 ${fmt(SaltSodium.sodiumMgFromSaltG(saltG))}mg（换算，只算一次）',
        hant: '≈鈉 ${fmt(SaltSodium.sodiumMgFromSaltG(saltG))}mg（換算，只算一次）',
        es: '≈ sodio ${fmt(SaltSodium.sodiumMgFromSaltG(saltG))} mg (conversión, cuenta una vez)',
        en: '≈ sodium ${fmt(SaltSodium.sodiumMgFromSaltG(saltG))} mg (converted, counted once)',
      );
    }
    if (id == 'sodium' && sodiumMg != null && saltG == null) {
      return _t(
        context,
        zh: '≈盐 ${fmt(SaltSodium.saltGFromSodiumMg(sodiumMg))}g（换算，只算一次）',
        hant: '≈鹽 ${fmt(SaltSodium.saltGFromSodiumMg(sodiumMg))}g（換算，只算一次）',
        es: '≈ sal ${fmt(SaltSodium.saltGFromSodiumMg(sodiumMg))} g (conversión, cuenta una vez)',
        en: '≈ salt ${fmt(SaltSodium.saltGFromSodiumMg(sodiumMg))} g (converted, counted once)',
      );
    }
    return null;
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
                  suffixIcon:
                      selectableUnitsForNutrient(def.id, def.unit).isEmpty
                      ? null
                      : DropdownButton<String>(
                          // Value must match an item exactly
                          // ('µg RE'/'IU' are case-sensitive here).
                          value: () {
                            final items = selectableUnitsForNutrient(
                              def.id,
                              def.unit,
                            );
                            final current = _units[def.id] ?? def.unit;
                            if (items.contains(current)) return current;
                            final lower = current.toLowerCase();
                            return items.contains(lower) ? lower : items.first;
                          }(),
                          underline: const SizedBox.shrink(),
                          items: [
                            for (final u in selectableUnitsForNutrient(
                              def.id,
                              def.unit,
                            ))
                              DropdownMenuItem(value: u, child: Text(u)),
                          ],
                          onChanged: (u) {
                            if (u == null) return;
                            setState(() {
                              _units[def.id] = u;
                              nutrientEntryUnits[def.id] = u;
                            });
                            // Vitamin E IU is estimate caliber
                            // (form-dependent factor): mark it so
                            // it never judges as measured, while
                            // UL reminders count it as estimate.
                            if (def.id == 'vitaminE' &&
                                u == 'IU' &&
                                !_estimatedIds.contains('vitaminE')) {
                              _toggleEstimated('vitaminE', true);
                            }
                          },
                        ),
                  suffixText:
                      selectableUnitsForNutrient(def.id, def.unit).isEmpty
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
                  helperText:
                      (def.id == 'vitaminE' &&
                          (_units[def.id] ?? def.unit) == 'IU')
                      ? vitaminEIuNote(
                          Localizations.localeOf(context),
                          vitaminEEntryForm,
                          supplementEntry: widget.supplementEntry,
                        )
                      : _saltSodiumHelper(context, def.id) ?? helperText,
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

  /// Vitamin E form choice, shown only while the field is in IU:
  /// natural 0.67 / synthetic 0.45 / unknown (entry default).
  /// Changing form recalculates the canonical mg from the same
  /// IU amount; the value stays estimate-marked.
  Widget? _vitaminEFormChips(BuildContext context, String id) {
    if (id != 'vitaminE' || (_units[id] ?? 'mg') != 'IU') return null;
    Widget chip(
      VitaminEForm form,
      String zh,
      String hant,
      String es,
      String en,
    ) {
      return Semantics(
        identifier: 'vitamin-e-form-${form.name}',
        child: ChoiceChip(
          label: Text(_t(context, zh: zh, hant: hant, es: es, en: en)),
          selected: vitaminEEntryForm == form,
          onSelected: (_) {
            setState(() => vitaminEEntryForm = form);
            if (!_estimatedIds.contains('vitaminE')) {
              _toggleEstimated('vitaminE', true);
            }
          },
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: Dimens.spacing12),
      child: Wrap(
        spacing: Dimens.spacing8,
        children: [
          chip(
            VitaminEForm.natural,
            '天然0.67',
            '天然0.67',
            'Natural 0,67',
            'Natural 0.67',
          ),
          chip(
            VitaminEForm.synthetic,
            '合成0.45',
            '合成0.45',
            'Sintética 0,45',
            'Synthetic 0.45',
          ),
          chip(
            VitaminEForm.unknown,
            widget.supplementEntry ? '不确定（补剂默认0.45）' : '不确定（食物默认0.67）',
            widget.supplementEntry ? '不確定（補劑預設0.45）' : '不確定（食物預設0.67）',
            widget.supplementEntry
                ? 'No sé (suplemento 0,45)'
                : 'No sé (alimento 0,67)',
            widget.supplementEntry
                ? 'Unknown (supplement 0.45)'
                : 'Unknown (food 0.67)',
          ),
        ],
      ),
    );
  }

  /// fix26.25 (row11): independent fortified-amount fields.
  /// The label total stays in the nutrient field above; here the
  /// user declares how much OF that total came from
  /// fortification, so supplement+fortified caps count that part
  /// once and the natural remainder never enters the cap.
  Widget _buildFortifiedSection(BuildContext context) {
    final defs = [
      for (final def in nutrientFieldCatalog)
        if (fortifiedAmountNutrientIds.contains(def.id) &&
            !excludeIds.contains(def.id) &&
            controllers.containsKey('fortifiedAmount:${def.id}'))
          def,
    ];
    if (defs.isEmpty) return const SizedBox.shrink();
    final filled = defs
        .where(
          (def) =>
              (controllers['fortifiedAmount:${def.id}']?.text.trim() ?? '')
                  .isNotEmpty,
        )
        .length;
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      initiallyExpanded: filled > 0,
      title: Text(
        _t(
          context,
          zh: '强化量（其中，标签注明才填）',
          hant: '強化量（其中，標籤註明才填）',
          es: 'Cantidad fortificada (de la cual)',
          en: 'Fortified amount (of which)',
        ),
        style: Theme.of(
          context,
        ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        _t(
          context,
          zh: '总量填在上面营养素字段；这里只填其中强化来源的部分，不重复计。已填 $filled 项',
          hant: '總量填在上面營養素欄位；這裡只填其中強化來源的部分，不重複計。已填 $filled 項',
          es: 'El total va en el campo del nutriente; aquí solo la parte fortificada, sin doble conteo. Rellenados: $filled',
          en: 'Total goes in the nutrient field above; here only the fortified part of it, never double-counted. Filled: $filled',
        ),
        style: Theme.of(context).textTheme.bodySmall,
      ),
      children: [
        for (final def in defs)
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: Dimens.spacing12),
            child: Semantics(
              identifier: 'fortified-amount-field-${def.id}',
              child: TextFormField(
                controller: controllers['fortifiedAmount:${def.id}'],
                inputFormatters: CustomTextInputFormatter.doubleOnly(
                  maxDecimals: 4,
                ),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText:
                      '${budgetNutrientName(Localizations.localeOf(context), def.id)} (${def.unit})',
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  contentPadding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
                  suffixText: def.unit,
                  helperText: helperText,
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
      ],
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
            ?_vitaminEFormChips(context, def.id),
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
                          zh: '子项（钠，标签印了才填；没填按盐换算判定，只算一次；两值不一致会提示选用）',
                          hant: '子項（鈉，標籤印了才填；沒填按鹽換算判定，只算一次；兩值不一致會提示選用）',
                          es: 'Subcampo (sodio: rellena solo si la etiqueta lo imprime; si no, se convierte desde la sal, cuenta una vez)',
                          en: 'Sub-field (sodium: fill only if printed; otherwise converted from salt, counted once)',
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
