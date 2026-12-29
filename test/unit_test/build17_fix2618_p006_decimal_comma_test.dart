import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:opennutritracker/core/data/data_source/user_activity_data_source.dart';
import 'package:opennutritracker/core/data/data_source/user_activity_dbo.dart';
import 'package:opennutritracker/core/data/data_source/user_data_source.dart';
import 'package:opennutritracker/core/data/dbo/physical_activity_dbo.dart';
import 'package:opennutritracker/core/data/dbo/user_dbo.dart';
import 'package:opennutritracker/core/data/repository/user_activity_repository.dart';
import 'package:opennutritracker/core/data/repository/user_repository.dart';
import 'package:opennutritracker/core/domain/entity/physical_activity_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_activity_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_user_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/update_user_activity_usecase.dart';
import 'package:opennutritracker/core/presentation/widgets/edit_activity_dialog.dart';
import 'package:opennutritracker/core/utils/energy_unit_provider.dart';
import 'package:opennutritracker/core/utils/extensions.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:provider/provider.dart';

import '../fixture/user_entity_fixtures.dart';
import '../helpers/fake_hive_db_provider.dart';
import '../helpers/hive_test_setup.dart';

void main() {
  group('fix26.18 row6 manual comma / duration / es display', () {
    testWidgets('edit activity dialog: decimal keyboard, comma saves', (
      tester,
    ) async {
      double? result;
      final activity = UserActivityEntity(
        'a1',
        12.5,
        124,
        DateTime(2026, 12, 29),
        PhysicalActivityEntity.customNamed('QA2617'),
        userKcal: 124,
      );
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => EnergyUnitProvider(),
          child: MaterialApp(
            locale: const Locale('es'),
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: S.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () async {
                    result = await showDialog<double>(
                      context: context,
                      builder: (_) =>
                          EditActivityDialog(activityEntity: activity),
                    );
                  },
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final field = tester.widget<EditableText>(find.byType(EditableText));
      // TextInputType.number (integer) makes web render a number input
      // that rejects "145,5"; decimal:true is required for comma entry.
      expect(field.keyboardType.decimal, isTrue);
      await tester.enterText(find.byType(TextFormField), '145,5');
      await tester.pump();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(result, 145.5);
    });

    test('custom activity kcal edit preserves stored duration', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      registerHiveAdaptersOnce();
      Hive.init('.');
      final activityBox = await Hive.openBox<UserActivityDBO>(
        'fix2618_activity_test',
      );
      final userBox = await Hive.openBox<UserDBO>('fix2618_user_test');
      await activityBox.clear();
      await userBox.clear();
      final provider = FakeHiveDBProvider(
        userActivityBox: activityBox,
        userBox: userBox,
      );
      final repo = UserActivityRepository(UserActivityDataSource(provider));
      final userRepo = UserRepository(UserDataSource(provider));
      await userRepo.updateUserData(
        UserEntityFixtures.youngSedentaryMaleWantingToMaintainWeight,
      );
      final usecase = UpdateUserActivityUsecase(repo, GetUserUsecase(userRepo));
      final dbo = UserActivityDBO(
        'custom-1',
        12.5,
        124,
        DateTime(2026, 12, 29),
        PhysicalActivityDBO(
          PhysicalActivityEntity.customCode,
          'custom',
          'custom',
          0,
          const <String>[],
          PhysicalActivityTypeDBO.running,
        ),
        userKcal: 124,
      );
      await activityBox.add(dbo);
      final activity = UserActivityEntity.fromUserActivityDBO(dbo);
      final updated = await usecase.updateUserActivity(activity, 145.5);
      expect(updated, isNotNull);
      expect(updated!.burnedKcal, 145.5);
      expect(updated.userKcal, 145.5);
      expect(
        updated.duration,
        12.5,
        reason: 'editing kcal must not reset duration to 0',
      );
      await Hive.close();
      await Hive.deleteFromDisk();
    });

    test('display decimal by locale: es comma, zh/hant/en dot', () {
      expect(formatDecimalForLocale(0.83, 'es'), '0,83');
      expect(formatDecimalForLocale(1.66, 'es'), '1,66');
      expect(formatDecimalForLocale(0.83, 'en'), '0.83');
      expect(formatDecimalForLocale(0.83, 'zh'), '0.83');
      expect(formatDecimalForLocale(0.83, 'zh_Hant'), '0.83');
    });
  });
}
