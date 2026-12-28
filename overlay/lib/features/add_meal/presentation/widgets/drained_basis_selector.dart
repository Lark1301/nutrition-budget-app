import 'package:flutter/material.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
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
    extra?['drainedBasis'] == null ||
    (extra?['drainedBasisAssumed'] ?? 0) > 0;

/// Apply a user pick: marker persisted, assumption cleared.
/// Caller setState()s with the returned meal so every total
/// on screen recalculates from the same basis.
MealEntity applyDrainedBasis(MealEntity meal, String pick) => MealEntity(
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
  nutriments: meal.nutriments.copyWith(
    extraNutrients100: <String, double>{
      ...?meal.nutriments.extraNutrients100,
      'drainedBasis': pick == 'drained' ? 1.0 : 0.0,
    }..remove('drainedBasisAssumed'),
  ),
  source: meal.source,
  backendSource: meal.backendSource,
  machineTranslatedName: meal.machineTranslatedName,
  servingSizeIsLocalized: meal.servingSizeIsLocalized,
  portions: meal.portions,
  portionsUnavailable: meal.portionsUnavailable,
  localImagePath: meal.localImagePath,
  detailed: meal.detailed,
);

/// fix26: shared drained/total basis selector (paste/edit/quick-add).
class DrainedBasisSelector extends StatelessWidget {
  final String name;
  final String? pick;
  final ValueChanged<String> onChanged;
  const DrainedBasisSelector({
    super.key,
    required this.name,
    required this.pick,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          identifier: 'drained-basis-selector',
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'total', label: Text('含液体总重')),
              ButtonSegment(value: 'drained', label: Text('沥干重')),
            ],
            selected: {pick ?? drainedBasisDefault(name)},
            onSelectionChanged: (s) => onChanged(s.first),
          ),
        ),
        Text(
          pick == null
              ? '每100口径为默认假设（可食液体按总重、不可食按沥干），标签明示时请改选。'
              : '每100口径已按你的选择（标签明示优先）。',
        ),
      ],
    );
  }
}
