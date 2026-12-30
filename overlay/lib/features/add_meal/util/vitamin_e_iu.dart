import 'dart:ui' show Locale;

import 'package:opennutritracker/core/l10n/ui_text.dart';

/// Vitamin E IU conversion (GY 2026-12-28 ruling, fix22).
///
/// 1 IU natural (d-alpha-tocopherol) = 0.67 mg alpha-TE;
/// 1 IU synthetic (dl-alpha-tocopheryl acetate) = 0.45 mg.
/// When the form is unknown the entry context decides the
/// default: food entry 0.67 (natural tocopherols in food),
/// supplement entry 0.45 (most supplement/fortified vitamin E
/// is synthetic acetate). Fortified foods follow whichever
/// entry they were found/entered through. Any IU-derived
/// value is an estimate caliber and must be labelled as such;
/// it still counts toward the 300 mg UL reminder, marked
/// as containing an estimate.
enum VitaminEForm { natural, synthetic, unknown }

double vitaminEIuFactor(VitaminEForm form, {required bool supplementEntry}) =>
    switch (form) {
      VitaminEForm.natural => 0.67,
      VitaminEForm.synthetic => 0.45,
      VitaminEForm.unknown => supplementEntry ? 0.45 : 0.67,
    };

double vitaminEIuToMg(
  double iu,
  VitaminEForm form, {
  required bool supplementEntry,
}) => iu * vitaminEIuFactor(form, supplementEntry: supplementEntry);

/// Estimate-caliber note, e.g. 估算：按合成0.45. Display label only;
/// the conversion factor itself is unchanged.
String vitaminEIuNote(
  Locale locale,
  VitaminEForm form, {
  required bool supplementEntry,
}) {
  final factor = vitaminEIuFactor(form, supplementEntry: supplementEntry);
  final formLabel = switch (form) {
    VitaminEForm.natural => uiText(
      locale,
      zh: '天然',
      hant: '天然',
      es: 'natural',
      en: 'natural',
    ),
    VitaminEForm.synthetic => uiText(
      locale,
      zh: '合成',
      hant: '合成',
      es: 'sintético',
      en: 'synthetic',
    ),
    VitaminEForm.unknown =>
      supplementEntry
          ? uiText(
              locale,
              zh: '不确定·补剂端默认合成',
              hant: '不確定·補劑端預設合成',
              es: 'incierto · suplemento: sintético por defecto',
              en: 'uncertain · supplement defaults to synthetic',
            )
          : uiText(
              locale,
              zh: '不确定·食物端默认天然',
              hant: '不確定·食物端預設天然',
              es: 'incierto · alimento: natural por defecto',
              en: 'uncertain · food defaults to natural',
            ),
  };
  return uiText(
    locale,
    zh: '估算：按$formLabel$factor',
    hant: '估算：按$formLabel$factor',
    es: 'Estimación: $formLabel ×$factor',
    en: 'Estimate: $formLabel ×$factor',
  );
}

/// Chinese note kept for existing call sites that have no locale
/// yet; locale-aware callers should use [vitaminEIuNote].
String vitaminEIuNoteZh(VitaminEForm form, {required bool supplementEntry}) =>
    vitaminEIuNote(const Locale('zh'), form, supplementEntry: supplementEntry);
