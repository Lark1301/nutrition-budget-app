import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/hive_db_provider.dart';

void main() {
  test('closed-box save failures classify as recoverable idb', () {
    expect(
      HiveDBProvider.saveFailureKind(
        Exception('HiveError: Box has already been closed.'),
      ),
      'idb',
    );
    expect(
      HiveDBProvider.saveFailureKind(
        Exception(
          'HiveError: Box not found. Did you forget to call Hive.openBox()?',
        ),
      ),
      'idb',
    );
  });

  test('tracked-day writes go through save retry', () {
    final src = File(
      'lib/core/data/data_source/tracked_day_data_source.dart',
    ).readAsStringSync();
    expect(src, contains('withSaveRetry'));
    // Mutated rows persist via the retry helper, never HiveObject.save
    // on a possibly-closed box handle.
    expect(src.contains('updateDay.save()'), isFalse);
  });

  test('BUILD fix26.15', () {
    expect(AppConst.buildTag, '20261227-17.fix26.15');
  });
}
