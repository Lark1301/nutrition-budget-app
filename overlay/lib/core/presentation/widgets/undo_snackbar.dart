import 'package:flutter/material.dart';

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
const Duration undoSnackBarDuration = Duration(seconds: 5);
const Duration restoredSnackBarDuration = Duration(seconds: 2);
const EdgeInsets undoSnackBarMargin = EdgeInsets.fromLTRB(16, 0, 16, 110);

SnackBar buildUndoSnackBar({
  required String message,
  required VoidCallback onUndo,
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
    action: SnackBarAction(label: '撤销', onPressed: onUndo),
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
void showUndoSnackBar(
  ScaffoldMessengerState messenger, {
  required String message,
  required VoidCallback onUndo,
}) {
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(buildUndoSnackBar(message: message, onUndo: onUndo));
}

/// BUILD-17 P1 (audit-20261227-16 item 9): ONE undo path for add /
/// delete / move / copy. Every such action shows this bar: same 5s
/// [undoSnackBarDuration], same floating placement, replaces
/// whatever is showing, one undo execution per bar (double-tap
/// guard), then a short confirmation bar so an undo whose effect
/// is off-screen does not read as "nothing happened". Dismissal on
/// bottom-tab switch is MainScreen's hideCurrentSnackBar (see
/// above), shared by all of them.
///
/// [onUndo] performs the reversal (delete the added/copied entries,
/// restore the deleted/moved one) and refreshes; [undoneMessage]
/// is the confirmation text, e.g. 已撤销添加.
void showUndoableSnackBar(
  ScaffoldMessengerState messenger, {
  required String message,
  required Future<void> Function() onUndo,
  required String undoneMessage,
}) {
  var undoStarted = false;
  showUndoSnackBar(
    messenger,
    message: message,
    onUndo: () async {
      if (undoStarted) return;
      undoStarted = true;
      await onUndo();
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(buildRestoredSnackBar(undoneMessage));
    },
  );
}
