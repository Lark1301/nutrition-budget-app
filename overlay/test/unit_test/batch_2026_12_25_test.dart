import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/util/supplement_search_filter.dart';
import 'package:opennutritracker/features/trends/presentation/trends_calc.dart';

// GY 2026-12-25 batch: Android icon scale, home brand, recorded-day
// streak, supplement-only search scope, Play store icon.
MealEntity _meal(String name, {String? code, String? brands}) => MealEntity(
  code: code,
  name: name,
  brands: brands,
  url: null,
  mealQuantity: null,
  mealUnit: 'g',
  servingQuantity: null,
  servingUnit: 'g',
  servingSize: '',
  nutriments: MealNutrimentsEntity.empty(),
  source: MealSourceEntity.custom,
);

void main() {
  group('supplement search scope', () {
    test('uvas grapes are not supplements', () {
      expect(
        looksLikeSupplement(_meal('Uvas', brands: 'The Kroger Co.')),
        isFalse,
      );
      expect(looksLikeSupplement(_meal('Uva Sultanina')), isFalse);
      expect(looksLikeSupplement(_meal('葡萄干')), isFalse);
    });

    test('vitamin D / Centrum are supplements', () {
      expect(looksLikeSupplement(_meal('维生素D3')), isTrue);
      expect(looksLikeSupplement(_meal('善存')), isTrue);
      expect(looksLikeSupplement(_meal('Vitamin D3 1000 IU')), isTrue);
    });

    test('history match surfaces own supplement without keyword', () {
      final own = _meal('D3 小瓶', code: 'custom:d3');
      expect(
        isSupplementSearchResult(
          own,
          supplementHistoryKeys: {supplementMealKey(own)},
        ),
        isTrue,
      );
      expect(isSupplementSearchResult(own), isFalse);
    });

    test('filter drops foods, keeps supplements', () {
      final out = filterSupplementResults([
        _meal('Uvas'),
        _meal('维生素C'),
        _meal('鸡蛋（生）'),
      ]);
      expect(out.map((m) => m.name), ['维生素C']);
    });
  });

  group('recorded-day streak', () {
    DateTime d(int day) => DateTime(2026, 12, day);
    test('today unlogged counts back from yesterday, not 0', () {
      final s = streakStats({d(22), d(23), d(24)}, d(18), d(25));
      expect(s.current, 3);
      expect(s.longest, 3);
    });
    test('today logged adds one', () {
      final s = streakStats({d(22), d(23), d(24), d(25)}, d(18), d(25));
      expect(s.current, 4);
    });
    test('yesterday missing breaks it', () {
      final s = streakStats({d(22), d(23)}, d(18), d(25));
      expect(s.current, 0);
      expect(s.longest, 2);
    });
  });

  group('brand + icon assets', () {
    test('appTitle is NutriTier, disclaimer keeps upstream credit', () {
      final zh = File('lib/l10n/intl_zh.arb').readAsStringSync();
      final en = File('lib/l10n/intl_en.arb').readAsStringSync();
      expect(zh, contains('"appTitle": "食宝 NutriTier"'));
      expect(en, contains('"appTitle": "NutriTier"'));
      expect(zh, contains('OpenNutriTracker不是医疗应用程序'));
    });

    test('home logo svg is ouroboros on Sky, not upstream spoon', () {
      final svg = File('assets/icon/ont_logo_square.svg').readAsStringSync();
      expect(svg, contains('#1573E0'));
      expect(svg, contains('data:image/png;base64,'));
      expect(svg, isNot(contains('circleColor')));
    });

    test('android foreground content fills canvas (no double padding)', () {
      // PNG IHDR size + file must differ from the old 46%-content asset;
      // exact alpha bbox is verified by the mask preview generation.
      final bytes = File(
        'android/app/src/main/res/drawable-xxxhdpi/ic_launcher_foreground.png',
      ).readAsBytesSync();
      expect(bytes.sublist(16, 20), [0, 0, 1, 0xB0]); // 432
      expect(bytes.length, greaterThan(20000));
    });

    test('play store icon is 512 ouroboros', () {
      final bytes = File('store/icon-512.png').readAsBytesSync();
      expect(bytes.sublist(16, 20), [0, 0, 2, 0]); // 512
      expect(bytes.sublist(20, 24), [0, 0, 2, 0]);
    });
  });
}
