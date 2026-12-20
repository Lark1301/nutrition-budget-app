import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';

void main() {
  supplementAndRestaurantTests();
  group('parseNutritionLabelPaste JSON', () {
    test('AI JSON with per100 nesting and code fence', () {
      final parsed = parseNutritionLabelPaste('''
```json
{"name":"Agua Auchan","brand":"Auchan","barcode":"8412345678905","unit":"ml",
 "per100":{"energyKcal":0,"energyKj":0,"fat":0,"saturatedFat":0,
 "carbohydrates":0,"sugars":0,"fiber":0,"protein":0,"salt":0.01,"sodiumMg":4}}
```''');
      expect(parsed.name, 'Agua Auchan');
      expect(parsed.barcode, '8412345678905');
      expect(parsed.unit, 'ml');
      expect(parsed.energyKcal100, 0);
      expect(parsed.proteins100, 0);
      expect(parsed.salt100, 0.01);
      expect(parsed.hasAnyNutrient, isTrue);
    });

    test('Spanish keys, string numbers with decimal comma, kJ only', () {
      final parsed = parseNutritionLabelPaste(
        '{"nombre":"Leche","energiaKj":272,"grasas":"3,6","proteinas":3.2,'
        '"hidratosDeCarbono":4.8,"azucares":4.8,"sal":0.1}',
      );
      expect(parsed.name, 'Leche');
      expect(parsed.energyKcal100, closeTo(65.0, 0.1));
      expect(parsed.fat100, 3.6);
      expect(parsed.carbohydrates100, 4.8);
      expect(parsed.salt100, 0.1);
    });

    test('JSON wrapped in prose', () {
      final parsed = parseNutritionLabelPaste(
        'Aquí tienes: {"name":"Pan","per100":{"energyKcal":250,"protein":8}} espero que sirva',
      );
      expect(parsed.name, 'Pan');
      expect(parsed.energyKcal100, 250);
    });
  });

  group('parseNutritionLabelPaste OCR text', () {
    test('Spanish EU label, per 100 ml, decimal commas', () {
      final parsed = parseNutritionLabelPaste('''
Información nutricional
Valores medios por 100 ml
Valor energético 272 kJ / 65 kcal
Grasas 3,6 g
de las cuales saturadas 2,3 g
Hidratos de carbono 4,8 g
de los cuales azúcares 4,8 g
Fibra alimentaria 0 g
Proteínas 3,2 g
Sal 0,13 g
''');
      expect(parsed.unit, 'ml');
      expect(parsed.energyKcal100, 65);
      expect(parsed.energyKj100, 272);
      expect(parsed.fat100, 3.6);
      expect(parsed.saturatedFat100, 2.3);
      expect(parsed.carbohydrates100, 4.8);
      expect(parsed.sugars100, 4.8);
      expect(parsed.proteins100, 3.2);
      expect(parsed.salt100, 0.13);
    });

    test('grasas does not steal the saturated value', () {
      final parsed = parseNutritionLabelPaste(
        'por 100 g\nGrasas saturadas 2 g\nGrasas 10 g\nProteínas 5 g',
      );
      expect(parsed.fat100, 10);
      expect(parsed.saturatedFat100, 2);
    });

    test('energy only in kJ converts to kcal; trazas is 0', () {
      final parsed = parseNutritionLabelPaste(
        'por 100 g\nEnergía 1464 kJ\nGrasas trazas\nHidratos de carbono 80 g\nProteínas 10 g',
      );
      expect(parsed.energyKcal100, closeTo(349.9, 0.1));
      expect(parsed.fat100, 0);
    });

    test('per-serving values scale to per-100', () {
      final parsed = parseNutritionLabelPaste(
        'Ración de 30 g\nEnergía 105 kcal\nGrasas 3 g\nHidratos de carbono 18 g\nProteínas 3 g',
      );
      expect(parsed.energyKcal100, closeTo(350, 0.1));
      expect(parsed.carbohydrates100, closeTo(60, 0.1));
      expect(parsed.warnings, isNotEmpty);
    });

    test('Chinese key-value text', () {
      final parsed = parseNutritionLabelPaste(
        '每100克\n能量 350 千卡\n脂肪 10g\n碳水化合物 50g\n蛋白质 12g\n盐 0.5g',
      );
      // "350 千卡" has no kcal token; bare 能量 value is read as kcal.
      expect(parsed.energyKcal100, 350);
      expect(parsed.fat100, 10);
      expect(parsed.proteins100, 12);
      expect(parsed.salt100, 0.5);
    });

    test('iOS Shortcut OCR mineral water, mg/L, scrambled lines', () {
      // Real sample pasted by the user 2026-12-20: leader dots,
      // bullets, decimal commas, calcium value on the line before
      // its name, truncated "(mg/" header.
      final parsed = parseNutritionLabelPaste('''
COMPOSICIÓN QUÍMICA (mg/)
Residuo Seco a 180°C.. .... 293
Bicarbonatos (HCO3) • ...229
Cloruros (CI) . .29,2
68.1
Calcio (Ca).
Magnesio (Mg) • …17,7
Sodio (Na)... …10.07
''');
      expect(parsed.hasAnyNutrient, isTrue);
      expect(parsed.unit, 'ml');
      // mg/L divided by 10 -> per 100 ml.
      expect(parsed.dryResidueMg100, closeTo(29.3, 0.001));
      expect(parsed.bicarbonateMg100, closeTo(22.9, 0.001));
      expect(parsed.chlorideMg100, closeTo(2.92, 0.001));
      expect(parsed.calciumMg100, closeTo(6.81, 0.001));
      expect(parsed.magnesiumMg100, closeTo(1.77, 0.001));
      expect(parsed.sodiumMg100, closeTo(1.007, 0.001));
      expect(parsed.warnings.join(), contains('mg/L'));
      final merged = parsed.toNutriments();
      expect(merged.dryResidue100, closeTo(29.3, 0.001));
      expect(merged.calcium100, closeTo(6.81, 0.001));
    });

    test('missing value does not steal next nutrient number', () {
      final parsed = parseNutritionLabelPaste(
        'por 100 g\nCalcio (Ca).\nMagnesio (Mg) 17,7 mg\nProteínas 5 g',
      );
      expect(parsed.calciumMg100, isNull);
      expect(parsed.magnesiumMg100, 17.7);
    });

    test('unrecognisable paste warns instead of throwing', () {
      final parsed = parseNutritionLabelPaste('hola mundo');
      expect(parsed.hasAnyNutrient, isFalse);
      expect(parsed.warnings, isNotEmpty);
    });
  });

  group('looksLikeWater', () {
    test('plain water yes, soda no', () {
      expect(looksLikeWater('Agua Auchan'), isTrue);
      expect(looksLikeWater('Agua mineral natural'), isTrue);
      expect(looksLikeWater('矿泉水'), isTrue);
      expect(looksLikeWater('Refresco de cola'), isFalse);
      expect(looksLikeWater('Leche entera'), isFalse);
    });
  });

  group('toNutriments merge', () {
    test('parsed wins, base kept, salt/sodium cross-filled', () {
      const base = MealNutrimentsEntity(
        energyKcal100: null,
        carbohydrates100: null,
        fat100: null,
        proteins100: null,
        sugars100: null,
        saturatedFat100: null,
        fiber100: null,
        calcium100: 120,
      );
      final parsed = parseNutritionLabelPaste(
        '{"per100":{"energyKcal":65,"protein":3.2,"salt":0.13}}',
      );
      final merged = parsed.toNutriments(base: base);
      expect(merged.energyKcal100, 65);
      expect(merged.calcium100, 120);
      expect(merged.sodium100, closeTo(52, 0.1));
    });
  });

  test('AI prompt asks for per-100 JSON with nulls', () {
    final prompt = nutritionLabelAiPrompt('Gemini');
    expect(prompt, contains('JSON'));
    expect(prompt, contains('每 100g'));
    expect(prompt, contains('energyKcal'));
    expect(prompt, contains('null'));
    expect(
      nutritionLabelAiProviders,
      containsAll([
        'Gemini',
        'Claude',
        'Grok',
        'DeepSeek',
        '豆包',
        'ChatGPT',
        'Muse',
      ]),
    );
  });
}

void supplementAndRestaurantTests() {
  group('supplement label tolerant parsing', () {
    test('Italian D3+K2 garbled OCR, per-tablet dose', () {
      final parsed = parseNutritionLabelPaste('''
Integratore alimentare
Dose giornaliera: 1 Compressa
Vitamina K2 (Menachinone-7) .... 200 µg 267%
2000 UI
Vitamina D3 (Colecalciferolo) 50 µg 1000%
''');
      expect(parsed.perDose, isTrue);
      expect(parsed.extraNutrients100['vitaminK2'], 200);
      expect(parsed.extraNutrients100['vitaminD3'], 50);
      expect(parsed.hasAnyNutrient, isTrue);
      final nutriments = parsed.toNutriments();
      expect(nutriments.extraNutrients100?['vitaminK2'], 200);
      expect(nutriments.extraNutrients100?['vitaminD3'], 50);
      // Legacy generic D total = D3 (EFSA equal counting).
      expect(nutriments.vitaminD100, 50);
    });

    test('values on the line before their names (column shuffle)', () {
      final parsed = parseNutritionLabelPaste('''
Dose giornaliera: 1 Compressa
200 µg
Vitamina K2
50 µg (2000 UI)
Vitamina D3
''');
      expect(parsed.extraNutrients100['vitaminK2'], 200);
      expect(parsed.extraNutrients100['vitaminD3'], 50);
    });

    test('IU-only D3 and mcg spelling convert to µg', () {
      final parsed = parseNutritionLabelPaste(
        'Vitamin D3 (cholecalciferol) 2000 IU\nVitamin K2 200 mcg',
      );
      expect(parsed.extraNutrients100['vitaminD3'], 50);
      expect(parsed.extraNutrients100['vitaminK2'], 200);
    });

    test('Spanish/Chinese names, B1/B2, K1 stays separate from K2', () {
      final parsed = parseNutritionLabelPaste('''
每片含：
维生素K1 80 µg
维生素B1（硫胺素）1.1 mg
Vitamina B2 (riboflavina) 1,4 mg
Vitamina D2 (ergocalciferol) 25 µg
''');
      expect(parsed.perDose, isTrue);
      expect(parsed.extraNutrients100['vitaminK1'], 80);
      expect(parsed.extraNutrients100.containsKey('vitaminK2'), isFalse);
      expect(parsed.extraNutrients100['vitaminB1'], 1.1);
      expect(parsed.extraNutrients100['vitaminB2'], 1.4);
      expect(parsed.extraNutrients100['vitaminD2'], 25);
    });

    test('generic vitamin K is not guessed into K1 or K2', () {
      final parsed = parseNutritionLabelPaste('Vitamina K 75 µg');
      expect(parsed.extraNutrients100.containsKey('vitaminK1'), isFalse);
      expect(parsed.extraNutrients100.containsKey('vitaminK2'), isFalse);
      expect(parsed.warnings.join(), contains('K1/K2'));
    });

    test('JSON extra nutrients with units and perDose flag', () {
      final parsed = parseNutritionLabelPaste(
        '{"name":"D3+K2","perDose":true,"doseLabel":"每片",'
        '"per100":{"vitaminK2Ug":"200 µg","vitaminD3":"2000 IU",'
        '"extra":{"vitaminB1":1.1,"iodine":150}}}',
      );
      expect(parsed.perDose, isTrue);
      expect(parsed.extraNutrients100['vitaminK2'], 200);
      expect(parsed.extraNutrients100['vitaminD3'], 50);
      expect(parsed.extraNutrients100['vitaminB1'], 1.1);
      expect(parsed.extraNutrients100['iodine'], 150);
    });
  });

  group('restaurant mode', () {
    test('prompt asks for plate, reference, ranges, estimates', () {
      final prompt = restaurantMealAiPrompt('Gemini');
      expect(prompt, contains('整盘'));
      expect(prompt, contains('参照物'));
      expect(prompt, contains('区间'));
      expect(prompt, contains('估算'));
      expect(prompt, contains('确认实际份量'));
      expect(nutritionLabelAiProviders, hasLength(7));
    });

    test('items-only JSON synthesises weighted per100 + serving grams', () {
      final parsed = parseNutritionLabelPaste(
        '{"name":"【估算】炒饭","estimated":true,"items":['
        '{"name":"米饭","grams":200,"gramsRange":[180,220],'
        '"per100":{"energyKcal":130,"protein":2.5}},'
        '{"name":"鸡蛋","grams":100,"gramsRange":[80,120],'
        '"per100":{"energyKcal":160,"protein":13}}]}',
      );
      expect(parsed.estimated, isTrue);
      expect(parsed.servingGrams, 300);
      expect(parsed.energyKcal100, closeTo(140, 0.01));
      expect(parsed.proteins100, closeTo(6, 0.01));
    });
  });
}
