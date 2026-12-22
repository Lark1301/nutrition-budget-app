import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/calc/food_library.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';

// GY 2026-12-22 22:23/22:28 delivery gate: paste-parsing the full egg
// nutrient text must reproduce every value exactly (单不饱和3.658g
// stayed at the old dirty 183 because the alias was missing), and
// searching 鸡蛋 must put the most complete/accurate entry first —
// the dirty own Huevos entry must not lead.
void main() {
  test('egg full-nutrient paste parses every value exactly', () {
    final label = parseNutritionLabelPaste(
      '鸡蛋（生）每100g：能量143kcal，蛋白质12.56g，脂肪9.51g，'
      '饱和脂肪3.126g，单不饱和脂肪3.658g，多不饱和脂肪1.827g，'
      '反式脂肪0.038g，碳水化合物0.72g，糖0.37g，膳食纤维0g，'
      '水76.15g，胆固醇372mg，钠142mg，钾138mg，钙56mg，镁12mg，'
      '磷198mg，铁1.75mg，锌1.29mg，铜0.072mg，锰0.028mg，'
      '维生素A（预制/视黄醇）160µg，类胡萝卜素0µg，维生素B1 0.04mg，'
      '维生素B2 0.457mg，维生素B6 0.17mg，维生素B12 0.89µg，'
      '泛酸1.533mg，烟酸当量0.075mg NE，维生素C 0mg，维生素D3 2µg，'
      '维生素E 1.05mg，维生素K1 0.3µg，胆碱293.8mg，亚油酸1.531g，'
      'α-亚麻酸0.036g，EPA+DHA 58mg',
    );
    expect(label.energyKcal100, 143);
    expect(label.proteins100, 12.56);
    expect(label.fat100, 9.51);
    expect(label.saturatedFat100, 3.126);
    expect(label.transFat100, 0.038);
    expect(label.carbohydrates100, 0.72);
    expect(label.sugars100, 0.37);
    expect(label.fiber100, 0);
    expect(label.cholesterolMg100, 372);
    expect(label.sodiumMg100, 142);
    expect(label.potassiumMg100, 138);
    expect(label.calciumMg100, 56);
    expect(label.magnesiumMg100, 12);
    expect(label.phosphorusMg100, 198);
    expect(label.ironMg100, 1.75);
    expect(label.zincMg100, 1.29);
    expect(label.vitaminCMg100, 0);
    final extra = label.extraNutrients100;
    expect(extra['monounsaturatedFat'], 3.658);
    expect(extra['polyunsaturatedFat'], 1.827);
    expect(extra['water'], 76.15);
    expect(extra['copper'], 0.072);
    expect(extra['manganese'], 0.028);
    expect(extra['vitaminAPreformed'], 160);
    expect(extra['carotenoids'], 0);
    expect(extra['vitaminB1'], 0.04);
    expect(extra['vitaminB2'], 0.457);
    expect(extra['vitaminB6'], 0.17);
    expect(extra['vitaminB12'], 0.89);
    expect(extra['pantothenicAcid'], 1.533);
    expect(extra['niacinNE'], 0.075);
    expect(extra['vitaminD3'], 2);
    expect(extra['vitaminE'], 1.05);
    expect(extra['vitaminK1'], 0.3);
    expect(extra['choline'], 293.8);
    expect(extra['linoleicAcid'], 1.531);
    expect(extra['alphaLinolenicAcid'], 0.036);
    expect(extra['omega3EpaDha'], 58);
  });

  MealEntity ownMeal(String name, MealNutrimentsEntity nutriments) =>
      MealEntity(
        code: 'own:$name',
        name: name,
        brands: 'el granjero',
        url: null,
        mealQuantity: '100',
        mealUnit: 'g',
        servingQuantity: null,
        servingUnit: null,
        servingSize: null,
        nutriments: nutriments,
        source: MealSourceEntity.custom,
      );

  test('search 鸡蛋: library 鸡蛋（生） first, dirty Huevos not first', () {
    final library = searchLocalFoodLibrary('鸡蛋');
    expect(library.first.name, '鸡蛋（生）');
    final dirtyHuevos = ownMeal(
      'Huevos',
      MealNutrimentsEntity(
        energyKcal100: 143,
        carbohydrates100: 0.72,
        fat100: 475.5,
        proteins100: 628,
        sugars100: null,
        saturatedFat100: 156.3,
        fiber100: null,
      ),
    );
    expect(mealMatchesFoodQuery(dirtyHuevos, '鸡蛋'), isTrue);
    final ranked = ownMealsFirst(
      candidates: [dirtyHuevos],
      library: library,
    );
    expect(ranked.first.name, '鸡蛋（生）');
  });

  test('bridge false hits are gone', () {
    MealNutrimentsEntity sparse() => MealNutrimentsEntity(
      energyKcal100: 100,
      carbohydrates100: 1,
      fat100: 1,
      proteins100: 1,
      sugars100: null,
      saturatedFat100: null,
      fiber100: null,
    );
    expect(mealMatchesFoodQuery(ownMeal('带皮生杏仁', sparse()), '鸡蛋'), isFalse);
    expect(
      mealMatchesFoodQuery(ownMeal('维生素D+K2', sparse()), '鸡蛋'),
      isFalse,
    );
    expect(
      mealMatchesFoodQuery(ownMeal('绿色燕麦麸皮 Farelo de aveia', sparse()), '鸡蛋'),
      isFalse,
    );
  });
  representativeFoods();
}

// Representative foods (GY 2026-12-22 22:28): same gate per food —
// paste text built from the library entry's full nutrient set must
// parse back value-for-value, and searching the food must surface
// the most complete accurate entry first.
void representativeFoods() {
  const labels = <String, (String, String)>{
    'energy': ('能量', 'kcal'),
    'protein': ('蛋白质', 'g'),
    'fat': ('脂肪', 'g'),
    'saturatedFat': ('饱和脂肪', 'g'),
    'monounsaturatedFat': ('单不饱和脂肪', 'g'),
    'polyunsaturatedFat': ('多不饱和脂肪', 'g'),
    'transFat': ('反式脂肪', 'g'),
    'carbohydrates': ('碳水化合物', 'g'),
    'sugars': ('糖', 'g'),
    'fibre': ('膳食纤维', 'g'),
    'linoleicAcid': ('亚油酸', 'g'),
    'alphaLinolenicAcid': ('α-亚麻酸', 'g'),
    'omega3EpaDha': ('EPA+DHA', 'mg'),
    'cholesterol': ('胆固醇', 'mg'),
    'water': ('水', 'g'),
    'sodium': ('钠', 'mg'),
    'potassium': ('钾', 'mg'),
    'calcium': ('钙', 'mg'),
    'magnesium': ('镁', 'mg'),
    'iron': ('铁', 'mg'),
    'zinc': ('锌', 'mg'),
    'copper': ('铜', 'mg'),
    'manganese': ('锰', 'mg'),
    'phosphorus': ('磷', 'mg'),
    'fluoride': ('氟', 'mg'),
    'vitaminAPreformed': ('维生素A（预制/视黄醇）', 'µg'),
    'carotenoids': ('类胡萝卜素', 'µg'),
    'vitaminC': ('维生素C', 'mg'),
    'vitaminD': ('维生素D', 'µg'),
    'vitaminE': ('维生素E', 'mg'),
    'vitaminK1': ('维生素K1', 'µg'),
    'vitaminB1': ('维生素B1', 'mg'),
    'vitaminB2': ('维生素B2', 'mg'),
    'vitaminB6': ('维生素B6', 'mg'),
    'vitaminB12': ('维生素B12', 'µg'),
    'niacinNE': ('烟酸当量', 'mg NE'),
    'pantothenicAcid': ('泛酸', 'mg'),
    'choline': ('胆碱', 'mg'),
  };

  double? parsedValue(ParsedNutritionLabel label, String id) {
    return switch (id) {
      'energy' => label.energyKcal100,
      'protein' => label.proteins100,
      'fat' => label.fat100,
      'saturatedFat' => label.saturatedFat100,
      'transFat' => label.transFat100,
      'carbohydrates' => label.carbohydrates100,
      'sugars' => label.sugars100,
      'fibre' => label.fiber100,
      'cholesterol' => label.cholesterolMg100,
      'sodium' => label.sodiumMg100,
      'potassium' => label.potassiumMg100,
      'calcium' => label.calciumMg100,
      'magnesium' => label.magnesiumMg100,
      'iron' => label.ironMg100,
      'zinc' => label.zincMg100,
      'phosphorus' => label.phosphorusMg100,
      'vitaminC' => label.vitaminCMg100,
      'vitaminD' => label.vitaminDUg100,
      _ => label.extraNutrients100[id],
    };
  }

  for (final nameZh in ['全脂牛奶', '燕麦片', '鸡胸肉（生）', '菠菜（生）', '杏仁']) {
    test('$nameZh paste round-trip parses every value', () {
      final entry = foodLibraryPhaseA.firstWhere((e) => e.nameZh == nameZh);
      final parts = <String>[];
      for (final e in entry.nutrientsPer100g.entries) {
        final spec = labels[e.key];
        expect(spec, isNotNull, reason: 'no label for ${e.key}');
        parts.add('${spec!.$1}${e.value}${spec.$2}');
      }
      final label = parseNutritionLabelPaste(
        '$nameZh每100g：${parts.join('，')}',
      );
      for (final e in entry.nutrientsPer100g.entries) {
        expect(
          parsedValue(label, e.key),
          e.value,
          reason: '$nameZh ${e.key}',
        );
      }
    });
  }

  test('representative searches surface a complete accurate first hit', () {
    // First hit per query (relevance tier first, then completeness):
    // 鸡蛋（生） exact+most complete; 牛奶/燕麦/菠菜 most complete in
    // tier; 鸡胸肉（生） exact tier beats 火鸡胸肉; 杏仁 exact.
    const expectedFirst = {
      '鸡蛋': '鸡蛋（生）',
      '牛奶': '低脂牛奶（1%）',
      '燕麦': '燕麦粥',
      '鸡胸肉': '鸡胸肉（生）',
      '菠菜': '菠菜（熟）',
      '杏仁': '杏仁',
    };
    expectedFirst.forEach((query, name) {
      final results = searchLocalFoodLibrary(query);
      expect(results, isNotEmpty, reason: query);
      expect(results.first.name, name, reason: query);
    });
  });
}
