import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_field_catalog.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nutrient_groups_form.dart';

/// GY 2026-12-22: salt is the parent, sodium its child. Packaging
/// labels print sal, so entry is salt-first; sodium auto-converts
/// (salt = sodium x 2.5), judgement still on sodium, counted once.
void main() {
  test('salt is parent, sodium child, salt field listed first', () {
    expect(nutrientParentChildren['salt'], ['sodium']);
    expect(nutrientParentChildren.containsKey('sodium'), isFalse);
    final ids = nutrientFieldCatalog.map((d) => d.id).toList();
    expect(ids.indexOf('salt'), lessThan(ids.indexOf('sodium')));
  });

  test('typing salt derives sodium; typing sodium derives salt', () {
    final fromSalt = nutrimentsFromNutrientValues({'salt': 1.2});
    expect(fromSalt.salt100, 1.2);
    expect(fromSalt.sodium100, closeTo(480, 0.001));

    final fromSodium = nutrimentsFromNutrientValues({'sodium': 480});
    expect(fromSodium.sodium100, 480);
    expect(fromSodium.salt100, closeTo(1.2, 0.001));
  });
}
