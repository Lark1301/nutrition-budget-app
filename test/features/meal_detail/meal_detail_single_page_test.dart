import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('meal detail is single page, no drawer covering nutrition', () {
    final screen = File(
      'lib/features/meal_detail/meal_detail_screen.dart',
    ).readAsStringSync();
    expect(screen.contains('bottomSheet:'), isFalse);
    expect(screen.contains('embedded: true'), isTrue);
    final sheet = File(
      'lib/features/meal_detail/presentation/widgets/'
      'meal_detail_bottom_sheet.dart',
    ).readAsStringSync();
    expect(sheet.contains('if (widget.embedded) return buildContent'), isTrue);
    // Portion references scroll horizontally, never stack tall.
    expect(sheet.contains('scrollDirection: Axis.horizontal'), isTrue);
  });
}
