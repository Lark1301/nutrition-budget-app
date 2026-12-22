import 'package:flutter/material.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/custom_text_input_formatter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/util/nutrient_plausibility.dart';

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

Map<String, TextEditingController> createNutrientControllers(
  MealNutrimentsEntity? initial,
) {
  nutrientEntryUnits.clear();
  final values = initial == null
      ? const <String, double?>{}
      : nutrientValuesFromEntity(initial);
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
  final values = nutrientValuesFromEntity(n);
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
  return {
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
}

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

  @override
  void initState() {
    super.initState();
    _estimatedIds = {...widget.estimatedIds};
  }

  @override
  void didUpdateWidget(NutrientGroupsForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    // External refill (paste parse / reopened meal) replaces marks.
    if (oldWidget.estimatedIds != widget.estimatedIds &&
        !_sameSet(_estimatedIds, widget.estimatedIds)) {
      _estimatedIds = {...widget.estimatedIds};
    }
  }

  bool _sameSet(Set<String> a, Set<String> b) =>
      a.length == b.length && a.containsAll(b);

  void _toggleEstimated(String id, bool estimated) {
    setState(() {
      if (estimated) {
        _estimatedIds.add(id);
      } else {
        _estimatedIds.remove(id);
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
            '标签没写、靠估算填的数值，点该行右侧「估算」标记：'
            '估算值不算实测、不参与判定，单独另计。',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        for (final group in NutrientFieldGroup.values)
          _buildGroup(context, group),
      ],
    );
  }

  Widget _buildGroup(BuildContext context, NutrientFieldGroup group) {
    final defs = nutrientFieldCatalog
        .where((def) => def.group == group && !excludeIds.contains(def.id))
        .toList();
    if (defs.isEmpty) return const SizedBox.shrink();
    final filled = defs
        .where((def) => (controllers[def.id]?.text.trim() ?? '').isNotEmpty)
        .length;
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      initiallyExpanded: group == NutrientFieldGroup.macro,
      title: Text(
        group.labelZh,
        style: Theme.of(
          context,
        ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        filled == 0 ? '共 ${defs.length} 项，未填' : '已填 $filled / ${defs.length} 项',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      children: [
        for (final def in defs) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Semantics(
                  identifier: 'nutrient-field-${def.id}',
                  child: TextFormField(
                    controller: controllers[def.id],
                    inputFormatters: CustomTextInputFormatter.doubleOnly(),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: def.labelZh,
                      suffixIcon: selectableUnitsFor(def.unit).isEmpty
                          ? null
                          : DropdownButton<String>(
                              value: _units[def.id] ?? def.unit,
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
                      // Impossible per-100g value: red flag, data
                      // itself is never silently changed.
                      errorText: isImpossiblePer100(
                            double.tryParse(
                              (controllers[def.id]?.text ?? '').replaceAll(
                                ',',
                                '.',
                              ),
                            ),
                            _units[def.id] ?? def.unit,
                          )
                          ? '超过100g/100g，不可能值，数据异常'
                          : null,
                      helperText: helperText,
                      border: const OutlineInputBorder(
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
                  label: const Text('估算'),
                  selected: _estimatedIds.contains(def.id),
                  onSelected: (selected) => _toggleEstimated(def.id, selected),
                ),
              ),
            ],
          ),
          const SizedBox(height: Dimens.spacing12),
        ],
      ],
    );
  }
}
