import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/calc/budget_intake_adapter.dart';
import 'package:opennutritracker/core/utils/calc/fix23_rules.dart';
import 'package:opennutritracker/core/utils/csv_data_exporter.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';

void main() {
  test('BUILD fix26', () {
    expect(AppConst.buildTag, '20261227-17.fix26');
  });
  test('text paste suffix keys count', () {
    final p = parseNutritionLabelPaste(
      'name: QA26\ncaffeineMg: 80\ncopperMg: 0.5\nsulfite: 10\ndha: 250',
    );
    expect(p.extraNutrients100['caffeine'], 80);
    expect(p.extraNutrients100['copper'], 0.5);
    expect(p.extraNutrients100['sulfite'], 10);
    expect(p.extraNutrients100['dha'], 250);
  });
  test('estimated suffix ids normalize', () {
    expect(
      normalizeEstimatedNutrientIds(['caffeineMg', 'vitaminK2Ug', 'dhaMg']),
      containsAll(['caffeine', 'vitaminK2', 'dha']),
    );
  });
  test('thousands grouping not decimal', () {
    final p = parseNutritionLabelPaste('sodium: 1,500 mg');
    // sodium is a dedicated field; value must not collapse to 1.5
    expect(p.sodiumMg100 ?? p.extraNutrients100['sodium'], 1500);
  });
  test('historical weight fallback label + locked', () {
    final r = resolveLockedWeight(
      entries: [(date: DateTime(2026, 12, 27), kg: 70)],
      day: DateTime(2026, 12, 22),
      profileKg: 71,
    );
    // No log on/before day: profile fallback (write-side preserves
    // old value as yesterday log; see AddWeightLogUsecase).
    expect(r.$1, 71);
    final locked = resolveLockedWeight(
      entries: [
        (date: DateTime(2026, 12, 21), kg: 70),
        (date: DateTime(2026, 12, 28), kg: 71),
      ],
      day: DateTime(2026, 12, 22),
      profileKg: 71,
    );
    expect(locked.$1, 70);
  });
  test('CSV columns added sugars + macro pct', () {
    expect(CsvDataExporter.intakeColumns, contains('added_sugars_per_100g'));
    expect(
      CsvDataExporter.trackedDayColumns,
      containsAll(['carbs_goal_pct', 'fat_goal_pct', 'protein_goal_pct']),
    );
  });
}
