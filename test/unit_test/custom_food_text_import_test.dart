import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/features/settings/domain/custom_food_text_import.dart';

void main() {
  group('parseCustomFoodText', () {
    test('parses Chinese labelled lines and cross-fills sodium from salt',
        () {
      final r = parseCustomFoodText(
        '示例食材甲：100 kcal | 蛋白 10g | 碳水 20g(糖 5g) | '
        '脂肪 3g(饱和 1g) | 纤维 2g | 盐 0.5g | 钙 120mg',
      );
      expect(r.errors, isEmpty);
      expect(r.meals, hasLength(1));
      final n = r.meals.single.nutriments;
      expect(r.meals.single.name, '示例食材甲');
      expect(n.energyKcal100, 100);
      expect(n.proteins100, 10);
      expect(n.carbohydrates100, 20);
      expect(n.sugars100, 5);
      expect(n.fat100, 3);
      expect(n.saturatedFat100, 1);
      expect(n.fiber100, 2);
      expect(n.salt100, 0.5);
      expect(n.sodium100, 200); // 0.5g salt x 400
      expect(n.calcium100, 120);
    });

    test('parses JSON array', () {
      final r = parseCustomFoodText(
        '[{"name":"Food B","kcal":50,"protein":5,"sodiumMg":100}]',
      );
      expect(r.meals, hasLength(1));
      expect(r.meals.single.nutriments.salt100, 0.25);
    });

    test('empty input reports error, bundles no seed data', () {
      final r = parseCustomFoodText('  ');
      expect(r.meals, isEmpty);
      expect(r.errors, isNotEmpty);
    });
  });
}
