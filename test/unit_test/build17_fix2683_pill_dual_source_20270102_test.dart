import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/calc/food_library.dart';
import 'package:opennutritracker/features/add_meal/data/dto/sp/sp_const.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';

/// fix26.83: search-result source pill must not claim USDA-only for a
/// Ciqual-matched library entry (spinach subtitle said Ciqual 2025
/// #20059 while the pill still read "USDA SR Legacy"), and must not
/// claim Ciqual for a USDA-only entry either.
void main() {
  group('fix26.83 pill dual source', () {
    test('Ciqual-matched entry carries dual-source backend code + pill', () {
      final spinach = matchFoodLibrary('菠菜（生）')!;
      expect(spinach.ciqualCode, '20059');
      final meal = mealFromFoodLibraryEntry(spinach);
      expect(meal.backendSource, 'local_library_ciqual');
      expect(
        SPConst.sourceShortLabel(meal.backendSource, meal.brands),
        'Ciqual 2025 / USDA',
      );
    });

    test('USDA-only entry keeps USDA pill, no Ciqual claim', () {
      final winterMelon = foodLibraryPhaseA.firstWhere((e) => e.nameZh == '冬瓜');
      expect(winterMelon.ciqualCode, isNull);
      final meal = mealFromFoodLibraryEntry(winterMelon);
      expect(meal.backendSource, 'local_library');
      expect(
        SPConst.sourceShortLabel(meal.backendSource, meal.brands),
        'USDA SR Legacy',
      );
    });

    test('legacy fix26.82 snapshot (local_library + Ciqual brands) '
        'reads dual-source', () {
      expect(
        SPConst.sourceShortLabel(
          'local_library',
          '本地食物库·Ciqual 2025 #20059 Épinard, cru / USDA 逐营养素（估算）',
        ),
        'Ciqual 2025 / USDA',
      );
      // Pre-fix26.82 USDA-only brands stay USDA.
      expect(
        SPConst.sourceShortLabel(
          'local_library',
          '本地食物库·USDA SR Legacy 2018-04·Spinach, raw（估算）',
        ),
        'USDA SR Legacy',
      );
    });

    test('other backend sources and unknown codes unchanged', () {
      expect(SPConst.sourceShortLabel('bls', null), 'BLS');
      expect(SPConst.sourceShortLabel('ciqual', null), 'CIQUAL');
      expect(SPConst.sourceShortLabel(null, null), isNull);
      expect(SPConst.sourceShortLabel('', null), isNull);
      expect(SPConst.sourceShortLabel('mystery', null), 'mystery');
    });
  });
}
