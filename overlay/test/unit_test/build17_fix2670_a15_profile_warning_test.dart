import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/features/settings/domain/backup_profile_identity.dart';
import 'package:opennutritracker/features/settings/domain/full_backup.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/backup_profile_warning.dart';

void main() {
  const alice = BackupProfileIdentity(id: 'p-alice', name: 'Alice');
  const bob = BackupProfileIdentity(id: 'p-bob', name: 'Bob');

  group('fix26.70 A15 profile identity', () {
    test('assess: same / different / unknown', () {
      expect(assessBackupProfile(alice, alice), BackupProfileMatch.same);
      expect(assessBackupProfile(alice, bob), BackupProfileMatch.different);
      // Legacy backup, no stamp.
      expect(assessBackupProfile(null, alice), BackupProfileMatch.unknown);
      expect(assessBackupProfile(alice, null), BackupProfileMatch.unknown);
    });

    test('malformed stamp parses as unknown, never throws', () {
      expect(BackupProfileIdentity.fromJson(null), isNull);
      expect(BackupProfileIdentity.fromJson('Alice'), isNull);
      expect(BackupProfileIdentity.fromJson({'name': 'Alice'}), isNull);
      expect(BackupProfileIdentity.fromJson({'id': ''}), isNull);
      expect(
        BackupProfileIdentity.fromJson({'id': 'p1'}),
        const BackupProfileIdentity(id: 'p1', name: ''),
      );
    });

    test('full backup round trip carries the stamp top-level', () {
      final json = encodeFullBackup(
        datasets: {
          'intakes': [
            {'id': 'a'},
          ],
        },
        profile: alice,
      );
      // Top-level, outside data: older builds ignore it.
      final raw = jsonDecode(json) as Map<String, dynamic>;
      expect(raw['profile'], {'id': 'p-alice', 'name': 'Alice'});
      expect((raw['data'] as Map).containsKey('profile'), isFalse);
      expect(decodeFullBackup(json).profile, alice);
    });

    test('legacy full backup without stamp decodes as unknown', () {
      final json = encodeFullBackup(datasets: const {});
      expect(decodeFullBackup(json).profile, isNull);
    });

    test('flattened legacy zip map reads profile.json', () {
      final legacy = jsonEncode({
        'user_intake.json': [
          {'id': 'x'},
        ],
        'profile.json': {'id': 'p-bob', 'name': 'Bob'},
      });
      expect(decodeFullBackup(legacy).profile, bob);
      final legacyString = jsonEncode({
        'user_intake.json': [
          {'id': 'x'},
        ],
        'profile.json': jsonEncode({'id': 'p-bob', 'name': 'Bob'}),
      });
      expect(decodeFullBackup(legacyString).profile, bob);
    });
  });

  group('fix26.70 A15 warning line', () {
    Future<String> lineFor(
      WidgetTester tester,
      Locale locale,
      BackupProfileIdentity? backup,
    ) async {
      late String line;
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          home: Builder(
            builder: (context) {
              line = backupProfileLine(context, backup: backup, active: bob);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      return line;
    }

    testWidgets('different profile warns with both names, four languages', (
      tester,
    ) async {
      for (final locale in const [
        Locale('zh'),
        Locale('zh', 'TW'),
        Locale('es'),
        Locale('en'),
      ]) {
        final line = await lineFor(tester, locale, alice);
        expect(line, contains('⚠'), reason: '$locale');
        expect(line, contains('Alice'), reason: '$locale');
        expect(line, contains('Bob'), reason: '$locale');
      }
    });

    testWidgets('legacy backup warns unverifiable; same states match', (
      tester,
    ) async {
      final unknown = await lineFor(tester, const Locale('en'), null);
      expect(unknown, contains('⚠'));
      expect(unknown, contains('cannot be verified'));
      final same = await lineFor(tester, const Locale('en'), bob);
      expect(same, isNot(contains('⚠')));
      expect(same, contains('matches'));
    });
  });
}
