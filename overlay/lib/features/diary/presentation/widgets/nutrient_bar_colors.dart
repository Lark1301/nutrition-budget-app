import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';

/// One colour, one meaning (GY 2026-12-22 colour table):
/// green = reached 100% / no-upper-limit safe; grey-blue = lower
/// target 0-50%; teal-blue = lower target 50-99%; red = alcohol
/// present / true upper-limit excess; deep orange = protein over
/// its soft cap; amber = near-limit warning; measured segment =
/// deep blue solid; estimate segment = blue-purple hatch.
/// Bar geometry itself is unchanged.
abstract final class NutrientBarColors {
  static const reached = Color(0xFF2E9E6B);
  static const farFromTarget = Color(0xFF7A8AA0);
  static const nearTarget = Color(0xFF2A9DB8);
  static const alarm = Color(0xFFD33333);
  static const softCap = Color(0xFFE06C00);
  static const warning = Color(0xFFF0A020);
  static const measured = Color(0xFF3B5BDB);
  static const estimate = Color(0xFF6C5CE7);
  static const incomplete = Color(0xFF9AA0A6);
}

/// Status colour for a single-segment bar (no estimate segment).
/// [combinedTotal] is measured+estimate when an estimate exists, so
/// reaching the target with estimates still reads green; judgement
/// text stays measured-based elsewhere.
Color nutrientBarColor(NutrientResult r, {double? combinedTotal}) {
  final total = combinedTotal ?? r.total;
  // Alcohol: any amount is red (harm outweighs protein soft cap).
  if (r.nutrientId == 'alcohol') {
    return total > 0 ? NutrientBarColors.alarm : NutrientBarColors.reached;
  }
  if (r.status == BudgetStatus.over) {
    // Protein over the 1.66 g/kg soft cap: deep orange, not alarm.
    final soft = r.upperStrength != null &&
        r.upperStrength != BudgetStrength.official;
    return soft ? NutrientBarColors.softCap : NutrientBarColors.alarm;
  }
  if (r.status == BudgetStatus.warning) return NutrientBarColors.warning;
  if (r.status == BudgetStatus.lowerIsBetter) {
    return total > 0 ? NutrientBarColors.softCap : NutrientBarColors.reached;
  }
  if (r.upperLimitKind == UpperLimitKind.noUpperLimitSafe &&
      r.lowerBudget == null) {
    return NutrientBarColors.reached;
  }
  // Lower-target progress bands.
  final lower = r.lowerBudget;
  if (lower != null && lower > 0 && !r.pureUpperLimit) {
    final f = total / lower;
    if (f >= 1) return NutrientBarColors.reached;
    if (f >= 0.5) return NutrientBarColors.nearTarget;
    return NutrientBarColors.farFromTarget;
  }
  if (r.status == BudgetStatus.incompleteData) {
    return NutrientBarColors.incomplete;
  }
  if (r.status == BudgetStatus.ok ||
      r.status == BudgetStatus.noUpperLimitSafe) {
    return NutrientBarColors.reached;
  }
  return NutrientBarColors.farFromTarget;
}
