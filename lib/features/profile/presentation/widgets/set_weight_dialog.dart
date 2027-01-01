import 'package:flutter/material.dart';
import 'package:opennutritracker/core/domain/entity/body_weight_unit_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/utils/calc/day_boundary_calc.dart';
import 'package:opennutritracker/core/utils/calc/unit_calc.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/body_weight_input.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/profile_wheel_pickers.dart';
import 'package:opennutritracker/generated/l10n.dart';

/// Weight wheels (integer + tenth) with an in-dialog kg / lbs toggle.
/// The canonical value is always kilograms: wheels convert at the edge,
/// and toggling units without scrolling returns the original kg
/// untouched. Stones keep the existing text input (no kg/lbs toggle —
/// switching away from st is a Settings choice). [onUnitChanged] lets
/// the caller persist kg/lbs to the existing body-weight-unit
/// preference.
class SetWeightDialog extends StatefulWidget {
  /// The user's current weight in kilograms. Callers always work in kg.
  final double initialKg;
  final BodyWeightUnit unit;

  /// When true, the dialog shows a date selector so a reading can be
  /// logged against a past day (backfilling history from the Trends
  /// view), and it pops `(weight: ..., date: ...)` where weight is kg.
  /// When false — the default, used by the home chip — it logs against
  /// today and pops just the kg double, so existing callers are
  /// unaffected.
  final bool allowDateSelection;

  final ValueChanged<BodyWeightUnit>? onUnitChanged;

  const SetWeightDialog({
    super.key,
    required this.initialKg,
    required this.unit,
    this.allowDateSelection = false,
    this.onUnitChanged,
  });

  @override
  State<SetWeightDialog> createState() => _SetWeightDialogState();
}

class _SetWeightDialogState extends State<SetWeightDialog> {
  late BodyWeightUnit _unit;

  /// Canonical kilograms. Only a wheel scroll rewrites it; a unit
  /// toggle alone must not drift the stored value through rounding.
  late double _kg;

  // Stones path: kg reported by BodyWeightInput, null if invalid/empty.
  double? _stKg;

  // Date-only (midnight) so it never sits after the date-only lastDate
  // bound.
  late DateTime _selectedDate;

  /// fix26.63: the dialog opens on the logical today (the diary
  /// day still running at 02:00 under a 04:00 boundary), and the
  /// picker cannot go past it — filing under the calendar day
  /// while the diary is still on yesterday split the reading
  /// from the day it locks. Starts as the calendar day until the
  /// config lands; a date the user already picked stands.
  late DateTime _logicalToday;
  bool _datePicked = false;

  @override
  void initState() {
    super.initState();
    _unit = widget.unit;
    _kg = widget.initialKg;
    _stKg = widget.initialKg;
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _logicalToday = _selectedDate;
    _freezeIntRange();
    _loadLogicalToday();
  }

  Future<void> _loadLogicalToday() async {
    try {
      if (!locator.isRegistered<GetConfigUsecase>()) return;
      final config = await locator<GetConfigUsecase>().getConfig();
      final logical = DayBoundaryCalc.currentLogicalDayLabel(
        config.dayStartOffsetHours,
        config.dayStartOffsetMinutes,
      );
      if (!mounted) return;
      setState(() {
        _logicalToday = logical;
        if (!_datePicked) _selectedDate = logical;
      });
    } catch (_) {
      // Config unavailable: calendar day stands.
    }
  }

  bool get _isLb => _unit == BodyWeightUnit.lb;

  /// Display value in the current unit, one decimal.
  double get _display =>
      _isLb ? UnitCalc.kgToLbs(_kg) : double.parse(_kg.toStringAsFixed(1));

  /// Wheel range around the starting weight, so nobody scrolls from 20
  /// to 90. Wide enough for any real change in one sitting. Frozen
  /// for the unit session (recomputed only on a kg/lbs toggle): the
  /// range used to follow the scrolled value, so every detent changed
  /// the wheel's key/labels and rebuilt its scroll state mid-drag —
  /// the weight wheel could not follow the finger (audit item 2).
  late (int, int) _intRange;

  void _freezeIntRange() {
    final centre = _display.floor();
    final span = _isLb ? 130 : 60;
    final lo = (centre - span).clamp(2, 100000);
    _intRange = (lo, centre + span);
  }

  void _onWheelChanged(int intPart, int tenth) {
    final display = intPart + tenth / 10;
    setState(() {
      _kg = _isLb ? UnitCalc.lbsToKg(display) : display;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isAfter(_logicalToday)
          ? _logicalToday
          : _selectedDate,
      firstDate: DateTime(2000),
      lastDate: _logicalToday,
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _datePicked = true;
      });
    }
  }

  void _submit() {
    final double kg;
    if (_unit == BodyWeightUnit.st) {
      final valid = _stKg;
      if (valid == null) {
        Navigator.of(context).pop();
        return;
      }
      kg = valid;
    } else {
      kg = _kg;
    }
    if (widget.allowDateSelection) {
      Navigator.pop(context, (weight: kg, date: _selectedDate));
    } else {
      Navigator.pop(context, kg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (lo, hi) = _intRange;
    final intValues = [for (var v = lo; v <= hi; v++) v];
    final display = _display;
    final intPart = display.floor().clamp(lo, hi);
    final tenth = ((display - display.floor()) * 10).round().clamp(0, 9);
    return AlertDialog(
      title: Text(S.of(context).selectWeightDialogLabel),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_unit == BodyWeightUnit.st)
            BodyWeightInput(
              initialKg: widget.initialKg,
              unit: BodyWeightUnit.st,
              identifierPrefix: 'set-weight-dialog',
              autofocus: true,
              onChangedKg: (kg) => setState(() => _stKg = kg),
            )
          else ...[
            Semantics(
              identifier: 'set-weight-unit-toggle',
              child: SegmentedButton<BodyWeightUnit>(
                segments: [
                  ButtonSegment(
                    value: BodyWeightUnit.kg,
                    label: Text(S.of(context).kgLabel),
                  ),
                  ButtonSegment(
                    value: BodyWeightUnit.lb,
                    label: Text(S.of(context).lbsLabel),
                  ),
                ],
                selected: {_unit},
                onSelectionChanged: (selection) {
                  setState(() {
                    _unit = selection.first;
                    _freezeIntRange();
                  });
                  widget.onUnitChanged?.call(_unit);
                },
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Semantics(
                  identifier: 'set-weight-wheel-int',
                  child: ValueWheel(
                    key: ValueKey('weight-wheel-int-$_unit-$lo'),
                    width: 110,
                    labels: [for (final v in intValues) '$v'],
                    initialIndex: intPart - lo,
                    onChanged: (i) => _onWheelChanged(intValues[i], tenth),
                  ),
                ),
                Text('.', style: Theme.of(context).textTheme.titleLarge),
                Semantics(
                  identifier: 'set-weight-wheel-tenth',
                  child: ValueWheel(
                    key: ValueKey('weight-wheel-tenth-$_unit'),
                    width: 64,
                    labels: [for (var t = 0; t <= 9; t++) '$t'],
                    initialIndex: tenth,
                    onChanged: (i) => _onWheelChanged(intPart, i),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _isLb ? S.of(context).lbsLabel : S.of(context).kgLabel,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ],
          if (widget.allowDateSelection) ...[
            const SizedBox(height: 8),
            Semantics(
              identifier: 'weight-date-picker',
              child: OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today_rounded, size: 18),
                label: Text(
                  MaterialLocalizations.of(
                    context,
                  ).formatMediumDate(_selectedDate),
                ),
                onPressed: _pickDate,
              ),
            ),
          ],
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(S.of(context).dialogCancelLabel),
        ),
        Semantics(
          identifier: 'set-weight-ok',
          child: TextButton(
            onPressed: _submit,
            child: Text(S.of(context).dialogOKLabel),
          ),
        ),
      ],
    );
  }
}
