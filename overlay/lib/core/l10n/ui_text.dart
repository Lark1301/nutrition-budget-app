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

/// Note under the Trends streak number (audit-20261227-17 residual
/// item 8). A bare 0 beside "今日未达标，按截至昨日计" misleads
/// twice over: a user with no records at all has not "missed"
/// today, and a 0 with records means yesterday broke the run, not
/// that counting stopped at yesterday. The cases are kept apart:
/// no records in the selected window / today not recorded yet /
/// today recorded but not on track, for both a live streak and 0.
/// Wording only — the streak arithmetic itself is unchanged.
String uiStreakNoteText(
  Locale locale, {
  required int current,
  required bool hasAnyRecord,
  required bool todayRecorded,
  required bool todayOnTrack,
}) {
  if (!hasAnyRecord) {
    return uiText(
      locale,
      zh: '所选时段内暂无记录，记录并达标后开始连续计数',
      hant: '所選時段內暫無記錄，記錄並達標後開始連續計數',
      es: 'Sin registros en el periodo; la racha empieza al registrar y cumplir',
      en: 'No records in this period yet — the streak starts once a day is logged and on track',
    );
  }
  if (current > 0) {
    if (todayOnTrack) {
      return uiText(
        locale,
        zh: '含今日；今日未达标时按截至昨日计，不清零',
        hant: '含今日；今日未達標時按截至昨日計，不清零',
        es: 'Incluye hoy; si hoy aún no cumple, cuenta hasta ayer',
        en: 'Includes today; an unfinished today counts to yesterday',
      );
    }
    return todayRecorded
        ? uiText(
            locale,
            zh: '今日已记但未达标，按截至昨日计，不清零',
            hant: '今日已記但未達標，按截至昨日計，不清零',
            es: 'Hoy ya está registrado pero aún no cumple; cuenta hasta ayer',
            en: 'Today is logged but not on track yet — counted to yesterday, not reset',
          )
        : uiText(
            locale,
            zh: '今日尚未记录，按截至昨日计，不清零',
            hant: '今日尚未記錄，按截至昨日計，不清零',
            es: 'Hoy aún no hay registro; cuenta hasta ayer, no se reinicia',
            en: 'Nothing logged today yet — counted to yesterday, not reset',
          );
  }
  // current == 0 with records: yesterday was missing or off track,
  // so say that instead of implying a run counted to yesterday.
  return todayRecorded
      ? uiText(
          locale,
          zh: '今日已记但未达标，昨日也未达标或无记录；达标后重新开始连续计数',
          hant: '今日已記但未達標，昨日也未達標或無記錄；達標後重新開始連續計數',
          es: 'Hoy está registrado pero no cumple, y ayer tampoco; la racha reinicia al cumplir',
          en: 'Today is logged but not on track, and yesterday was not either — the streak restarts on the next on-track day',
        )
      : uiText(
          locale,
          zh: '今日尚未记录，昨日未达标或无记录；达标后开始连续计数',
          hant: '今日尚未記錄，昨日未達標或無記錄；達標後開始連續計數',
          es: 'Hoy aún no hay registro y ayer no cumplió; la racha empieza al cumplir',
          en: 'Nothing logged today yet, and yesterday was not on track — the streak starts on the next on-track day',
        );
}

/// Scanner empty/unusable-result prompt (audit-20261227-17
/// residual item 7): the camera saw something with no usable
/// product code (empty value, or a non-product code), or manual
/// entry was submitted empty. Always names the manual-entry way
/// out instead of leaving a silent camera/dialog.
String uiEmptyBarcodeText(Locale locale) => uiText(
  locale,
  zh: '未读到可用条码（空码或非商品码）。请对准条码重试，或改手动输入条码。',
  hant: '未讀到可用條碼（空碼或非商品碼）。請對準條碼重試，或改手動輸入條碼。',
  es: 'No se leyó un código válido (vacío o no es de producto). Reintenta o escribe el código a mano.',
  en: 'No usable barcode read (empty or not a product code). Aim again, or type the barcode instead.',
);

/// Inline error when the manual barcode field is submitted empty.
String uiEmptyBarcodeFieldText(Locale locale) => uiText(
  locale,
  zh: '条码为空，请输入条码数字',
  hant: '條碼為空，請輸入條碼數字',
  es: 'El código está vacío; escribe los dígitos',
  en: 'Barcode is empty — type the digits',
);
