import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/styles/app_theme.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/add_meal/presentation/add_meal_type.dart';
import 'package:opennutritracker/features/add_meal/presentation/bloc/favourite_toggle_bloc.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/meal_item_card.dart';
import 'package:opennutritracker/generated/l10n.dart';

import '../../../helpers/fake_favourites.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// GY 2026-12-26 build16: on the add-food recent list (dark mode) the
/// supplement cards showed two empty label capsules — 「我的」 and
/// 「无营养数据（全0）」 text invisible — while a card without a
/// quantity rendered both labels. The three subtitle parts were
/// equal-share Flexible children, so with the quantity present each
/// chip was squeezed below its text width and the ellipsis rendered
/// nothing at all.
void main() {
  final getIt = GetIt.instance;
  late FakeFavourites favourites;

  setUp(() {
    favourites = FakeFavourites();
    getIt.registerFactory<FavouriteToggleBloc>(
      () => FavouriteToggleBloc(favourites.get, favourites.toggle),
    );
  });

  tearDown(() async {
    await getIt.reset();
    await favourites.dispose();
  });

  for (final palette in [AppPalette.light, AppPalette.dark]) {
    testWidgets('own empty-nutrition card with quantity keeps chip labels '
        'visible (${palette.brightness.name})', (tester) async {
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(palette),
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.supportedLocales,
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.4)),
            child: Scaffold(
              body: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: MealItemCard(
                  day: DateTime(2026, 12, 26),
                  mealEntity: MealEntity(
                    code: '1',
                    name: '【补剂】善存',
                    url: null,
                    mealQuantity: '1',
                    mealUnit: 'g',
                    servingQuantity: null,
                    servingUnit: null,
                    servingSize: null,
                    nutriments: MealNutrimentsEntity.empty(),
                    source: MealSourceEntity.custom,
                  ),
                  addMealType: AddMealType.breakfastType,
                  usesImperialUnits: false,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      for (final label in ['我的', '无营养数据（全0）']) {
        final finder = find.text(label);
        expect(finder, findsOneWidget, reason: label);
        // Rendered text must have real width: squeezed to nothing is
        // the reported empty-capsule bug, and a find.text hit alone
        // does not prove the glyphs are on screen.
        final size = tester.getSize(finder);

        expect(
          size.width,
          greaterThan(20),
          reason: '$label rendered ${size.width} wide',
        );
        final text = tester.widget<Text>(finder);
        final chip = tester.widget<Container>(
          find.ancestor(of: finder, matching: find.byType(Container)).first,
        );
        final background =
            (chip.decoration as BoxDecoration).color ?? Colors.transparent;
        final effective = background.a < 1
            ? Color.alphaBlend(background, palette.surface)
            : background;
        expect(
          _contrast(text.style!.color!, effective),
          greaterThanOrEqualTo(4.5),
          reason: '$label text on chip background below WCAG AA',
        );
      }
    });
  }

  test('palette error container pair is explicit and readable', () {
    for (final palette in [AppPalette.light, AppPalette.dark]) {
      final scheme = palette.colorScheme;
      expect(
        _contrast(scheme.onErrorContainer, scheme.errorContainer),
        greaterThanOrEqualTo(4.5),
        reason: palette.brightness.name,
      );
      // Not the ColorScheme fallback (error/onError): the container
      // pair must be stated so a future error-colour change cannot
      // silently turn chip text the colour of its background.
      expect(scheme.errorContainer, isNot(scheme.error));
    }
  });
}
