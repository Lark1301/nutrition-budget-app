import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/data/dbo/meal_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_nutriments_dbo.dart';
import 'package:opennutritracker/core/data/repository/user_repository.dart';
import 'package:opennutritracker/core/data/repository/weight_log_repository.dart';
import 'package:opennutritracker/core/domain/entity/user_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_gender_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_pal_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_weight_goal_entity.dart';
import 'package:opennutritracker/core/domain/entity/weight_log_entity.dart';
import 'package:opennutritracker/core/domain/usecase/add_weight_log_usecase.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/core/utils/calc/quantity_unit_converter.dart';
import 'package:opennutritracker/core/utils/off_micronutrient_repair.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';
import 'package:opennutritracker/features/settings/domain/custom_food_text_import.dart';

// fix26.63 observation batch (2027-01-01): seven observation groups
// claimed under their rows, no denominator expansion. Core
// assertions below fail on fix26.62 and pass on fix26.63.
class _FakeWeightRepo extends Fake implements WeightLogRepository {
  final List<WeightLogEntity> entries = [];
  @override
  Future<void> addEntry(WeightLogEntity entry) async {
    entries.removeWhere(
      (e) =>
          e.date.year == entry.date.year &&
          e.date.month == entry.date.month &&
          e.date.day == entry.date.day,
    );
    entries.add(entry);
  }

  @override
  Future<List<WeightLogEntity>> getAllEntries() async => List.of(entries);
  @override
  Future<void> deleteEntry(DateTime date) async {
    entries.removeWhere(
      (e) =>
          e.date.year == date.year &&
          e.date.month == date.month &&
          e.date.day == date.day,
    );
  }
}

class _FakeUserRepo extends Fake implements UserRepository {
  _FakeUserRepo(this.user);
  UserEntity user;
  @override
  Future<UserEntity> getUserData() async => user;
  @override
  Future<void> updateUserData(UserEntity userEntity) async => user = userEntity;
}

UserEntity _user(double kg) => UserEntity(
  birthday: DateTime(1990, 1, 1),
  heightCM: 175,
  weightKG: kg,
  gender: UserGenderEntity.male,
  goal: UserWeightGoalEntity.maintainWeight,
  pal: UserPALEntity.sedentary,
);

String _src(String path) => File(path).readAsStringSync();

void main() {
  test('BUILD fix26.63 four places', () {
    expect(AppConst.buildTag, '20261227-17.fix26.63');
    expect(
      _src('lib/features/diary/presentation/widgets/panel_compute_cache.dart'),
      contains('20261227-17.fix26.63'),
    );
    expect(_src('web/index.html'), contains('20261227-17.fix26.63'));
    expect(_src('web/nb_service_worker.js'), contains('20261227-17.fix26.63'));
  });

  group('1 float tail: g/ml edit display two decimals, guard keeps amount', () {
    test('formatQuantityForEdit g/ml trims to two decimals', () {
      expect(formatQuantityForEdit(62.5000000001, 'g'), '62.5');
      expect(formatQuantityForEdit(499.999, 'g'), '500');
      expect(formatQuantityForEdit(0.123456, 'ml'), '0.12');
      expect(formatQuantityForEdit(62.5, 'g'), '62.5');
      expect(formatQuantityForEdit(500, 'g'), '500');
      expect(formatQuantityForEdit(499.9, 'g'), '499.9');
    });

    test('unedited confirm returns original amount at strict bound', () {
      // 499.999 g displays '500'; confirming unedited must not
      // rewrite it to 500 (sodium strict-bound side).
      expect(
        quantityFromEditedDisplay('500', 'g', originalGrams: 499.999),
        499.999,
      );
      expect(
        quantityFromEditedDisplay('62.5', 'g', originalGrams: 62.5000000001),
        62.5000000001,
      );
      // A real edit still converts for real.
      expect(
        quantityFromEditedDisplay('501', 'g', originalGrams: 499.999),
        501,
      );
    });

    test('quantity dialog and meal-detail sheet carry the guard', () {
      expect(
        _src('lib/features/add_meal/presentation/widgets/quantity_dialog.dart'),
        contains('quantityFromEditedDisplay'),
      );
      expect(
        _src(
          'lib/features/meal_detail/presentation/widgets/meal_detail_bottom_sheet.dart',
        ),
        contains('quantityFromEditedDisplay'),
      );
    });
  });

  group('2 main-frame kg: serving/range scale by portion unit factor', () {
    test('kg 0.25 -> 250 g, unit g', () {
      final p = parseNutritionLabelPaste(
        '{"name":"x","unit":"kg","servingGrams":0.25,"protein":10}',
      );
      expect(p.servingGrams, 250);
      expect(p.unit, 'g');
    });

    test('l 0.25 -> 250 ml, unit ml', () {
      final p = parseNutritionLabelPaste(
        '{"name":"x","unit":"l","servingGrams":0.25,"protein":10}',
      );
      expect(p.servingGrams, 250);
      expect(p.unit, 'ml');
    });

    test('oz scales, g unchanged', () {
      final oz = parseNutritionLabelPaste(
        '{"name":"x","unit":"oz","servingGrams":2,"protein":10}',
      );
      expect(oz.servingGrams, closeTo(56.699, 0.001));
      expect(oz.unit, 'g');
      final g = parseNutritionLabelPaste(
        '{"name":"x","unit":"g","servingGrams":250,"protein":10}',
      );
      expect(g.servingGrams, 250);
      expect(g.unit, 'g');
    });

    test('range scales with the same factor', () {
      final p = parseNutritionLabelPaste(
        '{"name":"x","unit":"kg","servingGrams":0.25,'
        '"gramsRange":[0.2,0.3],"protein":10}',
      );
      expect(p.servingRangeLow, 200);
      expect(p.servingRangeHigh, 300);
    });

    test('items-synthesised total is already grams, never re-scaled', () {
      final p = parseNutritionLabelPaste(
        '{"name":"plate","unit":"kg","items":['
        '{"name":"a","grams":200,"per100":{"protein":10}},'
        '{"name":"b","grams":50,"per100":{"protein":20}}]}',
      );
      expect(p.servingGrams, 250);
      final portion = parseAiPortionEstimate(
        '{"unit":"kg","items":['
        '{"name":"a","grams":200,"gramsRange":[180,220]},'
        '{"name":"b","grams":50,"gramsRange":[40,60]}]}',
      );
      expect(portion.grams, 250);
      expect(portion.rangeLow, 220);
      expect(portion.rangeHigh, 280);
    });
  });

  group('3 favourites: repair preserves extension fields', () {
    MealDBO unstampedOff() => MealDBO(
      code: '123',
      name: 'OFF food',
      brands: null,
      thumbnailImageUrl: null,
      mainImageUrl: null,
      url: null,
      mealQuantity: null,
      mealUnit: 'g',
      servingQuantity: null,
      servingUnit: null,
      servingSize: null,
      source: MealSourceDBO.off,
      nutriments: MealNutrimentsDBO(
        energyKcal100: 250,
        carbohydrates100: 30,
        fat100: 10,
        proteins100: 8,
        sugars100: 12,
        saturatedFat100: 4,
        fiber100: 2,
        sodium100: 0.4,
        salt100: 1.0,
        dryResidue100: 10,
        bicarbonate100: 5,
        chloride100: 3,
        extraNutrients100: const {'vitaminK2': 30},
        estimatedNutrientIds: const ['sodium'],
        saltSodiumBasis: 'sodium',
      ),
    );

    test('unstamped OFF sodium 0.4 -> 400, extensions kept, idempotent', () {
      final repaired = OffMicronutrientRepair.repairMeal(unstampedOff());
      expect(repaired.nutriments.sodium100, 400);
      expect(repaired.nutriments.extraNutrients100, {'vitaminK2': 30});
      expect(repaired.nutriments.estimatedNutrientIds, ['sodium']);
      expect(repaired.nutriments.salt100, 1.0);
      expect(repaired.nutriments.saltSodiumBasis, 'sodium');
      expect(repaired.nutriments.dryResidue100, 10);
      expect(repaired.nutriments.bicarbonate100, 5);
      expect(repaired.nutriments.chloride100, 3);
      final again = OffMicronutrientRepair.repairMeal(repaired);
      expect(identical(again, repaired), isTrue);
      expect(again.nutriments.sodium100, 400);
    });

    test('both import legs repair favourites through the shared helper', () {
      expect(
        _src('lib/features/settings/domain/usecase/import_data_usecase.dart'),
        contains('repairFavourite'),
      );
      expect(
        _src('lib/features/settings/presentation/widgets/full_backup_dialog.dart'),
        contains('repairFavourite'),
      );
    });
  });

  group('5 sodio: Spanish salt/sodium labels', () {
    test('sodio <500 keeps interval marker, sal 1,25 decimal comma', () {
      final r = parseCustomFoodText('Sopa: sodio <500mg | sal 1,25g');
      final n = r.meals.single.nutriments;
      expect(n.sodium100, 500);
      expect(n.salt100, 1.25);
      expect(n.extraNutrients100?['lod:sodium'], 500);
    });

    test('sodio alone and sal alone cross-fill once', () {
      final a = parseCustomFoodText('Sopa: sodio 400').meals.single.nutriments;
      expect(a.sodium100, 400);
      expect(a.salt100, 1.0);
      final b = parseCustomFoodText('Sopa: sal 1,25').meals.single.nutriments;
      expect(b.salt100, 1.25);
      expect(b.sodium100, 500);
    });

    test('double-written salt/sodium never double-counts', () {
      final n = parseCustomFoodText(
        'Sopa: salt 1.25g | sodium 500mg | sal 1,25g | sodio 500mg',
      ).meals.single.nutriments;
      expect(n.salt100, 1.25);
      expect(n.sodium100, 500);
    });

    test('ensalada and letter-prefixed sal are not eaten as salt', () {
      final a = parseCustomFoodText(
        'Ensalada: protein 5g',
      ).meals.single.nutriments;
      expect(a.salt100, isNull);
      expect(a.sodium100, isNull);
      final b = parseCustomFoodText(
        'Plato: xsal 5 | protein 3g',
      ).meals.single.nutriments;
      expect(b.salt100, isNull);
      // The real label after the name still parses.
      final c = parseCustomFoodText(
        'Ensalada: sal 1g',
      ).meals.single.nutriments;
      expect(c.salt100, 1.0);
    });

    test('JSON sal/sodio keys', () {
      final n = parseCustomFoodText(
        '[{"name":"Sopa","sal":1.25,"sodio":500}]',
      ).meals.single.nutriments;
      expect(n.salt100, 1.25);
      expect(n.sodium100, 500);
    });
  });

  group('6 highest-day headline four languages', () {
    const zh = '；含估算最高日约6.5mg（12月30日）';
    test('es/en carry no CJK leak', () {
      final es = budgetHeadlineText(const Locale('es'), zh);
      expect(es, contains('día máximo incl. estimación aprox. 6.5mg'));
      expect(RegExp(r'[\u4e00-\u9fff]').hasMatch(es), isFalse);
      final en = budgetHeadlineText(const Locale('en'), zh);
      expect(en, contains('highest day incl. estimate about 6.5mg'));
      expect(RegExp(r'[\u4e00-\u9fff]').hasMatch(en), isFalse);
    });

    test('zh verbatim, hant glyph-converted', () {
      expect(budgetHeadlineText(const Locale('zh'), zh), zh);
      final hant = budgetHeadlineText(
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
        zh,
      );
      expect(hant, contains('含估算最高日約'));
    });
  });

  group('7 weight logical day + cache refresh wiring', () {
    test('logical-today entry (dialog date) syncs profile, files logical',
        () async {
      final repo = _FakeWeightRepo();
      final users = _FakeUserRepo(_user(70));
      final usecase = AddWeightLogUsecase(
        repo,
        users,
        boundaryMinutes: () async => 240,
        clock: () => DateTime(2026, 12, 30, 2),
      );
      // Dialog now opens on the logical today (12-29 at 02:00 with a
      // 04:00 boundary); that date must count as "now", not backdated.
      await usecase.addEntry(
        WeightLogEntity(date: DateTime(2026, 12, 29), weightKg: 71),
      );
      expect(users.user.weightKG, 71.0);
      expect(
        repo.entries.any(
          (e) => e.date == DateTime(2026, 12, 29) && e.weightKg == 71,
        ),
        isTrue,
      );
    });

    test('dialogs open on logical today; delete usecase takes boundary', () {
      expect(
        _src('lib/features/profile/presentation/widgets/set_weight_dialog.dart'),
        contains('currentLogicalDay'),
      );
      final history = _src(
        'lib/features/profile/presentation/weight_history_screen.dart',
      );
      expect(history, contains('logicalToday'));
      expect(history, contains('ProfileBloc'));
      expect(history, contains('updateUser'));
      expect(
        _src('lib/core/domain/usecase/delete_weight_log_usecase.dart'),
        contains('boundaryMinutes'),
      );
    });

    test('both panels watch weight + user boxes whole', () {
      final budget = _src(
        'lib/features/diary/presentation/widgets/budget_level_panel.dart',
      );
      expect(budget, contains('weightLogBox.watch'));
      expect(budget, contains('userBox.watch'));
      final daily = _src(
        'lib/features/diary/presentation/widgets/daily_nutrient_panel.dart',
      );
      expect(daily, contains('weightLogBox.watch'));
      expect(daily, contains('userBox.watch'));
    });
  });
}
