import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/presentation/widgets/wheel_selector.dart';
import 'package:opennutritracker/core/utils/calc/quantity_unit_converter.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/ul_warning_lines.dart';
import 'package:opennutritracker/features/add_meal/presentation/log_tray.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';

/// Quantity window shown when tapping + on a search result, and when
/// tapping a tray row to change its amount (GY 2026-12-22 23:22:
/// "我要看到填写数量的窗口而不是只能默认添加"). Quantity + unit
/// （鸡蛋颗/克） are editable; returns the chosen tray item, or null
/// when cancelled.
Future<LogTrayItem?> showQuantityDialog(
  BuildContext context, {
  required MealEntity meal,
  required double initialQuantity,
  required String initialUnit,

  /// UL-warning context (BUILD-14): target [day], the section
  /// being added to, and the tray whose queued items already
  /// count into the day total. [excludeQueued] is the tray row
  /// being edited, so it is not counted twice. All optional —
  /// without a day the dialog shows no warning lines.
  DateTime? day,
  IntakeTypeEntity? intakeType,
  LogTray? logTray,
  LogTrayItem? excludeQueued,
}) {
  return showDialog<LogTrayItem>(
    context: context,
    builder: (dialogContext) => _QuantityDialog(
      meal: meal,
      initialQuantity: initialQuantity,
      initialUnit: initialUnit,
      day: day,
      intakeType: intakeType,
      logTray: logTray,
      excludeQueued: excludeQueued,
    ),
  );
}

class _QuantityDialog extends StatefulWidget {
  final MealEntity meal;
  final double initialQuantity;
  final String initialUnit;
  final DateTime? day;
  final IntakeTypeEntity? intakeType;
  final LogTray? logTray;
  final LogTrayItem? excludeQueued;

  const _QuantityDialog({
    required this.meal,
    required this.initialQuantity,
    required this.initialUnit,
    this.day,
    this.intakeType,
    this.logTray,
    this.excludeQueued,
  });

  @override
  State<_QuantityDialog> createState() => _QuantityDialogState();
}

class _QuantityDialogState extends State<_QuantityDialog> {
  late final TextEditingController _controller;
  late String _unit;
  final _switchMemory = QuantitySwitchMemory();
  late final List<String> _units;

  /// fix26.63: the field opens on the two-decimal edit formatting
  /// (no float tail), so an unedited confirm must hand back the
  /// original quantity, not the rounded text parsed again — the
  /// same guard the edit dialog already carries.
  late final String _initialText;
  late final String _initialUnit;

  @override
  void initState() {
    super.initState();
    _units = quantityUnitOptions(widget.meal);
    _unit = _units.contains(widget.initialUnit)
        ? widget.initialUnit
        : _units.first;
    _initialUnit = _unit;
    _initialText = formatQuantityForEdit(widget.initialQuantity, _unit);
    _controller = TextEditingController(text: _initialText);
  }

  /// The quantity a confirm stores, in [_unit]: the original when
  /// the text is unedited (or only unit-switched, whose rounded
  /// reading [quantityFromEditedDisplay] recognises), the typed
  /// value when it was really edited.
  double? get _confirmedQuantity {
    final typed = _quantity;
    if (typed == null) return null;
    if (_controller.text.trim() == _initialText && _unit == _initialUnit) {
      return widget.initialQuantity;
    }
    final originalGrams = quantityToCanonicalGrams(
      widget.initialQuantity,
      _initialUnit,
      servingGrams: widget.meal.scalableServingQuantity,
      pieceGrams: eggPieceGrams,
    );
    if (originalGrams == null) return typed;
    final grams = quantityFromEditedDisplay(
      _controller.text,
      _unit,
      originalGrams: originalGrams,
      servingGrams: widget.meal.scalableServingQuantity,
      pieceGrams: eggPieceGrams,
    );
    if (grams == null) return typed;
    return canonicalGramsToQuantity(
          grams,
          _unit,
          servingGrams: widget.meal.scalableServingQuantity,
          pieceGrams: eggPieceGrams,
        ) ??
        typed;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double? get _quantity =>
      double.tryParse(_controller.text.trim().replaceAll(',', '.'));

  /// Switching unit converts the number (audit item five): 200 g ->
  /// 7.05 oz, 250 ml -> 0.25 l, through canonical grams. Volume <->
  /// mass rests on density ~1; the preview amount label says so.
  void _onUnitChanged(String unit) {
    if (unit == _unit) return;
    final current = _quantity;
    final converted = current == null
        ? null
        : _switchMemory.convert(
            _controller.text,
            _unit,
            unit,
            servingGrams: widget.meal.scalableServingQuantity,
            pieceGrams: eggPieceGrams,
          );
    setState(() {
      if (converted != null) _controller.text = converted;
      _unit = unit;
    });
  }

  @override
  Widget build(BuildContext context) {
    final quantity = _confirmedQuantity;
    final valid = quantity != null && quantity > 0;
    final preview = valid
        ? makeLogTrayItem(context, widget.meal, quantity, _unit)
        : null;
    return AlertDialog(
      title: Text(widget.meal.name ?? ''),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('quantity-input'),
                  controller: _controller,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  decoration: InputDecoration(
                    labelText: uiText(
                      Localizations.localeOf(context),
                      zh: '数量',
                      hant: '數量',
                      es: 'Cantidad',
                      en: 'Quantity',
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) {
                    if (valid) {
                      Navigator.of(context).pop(
                        makeLogTrayItem(context, widget.meal, quantity, _unit),
                      );
                    }
                  },
                ),
              ),
              const SizedBox(width: 12),
              // Unit wheel with a light tick per detent (GY 2026-12-26),
              // replacing the dropdown; visible units stay tappable.
              // Selector UI only — the chosen unit is reported exactly
              // as the dropdown reported it, no conversion here.
              SizedBox(
                width: 128,
                child: WheelOptionSelector<String>(
                  key: const Key('quantity-unit'),
                  semanticIdentifier: 'quantity-unit-wheel',
                  options: _units,
                  labels: [
                    for (final unit in _units)
                      logTrayUnitLabel(context, unit, widget.meal),
                  ],
                  selected: _unit,
                  onChanged: _onUnitChanged,
                ),
              ),
            ],
          ),
          if (preview != null) ...[
            const SizedBox(height: 12),
            Text(
              '${preview.amountLabel} · '
              '${logTrayKcalLabel(context, preview.kcal, known: preview.kcalKnown)}',
            ),
          ],
          // UL reminder at the quantity submit point (BUILD-14),
          // live with the typed amount and counting queued tray
          // items. Red lines only; 添加 stays enabled.
          if (preview != null && widget.day != null) ...[
            const SizedBox(height: 12),
            UlWarningLines(
              day: widget.day!,
              candidates: [
                (
                  meal: preview.meal,
                  grams: preview.amount,
                  isSupplement:
                      widget.intakeType == IntakeTypeEntity.supplement,
                ),
              ],
              queuedIntakes: ulQueuedIntakesFromTray(
                widget.logTray,
                type: widget.intakeType ?? IntakeTypeEntity.snack,
                day: widget.day!,
                exclude: widget.excludeQueued,
              ),
              isSupplement: widget.intakeType == IntakeTypeEntity.supplement,
              intakeType: widget.intakeType ?? IntakeTypeEntity.snack,
              padding: EdgeInsets.zero,
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            uiText(
              Localizations.localeOf(context),
              zh: '取消',
              hant: '取消',
              es: 'Cancelar',
              en: 'Cancel',
            ),
          ),
        ),
        FilledButton(
          key: const Key('quantity-confirm'),
          onPressed: valid
              ? () => Navigator.of(
                  context,
                ).pop(makeLogTrayItem(context, widget.meal, quantity, _unit))
              : null,
          child: Text(
            uiText(
              Localizations.localeOf(context),
              zh: '添加',
              hant: '添加',
              es: 'Añadir',
              en: 'Add',
            ),
          ),
        ),
      ],
    );
  }
}
