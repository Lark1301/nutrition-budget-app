import 'dart:io' show File;
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/calc/budget_labels.dart';
import 'package:opennutritracker/core/utils/json_meal_importer.dart';
import 'package:opennutritracker/core/l10n/hant_convert.dart';
import 'package:opennutritracker/core/utils/calc/food_library.dart';
import 'package:opennutritracker/core/utils/json_recipe_importer.dart';
import 'package:opennutritracker/core/utils/serving_label_localizer.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';
import 'package:opennutritracker/features/add_meal/util/portion_label.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:opennutritracker/features/add_meal/util/nutrition_label_paste_parser.dart';

/// Row27 tail (fix26.48): parser warnings, provider chip name and
/// intake amount labels must follow the UI locale instead of
/// leaking bare Chinese into English/Spanish surfaces. The zh
/// default keeps the historical wording for existing callers.
void main() {
  group('parser warnings locale', () {
    test('empty paste warning localises, zh default unchanged', () {
      expect(parseNutritionLabelPaste('').warnings.single, '粘贴内容为空');
      expect(
        parseNutritionLabelPaste(
          '',
          locale: const Locale('en'),
        ).warnings.single,
        'The pasted content is empty',
      );
      expect(
        parseNutritionLabelPaste(
          '',
          locale: const Locale('es'),
        ).warnings.single,
        'El contenido pegado está vacío',
      );
    });

    test('plausibility warning names the nutrient in UI language', () {
      final en = parseNutritionLabelPaste(
        '{"per100":{"carbohydrates":906}}',
        locale: const Locale('en'),
      );
      expect(en.warnings.join(), contains('Plausibility block'));
      expect(en.warnings.join(), contains('carbohydrates 906g'));
      expect(en.warnings.join(), isNot(contains('合理性拦截')));
      final zh = parseNutritionLabelPaste('{"per100":{"carbohydrates":906}}');
      expect(zh.warnings.join(), contains('合理性拦截'));
      expect(zh.warnings.join(), contains('碳水化合物'));
    });

    test('vitamin K and mg/L warnings localise', () {
      final k = parseNutritionLabelPaste(
        'Vitamina K 75 µg',
        locale: const Locale('en'),
      );
      expect(k.warnings.join(), contains('only says vitamin K'));
      final water = parseNutritionLabelPaste(
        'Sodio 10 mg/L\nCalcio 80 mg/L',
        locale: const Locale('es'),
      );
      expect(water.warnings.join(), contains('mg/L'));
      expect(water.warnings.join(), isNot(contains('标签为')));
    });

    test('portion item lines localise the approx wording', () {
      final estimate = parseAiPortionEstimate(
        '{"items":[{"name":"rice","grams":200,"gramsRange":[180,220]}]}',
        locale: const Locale('en'),
      );
      expect(estimate.itemLines.single, 'rice approx. 200 g (180–220 g)');
      final zh = parseAiPortionEstimate(
        '{"items":[{"name":"米饭","grams":200,"gramsRange":[180,220]}]}',
      );
      expect(zh.itemLines.single, '米饭 约200g（180–220g）');
    });
  });

  group('provider label', () {
    test('豆包 reads Doubao outside Chinese, others unchanged', () {
      expect(nutritionLabelAiProviderLabel('豆包', const Locale('en')), 'Doubao');
      expect(nutritionLabelAiProviderLabel('豆包', const Locale('es')), 'Doubao');
      expect(nutritionLabelAiProviderLabel('豆包', const Locale('zh')), '豆包');
      expect(
        nutritionLabelAiProviderLabel('Gemini', const Locale('en')),
        'Gemini',
      );
    });
  });

  group('intake amount label phrases', () {
    test('dose units and estimate suffix localise in detail labels', () {
      expect(budgetDetailLabelText(const Locale('en'), '2片'), '2 tablet');
      expect(
        budgetDetailLabelText(const Locale('es'), '250ml（估算）'),
        '250ml (estimado)',
      );
      expect(
        budgetDetailLabelText(const Locale('en'), '每片 500mg × 2片'),
        'per tablet 500mg × 2 tablet',
      );
      expect(budgetDetailLabelText(const Locale('zh'), '2片'), '2片');
    });
  });

  group('web splash saved locale', () {
    test('splash reads mirrored locale before browser language', () {
      final index = File('web/index.html').readAsStringSync();
      final mirror = File(
        'lib/core/utils/splash_locale_mirror_web.dart',
      ).readAsStringSync();
      expect(
        index,
        contains("localStorage.getItem('nutritier-splash-locale')"),
      );
      expect(index, contains('_saved ? [_saved]'));
      // zh_TW underscore form and browser preference list.
      expect(index, contains(r"replace(/_/g, '-')"));
      expect(index, contains('navigator.languages'));
      expect(mirror, contains("'nutritier-splash-locale'"));
      // Spanish splash strings exist and are not the Chinese ones.
      expect(index, contains('Cargando NutriTier…'));
      expect(index, contains('Descargando archivos del programa'));
    });

    test('head manifest/meta follow saved locale, manifests exist', () {
      final index = File('web/index.html').readAsStringSync();
      expect(index, contains('manifest-es.json'));
      expect(index, contains('manifest-zh-hant.json'));
      expect(index, contains('document.documentElement.lang'));
      for (final f in [
        'web/manifest.json',
        'web/manifest-zh-hant.json',
        'web/manifest-es.json',
        'web/manifest-en.json',
      ]) {
        expect(File(f).existsSync(), isTrue, reason: f);
      }
      expect(
        File('web/manifest-es.json').readAsStringSync(),
        contains('"name": "NutriTier"'),
      );
      expect(
        File('web/manifest.json').readAsStringSync(),
        contains('"lang": "zh-Hans"'),
      );
    });
  });

  group('json import errors locale', () {
    test('meal/recipe errors localise, english default unchanged', () {
      final es = JsonMealImporter.parse(
        '[{"name":"x"}]',
        locale: const Locale('es'),
      );
      expect(es.errors.single, contains('faltan campos obligatorios'));
      final zh = JsonMealImporter.parse('not json', locale: const Locale('zh'));
      expect(zh.errors.single, contains('无法解析'));
      final en = JsonMealImporter.parse('[{"name":"x"}]');
      expect(en.errors.single, contains('missing required field'));
      final recipeEs = JsonRecipeImporter.parse(
        '[{"ingredients":[]}]',
        locale: const Locale('es'),
      );
      expect(recipeEs.errors.single, contains('Receta 1'));
      final recipeZh = JsonRecipeImporter.parse(
        '[]',
        locale: const Locale('zh'),
      );
      expect(recipeZh.errors, isEmpty);
    });
  });

  group('row27 residual A/B', () {
    test('system food names and matched entry localise', () {
      expect(
        budgetFoodNameText(const Locale('en'), '（未命名食物）'),
        '(unnamed food)',
      );
      expect(budgetFoodNameText(const Locale('es'), '快速饮水'), 'agua rápida');
      expect(budgetFoodNameText(const Locale('en'), '菠菜（生）'), 'spinach, raw');
      expect(budgetFoodNameText(const Locale('zh'), '菠菜（生）'), '菠菜（生）');
      expect(
        budgetMatchedEntryText(const Locale('en'), '菠菜（生）（Spinach, raw）'),
        'spinach, raw (Spinach, raw)',
      );
      expect(
        budgetMissingDetailText(const Locale('en'), '未命名食物 2片', 'Cadmium'),
        contains('unnamed food 2 tablet'),
      );
    });

    test('stored Chinese portion label renders in UI language', () async {
      final en = await S.delegate.load(const Locale('en'));
      expect(
        localizeServingLabel(en, '份量200g（AI估算·用户确认）'),
        'Portion 200g (AI estimate, confirmed)',
      );
      final es = await S.delegate.load(const Locale('es'));
      expect(
        localizeServingLabel(es, '整盘500g（用户确认份量）'),
        'Plato entero 500g (porción confirmada)',
      );
      expect(
        householdPortionLabel('整盘500g（用户确认份量）', languageCode: 'en'),
        isNull,
      );
    });

    test('library meal name follows locale, copy check accepts it', () {
      final entry = foodLibraryPhaseA.first;
      final esMeal = mealFromFoodLibraryEntry(
        entry,
        locale: const Locale('es'),
      );
      expect(esMeal.name, entry.nameEs);
      final original = mealFromFoodLibraryEntry(entry);
      expect(isModifiedLibraryCopy(esMeal, original), isFalse);
    });

    test('traditional glyph conversion for system layers', () {
      expect(toTraditionalGlyphs('营养守线'), '營養守線');
      expect(toTraditionalGlyphs('钙与维生素'), '鈣與維生素');
      expect(
        budgetEngineNoteText(const Locale('zh', 'TW'), '官方参考值，超过上限需注意'),
        isNot(contains('过')),
      );
      expect(
        budgetHeadlineText(const Locale('zh', 'TW'), '含估算可能超过上限'),
        contains('超過上限'),
      );
    });
  });
}
