import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

String src(String p) => File(p).readAsStringSync();
void main() {
  test('cross-meal move undo preserves original entity id (fix26.53 compile fix)', () {
    final s = src(
      'lib/features/home/presentation/widgets/intake_vertical_list.dart',
    );
    // _onItemDropped(IntakeEntity entity): no `intake` in scope.
    expect(s, contains('preservedIntakeId: entity.id'));
    expect(s, isNot(contains('preservedIntakeId: intake.id')));
  });
  test('BUILD three places fix26.54', () {
    for (final p in [
      'lib/core/utils/app_const.dart',
      'lib/features/diary/presentation/widgets/panel_compute_cache.dart',
      'web/index.html',
    ]) {
      expect(src(p), contains('20261227-17.fix26.54'), reason: p);
    }
  });
}
