// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class SPl extends S {
  SPl([String locale = 'pl']) : super(locale);

  @override
  String get activityExample => 'np. bieganie, rower, joga ...';

  @override
  String get activityLabel => 'Aktywność';

  @override
  String get addItemLabel => 'Dodaj nową pozycję:';

  @override
  String get addLabel => 'Dodaj';

  @override
  String addToSectionLabel(String section) {
    return 'Add to $section';
  }

  @override
  String get additionalInfoLabelCompendium2011 =>
      'Informacje dostarczone\n przez\n\'Kompendium Aktywności\n Fizycznych z 2024\'';

  @override
  String get additionalInfoLabelCustom => 'Niestandardowy posiłek';

  @override
  String get additionalInfoLabelFDC => 'Więcej informacji na\nFoodData Central';

  @override
  String additionalInfoLabelSource(String sourceName) {
    return 'Więcej informacji na\n$sourceName';
  }

  @override
  String get foodSourcesAlwaysEnabledLabel => 'Zawsze włączone';

  @override
  String get foodSourcesHelpText =>
      'Wyniki wyszukiwania pochodzą z tych baz danych żywności. Open Food Facts obsługuje wyszukiwanie produktów i kodów kreskowych i jest zawsze włączona.';

  @override
  String get machineTranslatedNameHint => 'Nazwa przetłumaczona automatycznie';

  @override
  String measureUnitBar(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'batona',
      many: 'batonów',
      few: 'batony',
      one: 'baton',
    );
    return '$_temp0';
  }

  @override
  String measureUnitBottle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'butelki',
      many: 'butelek',
      few: 'butelki',
      one: 'butelka',
    );
    return '$_temp0';
  }

  @override
  String measureUnitCan(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'puszki',
      many: 'puszek',
      few: 'puszki',
      one: 'puszka',
    );
    return '$_temp0';
  }

  @override
  String measureUnitCup(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'filiżanki',
      many: 'filiżanek',
      few: 'filiżanki',
      one: 'filiżanka',
    );
    return '$_temp0';
  }

  @override
  String measureUnitEgg(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'jajka',
      many: 'jajek',
      few: 'jajka',
      one: 'jajko',
    );
    return '$_temp0';
  }

  @override
  String measureUnitPackage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'opakowania',
      many: 'opakowań',
      few: 'opakowania',
      one: 'opakowanie',
    );
    return '$_temp0';
  }

  @override
  String measureUnitPiece(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'kawałka',
      many: 'kawałków',
      few: 'kawałki',
      one: 'kawałek',
    );
    return '$_temp0';
  }

  @override
  String measureUnitPortion(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'porcji',
      many: 'porcji',
      few: 'porcje',
      one: 'porcja',
    );
    return '$_temp0';
  }

  @override
  String measureUnitServing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'porcji',
      many: 'porcji',
      few: 'porcje',
      one: 'porcja',
    );
    return '$_temp0';
  }

  @override
  String measureUnitSlice(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'plasterka',
      many: 'plasterków',
      few: 'plasterki',
      one: 'plasterek',
    );
    return '$_temp0';
  }

  @override
  String measureUnitTablespoon(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'łyżki',
      many: 'łyżek',
      few: 'łyżki',
      one: 'łyżka',
    );
    return '$_temp0';
  }

  @override
  String measureUnitTeaspoon(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'łyżeczki',
      many: 'łyżeczek',
      few: 'łyżeczki',
      one: 'łyżeczka',
    );
    return '$_temp0';
  }

  @override
  String get settingsFoodSourcesLabel => 'Bazy danych żywności';

  @override
  String get settingsFoodSourcesSubtitle =>
      'Wybierz, skąd pochodzą wyniki wyszukiwania';

  @override
  String get onboardingOtherOptionsLabel => 'Inne opcje';

  @override
  String get onboardingOtherOptionsSubtitle =>
      'Spersonalizuj aplikację — wszystko możesz później zmienić w ustawieniach';

  @override
  String get additionalInfoLabelOFF => 'Więcej informacji na\nOpenFoodFacts';

  @override
  String get additionalInfoLabelRecipe => 'Własny przepis';

  @override
  String get additionalInfoLabelUnknown => 'Nieznany posiłek';

  @override
  String get ageLabel => 'Wiek';

  @override
  String get allItemsLabel => 'Wszystkie';

  @override
  String get alphaVersionName => '[Alpha]';

  @override
  String get appDescription =>
      'OpenNutriTracker to darmowy tracker kalorii i składników odżywczych o otwartym kodzie źródłowym, który szanuje Twoją prywatność.';

  @override
  String get appLicenseLabel => 'Licencja GPL-3.0';

  @override
  String get appTitle => 'OpenNutriTracker';

  @override
  String appVersionName(String versionNumber) {
    return 'Wersja $versionNumber';
  }

  @override
  String get barcodeInvalidEan13CheckDigit =>
      'Ten 13-cyfrowy kod kreskowy wygląda na błędnie wpisany: ostatnia cyfra nie pasuje do pozostałych';

  @override
  String get baseQuantityLabel => 'Wartości odżywcze na';

  @override
  String get bmiInfo =>
      'Wskaźnik Masy Ciała (BMI) to wskaźnik służący do klasyfikacji nadwagi i otyłości u dorosłych. Jest definiowany jako waga w kilogramach podzielona przez kwadrat wzrostu w metrach (kg/m²).\n\nBMI nie rozróżnia między tkanką tłuszczową a mięśniową i może być mylący dla niektórych osób.';

  @override
  String get bmiInfoClassificationSection => 'Klasyfikacja WHO';

  @override
  String get bmiInfoFormulaSection => 'Wzór';

  @override
  String get bmiInfoScreenTitle => 'Jak obliczane jest twoje BMI';

  @override
  String get bmiLabel => 'BMI';

  @override
  String get breakfastExample => 'np. płatki, mleko, kawa ...';

  @override
  String get breakfastLabel => 'Śniadanie';

  @override
  String get burnedLabel => 'spalone';

  @override
  String get buttonNextLabel => 'DALEJ';

  @override
  String get buttonResetLabel => 'Resetuj';

  @override
  String get buttonSaveLabel => 'Zapisz';

  @override
  String get buttonStartLabel => 'START';

  @override
  String get buttonYesLabel => 'TAK';

  @override
  String get calciumLabel => 'wapń';

  @override
  String get calculationsMacronutrientsDistributionLabel =>
      'Rozkład makroskładników';

  @override
  String calculationsMacrosDistribution(
    Object pctCarbs,
    Object pctFats,
    Object pctProteins,
  ) {
    return '$pctCarbs% węglowodany, $pctFats% tłuszcze, $pctProteins% białko';
  }

  @override
  String get calculationsRecommendedLabel => '(zalecane)';

  @override
  String get calculationsTDEEIOM2006Label =>
      'Równanie Institute of Medicine (2005)';

  @override
  String get calculationsTDEELabel => 'Równanie TDEE';

  @override
  String calorieWidgetAccessibilityLabel(String consumed, String goal) {
    return '$consumed of $goal kilocalories';
  }

  @override
  String get calorieWidgetDescription =>
      'Today\'s calories eaten and your goal.';

  @override
  String calorieWidgetGoalLabel(String goal) {
    return 'of $goal';
  }

  @override
  String get calorieWidgetOpenAppHint => 'Open the app';

  @override
  String get caloriesProfileAveragedLabel =>
      'Uśrednione odniesienie (domyślne)';

  @override
  String get caloriesProfileEstrogenTypicalLabel => 'Odniesienie estrogenowe';

  @override
  String get caloriesProfileInfoBody =>
      'Nie istnieje opublikowana kaloryczna wartość bazowa dla osób niebinarnych — równania referencyjne opierają się na próbach męskich i żeńskich. Domyślnie używamy średniej z obu, neutralnego punktu wyjścia, który nie wymaga ujawniania niczego więcej o twoim ciele. Suwak kcal w Ustawieniach jest zawsze dostępny do dokładnej regulacji; to punkt wyjścia, a nie precyzyjne oszacowanie.';

  @override
  String get caloriesProfileInfoTitle => 'Odniesienie kaloryczne';

  @override
  String get caloriesProfileTestosteroneTypicalLabel =>
      'Odniesienie testosteronowe';

  @override
  String get carbohydrateLabel => 'węglowodany';

  @override
  String get carbsLabel => 'węglowodany';

  @override
  String get carbsLabelShort => 'w';

  @override
  String get cholesterolLabel => 'cholesterol';

  @override
  String get chooseWeeklyWeightGoalLabel => 'Tygodniowe tempo wagi';

  @override
  String get chooseWeightGoalLabel => 'Wybierz cel wagowy';

  @override
  String get clearOffCacheConfirmContent =>
      'Usuwa lokalnie zapisane wyniki wyszukiwania i skanowania z Open Food Facts i FDC. Pamięć podręczna odbuduje się automatycznie przy kolejnych wyszukiwaniach i skanowaniach. Twoje własne posiłki nie zostaną zmienione.';

  @override
  String get clearOffCacheConfirmTitle => 'Wyczyścić pamięć podręczną?';

  @override
  String get clearOffCacheLabel => 'Wyczyść pamięć podręczną';

  @override
  String clearOffCacheSubtitle(int count, String size) {
    return '$count pozycji · $size';
  }

  @override
  String get cmLabel => 'cm';

  @override
  String get codeCopiedLabel => 'Kod skopiowany';

  @override
  String get copyCodeLabel => 'Kopiuj kod';

  @override
  String get copyDialogTitle => 'Do jakiego typu posiłku chcesz skopiować?';

  @override
  String get copyOrDeleteTimeDialogContent =>
      'Za pomocą \"Skopiuj na dziś\" możesz skopiować posiłek na dzisiaj. Za pomocą \"Usuń\" możesz usunąć posiłek.';

  @override
  String get copyOrDeleteTimeDialogTitle => 'Co chcesz zrobić?';

  @override
  String get createCustomDialogContent =>
      'Czy chcesz utworzyć niestandardowy posiłek?';

  @override
  String get createCustomDialogTitle => 'Utworzyć niestandardowy posiłek?';

  @override
  String get createRecipeTitle => 'Utwórz przepis';

  @override
  String get csvImportContributeOffAndroidLink => 'Android';

  @override
  String get csvImportContributeOffIosLink => 'iOS';

  @override
  String get csvImportContributeOffPrefix =>
      'Masz kod kreskowy? Dodaj produkt do Open Food Facts:';

  @override
  String get csvImportErrorLabel =>
      'Nie można odczytać pliku CSV. Sprawdź format i spróbuj ponownie.';

  @override
  String csvImportPartialLabel(int imported, int skipped) {
    return 'Zaimportowano $imported posiłk(ów); pominięto $skipped wiersz(y) z powodu nieprawidłowych danych.';
  }

  @override
  String csvImportSuccessLabel(int count) {
    return 'Zaimportowano $count posiłk(ów).';
  }

  @override
  String get customActivityDescription =>
      'Wprowadź spalone kalorie bezpośrednio – dla treningów spoza listy lub odczytów z opaski fitness';

  @override
  String get customActivityDescriptionKj =>
      'Wprowadź spalone kilodżule bezpośrednio – dla treningów spoza listy lub odczytów z opaski fitness';

  @override
  String get customActivityKcalHint => 'np. 250';

  @override
  String get customActivityKcalLabel => 'Spalone kalorie';

  @override
  String get customActivityName => 'Aktywność niestandardowa';

  @override
  String get customActivityNameFieldHint => 'np. Wieczorny dojazd rowerem';

  @override
  String get customActivityNameFieldLabel => 'Nazwa (opcjonalnie)';

  @override
  String get customActivityPickFromTemplate => 'Wybierz z zapisanych szablonów';

  @override
  String get customActivitySaveAsTemplate => 'Zapisz jako szablon na później';

  @override
  String get customActivityTemplatesEmpty =>
      'Nie masz jeszcze zapisanych szablonów. Zaznacz „Zapisz jako szablon na później”, aby zapamiętać aktywność niestandardową na przyszłość.';

  @override
  String get customMealBarcodeHint =>
      'Zeskanuj lub wpisz kod kreskowy, aby później przywołać ten posiłek';

  @override
  String get customMealBarcodeInvalid =>
      'Kod kreskowy musi mieć od 8 do 14 cyfr';

  @override
  String get customMealBarcodeLabel => 'Kod kreskowy';

  @override
  String get customMealBarcodeScanButton => 'Skanuj kod kreskowy';

  @override
  String get customMealFormAdvanced => 'Zaawansowany';

  @override
  String get customMealFormAdvancedHelp =>
      'Ustaw rozmiary i wartości na 100 g/ml dla dokładnego przeliczenia.';

  @override
  String get customMealFormModeLabel => 'Widok formularza';

  @override
  String get customMealFormSimple => 'Prosty';

  @override
  String get customMealFormSimpleHelp => 'Wpisz wartości dla jednej porcji.';

  @override
  String customMealFormSimpleFieldHelper(String unit) {
    return '$unit w jednej porcji';
  }

  @override
  String get customMealsDeleteConfirmContent =>
      'Wszystkie wpisy w dzienniku używające tego posiłku zostaną również usunięte.';

  @override
  String get customMealsDeleteConfirmTitle => 'Usunąć własny posiłek?';

  @override
  String get customMealsEmptyLabel => 'Brak zapisanych własnych posiłków.';

  @override
  String get dailyKcalAdjustmentLabel => 'Dzienna korekta Kcal:';

  @override
  String get dailyKjAdjustmentLabel => 'Dzienna korekta kJ:';

  @override
  String get dataCollectionLabel =>
      'Wysyłaj raporty o awariach, aby pomóc w naprawianiu błędów. Nie są przesyłane dane o posiłkach ani wadze.';

  @override
  String get deleteAllLabel => 'Usuń wszystko';

  @override
  String get settingsDeleteAllDataLabel => 'Zresetuj dane profilu';

  @override
  String get settingsDeleteAllDataSubtitle =>
      'Profil, posiłki, aktywność, historia wagi i posty';

  @override
  String get settingsDeleteAllDataConfirmTitle => 'Zresetować dane profilu?';

  @override
  String get settingsDeleteAllDataConfirmContent =>
      'Spowoduje to usunięcie Twojego profilu, posiłków, aktywności, historii wagi oraz postów – tylko dla bieżącego profilu. Usunie także ewentualny klucz API i adres serwera funkcji AI, wspólne dla wszystkich profili na tym urządzeniu. Treści współdzielone (własne posiłki, przepisy, szablony aktywności) oraz katalogi Open Food Facts i USDA Food Data Central pozostają nienaruszone. Tej operacji nie można cofnąć.';

  @override
  String get policyChangeNoticeTitle =>
      'Zaktualizowaliśmy politykę prywatności';

  @override
  String get policyChangeNoticeBody =>
      'To, co robi aplikacja, się nie zmieniło. Zmieniło się to, ile ci o tym mówimy.\n\nUsługi, które zawsze otrzymywały twoje wyszukiwania, są teraz wymienione z nazwy. Pojawiła się nowa sekcja o danych zdrowotnych — dotyczy importu treningów, który możesz włączyć. Ujawniamy też przybliżoną lokalizację, którą nasz backend wyszukiwania żywności zapisuje przy żądaniu i przechowuje przez 24 godziny.\n\nTwój dziennik pozostaje na twoim urządzeniu, tak jak dotychczas.';

  @override
  String get policyChangeNoticeReadAction => 'Przeczytaj politykę';

  @override
  String get policyChangeNoticeDismissAction => 'Rozumiem';

  @override
  String get settingsDeleteAllDataConfirmAction => 'Zresetuj profil';

  @override
  String get lowKcalWarningTitle => 'Ten dzienny cel jest dość niski';

  @override
  String lowKcalWarningBody(int threshold) {
    return 'Osoby dorosłe nie powinny przez dłuższy czas spożywać mniej niż $threshold kcal dziennie bez nadzoru lekarza. Zanim utrzymasz tak niski cel, rozważ konsultację ze specjalistą.';
  }

  @override
  String get lowKcalWarningViewDisclaimer => 'Pokaż zastrzeżenie';

  @override
  String deleteSelectedRecipesConfirmTitle(int count) {
    return 'Usunąć $count przepis(ów)?';
  }

  @override
  String get deleteTimeDialogContent => 'Czy chcesz usunąć wybraną pozycję?';

  @override
  String get deleteTimeDialogPluralContent =>
      'Czy chcesz usunąć wszystkie pozycje tego posiłku?';

  @override
  String get deleteTimeDialogPluralTitle => 'Usunąć pozycje?';

  @override
  String get deleteTimeDialogTitle => 'Usunąć pozycję?';

  @override
  String get dialogCancelLabel => 'ANULUJ';

  @override
  String get dialogCopyLabel => 'Skopiuj na dziś';

  @override
  String get dialogDeleteLabel => 'USUŃ';

  @override
  String get dialogOKLabel => 'OK';

  @override
  String get diaryFutureDateWarning => 'Edytujesz przyszłą datę';

  @override
  String get diaryLabel => 'Dziennik';

  @override
  String diaryMealKcalConsumedOfTarget(String consumed, String target) {
    return '$consumed / $target kcal';
  }

  @override
  String get diaryNutrientPanelDataDisclaimer =>
      'Sumowane są tylko składniki odżywcze zapisane na zalogowanych posiłkach. Posiłek bez wartości nie wnosi nic do danego składnika — sumy mogą być więc zaniżone.';

  @override
  String get diaryNutrientPanelTitle => 'Dzisiejsze składniki odżywcze';

  @override
  String get driPanelInfoTitle => 'Spożycie referencyjne';

  @override
  String get driPanelInfoBody =>
      'Te wartości referencyjne pochodzą z zaleceń IOM dotyczących spożycia dla dorosłych i zależą od wieku oraz płci. Są punktem odniesienia, nie celem — twoje własne potrzeby mogą się różnić.';

  @override
  String get driPanelInfoLinkLabel => 'Źródło: IOM Dietary Reference Intakes';

  @override
  String driPanelReferenceLabel(String value) {
    return 'ref. $value';
  }

  @override
  String get diarySortByCarbs => 'Węglowodany (malejąco)';

  @override
  String get diarySortByFat => 'Tłuszcze (malejąco)';

  @override
  String get diarySortByKcal => 'Kalorie (malejąco)';

  @override
  String get diarySortByLabel => 'Sortuj według';

  @override
  String get diarySortByProtein => 'Białko (malejąco)';

  @override
  String get diarySortByTime => 'Czasu dodania';

  @override
  String get dinnerExample => 'np. zupa, kurczak, wino ...';

  @override
  String get dinnerLabel => 'Kolacja';

  @override
  String get discardChangesConfirmLabel => 'Odrzuć';

  @override
  String get discardChangesContent => 'Niezapisane zmiany zostaną utracone.';

  @override
  String get discardChangesTitle => 'Odrzucić zmiany?';

  @override
  String get disclaimerAcknowledgeLabel => 'Rozumiem';

  @override
  String get disclaimerText =>
      'OpenNutriTracker nie jest aplikacją medyczną. Wszystkie dostarczone dane nie są zweryfikowane i należy ich używać z ostrożnością. Prosimy o prowadzenie zdrowego stylu życia i skonsultowanie się z profesjonalistą w przypadku jakichkolwiek problemów. Używanie podczas choroby, ciąży lub karmienia piersią nie jest zalecane. Recenzowane źródła dla każdego obliczenia znajdziesz po dotknięciu ikony informacji na ekranie głównym lub w Profilu.';

  @override
  String get downloadSampleCsvAction => 'Przykładowe posiłki (csv)';

  @override
  String get downloadSampleJsonAction => 'Przykładowe posiłki (json)';

  @override
  String get downloadSampleRecipesCsvAction => 'Przykładowe przepisy (csv)';

  @override
  String get downloadSampleRecipesJsonAction => 'Przykładowe przepisy (json)';

  @override
  String get duplicateMealDialogContent =>
      'Ten produkt został już dziś dodany do tego posiłku. Dodać ponownie?';

  @override
  String get duplicateRecipeLabel => 'Duplikuj';

  @override
  String get duplicateRecipeNameSuffix => '(kopia)';

  @override
  String get editItemDialogTitle => 'Edytuj pozycję';

  @override
  String get editMealLabel => 'Edytuj posiłek';

  @override
  String get editRecipeTitle => 'Edytuj przepis';

  @override
  String get energyLabel => 'energia';

  @override
  String get energyLeftLabel => 'pozostało';

  @override
  String get energyTooMuchLabel => 'za dużo';

  @override
  String get energyUnitKcalLabel => 'Kilokalorie (kcal)';

  @override
  String get energyUnitKjLabel => 'Kilodżule (kJ)';

  @override
  String get errorFetchingProductData =>
      'Błąd podczas pobierania danych produktu';

  @override
  String get errorLoadingActivities => 'Błąd podczas ładowania aktywności';

  @override
  String get errorLoadingFavourites => 'Error while loading favourites';

  @override
  String get errorMealSave =>
      'Błąd podczas zapisywania posiłku. Czy wprowadziłeś poprawne informacje o posiłku?';

  @override
  String get errorOpeningBrowser => 'Błąd podczas otwierania przeglądarki';

  @override
  String get errorOpeningEmail => 'Błąd podczas otwierania aplikacji e-mail';

  @override
  String get errorProductNotFound => 'Nie znaleziono produktu';

  @override
  String get exportAction => 'Eksportuj';

  @override
  String get exportImportAppDataLabel => 'Eksportuj / Importuj dane aplikacji';

  @override
  String get exportImportCsvRecipesNote =>
      'CSV przechowuje aktywność, dziennik posiłków i śledzone dni. Przepisy i dodane zdjęcia są zapisywane tylko w JSON — przełącz się na JSON, jeśli chcesz mieć je w kopii zapasowej.';

  @override
  String get exportImportDescription =>
      'Możesz wyeksportować dane aplikacji do pliku zip i zaimportować je później. Jest to przydatne, jeśli chcesz wykonać kopię zapasową danych lub przenieść je na inne urządzenie.\n\nAplikacja nie korzysta z żadnej usługi chmurowej do przechowywania danych.';

  @override
  String get exportImportErrorLabel => 'Błąd eksportu / importu';

  @override
  String get exportImportErrorUnreadableLabel =>
      'Nie udało się odczytać wybranego pliku. Wybierz kopię zapasową .zip wyeksportowaną przez OpenNutriTracker.';

  @override
  String get exportImportErrorWriteFailedLabel =>
      'Nie udało się zapisać pliku w wybranej lokalizacji. Spróbuj innego folderu.';

  @override
  String get exportImportSuccessLabel => 'Eksport / Import zakończony sukcesem';

  @override
  String get fatLabel => 'tłuszcze';

  @override
  String get fatLabelShort => 't';

  @override
  String get favouriteAddTooltip => 'Add to favourites';

  @override
  String get favouriteRemoveTooltip => 'Remove from favourites';

  @override
  String get favouritesEmptySubtitle =>
      'Tap the star on any food or meal to keep it here, ready to log.';

  @override
  String get favouritesEmptyTitle => 'No favourites yet';

  @override
  String get favouritesLabel => 'Favourites';

  @override
  String get fiberLabel => 'błonnik';

  @override
  String get flOzUnit => 'fl.oz';

  @override
  String get ftLabel => 'ft';

  @override
  String get inLabel => 'in';

  @override
  String get genderFemaleLabel => 'kobieta';

  @override
  String get genderLabel => 'Płeć';

  @override
  String get genderMaleLabel => 'mężczyzna';

  @override
  String get genderNonBinaryLabel => 'niebinarny';

  @override
  String get goalGainWeight => 'Przybrać na wadze';

  @override
  String get goalLabel => 'Cel';

  @override
  String get goalLoseWeight => 'Schudnąć';

  @override
  String get goalMaintainWeight => 'Utrzymać wagę';

  @override
  String get gramMilliliterUnit => 'g/ml';

  @override
  String get gramUnit => 'g';

  @override
  String get heightLabel => 'Wzrost';

  @override
  String get homeLabel => 'Strona główna';

  @override
  String get homeFirstMealHint =>
      'Dotknij +, aby dodać swój pierwszy posiłek lub aktywność';

  @override
  String get homeDemoBannerLabel => 'Przeglądasz dane przykładowe';

  @override
  String get homeDemoBannerAction => 'Skonfiguruj swój profil';

  @override
  String get homeDemoBannerConfirmTitle => 'Skonfigurować własny profil?';

  @override
  String get homeDemoBannerConfirmContent =>
      'Dane przykładowe zostaną usunięte, a Ty skonfigurujesz własny profil. Tej operacji nie można cofnąć.';

  @override
  String get homeDemoBannerConfirmAction => 'Kontynuuj';

  @override
  String get trendsDailyAverageLabel => 'Średnia dzienna';

  @override
  String get trendsLabel => 'Trendy';

  @override
  String get youLabel => 'Ty';

  @override
  String get trendsCaloriesLabel => 'Kalorie';

  @override
  String get trendsEnergyCompositionLabel => 'Daily energy composition';

  @override
  String get alcoholLabel => 'Alcohol';

  @override
  String get trendsEnergyCompositionNote =>
      'Converted from grams: protein/carbs 4, fat 9, alcohol 7 kcal/g, so totals can differ from recorded energy. Gaps are days with no record, not zero intake.';

  @override
  String get trendsDaysOnTrack => 'dni zgodnie z planem w tym tygodniu';

  @override
  String get trendsDayStreakLabel => 'dni z rzędu';

  @override
  String get trendsBestStreakLabel => 'rekord';

  @override
  String get trendsPerWeekSuffix => '/tydzień';

  @override
  String get trendsWeeksToGoalLabel => 'tygodni do celu';

  @override
  String get trendsWaterLabel => 'Woda';

  @override
  String get importAction => 'Importuj';

  @override
  String get importActivityConfirmContent =>
      'Te aktywności zostaną dodane do dzisiaj.';

  @override
  String importActivityConfirmTitle(int count) {
    return 'Zaimportować $count aktywności?';
  }

  @override
  String get importActivityLabel => 'Importuj udostępniony trening';

  @override
  String get importActivitySuccessLabel => 'Trening zaimportowany';

  @override
  String get importCustomFoodDataDescription =>
      'Zaimportuj własne posiłki z pliku CSV lub wklejając JSON. Pobierz przykład, aby zobaczyć oczekiwany kształt i wymagane pola.';

  @override
  String get importCustomFoodDataLabel => 'Importuj własne dane żywności';

  @override
  String importMealConfirmContent(String mealType) {
    return 'Te elementy zostaną dodane do: $mealType.';
  }

  @override
  String importMealConfirmTitle(int count) {
    return 'Zaimportować $count elementów?';
  }

  @override
  String get importMealErrorLabel => 'Nieprawidłowy kod QR';

  @override
  String get importMealLabel => 'Importuj udostępniony posiłek';

  @override
  String get sharedMealParseLabel => 'Parse';

  @override
  String get sharedMealInvalidCodeLabel => 'Enter a valid shared meal code.';

  @override
  String get sharedMealUnnamedLabel => 'Unnamed food';

  @override
  String get sharedMealUnavailableLabel =>
      'Unavailable — this item will be skipped.';

  @override
  String get sharedMealTotalLabel => 'Total';

  @override
  String get sharedMealPartialTotalLabel => 'Total (incomplete)';

  @override
  String get importMealSuccessLabel => 'Posiłek zaimportowany';

  @override
  String get importMealsCsvAction => 'Importuj posiłki (csv)';

  @override
  String get importMealsJsonAction => 'Importuj posiłki (json)';

  @override
  String importOffFetchFailedLabel(int count) {
    return 'Nie udało się pobrać $count pozycji z OpenFoodFacts.';
  }

  @override
  String importRecipeConfirmContent(int count) {
    return 'Zaimportować ten przepis z $count składnik(ami)?';
  }

  @override
  String get importRecipeErrorLabel => 'Nie udało się odczytać kodu przepisu';

  @override
  String get importRecipeLabel => 'Importuj przepis';

  @override
  String get importRecipeSuccessLabel => 'Przepis zaimportowany';

  @override
  String get importRecipesCsvAction => 'Importuj przepisy (csv)';

  @override
  String get importRecipesJsonAction => 'Importuj przepisy (json)';

  @override
  String get inconsistentNutritionWarningBody =>
      'Te wartości nie do końca się zgadzają — wpisane kalorie nie odpowiadają energii z węglowodanów, tłuszczu i białka. Zapisać mimo to czy sprawdzić jeszcze raz?';

  @override
  String get inconsistentNutritionWarningEdit => 'Sprawdź jeszcze raz';

  @override
  String get inconsistentNutritionWarningSaveAnyway => 'Zapisz mimo to';

  @override
  String get inconsistentNutritionWarningTitle => 'Liczby do siebie nie pasują';

  @override
  String get infoAddedActivityLabel => 'Dodano nową aktywność';

  @override
  String get infoAddedIntakeLabel => 'Dodano nowe spożycie';

  @override
  String get ironLabel => 'żelazo';

  @override
  String get itemDeletedSnackbar => 'Pozycja usunięta';

  @override
  String get itemUpdatedSnackbar => 'Pozycja zaktualizowana';

  @override
  String get kcalGoalInfoActivityExplanation =>
      'Kalorie spalone w zarejestrowanych aktywnościach są doliczane do celu, dzięki czemu planowany deficyt lub nadwyżka pozostaje taka sama w dni treningowe.';

  @override
  String get kcalGoalInfoActivitySection => 'Krok 4 · Dzisiejsze aktywności';

  @override
  String get kcalGoalInfoAdjustmentExplanationFlat =>
      'Twój cel wagowy stosuje stałą dzienną korektę: −500 kcal przy chudnięciu, +500 kcal przy przybieraniu, 0 przy utrzymaniu.';

  @override
  String get kcalGoalInfoAdjustmentExplanationWeekly =>
      'Dzienna korekta wynika z tygodniowego tempa. 1 kg tkanki tłuszczowej magazynuje około 7 700 kcal, więc każdy kg na tydzień przesuwa cel o około 1 100 kcal dziennie.';

  @override
  String get kcalGoalInfoAdjustmentSection => 'Krok 2 · Korekta celu wagowego';

  @override
  String get kcalGoalInfoAppliedAdjustmentLabel => 'Zastosowana korekta';

  @override
  String get kcalGoalInfoAveragedNote =>
      'Przy uśrednionej referencji twoje TDEE jest środkiem między wynikiem referencji męskiej i żeńskiej.';

  @override
  String get kcalGoalInfoBaseAdjustmentLabel => 'Korekta celu';

  @override
  String get kcalGoalInfoEstimateNote =>
      'Wszystkie wzory to oszacowania populacyjne — indywidualne potrzeby się różnią. Cel to punkt wyjścia, a nie porada medyczna.';

  @override
  String get kcalGoalInfoFemaleReferenceLabel => 'Referencja żeńska';

  @override
  String get kcalGoalInfoInputsSection => 'Twoje dane';

  @override
  String get kcalGoalInfoIntro =>
      'Twój dzienny cel kaloryczny jest obliczany według opublikowanych równań naukowych wyłącznie z poniższych wartości. Ta strona pokazuje każdą liczbę składającą się na dzisiejszy cel.';

  @override
  String get kcalGoalInfoLearnMoreLabel => 'Pełna dokumentacja obliczeń';

  @override
  String get kcalGoalInfoMacroExplanation =>
      'Twój cel kaloryczny jest dzielony na węglowodany, tłuszcze i białko według twojego podziału makro (domyślnie: 60 % węglowodany, 25 % tłuszcze, 15 % białko — do zmiany w Ustawieniach). Cele w gramach wynikają z gęstości energetycznej: węglowodany i białko dostarczają 4 kcal na gram, tłuszcz 9 kcal na gram.';

  @override
  String get kcalGoalInfoMacroSection => 'Rozkład makroskładników';

  @override
  String get kcalGoalInfoMaleReferenceLabel => 'Referencja męska';

  @override
  String get kcalGoalInfoManualExplanation =>
      'Stałe przesunięcie ustawiane samodzielnie w Ustawieniach — gdy wiesz, że twoje potrzeby różnią się od oszacowania.';

  @override
  String get kcalGoalInfoManualSection => 'Krok 3 · Korekta ręczna';

  @override
  String get kcalGoalInfoPaRowLabel => 'Współczynnik aktywności (PA)';

  @override
  String get kcalGoalInfoPalRowLabel => 'Poziom aktywności fizycznej (PAL)';

  @override
  String get kcalGoalInfoResultSection => 'Dzisiejszy cel kaloryczny';

  @override
  String get kcalGoalInfoTaperNote =>
      'Ponieważ włączone jest wygaszanie przy wadze docelowej, korekta maleje w miarę zbliżania się do celu (pełny efekt powyżej 5 kg, utrzymanie w granicach 1 kg).';

  @override
  String get kcalGoalInfoTdeeExplanation =>
      'Twój całkowity dzienny wydatek energetyczny (TDEE) — energia zużywana w typowym dniu — jest szacowany równaniem IOM 2005 na podstawie wieku, wagi, wzrostu i poziomu aktywności.';

  @override
  String get kcalGoalInfoTdeeResultLabel => 'Twoje TDEE';

  @override
  String get kcalGoalInfoTdeeSection => 'Krok 1 · Energia podtrzymania (TDEE)';

  @override
  String get kcalLabel => 'kcal';

  @override
  String get kcalLeftLabel => 'kcal pozostało';

  @override
  String get kcalTooMuchLabel => 'kcal za dużo';

  @override
  String get kgLabel => 'kg';

  @override
  String get kjLabel => 'kJ';

  @override
  String get hourShortLabel => 'h';

  @override
  String get minuteShortLabel => 'min';

  @override
  String get lbsLabel => 'lbs';

  @override
  String get stLabel => 'st';

  @override
  String get lunchExample => 'np. pizza, sałatka, ryż ...';

  @override
  String get lunchLabel => 'Obiad';

  @override
  String get macroDistributionLabel => 'Rozkład makroskładników:';

  @override
  String get magnesiumLabel => 'magnez';

  @override
  String get mealBrandsLabel => 'Marki';

  @override
  String get mealCarbsLabel => 'Węglowodany';

  @override
  String mealDetailCurrentSelectionLabel(String kcal) {
    return '(+$kcal kcal bieżący wybór)';
  }

  @override
  String mealDetailDayTotalLabel(String consumed, String goal) {
    return 'Suma dzienna: $consumed / $goal';
  }

  @override
  String get mealEnergyLabel => 'Energia';

  @override
  String get mealFatLabel => 'Tłuszcze';

  @override
  String get mealImageLabel => 'Dodaj zdjęcie';

  @override
  String get mealImagePickFromGallery => 'Wybierz z galerii';

  @override
  String get mealImageRemove => 'Usuń zdjęcie';

  @override
  String get mealImageReplace => 'Zmień zdjęcie';

  @override
  String get mealImageTakePhoto => 'Zrób zdjęcie';

  @override
  String get mealKcalLabel => 'kcal na';

  @override
  String get mealNameLabel => 'Nazwa posiłku';

  @override
  String get mealNameValidationError =>
      'Nazwa posiłku musi zawierać co najmniej jedną literę';

  @override
  String mealNutrientsPerQtyLabel(String qty, String unit) {
    return 'Na $qty $unit';
  }

  @override
  String get mealNutrientsTotalLabel => 'Łączna ilość';

  @override
  String get mealPatternFiveSmall => '5 małych';

  @override
  String get mealPatternMediterranean => 'Śródziemnomorski';

  @override
  String get mealPatternOmad => '1 posiłek';

  @override
  String get mealPatternPresetsLabel => 'Szybkie ustawienia';

  @override
  String get mealPatternStandard => 'Standardowy';

  @override
  String get mealPatternTwoMeal => '2 posiłki';

  @override
  String get mealProteinLabel => 'Białko';

  @override
  String get mealSizeLabel => 'Rozmiar opakowania';

  @override
  String get mealSizeLabelImperial => 'Rozmiar opakowania (oz/fl oz)';

  @override
  String get mealUnitLabel => 'Jednostka posiłku';

  @override
  String get micronutrientsLabel => 'Mikroskładniki';

  @override
  String get milliliterUnit => 'ml';

  @override
  String get missingProductInfo =>
      'Brak wymaganych informacji o kaloryczności lub makroskładnikach produktu';

  @override
  String missingProductInfoFields(String fields) {
    return 'Missing: $fields';
  }

  @override
  String get monounsaturatedFatLabel => 'tłuszcze jednonienasycone';

  @override
  String get newCustomMealLabel => 'Nowy własny produkt';

  @override
  String get niacinLabel => 'niacyna (B3)';

  @override
  String get noActivityRecentlyAddedLabel =>
      'Brak ostatnio dodanych aktywności';

  @override
  String get noMealsRecentlyAddedLabel => 'Brak ostatnio dodanych posiłków';

  @override
  String get noResultsFound => 'Nie znaleziono wyników';

  @override
  String get noResultsSubtitle =>
      'Żaden produkt nie pasuje do tego wyszukiwania. Spróbuj innej nazwy, zeskanuj kod kreskowy lub utwórz własny.';

  @override
  String get noResultsScanBarcode => 'Skanuj kod kreskowy';

  @override
  String get noResultsCreateCustomFood => 'Utwórz własny produkt';

  @override
  String get noResultsSearchAll => 'Search all';

  @override
  String get partialResultsNotice =>
      'One food source didn\'t respond. Some results might be missing.';

  @override
  String get partialResultsAllSourcesDownNotice =>
      'No online food source responded. Showing your saved foods only.';

  @override
  String get notAvailableLabel => 'N/D';

  @override
  String get nothingAddedLabel => 'Nic nie dodano';

  @override
  String get notificationsDailyReminderBody =>
      'Nie zapomnij dziś zapisać swoich posiłków!';

  @override
  String get notificationsDailyReminderChannelName => 'Codzienne przypomnienia';

  @override
  String get notificationsDailyReminderChannelDescription =>
      'Codzienne przypomnienie o zapisaniu posiłków';

  @override
  String get notificationsDailyReminderTitle => 'OpenNutriTracker';

  @override
  String get notificationsPermissionDeniedSnack =>
      'Odmówiono dostępu do powiadomień.';

  @override
  String get nutrientPanelAllHiddenLabel =>
      'Wszystkie składniki ukryte — włącz wybrane w Ustawienia → Składniki odżywcze.';

  @override
  String get nutrientPanelLimitLabel => 'limit';

  @override
  String get nutrientPanelDayLabel => 'Dzień';

  @override
  String get nutrientPanelWeekLabel => 'Tydzień';

  @override
  String get nutritionInfoLabel => 'Informacje odżywcze';

  @override
  String get nutritionalStatusNormalWeight => 'Prawidłowa waga';

  @override
  String get nutritionalStatusObeseClassI => 'Otyłość I stopnia';

  @override
  String get nutritionalStatusObeseClassII => 'Otyłość II stopnia';

  @override
  String get nutritionalStatusObeseClassIII => 'Otyłość III stopnia';

  @override
  String get nutritionalStatusPreObesity => 'Przedotyłość';

  @override
  String get nutritionalStatusRiskAverage => 'Średnie';

  @override
  String get nutritionalStatusRiskIncreased => 'Zwiększone';

  @override
  String nutritionalStatusRiskLabel(String riskValue) {
    return 'Ryzyko chorób towarzyszących: $riskValue';
  }

  @override
  String get nutritionalStatusRiskLow =>
      'Niskie \n(ale ryzyko innych \nproblemów klinicznych zwiększone)';

  @override
  String get nutritionalStatusRiskModerate => 'Umiarkowane';

  @override
  String get nutritionalStatusRiskSevere => 'Poważne';

  @override
  String get nutritionalStatusRiskVerySevere => 'Bardzo poważne';

  @override
  String get nutritionalStatusUnderweight => 'Niedowaga';

  @override
  String get offDisclaimer =>
      'Dane dostarczone przez tę aplikację są pobierane z bazy danych Open Food Facts. Nie można zagwarantować dokładności, kompletności ani wiarygodności dostarczonych informacji. Dane są dostarczane \"tak jak są\", a źródło pochodzenia danych (Open Food Facts) nie ponosi odpowiedzialności za jakiekolwiek szkody wynikające z użycia danych.';

  @override
  String get onboardingActivityQuestionSubtitle =>
      'Jak aktywny jesteś? (bez treningów)';

  @override
  String get onboardingAdultEquationNotice =>
      'Cele kaloryczne są obliczane na podstawie równań referencyjnych dla dorosłych. Poniżej 19 lat skonsultuj wynik z lekarzem lub dietetykiem.';

  @override
  String get onboardingBirthdayHint => 'Wprowadź datę';

  @override
  String get onboardingBirthdayQuestionSubtitle => 'Kiedy się urodziłeś?';

  @override
  String get onboardingBlockedActivitySnack =>
      'Wybierz poziom aktywności, aby kontynuować';

  @override
  String get onboardingBlockedBodySnack =>
      'Podaj prawidłowy wzrost i wagę, aby kontynuować';

  @override
  String get onboardingBlockedDemoPolicySnack =>
      'Zaakceptuj politykę prywatności, aby wypróbować demo';

  @override
  String get onboardingBlockedGoalSnack =>
      'Wybierz swój cel wagowy, aby kontynuować';

  @override
  String get onboardingBlockedOverviewSnack =>
      'Brakuje niektórych danych. Wróć i uzupełnij poprzednie kroki.';

  @override
  String get onboardingBlockedPolicySnack =>
      'Zaakceptuj politykę prywatności, aby kontynuować';

  @override
  String get onboardingBlockedProfileSnack =>
      'Wybierz płeć i podaj datę urodzenia, aby kontynuować';

  @override
  String get onboardingEnterBirthdayLabel => 'Data urodzenia';

  @override
  String get onboardingGenderQuestionSubtitle => 'Jaka jest Twoja płeć?';

  @override
  String get onboardingGoalQuestionSubtitle =>
      'Jaki jest Twój obecny cel wagowy?';

  @override
  String onboardingFoodSourcesEnabledCount(int enabled, int total) {
    return 'Włączone: $enabled z $total';
  }

  @override
  String get onboardingGoalSuggestedBadge => 'Sugerowane';

  @override
  String onboardingGoalSuggestionBmi(String bmi, String status) {
    return 'Twoje BMI wynosi $bmi — WHO: $status.';
  }

  @override
  String get onboardingGoalSuggestionTarget =>
      'Na podstawie podanej wagi docelowej.';

  @override
  String get onboardingHeightExampleHintCm => 'np. 170';

  @override
  String get onboardingHeightExampleHintFt => 'np. 5.8';

  @override
  String get onboardingHeightQuestionSubtitle =>
      'Jaki jest Twój aktualny wzrost?';

  @override
  String onboardingHealthyRangeApply(String weight) {
    return 'Użyj $weight';
  }

  @override
  String onboardingHealthyRangeLabel(String height, String range) {
    return 'Zdrowy zakres dla $height: $range';
  }

  @override
  String get onboardingHealthyRangeSource => 'WHO, BMI 18,5–24,9';

  @override
  String get onboardingImplausibleChange => 'Zmień';

  @override
  String onboardingImplausibleHeightBody(String value) {
    return '$value to nietypowy wzrost. Zachować?';
  }

  @override
  String get onboardingImplausibleKeep => 'Zachowaj';

  @override
  String get onboardingImplausibleTitle => 'Sprawdź tę wartość';

  @override
  String onboardingImplausibleWeightBody(String value) {
    return '$value to nietypowa waga. Zachować?';
  }

  @override
  String get onboardingIntroDescription =>
      'Na początek aplikacja potrzebuje kilku informacji o Tobie, aby obliczyć Twój dzienny cel kaloryczny.\nWszystkie informacje o Tobie są bezpiecznie przechowywane na Twoim urządzeniu.';

  @override
  String get onboardingIntroSourcesLinkLabel =>
      'Przeczytaj źródła naszych obliczeń medycznych';

  @override
  String get onboardingKcalPerDayLabel => 'kcal dziennie';

  @override
  String get onboardingKjPerDayLabel => 'kJ dziennie';

  @override
  String get onboardingNonBinaryDisclaimer =>
      'Nie istnieje opublikowana kaloryczna wartość bazowa dla osób niebinarnych, więc domyślnie używamy średniej z formuł męskiej i żeńskiej — to punkt wyjścia, a nie precyzyjne oszacowanie. Możesz to skorygować w każdej chwili w Ustawieniach → Obliczenia.';

  @override
  String get onboardingOverviewLabel => 'Przegląd';

  @override
  String get onboardingSaveUserError => 'Nieprawidłowe dane, spróbuj ponownie';

  @override
  String get onboardingTargetWeightHintOptional => 'Opcjonalnie';

  @override
  String get onboardingTargetWeightSubtitle =>
      'Czy masz wagę, do której dążysz? Możesz zostawić to pole puste lub zmienić je później w Profilu.';

  @override
  String get onboardingTryDemoLabel => 'Wypróbuj demo';

  @override
  String get onboardingTryDemoSubtitle =>
      'Pomiń konfigurację i odkryj aplikację na danych przykładowych. Najpierw zaakceptuj politykę prywatności.';

  @override
  String get onboardingTryDemoDisclaimer =>
      'Używa wyłącznie fikcyjnych danych przykładowych. Raporty awarii pozostają wyłączone, dopóki ich później nie włączysz. Zdjęcia przykładowe i wyszukiwanie żywności mogą korzystać z sieci.';

  @override
  String get onboardingTryDemoError =>
      'Nie udało się uruchomić demo. Spróbuj ponownie.';

  @override
  String get onboardingWeightExampleHintKg => 'np. 60';

  @override
  String get onboardingWeightExampleHintLbs => 'np. 132';

  @override
  String get onboardingWeightQuestionSubtitle =>
      'Jaka jest Twoja aktualna waga?';

  @override
  String get onboardingFoodUnitsSubtitle =>
      'Jak rejestrujesz jedzenie i napoje';

  @override
  String get onboardingWelcomeLabel => 'Witaj w';

  @override
  String get onboardingWrongHeightLabel => 'Wprowadź poprawny wzrost';

  @override
  String get onboardingWrongWeightLabel => 'Wprowadź poprawną wagę';

  @override
  String get onboardingYourGoalLabel => 'Twój cel kaloryczny:';

  @override
  String get onboardingYourMacrosGoalLabel => 'Twoje cele makroskładników:';

  @override
  String onboardingPageProgressSemantic(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String onboardingMacrosChangeLaterHint(String category, String item) {
    return 'You can change these later in Settings → $category → $item.';
  }

  @override
  String get ozUnit => 'oz';

  @override
  String get paActiveVideoGames => 'aktywne gry wideo';

  @override
  String get paActiveVideoGamesDesc =>
      'Wii Sports, Dance Dance Revolution, ogólnie';

  @override
  String get paAmericanFootballGeneral => 'futbol amerykański';

  @override
  String get paAmericanFootballGeneralDesc => 'touch, flag, ogólne';

  @override
  String get paArcheryGeneral => 'łucznictwo';

  @override
  String get paArcheryGeneralDesc => 'nie związane z polowaniem';

  @override
  String get paAutoRacing => 'wyścigi samochodowe';

  @override
  String get paAutoRacingDesc => 'formuła';

  @override
  String get paBackpackingGeneral => 'wędrówka z plecakiem';

  @override
  String get paBackpackingGeneralDesc => 'ogólne';

  @override
  String get paBadmintonGeneral => 'badminton';

  @override
  String get paBadmintonGeneralDesc => 'singiel i debel towarzyski, ogólne';

  @override
  String get paBasketballGeneral => 'koszykówka';

  @override
  String get paBasketballGeneralDesc => 'ogólne';

  @override
  String get paBicyclingGeneral => 'jazda na rowerze';

  @override
  String get paBicyclingGeneralDesc => 'ogólne';

  @override
  String get paBicyclingMountainGeneral => 'jazda na rowerze górskim';

  @override
  String get paBicyclingMountainGeneralDesc => 'ogólne';

  @override
  String get paBicyclingStationaryGeneral => 'rower stacjonarny';

  @override
  String get paBicyclingStationaryGeneralDesc => 'ogólne';

  @override
  String get paBilliardsGeneral => 'bilard';

  @override
  String get paBilliardsGeneralDesc => 'ogólne';

  @override
  String get paBowlingGeneral => 'kręgle';

  @override
  String get paBowlingGeneralDesc => 'ogólne';

  @override
  String get paBoxingBag => 'boks';

  @override
  String get paBoxingBagDesc => 'worek treningowy';

  @override
  String get paBoxingGeneral => 'boks';

  @override
  String get paBoxingGeneralDesc => 'na ringu, ogólne';

  @override
  String get paBroomball => 'broomball';

  @override
  String get paBroomballDesc => 'ogólne';

  @override
  String get paCalisthenicsGeneral => 'kalistenika';

  @override
  String get paCalisthenicsGeneralDesc =>
      'lekki lub umiarkowany wysiłek, ogólne (np. ćwiczenia pleców)';

  @override
  String get paCalisthenicsVigorous => 'calisthenics (vigorous)';

  @override
  String get paCalisthenicsVigorousDesc =>
      'vigorous effort (e.g., pushups, sit-ups, pull-ups, jumping jacks, burpees)';

  @override
  String get paCanoeingGeneral => 'kajakarstwo';

  @override
  String get paCanoeingGeneralDesc => 'wiosłowanie, dla przyjemności, ogólne';

  @override
  String get paCatch => 'futbol lub baseball';

  @override
  String get paCatchDesc => 'gra w łapanie';

  @override
  String get paCheerleading => 'cheerleading';

  @override
  String get paCheerleadingDesc => 'ruchy gimnastyczne, zawodowy';

  @override
  String get paChildrenGame => 'gry dziecięce';

  @override
  String get paChildrenGameDesc =>
      '(np. klasy, cztery pola, zbijak, plac zabaw, t-ball, tetherball, kulki, gry zręcznościowe), umiarkowany wysiłek';

  @override
  String get paCircuitTraining => 'circuit training';

  @override
  String get paCircuitTrainingDesc =>
      'including kettlebells, some aerobic movement with minimal rest, vigorous intensity';

  @override
  String get paClimbingHillsNoLoadGeneral =>
      'wspinaczka na wzgórza bez obciążenia';

  @override
  String get paClimbingHillsNoLoadGeneralDesc => 'bez obciążenia';

  @override
  String get paCricket => 'krykiet';

  @override
  String get paCricketDesc => 'odbijanie, rzucanie, obrona';

  @override
  String get paCroquet => 'krokiet';

  @override
  String get paCroquetDesc => 'ogólne';

  @override
  String get paCrossCountrySkiing => 'narciarstwo biegowe';

  @override
  String get paCrossCountrySkiingDesc => 'biegówki, ogólnie';

  @override
  String get paCurling => 'curling';

  @override
  String get paCurlingDesc => 'ogólne';

  @override
  String get paDancingAerobicGeneral => 'aerobik';

  @override
  String get paDancingAerobicGeneralDesc => 'ogólne';

  @override
  String get paDancingGeneral => 'taniec ogólny';

  @override
  String get paDancingGeneralDesc =>
      'np. disco, ludowy, irlandzki step, line dancing, polka, contra, country';

  @override
  String get paDartsWall => 'rzutki';

  @override
  String get paDartsWallDesc => 'ściana lub trawnik';

  @override
  String get paDivingGeneral => 'nurkowanie';

  @override
  String get paDivingGeneralDesc =>
      'nurkowanie z rurką, nurkowanie z butlą, ogólne';

  @override
  String get paDivingSpringboardPlatform => 'skoki do wody';

  @override
  String get paDivingSpringboardPlatformDesc => 'trampolina lub platforma';

  @override
  String get paEllipticalTrainer => 'elliptical trainer';

  @override
  String get paFencing => 'szermierka';

  @override
  String get paFencingDesc => 'ogólne';

  @override
  String get paFrisbee => 'gra w frisbee';

  @override
  String get paFrisbeeDesc => 'ogólne';

  @override
  String get paGeneralDesc => 'ogólne';

  @override
  String get paGolfGeneral => 'golf';

  @override
  String get paGolfGeneralDesc => 'ogólne';

  @override
  String get paGymnasticsGeneral => 'gimnastyka';

  @override
  String get paGymnasticsGeneralDesc => 'ogólne';

  @override
  String get paHackySack => 'hacky sack';

  @override
  String get paHackySackDesc => 'ogólne';

  @override
  String get paHandballGeneral => 'piłka ręczna';

  @override
  String get paHandballGeneralDesc => 'ogólne';

  @override
  String get paHangGliding => 'lotnie';

  @override
  String get paHangGlidingDesc => 'ogólne';

  @override
  String get paHeadingBicycling => 'jazda na rowerze';

  @override
  String get paHeadingConditionalExercise => 'ćwiczenia kondycyjne';

  @override
  String get paHeadingDancing => 'taniec';

  @override
  String get paHeadingRunning => 'bieganie';

  @override
  String get paHeadingSports => 'sporty';

  @override
  String get paHeadingWalking => 'chodzenie';

  @override
  String get paHeadingWaterActivities => 'aktywności wodne';

  @override
  String get paHeadingWinterActivities => 'aktywności zimowe';

  @override
  String get paHighIntensityIntervalExercise =>
      'trening interwałowy o wysokiej intensywności';

  @override
  String get paHighIntensityIntervalExerciseDesc => 'umiarkowany wysiłek';

  @override
  String get paHighIntensityIntervalExerciseVigorous =>
      'trening interwałowy o wysokiej intensywności';

  @override
  String get paHighIntensityIntervalExerciseVigorousDesc =>
      'burpees, mountain climbers, przysiady z wyskokiem, Tabata, intensywny wysiłek';

  @override
  String get paHikingCrossCountry => 'wędrówka';

  @override
  String get paHikingCrossCountryDesc => 'cross country';

  @override
  String get paHockeyField => 'hokej na trawie';

  @override
  String get paHockeyFieldDesc => 'ogólne';

  @override
  String get paHorseRidingGeneral => 'jazda konna';

  @override
  String get paHorseRidingGeneralDesc => 'ogólne';

  @override
  String get paIceHockeyGeneral => 'hokej na lodzie';

  @override
  String get paIceHockeyGeneralDesc => 'ogólne';

  @override
  String get paIceSkatingGeneral => 'łyżwiarstwo';

  @override
  String get paIceSkatingGeneralDesc => 'ogólne';

  @override
  String get paJaiAlai => 'jai alai';

  @override
  String get paJaiAlaiDesc => 'ogólne';

  @override
  String get paJoggingGeneral => 'jogging';

  @override
  String get paJoggingGeneralDesc => 'ogólne';

  @override
  String get paJuggling => 'żonglerka';

  @override
  String get paJugglingDesc => 'ogólne';

  @override
  String get paKayakingModerate => 'kajaki';

  @override
  String get paKayakingModerateDesc => 'umiarkowany wysiłek';

  @override
  String get paKickball => 'kickball';

  @override
  String get paKickballDesc => 'ogólne';

  @override
  String get paLacrosse => 'lacrosse';

  @override
  String get paLacrosseDesc => 'ogólne';

  @override
  String get paLawnBowling => 'bowls';

  @override
  String get paLawnBowlingDesc => 'bocce ball, na zewnątrz';

  @override
  String get paMartialArtsModerate => 'sztuki walki';

  @override
  String get paMartialArtsModerateDesc =>
      'różne typy, umiarkowane tempo (np. judo, jujitsu, karate, kick boxing, tae kwan do, tai-bo, Muay Thai)';

  @override
  String get paMartialArtsSlower => 'sztuki walki';

  @override
  String get paMartialArtsSlowerDesc =>
      'różne typy, wolniejsze tempo, nowicjusze, trening';

  @override
  String get paMotoCross => 'motocross';

  @override
  String get paMotoCrossDesc =>
      'sporty motorowe terenowe, pojazd terenowy, ogólne';

  @override
  String get paMountainClimbing => 'wspinaczka';

  @override
  String get paMountainClimbingDesc => 'wspinaczka skałkowa lub górska';

  @override
  String get paNordicWalking => 'nordic walking';

  @override
  String get paOrienteering => 'bieg na orientację';

  @override
  String get paOrienteeringDesc => 'ogólne';

  @override
  String get paPaddleBoarding => 'paddle boarding';

  @override
  String get paPaddleBoardingDesc => 'stojące';

  @override
  String get paPaddleBoat => 'rower wodny';

  @override
  String get paPaddleBoatDesc => 'ogólne';

  @override
  String get paPaddleball => 'paddleball';

  @override
  String get paPaddleballDesc => 'rekreacyjne, ogólne';

  @override
  String get paPickleball => 'pickleball';

  @override
  String get paPilates => 'pilates';

  @override
  String get paPoloHorse => 'polo';

  @override
  String get paPoloHorseDesc => 'na koniu';

  @override
  String get paRacquetball => 'racquetball';

  @override
  String get paRacquetballDesc => 'ogólne';

  @override
  String get paResistanceTraining => 'trening siłowy';

  @override
  String get paResistanceTrainingDesc =>
      'podnoszenie ciężarów, wolne ciężary, nautilus lub uniwersalny';

  @override
  String get paResistanceTrainingVigorous => 'trening siłowy (intensywny)';

  @override
  String get paResistanceTrainingVigorousDesc =>
      'intensywny wysiłek, trójbój siłowy lub kulturystyka';

  @override
  String get paRodeoSportGeneralModerate => 'sporty rodeo';

  @override
  String get paRodeoSportGeneralModerateDesc => 'ogólne, umiarkowany wysiłek';

  @override
  String get paRollerbladingLight => 'rolki';

  @override
  String get paRollerbladingLightDesc => 'rolki inline';

  @override
  String get paRopeJumpingGeneral => 'skakanie na skakance';

  @override
  String get paRopeJumpingGeneralDesc =>
      'umiarkowane tempo, 100-120 skoków/min, ogólne, dwunożny skok, zwykły odbicie';

  @override
  String get paRopeSkippingGeneral => 'skakanie na skakance';

  @override
  String get paRopeSkippingGeneralDesc => 'ogólne';

  @override
  String get paRowingMachine => 'rowing machine';

  @override
  String get paRugbyCompetitive => 'rugby';

  @override
  String get paRugbyCompetitiveDesc => 'związek, drużynowe, zawodowe';

  @override
  String get paRugbyNonCompetitive => 'rugby';

  @override
  String get paRugbyNonCompetitiveDesc => 'touch, niezawodowe';

  @override
  String get paRunningGeneral => 'bieganie';

  @override
  String get paRunningGeneralDesc => 'ogólne';

  @override
  String get paSailingGeneral => 'żeglarstwo';

  @override
  String get paSailingGeneralDesc =>
      'żaglówka i deska, windsurfing, żeglowanie na lodzie, ogólne';

  @override
  String get paShuffleboard => 'shuffleboard';

  @override
  String get paShuffleboardDesc => 'ogólne';

  @override
  String get paSkateboardingGeneral => 'jazda na deskorolce';

  @override
  String get paSkateboardingGeneralDesc => 'ogólne, umiarkowany wysiłek';

  @override
  String get paSkatingRoller => 'jazda na wrotkach';

  @override
  String get paSkatingRollerDesc => 'ogólne';

  @override
  String get paSkiingGeneral => 'narciarstwo';

  @override
  String get paSkiingGeneralDesc => 'ogólne';

  @override
  String get paSkiingWaterWakeboarding => 'narty wodne';

  @override
  String get paSkiingWaterWakeboardingDesc => 'narty wodne lub wakeboarding';

  @override
  String get paSkydiving => 'spadochroniarstwo';

  @override
  String get paSkydivingDesc =>
      'skoki spadochronowe, base jumping, bungee jumping';

  @override
  String get paSnorkeling => 'nurkowanie z rurką';

  @override
  String get paSnorkelingDesc => 'ogólne';

  @override
  String get paSnowShovingModerate => 'odśnieżanie';

  @override
  String get paSnowShovingModerateDesc => 'ręcznie, umiarkowany wysiłek';

  @override
  String get paSnowshoeing => 'rakiety śnieżne';

  @override
  String get paSoccerGeneral => 'piłka nożna';

  @override
  String get paSoccerGeneralDesc => 'rekreacyjna, ogólne';

  @override
  String get paSoftballBaseballGeneral => 'softball / baseball';

  @override
  String get paSoftballBaseballGeneralDesc => 'szybki lub wolny rzut, ogólne';

  @override
  String get paSquashGeneral => 'squash';

  @override
  String get paSquashGeneralDesc => 'ogólne';

  @override
  String get paStairTreadmillErgometer => 'stair-treadmill ergometer';

  @override
  String get paStretching => 'stretching';

  @override
  String get paStretchingDesc => 'umiarkowane, ogólnie';

  @override
  String get paSurfing => 'surfing';

  @override
  String get paSurfingDesc => 'body lub deska, ogólne';

  @override
  String get paSwimmingGeneral => 'pływanie';

  @override
  String get paSwimmingGeneralDesc =>
      'utrzymywanie się na wodzie, umiarkowany wysiłek, ogólne';

  @override
  String get paTableTennisGeneral => 'tenis stołowy';

  @override
  String get paTableTennisGeneralDesc => 'tenis stołowy, ping pong';

  @override
  String get paTaiChiQiGongGeneral => 'tai chi, qi gong';

  @override
  String get paTaiChiQiGongGeneralDesc => 'ogólne';

  @override
  String get paTennisGeneral => 'tenis';

  @override
  String get paTennisGeneralDesc => 'ogólne';

  @override
  String get paTrackField1 => 'track and field (throws)';

  @override
  String get paTrackField1Desc =>
      '(np. pchnięcie kulą, rzut dyskiem, rzut młotem)';

  @override
  String get paTrackField2 => 'track and field (jumps and javelin)';

  @override
  String get paTrackField2Desc =>
      '(np. skok wzwyż, skok w dal, trójskok, rzut oszczepem, skok o tyczce)';

  @override
  String get paTrackField3 => 'track and field (hurdles)';

  @override
  String get paTrackField3Desc => '(np. bieg z przeszkodami, płotki)';

  @override
  String get paTrampolineLight => 'trampolina';

  @override
  String get paTrampolineLightDesc => 'rekreacyjna';

  @override
  String get paTreadmillRunning => 'bieganie na bieżni';

  @override
  String get paTreadmillRunningDesc => 'na bieżni, ogólnie';

  @override
  String get paUnicyclingGeneral => 'jazda na monocyklu';

  @override
  String get paUnicyclingGeneralDesc => 'ogólne';

  @override
  String get paVolleyballGeneral => 'siatkówka';

  @override
  String get paVolleyballGeneralDesc =>
      'niezawodowa, drużyna 6-9 osobowa, ogólne';

  @override
  String get paWalkingForPleasure => 'spacer';

  @override
  String get paWalkingForPleasureDesc => 'dla przyjemności';

  @override
  String get paWalkingTheDog => 'spacer z psem';

  @override
  String get paWalkingTheDogDesc => 'ogólne';

  @override
  String get paWallyball => 'wallyball';

  @override
  String get paWallyballDesc => 'ogólne';

  @override
  String get paWaterAerobics => 'ćwiczenia wodne';

  @override
  String get paWaterAerobicsDesc => 'aerobik wodny, kalistenika wodna';

  @override
  String get paWaterPolo => 'piłka wodna';

  @override
  String get paWaterPoloDesc => 'ogólne';

  @override
  String get paWaterVolleyball => 'siatkówka wodna';

  @override
  String get paWaterVolleyballDesc => 'ogólne';

  @override
  String get paWateraerobicsCalisthenics => 'aerobik wodny';

  @override
  String get paWateraerobicsCalisthenicsDesc =>
      'aerobik wodny, kalistenika wodna';

  @override
  String get paWrestling => 'zapasy';

  @override
  String get paWrestlingDesc => 'ogólne';

  @override
  String get paYoga => 'yoga';

  @override
  String get paYogaDesc => 'general, hatha';

  @override
  String get palActiveDescriptionLabel =>
      'Głównie stanie lub chodzenie w pracy oraz aktywne zajęcia w wolnym czasie';

  @override
  String get palActiveLabel => 'Aktywny';

  @override
  String get palLowActiveDescriptionLabel =>
      'np. praca siedząca lub stojąca oraz lekkie zajęcia w wolnym czasie';

  @override
  String get palLowLActiveLabel => 'Mało aktywny';

  @override
  String get palSedentaryDescriptionLabel =>
      'np. praca biurowa i głównie siedzące zajęcia w wolnym czasie';

  @override
  String get palSedentaryLabel => 'Siedzący';

  @override
  String get palVeryActiveDescriptionLabel =>
      'Głównie chodzenie, bieganie lub dźwiganie ciężarów w pracy oraz aktywne zajęcia w wolnym czasie';

  @override
  String get palVeryActiveLabel => 'Bardzo aktywny';

  @override
  String get pasteCodeHint => 'Wklej tutaj kod udostępnionego posiłku';

  @override
  String get pasteCodeLabel => 'Wklej kod';

  @override
  String get per100gmlLabel => 'Na 100g/ml';

  @override
  String get perServingLabel => 'Na porcję';

  @override
  String get phosphorusLabel => 'fosfor';

  @override
  String get polyunsaturatedFatLabel => 'tłuszcze wielonienasycone';

  @override
  String get potassiumLabel => 'potas';

  @override
  String get privacyPolicyLabel => 'Polityka prywatności';

  @override
  String get profileLabel => 'Profil';

  @override
  String get profileTargetWeightClearAction => 'Wyczyść';

  @override
  String get profileTargetWeightLabel => 'Docelowa waga';

  @override
  String get profileTargetWeightNotSetLabel => 'Nieustawiony';

  @override
  String get profileTargetWeightReached => 'Osiągnięto wagę docelową';

  @override
  String profileTargetWeightToGo(String value) {
    return '$value do celu';
  }

  @override
  String get profileWeightHistoryTitle => 'Historia wagi';

  @override
  String get proteinLabel => 'białko';

  @override
  String get proteinLabelShort => 'b';

  @override
  String get quantityLabel => 'Ilość';

  @override
  String quickAddAddedSnack(String mealType) {
    return 'Dodano do $mealType';
  }

  @override
  String get quickAddBottomSheetTitle => 'Szybkie dodawanie';

  @override
  String get quickAddCardLabel => 'Szybkie dodawanie';

  @override
  String get quickAddCarbsHint => 'Węglowodany (g, opcjonalnie)';

  @override
  String get quickAddDefaultName => 'Szybkie dodawanie';

  @override
  String get quickAddEnergyLabelKcal => 'Energia (kcal)';

  @override
  String get quickAddEnergyLabelKj => 'Energia (kJ)';

  @override
  String get quickAddFatHint => 'Tłuszcze (g, opcjonalnie)';

  @override
  String get quickAddProteinHint => 'Białko (g, opcjonalnie)';

  @override
  String get quickAddSubmitLabel => 'Dodaj';

  @override
  String get quickAddTitleHint => 'Tytuł';

  @override
  String get readLabel => 'Przeczytałem i akceptuję politykę prywatności.';

  @override
  String get recentlyAddedLabel => 'Ostatnie';

  @override
  String get recipeAddIngredientLabel => 'Dodaj składnik';

  @override
  String get recipeDeleteConfirmContent =>
      'Wcześniejsze wpisy w dzienniku z tego przepisu zostaną zachowane.';

  @override
  String get recipeDeleteConfirmTitle => 'Usunąć przepis?';

  @override
  String get recipeDescriptionLabel => 'Opis (opcjonalnie)';

  @override
  String get recipeImageLabel => 'Dodaj zdjęcie';

  @override
  String get recipeImagePickFromGallery => 'Wybierz z galerii';

  @override
  String get recipeImageRemove => 'Usuń zdjęcie';

  @override
  String get recipeImageReplace => 'Zmień zdjęcie';

  @override
  String get recipeImageTakePhoto => 'Zrób zdjęcie';

  @override
  String get recipeIngredientAmountLabel => 'Ilość';

  @override
  String recipeIngredientCountLabel(int count) {
    return '$count składnik(ów)';
  }

  @override
  String get recipeIngredientUnitLabel => 'Jednostka';

  @override
  String get recipeIngredientsLabel => 'Składniki';

  @override
  String get recipeInvalidTotalWeightLabel =>
      'Waga całkowita musi być większa od zera';

  @override
  String get recipeLogCtaLabel => 'Zarejestruj ten przepis';

  @override
  String get recipeNameLabel => 'Nazwa przepisu';

  @override
  String get recipeNameRequiredLabel => 'Przepis wymaga nazwy';

  @override
  String get recipeNeedsIngredientsLabel => 'Dodaj co najmniej jeden składnik';

  @override
  String get recipeNoIngredientsLabel => 'Brak składników';

  @override
  String get recipeNutritionPer100Label => 'Na 100 g';

  @override
  String get recipeNutritionPreviewLabel => 'Wartości odżywcze (suma)';

  @override
  String get recipeSaveErrorLabel => 'Nie udało się zapisać przepisu.';

  @override
  String get recipeSaveForLaterDescription =>
      'Włącz, aby zachować ten posiłek na liście zapisanych na później. Pozostaw wyłączone dla jednorazowego posiłku, którego już nie zjesz.';

  @override
  String get recipeSaveForLaterLabel => 'Zapisz na później';

  @override
  String get recipeSaveLabel => 'Zapisz przepis';

  @override
  String get recipeServingsCountHelper =>
      'Pozwala rejestrować ten przepis na porcje zamiast w gramach.';

  @override
  String get recipeServingsCountLabel => 'Porcje (opcjonalnie)';

  @override
  String get recipeTagsHelper =>
      'Oddzielone przecinkami, np. \"śniadanie, wegańskie\"';

  @override
  String get recipeTagsLabel => 'Tagi';

  @override
  String get recipeTotalWeightCalculatedHelper =>
      'Calculated from ingredients. Liquids approximated as 1 ml ≈ 1 g.';

  @override
  String get recipeTotalWeightManualHelper =>
      'Entered manually, so changing ingredients won\'t change it.';

  @override
  String get recipeTotalWeightLabel => 'Waga całkowita (g)';

  @override
  String get recipeTotalWeightUseIngredientTotalButton =>
      'Use ingredient total';

  @override
  String get recipesEmptyHint =>
      'Stwórz danie z kilku składników i używaj go jak każdego innego produktu.';

  @override
  String get recipesEmptyLabel => 'Brak przepisów';

  @override
  String get recipesFilterAllLabel => 'Wszystkie';

  @override
  String get recipesLabel => 'Przepisy';

  @override
  String get recipesLoadErrorLabel =>
      'Nie udało się załadować przepisów. Spróbuj ponownie później.';

  @override
  String get reportErrorDialogText => 'Czy chcesz zgłosić błąd deweloperowi?';

  @override
  String get retryLabel => 'Ponów';

  @override
  String get saturatedFatLabel => 'tłuszcze nasycone';

  @override
  String get scanProductLabel => 'Skanuj produkt';

  @override
  String get scannerManualEntryButton => 'Wpisz kod ręcznie';

  @override
  String get scannerManualEntryCancel => 'Anuluj';

  @override
  String get scannerManualEntryDialogTitle => 'Wprowadź kod kreskowy';

  @override
  String get scannerManualEntryFieldHint => 'Od 8 do 14 cyfr';

  @override
  String get scannerManualEntryInvalid =>
      'Ten kod kreskowy wygląda na nieprawidłowy. Sprawdź cyfry i spróbuj ponownie.';

  @override
  String get scannerManualEntrySubmit => 'Wyszukaj';

  @override
  String get searchDefaultLabel => 'Wprowadź słowo do wyszukania';

  @override
  String get searchFoodPage => 'Jedzenie';

  @override
  String get searchLabel => 'Szukaj';

  @override
  String get searchProductsPage => 'Produkty';

  @override
  String get searchResultsLabel => 'Wyniki wyszukiwania';

  @override
  String get selectGenderDialogLabel => 'Wybierz płeć';

  @override
  String get selectHeightDialogLabel => 'Wybierz wzrost';

  @override
  String get selectPalCategoryLabel => 'Wybierz poziom aktywności';

  @override
  String get selectWeightDialogLabel => 'Wybierz wagę';

  @override
  String selectionCountLabel(int count) {
    return 'Wybrano: $count';
  }

  @override
  String get sendCrashReports => 'Wysyłaj raporty o awariach';

  @override
  String get servingLabel => 'Porcja';

  @override
  String get servingSizeLabelImperial => 'Jedna porcja (oz/fl oz)';

  @override
  String get servingSizeLabelMetric => 'Jedna porcja';

  @override
  String get settingAboutLabel => 'O aplikacji';

  @override
  String get settingFeedbackLabel => 'Opinia';

  @override
  String get settingsCalciumGoalDescription =>
      'Dzienny cel wapnia w miligramach. Wartość referencyjna to 1000 mg.';

  @override
  String get settingsCalciumGoalLabel => 'Cel wapnia';

  @override
  String get settingsCaloriesTaperDescription =>
      'Stopniowo zmniejsza dzienny deficyt, aby ostatnie kilogramy nie wydawały się ścianą.';

  @override
  String get settingsCaloriesTaperLabel =>
      'Dostosuj cel kaloryczny w miarę zbliżania się do celu';

  @override
  String get settingsCustomMealsLabel => 'Własne posiłki';

  @override
  String get settingsDayStartDescription =>
      'Wybierz godzinę, o której zaczyna się Twój dzień. Posiłki i aktywności zarejestrowane przed tą godziną zaliczają się do poprzedniego dnia — przydatne przy pracy nocnej lub późnym jedzeniu.';

  @override
  String settingsDayStartHourLabel(int hour) {
    return '$hour:00';
  }

  @override
  String get settingsDayStartHoursPickerLabel => 'Godziny';

  @override
  String get settingsDayStartLabel => 'Dzień zaczyna się o';

  @override
  String get settingsDayStartMinutesPickerLabel => 'Minuty';

  @override
  String settingsDayStartTimeLabel(int hour, String minute) {
    return '$hour:$minute';
  }

  @override
  String get settingsDisclaimerLabel => 'Zastrzeżenie';

  @override
  String get settingsDistanceLabel => 'Odległość';

  @override
  String get settingsEnergyUnitLabel => 'Jednostka energii';

  @override
  String get settingsFibreGoalDescription =>
      'Dzienny cel błonnika w gramach. Wartość referencyjna to 30 g.';

  @override
  String get settingsFibreGoalLabel => 'Cel błonnika';

  @override
  String get settingsImperialLabel => 'Imperialny (lbs, ft, oz)';

  @override
  String get settingsKcalAdjustmentLabel => 'Dzienna korekta kcal';

  @override
  String get settingsKjAdjustmentLabel => 'Daily kJ adjustment';

  @override
  String get settingsKcalGoalInfoLabel => 'Jak obliczany jest twój cel';

  @override
  String get settingsIronGoalDescription =>
      'Dzienny cel żelaza w miligramach. Wartość domyślna zależy od płci (8 mg mężczyzna, 18 mg kobieta, 14 mg w pozostałych przypadkach).';

  @override
  String get settingsIronGoalLabel => 'Cel żelaza';

  @override
  String get settingsCategoryAbout => 'O aplikacji';

  @override
  String get settingsCategoryAppearance => 'Wygląd';

  @override
  String get settingsCategoryData => 'Dane';

  @override
  String get settingsCategoryDisplay => 'Wyświetlanie';

  @override
  String get settingsCategoryGoals => 'Cele i odżywianie';

  @override
  String get settingsCategoryUnits => 'Jednostki i energia';

  @override
  String get settingsLabel => 'Ustawienia';

  @override
  String get settingsLanguageLabel => 'Język';

  @override
  String get settingsMaterialYouTitle => 'Użyj kolorów systemu';

  @override
  String get settingsMaterialYouSubtitle =>
      'Dopasowuje aplikację do akcentu tapety w systemie Android 12 i nowszym.';

  @override
  String get settingsAccentColourTitle => 'Kolor akcentu';

  @override
  String get settingsAccentSubtitleMaterialYou => 'Material You';

  @override
  String get settingsAccentSubtitleCustom => 'Niestandardowy';

  @override
  String get settingsAccentSubtitleDefault => 'Domyślny';

  @override
  String get settingsAccentPresetsHeader => 'Wybierz kolor';

  @override
  String get settingsAccentCustomColour => 'Kolor niestandardowy…';

  @override
  String get settingsAccentCustomSubtitle =>
      'Otwórz suwak odcienia, aby wybrać precyzyjnie';

  @override
  String get settingsAccentHexLabel => 'Kod hex';

  @override
  String get settingsAccentHexInvalid =>
      'Ten kod hex nie wygląda dobrze — sześć znaków, 0-9 i A-F.';

  @override
  String get settingsAccentHueTitle => 'Kolor akcentu';

  @override
  String get settingsAccentHueDisabledHint =>
      'Wyłącz kolory systemowe, aby wybrać własny akcent.';

  @override
  String get settingsAccentHueReset => 'Zresetuj';

  @override
  String get settingsMacroSplitLabel => 'Podział makroskładników';

  @override
  String get settingsLicensesLabel => 'Licencje';

  @override
  String get settingsMagnesiumGoalDescription =>
      'Dzienny cel magnezu w miligramach. Wartość domyślna zależy od płci (400 mg mężczyzna, 310 mg kobieta, 355 mg w pozostałych przypadkach).';

  @override
  String get settingsMagnesiumGoalLabel => 'Cel magnezu';

  @override
  String get settingsMassLabel => 'Masa';

  @override
  String get settingsMetricLabel => 'Metryczny (kg, cm, ml)';

  @override
  String get settingsNotificationsLabel => 'Codzienne przypomnienie';

  @override
  String settingsNotificationsTimeLabel(String time) {
    return 'Czas przypomnienia: $time';
  }

  @override
  String get settingsNutrientGoalsHint =>
      'Osobiste cele dla każdego składnika odżywczego w panelu dziennym. Dziennik używa ich zamiast domyślnych wartości referencyjnych za każdym razem, gdy któryś ustawisz.';

  @override
  String get settingsNutrientGoalsLabel => 'Cele składników odżywczych';

  @override
  String get settingsNutrientsHelp =>
      'Wybierz, które składniki są widoczne w panelu dziennym. Ukryte możesz w każdej chwili włączyć ponownie.';

  @override
  String get settingsNutrientsLabel => 'Składniki odżywcze';

  @override
  String get settingsNutrientsSubtitle =>
      'Wybierz, które składniki pojawiają się w panelu dziennika';

  @override
  String get settingsPerMealKcalShareBreakfast => 'Śniadanie';

  @override
  String get settingsPerMealKcalShareDescription =>
      'Rozłóż dzienny cel kcal na śniadanie, obiad, kolację i przekąski. Udziały muszą sumować się do 100%.';

  @override
  String get settingsPerMealKcalShareDinner => 'Kolacja';

  @override
  String get settingsPerMealKcalShareLabel => 'Udział kcal na posiłek';

  @override
  String get settingsPerMealKcalShareLunch => 'Obiad';

  @override
  String get settingsPerMealKcalShareSnack => 'Przekąska';

  @override
  String get settingsPotassiumGoalDescription =>
      'Dzienny cel potasu w miligramach. Wartość referencyjna to 3500 mg.';

  @override
  String get settingsPotassiumGoalLabel => 'Cel potasu';

  @override
  String get settingsPrivacySettings => 'Ustawienia prywatności';

  @override
  String get settingsDemoPrivacyNote =>
      'Raporty awarii są niedostępne podczas przeglądania danych przykładowych. Najpierw skonfiguruj własny profil.';

  @override
  String get settingsReportErrorLabel => 'Zgłoś błąd';

  @override
  String get settingsSaturatedFatGoalDescription =>
      'Dzienny limit tłuszczów nasyconych w gramach. Wartość referencyjna to 20 g.';

  @override
  String get settingsSaturatedFatGoalLabel => 'Cel tłuszczów nasyconych';

  @override
  String get settingsShowActivityTracking => 'Pokaż śledzenie aktywności';

  @override
  String get settingsShowMealMacros => 'Pokaż makro posiłku';

  @override
  String get settingsShowMicronutrientsLabel => 'Pokaż mikroskładniki';

  @override
  String get settingsShowAiFeaturesLabel => 'Show AI Features';

  @override
  String get settingsShowAiFeaturesSubtitle =>
      'Snap meal and AI meal assistance. While off, nothing is sent to an AI model.';

  @override
  String get settingsDefaultToRawFoodUnitsLabel =>
      'Default to weight or volume, not servings';

  @override
  String get settingsDefaultToRawFoodUnitsSubtitle =>
      'When a food has a serving, log by weight or volume instead. You can still pick servings from the unit dropdown.';

  @override
  String get settingsSodiumGoalDescription =>
      'Dzienny limit sodu w miligramach. Wartość referencyjna to 2300 mg.';

  @override
  String get settingsSodiumGoalLabel => 'Cel sodu';

  @override
  String get settingsSourceCodeLabel => 'Kod źródłowy';

  @override
  String get settingsSourcesLabel => 'Źródła i odniesienia';

  @override
  String get settingsSugarsGoalDescription =>
      'Dzienny limit cukrów w gramach. Wartość referencyjna to 50 g.';

  @override
  String get settingsSugarsGoalLabel => 'Cel cukrów';

  @override
  String get settingsSystemLabel => 'System';

  @override
  String get settingsThemeDarkLabel => 'Ciemny';

  @override
  String get settingsThemeLabel => 'Motyw';

  @override
  String get settingsThemeLightLabel => 'Jasny';

  @override
  String get settingsThemeSystemDefaultLabel => 'Domyślny systemu';

  @override
  String get settingsUnitsLabel => 'Jednostki';

  @override
  String get settingsFoodUnitsLabel => 'Jednostki żywności';

  @override
  String get settingsHeightUnitsLabel => 'Jednostki wzrostu';

  @override
  String get settingsBodyWeightUnitLabel => 'Jednostka masy ciała';

  @override
  String get settingsFoodUnitsMetric => 'Metryczny (g, kg, ml, l)';

  @override
  String get settingsFoodUnitsImperial => 'Imperialny (lbs, oz, fl oz)';

  @override
  String get settingsHeightUnitsMetric => 'Metryczny (mm, cm, m)';

  @override
  String get settingsHeightUnitsImperial => 'Imperialny (ft, in)';

  @override
  String get settingsVitaminB12GoalDescription =>
      'Dzienny cel witaminy B12 w mikrogramach. Wartość referencyjna to 2,4 µg.';

  @override
  String get settingsVitaminB12GoalLabel => 'Cel witaminy B12';

  @override
  String get settingsVitaminDGoalDescription =>
      'Dzienny cel witaminy D w mikrogramach. Wartość referencyjna to 15 µg.';

  @override
  String get settingsVitaminDGoalLabel => 'Cel witaminy D';

  @override
  String get settingsVolumeLabel => 'Objętość';

  @override
  String get shareActivityLabel => 'Udostępnij trening';

  @override
  String get shareCodeErrorLabel =>
      'Couldn\'t share the code. Try again or copy it instead.';

  @override
  String get shareCodeLabel => 'Udostępnij kod';

  @override
  String get shareFoodLabel => 'Share food';

  @override
  String get shareMealLabel => 'Udostępnij posiłek';

  @override
  String get shareQrTooLargeLabel =>
      'This code is too large for a QR image. Copy or share the code as text instead.';

  @override
  String get shareQrUnavailableLabel =>
      'Couldn\'t create a QR image. Copy or share the code as text instead.';

  @override
  String get shareRecipeLabel => 'Udostępnij przepis';

  @override
  String get snackExample => 'np. jabłko, lody, czekolada ...';

  @override
  String get snackLabel => 'Przekąska';

  @override
  String get sodiumLabel => 'sód';

  @override
  String get sourcesActivityDescription =>
      'Kalorie spalone podczas aktywności są szacowane jako MET × masa ciała (kg) × czas trwania (godziny), na podstawie wartości z Adult Compendium of Physical Activities.';

  @override
  String get sourcesActivityTitle => 'Kalorie z aktywności (wartości MET)';

  @override
  String get sourcesBmiDescription =>
      'BMI oblicza się jako masę ciała (kg) podzieloną przez kwadrat wzrostu (m²). Kategorie zdrowotne (niedowaga, waga prawidłowa, nadwaga, otyłość I–III stopnia) są zgodne z klasyfikacją BMI dla osób dorosłych Światowej Organizacji Zdrowia.';

  @override
  String get sourcesBmiTitle => 'Wskaźnik masy ciała (BMI)';

  @override
  String get sourcesEnergyDescription =>
      'Dzienne cele kaloryczne, podstawowa przemiana materii oraz współczynniki aktywności fizycznej opierają się na równaniach Institute of Medicine. Źródło: Institute of Medicine (2005). Dietary Reference Intakes for Energy, Carbohydrate, Fiber, Fat, Fatty Acids, Cholesterol, Protein, and Amino Acids, rozdział 5 i tabela 5-5.';

  @override
  String get sourcesEnergyTitle =>
      'Zapotrzebowanie energetyczne (TDEE, BMR i poziom aktywności)';

  @override
  String get sourcesIconTooltip => 'Zobacz źródła';

  @override
  String get sourcesMacrosDescription =>
      'Domyślny podział 60% węglowodanów, 25% tłuszczu i 15% białka mieści się w zakresach spożycia rekomendowanych przez WHO. Możesz go zmienić w Ustawienia → Obliczenia. Źródło: WHO Technical Report Series 916 (2003), Diet, Nutrition and the Prevention of Chronic Diseases.';

  @override
  String get sourcesMacrosTitle => 'Rozkład makroskładników';

  @override
  String get sourcesNonBinaryDescription =>
      'Badania nad wydatkiem energetycznym historycznie korzystały wyłącznie z binarnych kategorii płci, dlatego nie istnieje jeden zwalidowany wzór TDEE dla osób niebinarnych. OpenNutriTracker oferuje więc w Ustawienia → Obliczenia wybór między uśrednioną referencją, referencją typową dla estrogenu oraz referencją typową dla testosteronu. Jeśli dokładna wartość jest dla ciebie naprawdę istotna, skonsultuj się z lekarzem znającym twój profil hormonalny.';

  @override
  String get sourcesNutrientReferenceTitle =>
      'Wartości referencyjne składników odżywczych';

  @override
  String get sourcesNutrientReferenceDescription =>
      'Dzienne wartości referencyjne pokazywane w panelu składników odżywczych w dzienniku pochodzą z podsumowania Dietary Reference Intakes Institute of Medicine, obejmującego cele dla poszczególnych składników u osób dorosłych.';

  @override
  String get sourcesNonBinaryTitle =>
      'Obliczanie kalorii dla osób niebinarnych';

  @override
  String get sourcesOpenSourceLabel => 'Otwórz źródło';

  @override
  String get sourcesScreenIntro =>
      'OpenNutriTracker stosuje dla każdego obliczenia uznane, recenzowane metody. Poniższe odnośniki prowadzą do oryginalnych źródeł, dzięki czemu możesz samodzielnie zweryfikować dowolną wartość.';

  @override
  String get sugarLabel => 'cukier';

  @override
  String get suggestedLabel => 'Sugerowane';

  @override
  String get suppliedLabel => 'dostarczone';

  @override
  String get transFatLabel => 'tłuszcze trans';

  @override
  String get unitLabel => 'Jednostka';

  @override
  String get vitaminALabel => 'witamina A';

  @override
  String get vitaminB12Label => 'witamina B12';

  @override
  String get vitaminB6Label => 'witamina B6';

  @override
  String get vitaminCLabel => 'witamina C';

  @override
  String get vitaminDLabel => 'witamina D';

  @override
  String get warningLabel => 'Ostrzeżenie';

  @override
  String weeklyWeightGoalKgPerWeek(String rate) {
    return '$rate kg/tydzień';
  }

  @override
  String get weeklyWeightGoalLabel => 'Tygodniowe tempo';

  @override
  String weeklyWeightGoalLbsPerWeek(String rate) {
    return '$rate lbs/tydzień';
  }

  @override
  String get weeklyWeightGoalNoneLabel => 'Nie ustawiono';

  @override
  String get weightHistoryAddEntry => 'Dodaj wpis';

  @override
  String get weightHistoryChartEmptyState =>
      'Zapisz wagę z co najmniej dwóch dni, aby zobaczyć trend.';

  @override
  String get weightHistoryDateLabel => 'Data';

  @override
  String get weightHistoryNoEntries =>
      'Brak zapisów wagi. Dodaj pierwszy, aby śledzić zmiany.';

  @override
  String get weightHistoryNoteLabel => 'Notatka (opcjonalna)';

  @override
  String get weightHistoryWeightLabel => 'Waga';

  @override
  String get weightLabel => 'Waga';

  @override
  String yearsLabel(int age) {
    return '$age lat';
  }

  @override
  String logWaterAmountLabel(int amount) {
    return 'Dodaj $amount ml';
  }

  @override
  String logWaterAmountLabelFlOz(int amount) {
    return 'Add $amount fl.oz';
  }

  @override
  String get logWaterDialogTitle => 'Zapisz wypitą wodę';

  @override
  String get logWaterNothingToUndoLabel => 'Nic do cofnięcia';

  @override
  String get logWaterUndoLabel => 'Cofnij ostatni';

  @override
  String get mlLabel => 'ml';

  @override
  String get settingsWaterGoalDescription =>
      'Używane przez wskaźnik wody na ekranie głównym.';

  @override
  String get settingsWaterGoalLabel => 'Dzienny cel wody';

  @override
  String waterChipLabel(int current, int goal) {
    return '$current / $goal ml';
  }

  @override
  String waterChipLabelFlOz(int current, int goal) {
    return '$current / $goal fl.oz';
  }

  @override
  String get zincLabel => 'cynk';

  @override
  String get profileFastingEntry => 'Minutnik postu';

  @override
  String get fastingTitle => 'Minutnik postu';

  @override
  String get fastingSubtitle =>
      'Prosty minutnik do śledzenia czasu między posiłkami. Bez serii, bez celów, tylko zegar.';

  @override
  String get fastingWarningTitle => 'Zanim zaczniesz';

  @override
  String get fastingWarningBody =>
      'Śledzenie czasu postu jednym pomaga, a innym może szkodzić, szczególnie osobom z historią zaburzeń odżywiania. Jeśli to o tobie, zadbaj najpierw o siebie. Wsparcie oferują BEAT (UK) i NEDA (US).';

  @override
  String get fastingWarningDecline => 'To nie dla mnie';

  @override
  String get fastingWarningAccept => 'Rozumiem, włącz minutnik';

  @override
  String get fastingPresetCustom => 'Własny';

  @override
  String get fastingStart => 'Uruchom minutnik';

  @override
  String get fastingCancel => 'Zakończ post';

  @override
  String get fastingCancelConfirmTitle => 'Zakończyć post teraz?';

  @override
  String get fastingCancelConfirmBody => 'Bieżąca sesja zostanie zamknięta.';

  @override
  String get fastingComplete => 'Sesja zakończona';

  @override
  String get fastingLinkBeat => 'BEAT (UK)';

  @override
  String get fastingLinkNeda => 'NEDA (US)';

  @override
  String get fastingElapsedLabel => 'Upłynęło';

  @override
  String fastingRemainingValue(String value) {
    return 'Pozostało $value';
  }

  @override
  String fastingTargetValue(String value) {
    return 'Cel: $value';
  }

  @override
  String get hoursLabel => 'godziny';

  @override
  String get dialogCloseLabel => 'Zamknij';

  @override
  String get customMealsRowMoreTooltip => 'Więcej akcji';

  @override
  String get customMealsMergeAction => 'Połącz z innym własnym produktem';

  @override
  String get customMealsMergePickerTitle =>
      'Wybierz własny produkt do połączenia';

  @override
  String get customMealsMergeChooseSurvivorTitle => 'Który zostaje?';

  @override
  String get customMealsMergeContinueAction => 'Kontynuuj';

  @override
  String get customMealsMergeConfirmTitle => 'Połączyć własne produkty?';

  @override
  String customMealsMergeConfirmContent(String loser, String winner) {
    return 'Spowoduje to zastąpienie wszystkich wpisów zarejestrowanych z $loser, tak by pokazywały $winner, oraz usunie $loser z Twoich własnych produktów. Tej operacji nie można cofnąć.';
  }

  @override
  String get customMealsMergeConfirmAction => 'Połącz';

  @override
  String customMealsMergeSuccessSnackbarOne(String winner) {
    return 'Połączono — $winner ma teraz 1 wpis.';
  }

  @override
  String customMealsMergeSuccessSnackbarOther(int count, String winner) {
    return 'Połączono — $winner ma teraz $count wpisów.';
  }

  @override
  String fastingHomeChipBody(String remaining) {
    return 'Post · pozostało $remaining';
  }

  @override
  String get fastingNotificationChannelName => 'Minutnik postu';

  @override
  String get fastingNotificationChannelDescription =>
      'Jednorazowe powiadomienia, gdy post osiągnie swój cel.';

  @override
  String get fastingNotificationCompleteTitle => 'Sesja postu zakończona';

  @override
  String get fastingNotificationCompleteBody =>
      'Czas docelowy został osiągnięty.';

  @override
  String get profileImageLabel => 'Dodaj zdjęcie';

  @override
  String get profileImageReplace => 'Zmień zdjęcie';

  @override
  String get profileImageRemove => 'Usuń zdjęcie';

  @override
  String get switchProfileLabel => 'Przełącz profil';

  @override
  String get addProfileLabel => 'Dodaj profil';

  @override
  String get manageProfilesLabel => 'Zarządzaj profilami';

  @override
  String get editProfileTitle => 'Edytuj profil';

  @override
  String get profileNameLabel => 'Imię';

  @override
  String get profileNameHint => 'Nazwa profilu';

  @override
  String get defaultProfileName => 'Profil 1';

  @override
  String get profileActiveLabel => 'Aktywny';

  @override
  String get deleteProfileConfirmTitle => 'Usunąć profil?';

  @override
  String get deleteProfileConfirmContent =>
      'Spowoduje to trwałe usunięcie profilu i wszystkich jego danych. Tej operacji nie można cofnąć.';

  @override
  String get copyToProfileLabel => 'Kopiuj do profilu';

  @override
  String get copiedToProfileSnackbar => 'Posiłek skopiowany do profilu';

  @override
  String get copyActionLabel => 'Kopiuj';

  @override
  String get quickAddActivityTitleLabel => 'Szybkie dodawanie aktywności';

  @override
  String get quickAddActivityDurationLabel => 'Czas trwania (min, opcjonalnie)';

  @override
  String get quickAddActivityEnergyLabelKcal => 'Spalona energia (kcal)';

  @override
  String get quickAddActivityEnergyLabelKj => 'Spalona energia (kJ)';

  @override
  String get quickAddActivityAddedSnack => 'Dodano aktywność';

  @override
  String get quickAddActivityNameLabel => 'Nazwa (opcjonalnie)';

  @override
  String get scannerLockOrientationTooltip => 'Zablokuj w pionie';

  @override
  String get scannerUnlockOrientationTooltip => 'Zezwól na obrót';

  @override
  String get bulkAddTitle => 'Dodaj kilka pozycji';

  @override
  String get bulkAddInputHint => '2 jajka, 100g tost, czarna kawa';

  @override
  String get bulkAddParseLabel => 'Znajdź produkty';

  @override
  String get voiceInputStartTooltip => 'Speak your meal';

  @override
  String get voiceInputStopTooltip => 'Stop listening';

  @override
  String voiceInputLanguageTooltip(String language) {
    return 'Dictation language: $language. Tap to switch.';
  }

  @override
  String get voiceInputPermissionDenied =>
      'Allow microphone and speech recognition access to dictate a meal.';

  @override
  String get voiceInputUnavailable =>
      'Speech recognition is not available on this device.';

  @override
  String bulkAddSubmitLabel(int count) {
    return 'Zapisz $count pozycji';
  }

  @override
  String get bulkAddNoMatchLabel => 'Brak dopasowania dla tej pozycji';

  @override
  String get bulkAddUncertainLabel => 'Sprawdź dopasowanie';

  @override
  String get bulkAddSkipLabel => 'Pomiń';

  @override
  String get bulkAddIncludeLabel => 'Uwzględnij';

  @override
  String get bulkAddChooseFoodLabel => 'Wybierz inny produkt';

  @override
  String get bulkAddNothingToLogLabel => 'Nie ma jeszcze nic do zapisania';

  @override
  String get bulkAddSearchFailedLabel => 'Nie udało się wyszukać produktów';

  @override
  String get bulkAddCheckAmountLabel => 'Sprawdź jednostkę tej ilości';

  @override
  String get bulkAddDefaultAmountLabel => 'Nie podano ilości';

  @override
  String bulkAddErrorInvalidName(int number) {
    return 'Pozycja $number: nieprawidłowa nazwa produktu';
  }

  @override
  String bulkAddErrorQuantityTooSmall(int number) {
    return 'Pozycja $number: ilość musi być większa niż 0';
  }

  @override
  String bulkAddErrorQuantityTooLarge(int number, int bound) {
    return 'Pozycja $number: ilość nie może przekraczać $bound';
  }

  @override
  String get bulkAddRowQuantityInvalid =>
      'Wpisz liczbę z maksymalnie dwoma miejscami po przecinku';

  @override
  String get bulkAddRowQuantityTooSmall => 'Ilość musi być większa niż 0';

  @override
  String bulkAddRowQuantityTooLarge(int bound) {
    return 'Ilość nie może przekraczać $bound';
  }

  @override
  String get settingsAiAssistLabel => 'Wsparcie AI';

  @override
  String get settingsAiAssistNotConfiguredLabel =>
      'Wyłączone — brak zapisanego klucza';

  @override
  String get settingsAiAssistOnLabel => 'Włączone';

  @override
  String get settingsAiAssistPausedLabel => 'Wstrzymane — klucz zapisany';

  @override
  String get settingsAiAssistEnabledLabel => 'Używaj wsparcia AI';

  @override
  String get aiAssistExperimentalLabel => 'Eksperymentalne';

  @override
  String get aiAssistExperimentalNote =>
      'Ta funkcja może się zmienić lub zostać usunięta, a oferta dostawców i modeli może się zmienić wraz z nią.';

  @override
  String get aiConsentTitle => 'Zanim to włączysz';

  @override
  String get bulkAddModelHintLabel => 'Model może to za ciebie odczytać';

  @override
  String get bulkAddModelHintKeyLabel => 'Z własnym kluczem API';

  @override
  String get aiConsentChangeProviderNote =>
      'Dostawcę możesz zmienić później. Warunki każdego dostawcy znajdziesz w ustawieniach, a nic z tego, co wpiszesz lub sfotografujesz, nie jest wysyłane, dopóki nie użyjesz funkcji.';

  @override
  String get aiConsentOwnServerCheckNote =>
      'Po zapisaniu adresu twojego serwera aplikacja pyta go też, jakie modele oferuje, i przeprowadza jedno sprawdzenie konfiguracji — wysyła przy tym zawsze tę samą przykładową linijkę tekstu i nasze przykładowe zdjęcie, nigdy nic twojego.';

  @override
  String get aiConsentAgreeLabel => 'ROZUMIEM';

  @override
  String get aiAssistDisclosureCommon =>
      'Twój dziennik i twój profil nigdy nie są wysyłane. Wartości odżywcze zawsze pochodzą z baz danych produktów, nigdy od modelu. Klucz jest przechowywany tylko na tym urządzeniu: OpenNutriTracker nigdy go nie widzi i nie płaci za jego użycie.';

  @override
  String get aiAssistDisclosureAnthropic =>
      'Po zapisaniu klucza tekst wpisywany na ekranie dodawania wielu pozycji — i każde zdjęcie, które tam odczytasz — jest wysyłany do Anthropic. Zdjęcia są wysyłane tylko na potrzeby tego jednego żądania i nigdy nie są zapisywane.';

  @override
  String get aiAssistDisclosureOpenRouter =>
      'Po zapisaniu klucza tekst wpisywany na ekranie dodawania wielu pozycji — i każde zdjęcie, które tam odczytasz — jest wysyłany do OpenRouter, który przekazuje go dostawcy obsługującemu wybrany model. Przy każdym żądaniu OpenRouter przekazuje temu dostawcy również identyfikator konta i nie można tego wyłączyć. Twoje treści nie są przechowywane dłużej, niż wymaga tego przekierowanie żądania, z wyjątkiem tego, co jest niezbędne do wykrywania nadużyć, bezpieczeństwa, rozliczeń lub spełnienia wymogów prawa. Dostawca obsługujący Twój model przechowuje otrzymane dane zgodnie z własną polityką.';

  @override
  String get aiAssistDisclosureOpenAI =>
      'Po zapisaniu klucza tekst wpisywany na ekranie dodawania wielu pozycji — i każde zdjęcie, które tam odczytasz — jest wysyłany do OpenAI. OpenAI przechowuje przesłane treści do 30 dni w celu wykrywania nadużyć, a dłużej, jeśli wymaga tego prawo lub jest to racjonalnie niezbędne do ochrony jej usług albo osób trzecich przed szkodą.';

  @override
  String get aiAssistProviderOwnServerLabel => 'Twój własny serwer';

  @override
  String get aiAssistEndpointFieldLabel => 'Adres serwera';

  @override
  String get aiAssistModelFieldLabel => 'Nazwa modelu';

  @override
  String aiAssistDisclosureOwnServerSecure(String host) {
    return 'Po zapisaniu adresu tekst wpisywany na ekranie dodawania wielu pozycji oraz każde zdjęcie, które każesz tam odczytać, jest wysyłany do $host — serwera, który sam prowadzisz. Nie otrzymuje go żadna strona trzecia, a projekt nie ma relacji z tą maszyną i nie może niczego obiecać co do tego, co ona przechowuje. Połączenie jest szyfrowane.';
  }

  @override
  String aiAssistDisclosureOwnServerPlaintext(String host) {
    return 'Po zapisaniu adresu tekst wpisywany na ekranie dodawania wielu pozycji oraz każde zdjęcie, które każesz tam odczytać, jest wysyłany do $host — serwera, który sam prowadzisz. Nie otrzymuje go żadna strona trzecia, a projekt nie ma relacji z tą maszyną i nie może niczego obiecać co do tego, co ona przechowuje. Ten adres to zwykły HTTP, więc połączenie nie jest szyfrowane: wszystko w sieci między tym telefonem a tym serwerem może odczytać to, co jest wysyłane.';
  }

  @override
  String aiAssistDisclosureOwnServerGemini(String host) {
    return 'With an address saved, the text you type on the multi-item add screen, and any photo you choose to read there, is sent to Google\'s Gemini API at $host. This is not a server you run: Google receives it, and the project has no relationship with Google. On unpaid Gemini API use, Google may use what you send to improve its products and machine learning, and human reviewers may read it. On paid use, and on all use in the EEA, Switzerland and the UK, Google does not use it to improve its products, but logs it for a limited time to detect misuse.';
  }

  @override
  String get aiAssistEndpointInvalidLabel =>
      'Podaj adres zaczynający się od http:// lub https://';

  @override
  String get aiAssistModelRequiredLabel =>
      'Podaj nazwę modelu, którego ma użyć ten serwer.';

  @override
  String get aiAssistEndpointPublicPlaintextLabel =>
      'Ten adres jest publiczny i nieszyfrowany, więc żądania do niego są odrzucane. Użyj https albo adresu prywatnego.';

  @override
  String get aiAssistProbeSectionLabel => 'Sprawdzenie konfiguracji';

  @override
  String aiAssistProbeRunningLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minuty',
      many: '$minutes minut',
      few: '$minutes minut',
      one: 'minuty',
    );
    return 'Trwa sprawdzanie serwera. Oba sprawdzenia działają jedno po drugim, więc może to zająć do $_temp0 – możesz to zamknąć, odpowiedź będzie tu, gdy wrócisz.';
  }

  @override
  String get aiAssistProbeCheckLabel => 'Sprawdź serwer';

  @override
  String get aiAssistProbeTextLabel => 'Tekst posiłku';

  @override
  String get aiAssistProbePhotoLabel => 'Zdjęcia';

  @override
  String get aiAssistProbePassedLabel =>
      'Sprawdzono – ten serwer zwrócił pozycje.';

  @override
  String get aiAssistProbeUnknownLabel => 'Jeszcze nie sprawdzono.';

  @override
  String get aiAssistProbeNoAnswerLabel =>
      'Sprawdzono – nie przyszła żadna odpowiedź, więc nie udało się niczego ustalić o tym serwerze. Spróbuj ponownie, gdy będzie włączony i osiągalny.';

  @override
  String get aiAssistProbeTextFailedLabel =>
      'Sprawdzono – ten model nie zwrócił żadnych pozycji. Wpisane posiłki nadal czyta parser offline i możesz mimo to spróbować.';

  @override
  String get aiAssistProbePhotoFailedLabel =>
      'Sprawdzono – ten model nie zwrócił żadnych pozycji dla zdjęcia, więc odczyt zdjęć nie jest oferowany dla tego serwera.';

  @override
  String get aiAssistLoadModelsLabel => 'Wczytaj modele';

  @override
  String get aiAssistPickModelLabel => 'Wybierz model';

  @override
  String aiAssistModelsUnreachableLabel(String host) {
    return 'Nie udało się połączyć z $host. Serwer może spać, być w innej sieci albo za wyłączonym VPN-em — wpisz zamiast tego nazwę modelu.';
  }

  @override
  String aiAssistModelsEmptyLabel(String host) {
    return '$host odpowiedział i nie podaje żadnych modeli. Wpisz nazwę modelu.';
  }

  @override
  String aiAssistModelsRejectedLabel(String host) {
    return '$host odpowiedział, ale nie listą modeli. Sprawdź adres albo wpisz nazwę modelu.';
  }

  @override
  String get aiAssistModelsInsecureLabel =>
      'Nic nie zostało wysłane: ten adres jest publiczny i nieszyfrowany. Użyj https albo wpisz nazwę modelu.';

  @override
  String get aiAssistProviderLabel => 'Dostawca';

  @override
  String get aiAssistModelLabel => 'Model';

  @override
  String aiAssistServedByLabel(String provider) {
    return 'Obsługiwane przez $provider';
  }

  @override
  String get aiAssistModelRecommendedLabel => 'Zalecane';

  @override
  String get aiAssistModelCheaperLabel =>
      'Tańszy, ale słabszy przy zdjęciach niskiej jakości';

  @override
  String get aiAssistModelMoreItemsLabel =>
      'Wypisuje więcej pozycji ze zdjęcia';

  @override
  String get aiAssistModelCheapestLabel => 'Najtańszy na tej liście';

  @override
  String get aiAssistModelCheaperThanRecommendedLabel =>
      'Cheaper than the recommended model';

  @override
  String get aiAssistNoKeyForProviderLabel =>
      'Brak zapisanego klucza dla tego dostawcy.';

  @override
  String aiAssistKeyFieldLabel(String provider) {
    return 'Klucz API $provider';
  }

  @override
  String get aiAssistKeySavedLabel => 'Klucz zapisany';

  @override
  String get aiAssistRemoveKeyLabel => 'Usuń klucz';

  @override
  String get bulkAddReadByModelLabel =>
      'Odczytane przez AI — sprawdź każdy wiersz';

  @override
  String get bulkAddModelKeyRejectedLabel =>
      'SI nie zadziałała: Twój klucz API został odrzucony.';

  @override
  String get bulkAddModelUnsupportedLabel =>
      'SI nie zadziałała: nie można użyć wybranego modelu.';

  @override
  String get bulkAddModelNoCreditLabel =>
      'Nie uruchomiono AI: na koncie u dostawcy brakuje środków.';

  @override
  String get bulkAddModelInsecureServerLabel =>
      'Nie uruchomiono AI: adres jest publiczny i nieszyfrowany.';

  @override
  String get bulkAddModelTimedOutLabel =>
      'Nie uruchomiono AI: twój serwer nie odpowiedział na czas.';

  @override
  String bulkAddWaitElapsedLabel(int seconds) {
    return 'Oczekiwanie na Twój serwer · $seconds s';
  }

  @override
  String get bulkAddWaitModelLoadingLabel =>
      'Twój serwer prawdopodobnie ładuje właśnie swój model. Pierwsze zapytanie po dłuższej przerwie może potrwać minutę lub dwie – to normalne.';

  @override
  String get bulkAddWaitCancelLabel => 'Anuluj';

  @override
  String get bulkAddPhotoLabel => 'Odczytaj zdjęcie';

  @override
  String get bulkAddPhotoDisclosureCommon =>
      'OpenNutriTracker nie zachowuje własnej kopii, a zdjęcie nigdy nie trafia do Twoich eksportów.';

  @override
  String get bulkAddPhotoDisclosureAnthropic =>
      'Zdjęcie jest wysyłane do Anthropic w celu rozpoznania produktów na nim.';

  @override
  String bulkAddPhotoDisclosureOpenRouter(String provider) {
    return 'Zdjęcie jest wysyłane do OpenRouter, który przekazuje je do $provider w celu rozpoznania produktów na nim.';
  }

  @override
  String get bulkAddPhotoDisclosureOpenAI =>
      'Zdjęcie jest wysyłane do OpenAI w celu rozpoznania produktów na nim. OpenAI przechowuje je do 30 dni w celu wykrywania nadużyć, a dłużej, jeśli wymaga tego prawo lub jest to racjonalnie niezbędne do ochrony jej usług albo osób trzecich przed szkodą.';

  @override
  String bulkAddPhotoDisclosureOwnServer(String host) {
    return 'Zdjęcie jest wysyłane na adres $host w celu rozpoznania produktów na nim.';
  }

  @override
  String get bulkAddReadFromPhotoLabel =>
      'Odczytane ze zdjęcia — sprawdź każdy produkt i ilość';

  @override
  String get bulkAddPhotoUnavailableLabel =>
      'Włącz asystenta AI dla posiłków w ustawieniach, aby odczytywać zdjęcia';

  @override
  String get bulkAddPhotoKeyRejectedLabel =>
      'Twój klucz API został odrzucony. Sprawdź go w ustawieniach.';

  @override
  String get bulkAddPhotoCameraFailedLabel =>
      'Nie udało się otworzyć aparatu. Sprawdź uprawnienia aparatu i spróbuj ponownie.';

  @override
  String get bulkAddPhotoFailedLabel =>
      'Nie udało się odczytać zdjęcia. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get bulkAddPhotoUnreadableLabel =>
      'Nie można użyć tego obrazu. Spróbuj innego zdjęcia.';

  @override
  String get bulkAddPhotoUnsupportedLabel =>
      'Ten model nie odczytuje zdjęć. Wybierz inny w ustawieniach lub wpisz pozycje ręcznie.';

  @override
  String get bulkAddPhotoNoCreditLabel =>
      'Nie udało się opłacić tego żądania: na koncie u dostawcy brakuje środków. Doładuj je u dostawcy albo wpisz pozycje ręcznie.';

  @override
  String get bulkAddPhotoNoFoodLabel =>
      'Nie rozpoznano żadnych produktów na tym zdjęciu. Spróbuj innego zdjęcia lub wpisz pozycje ręcznie.';

  @override
  String get addMealSnapMealLabel => 'Snap meal';

  @override
  String get addMealDescribeLabel => 'Describe';

  @override
  String get bulkAddReviewTitle => 'Review items';

  @override
  String get bulkAddUpdateMatchesLabel => 'Update matches';

  @override
  String get bulkAddYourPhotoLabel => 'Your photo';

  @override
  String get bulkAddRetakeLabel => 'Retake';

  @override
  String get addToListLabel => 'Add to list';

  @override
  String bulkAddToListLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count items',
      one: 'Add 1 item',
    );
    return '$_temp0';
  }

  @override
  String logTrayTitle(int count) {
    return 'To log · $count';
  }

  @override
  String get logTrayRemoveLabel => 'Remove from list';

  @override
  String get logTrayAddedLabel => 'Added to list';

  @override
  String get logTrayLogFailedLabel => 'Couldn\'t log these items. Try again.';

  @override
  String get settingsHealthSyncSubtitle => 'Importuj treningi';

  @override
  String healthSyncAutoImportLabel(String platform) {
    return 'Automatycznie importuj treningi z $platform';
  }

  @override
  String get healthSyncKcalMultiplierLabel => 'Zaliczanie kalorii z treningu';

  @override
  String get healthSyncKcalMultiplierSubtitle =>
      'Organizm zwykle kompensuje wysiłek, spalając mniej kalorii przez resztę dnia. Wartość 100% zalicza każdą kalorię z treningu do dziennego celu.';

  @override
  String healthSyncKcalMultiplierValueLabel(int percent) {
    return '$percent%';
  }

  @override
  String healthSyncSuggestedLabel(int percent) {
    return 'Sugerowane dla Ciebie: $percent%';
  }

  @override
  String get healthSyncImportNowLabel => 'Importuj teraz';

  @override
  String healthSyncLastImportLabel(String time) {
    return 'Ostatni import: $time';
  }

  @override
  String get healthSyncNeverImportedLabel =>
      'Nie zaimportowano jeszcze żadnych treningów';

  @override
  String healthSyncImportedCountLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zaimportowano $count treningu',
      many: 'Zaimportowano $count treningów',
      few: 'Zaimportowano $count treningi',
      one: 'Zaimportowano 1 trening',
      zero: 'Brak nowych treningów',
    );
    return '$_temp0';
  }

  @override
  String healthSyncPermissionDeniedLabel(String platform) {
    return 'Nie przyznano dostępu do $platform. Zezwól aplikacji OpenNutriTracker na odczyt treningów, aby je zaimportować.';
  }

  @override
  String healthSyncDisclosureTitle(String platform) {
    return 'Zaimportować treningi z $platform?';
  }

  @override
  String healthSyncDisclosureBody(String platform) {
    return 'OpenNutriTracker odczyta twoje zakończone treningi z $platform — ich rodzaj, kiedy się odbyły, jak długo trwały i podawaną energię.\n\nTreningi trafiają do dziennika jako aktywności, które możesz edytować lub usunąć, a podawana energia zwiększa cel kaloryczny tego dnia o wybraną przez ciebie część.';
  }

  @override
  String healthSyncDisclosureBodyFatAddendum(String platform) {
    return 'OpenNutriTracker odczyta też ostatnio zapisany poziom tkanki tłuszczowej z $platform. Odczyt tkanki tłuszczowej służy do zaproponowania tej części.';
  }

  @override
  String healthSyncDisclosureFooter(String platform) {
    return 'Nic nie jest zapisywane z powrotem do $platform i nic nie jest nigdzie wysyłane — wszystko zostaje na tym urządzeniu.\n\nMożesz to wyłączyć w dowolnej chwili; wtedy nic więcej nie jest odczytywane.';
  }

  @override
  String get healthSyncDisclosureContinueAction => 'Dalej';

  @override
  String get healthSyncUnavailableLabel =>
      'Dane zdrowotne nie są dostępne na tym urządzeniu. Import treningów wymaga Health Connect na Androidzie lub Apple Health na iOS.';

  @override
  String get sourcesEnergyCompensationTitle => 'Zaliczanie kalorii z treningu';

  @override
  String get sourcesEnergyCompensationDescription =>
      'Zaimportowane treningi są zaliczane z mniejszą energią, niż raportuje urządzenie. Ludzie kompensują wysiłek, spalając mniej kalorii przez resztę dnia — średnio około 28%, a przy wyższej zawartości tkanki tłuszczowej więcej. Sugerowana wartość pochodzi z tych badań i możesz ją zmienić w Ustawieniach → Synchronizacja zdrowia. Sama energia pochodzi z aplikacji lub urządzenia, które zarejestrowało trening, i nie jest obliczana wzorem MET w aplikacji.';

  @override
  String get settingsSupportLabel => 'Support OpenNutriTracker';

  @override
  String get settingsSupportSubtitle => 'Tip, translate, code, rate';

  @override
  String get supportHeader =>
      'OpenNutriTracker is free, ad-free and open source, built by volunteers. If it helps you, here are a few ways to help it back.';

  @override
  String get supportGroupSpreadWord => 'Spread the word';

  @override
  String get supportGroupSkills => 'Give your skills';

  @override
  String get supportGroupMoney => 'Give money';

  @override
  String get supportRateTitle => 'Rate the app';

  @override
  String get supportRateSubtitle =>
      'A rating helps others find OpenNutriTracker.';

  @override
  String get supportShareTitle => 'Share with a friend';

  @override
  String get supportShareSubtitle => 'Send a link through any app.';

  @override
  String get supportStarTitle => 'Star on GitHub';

  @override
  String get supportStarSubtitle =>
      'Show the project some love where developers look.';

  @override
  String get supportTranslateTitle => 'Help translate';

  @override
  String get supportTranslateSubtitle =>
      'Translate in your browser on Weblate. No coding needed.';

  @override
  String get supportReportTitle => 'Report a bug or idea';

  @override
  String get supportReportSubtitle =>
      'Open an issue on GitHub. Others can see and vote on it.';

  @override
  String get supportCodeTitle => 'Contribute code';

  @override
  String get supportCodeSubtitle =>
      'Flutter and Dart. Start with the contributing guide.';

  @override
  String get supportTipTitle => 'Leave a tip';

  @override
  String get supportTipSubtitle =>
      'A one-time tip through the store. Unlocks nothing — it just helps.';

  @override
  String get supportTipSmall => 'Small tip';

  @override
  String get supportTipMedium => 'Medium tip';

  @override
  String get supportTipLarge => 'Large tip';

  @override
  String get supportTipThanksTitle => 'Thank you!';

  @override
  String supportTipThanksBody(String tipName, String price) {
    return 'Your $tipName ($price) helps keep OpenNutriTracker free.';
  }

  @override
  String get supportTipLeft => 'You left a tip — thank you!';

  @override
  String get supportTipLoadFailed =>
      'Couldn\'t load tips. Tips work in the App Store and Google Play versions of the app.';

  @override
  String get supportTipPending =>
      'Your tip is waiting for the payment to go through.';

  @override
  String get supportTipFailed => 'The tip didn\'t go through.';

  @override
  String supportShareLinks(String appStoreUrl, String playStoreUrl) {
    return 'App Store: $appStoreUrl\nGoogle Play: $playStoreUrl';
  }

  @override
  String get calendarPreviousMonthLabel => 'Previous month';

  @override
  String get calendarNextMonthLabel => 'Next month';

  @override
  String get removeIngredientLabel => 'Remove ingredient';

  @override
  String get supplementLabel => 'Supplements';

  @override
  String get addFoodLabel => 'Add food';

  @override
  String get addSupplementLabel => 'Add supplement';

  @override
  String get literUnit => 'L';

  @override
  String get dryResidueLabel => 'dry residue';

  @override
  String get bicarbonateLabel => 'bicarbonate';

  @override
  String get chlorideLabel => 'chloride';

  @override
  String get quickAddMineralsHint => 'Minerals (optional)';

  @override
  String get quickAddPer100Hint =>
      'Values per 100 g/ml as on the label. Water labels in mg/L: per 100 ml = mg/L / 10.';

  @override
  String get quickAddTotalHint => 'Values are totals for this entry.';

  @override
  String get quickAddAmountLabel => 'Amount';

  @override
  String get quickAddBasisTotalLabel => 'Total';

  @override
  String get quickAddBasisPer100Label => 'Per 100 g/ml';
}
