import 'package:flutter/material.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/custom_text_input_formatter.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';

/// Controllers for every catalog field, keyed by nutrientId. Screens
/// own the map (create via [createNutrientControllers], dispose via
/// [disposeNutrientControllers]) so the same grouped form can sit in
/// the paste-label confirmation, the edit-meal form and quick-add.
Map<String, TextEditingController> createNutrientControllers(
  MealNutrimentsEntity? initial,
) {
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
        def.id: double.tryParse(
          (controllers[def.id]?.text ?? '').trim().replaceAll(',', '.'),
        ),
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
class NutrientGroupsForm extends StatelessWidget {
  final Map<String, TextEditingController> controllers;

  /// Fields rendered elsewhere on the host screen (energy, carbs…).
  final Set<String> excludeIds;

  /// Helper under every field, e.g. the per-100 basis note.
  final String? helperText;

  const NutrientGroupsForm({
    super.key,
    required this.controllers,
    this.excludeIds = const {},
    this.helperText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
          Semantics(
            identifier: 'nutrient-field-${def.id}',
            child: TextFormField(
              controller: controllers[def.id],
              inputFormatters: CustomTextInputFormatter.doubleOnly(),
              decoration: InputDecoration(
                labelText: def.labelZh,
                suffixText: def.unit,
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
          const SizedBox(height: Dimens.spacing12),
        ],
      ],
    );
  }
}
