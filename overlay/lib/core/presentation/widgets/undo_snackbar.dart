import 'dart:async';

import 'package:flutter/material.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';

/// Shared undo SnackBar (BUILD 20261226-11, Orion/GY audit): the bar
/// used to linger ~7s across pages (6s duration + enter/exit
/// animation) and sit over the bottom bar / centre FAB. One helper
/// now owns the timing and placement for every delete-undo path
/// (diary trash/menu, legacy home) so they cannot drift apart:
///
///  * [undoSnackBarDuration] 5s with `persist: false` — with an
///    action present SnackBar.persist defaults to true and the
///    duration is ignored, which was the actual linger bug.
///  * floating with a 110dp bottom margin: the bottom bar is 78dp
///    and the centre-docked FAB protrudes ~28dp above it, so the
///    bar clears both instead of covering the nav labels.
///  * showing replaces whatever is on screen (hide first), so an
///    undo is never queued behind an earlier notice.
///
/// Dismissing on bottom-tab switch still needs MainScreen's
/// `_setPage` to call `ScaffoldMessenger.of(context)
/// .hideCurrentSnackBar()` — the tab switch is invisible from here
/// (IndexedStack keeps pages alive, no route change fires).
///
/// BUILD-17 fix batch (Orion: 撤销点击未撤销): the action label is
/// localised from the messenger's own context (it was hard-coded
/// 撤销 in every language), and an undo that throws is no longer
/// silent — the bar says the undo failed and offers the action
/// again instead of dismissing as if it had worked. The
/// double-tap guard only latches on success, so a failed undo can
/// be retried from the failure bar.
const Duration undoSnackBarDuration = Duration(seconds: 5);
const Duration restoredSnackBarDuration = Duration(seconds: 2);
const EdgeInsets undoSnackBarMargin = EdgeInsets.fromLTRB(16, 0, 16, 110);

String undoActionLabel(Locale locale) =>
    uiText(locale, zh: '撤销', hant: '撤銷', es: 'Deshacer', en: 'Undo');

String undoFailedMessage(Locale locale) => uiText(
  locale,
  zh: '撤销失败，记录未恢复，请再点一次撤销',
  hant: '撤銷失敗，記錄未恢復，請再點一次撤銷',
  es: 'No se pudo deshacer; toca Deshacer otra vez',
  en: 'Undo failed — nothing was restored. Tap Undo to retry',
);

SnackBar buildUndoSnackBar({
  required String message,
  required VoidCallback onUndo,
  String? undoLabel,
}) {
  return SnackBar(
    // persist:false is load-bearing: with an action present,
    // SnackBar.persist defaults to TRUE and the duration is
    // ignored — that was the real cause of the bar lingering
    // across pages until dismissed (BUILD 20261226-11 audit).
    persist: false,
    duration: undoSnackBarDuration,
    behavior: SnackBarBehavior.floating,
    margin: undoSnackBarMargin,
    content: Text(message),
    action: SnackBarAction(
      label: undoLabel ?? undoActionLabel(const Locale('en')),
      onPressed: onUndo,
    ),
  );
}

SnackBar buildRestoredSnackBar(String message) {
  return SnackBar(
    duration: restoredSnackBarDuration,
    behavior: SnackBarBehavior.floating,
    margin: undoSnackBarMargin,
    content: Text(message),
  );
}

/// Shows [buildUndoSnackBar] on [messenger], replacing any bar
/// currently showing so this undo is the one on screen now.
/// [onUndo] may be async: a throw surfaces as a failure bar with
/// the undo action offered again (never a silent dismissal).
void showUndoSnackBar(
  ScaffoldMessengerState messenger, {
  required String message,
  required FutureOr<void> Function() onUndo,
  String? undoneMessage,
}) {
  final locale = Localizations.maybeLocaleOf(messenger.context);
  var undoRunning = false;
  var undoDone = false;

  Future<void> attempt() async {
    if (undoRunning || undoDone) return;
    undoRunning = true;
    try {
      await onUndo();
      undoDone = true;
      if (undoneMessage != null) {
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(buildRestoredSnackBar(undoneMessage));
      }
    } catch (_) {
      // Failure must be visible and retryable: re-show the bar
      // with the failure wording and the same action.
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        buildUndoSnackBar(
          message: undoFailedMessage(locale ?? const Locale('en')),
          undoLabel: undoActionLabel(locale ?? const Locale('en')),
          onUndo: () => unawaited(attempt()),
        ),
      );
    } finally {
      undoRunning = false;
    }
  }

  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    buildUndoSnackBar(
      message: message,
      undoLabel: undoActionLabel(locale ?? const Locale('en')),
      onUndo: () => unawaited(attempt()),
    ),
  );
}

/// BUILD-17 P1 (audit-20261227-16 item 9): ONE undo path for add /
/// delete / move / copy. Every such action shows this bar: same 5s
/// [undoSnackBarDuration], same floating placement, replaces
/// whatever is showing, one successful undo execution per bar
/// (double-tap guard), then a short confirmation bar so an undo
/// whose effect is off-screen does not read as "nothing happened".
/// Dismissal on bottom-tab switch is MainScreen's
/// hideCurrentSnackBar (see above), shared by all of them.
///
/// [onUndo] performs the reversal (delete the added/copied entries,
/// restore the deleted/moved one) and refreshes; [undoneMessage]
/// is the confirmation text, e.g. 已撤销添加. A throwing [onUndo]
/// shows the failure bar and can be retried (fix batch).
void showUndoableSnackBar(
  ScaffoldMessengerState messenger, {
  required String message,
  required Future<void> Function() onUndo,
  required String undoneMessage,
}) {
  showUndoSnackBar(
    messenger,
    message: message,
    onUndo: onUndo,
    undoneMessage: undoneMessage,
  );
}
