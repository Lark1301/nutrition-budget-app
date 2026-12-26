import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/calc/food_library.dart';
import 'package:opennutritracker/features/add_meal/presentation/log_tray.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/meal_detail/presentation/bloc/meal_detail_bloc.dart';
import 'package:opennutritracker/features/meal_detail/util/meal_quantity_converter.dart';

// GY 2026-12-26 real-device feedback: whole milk single page offered
// only grams, no ml. Local-library entries all carry mealUnit 'g'.
void main() {
  group('isLiquidFoodName', () {
    test('milk/juice/oil/soup/tea/wine are liquid', () {
      for (final name in [
        '全脂牛奶',
        '低脂牛奶（1%）',
        '脱脂牛奶',
        '山羊奶',
        '豆浆',
        '椰子水',
        '橄榄油',
        '芝麻油',
        '酱油',
        '苹果醋',
        '黑咖啡',
        '红茶',
        '啤酒',
        '红葡萄酒',
        '蜂蜜',
        '淡奶油',
        'leche entera',
        'aceite de oliva',
        'whole milk',
        'orange juice',
        'olive oil',
        'tomato soup',
      ]) {
        expect(isLiquidFoodName(name), isTrue, reason: name);
      }
    });

    test('solids and look-alikes are not liquid', () {
      for (final name in [
        '鸡蛋（生）',
        '香蕉',
        '鸡胸肉（生）',
        '切达奶酪',
        '奶粉',
        '黄油（无盐）',
        '原味酸奶（全脂）',
        '希腊酸奶',
        '炼乳',
        '西瓜',
        '牛油果',
        '油桃',
        '金枪鱼罐头（油浸）',
        '金枪鱼罐头（水浸）',
        '猪油',
        '椰子油',
        '蛋黄酱',
        '燕麦粥',
        '菠菜（生）',
        'queso cheddar',
        'watermelon',
        'avocado',
      ]) {
        expect(isLiquidFoodName(name), isFalse, reason: name);
      }
    });

    test('every library entry classified, liquids are the known set', () {
      final liquids = foodLibraryPhaseA
          .where((e) => isLiquidFoodName(e.nameZh, '本地食物库·${e.nameEs}'))
          .map((e) => e.nameZh)
          .toList();
      // Spot-check both directions over the whole 387-entry library.
      expect(liquids, contains('全脂牛奶'));
      expect(liquids, contains('橄榄油'));
      expect(liquids, isNot(contains('鸡蛋（生）')));
      expect(liquids, isNot(contains('切达奶酪')));
      expect(liquids.length, lessThan(80), reason: '$liquids');
    });
  });

  group('unit options and conversion', () {
    test('milk offers g/ml/l, egg offers no ml', () {
      final milk = searchLocalFoodLibrary('牛奶').first;
      expect(milk.name, contains('牛奶'));
      final milkUnits = quantityUnitOptions(milk);
      expect(milkUnits, contains(UnitDropdownItem.g.toString()));
      expect(milkUnits, contains(UnitDropdownItem.ml.toString()));
      expect(milkUnits, contains(UnitDropdownItem.l.toString()));

      final egg = searchLocalFoodLibrary('鸡蛋').first;
      expect(
        quantityUnitOptions(egg),
        isNot(contains(UnitDropdownItem.ml.toString())),
      );
    });

    test('150 ml milk converts to 150 base grams (density ~1)', () {
      final milk = searchLocalFoodLibrary('牛奶').first;
      expect(
        convertQuantityToBaseUnit(150, UnitDropdownItem.ml.toString(), milk),
        150,
      );
      expect(
        convertQuantityToBaseUnit(0.15, UnitDropdownItem.l.toString(), milk),
        150,
      );
      expect(
        convertQuantityToBaseUnit(150, UnitDropdownItem.g.toString(), milk),
        150,
      );
    });
  });

  group('search six words unchanged', () {
    test('鸡蛋/牛奶/燕麦/avena/leche/huevo crudo first hits', () {
      expect(searchLocalFoodLibrary('鸡蛋').first.name, '鸡蛋（生）');
      expect(searchLocalFoodLibrary('牛奶').first.name, '全脂牛奶');
      expect(searchLocalFoodLibrary('燕麦').first.name, '燕麦片');
      expect(searchLocalFoodLibrary('avena').first.name, '燕麦片');
      expect(searchLocalFoodLibrary('leche').first.name, '全脂牛奶');
      expect(searchLocalFoodLibrary('huevo crudo').first.name, '鸡蛋（生）');
    });
  });
}
