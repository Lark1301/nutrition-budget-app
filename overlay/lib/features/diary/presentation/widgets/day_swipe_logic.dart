/// Day-flip swipe decision for the diary detail area
/// (BUILD 20261226-11): the old handler flipped the day on ANY
/// horizontal-drag end with non-zero velocity, so a fast drag that
/// started on a food entry (aiming to scroll, or the start of a
/// long-press drag that had not engaged yet) changed the date.
///
/// A flip now needs all of:
///  * the pointer did NOT start on an entry row ([startedOnEntry]
///    — entry rows report their pointer-down; dragging entries is
///    the long-press cross-meal/trash gesture, never a day flip),
///  * no entry drag is in progress ([draggingIntake]),
///  * a clear horizontal displacement of at least
///    [daySwipeMinDisplacement]dp (a short fast flick no longer
///    flips — displacement, not velocity, is the intent signal),
///  * horizontal dominance: |dx| at least twice |dy|, so a mostly
///    vertical scroll with sideways drift cannot flip,
///  * end velocity, when present, agreeing in sign with the
///    displacement (a drag out and fling back is a cancel).
///
/// Returns the day delta: +1 swipe-left (next day), -1 swipe-right
/// (previous day), 0 no flip. Pure logic so tests lock the
/// thresholds without a gesture arena.
const double daySwipeMinDisplacement = 72;

int daySwipeDelta({
  required double dx,
  required double dy,
  required double velocityX,
  required bool startedOnEntry,
  required bool draggingIntake,
}) {
  if (startedOnEntry || draggingIntake) return 0;
  if (dx.abs() < daySwipeMinDisplacement) return 0;
  if (dx.abs() < dy.abs() * 2) return 0;
  if (velocityX != 0 && (velocityX < 0) != (dx < 0)) return 0;
  return dx < 0 ? 1 : -1;
}
