import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/features/settings/domain/full_backup.dart';

void main() {
  test('fix26.33 BUILD stamp', () {
    expect(
      File('lib/core/utils/app_const.dart').readAsStringSync(),
      contains('20261227-17.fix26.33'),
    );
  });

  test('BOM, legacy user_recipes and boundary are not silently lost', () {
    final legacy = jsonEncode({
      'user_intake.json': [
        {'id': 'a'},
      ],
      'user_recipes.json': [
        {'id': 'r1'},
      ],
      'tracked_day_boundary.json': {
        'version': 1,
        'dayStartOffsetMinutes': 240,
      },
      'goal_settings.json': {'version': 1, 'kcalAdjustment': 100},
    });
    final decoded = decodeFullBackup('\uFEFF$legacy');
    expect(decoded.countOf('intakes'), 1);
    expect(decoded.countOf('recipes'), 1);
    expect(decoded.trackedDayBoundaryOffsetMinutes, 240);
    expect(decoded.goalSettings?['kcalAdjustment'], 100);
  });

  test('boundary and unit preferences round-trip in full backup', () {
    final json = encodeFullBackup(
      datasets: const {},
      preferences: const {
        'usesImperialHeightUnits': true,
        'bodyWeightUnitIndex': 2,
      },
      trackedDayBoundaryOffsetMinutes: 90,
      exportedAt: DateTime.utc(2026, 12, 29),
    );
    final decoded = decodeFullBackup(json);
    expect(decoded.trackedDayBoundaryOffsetMinutes, 90);
    expect(decoded.preferences?['usesImperialHeightUnits'], isTrue);
    expect(decoded.preferences?['bodyWeightUnitIndex'], 2);
  });

  test('malformed sections reject instead of silently dropping data', () {
    String backup(Map<String, dynamic> data, {Object? version = 1}) =>
        jsonEncode({
          'format': fullBackupFormat,
          'version': version,
          'data': data,
        });
    expect(
      () => decodeFullBackup(backup({}, version: '1')),
      throwsFormatException,
    );
    expect(
      () => decodeFullBackup(backup({'unknownDataset': [{'id': 'x'}]})),
      throwsFormatException,
    );
    expect(
      () => decodeFullBackup(backup({'goalSettings': 'oops'})),
      throwsFormatException,
    );
    expect(
      () => decodeFullBackup(backup({'preferences': 'oops'})),
      throwsFormatException,
    );
    expect(
      () => decodeFullBackup(
        backup({
          'preferences': {'bodyWeightUnitIndex': 9},
        }),
      ),
      throwsFormatException,
    );
    expect(
      () => decodeFullBackup(
        backup({
          'preferences': {'usesImperialHeightUnits': 'yes'},
        }),
      ),
      throwsFormatException,
    );
    expect(
      () => decodeFullBackup(
        jsonEncode({'user_intake.json': 'not-json'}),
      ),
      throwsFormatException,
    );
  });

  test('Astra A25 sample decodes and re-encodes without count loss', () {
    final text = File(
      '../astra-samples-20261228/import_v1/A25_restore.json',
    ).readAsStringSync();
    final decoded = decodeFullBackup(text);
    expect(decoded.countOf('intakes'), 3);
    expect(decoded.countOf('trackedDays'), 2);
    final again = decodeFullBackup(
      encodeFullBackup(
        datasets: decoded.datasets,
        goalSettings: decoded.goalSettings,
        preferences: decoded.preferences,
        trackedDayBoundaryOffsetMinutes:
            decoded.trackedDayBoundaryOffsetMinutes,
      ),
    );
    expect(again.countOf('intakes'), 3);
    expect(again.countOf('trackedDays'), 2);
  });
}
