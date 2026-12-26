import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Light haptic tick for wheel detents and drag drop-line crossings,
/// throttled so a fast spin / edge-scroll cannot turn into a buzz.
///
/// On web (iOS Safari has no Vibration API) [HapticFeedback] is a no-op;
/// callers pair this with a visual flash / highlight as the equivalent
/// signal, so nothing here claims web vibration.
class ThrottledHaptics {
  ThrottledHaptics._();

  static const Duration defaultMinInterval = Duration(milliseconds: 60);

  static DateTime? _lastFiredAt;

  /// Fires [action] (default: a selection click) unless the previous
  /// tick was less than [minInterval] ago. Returns whether it fired.
  static bool tryFire({
    DateTime? now,
    void Function()? action,
    Duration minInterval = defaultMinInterval,
  }) {
    final at = now ?? DateTime.now();
    final last = _lastFiredAt;
    if (last != null && at.difference(last) < minInterval) return false;
    _lastFiredAt = at;
    (action ?? HapticFeedback.selectionClick)();
    return true;
  }

  @visibleForTesting
  static void reset() => _lastFiredAt = null;
}

/// Inline option wheel (GY 2026-12-26: g/ml unit choice as a wheel with
/// a light tick per detent, like a combination lock) replacing the unit
/// dropdowns. Scrolling across each item ticks once (throttled) and
/// flashes the centre band — the visual substitute where vibration is
/// unavailable (web). Visible items stay tappable for anyone who does
/// not scroll wheels.
///
/// This widget is selector UI only: it reports the chosen option through
/// [onChanged] and never converts quantities itself.
class WheelOptionSelector<T> extends StatefulWidget {
  final List<T> options;
  final List<String> labels;
  final T selected;
  final ValueChanged<T> onChanged;
  final double height;
  final double itemExtent;
  final String? semanticIdentifier;

  const WheelOptionSelector({
    super.key,
    required this.options,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.height = 108,
    this.itemExtent = 36,
    this.semanticIdentifier,
  });

  @override
  State<WheelOptionSelector<T>> createState() => _WheelOptionSelectorState<T>();
}

class _WheelOptionSelectorState<T> extends State<WheelOptionSelector<T>> {
  late final FixedExtentScrollController _controller;
  late int _selectedIndex;

  /// Index last reported through [WheelOptionSelector.onChanged]. The
  /// parent echoes it back as `selected`; that echo must not make the
  /// wheel jump mid-scroll. A genuinely external change (quick-serving
  /// chip, portion reference) differs from this and does jump.
  int? _lastEmittedIndex;

  bool _flash = false;
  Timer? _flashTimer;

  /// Set while jumping to an externally chosen option, so the jump
  /// itself does not tick or re-report the option the parent just set.
  bool _suppressJumpEmit = false;

  /// Options paired with their labels, blank labels and duplicate
  /// options dropped (audit 2026-12-26 §1: the wheel must never
  /// scroll onto an empty unit). A label list shorter than the
  /// options truncates rather than throwing in the builder.
  List<(T, String)> get _entries {
    final seen = <T>{};
    final count = widget.options.length < widget.labels.length
        ? widget.options.length
        : widget.labels.length;
    return [
      for (var i = 0; i < count; i++)
        if (widget.labels[i].trim().isNotEmpty &&
            seen.add(widget.options[i]))
          (widget.options[i], widget.labels[i]),
    ];
  }

  int get _externalIndex {
    final index = _entries.indexWhere((e) => e.$1 == widget.selected);
    return index < 0 ? 0 : index;
  }

  @override
  void initState() {
    super.initState();
    _selectedIndex = _externalIndex;
    _controller = FixedExtentScrollController(initialItem: _selectedIndex);
  }

  @override
  void didUpdateWidget(WheelOptionSelector<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final external = _externalIndex;
    if (external != _selectedIndex && external != _lastEmittedIndex) {
      _selectedIndex = external;
      _suppressJumpEmit = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.hasClients) {
          _controller.jumpToItem(_selectedIndex);
        }
        _suppressJumpEmit = false;
      });
    }
  }

  @override
  void dispose() {
    _flashTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onSelectedItemChanged(int index) {
    if (_suppressJumpEmit && index == _selectedIndex) {
      _lastEmittedIndex = index;
      return;
    }
    if (index == _selectedIndex && index == _lastEmittedIndex) return;
    setState(() {
      _selectedIndex = index;
      _flash = true;
    });
    _flashTimer?.cancel();
    _flashTimer = Timer(const Duration(milliseconds: 140), () {
      if (mounted) setState(() => _flash = false);
    });
    ThrottledHaptics.tryFire();
    _lastEmittedIndex = index;
    final entries = _entries;
    if (index < 0 || index >= entries.length) return;
    widget.onChanged(entries[index].$1);
  }

  void _tapItem(int index) {
    if (index == _selectedIndex) return;
    _controller.animateToItem(
      index,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entries;
    if (entries.isEmpty) return const SizedBox.shrink();
    // Single surviving option: nothing to scroll to, so lock the
    // wheel and drop the arrows instead of letting it roll onto
    // the blank slots either side (audit 2026-12-26 §1).
    final single = entries.length < 2;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final wheel = SizedBox(
      height: widget.height,
      child: Stack(
        children: [
          Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              height: widget.itemExtent,
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: _flash ? 0.22 : 0.10),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: scheme.primary.withValues(alpha: _flash ? 0.8 : 0.35),
                  width: _flash ? 1.6 : 1,
                ),
              ),
            ),
          ),
          ListWheelScrollView.useDelegate(
            controller: _controller,
            itemExtent: widget.itemExtent,
            physics: single
                ? const NeverScrollableScrollPhysics()
                : const FixedExtentScrollPhysics(),
            diameterRatio: 1.6,
            onSelectedItemChanged: _onSelectedItemChanged,
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: entries.length,
              builder: (context, index) => GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _tapItem(index),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      entries[index].$2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: index == _selectedIndex
                          ? text.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurface,
                            )
                          : text.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (!single) ...[
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Icon(Icons.keyboard_arrow_up_rounded, size: 16),
              ),
            ),
            const Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Icon(Icons.keyboard_arrow_down_rounded, size: 16),
              ),
            ),
          ],
        ],
      ),
    );
    final identifier = widget.semanticIdentifier;
    if (identifier == null) return wheel;
    return Semantics(identifier: identifier, container: true, child: wheel);
  }
}
