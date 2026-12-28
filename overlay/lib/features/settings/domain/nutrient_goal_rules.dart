import 'dart:ui' show Locale;

import 'package:opennutritracker/core/l10n/ui_text.dart';

/// Effective nutrient-goal rules for Settings → Nutrient goals
/// (Astra BUILD-17 item 4).
///
/// The diary/守线 judgement reads the budget engine's rules —
/// sodium strictly below 2000 mg, saturated fat at most 10% of
/// the selected day's plan energy, free sugars strictly below
/// 10% of plan energy (3301 kcal plan → 36.7 g / 82.5 g) — while
/// the settings screen used to open at unrelated FDA-style
/// defaults (2300 mg / 20 g / 50 g). A user who opened the screen,
/// changed one slider and saved could not tell which numbers
/// were theirs, which were project references, and which would
/// actually judge the day.
///
/// This layer is the one place the settings screen resolves:
///  * [projectReferenceFor] — the project reference an
///    un-customised row reads (same rule as the diary);
///  * [goalRowStatusText] — 个人目标 vs 项目参考·未自定义;
///  * [goalRowRuleText] — the rule in words, with the sugar
///    definition spelled out;
///  * [mergeGoalEdits] — saving writes only edited fields, so
///    touching one row never overwrites the others with a
///    displayed default.
///
/// Personal overrides stay stored per tracked day exactly as
/// before; this file changes presentation and save merging, not
/// storage, and never rewrites history days.

/// Sodium project reference: WHO strictly below 2000 mg/day.
const double projectSodiumRefMg = 2000;

/// Fibre effective reference (P1-03): EFSA adult AI 25 g/day —
/// the same single judging denominator as the diary/守线 fibre
/// row. The old settings default (IOM age/sex table, 30 g
/// fallback) disagreed with the panel; a personal goal such as
/// 30/38 g is reference-only, never a second denominator.
const double projectFibreRefG = 25;

/// Calcium effective reference (P1-03): EFSA adult PRI
/// 950 mg/day, the diary/守线 floor; from age 65 the definition
/// table takes the IOM older-adult RDA 1200 mg/day instead, so
/// the settings row follows the same age split. A personal goal
/// such as 1000 mg is reference-only.
double projectCalciumRefMg(int? ageYears) =>
    (ageYears != null && ageYears >= 65) ? 1200 : 950;

/// Saturated-fat project reference: at most 10% of plan energy
/// (9 kcal/g). [planKcal] is the selected day's plan; null or
/// non-positive falls back to the labelled 2000 kcal reference.
double projectSaturatedFatRefG(double? planKcal) =>
    _planOrReference(planKcal) * 0.10 / 9;

/// Free-sugars project reference: strictly below 10% of plan
/// energy (4 kcal/g).
double projectFreeSugarsRefG(double? planKcal) =>
    _planOrReference(planKcal) * 0.10 / 4;

double _planOrReference(double? planKcal) =>
    (planKcal != null && planKcal.isFinite && planKcal > 0) ? planKcal : 2000;

/// Whether [planKcal] is a real day plan (vs the 2000 kcal
/// labelled fallback), for wording that must not present the
/// fallback as the user's plan.
bool hasRealPlan(double? planKcal) =>
    planKcal != null && planKcal.isFinite && planKcal > 0;

/// Project reference for a goal-row id, or null when the row's
/// reference comes from the DRI table / gender defaults instead
/// (iron, potassium, magnesium, vitamins). Fibre and calcium
/// joined the unified effective references in P1-03; calcium
/// needs [ageYears] for the 65+ IOM split.
double? projectReferenceFor(String rowId, double? planKcal, {int? ageYears}) =>
    switch (rowId) {
      'sodium' => projectSodiumRefMg,
      'saturatedFat' => projectSaturatedFatRefG(planKcal),
      'sugars' => projectFreeSugarsRefG(planKcal),
      'fibre' => projectFibreRefG,
      'calcium' => projectCalciumRefMg(ageYears),
      _ => null,
    };

/// Row status: a stored value is the user's personal goal; no
/// stored value means the row reads the project reference and
/// nothing has been customised.
String goalRowStatusText(Locale locale, {required bool isPersonal}) =>
    isPersonal
    ? uiText(
        locale,
        zh: '个人目标（已自定义）',
        hant: '個人目標（已自定義）',
        es: 'Objetivo personal (personalizado)',
        en: 'Personal goal (customised)',
      )
    : uiText(
        locale,
        zh: '项目参考 · 未自定义',
        hant: '項目參考 · 未自定義',
        es: 'Referencia del proyecto · sin personalizar',
        en: 'Project reference · not customised',
      );

String _fmt(double v) =>
    v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

/// The effective rule for the three rows whose diary rule differs
/// from the old settings defaults, in words. Null for other rows
/// (their existing description stands).
String? goalRowRuleText(
  Locale locale,
  String rowId,
  double? planKcal, {
  int? ageYears,
}) {
  final planNote = hasRealPlan(planKcal)
      ? uiText(
          locale,
          zh: '按今日计划 ${_fmt(planKcal ?? 2000)} kcal',
          hant: '按今日計劃 ${_fmt(planKcal ?? 2000)} kcal',
          es: 'según el plan de hoy (${_fmt(planKcal ?? 2000)} kcal)',
          en: 'from today\'s ${_fmt(planKcal ?? 2000)} kcal plan',
        )
      : uiText(
          locale,
          zh: '今日计划未生成时按 2000 kcal 参考换算',
          hant: '今日計劃未生成時按 2000 kcal 參考換算',
          es: 'sin plan de hoy, calculado con la referencia de 2000 kcal',
          en: 'with no plan for today yet, from the 2000 kcal reference',
        );
  return switch (rowId) {
    'sodium' => uiText(
      locale,
      zh: '项目参考：钠严格小于 2000 mg/天（WHO），与日记/守线同一规则。设个人目标后在日记/守线/选餐提示与公共上限并列显示（超个人与跨公共分开说），公共判定不变。',
      hant:
          '項目參考：鈉嚴格小於 2000 mg/天（WHO），與日記/守線同一規則。設個人目標後在日記/守線/選餐提示與公共上限並列顯示（超個人與跨公共分開說），公共判定不變。',
      es: 'Referencia: sodio estrictamente menor de 2000 mg/día (OMS), la misma regla del diario. Un objetivo personal se muestra junto al límite público en diario/límites/avisos al añadir; el juicio público no cambia.',
      en: 'Project reference: sodium strictly below 2000 mg/day (WHO), the same rule as the diary. A personal goal is shown beside the public limit in the diary, Limits and add-time prompts; public judgement is unchanged.',
    ),
    'saturatedFat' => uiText(
      locale,
      zh: '项目参考：饱和脂肪 ≤ 计划能量 10%，$planNote ≈ ${_fmt(projectSaturatedFatRefG(planKcal))} g，与日记/守线同一规则。',
      hant:
          '項目參考：飽和脂肪 ≤ 計劃能量 10%，$planNote ≈ ${_fmt(projectSaturatedFatRefG(planKcal))} g，與日記/守線同一規則。',
      es: 'Referencia: grasas saturadas ≤ 10% de la energía del plan, $planNote ≈ ${_fmt(projectSaturatedFatRefG(planKcal))} g, la misma regla del diario.',
      en: 'Project reference: saturated fat ≤ 10% of plan energy, $planNote ≈ ${_fmt(projectSaturatedFatRefG(planKcal))} g, the same rule as the diary.',
    ),
    'sugars' => uiText(
      locale,
      zh: '项目参考：游离糖严格小于计划能量 10%，$planNote ≈ ${_fmt(projectFreeSugarsRefG(planKcal))} g。游离糖指添加糖及蜂蜜、糖浆、果汁中的糖，不含完整水果和奶中的天然糖；与日记/守线同一规则。',
      hant:
          '項目參考：游離糖嚴格小於計劃能量 10%，$planNote ≈ ${_fmt(projectFreeSugarsRefG(planKcal))} g。游離糖指添加糖及蜂蜜、糖漿、果汁中的糖，不含完整水果和奶中的天然糖；與日記/守線同一規則。',
      es: 'Referencia: azúcares libres estrictamente menores del 10% de la energía del plan, $planNote ≈ ${_fmt(projectFreeSugarsRefG(planKcal))} g. Azúcares libres = azúcares añadidos y los de miel, jarabes y zumos; no incluye los naturales de fruta entera ni leche. La misma regla del diario.',
      en: 'Project reference: free sugars strictly below 10% of plan energy, $planNote ≈ ${_fmt(projectFreeSugarsRefG(planKcal))} g. Free sugars are added sugars plus sugars in honey, syrups and juices — not the natural sugars in whole fruit or milk. Same rule as the diary.',
    ),
    'fibre' => uiText(
      locale,
      zh: '生效参考：膳食纤维 EFSA成人AI 25 g/天，与日记/守线同一判定母。个人目标如30/38 g只作参考显示，不双判定。',
      hant: '生效參考：膳食纖維 EFSA成人AI 25 g/天，與日記/守線同一判定母。個人目標如30/38 g只作參考顯示，不雙判定。',
      es: 'Referencia vigente: fibra IA EFSA adultos 25 g/día, el mismo denominador del diario. Un objetivo personal (30/38 g) es solo referencia, sin doble juicio.',
      en: 'Effective reference: fibre EFSA adult AI 25 g/day, the same denominator as the diary. A personal goal such as 30/38 g is reference-only, never a second judgement.',
    ),
    'calcium' => uiText(
      locale,
      zh: (ageYears != null && ageYears >= 65)
          ? '生效参考：钙 IOM老年人RDA 1200 mg/天（65岁以上；EFSA成人PRI 950 mg/天），与日记/守线同一判定母。个人目标如1000 mg只作参考显示，不双判定。'
          : '生效参考：钙 EFSA成人PRI 950 mg/天（65岁以上取IOM老年人RDA 1200 mg/天），与日记/守线同一判定母。个人目标如1000 mg只作参考显示，不双判定。',
      hant: (ageYears != null && ageYears >= 65)
          ? '生效參考：鈣 IOM老年人RDA 1200 mg/天（65歲以上；EFSA成人PRI 950 mg/天），與日記/守線同一判定母。個人目標如1000 mg只作參考顯示，不雙判定。'
          : '生效參考：鈣 EFSA成人PRI 950 mg/天（65歲以上取IOM老年人RDA 1200 mg/天），與日記/守線同一判定母。個人目標如1000 mg只作參考顯示，不雙判定。',
      es: (ageYears != null && ageYears >= 65)
          ? 'Referencia vigente: calcio RDA IOM mayores 1200 mg/día (65+; PRI EFSA adultos 950 mg/día), el mismo denominador del diario. Un objetivo personal (1000 mg) es solo referencia.'
          : 'Referencia vigente: calcio PRI EFSA adultos 950 mg/día (desde los 65, RDA IOM 1200 mg/día), el mismo denominador del diario. Un objetivo personal (1000 mg) es solo referencia.',
      en: (ageYears != null && ageYears >= 65)
          ? 'Effective reference: calcium IOM older-adult RDA 1200 mg/day (age 65+; EFSA adult PRI 950 mg/day), the same denominator as the diary. A personal goal such as 1000 mg is reference-only.'
          : 'Effective reference: calcium EFSA adult PRI 950 mg/day (IOM older-adult RDA 1200 mg/day from 65), the same denominator as the diary. A personal goal such as 1000 mg is reference-only.',
    ),
    _ => null,
  };
}

/// Merge a save: start from the stored snapshot and apply only
/// [edited] fields. A field present in [edited] with a null value
/// is an explicit clear (reset / back to project reference);
/// fields absent keep their stored value untouched, so editing
/// one row can never overwrite the others with displayed
/// defaults.
Map<String, double?> mergeGoalEdits(
  Map<String, double?> stored,
  Map<String, double?> edited,
) {
  final merged = Map<String, double?>.of(stored);
  edited.forEach((key, value) => merged[key] = value);
  return merged;
}
