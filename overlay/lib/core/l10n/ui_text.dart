import 'dart:ui' show Locale;

/// Four-language inline UI text (BUILD-17 fix batch, Orion/Astra
/// language-residue items).
///
/// The shipped UI languages are Simplified Chinese, Traditional
/// Chinese, English and Spanish. Newer NutriTier surfaces were
/// written Chinese-first with ad-hoc `isZh ? … : …` branches, which
/// leaked Chinese into the English/Spanish UI (undo bar, scanner
/// hints, settings rows, share dialogs…). This is the one picker
/// those surfaces share: every string carries all four variants at
/// the call site, so a missing translation is visible in review
/// instead of silently falling back to Chinese.
///
/// Traditional Chinese falls back to Simplified only when the
/// caller passes no [hant] variant — pass one wherever glyphs
/// differ. Unknown locales get English, never Chinese.
bool uiIsTraditionalChinese(Locale locale) =>
    locale.languageCode == 'zh' &&
    (locale.scriptCode == 'Hant' ||
        const {'TW', 'HK', 'MO'}.contains(locale.countryCode));

String uiText(
  Locale locale, {
  required String zh,
  String? hant,
  required String es,
  required String en,
}) {
  switch (locale.languageCode) {
    case 'zh':
      return uiIsTraditionalChinese(locale) ? (hant ?? zh) : zh;
    case 'es':
      return es;
    default:
      return en;
  }
}

/// Target-day label shared by the add flows (add-meal title, bulk
/// review, duplicate dialog): the selected date is always explicit,
/// a past day is marked as a backfill, today is named as today with
/// its date. [isToday] is the caller's logical-day verdict when it
/// has one; null falls back to a calendar comparison with [now].
String uiTargetDayLabel(
  Locale locale, {
  required DateTime day,
  bool? isToday,
  DateTime? now,
}) {
  final n = now ?? DateTime.now();
  final today =
      isToday ??
      (day.year == n.year && day.month == n.month && day.day == n.day);
  final dayOnly = DateTime(day.year, day.month, day.day);
  final nowOnly = DateTime(n.year, n.month, n.day);
  final isPast = !today && dayOnly.isBefore(nowOnly);
  final zhDate = '${day.month}月${day.day}日';
  final slashDate = '${day.day}/${day.month}';
  if (today) {
    return uiText(
      locale,
      zh: '今日（$zhDate）',
      hant: '今日（$zhDate）',
      es: 'hoy ($slashDate)',
      en: 'today ($slashDate)',
    );
  }
  if (isPast) {
    return uiText(
      locale,
      zh: '补记$zhDate',
      hant: '補記$zhDate',
      es: 'registro atrasado $slashDate',
      en: 'backfill $slashDate',
    );
  }
  return uiText(locale, zh: zhDate, hant: zhDate, es: slashDate, en: slashDate);
}

String uiDeletedText(Locale locale, String name) => uiText(
  locale,
  zh: '已删除 $name',
  hant: '已刪除 $name',
  es: 'Eliminado: $name',
  en: 'Deleted $name',
);

String uiRestoredText(Locale locale, String name) => uiText(
  locale,
  zh: '已恢复 $name',
  hant: '已恢復 $name',
  es: 'Restaurado: $name',
  en: 'Restored $name',
);

String uiDeletedMealText(Locale locale, int count) => uiText(
  locale,
  zh: '已删除整餐 $count 条',
  hant: '已刪除整餐 $count 條',
  es: 'Comida eliminada ($count registros)',
  en: 'Deleted whole meal ($count entries)',
);

String uiRestoredMealText(Locale locale, int count) => uiText(
  locale,
  zh: '已恢复整餐 $count 条',
  hant: '已恢復整餐 $count 條',
  es: 'Comida restaurada ($count registros)',
  en: 'Restored whole meal ($count entries)',
);

String uiCopiedText(Locale locale, String name) => uiText(
  locale,
  zh: '已复制 $name',
  hant: '已複製 $name',
  es: 'Copiado: $name',
  en: 'Copied $name',
);

String uiUndoCopyText(Locale locale) => uiText(
  locale,
  zh: '已撤销复制',
  hant: '已撤銷複製',
  es: 'Copia deshecha',
  en: 'Copy undone',
);

String uiUndoAddText(Locale locale, [String? detail]) => uiText(
  locale,
  zh: detail == null ? '已撤销添加' : '已撤销添加 $detail',
  hant: detail == null ? '已撤銷添加' : '已撤銷添加 $detail',
  es: detail == null ? 'Registro deshecho' : 'Registro deshecho: $detail',
  en: detail == null ? 'Add undone' : 'Add undone: $detail',
);

String uiUndoQueuedText(Locale locale, [int? count]) => uiText(
  locale,
  zh: count == null ? '已撤销加入待记' : '已撤销加入待记 $count 条',
  hant: count == null ? '已撤銷加入待記' : '已撤銷加入待記 $count 條',
  es: count == null
      ? 'Retirado de la lista por registrar'
      : 'Retirados de la lista: $count',
  en: count == null
      ? 'Removed from the to-log list'
      : 'Removed $count from the to-log list',
);

String uiEntryFallback(Locale locale) =>
    uiText(locale, zh: '条目', hant: '條目', es: 'registro', en: 'entry');
