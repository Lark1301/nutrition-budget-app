import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/physical_activity_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_activity_entity.dart';
import 'package:opennutritracker/core/presentation/widgets/edit_activity_dialog.dart';
import 'package:opennutritracker/core/utils/energy_unit_provider.dart';
import 'package:opennutritracker/core/utils/extensions.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:provider/provider.dart';

void main() {
  group('fix26.19 row6 prefill fidelity', () {
    test('editable decimal keeps fraction, locale separator', () {
      expect(formatEditableDecimal(145.5, 'es'), '145,5');
      expect(formatEditableDecimal(145.5, 'en'), '145.5');
      expect(formatEditableDecimal(145.5, 'zh'), '145.5');
      expect(formatEditableDecimal(146.0, 'es'), '146');
      expect(formatEditableDecimal(12.25, 'es'), '12,25');
    });

    testWidgets('save 145,5 -> reopen prefill -> resave unchanged',
        (tester) async {
      double? result;
      UserActivityEntity activity(double kcal) => UserActivityEntity(
            'a1',
            30,
            kcal,
            DateTime(2026, 12, 29),
            PhysicalActivityEntity.customNamed('QA2618'),
            userKcal: kcal,
          );
      Future<void> open(UserActivityEntity a) async {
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
                            EditActivityDialog(activityEntity: a),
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
      }

      await open(activity(100));
      await tester.enterText(find.byType(TextFormField), '145,5');
      await tester.pump();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(result, 145.5);

      await open(activity(result!));
      final field = tester.widget<TextFormField>(find.byType(TextFormField));
      expect(field.controller!.text, '145,5');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(result, 145.5);
    });
  });
}
