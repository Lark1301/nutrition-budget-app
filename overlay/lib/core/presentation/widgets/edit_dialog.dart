import 'package:flutter/material.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/utils/calc/unit_calc.dart';
import 'package:opennutritracker/core/utils/custom_text_input_formatter.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/generated/l10n.dart';

/// Edit-quantity dialog. Whole chicken eggs show pieces here too
/// (GY 2026-12-22: 添加页按颗、编辑弹窗也要显示颗), labelled
/// 颗（50g）; pieces are an independent entry, stored amount stays
/// grams (1 piece = 50 g). Other eggs (goose/duck/quail) and all
/// other foods stay weight/volume based, with g/ml/l selectable
/// where the stored unit allows exact conversion.
class EditDialog extends StatefulWidget {
  final IntakeEntity intakeEntity;
  final bool usesImperialUnits;

  const EditDialog({
    super.key,
    required this.intakeEntity,
    required this.usesImperialUnits,
  });

  @override
  State<StatefulWidget> createState() => _EditDialogState();
}

class _EditDialogState extends State<EditDialog> {
  late TextEditingController amountEditingController;
  late String _unit;

  bool get _isEgg =>
      isWholeEggFoodName(widget.intakeEntity.meal.name) &&
      (widget.intakeEntity.unit == 'g' ||
          widget.intakeEntity.meal.mealUnit == 'g');

  List<String> get _units {
    if (_isEgg) return const ['颗（50g）', 'g'];
    final u = widget.intakeEntity.meal.mealUnit ?? widget.intakeEntity.unit;
    if (u == 'ml') return const ['ml', 'l'];
    if (u == 'g') return const ['g'];
    return [u];
  }

  double _displayAmount(double stored, String unit) => switch (unit) {
    '颗（50g）' => stored / eggPieceGrams,
    'l' => stored / 1000,
    'g' when widget.usesImperialUnits && !_isEgg => UnitCalc.gToOz(stored),
    'ml' when widget.usesImperialUnits => UnitCalc.mlToFlOz(stored),
    _ => stored,
  };

  double _storedAmount(double entered, String unit) => switch (unit) {
    '颗（50g）' => entered * eggPieceGrams,
    'l' => entered * 1000,
    'g' when widget.usesImperialUnits && !_isEgg => UnitCalc.ozToG(entered),
    'ml' when widget.usesImperialUnits => UnitCalc.flOzToMl(entered),
    _ => entered,
  };

  String _unitLabel(String unit) => switch (unit) {
    'g' when widget.usesImperialUnits && !_isEgg => 'oz',
    'ml' when widget.usesImperialUnits => 'fl.oz',
    _ => unit,
  };

  String _summaryLine() {
    final entered = double.tryParse(
      amountEditingController.text.replaceAll(',', '.'),
    );
    if (entered == null || entered <= 0) return '—';
    final amountBase = _storedAmount(entered, _unit);
    final n = widget.intakeEntity.meal.nutriments;
    String v(double? per100, String unit, {int digits = 1}) => per100 == null
        ? '—'
        : '${(amountBase * per100 / 100).toStringAsFixed(digits)}$unit';
    final kcal = n.energyKcal100 == null
        ? '—'
        : '${(amountBase * n.energyKcal100! / 100).round()} kcal';
    return '$kcal · 蛋白 ${v(n.proteins100, 'g')}'
        ' · 碳水 ${v(n.carbohydrates100, 'g')} · 脂肪 ${v(n.fat100, 'g')}'
        ' · 纤维 ${v(n.fiber100, 'g')} · 钠 ${v(n.sodium100, 'mg', digits: 0)}';
  }

  @override
  void initState() {
    super.initState();
    _unit = _units.first;
    amountEditingController = TextEditingController(
      text: _displayAmount(
        widget.intakeEntity.amount,
        _unit,
      ).toStringAsFixed(2),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(S.of(context).editItemDialogTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: amountEditingController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: CustomTextInputFormatter.doubleOnly(),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: S.of(context).quantityLabel,
              suffixIcon: _units.length < 2
                  ? null
                  : DropdownButton<String>(
                      value: _unit,
                      underline: const SizedBox.shrink(),
                      items: [
                        for (final u in _units)
                          DropdownMenuItem(
                            value: u,
                            child: Text(_unitLabel(u)),
                          ),
                      ],
                      onChanged: (u) {
                        if (u == null || u == _unit) return;
                        final current = double.tryParse(
                          amountEditingController.text.replaceAll(',', '.'),
                        );
                        setState(() {
                          if (current != null) {
                            amountEditingController.text = _displayAmount(
                              _storedAmount(current, _unit),
                              u,
                            ).toStringAsFixed(2);
                          }
                          _unit = u;
                        });
                      },
                    ),
              suffixText: _units.length < 2 ? _unitLabel(_unit) : null,
            ),
          ),
          const SizedBox(height: 12),
          // Nutrition summary follows the amount live (batch 1).
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              _summaryLine(),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            final entered = double.tryParse(
              amountEditingController.text.replaceAll(',', '.'),
            );
            if (entered == null) return;
            Navigator.of(context).pop(_storedAmount(entered, _unit));
          },
          child: Text(S.of(context).dialogOKLabel),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(S.of(context).dialogCancelLabel),
        ),
      ],
    );
  }
}
