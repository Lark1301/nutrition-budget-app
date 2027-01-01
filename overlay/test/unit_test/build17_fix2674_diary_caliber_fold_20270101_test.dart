import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/tracked_day_entity.dart';
import 'package:opennutritracker/core/utils/energy_unit_provider.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/day_info_widget.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:get_it/get_it.dart';
import 'package:opennutritracker/core/domain/entity/profile_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_profiles_usecase.dart';
import 'package:opennutritracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:opennutritracker/features/meal_detail/presentation/bloc/meal_detail_bloc.dart';
import 'package:provider/provider.dart';

class _FakeMealDetailBloc extends Fake implements MealDetailBloc {}

class _FakeHomeBloc extends Fake implements HomeBloc {}

class _Profiles implements GetProfilesUsecase {
  static final _p = ProfileEntity(
    id: 'p1',
    name: 'Me',
    createdAt: DateTime(2026),
    boxSuffix: '',
  );
  @override
  List<ProfileEntity> getProfiles() => [_p];
  @override
  String get activeProfileId => 'p1';
  @override
  ProfileEntity? getActiveProfile() => _p;
}

// fix26.74: diary-top dual-caliber long note folds behind the
// shared CaliberFold (default hidden, original verbatim on tap);
// the macro-approximate label stays visible (it qualifies the
// numbers above, not background explanation).
void main() {
  setUpAll(() {
    GetIt.instance.registerFactory<MealDetailBloc>(_FakeMealDetailBloc.new);
    GetIt.instance.registerFactory<HomeBloc>(_FakeHomeBloc.new);
    GetIt.instance.registerFactory<GetProfilesUsecase>(_Profiles.new);
  });
  tearDownAll(() => GetIt.instance.reset());
  testWidgets('dual-caliber note folded, approximate label visible', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ChangeNotifierProvider<EnergyUnitProvider>(
        create: (_) => EnergyUnitProvider(),
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          supportedLocales: S.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: DayInfoWidget(
                selectedDay: DateTime(2026, 6, 15),
                currentDay: DateTime(2026, 6, 16),
                trackedDayEntity: TrackedDayEntity(
                  day: DateTime(2026, 6, 15),
                  calorieGoal: 2000,
                  caloriesTracked: 500,
                  carbsGoal: 300,
                  fatGoal: 56,
                  proteinGoal: 75,
                  macroGoalIsApproximate: true,
                ),
                userActivities: const [],
                breakfastIntake: const [],
                lunchIntake: const [],
                dinnerIntake: const [],
                snackIntake: const [],
                usesImperialUnits: false,
                showActivityTracking: false,
                onDeleteIntake: (_, _) {},
                onDeleteActivity: (_, _) {},
                onCopyIntake: (_, _, _) {},
                onCopyActivity: (_, _) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    // Approximate qualifier stays visible by default.
    expect(
      find.textContaining('approximated with the default 60/25/15'),
      findsOneWidget,
    );
    // Dual-caliber long note hidden until the fold is tapped.
    expect(find.textContaining('personal-goal caliber'), findsNothing);
    final fold = find.byWidgetPredicate(
      (w) => w is Semantics && w.properties.identifier == 'diary-caliber-fold',
    );
    expect(fold, findsOneWidget);
    await tester.tap(fold);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('personal-goal caliber'), findsOneWidget);
    expect(
      find.textContaining('different caliber, not an error'),
      findsOneWidget,
    );
  });
}
