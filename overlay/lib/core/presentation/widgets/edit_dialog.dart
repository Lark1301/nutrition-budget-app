import 'package:flutter/material.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/utils/calc/quantity_unit_converter.dart';
import 'package:opennutritracker/core/utils/custom_text_input_formatter.dart';
import 'package:opennutritracker/core/utils/energy_display.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/drained_basis_selector.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/generated/l10n.dart';

/// Edit-quantity dialog. Whole chicken eggs show pieces here too
/// (GY 2026-12-22: 添加页按颗、编辑弹窗也要显示颗), labelled
/// 颗（50g）; pieces are an independent entry, stored amount stays
/// grams (1 piece = 50 g). Liquids take the same display rule as
/// home/diary/contribution (audit 2026-12-26 §3): a gram-based
/// liquid (local-library milk) edits in ml at density ~1 with the
/// estimate label, never grams alone; solid exclusions (cheese/
/// milk powder/yogurt) stay g/oz. Solids offer g and oz (§1/§2:
/// switching converts the number, 200 g <-> 7.05 oz, canonical
/// grams stored). Conversion goes through quantity_unit_converter,
/// the one table the quantity window and meal-detail sheet share.
typedef EditDialogResult = ({double amount, MealEntity meal});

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
  late final String _initialText;
  final _switchMemory = QuantitySwitchMemory();
  late MealEntity _meal;
  String? _drainedPick;
  double? _drainedRatio;
  double? _drainedNetGrams;
  double? _drainedGrams;

  bool get _isEgg =>
      isWholeEggFoodName(widget.intakeEntity.meal.name) &&
      (widget.intakeEntity.unit == 'g' ||
          widget.intakeEntity.meal.mealUnit == 'g');

  /// The one liquid display rule (home/diary/contribution/detail):
  /// non-null for true liquids and gram-based liquid names alike.
  LiquidAmountDisplay? get _liquid => _isEgg
      ? null
      : liquidAmountDisplay(
          storedUnit: widget.intakeEntity.unit,
          mealUnit: widget.intakeEntity.meal.mealUnit,
          name: widget.intakeEntity.meal.name,
          brands: widget.intakeEntity.meal.brands,
        );

  List<String> get _units {
    if (_isEgg) return const ['颗（50g）', 'g', 'oz'];
    if (_liquid != null) return const ['ml', 'l', 'fl.oz', 'g', 'oz'];
    final u = widget.intakeEntity.meal.mealUnit ?? widget.intakeEntity.unit;
    if (u == 'g' || u == 'oz') return const ['g', 'oz'];
    return [u];
  }

  /// Unit the dialog opens on: the surface default (ml for liquids,
  /// 颗 for eggs), imperial-preferred where the user chose it.
  String get _initialUnit {
    if (_isEgg) return '颗（50g）';
    if (_liquid != null) return widget.usesImperialUnits ? 'fl.oz' : 'ml';
    final units = _units;
    if (widget.usesImperialUnits && units.contains('oz')) return 'oz';
    return units.first;
  }

  String _converterUnit(String unit) => unit == '颗（50g）' ? 'piece' : unit;

  double _displayAmount(double stored, String unit) =>
      canonicalGramsToQuantity(
        stored,
        _converterUnit(unit),
        pieceGrams: eggPieceGrams,
      ) ??
      stored;

  double _storedAmount(double entered, String unit) =>
      quantityToCanonicalGrams(
        entered,
        _converterUnit(unit),
        pieceGrams: eggPieceGrams,
      ) ??
      entered;

  String _unitLabel(String unit) {
    // Display label only: the stored/internal unit value stays
    // '颗（50g）' (see _converterUnit); only its rendering localises.
    final locale = Localizations.localeOf(context);
    // fix26.48 (row27): stored Chinese dose units localise for
    // display, same map as meal_value_unit_text; storage untouched.
    final base = switch (unit.trim()) {
      '颗（50g）' => uiText(
        locale,
        zh: '颗（50g）',
        hant: '顆（50g）',
        es: 'unidad (50 g)',
        en: 'piece (50 g)',
      ),
      '颗' => uiText(locale, zh: '颗', hant: '顆', es: 'unidad', en: 'piece'),
      '粒' || '片' => uiText(
        locale,
        zh: unit.trim(),
        hant: unit.trim(),
        es: 'comprimido',
        en: 'tablet',
      ),
      '份' => uiText(locale, zh: '份', hant: '份', es: 'ración', en: 'serving'),
      '胶囊' => uiText(
        locale,
        zh: '胶囊',
        hant: '膠囊',
        es: 'cápsula',
        en: 'capsule',
      ),
      '克' => 'g',
      '毫升' => 'ml',
      '升' => 'l',
      _ => unit,
    };
    // Volume on a gram-based liquid rests on density ~1.
    final estimate =
        _liquid?.densityEstimated == true &&
        const {'ml', 'l', 'fl.oz'}.contains(unit);
    if (!estimate) return base;
    return base +
        uiText(
          locale,
          zh: '（估算）',
          hant: '（估算）',
          es: ' (estimado)',
          en: ' (estimate)',
        );
  }

  String _summaryLine() {
    final entered = double.tryParse(
      amountEditingController.text.replaceAll(',', '.'),
    );
    if (entered == null || entered <= 0) return '—';
    final amountBase = _storedAmount(entered, _unit);
    final n = _meal.nutriments;
    String v(double? per100, String unit, {int digits = 1}) => per100 == null
        ? '—'
        : '${(amountBase * per100 / 100).toStringAsFixed(digits)}$unit';
    final kcal = n.energyKcal100 == null
        ? '—'
        : EnergyDisplay.formatWithUnit(
            context,
            amountBase * n.energyKcal100! / 100,
          );
    final locale = Localizations.localeOf(context);
    String label(String zh, String hant, String es, String en) =>
        uiText(locale, zh: zh, hant: hant, es: es, en: en);
    return '$kcal · ${label('蛋白', '蛋白', 'proteína', 'protein')} ${v(n.proteins100, 'g')}'
        ' · ${label('碳水', '碳水', 'carbos', 'carbs')} ${v(n.carbohydrates100, 'g')}'
        ' · ${label('脂肪', '脂肪', 'grasa', 'fat')} ${v(n.fat100, 'g')}'
        ' · ${label('纤维', '纖維', 'fibra', 'fibre')} ${v(n.fiber100, 'g')}'
        ' · ${label('钠', '鈉', 'sodio', 'sodium')} ${v(n.sodium100, 'mg', digits: 0)}';
  }

  @override
  void initState() {
    super.initState();
    _unit = _initialUnit;
    _meal = widget.intakeEntity.meal;
    final extra = _meal.nutriments.extraNutrients100;
    _drainedPick = drainedBasisIsAssumed(extra)
        ? null
        : drainedBasisPickFor(extra, _meal.name ?? '');
    _drainedRatio = drainedRatioOf(extra);
    _drainedNetGrams = extra?['drainedNetGrams'];
    _drainedGrams = extra?['drainedGrams'];
    _initialText = formatQuantityForEdit(
      _displayAmount(widget.intakeEntity.amount, _unit),
      _converterUnit(_unit),
    );
    amountEditingController = TextEditingController(text: _initialText);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(S.of(context).editItemDialogTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: amountEditingController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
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
                          setState(() {
                            // fix26.6: unedited switch-back restores
                            // exact original (100g->3.53oz->100g, not
                            // 100.0737g).
                            final converted = _switchMemory.convert(
                              amountEditingController.text,
                              _converterUnit(_unit),
                              _converterUnit(u),
                              pieceGrams: eggPieceGrams,
                            );
                            if (converted != null) {
                              amountEditingController.text = converted;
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
            const SizedBox(height: 12),
            DrainedBasisSelector(
              name: _meal.name ?? '',
              pick: _drainedPick,
              onChanged: (pick) => setState(() {
                _drainedPick = pick;
                _meal = applyDrainedBasis(
                  _meal,
                  pick,
                  drainedRatio: _drainedRatio,
                  drainedNetGrams: _drainedNetGrams,
                  drainedGrams: _drainedGrams,
                );
              }),
              drainedRatio: _drainedRatio,
              onRatioChanged: (r) => setState(() => _drainedRatio = r),
              drainedNetGrams: _drainedNetGrams,
              drainedGrams: _drainedGrams,
              onGramsChanged: (n, d) => setState(() {
                _drainedNetGrams = n;
                _drainedGrams = d;
              }),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            final entered = double.tryParse(
              amountEditingController.text.replaceAll(',', '.'),
            );
            if (entered == null) return;
            // fix26.6: confirming unedited imperial display
            // (3.53 oz) must not rewrite 100 g as 100.0737 g.
            final amount =
                quantityFromEditedDisplay(
                  amountEditingController.text,
                  _converterUnit(_unit),
                  originalGrams: widget.intakeEntity.amount,
                  pieceGrams: eggPieceGrams,
                ) ??
                _storedAmount(entered, _unit);
            Navigator.of(context).pop((amount: amount, meal: _meal));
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
