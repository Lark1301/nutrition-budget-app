import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/bounds/validator.dart';
import 'package:opennutritracker/generated/l10n.dart';

/// Vertical scroll wheels for the profile dialogs (birthday / height /
/// weight), Cronometer-style. Wheels are display/input only: callers keep
/// the canonical metric value (cm / kg / [DateTime]) and convert at the
/// edge, so toggling units never rewrites stored data by itself.

/// One labelled wheel column. [labels] are shown top-to-bottom;
/// [initialIndex] is clamped into range.
class ValueWheel extends StatefulWidget {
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
    // Unit toggles rebuild the wheel with a new label set; jump (no
    // animation, no onChanged) so the same canonical value stays centred
    // and merely looking at the other unit cannot drift the stored value.
    if (oldWidget.labels.length != widget.labels.length ||
        oldWidget.initialIndex != widget.initialIndex) {
      _selected = _clampedInitial;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.hasClients) {
          _controller.jumpToItem(_selected);
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return SizedBox(
      width: widget.width,
      height: 180,
      child: Stack(
        children: [
          Center(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: scheme.primary.withValues(alpha: 0.35),
                ),
              ),
            ),
          ),
          ListWheelScrollView.useDelegate(
            controller: _controller,
            itemExtent: 44,
            physics: const FixedExtentScrollPhysics(),
            diameterRatio: 1.6,
            onSelectedItemChanged: (index) {
              setState(() => _selected = index);
              widget.onChanged(index);
            },
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: widget.labels.length,
              builder: (context, index) => Center(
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
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final years = [for (var y = _firstYear; y <= _lastYear; y++) y];
    final dayCount = daysInMonth(_year, _month);
    return AlertDialog(
      title: Text(isZh ? '选择生日' : 'Select birthday'),
      content: Row(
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
              labels: [for (var d = 1; d <= dayCount; d++) isZh ? '$d日' : '$d'],
              initialIndex: _day - 1,
              onChanged: (i) => setState(() => _day = i + 1),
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
