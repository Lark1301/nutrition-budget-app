import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';

void main() {
  supplementAndRestaurantTests();
  batch3Tests();
  aiPortionEstimateTests();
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
      // Label value only: kJ given, kcal not synthesised in the
      // parser (conversion is display/storage, rounded there).
      expect(parsed.energyKcal100, isNull);
      expect(parsed.energyKj100, 272);
      expect(parsed.toNutriments().energyKcal100, closeTo(65.0, 0.1));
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

  group('parseNutritionLabelPaste plain label text', () {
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
      expect(parsed.energyKcal100, isNull);
      expect(parsed.energyKj100, 1464);
      expect(parsed.toNutriments().energyKcal100, closeTo(349.9, 0.1));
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

    test('plain-text mineral water, mg/L, scrambled lines', () {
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
    test('parsed wins, base kept, printed salt not cross-filled', () {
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
      // P1-01: only the printed salt is stored; sodium is derived at
      // counting/display time, never synthesized into the record.
      expect(merged.salt100, 0.13);
      expect(merged.sodium100, isNull);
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
        'Luces',
      ]),
    );
  });
}

void supplementAndRestaurantTests() {
  group('supplement label tolerant parsing', () {
    test('Italian D3+K2 garbled plain text, per-tablet dose', () {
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
      // Parent-child design (GY 2026-12-22 21:06): D3 rides its own
      // child slot, the vitaminD total slot holds only the untyped
      // remainder (null here); totals sum children once downstream.
      expect(nutriments.vitaminD100, isNull);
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
      // Reference range = sum of item ranges; breakdown lines feed
      // the portion confirmation dialog (no auto-fill).
      expect(parsed.servingRangeLow, 260);
      expect(parsed.servingRangeHigh, 340);
      expect(parsed.portionItemLines, hasLength(2));
      expect(parsed.portionItemLines.first, contains('米饭'));
      expect(parsed.energyKcal100, closeTo(140, 0.01));
      expect(parsed.proteins100, closeTo(6, 0.01));
    });
  });
}

void batch3Tests() {
  group('parent/sub-row column shuffle (carbs vs sugars)', () {
    test('sample: sub-row label line, loose value belongs to carbs', () {
      final parsed = parseNutritionLabelPaste('''
Valores medios por 100 g
Hidratos de carbono
de los cuales azacares / dos quais açucares
3.0g
Proteínas 5 g
''');
      expect(parsed.carbohydrates100, 3.0);
      expect(parsed.sugars100, isNull);
      expect(parsed.proteins100, 5);
    });

    test('correctly read sub-row label, loose value still carbs', () {
      final parsed = parseNutritionLabelPaste(
        'por 100 g\nHidratos de carbono\nde los cuales azúcares\n3,0 g',
      );
      expect(parsed.carbohydrates100, 3.0);
      expect(parsed.sugars100, isNull);
    });

    test('parent has its value: loose value is the sugars', () {
      final parsed = parseNutritionLabelPaste(
        'por 100 g\nHidratos de carbono 10 g\nde los cuales azúcares\n3 g',
      );
      expect(parsed.carbohydrates100, 10);
      expect(parsed.sugars100, 3);
    });

    test('sub-row value on its own line stays sugars', () {
      final parsed = parseNutritionLabelPaste(
        'por 100 g\nHidratos de carbono\nde los cuales azúcares 3 g',
      );
      expect(parsed.sugars100, 3);
      expect(parsed.carbohydrates100, isNull);
    });

    test('same rule for fat / saturated fat', () {
      final pending = parseNutritionLabelPaste(
        'por 100 g\nGrasas\nde las cuales saturadas\n2 g',
      );
      expect(pending.fat100, 2);
      expect(pending.saturatedFat100, isNull);
      final filled = parseNutritionLabelPaste(
        'por 100 g\nGrasas 10 g\nde las cuales saturadas\n2 g',
      );
      expect(filled.fat100, 10);
      expect(filled.saturatedFat100, 2);
    });
  });

  group('energy label values kept as printed', () {
    test('371 kJ (88 kcal) stays 371/88, no converted 368.192', () {
      final parsed = parseNutritionLabelPaste(
        'por 100 g\nValor energético 371 kJ / 88 kcal\nProteínas 5 g',
      );
      expect(parsed.energyKj100, 371);
      expect(parsed.energyKcal100, 88);
    });

    test('JSON both units kept; kcal only leaves kJ null', () {
      final both = parseNutritionLabelPaste(
        '{"per100":{"energyKj":371,"energyKcal":88}}',
      );
      expect(both.energyKj100, 371);
      expect(both.energyKcal100, 88);
      final kcalOnly = parseNutritionLabelPaste('{"per100":{"energyKcal":88}}');
      expect(kcalOnly.energyKcal100, 88);
      expect(kcalOnly.energyKj100, isNull);
    });
  });

  group('alcohol only from a nutrition-table row', () {
    test('vinagre de alcohol in ingredients does not trigger', () {
      final parsed = parseNutritionLabelPaste('''
Ingredientes: agua, vinagre de alcohol (5% acidez), sal
Valores medios por 100 ml
Energía 88 kcal
Hidratos de carbono 3 g
Proteínas 1 g
Grasas 0 g
''');
      expect(parsed.extraNutrients100.containsKey('alcohol'), isFalse);
      expect(parsed.carbohydrates100, 3);
    });

    test('nutrition row alcohol is read (ES and ZH)', () {
      final es = parseNutritionLabelPaste(
        'por 100 ml\nAlcohol 5,0 g\nHidratos de carbono 3 g',
      );
      expect(es.extraNutrients100['alcohol'], 5.0);
      final zh = parseNutritionLabelPaste('每100毫升\n酒精 5g\n碳水化合物 3g');
      expect(zh.extraNutrients100['alcohol'], 5);
    });

    test('drink strength % vol is not a nutrition row', () {
      final parsed = parseNutritionLabelPaste(
        'Alcohol 12% vol\npor 100 ml\nHidratos de carbono 3 g',
      );
      expect(parsed.extraNutrients100.containsKey('alcohol'), isFalse);
    });
  });

  group('plausibility gate >100 g per 100 g/ml', () {
    test('906 g carbohydrates flagged', () {
      final parsed = parseNutritionLabelPaste(
        'por 100 g\nHidratos de carbono 906 g\nProteínas 5 g',
      );
      expect(parsed.carbohydrates100, 906);
      expect(parsed.warnings.join(), contains('合理性拦截'));
      expect(parsed.warnings.join(), contains('碳水化合物'));
    });

    test('906 g alcohol flagged; JSON macro flagged', () {
      final alcohol = parseNutritionLabelPaste(
        'por 100 ml\nAlcohol 906 g\nHidratos de carbono 3 g',
      );
      expect(alcohol.warnings.join(), contains('酒精'));
      final json = parseNutritionLabelPaste(
        '{"per100":{"carbohydrates":906,"protein":5}}',
      );
      expect(json.warnings.join(), contains('合理性拦截'));
    });

    test('exactly 100 g is fine; per-dose basis exempt', () {
      final pure = parseNutritionLabelPaste(
        'por 100 g\nHidratos de carbono 100 g',
      );
      expect(pure.warnings.join(), isNot(contains('合理性拦截')));
      final dose = parseNutritionLabelPaste(
        '{"perDose":true,"per100":{"carbohydrates":150}}',
      );
      expect(dose.warnings.join(), isNot(contains('合理性拦截')));
    });
  });
}

void aiPortionEstimateTests() {
  group('AI portion estimate (label step 2 / restaurant same method)', () {
    test('prompt asks photo + single value + range, no auto-fill', () {
      final prompt = portionEstimateAiPrompt('Gemini', foodName: '沙丁鱼');
      expect(prompt, contains('食物照片'));
      expect(prompt, contains('沙丁鱼'));
      expect(prompt, contains('portionGrams'));
      expect(prompt, contains('portionRangeGrams'));
      expect(prompt, contains('弹窗确认实际份量'));
      expect(prompt, contains('不会自动填入'));
    });

    test('JSON single value + range parses, plausible', () {
      final estimate = parseAiPortionEstimate(
        '{"estimated":true,"portionGrams":250,'
        '"portionRangeGrams":[200,300],"unit":"g"}',
      );
      expect(estimate.grams, 250);
      expect(estimate.rangeLow, 200);
      expect(estimate.rangeHigh, 300);
      expect(estimate.unit, 'g');
      expect(estimate.inPlausibleRange, isTrue);
    });

    test('restaurant items-only JSON sums grams, range and lines', () {
      final estimate = parseAiPortionEstimate(
        '{"estimated":true,"items":['
        '{"name":"米饭","grams":200,"gramsRange":[180,220]},'
        '{"name":"鸡蛋","grams":100,"gramsRange":[80,120]}]}',
      );
      expect(estimate.grams, 300);
      expect(estimate.rangeLow, 260);
      expect(estimate.rangeHigh, 340);
      expect(estimate.itemLines, hasLength(2));
    });

    test('implausible values parse but get no one-tap agree', () {
      for (final grams in [0, 0.5, 3001, 5000]) {
        final estimate = parseAiPortionEstimate(
          '{"portionGrams":$grams,"unit":"g"}',
        );
        expect(estimate.hasValue, isTrue, reason: '$grams');
        expect(estimate.inPlausibleRange, isFalse, reason: '$grams');
      }
      for (final grams in [1, 3000]) {
        final estimate = parseAiPortionEstimate(
          '{"portionGrams":$grams,"unit":"g"}',
        );
        expect(estimate.inPlausibleRange, isTrue, reason: '$grams');
      }
    });

    test('bare text fallback: single and range', () {
      expect(parseAiPortionEstimate('约250g').grams, 250);
      final range = parseAiPortionEstimate('大概 200–300g');
      expect(range.grams, 250);
      expect(range.rangeLow, 200);
      expect(range.rangeHigh, 300);
    });

    test('non-JSON / empty paste yields no value, never throws', () {
      expect(parseAiPortionEstimate('').hasValue, isFalse);
      expect(parseAiPortionEstimate('看不清').hasValue, isFalse);
      expect(parseAiPortionEstimate('{"foo":1}').hasValue, isFalse);
    });
  });
}
