import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/features/settings/domain/full_backup.dart';

void main() {
  group('full backup encode/decode', () {
    test('round trip keeps datasets, settings and counts', () {
      final json = encodeFullBackup(
        datasets: {
          'intakes': [
            {'id': 'a'},
            {'id': 'b'},
          ],
          'customMeals': [
            {'name': 'D3+K2'},
          ],
        },
        goalSettings: {'kcalAdjustment': 0},
        preferences: {'usesKilojoules': false},
        exportedAt: DateTime.utc(2026, 12, 20),
      );
      final decoded = decodeFullBackup(json);
      expect(decoded.countOf('intakes'), 2);
      expect(decoded.countOf('customMeals'), 1);
      expect(decoded.countOf('recipes'), 0);
      expect(decoded.goalSettings, isNotNull);
      expect(decoded.preferences?['usesKilojoules'], false);
      expect(decoded.summaryLines.join(), contains('饮食记录 2 条'));
      expect(decoded.summaryLines.join(), contains('自定义食物 1 条'));
    });

    test('old zip-bundle file map is accepted', () {
      final legacy = jsonEncode({
        'user_intake.json': [
          {'id': 'x'},
        ],
        'user_activity.json': jsonEncode([
          {'id': 'y'},
        ]),
        'goal_settings.json': {'kcalAdjustment': 100},
      });
      final decoded = decodeFullBackup(legacy);
      expect(decoded.countOf('intakes'), 1);
      expect(decoded.countOf('activities'), 1);
      expect(decoded.goalSettings?['kcalAdjustment'], 100);
    });

    test('bare list is treated as custom foods (old paste shape)', () {
      final decoded = decodeFullBackup('[{"name":"牛奶"}]');
      expect(decoded.countOf('customMeals'), 1);
    });

    test('garbage and newer versions are rejected before writing', () {
      expect(() => decodeFullBackup(''), throwsFormatException);
      expect(() => decodeFullBackup('not json'), throwsFormatException);
      expect(() => decodeFullBackup('{"foo":1}'), throwsFormatException);
      expect(
        () => decodeFullBackup(
          '{"format":"$fullBackupFormat","version":99,"data":{}}',
        ),
        throwsFormatException,
      );
      expect(
        () => decodeFullBackup(
          '{"format":"$fullBackupFormat","version":1,'
          '"data":{"intakes":"oops"}}',
        ),
        throwsFormatException,
      );
    });
  });
}
