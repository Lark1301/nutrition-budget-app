// Orion retest 2026-12-26 item 23: 先攒一餐第二样加不进、清除不清.
//
// Root cause was layout, not tray state: the tray list lived inside the
// add-food screen's entry block, a SingleChildScrollView capped at half
// the body height. On a short screen the tray header (with Clear) and
// its rows fell below that scroll's fold — clipped, with taps falling
// through to the source chips underneath — and the squeezed results
// left the second food's + under the log button. The tray now sits
// outside the capped entry scroll with only its rows scrolling, so
// Clear and the rows are always laid out.
//
// This locks the flow at a short viewport (390x600): add two foods in a
// row, both stay; Clear — tapped as-is, without scrolling anything
// into view first — empties the tray; adding works again after that.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';
import 'package:opennutritracker/core/data/data_source/remote_search_cache_data_source.dart';
import 'package:opennutritracker/core/data/dbo/meal_dbo.dart';
import 'package:opennutritracker/core/domain/entity/app_theme_entity.dart';
import 'package:opennutritracker/core/domain/entity/config_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_intake_usecase.dart';
import 'package:opennutritracker/core/utils/energy_unit_provider.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/features/add_meal/data/repository/products_repository.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/usecase/search_products_usecase.dart';
import 'package:opennutritracker/features/add_meal/presentation/add_meal_screen.dart';
import 'package:opennutritracker/features/add_meal/presentation/add_meal_type.dart';
import 'package:opennutritracker/features/add_meal/presentation/bloc/add_meal_bloc.dart';
import 'package:opennutritracker/features/add_meal/presentation/bloc/favourite_meal_bloc.dart';
import 'package:opennutritracker/features/add_meal/presentation/bloc/favourite_toggle_bloc.dart';
import 'package:opennutritracker/features/add_meal/presentation/bloc/food_bloc.dart';
import 'package:opennutritracker/features/add_meal/presentation/bloc/products_bloc.dart';
import 'package:opennutritracker/features/add_meal/presentation/bloc/recent_meal_bloc.dart';
import 'package:opennutritracker/features/add_meal/presentation/log_tray.dart';
import 'package:opennutritracker/generated/l10n.dart';

import '../../../helpers/fake_favourites.dart';

MealEntity _meal(String name) => MealEntity(
  code: name,
  name: name,
  url: null,
  mealQuantity: null,
  mealUnit: 'g',
  servingQuantity: null,
  servingUnit: 'g',
  servingSize: null,
  nutriments: const MealNutrimentsEntity(
    energyKcal100: 200,
    carbohydrates100: 10,
    fat100: 5,
    proteins100: 3,
    sugars100: null,
    saturatedFat100: null,
    fiber100: null,
  ),
  source: MealSourceEntity.custom,
);

class _FakeConfig extends Fake implements GetConfigUsecase {
  @override
  Future<ConfigEntity> getConfig() async =>
      const ConfigEntity(true, true, false, AppThemeEntity.system);
}

class _FakeIntakes extends Fake implements GetIntakeUsecase {
  final List<MealEntity> recent;
  _FakeIntakes(this.recent);

  @override
  Future<List<IntakeEntity>> getRecentIntake() async => [
    for (final meal in recent)
      IntakeEntity(
        id: meal.name!,
        unit: 'g',
        amount: 100,
        type: IntakeTypeEntity.breakfast,
        meal: meal,
        dateTime: DateTime(2026, 10, 1),
      ),
  ];
}

class _FakeSearch extends Fake implements SearchProductsUseCase {
  @override
  Future<SearchProductsResult> searchOFFProductsByString(
    String searchString, {
    bool skipRemote = false,
  }) async => const SearchProductsResult(meals: [], remoteSourceEmpty: true);

  @override
  Future<SearchProductsResult> searchFDCFoodByString(
    String searchString, {
    bool skipRemote = false,
    bool forResolution = false,
  }) async => const SearchProductsResult(meals: [], remoteSourceEmpty: true);
}

class _FakeCache extends Fake implements RemoteSearchCacheDataSource {
  @override
  MealDBO? getDetailedByBarcode(String barcode) => null;

  @override
  Future<void> cache(MealDBO meal) async {}
}

class _FakeProducts extends Fake implements ProductsRepository {}

void main() {
  group('LogTray add/clear/add', () {
    test('two adds stay, clear empties, adding again works', () {
      final tray = LogTray();
      addTearDown(tray.dispose);
      LogTrayItem item(String name) => LogTrayItem(
        meal: _meal(name),
        unit: 'g',
        amount: 100,
        amountLabel: '100 g',
      );

      tray.add(item('Oats'));
      tray.add(item('Milk'));
      expect(tray.items.map((i) => i.meal.name), ['Oats', 'Milk']);
      expect(tray.collects, isTrue);

      tray.clear();
      expect(tray.isEmpty, isTrue);
      expect(tray.collects, isFalse);

      tray.add(item('Oats'));
      expect(tray.items.map((i) => i.meal.name), ['Oats']);
    });
  });

  group('add-food screen at a short viewport', () {
    final getIt = GetIt.instance;

    Future<void> openAddMeal(WidgetTester tester) async {
      await getIt.reset();
      final config = _FakeConfig();
      final search = _FakeSearch();
      final favourites = FakeFavourites();
      addTearDown(favourites.dispose);
      final recent = [_meal('Oats'), _meal('Milk')];
      getIt.registerFactory<AddMealBloc>(() => AddMealBloc(config));
      getIt.registerFactory<ProductsBloc>(() => ProductsBloc(search, config));
      getIt.registerFactory<FoodBloc>(() => FoodBloc(search, config));
      getIt.registerFactory<RecentMealBloc>(
        () => RecentMealBloc(_FakeIntakes(recent), config),
      );
      getIt.registerFactory<FavouriteMealBloc>(
        () => FavouriteMealBloc(favourites.get, config),
      );
      getIt.registerFactory<FavouriteToggleBloc>(
        () => FavouriteToggleBloc(favourites.get, favourites.toggle),
      );
      getIt.registerSingleton<RemoteSearchCacheDataSource>(_FakeCache());
      getIt.registerSingleton<ProductsRepository>(_FakeProducts());

      // A short screen is the regression condition: at phone height the
      // tray used to fit inside the entry scroll and everything worked.
      tester.view.physicalSize = const Size(390, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => EnergyUnitProvider(usesKilojoules: false),
          child: MaterialApp(
            locale: const Locale('zh'),
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: S.supportedLocales,
            initialRoute: NavigationOptions.mainRoute,
            onGenerateRoute: (settings) {
              if (settings.name == NavigationOptions.addMealRoute) {
                return MaterialPageRoute<void>(
                  settings: RouteSettings(
                    name: settings.name,
                    arguments: AddMealScreenArguments(
                      AddMealType.breakfastType,
                      DateTime(2026, 10, 18),
                    ),
                  ),
                  builder: (_) => const AddMealScreen(),
                );
              }
              return MaterialPageRoute<void>(
                settings: settings,
                builder: (_) =>
                    const Scaffold(key: Key('main'), body: SizedBox()),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .pushNamed(NavigationOptions.addMealRoute);
      await tester.pumpAndSettle();
    }

    Finder trayRow(String name) => find.descendant(
      of: find.bySemanticsIdentifier('add-meal-tray-list'),
      matching: find.text(name),
    );

    Future<void> tapPlus(WidgetTester tester, String name) async {
      // At this height the results area is short enough that the next
      // card may not be built yet; scroll the results the way a user
      // would until it is.
      if (find.textContaining(name, findRichText: true).evaluate().isEmpty) {
        await tester.drag(find.byType(ListView).last, const Offset(0, -240));
        await tester.pumpAndSettle();
      }
      final plus = find.descendant(
        of: find
            .ancestor(
              of: find.textContaining(name, findRichText: true).first,
              matching: find.byType(Row),
            )
            .first,
        matching: find.bySemanticsIdentifier('meal-item-add'),
      );
      // Scrolling the results is the normal way to reach a result; the
      // regression was the tray itself being unreachable.
      await tester.ensureVisible(plus);
      await tester.pumpAndSettle();
      await tester.tap(plus);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('quantity-confirm')));
      await tester.pumpAndSettle();
    }

    testWidgets('先攒一餐: two in a row stay, Clear empties, adding again works', (
      tester,
    ) async {
      await openAddMeal(tester);

      await tapPlus(tester, 'Oats');
      expect(find.text('待记录 · 1'), findsOneWidget);
      expect(trayRow('Oats'), findsOneWidget);

      await tapPlus(tester, 'Milk');
      expect(find.text('待记录 · 2'), findsOneWidget);
      expect(trayRow('Oats'), findsOneWidget);
      expect(trayRow('Milk'), findsOneWidget);

      // No ensureVisible: Clear must be reachable as laid out. Before
      // the fix this tap fell through the clipped entry scroll onto
      // the source chips and the tray stayed full.
      await tester.tap(find.bySemanticsIdentifier('add-meal-tray-clear'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsIdentifier('add-meal-tray-list'), findsNothing);
      expect(find.bySemanticsIdentifier('add-meal-tray-log'), findsNothing);
      expect(find.textContaining('待记录'), findsNothing);

      await tapPlus(tester, 'Oats');
      expect(find.text('待记录 · 1'), findsOneWidget);
      expect(trayRow('Oats'), findsOneWidget);
    });
  });
}
