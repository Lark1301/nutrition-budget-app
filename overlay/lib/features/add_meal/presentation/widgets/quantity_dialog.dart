import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/log_tray.dart';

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
}) {
  return showDialog<LogTrayItem>(
    context: context,
    builder: (dialogContext) => _QuantityDialog(
      meal: meal,
      initialQuantity: initialQuantity,
      initialUnit: initialUnit,
    ),
  );
}

class _QuantityDialog extends StatefulWidget {
  final MealEntity meal;
  final double initialQuantity;
  final String initialUnit;

  const _QuantityDialog({
    required this.meal,
    required this.initialQuantity,
    required this.initialUnit,
  });

  @override
  State<_QuantityDialog> createState() => _QuantityDialogState();
}

class _QuantityDialogState extends State<_QuantityDialog> {
  late final TextEditingController _controller;
  late String _unit;
  late final List<String> _units;

  @override
  void initState() {
    super.initState();
    _units = quantityUnitOptions(widget.meal);
    _unit = _units.contains(widget.initialUnit)
        ? widget.initialUnit
        : _units.first;
    final q = widget.initialQuantity;
    _controller = TextEditingController(
      text: q == q.roundToDouble() ? q.toStringAsFixed(0) : q.toString(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _summaryLine(double amountBase) {
    final n = widget.meal.nutriments;
    String v(double? per100, String unit, {int digits = 1}) => per100 == null
        ? '—'
        : '${(amountBase * per100 / 100).toStringAsFixed(digits)}$unit';
    return '蛋白 ${v(n.proteins100, 'g')} · 碳水 ${v(n.carbohydrates100, 'g')}'
        ' · 脂肪 ${v(n.fat100, 'g')} · 纤维 ${v(n.fiber100, 'g')}'
        ' · 钠 ${v(n.sodium100, 'mg', digits: 0)}';
  }

  double? get _quantity =>
      double.tryParse(_controller.text.trim().replaceAll(',', '.'));

  @override
  Widget build(BuildContext context) {
    final quantity = _quantity;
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
                  decoration: const InputDecoration(labelText: '数量'),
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
              DropdownButton<String>(
                key: const Key('quantity-unit'),
                value: _unit,
                items: [
                  for (final unit in _units)
                    DropdownMenuItem(
                      value: unit,
                      child: Text(logTrayUnitLabel(context, unit, widget.meal)),
                    ),
                ],
                onChanged: (unit) {
                  if (unit != null) setState(() => _unit = unit);
                },
              ),
            ],
          ),
          if (preview != null) ...[
            const SizedBox(height: 12),
            Text(
              '${preview.amountLabel} · '
              '${logTrayKcalLabel(context, preview.kcal)}',
            ),
            const SizedBox(height: 4),
            // Nutrition summary follows the amount live (batch 1:
            // the dialog used to show kcal only). Missing values
            // read as —, never 0.
            Text(
              _summaryLine(preview.amount),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          key: const Key('quantity-confirm'),
          onPressed: valid
              ? () => Navigator.of(
                  context,
                ).pop(makeLogTrayItem(context, widget.meal, quantity, _unit))
              : null,
          child: const Text('添加'),
        ),
      ],
    );
  }
}
