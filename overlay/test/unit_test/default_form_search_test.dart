import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/features/add_meal/util/local_food_library_search.dart';

// GY 2026-12-22 22:46: generic-name search puts the default/base form
// first （燕麦->燕麦片 not 燕麦粥， 牛奶->全脂牛奶 not 低脂牛奶）;
// completeness only decides within the same form tier.
void main() {
  String first(String query) => searchLocalFoodLibrary(query).first.name!;

  test('generic name: default form first', () {
    expect(first('燕麦'), '燕麦片');
    expect(first('牛奶'), '全脂牛奶');
    expect(first('avena'), '燕麦片');
    expect(first('leche'), '全脂牛奶');
  });

  test('previous firsts not broken', () {
    expect(first('鸡蛋'), '鸡蛋（生）');
    expect(first('鸡胸肉'), '鸡胸肉（生）');
    expect(first('杏仁'), '杏仁');
    // Base form （生） now leads 菠菜 too, per the same rule.
    expect(first('菠菜'), '菠菜（生）');
  });

  test('query naming a form still finds that form first', () {
    expect(first('低脂牛奶'), '低脂牛奶（1%）');
    expect(first('燕麦粥'), '燕麦粥');
    expect(first('菠菜熟'), '菠菜（熟）');
  });
}
