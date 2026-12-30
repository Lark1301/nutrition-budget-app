import 'dart:async';

import 'package:flutter/material.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/presentation/widgets/wheel_selector.dart';
import 'package:opennutritracker/core/utils/bounds/validator.dart';
import 'package:opennutritracker/generated/l10n.dart';

/// Vertical scroll wheels for the profile dialogs (birthday / height /
/// weight), Cronometer-style. Wheels are display/input only: callers keep
/// the canonical metric value (cm / kg / [DateTime]) and convert at the
/// edge, so toggling units never rewrites stored data by itself.

/// One labelled wheel column. [labels] are shown top-to-bottom;
/// [initialIndex] is clamped into range.
class ValueWheel extends StatefulWidget {
  /// Row height, aligned with the unit wheel
  /// (WheelOptionSelector.itemExtent, GY 2026-12-26 audit item 2):
  /// 44 made each detent a long drag, so the wheel lagged the finger.
  static const double itemExtent = 36;

  /// Five rows visible (5 x [itemExtent]); same dialog footprint as
  /// the old 180dp height, now an exact multiple of the row height
  /// so the centre band and neighbours line up without a half row.
  static const double height = itemExtent * 5;

  final List<String> labels;
  final int initialIndex;
  final ValueChanged<int> onChanged;
  final double width;

  const ValueWheel({
    super.key,
    required this.labels,
    required this.initialIndex,
    required this.onChanged,
    this.width = 96,
  });

  @override
  State<ValueWheel> createState() => _ValueWheelState();
}

class _ValueWheelState extends State<ValueWheel> {
  late final FixedExtentScrollController _controller;
  late int _selected;

  /// Centre-band flash on each detent: the visual signal where
  /// vibration is unavailable (web / iOS Safari).
  bool _flash = false;
  Timer? _flashTimer;

  /// Programmatic jumps (unit toggle, month-length change) must not
  /// tick or re-report a value the caller already holds.
  bool _suppressJumpEmit = false;

  int get _clampedInitial =>
      widget.initialIndex.clamp(0, widget.labels.length - 1);

  @override
  void initState() {
    super.initState();
    _selected = _clampedInitial;
    _controller = FixedExtentScrollController(initialItem: _selected);
  }

  @override
  void didUpdateWidget(ValueWheel oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Jump only on a genuinely external change: a unit toggle or a
    // month-length clamp (Jan 31 -> Feb 28, leap Feb 29 -> Feb 28)
    // moves the centre to an index the wheel is not already on.
    // The parent echoing the user's own scroll back as initialIndex
    // lands on _selected and must not jump — jumpToItem mid-fling
    // kills the momentum and is what made the wheel feel unresponsive
    // (audit item 2). The clamp jump is suppressed (no tick, no
    // onChanged), so the day settles on the clamped value once and
    // never bounces back toward the invalid date.
    if (_clampedInitial != _selected) {
      _selected = _clampedInitial;
      _suppressJumpEmit = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.hasClients) {
          _controller.jumpToItem(_selected);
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
    if (_suppressJumpEmit) {
      _selected = index;
      return;
    }
    if (index == _selected) return;
    setState(() {
      _selected = index;
      _flash = true;
    });
    _flashTimer?.cancel();
    _flashTimer = Timer(const Duration(milliseconds: 140), () {
      if (mounted) setState(() => _flash = false);
    });
    // One light tick per detent crossed, throttled (combination-lock
    // feel, GY 2026-12-26); web gets the band flash instead.
    ThrottledHaptics.tryFire();
    widget.onChanged(index);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return SizedBox(
      width: widget.width,
      height: ValueWheel.height,
      child: Stack(
        children: [
          Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              height: ValueWheel.itemExtent,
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
            itemExtent: ValueWheel.itemExtent,
            physics: const FixedExtentScrollPhysics(),
            diameterRatio: 1.6,
            onSelectedItemChanged: _onSelectedItemChanged,
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: widget.labels.length,
              // Visible items stay tappable, not scroll-only.
              builder: (context, index) => GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (index != _selected) {
                    _controller.animateToItem(
                      index,
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOut,
                    );
                  }
                },
                child: Center(
                  child: Text(
                    widget.labels[index],
                    maxLines: 1,
                    style: index == _selected
                        ? text.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurface,
                          )
                        : text.titleMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Days in [month] of [year] (leap-aware).
int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// Clamps a wheel-picked y/m/d into a real date inside the accepted
/// birthday bounds (see [ValueValidator.clampBirthday]).
DateTime birthdayFromWheels(int year, int month, int day, {DateTime? now}) {
  final safeDay = day.clamp(1, daysInMonth(year, month));
  return ValueValidator.clampBirthday(DateTime(year, month, safeDay), now: now);
}

/// Whole years old on [now] (default today) for someone born on
/// [birthday]; the birthday itself already counts.
int ageOn(DateTime birthday, {DateTime? now}) {
  final today = now ?? DateTime.now();
  var age = today.year - birthday.year;
  final birthdayThisYear = DateTime(today.year, birthday.month, birthday.day);
  if (DateTime(today.year, today.month, today.day).isBefore(birthdayThisYear)) {
    age--;
  }
  return age < 0 ? 0 : age;
}

/// Birthday picker with year / month / day wheels. Pops the picked
/// [DateTime], or null on cancel. Bounds match the old date picker:
/// [ValueValidator.getFirstDate] .. [ValueValidator.getLastDate], so the
/// age fed to budget tables can never leave the accepted range.
class BirthdayWheelDialog extends StatefulWidget {
  final DateTime initialBirthday;

  const BirthdayWheelDialog({super.key, required this.initialBirthday});

  @override
  State<BirthdayWheelDialog> createState() => _BirthdayWheelDialogState();
}

class _BirthdayWheelDialogState extends State<BirthdayWheelDialog> {
  late int _year;
  late int _month;
  late int _day;

  late final int _firstYear;
  late final int _lastYear;

  @override
  void initState() {
    super.initState();
    final clamped = ValueValidator.clampBirthday(widget.initialBirthday);
    _year = clamped.year;
    _month = clamped.month;
    _day = clamped.day;
    _firstYear = ValueValidator.getFirstDate().year;
    _lastYear = ValueValidator.getLastDate().year;
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final isZh = locale.languageCode == 'zh';
    final years = [for (var y = _firstYear; y <= _lastYear; y++) y];
    final dayCount = daysInMonth(_year, _month);
    final picked = birthdayFromWheels(_year, _month, _day);
    final age = ageOn(picked);
    return AlertDialog(
      title: Text(
        uiText(
          locale,
          zh: '选择生日',
          hant: '選擇生日',
          es: 'Selecciona tu fecha de nacimiento',
          en: 'Select birthday',
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Semantics(
                identifier: 'birthday-wheel-year',
                child: ValueWheel(
                  width: 92,
                  labels: [for (final y in years) '$y'],
                  initialIndex: _year - _firstYear,
                  onChanged: (i) => setState(() {
                    _year = years[i];
                    _day = _day.clamp(1, daysInMonth(_year, _month));
                  }),
                ),
              ),
              Semantics(
                identifier: 'birthday-wheel-month',
                child: ValueWheel(
                  width: 72,
                  labels: [for (var m = 1; m <= 12; m++) isZh ? '$m月' : '$m'],
                  initialIndex: _month - 1,
                  onChanged: (i) => setState(() {
                    _month = i + 1;
                    _day = _day.clamp(1, daysInMonth(_year, _month));
                  }),
                ),
              ),
              Semantics(
                identifier: 'birthday-wheel-day',
                child: ValueWheel(
                  // Keyed by month length so a 31 -> 28 day switch rebuilds
                  // the wheel instead of leaving the selection past the end.
                  key: ValueKey('birthday-days-$dayCount'),
                  width: 72,
                  labels: [
                    for (var d = 1; d <= dayCount; d++) isZh ? '$d日' : '$d',
                  ],
                  initialIndex: _day - 1,
                  onChanged: (i) => setState(() => _day = i + 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Full date + age, so a wheel overshoot on the year is
          // visible before confirming (age feeds the budget tables).
          Semantics(
            identifier: 'birthday-wheel-summary',
            child: Text(
              uiText(
                locale,
                zh: '${picked.year}年${picked.month}月${picked.day}日 · $age岁',
                hant: '${picked.year}年${picked.month}月${picked.day}日 · $age歲',
                es: '${picked.day}/${picked.month}/${picked.year} · $age años',
                en: '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')} · Age $age',
              ),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(S.of(context).dialogCancelLabel),
        ),
        Semantics(
          identifier: 'birthday-wheel-ok',
          child: TextButton(
            onPressed: () => Navigator.of(
              context,
            ).pop(birthdayFromWheels(_year, _month, _day)),
            child: Text(S.of(context).dialogOKLabel),
          ),
        ),
      ],
    );
  }
}
