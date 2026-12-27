/// Drop-zone signal line for long-press dragging (GY 2026-12-26):
/// the whole meal section (or the trash bar) is droppable, but the
/// confirmation signal — one light vibration, or the visual highlight
/// on web where vibration is unavailable — fires only when the finger
/// crosses a line about 1/3 down the zone ("central, slightly high",
/// so dragging up from below crosses it sooner than the top edge and
/// dragging down crosses it soon after entering).
///
/// Rules: crossing the line inside a zone signals exactly once for
/// that entry; leaving the zone never signals; moving around inside
/// the same zone after signalling never re-signals. Re-entering the
/// zone (after [reset] on leave) can signal again. Areas that are not
/// drop zones at all (the copy-yesterday row) simply never feed this
/// tracker, so they stay silent and a release there drops nothing.
class DropLineSignal {
  /// Signal line position as a fraction of the zone height, from top.
  static const double lineFraction = 1 / 3;

  double? _lastFraction;
  bool _signaled = false;

  /// Whether the signal has fired for the current entry into the zone
  /// (drives the visual highlight).
  bool get signaled => _signaled;

  /// Feed the finger's vertical position inside the zone as a fraction
  /// of the zone height (0 = top edge, 1 = bottom edge). Returns true
  /// exactly on the move that crosses the signal line.
  bool update(double fraction) {
    final clamped = fraction.clamp(0.0, 1.0);
    final last = _lastFraction;
    _lastFraction = clamped;
    if (_signaled || last == null) return false;
    final crossedDown = last < lineFraction && clamped >= lineFraction;
    final crossedUp = last > lineFraction && clamped <= lineFraction;
    if (crossedDown || crossedUp) {
      _signaled = true;
      return true;
    }
    return false;
  }

  /// The finger left the zone (or the drop finished): no signal for
  /// leaving, and the next entry starts fresh.
  void reset() {
    _lastFraction = null;
    _signaled = false;
  }
}
