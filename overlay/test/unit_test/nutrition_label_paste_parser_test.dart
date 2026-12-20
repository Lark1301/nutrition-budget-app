import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';

void main() {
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
