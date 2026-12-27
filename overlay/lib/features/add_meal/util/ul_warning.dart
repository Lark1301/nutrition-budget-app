import 'dart:ui' show Locale;

import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';

/// Add-time upper-limit warning (GY 2026-12-27, BUILD-13).
///
/// When a nutrient's MEASURED total today is already over its
/// upper bound, at/above 90% of it, or this portion would push it
/// over, and the food/supplement being added contains that
/// nutrient, the add screen shows a red line:
/// 「xxx今日已接近摄入上限（已过量），该食物（补剂）含（估算含）请注意！」
/// Reminder only — never blocks adding.
///
/// Judgement uses measured values only: today's total and the
/// "this portion crosses" test both ignore estimates. An
/// estimated candidate content still warns when today is already
/// near/over, labelled 估算含. Weekly-table caps are checked as
/// daily averages (upper / 7) against today's measured total, so
/// selenium/iodine/vitamin A spikes warn on the day they happen.
class UlWarning {
  final String nutrientId;

  /// True when today is already at/over the bound （已过量）;
  /// false for near (>=90%) or this-portion-crosses （已接近）.
  final bool alreadyOver;

  /// Candidate content is an estimate （估算含）, not measured.
  final bool candidateEstimated;

  final double todayTotal;
  final double upperDaily;
  final double candidateAmount;

  const UlWarning({
    required this.nutrientId,
    required this.alreadyOver,
    required this.candidateEstimated,
    required this.todayTotal,
    required this.upperDaily,
    required this.candidateAmount,
  });

  String text(Locale locale, {required bool isSupplement}) {
    final name = budgetNutrientName(locale, nutrientId);
    if (locale.languageCode == 'zh') {
      final hant = isTraditionalChinese(locale);
      final state = alreadyOver
          ? (hant ? '已過量' : '已过量')
          : (hant ? '已接近攝入上限' : '已接近摄入上限');
      final kind = isSupplement ? (hant ? '補劑' : '补剂') : '食物';
      final contains = candidateEstimated
          ? (hant ? '估算含' : '估算含')
          : '含';
      final today = hant ? '今日' : '今日';
      final care = hant ? '請注意' : '请注意';
      return '$name$today$state，该$kind$contains$care！'
          .replaceAll('该', hant ? '該' : '该');
    }
    if (locale.languageCode == 'es') {
      final state = alreadyOver
          ? 'ya supera hoy el límite'
          : 'está hoy cerca del límite';
      final kind = isSupplement ? 'suplemento' : 'alimento';
      final contains = candidateEstimated
          ? 'contiene (estimado)'
          : 'contiene';
      return '$name $state; este $kind lo $contains. ¡Atención!';
    }
    final state = alreadyOver
        ? 'is already over today\'s limit'
        : 'is close to today\'s limit';
    final kind = isSupplement ? 'supplement' : 'food';
    final contains = candidateEstimated
        ? 'contains it (estimated)'
        : 'contains it';
    return '$name $state; this $kind $contains. Please note!';
  }
}

const _excludedIds = {'energy', 'carbohydrates', 'fat', 'protein'};

bool _scopeIncludes(SourceScope scope, IntakeSource source) => switch (scope) {
  SourceScope.allSources => true,
  SourceScope.foodOnly => source != IntakeSource.supplement,
  SourceScope.supplementOnly => source == IntakeSource.supplement,
  SourceScope.supplementAndFortified => source != IntakeSource.food,
};

/// Warnings for adding [candidateGrams] of [candidate] on top of
/// [todayIntakes] (measured judgement only). [candidateIsSupplement]
/// decides the candidate's source scope and the wording.
List<UlWarning> ulWarningsForCandidate({
  required List<IntakeEntity> todayIntakes,
  required MealEntity candidate,
  required double candidateGrams,
  required bool candidateIsSupplement,
  DateTime? day,
}) {
  if (candidateGrams <= 0 || !candidateGrams.isFinite) return const [];
  final today = day ?? DateTime.now();
  final records = budgetRecordsFromIntakes(todayIntakes);

  // Candidate measured amounts via the same adapter (estimated
  // values are excluded there by design).
  final candidateIntake = IntakeEntity(
    id: 'ul-warning-candidate',
    unit: 'g',
    amount: candidateGrams,
    type: candidateIsSupplement
        ? IntakeTypeEntity.supplement
        : IntakeTypeEntity.snack,
    meal: candidate,
    dateTime: today,
  );
  final candidateRecord = budgetRecordFromIntake(candidateIntake);
  final candidateSource = candidateRecord.source;

  // Candidate estimated amounts (declared-estimate marks only).
  final values = nutrientValuesFromEntity(candidate.nutriments);
  double? estimatedAmount(String id) {
    if (!candidate.nutriments.isEstimated(id)) return null;
    final per100 = values[id];
    if (per100 == null || !per100.isFinite) return null;
    return per100 * candidateGrams / 100.0;
  }

  final warnings = <String, UlWarning>{};
  void consider({
    required String nutrientId,
    required SourceScope scope,
    required double todayTotal,
    required double upperDaily,
  }) {
    if (_excludedIds.contains(nutrientId)) return;
    if (upperDaily <= 0 || !upperDaily.isFinite) return;
    if (!_scopeIncludes(scope, candidateSource)) return;
    final measured = candidateRecord.amounts[nutrientId];
    final estimated = measured == null ? estimatedAmount(nutrientId) : null;
    final amount = measured ?? estimated;
    if (amount == null || amount <= 0) return;
    final alreadyOver = todayTotal >= upperDaily;
    final near = todayTotal >= 0.9 * upperDaily;
    final crosses =
        measured != null && todayTotal + measured > upperDaily;
    if (!alreadyOver && !near && !crosses) return;
    final warning = UlWarning(
      nutrientId: nutrientId,
      alreadyOver: alreadyOver,
      candidateEstimated: measured == null,
      todayTotal: todayTotal,
      upperDaily: upperDaily,
      candidateAmount: amount,
    );
    final existing = warnings[nutrientId];
    if (existing == null ||
        (warning.alreadyOver && !existing.alreadyOver)) {
      warnings[nutrientId] = warning;
    }
  }

  // Daily table: engine resolves bounds (percent-of-energy etc.)
  // and scope totals from measured records.
  final daily = BudgetEngine.evaluateDay(
    defaultDailyLevelDefinitions,
    records,
    today,
  );
  for (final level in daily) {
    for (final r in level.nutrients) {
      if (r.upperBudget == null) continue;
      if (r.upperStrength == BudgetStrength.softLimit) continue;
      consider(
        nutrientId: r.nutrientId,
        scope: r.scope,
        todayTotal: r.total,
        upperDaily: r.upperBudget!,
      );
    }
  }

  // Weekly table: daily-average cap vs today's measured total.
  final weekly = BudgetEngine.evaluateWeek(
    defaultWeeklyLevelDefinitions,
    records,
    today,
  );
  for (final level in weekly) {
    for (final r in level.nutrients) {
      if (r.upperBudget == null) continue;
      if (r.upperStrength == BudgetStrength.softLimit) continue;
      var todayTotal = 0.0;
      for (final record in records) {
        if (!_scopeIncludes(r.scope, record.source)) continue;
        todayTotal += record.amounts[r.nutrientId] ?? 0;
      }
      consider(
        nutrientId: r.nutrientId,
        scope: r.scope,
        todayTotal: todayTotal,
        upperDaily: r.upperBudget! / 7,
      );
    }
  }

  final out = warnings.values.toList()
    ..sort((a, b) {
      if (a.alreadyOver != b.alreadyOver) return a.alreadyOver ? -1 : 1;
      return (b.todayTotal / b.upperDaily).compareTo(
        a.todayTotal / a.upperDaily,
      );
    });
  return out;
}
