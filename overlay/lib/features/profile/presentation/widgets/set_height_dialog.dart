import 'package:flutter/material.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/utils/calc/unit_calc.dart';
import 'package:opennutritracker/features/profile/presentation/widgets/profile_wheel_pickers.dart';
import 'package:opennutritracker/generated/l10n.dart';

/// Height wheel with an in-dialog cm / inch toggle. The canonical value
/// is always centimetres: the wheel only converts for display, and
/// toggling units without scrolling returns the original cm untouched
/// (no inch-rounding drift into storage). [onUnitChanged] lets the
/// caller persist the choice to the existing height-unit preference.
class SetHeightDialog extends StatefulWidget {
  /// The user's current height in centimetres.
  final double userHeightCm;
  final bool usesImperialUnits;
  final ValueChanged<bool>? onUnitChanged;

  const SetHeightDialog({
    super.key,
    required this.userHeightCm,
    required this.usesImperialUnits,
    this.onUnitChanged,
  });

  @override
  State<SetHeightDialog> createState() => _SetHeightDialogState();
}

class _SetHeightDialogState extends State<SetHeightDialog> {
  static const _minCm = 100;
  static const _maxCm = 250;
  static const _minInch = 39; // ≈ 99 cm
  static const _maxInch = 98; // ≈ 249 cm

  late bool _imperial;
  late double _cm;

  @override
  void initState() {
    super.initState();
    _imperial = widget.usesImperialUnits;
    _cm = widget.userHeightCm;
  }

  int get _displayValue => _imperial
      ? UnitCalc.cmToInches(_cm).round().clamp(_minInch, _maxInch)
      : _cm.round().clamp(_minCm, _maxCm);

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final min = _imperial ? _minInch : _minCm;
    final max = _imperial ? _maxInch : _maxCm;
    final values = [for (var v = min; v <= max; v++) v];
    final (feet, inches) = UnitCalc.cmToFeetInches(_cm);
    return AlertDialog(
      title: Text(S.of(context).selectHeightDialogLabel),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            identifier: 'set-height-unit-toggle',
            child: SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text(S.of(context).cmLabel)),
                ButtonSegment(
                  value: true,
                  label: Text(
                    uiText(
                      locale,
                      zh: '英寸 (in)',
                      hant: '英寸 (in)',
                      es: 'pulgadas (in)',
                      en: 'inch',
                    ),
                  ),
                ),
              ],
              selected: {_imperial},
              onSelectionChanged: (selection) {
                setState(() => _imperial = selection.first);
                widget.onUnitChanged?.call(_imperial);
              },
            ),
          ),
          const SizedBox(height: 8),
          Semantics(
            identifier: 'set-height-wheel',
            child: ValueWheel(
              key: ValueKey('height-wheel-$_imperial'),
              width: 140,
              labels: [
                for (final v in values)
                  _imperial ? '$v in' : '$v ${S.of(context).cmLabel}',
              ],
              initialIndex: _displayValue - min,
              onChanged: (i) => setState(() {
                final picked = values[i].toDouble();
                _cm = _imperial ? UnitCalc.inchesToCm(picked) : picked;
              }),
            ),
          ),
          if (_imperial)
            Text(
              '$feet ${S.of(context).ftLabel} $inches ${S.of(context).inLabel}'
              ' · ${_cm.round()} ${S.of(context).cmLabel}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(S.of(context).dialogCancelLabel),
        ),
        Semantics(
          identifier: 'set-height-ok',
          child: TextButton(
            onPressed: () => Navigator.pop(context, _cm),
            child: Text(S.of(context).dialogOKLabel),
          ),
        ),
      ],
    );
  }
}
