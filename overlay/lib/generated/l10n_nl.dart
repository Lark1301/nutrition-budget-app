// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class SNl extends S {
  SNl([String locale = 'nl']) : super(locale);

  @override
  String get activityExample => 'bv. lopen, fietsen, yoga...';

  @override
  String get activityLabel => 'Activiteit';

  @override
  String get addItemLabel => 'Nieuw item toevoegen:';

  @override
  String get addLabel => 'Toevoegen';

  @override
  String addToSectionLabel(String section) {
    return 'Add to $section';
  }

  @override
  String get additionalInfoLabelCompendium2011 =>
      'Information provided\n by the \n\'2024 Compendium\n of Physical Activities\'';

  @override
  String get additionalInfoLabelCustom => 'Aangepaste maaltijd';

  @override
  String get additionalInfoLabelFDC => 'More Information at\nFoodData Central';

  @override
  String additionalInfoLabelSource(String sourceName) {
    return 'More Information at\n$sourceName';
  }

  @override
  String get foodSourcesAlwaysEnabledLabel => 'Altijd ingeschakeld';

  @override
  String get foodSourcesHelpText =>
      'Search results come from these food databases. Open Food Facts powers the product and barcode search and is always enabled.';

  @override
  String get machineTranslatedNameHint => 'Naam automatisch vertaald';

  @override
  String measureUnitBar(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'repen',
      one: 'reep',
    );
    return '$_temp0';
  }

  @override
  String measureUnitBottle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'flessen',
      one: 'fles',
    );
    return '$_temp0';
  }

  @override
  String measureUnitCan(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'blikken',
      one: 'blik',
    );
    return '$_temp0';
  }

  @override
  String measureUnitCup(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'koppen',
      one: 'kop',
    );
    return '$_temp0';
  }

  @override
  String measureUnitEgg(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'eieren',
      one: 'ei',
    );
    return '$_temp0';
  }

  @override
  String measureUnitPackage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pakken',
      one: 'pak',
    );
    return '$_temp0';
  }

  @override
  String measureUnitPiece(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'stuks',
      one: 'stuk',
    );
    return '$_temp0';
  }

  @override
  String measureUnitPortion(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'porties',
      one: 'portie',
    );
    return '$_temp0';
  }

  @override
  String measureUnitServing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'servings',
      one: 'serving',
    );
    return '$_temp0';
  }

  @override
  String measureUnitSlice(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'plakken',
      one: 'plak',
    );
    return '$_temp0';
  }

  @override
  String measureUnitTablespoon(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'eetlepels',
      one: 'eetlepel',
    );
    return '$_temp0';
  }

  @override
  String measureUnitTeaspoon(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'theelepels',
      one: 'theelepel',
    );
    return '$_temp0';
  }

  @override
  String get settingsFoodSourcesLabel => 'Voedseldatabanken';

  @override
  String get settingsFoodSourcesSubtitle =>
      'Choose where food search results come from';

  @override
  String get onboardingOtherOptionsLabel => 'Andere keuzes';

  @override
  String get onboardingOtherOptionsSubtitle =>
      'De app personaliseren - je kan alles later veranderen in de instellingen';

  @override
  String get additionalInfoLabelOFF => 'Meer informatie op\nOpenFoodFacts';

  @override
  String get additionalInfoLabelRecipe => 'Aangepast recept';

  @override
  String get additionalInfoLabelUnknown => 'Onbekende maaltijd';

  @override
  String get ageLabel => 'Leeftijd';

  @override
  String get allItemsLabel => 'Alles';

  @override
  String get alphaVersionName => '[Alpha]';

  @override
  String get appDescription =>
      'OpenNutriTracker is a free and open-source calorie and nutrient tracker that respects your privacy.';

  @override
  String get appLicenseLabel => 'GPL-3.0 licentie';

  @override
  String get appTitle => 'OpenNutriTracker';

  @override
  String appVersionName(String versionNumber) {
    return 'Versie $versionNumber';
  }

  @override
  String get barcodeInvalidEan13CheckDigit =>
      'Deze 13-cijferige barcode lijkt foutief: het laatste cijfer komt niet overeen met de rest';

  @override
  String get baseQuantityLabel => 'Nutrition is per';

  @override
  String get bmiInfo =>
      'Body Mass Index (BMI) is een cijfer om overgewicht en obesitas weer te geven bij volwassenen. Het wordt berekend door het gewicht in kilogram te delen door de hoogte in meter in het kwadraat (kg/m²).\n\nBMI maakt geen verschil tussen vet en spiermassa en kan misleidend zijn voor sommige personen.';

  @override
  String get bmiInfoClassificationSection => 'WHO classificatie';

  @override
  String get bmiInfoFormulaSection => 'Formule';

  @override
  String get bmiInfoScreenTitle => 'Hoe je BMI wordt berekend';

  @override
  String get bmiLabel => 'BMI';

  @override
  String get breakfastExample => 'bv. ontbijtgranen, melk, koffie...';

  @override
  String get breakfastLabel => 'Ontbijt';

  @override
  String get burnedLabel => 'verbrand';

  @override
  String get buttonNextLabel => 'VOLGENDE';

  @override
  String get buttonResetLabel => 'Resetten';

  @override
  String get buttonSaveLabel => 'Bewaar';

  @override
  String get buttonStartLabel => 'START';

  @override
  String get buttonYesLabel => 'JA';

  @override
  String get calciumLabel => 'calcium';

  @override
  String get calculationsMacronutrientsDistributionLabel =>
      'Macro\'s verdeling';

  @override
  String calculationsMacrosDistribution(
    Object pctCarbs,
    Object pctFats,
    Object pctProteins,
  ) {
    return '$pctCarbs% koolhydraten, $pctFats% vetten, $pctProteins% proteïnen';
  }

  @override
  String get calculationsRecommendedLabel => '(aanbevolen)';

  @override
  String get calculationsTDEEIOM2006Label =>
      'Institute of Medicine Equation (2005)';

  @override
  String get calculationsTDEELabel => 'TDEE equation';

  @override
  String calorieWidgetAccessibilityLabel(String consumed, String goal) {
    return '$consumed of $goal kilocalories';
  }

  @override
  String get calorieWidgetDescription =>
      'Geconsumeerde calorieën vandaag en je doel.';

  @override
  String calorieWidgetGoalLabel(String goal) {
    return 'van $goal';
  }

  @override
  String get calorieWidgetOpenAppHint => 'De app openen';

  @override
  String get caloriesProfileAveragedLabel =>
      'Gemiddelde referentie (standaard)';

  @override
  String get caloriesProfileEstrogenTypicalLabel =>
      'Estrogen-typical reference';

  @override
  String get caloriesProfileInfoBody =>
      'There isn\'t a published non-binary calorie baseline — the reference equations are built around male and female samples. We use an average of the two by default, a neutral starting point that doesn\'t ask you to disclose more about your body. The kcal slider in Settings is always available to fine-tune; this is a starting point, not a precise estimate.';

  @override
  String get caloriesProfileInfoTitle => 'Referentie calorieën';

  @override
  String get caloriesProfileTestosteroneTypicalLabel =>
      'Testosterone-typical reference';

  @override
  String get carbohydrateLabel => 'koolhydraten';

  @override
  String get carbsLabel => 'koolhydraten';

  @override
  String get carbsLabelShort => 'k';

  @override
  String get cholesterolLabel => 'cholesterol';

  @override
  String get chooseWeeklyWeightGoalLabel => 'Weekly weight rate';

  @override
  String get chooseWeightGoalLabel => 'Kies gewicht doel';

  @override
  String get clearOffCacheConfirmContent =>
      'Removes the locally cached search and scan results from Open Food Facts and FDC. The cache rebuilds automatically as you search and scan products. Your custom meals are not affected.';

  @override
  String get clearOffCacheConfirmTitle => 'Gebufferde items verwijderen?';

  @override
  String get clearOffCacheLabel => 'Clear cached items';

  @override
  String clearOffCacheSubtitle(int count, String size) {
    return '$count item(s) · $size';
  }

  @override
  String get cmLabel => 'cm';

  @override
  String get codeCopiedLabel => 'Code gekopieerd';

  @override
  String get copyCodeLabel => 'Code kopiëren';

  @override
  String get copyDialogTitle => 'Which meal type do you want to copy to?';

  @override
  String get copyOrDeleteTimeDialogContent =>
      'With \"Copy to today\" you can copy the meal to today. With \"Delete\" you can delete the meal.';

  @override
  String get copyOrDeleteTimeDialogTitle => 'What do you want to do?';

  @override
  String get createCustomDialogContent =>
      'Do you want create a custom meal item?';

  @override
  String get createCustomDialogTitle => 'Create custom meal item?';

  @override
  String get createRecipeTitle => 'Create Recipe';

  @override
  String get csvImportContributeOffAndroidLink => 'Android';

  @override
  String get csvImportContributeOffIosLink => 'iOS';

  @override
  String get csvImportContributeOffPrefix =>
      'Have a barcode? Help everyone by contributing the product to Open Food Facts:';

  @override
  String get csvImportErrorLabel =>
      'Could not read CSV file. Check the format and try again.';

  @override
  String csvImportPartialLabel(int imported, int skipped) {
    return 'Imported $imported meal(s); $skipped row(s) were skipped due to invalid data.';
  }

  @override
  String csvImportSuccessLabel(int count) {
    return 'Imported $count meal(s).';
  }

  @override
  String get customActivityDescription =>
      'Enter calories burned directly, for workouts that aren\'t in the list or readings from a fitness tracker';

  @override
  String get customActivityDescriptionKj =>
      'Enter kilojoules burned directly, for workouts that aren\'t in the list or readings from a fitness tracker';

  @override
  String get customActivityKcalHint => 'e.g. 250';

  @override
  String get customActivityKcalLabel => 'Calories burned';

  @override
  String get customActivityName => 'Custom activity';

  @override
  String get customActivityNameFieldHint => 'e.g. Evening bike commute';

  @override
  String get customActivityNameFieldLabel => 'Name (optional)';

  @override
  String get customActivityPickFromTemplate => 'Pick from saved templates';

  @override
  String get customActivitySaveAsTemplate => 'Save as template for next time';

  @override
  String get customActivityTemplatesEmpty =>
      'You haven\'t saved any templates yet. Tick \"Save as template for next time\" to remember a Custom activity for later.';

  @override
  String get customMealBarcodeHint =>
      'Scan or type a barcode to recall this meal later';

  @override
  String get customMealBarcodeInvalid => 'Barcode must be 8 to 14 digits';

  @override
  String get customMealBarcodeLabel => 'Barcode';

  @override
  String get customMealBarcodeScanButton => 'Scan barcode';

  @override
  String get customMealFormAdvanced => 'Advanced';

  @override
  String get customMealFormAdvancedHelp =>
      'Set the sizes and per-100 values for precise scaling.';

  @override
  String get customMealFormModeLabel => 'Form view';

  @override
  String get customMealFormSimple => 'Simple';

  @override
  String get customMealFormSimpleHelp => 'Type the totals for one serving.';

  @override
  String customMealFormSimpleFieldHelper(String unit) {
    return '$unit in one serving';
  }

  @override
  String get customMealsDeleteConfirmContent =>
      'All diary entries in this profile that use this meal will also be removed.';

  @override
  String get customMealsDeleteConfirmTitle => 'Delete custom meal?';

  @override
  String get customMealsEmptyLabel => 'No custom meals saved yet.';

  @override
  String get dailyKcalAdjustmentLabel => 'Daily Kcal adjustment:';

  @override
  String get dailyKjAdjustmentLabel => 'Daily kJ adjustment:';

  @override
  String get dataCollectionLabel =>
      'Send crash reports to help fix bugs. No food log or weight data is included.';

  @override
  String get deleteAllLabel => 'Delete all';

  @override
  String get settingsDeleteAllDataLabel => 'Reset profile data';

  @override
  String get settingsDeleteAllDataSubtitle =>
      'Profile, meals, activities, weight history and fasting sessions';

  @override
  String get settingsDeleteAllDataConfirmTitle => 'Reset profile data?';

  @override
  String get settingsDeleteAllDataConfirmContent =>
      'This removes your profile, meals, activities, weight history and fasting sessions for the current profile only. It also removes any AI provider key and server address, which are shared by every profile on this device. Shared content (custom meals, recipes, activity templates) and the Open Food Facts and USDA Food Data Central catalogues are not affected. This cannot be undone.';

  @override
  String get policyChangeNoticeTitle => 'We updated the privacy policy';

  @override
  String get policyChangeNoticeBody =>
      'Nothing the app does has changed. What changed is how much of it we tell you.\n\nServices that were always receiving your searches are now named. There is a new section covering health data, for the workout import you can switch on. And we now disclose the approximate location our food-search backend records alongside a request, and keeps for 24 hours.\n\nYour diary stays on your device, as it always has.';

  @override
  String get policyChangeNoticeReadAction => 'Read the policy';

  @override
  String get policyChangeNoticeDismissAction => 'Got it';

  @override
  String get settingsDeleteAllDataConfirmAction => 'Reset profile';

  @override
  String get lowKcalWarningTitle => 'This daily target is on the low side';

  @override
  String lowKcalWarningBody(int threshold) {
    return 'Most adults shouldn\'t eat fewer than $threshold kcal a day for any length of time without medical guidance. Please consider speaking with a healthcare professional before sticking with a target this low.';
  }

  @override
  String get lowKcalWarningViewDisclaimer => 'View disclaimer';

  @override
  String deleteSelectedRecipesConfirmTitle(int count) {
    return 'Delete $count recipe(s)?';
  }

  @override
  String get deleteTimeDialogContent =>
      'Do you want to delete the selected item?';

  @override
  String get deleteTimeDialogPluralContent =>
      'Do you want to delete all items of this meal?';

  @override
  String get deleteTimeDialogPluralTitle => 'Delete Items?';

  @override
  String get deleteTimeDialogTitle => 'Item verwijderen?';

  @override
  String get dialogCancelLabel => 'ANNULEER';

  @override
  String get dialogCopyLabel => 'Kopiëren naar vandaag';

  @override
  String get dialogDeleteLabel => 'VERWIJDEREN';

  @override
  String get dialogOKLabel => 'OK';

  @override
  String get diaryFutureDateWarning =>
      'Je bent een datum in de toekomst aan het bewerken';

  @override
  String get diaryLabel => 'Dagboek';

  @override
  String diaryMealKcalConsumedOfTarget(String consumed, String target) {
    return '$consumed / $target kcal';
  }

  @override
  String get diaryNutrientPanelDataDisclaimer =>
      'Only nutrients tracked on the meals you logged are summed here. A meal missing a value contributes nothing to that nutrient — so these totals may underreport.';

  @override
  String get diaryNutrientPanelTitle => 'Voedingswaarden vandaag';

  @override
  String get driPanelInfoTitle => 'Referentie-inname';

  @override
  String get driPanelInfoBody =>
      'These reference amounts come from the IOM Dietary Reference Intakes for adults and vary by age and gender. They\'re a point of reference, not a target — your own needs may differ.';

  @override
  String get driPanelInfoLinkLabel => 'Source: IOM Dietary Reference Intakes';

  @override
  String driPanelReferenceLabel(String value) {
    return 'ref $value';
  }

  @override
  String get diarySortByCarbs => 'Koolhydraten (hoog naar laag)';

  @override
  String get diarySortByFat => 'Vetten (hoog naar laag)';

  @override
  String get diarySortByKcal => 'Calorieën (hoog naar laag)';

  @override
  String get diarySortByLabel => 'Sorteren op';

  @override
  String get diarySortByProtein => 'Proteïnen (hoog naar laag)';

  @override
  String get diarySortByTime => 'Time added';

  @override
  String get dinnerExample => 'bv. soep, kip, wijn...';

  @override
  String get dinnerLabel => 'Avondeten';

  @override
  String get discardChangesConfirmLabel => 'Weggooien';

  @override
  String get discardChangesContent => 'Onbewerkte aanpassingen gaan verloren.';

  @override
  String get discardChangesTitle => 'Aanpassingen weggooien?';

  @override
  String get disclaimerAcknowledgeLabel => 'I begrijp het';

  @override
  String get disclaimerText =>
      'OpenNutriTracker is not a medical application. All data provided is not validated and should be used with caution. Please maintain a healthy lifestyle and consult a professional if you have any problems. Use during illness, pregnancy or lactation is not recommended. For the peer-reviewed sources behind each calculation, tap the info icon on the Home or Profile screen.';

  @override
  String get downloadSampleCsvAction => 'Sample meals (csv)';

  @override
  String get downloadSampleJsonAction => 'Sample meals (json)';

  @override
  String get downloadSampleRecipesCsvAction => 'Sample recipes (csv)';

  @override
  String get downloadSampleRecipesJsonAction => 'Sample recipes (json)';

  @override
  String get duplicateMealDialogContent =>
      'Dit item is al toegevoegd aan je maaltijd vandaag. Nogmaals toevoegen?';

  @override
  String get duplicateRecipeLabel => 'Duplicaat';

  @override
  String get duplicateRecipeNameSuffix => '(copy)';

  @override
  String get editItemDialogTitle => 'Item bewerken';

  @override
  String get editMealLabel => 'Maaltijd bewerken';

  @override
  String get editRecipeTitle => 'Recept bewerken';

  @override
  String get energyLabel => 'energie';

  @override
  String get energyLeftLabel => 'links';

  @override
  String get energyTooMuchLabel => 'te veel';

  @override
  String get energyUnitKcalLabel => 'Kilocalorieën (kcal)';

  @override
  String get energyUnitKjLabel => 'Kilojoules (kJ)';

  @override
  String get errorFetchingProductData => 'Fout bij het ophalen van productdata';

  @override
  String get errorLoadingActivities => 'Fout bij het laden van activiteiten';

  @override
  String get errorLoadingFavourites => 'Fout bij het laden van favorieten';

  @override
  String get errorMealSave =>
      'Fout bij het opslaan van maaltijd. Heb je geldige informatie opgegeven?';

  @override
  String get errorOpeningBrowser => 'Fout bij het openen van browser app';

  @override
  String get errorOpeningEmail => 'Fout bij het openen van e-mail app';

  @override
  String get errorProductNotFound => 'Product niet gevonden';

  @override
  String get exportAction => 'Exporteren';

  @override
  String get exportImportAppDataLabel => 'App data exporteren / importeren';

  @override
  String get exportImportCsvRecipesNote =>
      'CSV keeps your activity, meal log and tracked days. Recipes, favourites and any photos you\'ve attached are JSON-only — switch to JSON if you want them in your backup.';

  @override
  String get exportImportDescription =>
      'You can export the app data to a zip file and import it later. This is useful if you want to backup your data or transfer it to another device.\n\nThe app does not use any cloud service to store your data.';

  @override
  String get exportImportErrorLabel => 'Fout bij exporteren / importeren';

  @override
  String get exportImportErrorUnreadableLabel =>
      'Het gekozen bestand kan niet worden gelezen. Kies een .zip backup dat OpenNutriTracker heeft geëxporteerd.';

  @override
  String get exportImportErrorWriteFailedLabel =>
      'Het bestand kon niet worden opgeslagen op de gekozen locatie. Probeer een andere map.';

  @override
  String get exportImportSuccessLabel => 'Exporteren / importeren voltooid';

  @override
  String get fatLabel => 'fat';

  @override
  String get fatLabelShort => 'v';

  @override
  String get favouriteAddTooltip => 'Toevoegen aan favorieten';

  @override
  String get favouriteRemoveTooltip => 'Verwijderen uit favorieten';

  @override
  String get favouritesEmptySubtitle =>
      'Klik op de ster bij een voedselitem of maaltijd om het hier te bewaren.';

  @override
  String get favouritesEmptyTitle => 'Nog geen favorieten';

  @override
  String get favouritesLabel => 'Favorieten';

  @override
  String get fiberLabel => 'fiber';

  @override
  String get flOzUnit => 'fl.oz';

  @override
  String get ftLabel => 'ft';

  @override
  String get inLabel => 'in';

  @override
  String get genderFemaleLabel => 'vrouw';

  @override
  String get genderLabel => 'Gender';

  @override
  String get genderMaleLabel => 'man';

  @override
  String get genderNonBinaryLabel => 'niet-binair';

  @override
  String get goalGainWeight => 'Bijkomen';

  @override
  String get goalLabel => 'Doel';

  @override
  String get goalLoseWeight => 'Afvallen';

  @override
  String get goalMaintainWeight => 'Op gewicht blijven';

  @override
  String get gramMilliliterUnit => 'g/ml';

  @override
  String get gramUnit => 'g';

  @override
  String get heightLabel => 'Lengte';

  @override
  String get homeLabel => 'Home';

  @override
  String get homeFirstMealHint =>
      'Klik op + om je eerste maaltijd of activiteit te registreren';

  @override
  String get homeDemoBannerLabel => 'Je bent voorbeelddata aan het bekijken';

  @override
  String get homeDemoBannerAction => 'Stel je profiel in';

  @override
  String get homeDemoBannerConfirmTitle => 'Je eigen profiel instellen?';

  @override
  String get homeDemoBannerConfirmContent =>
      'Voorbeelddata wordt verwijderd en je zal je eigen profiel aanmaken. Deze actie kan niet ongedaan worden gemaakt.';

  @override
  String get homeDemoBannerConfirmAction => 'Doorgaan';

  @override
  String get trendsDailyAverageLabel => 'Dagelijks gemiddelde';

  @override
  String get trendsLabel => 'Trends';

  @override
  String get youLabel => 'Jij';

  @override
  String get trendsCaloriesLabel => 'Calorieën';

  @override
  String get trendsEnergyCompositionLabel => 'Daily energy composition';

  @override
  String get alcoholLabel => 'Alcohol';

  @override
  String get trendsEnergyCompositionNote =>
      'Converted from grams: protein/carbs 4, fat 9, alcohol 7 kcal/g, so totals can differ from recorded energy. Gaps are days with no record, not zero intake.';

  @override
  String get trendsDaysOnTrack => 'days on track this week';

  @override
  String get trendsDayStreakLabel => 'day streak';

  @override
  String get trendsBestStreakLabel => 'beste';

  @override
  String get trendsPerWeekSuffix => '/week';

  @override
  String get trendsWeeksToGoalLabel => 'weken tot doel';

  @override
  String get trendsWaterLabel => 'Water';

  @override
  String get importAction => 'Importeren';

  @override
  String get importActivityConfirmContent =>
      'Deze activiteiten worden toegevoegd aan vandaag.';

  @override
  String importActivityConfirmTitle(int count) {
    return '$count activiteiten importeren?';
  }

  @override
  String get importActivityLabel => 'Gedeelde training importeren';

  @override
  String get importActivitySuccessLabel => 'Training geïmporteerd';

  @override
  String get importCustomFoodDataDescription =>
      'Je eigen maaltijden importeren vanuit een CSV-bestand of door JSON te plakken. Download een voorbeeld om de verwachte vorm en vereiste velden te bekijken.';

  @override
  String get importCustomFoodDataLabel => 'Import Custom Food Data';

  @override
  String importMealConfirmContent(String mealType) {
    return 'Deze items zullen worden toegevoegd aan $mealType.';
  }

  @override
  String importMealConfirmTitle(int count) {
    return '$count items importeren?';
  }

  @override
  String get importMealErrorLabel => 'Ongeldige QR-code';

  @override
  String get importMealLabel => 'Gedeelde maaltijd importeren';

  @override
  String get sharedMealParseLabel => 'Parse';

  @override
  String get sharedMealInvalidCodeLabel => 'Enter a valid shared meal code.';

  @override
  String get sharedMealUnnamedLabel => 'Unnamed food';

  @override
  String get sharedMealUnavailableLabel =>
      'Niet beschikbaar - dit item wordt overgeslagen.';

  @override
  String get sharedMealTotalLabel => 'Totaal';

  @override
  String get sharedMealPartialTotalLabel => 'Totaal (onvolledig)';

  @override
  String get importMealSuccessLabel => 'Maaltijd geïmporteerd';

  @override
  String get importMealsCsvAction => 'Maaltijden importeren (csv)';

  @override
  String get importMealsJsonAction => 'Maaltijden importeren (json)';

  @override
  String importOffFetchFailedLabel(int count) {
    return '$count item(s) konden niet worden opgehaald van OpenFoodFacts.';
  }

  @override
  String importRecipeConfirmContent(int count) {
    return 'Dit recept met $count ingredient(en) importeren?';
  }

  @override
  String get importRecipeErrorLabel => 'Could not parse recipe code';

  @override
  String get importRecipeLabel => 'Recept importeren';

  @override
  String get importRecipeSuccessLabel => 'Recept geïmporteerd';

  @override
  String get importRecipesCsvAction => 'Recepten importeren (csv)';

  @override
  String get importRecipesJsonAction => 'Recepten importeren (json)';

  @override
  String get inconsistentNutritionWarningBody =>
      'Deze waarden komen niet helemaal overeen - de calorieën die je hebt opgegeven komen niet overeen met de energie in koolhydraten, vetten en proteïnen hieronder. Toch opslaan, of nakijken?';

  @override
  String get inconsistentNutritionWarningEdit => 'Nakijken';

  @override
  String get inconsistentNutritionWarningSaveAnyway => 'Toch opslaan';

  @override
  String get inconsistentNutritionWarningTitle =>
      'Waarden komen niet helemaal overeen';

  @override
  String get infoAddedActivityLabel => 'Nieuwe activiteit toegevoegd';

  @override
  String get infoAddedIntakeLabel => 'Nieuwe intake toegevoegd';

  @override
  String get ironLabel => 'ijzer';

  @override
  String get itemDeletedSnackbar => 'Item verwijderd';

  @override
  String get itemUpdatedSnackbar => 'Item aangepast';

  @override
  String get kcalGoalInfoActivityExplanation =>
      'Verbrande calorieën door geregistreerde activiteiten worden toegevoegd bovenop je doel, zodat je gepland tekort of overschot hetzelfde blijft op trainingsdagen.';

  @override
  String get kcalGoalInfoActivitySection => 'Stap 4 · Training vandaag';

  @override
  String get kcalGoalInfoAdjustmentExplanationFlat =>
      'Je gewichtsdoel maakt een vaste dagelijkse aanpassing: -500 kcal bij afvallen, +500 kcal bij bijkomen, 0 bij gewicht behouden.';

  @override
  String get kcalGoalInfoAdjustmentExplanationWeekly =>
      'Your weekly rate sets the daily adjustment. 1 kg of body fat stores about 7,700 kcal, so each kg per week shifts the goal by about 1,100 kcal per day.';

  @override
  String get kcalGoalInfoAdjustmentSection =>
      'Stap 2 · Gewichtsdoel aanpassing';

  @override
  String get kcalGoalInfoAppliedAdjustmentLabel => 'Toegepaste aanpassing';

  @override
  String get kcalGoalInfoAveragedNote =>
      'With the averaged reference, your TDEE is the midpoint of the male and female reference results.';

  @override
  String get kcalGoalInfoBaseAdjustmentLabel => 'Goal adjustment';

  @override
  String get kcalGoalInfoEstimateNote =>
      'All formulas are population-level estimates — individual needs vary. Your goal is a starting point, not medical advice.';

  @override
  String get kcalGoalInfoFemaleReferenceLabel => 'Referentie vrouw';

  @override
  String get kcalGoalInfoInputsSection => 'Jouw invoer';

  @override
  String get kcalGoalInfoIntro =>
      'Your daily calorie goal is computed from published scientific equations using only the values below. This page shows every number that goes into today\'s goal.';

  @override
  String get kcalGoalInfoLearnMoreLabel => 'Full calculation documentation';

  @override
  String get kcalGoalInfoMacroExplanation =>
      'Your calorie goal is split into carbs, fat, and protein using your macro split (default: 60 % carbs, 25 % fat, 15 % protein — adjustable in Settings). Gram targets follow from the energy densities: carbohydrates and protein provide 4 kcal per gram, fat 9 kcal per gram.';

  @override
  String get kcalGoalInfoMacroSection => 'Macronutriënten verdeling';

  @override
  String get kcalGoalInfoMaleReferenceLabel => 'Referentie man';

  @override
  String get kcalGoalInfoManualExplanation =>
      'Een vaste afwijking die je zelf kan kiezen in de instellingen, als je weet dat je noden afwijken van de schatting.';

  @override
  String get kcalGoalInfoManualSection => 'Stap 3 · Manuele aanpassing';

  @override
  String get kcalGoalInfoPaRowLabel => 'Activiteitscoëfficient (PA)';

  @override
  String get kcalGoalInfoPalRowLabel => 'Fysiek activiteitsniveau (PAL)';

  @override
  String get kcalGoalInfoResultSection => 'Caloriedoel vandaag';

  @override
  String get kcalGoalInfoTaperNote =>
      'Because the target-weight taper is on, the adjustment is scaled down as you approach your target weight (full effect beyond 5 kg, maintenance within 1 kg).';

  @override
  String get kcalGoalInfoTdeeExplanation =>
      'Your total daily energy expenditure (TDEE) — the energy you use on a typical day — is estimated with the IOM 2005 equation from your age, weight, height, and activity level.';

  @override
  String get kcalGoalInfoTdeeResultLabel => 'Jouw TDEE';

  @override
  String get kcalGoalInfoTdeeSection => 'Step 1 · Maintenance energy (TDEE)';

  @override
  String get kcalLabel => 'kcal';

  @override
  String get kcalLeftLabel => 'kcal over';

  @override
  String get kcalTooMuchLabel => 'kcal te veel';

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
  String get lunchExample => 'bv. pizza, salade, rijst...';

  @override
  String get lunchLabel => 'Lunch';

  @override
  String get macroDistributionLabel => 'Macronutriënten verdeling:';

  @override
  String get magnesiumLabel => 'magnesium';

  @override
  String get mealBrandsLabel => 'Merken';

  @override
  String get mealCarbsLabel => 'Koolhydraten';

  @override
  String mealDetailCurrentSelectionLabel(String kcal) {
    return '(+$kcal kcal huidige selectie)';
  }

  @override
  String mealDetailDayTotalLabel(String consumed, String goal) {
    return 'Dagtotaal: $consumed / $goal';
  }

  @override
  String get mealEnergyLabel => 'Energie';

  @override
  String get mealFatLabel => 'Vetten';

  @override
  String get mealImageLabel => 'Foto toevoegen';

  @override
  String get mealImagePickFromGallery => 'Kiezen van galerij';

  @override
  String get mealImageRemove => 'Foto verwijderen';

  @override
  String get mealImageReplace => 'Foto vervangen';

  @override
  String get mealImageTakePhoto => 'Foto nemen';

  @override
  String get mealKcalLabel => 'kcal';

  @override
  String get mealNameLabel => 'Naam maaltijd';

  @override
  String get mealNameValidationError =>
      'Naam maaltijd moet minstens 1 letter bevatten';

  @override
  String mealNutrientsPerQtyLabel(String qty, String unit) {
    return 'Per $qty $unit';
  }

  @override
  String get mealNutrientsTotalLabel => 'Totaal aantal';

  @override
  String get mealPatternFiveSmall => 'Five-small';

  @override
  String get mealPatternMediterranean => 'Mediteraans';

  @override
  String get mealPatternOmad => 'OMAD';

  @override
  String get mealPatternPresetsLabel => 'Quick presets';

  @override
  String get mealPatternStandard => 'Standaard';

  @override
  String get mealPatternTwoMeal => 'Two-meal';

  @override
  String get mealProteinLabel => 'Proteïnen';

  @override
  String get mealSizeLabel => 'Pack size';

  @override
  String get mealSizeLabelImperial => 'Pack size (oz/fl oz)';

  @override
  String get mealUnitLabel => 'Meal unit';

  @override
  String get micronutrientsLabel => 'Micronutriënten';

  @override
  String get milliliterUnit => 'ml';

  @override
  String get missingProductInfo =>
      'Product ontbreekt vereiste kcal of macronutriënten gegevens';

  @override
  String missingProductInfoFields(String fields) {
    return 'Missing: $fields';
  }

  @override
  String get monounsaturatedFatLabel => 'mono-onverzadigde vetten';

  @override
  String get newCustomMealLabel => 'New Custom Food';

  @override
  String get niacinLabel => 'niacin (B3)';

  @override
  String get noActivityRecentlyAddedLabel =>
      'Geen recente activiteit toegevoegd';

  @override
  String get noMealsRecentlyAddedLabel => 'Geen recente maaltijden toegevoegd';

  @override
  String get noResultsFound => 'Geen resultaten gevonden';

  @override
  String get noResultsSubtitle =>
      'Geen items gevonden. Probeer een andere naam, scan de barcode, of maak zelf aan.';

  @override
  String get noResultsScanBarcode => 'Scan barcode';

  @override
  String get noResultsCreateCustomFood => 'Aangepast item maken';

  @override
  String get noResultsSearchAll => 'Alles doorzoeken';

  @override
  String get partialResultsNotice =>
      'Eén gegevensbron heeft niet geantwoord. Sommige resultaten kunnen ontbreken.';

  @override
  String get partialResultsAllSourcesDownNotice =>
      'Geen online gegevensbronnen hebben geantwoord. Alleen opgeslagen items tonen.';

  @override
  String get notAvailableLabel => 'N/A';

  @override
  String get nothingAddedLabel => 'Niets toegevoegd';

  @override
  String get notificationsDailyReminderBody =>
      'Vergeet je maaltijden niet te registreren vandaag!';

  @override
  String get notificationsDailyReminderChannelName =>
      'Dagelijkse herinneringen';

  @override
  String get notificationsDailyReminderChannelDescription =>
      'Daily meal logging reminder';

  @override
  String get notificationsDailyReminderTitle => 'OpenNutriTracker';

  @override
  String get notificationsPermissionDeniedSnack =>
      'Notification permission denied.';

  @override
  String get nutrientPanelAllHiddenLabel =>
      'Alle voedingswaarden verborgen - zet een of meerdere aan in Instellingen → Voedingswaarden.';

  @override
  String get nutrientPanelLimitLabel => 'limiet';

  @override
  String get nutrientPanelDayLabel => 'Dag';

  @override
  String get nutrientPanelWeekLabel => 'Week';

  @override
  String get nutritionInfoLabel => 'Informatie voedingswaarden';

  @override
  String get nutritionalStatusNormalWeight => 'Normaal gewicht';

  @override
  String get nutritionalStatusObeseClassI => 'Obesitas klasse I';

  @override
  String get nutritionalStatusObeseClassII => 'Obesitas klasse II';

  @override
  String get nutritionalStatusObeseClassIII => 'Obesitas klasse III';

  @override
  String get nutritionalStatusPreObesity => 'Overgewicht';

  @override
  String get nutritionalStatusRiskAverage => 'Gemiddelde';

  @override
  String get nutritionalStatusRiskIncreased => 'Verhoogd';

  @override
  String nutritionalStatusRiskLabel(String riskValue) {
    return 'Risk of comorbidities: $riskValue';
  }

  @override
  String get nutritionalStatusRiskLow =>
      'Laag\n(maar risico op andere\nmedische problemen verhoogd)';

  @override
  String get nutritionalStatusRiskModerate => 'Gemiddeld';

  @override
  String get nutritionalStatusRiskSevere => 'Hoog';

  @override
  String get nutritionalStatusRiskVerySevere => 'Zeer hoog';

  @override
  String get nutritionalStatusUnderweight => 'Ondergewicht';

  @override
  String get offDisclaimer =>
      'The data provided to you by this app are retrieved from the Open Food Facts database. No guarantees can be made for the accuracy, completeness, or reliability of the information provided. The data are provided \"as is\" and the originating source for the data (Open Food Facts) is not liable for any damages arising out of the use of the data.';

  @override
  String get onboardingActivityQuestionSubtitle =>
      'How active are you? (without workouts)';

  @override
  String get onboardingAdultEquationNotice =>
      'Calorie goals are calculated with adult reference equations. Under 19, check the result with a doctor or dietitian.';

  @override
  String get onboardingBirthdayHint => 'Enter Date';

  @override
  String get onboardingBirthdayQuestionSubtitle => 'When is your birthday?';

  @override
  String get onboardingBlockedActivitySnack =>
      'Select your activity level to continue';

  @override
  String get onboardingBlockedBodySnack =>
      'Enter a valid height and weight to continue';

  @override
  String get onboardingBlockedDemoPolicySnack =>
      'Accept the privacy policy to try the demo';

  @override
  String get onboardingBlockedGoalSnack =>
      'Select your weight goal to continue';

  @override
  String get onboardingBlockedOverviewSnack =>
      'Some details are missing. Go back and complete the previous steps.';

  @override
  String get onboardingBlockedPolicySnack =>
      'Accept the privacy policy to continue';

  @override
  String get onboardingBlockedProfileSnack =>
      'Select your gender and enter your birthday to continue';

  @override
  String get onboardingEnterBirthdayLabel => 'Birthday';

  @override
  String get onboardingGenderQuestionSubtitle => 'What\'s your gender?';

  @override
  String get onboardingGoalQuestionSubtitle =>
      'What\'s your current weight goal?';

  @override
  String onboardingFoodSourcesEnabledCount(int enabled, int total) {
    return '$enabled of $total enabled';
  }

  @override
  String get onboardingGoalSuggestedBadge => 'Suggested';

  @override
  String onboardingGoalSuggestionBmi(String bmi, String status) {
    return 'Your BMI is $bmi — WHO: $status.';
  }

  @override
  String get onboardingGoalSuggestionTarget =>
      'Based on the target weight you entered.';

  @override
  String get onboardingHeightExampleHintCm => 'e.g. 170';

  @override
  String get onboardingHeightExampleHintFt => 'e.g. 5.8';

  @override
  String get onboardingHeightQuestionSubtitle => 'What\'s your current height?';

  @override
  String onboardingHealthyRangeApply(String weight) {
    return 'Use $weight';
  }

  @override
  String onboardingHealthyRangeLabel(String height, String range) {
    return 'Healthy range for $height: $range';
  }

  @override
  String get onboardingHealthyRangeSource => 'WHO, BMI 18.5–24.9';

  @override
  String get onboardingImplausibleChange => 'Change';

  @override
  String onboardingImplausibleHeightBody(String value) {
    return '$value is an unusual height. Keep it?';
  }

  @override
  String get onboardingImplausibleKeep => 'Keep';

  @override
  String get onboardingImplausibleTitle => 'Double-check this value';

  @override
  String onboardingImplausibleWeightBody(String value) {
    return '$value is an unusual weight. Keep it?';
  }

  @override
  String get onboardingIntroDescription =>
      'To start, the app needs some information about you to calculate your daily calorie goal.\nAll information about you is stored securely on your device.';

  @override
  String get onboardingIntroSourcesLinkLabel =>
      'Read our medical calculation sources';

  @override
  String get onboardingKcalPerDayLabel => 'kcal per day';

  @override
  String get onboardingKjPerDayLabel => 'kJ per day';

  @override
  String get onboardingNonBinaryDisclaimer =>
      'There\'s no published non-binary calorie baseline, so by default we use an average of the male and female formulas — a starting point, not a precise estimate. You can fine-tune anytime in Settings → Calculations.';

  @override
  String get onboardingOverviewLabel => 'Overview';

  @override
  String get onboardingSaveUserError => 'Wrong input, please try again';

  @override
  String get onboardingTargetWeightHintOptional => 'Optional';

  @override
  String get onboardingTargetWeightSubtitle =>
      'Is there a weight you\'re working towards? You can leave this blank or change it later in Profile.';

  @override
  String get onboardingTryDemoLabel => 'Try Demo';

  @override
  String get onboardingTryDemoSubtitle =>
      'Skip setup and explore the app with sample data. Accept the privacy policy first.';

  @override
  String get onboardingTryDemoDisclaimer =>
      'Uses only fictional sample data. Crash reports stay off unless you enable them later. Sample photos and food search may use the network.';

  @override
  String get onboardingTryDemoError =>
      'Couldn\'t set up the demo. Please try again.';

  @override
  String get onboardingWeightExampleHintKg => 'e.g. 60';

  @override
  String get onboardingWeightExampleHintLbs => 'e.g. 132';

  @override
  String get onboardingWeightQuestionSubtitle => 'What\'s your current weight?';

  @override
  String get onboardingFoodUnitsSubtitle => 'How you log food and drinks';

  @override
  String get onboardingWelcomeLabel => 'Welcome to';

  @override
  String get onboardingWrongHeightLabel => 'Enter correct height';

  @override
  String get onboardingWrongWeightLabel => 'Enter correct weight';

  @override
  String get onboardingYourGoalLabel => 'Your calorie goal:';

  @override
  String get onboardingYourMacrosGoalLabel => 'Your macronutrient goals:';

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
  String get paActiveVideoGames => 'active video games';

  @override
  String get paActiveVideoGamesDesc =>
      'Wii Sports, Dance Dance Revolution, general';

  @override
  String get paAmericanFootballGeneral => 'American football';

  @override
  String get paAmericanFootballGeneralDesc => 'touch, flag, general';

  @override
  String get paArcheryGeneral => 'archery';

  @override
  String get paArcheryGeneralDesc => 'non-hunting';

  @override
  String get paAutoRacing => 'auto racing';

  @override
  String get paAutoRacingDesc => 'open wheel';

  @override
  String get paBackpackingGeneral => 'backpacking';

  @override
  String get paBackpackingGeneralDesc => 'general';

  @override
  String get paBadmintonGeneral => 'badminton';

  @override
  String get paBadmintonGeneralDesc => 'social singles and doubles, general';

  @override
  String get paBasketballGeneral => 'basketball';

  @override
  String get paBasketballGeneralDesc => 'general';

  @override
  String get paBicyclingGeneral => 'bicycling';

  @override
  String get paBicyclingGeneralDesc => 'general';

  @override
  String get paBicyclingMountainGeneral => 'bicycling, mountain';

  @override
  String get paBicyclingMountainGeneralDesc => 'general';

  @override
  String get paBicyclingStationaryGeneral => 'bicycling, stationary';

  @override
  String get paBicyclingStationaryGeneralDesc => 'general';

  @override
  String get paBilliardsGeneral => 'billiards';

  @override
  String get paBilliardsGeneralDesc => 'general';

  @override
  String get paBowlingGeneral => 'bowling';

  @override
  String get paBowlingGeneralDesc => 'general';

  @override
  String get paBoxingBag => 'boxing (punching bag)';

  @override
  String get paBoxingBagDesc => 'punching bag';

  @override
  String get paBoxingGeneral => 'boxing';

  @override
  String get paBoxingGeneralDesc => 'in ring, general';

  @override
  String get paBroomball => 'broomball';

  @override
  String get paBroomballDesc => 'general';

  @override
  String get paCalisthenicsGeneral => 'calisthenics';

  @override
  String get paCalisthenicsGeneralDesc =>
      'light or moderate effort, general (e.g., back exercises)';

  @override
  String get paCalisthenicsVigorous => 'calisthenics (vigorous)';

  @override
  String get paCalisthenicsVigorousDesc =>
      'vigorous effort (e.g., pushups, sit-ups, pull-ups, jumping jacks, burpees)';

  @override
  String get paCanoeingGeneral => 'canoeing';

  @override
  String get paCanoeingGeneralDesc => 'rowing, for pleasure, general';

  @override
  String get paCatch => 'football or baseball';

  @override
  String get paCatchDesc => 'playing catch';

  @override
  String get paCheerleading => 'cheerleading';

  @override
  String get paCheerleadingDesc => 'gymnastic moves, competitive';

  @override
  String get paChildrenGame => 'children\'s games';

  @override
  String get paChildrenGameDesc =>
      '(e.g., hopscotch, 4-square, dodgeball, playground apparatus, t-ball, tetherball, marbles, arcade games), moderate effort';

  @override
  String get paCircuitTraining => 'circuit training';

  @override
  String get paCircuitTrainingDesc =>
      'including kettlebells, some aerobic movement with minimal rest, vigorous intensity';

  @override
  String get paClimbingHillsNoLoadGeneral => 'climbing hills, no load';

  @override
  String get paClimbingHillsNoLoadGeneralDesc => 'no load';

  @override
  String get paCricket => 'cricket';

  @override
  String get paCricketDesc => 'batting, bowling, fielding';

  @override
  String get paCroquet => 'croquet';

  @override
  String get paCroquetDesc => 'general';

  @override
  String get paCrossCountrySkiing => 'cross-country skiing';

  @override
  String get paCrossCountrySkiingDesc => 'cross-country, general';

  @override
  String get paCurling => 'curling';

  @override
  String get paCurlingDesc => 'general';

  @override
  String get paDancingAerobicGeneral => 'aerobic';

  @override
  String get paDancingAerobicGeneralDesc => 'general';

  @override
  String get paDancingGeneral => 'general dancing';

  @override
  String get paDancingGeneralDesc =>
      'e.g. disco, folk, Irish step dancing, line dancing, polka, contra, country';

  @override
  String get paDartsWall => 'darts';

  @override
  String get paDartsWallDesc => 'wall or lawn';

  @override
  String get paDivingGeneral => 'diving';

  @override
  String get paDivingGeneralDesc => 'skindiving, scuba diving, general';

  @override
  String get paDivingSpringboardPlatform => 'springboard or platform diving';

  @override
  String get paDivingSpringboardPlatformDesc => 'springboard or platform';

  @override
  String get paEllipticalTrainer => 'elliptical trainer';

  @override
  String get paFencing => 'fencing';

  @override
  String get paFencingDesc => 'general';

  @override
  String get paFrisbee => 'frisbee playing';

  @override
  String get paFrisbeeDesc => 'general';

  @override
  String get paGeneralDesc => 'general';

  @override
  String get paGolfGeneral => 'golf';

  @override
  String get paGolfGeneralDesc => 'general';

  @override
  String get paGymnasticsGeneral => 'gymnastics';

  @override
  String get paGymnasticsGeneralDesc => 'general';

  @override
  String get paHackySack => 'hacky sack';

  @override
  String get paHackySackDesc => 'general';

  @override
  String get paHandballGeneral => 'handball';

  @override
  String get paHandballGeneralDesc => 'general';

  @override
  String get paHangGliding => 'hang gliding';

  @override
  String get paHangGlidingDesc => 'general';

  @override
  String get paHeadingBicycling => 'bicycling';

  @override
  String get paHeadingConditionalExercise => 'conditioning exercise';

  @override
  String get paHeadingDancing => 'dancing';

  @override
  String get paHeadingRunning => 'running';

  @override
  String get paHeadingSports => 'sports';

  @override
  String get paHeadingWalking => 'walking';

  @override
  String get paHeadingWaterActivities => 'water activities';

  @override
  String get paHeadingWinterActivities => 'winter activities';

  @override
  String get paHighIntensityIntervalExercise =>
      'high intensity interval exercise';

  @override
  String get paHighIntensityIntervalExerciseDesc => 'moderate effort';

  @override
  String get paHighIntensityIntervalExerciseVigorous =>
      'vigorous high intensity interval exercise';

  @override
  String get paHighIntensityIntervalExerciseVigorousDesc =>
      'burpees, mountain climbers, squat jumps, Tabata, vigorous effort';

  @override
  String get paHikingCrossCountry => 'hiking';

  @override
  String get paHikingCrossCountryDesc => 'cross country';

  @override
  String get paHockeyField => 'hockey, field';

  @override
  String get paHockeyFieldDesc => 'general';

  @override
  String get paHorseRidingGeneral => 'horseback riding';

  @override
  String get paHorseRidingGeneralDesc => 'general';

  @override
  String get paIceHockeyGeneral => 'ice hockey';

  @override
  String get paIceHockeyGeneralDesc => 'general';

  @override
  String get paIceSkatingGeneral => 'ice skating';

  @override
  String get paIceSkatingGeneralDesc => 'general';

  @override
  String get paJaiAlai => 'jai alai';

  @override
  String get paJaiAlaiDesc => 'general';

  @override
  String get paJoggingGeneral => 'jogging';

  @override
  String get paJoggingGeneralDesc => 'general';

  @override
  String get paJuggling => 'juggling';

  @override
  String get paJugglingDesc => 'general';

  @override
  String get paKayakingModerate => 'kayaking';

  @override
  String get paKayakingModerateDesc => 'moderate effort';

  @override
  String get paKickball => 'kickball';

  @override
  String get paKickballDesc => 'general';

  @override
  String get paLacrosse => 'lacrosse';

  @override
  String get paLacrosseDesc => 'general';

  @override
  String get paLawnBowling => 'lawn bowling';

  @override
  String get paLawnBowlingDesc => 'bocce ball, outdoor';

  @override
  String get paMartialArtsModerate => 'martial arts';

  @override
  String get paMartialArtsModerateDesc =>
      'different types, moderate pace (e.g., judo, jujitsu, karate, kick boxing, tae kwan do, tai-bo, Muay Thai boxing)';

  @override
  String get paMartialArtsSlower => 'martial arts (slower pace)';

  @override
  String get paMartialArtsSlowerDesc =>
      'different types, slower pace, novice performers, practice';

  @override
  String get paMotoCross => 'moto-cross';

  @override
  String get paMotoCrossDesc =>
      'off-road motor sports, all-terrain vehicle, general';

  @override
  String get paMountainClimbing => 'climbing';

  @override
  String get paMountainClimbingDesc => 'rock or mountain climbing';

  @override
  String get paNordicWalking => 'nordic walking';

  @override
  String get paOrienteering => 'orienteering';

  @override
  String get paOrienteeringDesc => 'general';

  @override
  String get paPaddleBoarding => 'paddle boarding';

  @override
  String get paPaddleBoardingDesc => 'standing';

  @override
  String get paPaddleBoat => 'paddle boat';

  @override
  String get paPaddleBoatDesc => 'general';

  @override
  String get paPaddleball => 'paddleball';

  @override
  String get paPaddleballDesc => 'casual, general';

  @override
  String get paPickleball => 'pickleball';

  @override
  String get paPilates => 'pilates';

  @override
  String get paPoloHorse => 'polo';

  @override
  String get paPoloHorseDesc => 'on horseback';

  @override
  String get paRacquetball => 'racquetball';

  @override
  String get paRacquetballDesc => 'general';

  @override
  String get paResistanceTraining => 'resistance training';

  @override
  String get paResistanceTrainingDesc =>
      'weight lifting, free weight, nautilus or universal';

  @override
  String get paResistanceTrainingVigorous => 'resistance training (vigorous)';

  @override
  String get paResistanceTrainingVigorousDesc =>
      'vigorous effort, powerlifting or bodybuilding';

  @override
  String get paRodeoSportGeneralModerate => 'rodeo sports';

  @override
  String get paRodeoSportGeneralModerateDesc => 'general, moderate effort';

  @override
  String get paRollerbladingLight => 'rollerblading';

  @override
  String get paRollerbladingLightDesc => 'in-line skating';

  @override
  String get paRopeJumpingGeneral => 'rope jumping';

  @override
  String get paRopeJumpingGeneralDesc =>
      'moderate pace, 100-120 skips/min, general, 2 foot skip, plain bounce';

  @override
  String get paRopeSkippingGeneral => 'rope skipping';

  @override
  String get paRopeSkippingGeneralDesc => 'general';

  @override
  String get paRowingMachine => 'rowing machine';

  @override
  String get paRugbyCompetitive => 'rugby';

  @override
  String get paRugbyCompetitiveDesc => 'union, team, competitive';

  @override
  String get paRugbyNonCompetitive => 'touch rugby';

  @override
  String get paRugbyNonCompetitiveDesc => 'touch, non-competitive';

  @override
  String get paRunningGeneral => 'running';

  @override
  String get paRunningGeneralDesc => 'general';

  @override
  String get paSailingGeneral => 'sailing';

  @override
  String get paSailingGeneralDesc =>
      'boat and board sailing, windsurfing, ice sailing, general';

  @override
  String get paShuffleboard => 'shuffleboard';

  @override
  String get paShuffleboardDesc => 'general';

  @override
  String get paSkateboardingGeneral => 'skateboarding';

  @override
  String get paSkateboardingGeneralDesc => 'general, moderate effort';

  @override
  String get paSkatingRoller => 'roller skating';

  @override
  String get paSkatingRollerDesc => 'general';

  @override
  String get paSkiingGeneral => 'skiing';

  @override
  String get paSkiingGeneralDesc => 'general';

  @override
  String get paSkiingWaterWakeboarding => 'water skiing';

  @override
  String get paSkiingWaterWakeboardingDesc => 'water or wakeboarding';

  @override
  String get paSkydiving => 'skydiving';

  @override
  String get paSkydivingDesc => 'skydiving, base jumping, bungee jumping';

  @override
  String get paSnorkeling => 'snorkeling';

  @override
  String get paSnorkelingDesc => 'general';

  @override
  String get paSnowShovingModerate => 'snow shoveling';

  @override
  String get paSnowShovingModerateDesc => 'by hand, moderate effort';

  @override
  String get paSnowshoeing => 'snowshoeing';

  @override
  String get paSoccerGeneral => 'soccer';

  @override
  String get paSoccerGeneralDesc => 'casual, general';

  @override
  String get paSoftballBaseballGeneral => 'softball / baseball';

  @override
  String get paSoftballBaseballGeneralDesc => 'fast or slow pitch, general';

  @override
  String get paSquashGeneral => 'squash';

  @override
  String get paSquashGeneralDesc => 'general';

  @override
  String get paStairTreadmillErgometer => 'stair-treadmill ergometer';

  @override
  String get paStretching => 'stretching';

  @override
  String get paStretchingDesc => 'mild, general';

  @override
  String get paSurfing => 'surfing';

  @override
  String get paSurfingDesc => 'body or board, general';

  @override
  String get paSwimmingGeneral => 'swimming';

  @override
  String get paSwimmingGeneralDesc =>
      'treading water, moderate effort, general';

  @override
  String get paTableTennisGeneral => 'table tennis';

  @override
  String get paTableTennisGeneralDesc => 'table tennis, ping pong';

  @override
  String get paTaiChiQiGongGeneral => 'tai chi, qi gong';

  @override
  String get paTaiChiQiGongGeneralDesc => 'general';

  @override
  String get paTennisGeneral => 'tennis';

  @override
  String get paTennisGeneralDesc => 'general';

  @override
  String get paTrackField1 => 'track and field (throws)';

  @override
  String get paTrackField1Desc => '(e.g. shot, discus, hammer throw)';

  @override
  String get paTrackField2 => 'track and field (jumps and javelin)';

  @override
  String get paTrackField2Desc =>
      '(e.g. high jump, long jump, triple jump, javelin, pole vault)';

  @override
  String get paTrackField3 => 'track and field (hurdles)';

  @override
  String get paTrackField3Desc => '(e.g. steeplechase, hurdles)';

  @override
  String get paTrampolineLight => 'trampoline';

  @override
  String get paTrampolineLightDesc => 'recreational';

  @override
  String get paTreadmillRunning => 'running on treadmill';

  @override
  String get paTreadmillRunningDesc => 'on treadmill, general';

  @override
  String get paUnicyclingGeneral => 'unicycling';

  @override
  String get paUnicyclingGeneralDesc => 'general';

  @override
  String get paVolleyballGeneral => 'volleyball';

  @override
  String get paVolleyballGeneralDesc =>
      'non-competitive, 6 - 9 member team, general';

  @override
  String get paWalkingForPleasure => 'walking';

  @override
  String get paWalkingForPleasureDesc => 'for pleasure';

  @override
  String get paWalkingTheDog => 'walking the dog';

  @override
  String get paWalkingTheDogDesc => 'general';

  @override
  String get paWallyball => 'wallyball';

  @override
  String get paWallyballDesc => 'general';

  @override
  String get paWaterAerobics => 'water exercise';

  @override
  String get paWaterAerobicsDesc => 'water aerobics, water calisthenics';

  @override
  String get paWaterPolo => 'water polo';

  @override
  String get paWaterPoloDesc => 'general';

  @override
  String get paWaterVolleyball => 'water volleyball';

  @override
  String get paWaterVolleyballDesc => 'general';

  @override
  String get paWateraerobicsCalisthenics => 'water aerobics';

  @override
  String get paWateraerobicsCalisthenicsDesc =>
      'water aerobics, water calisthenics';

  @override
  String get paWrestling => 'wrestling';

  @override
  String get paWrestlingDesc => 'general';

  @override
  String get paYoga => 'yoga';

  @override
  String get paYogaDesc => 'general, hatha';

  @override
  String get palActiveDescriptionLabel =>
      'Mostly standing or walking in job and active free time activities';

  @override
  String get palActiveLabel => 'Active';

  @override
  String get palLowActiveDescriptionLabel =>
      'e.g. sitting or standing in job and light free time activities';

  @override
  String get palLowLActiveLabel => 'Low Active';

  @override
  String get palSedentaryDescriptionLabel =>
      'e.g. office job and mostly sitting free time activities';

  @override
  String get palSedentaryLabel => 'Sedentary';

  @override
  String get palVeryActiveDescriptionLabel =>
      'Mostly walking, running or carrying weight in job and active free time activities';

  @override
  String get palVeryActiveLabel => 'Very Active';

  @override
  String get pasteCodeHint => 'Paste the shared meal code here';

  @override
  String get pasteCodeLabel => 'Paste code';

  @override
  String get per100gmlLabel => 'Per 100g/ml';

  @override
  String get perServingLabel => 'Per Serving';

  @override
  String get phosphorusLabel => 'phosphorus';

  @override
  String get polyunsaturatedFatLabel => 'polyunsaturated fat';

  @override
  String get potassiumLabel => 'potassium';

  @override
  String get privacyPolicyLabel => 'Privacy policy';

  @override
  String get profileLabel => 'Profile';

  @override
  String get profileTargetWeightClearAction => 'Clear';

  @override
  String get profileTargetWeightLabel => 'Target weight';

  @override
  String get profileTargetWeightNotSetLabel => 'Not set';

  @override
  String get profileTargetWeightReached => 'You\'ve reached your target';

  @override
  String profileTargetWeightToGo(String value) {
    return '$value to your target';
  }

  @override
  String get profileWeightHistoryTitle => 'Weight history';

  @override
  String get proteinLabel => 'protein';

  @override
  String get proteinLabelShort => 'p';

  @override
  String get quantityLabel => 'Quantity';

  @override
  String quickAddAddedSnack(String mealType) {
    return 'Added to $mealType';
  }

  @override
  String get quickAddBottomSheetTitle => 'Quick add';

  @override
  String get quickAddCardLabel => 'Quick add';

  @override
  String get quickAddCarbsHint => 'Carbs (g, optional)';

  @override
  String get quickAddDefaultName => 'Quick add';

  @override
  String get quickAddEnergyLabelKcal => 'Energy (kcal)';

  @override
  String get quickAddEnergyLabelKj => 'Energy (kJ)';

  @override
  String get quickAddFatHint => 'Fat (g, optional)';

  @override
  String get quickAddProteinHint => 'Protein (g, optional)';

  @override
  String get quickAddSubmitLabel => 'Add';

  @override
  String get quickAddTitleHint => 'Title';

  @override
  String get readLabel => 'I have read and accept the privacy policy.';

  @override
  String get recentlyAddedLabel => 'Recently';

  @override
  String get recipeAddIngredientLabel => 'Add Ingredient';

  @override
  String get recipeDeleteConfirmContent =>
      'Past diary entries logged from this recipe will be kept.';

  @override
  String get recipeDeleteConfirmTitle => 'Delete recipe?';

  @override
  String get recipeDescriptionLabel => 'Description (optional)';

  @override
  String get recipeImageLabel => 'Add a photo';

  @override
  String get recipeImagePickFromGallery => 'Choose from gallery';

  @override
  String get recipeImageRemove => 'Remove photo';

  @override
  String get recipeImageReplace => 'Replace photo';

  @override
  String get recipeImageTakePhoto => 'Take photo';

  @override
  String get recipeIngredientAmountLabel => 'Amount';

  @override
  String recipeIngredientCountLabel(int count) {
    return '$count ingredient(s)';
  }

  @override
  String get recipeIngredientUnitLabel => 'Unit';

  @override
  String get recipeIngredientsLabel => 'Ingredients';

  @override
  String get recipeInvalidTotalWeightLabel =>
      'Total weight must be greater than zero';

  @override
  String get recipeLogCtaLabel => 'Log this Recipe';

  @override
  String get recipeNameLabel => 'Recipe name';

  @override
  String get recipeNameRequiredLabel => 'Recipe needs a name';

  @override
  String get recipeNeedsIngredientsLabel => 'Add at least one ingredient';

  @override
  String get recipeNoIngredientsLabel => 'No ingredients yet';

  @override
  String get recipeNutritionPer100Label => 'Per 100 g';

  @override
  String get recipeNutritionPreviewLabel => 'Nutrition (total)';

  @override
  String get recipeSaveErrorLabel => 'Could not save recipe.';

  @override
  String get recipeSaveForLaterDescription =>
      'Turn this on to keep this meal in your saved list for next time. Leave it off for a one-off you won\'t eat again.';

  @override
  String get recipeSaveForLaterLabel => 'Save for next time';

  @override
  String get recipeSaveLabel => 'Save Recipe';

  @override
  String get recipeServingsCountHelper =>
      'Lets you log this recipe by serving instead of grams.';

  @override
  String get recipeServingsCountLabel => 'Servings (optional)';

  @override
  String get recipeTagsHelper => 'Comma-separated, e.g. \"breakfast, vegan\"';

  @override
  String get recipeTagsLabel => 'Tags';

  @override
  String get recipeTotalWeightCalculatedHelper =>
      'Calculated from ingredients. Liquids approximated as 1 ml ≈ 1 g.';

  @override
  String get recipeTotalWeightManualHelper =>
      'Entered manually, so changing ingredients won\'t change it.';

  @override
  String get recipeTotalWeightLabel => 'Total weight (g)';

  @override
  String get recipeTotalWeightUseIngredientTotalButton =>
      'Use ingredient total';

  @override
  String get recipesEmptyHint =>
      'Build a meal from multiple ingredients and reuse it like any other food.';

  @override
  String get recipesEmptyLabel => 'No recipes yet';

  @override
  String get recipesFilterAllLabel => 'All';

  @override
  String get recipesLabel => 'Recipes';

  @override
  String get recipesLoadErrorLabel =>
      'Could not load recipes. Try again later.';

  @override
  String get reportErrorDialogText =>
      'Do you want to report an error to the developer?';

  @override
  String get retryLabel => 'Retry';

  @override
  String get saturatedFatLabel => 'saturated fat';

  @override
  String get scanProductLabel => 'Scan Product';

  @override
  String get scannerManualEntryButton => 'Type code manually';

  @override
  String get scannerManualEntryCancel => 'Cancel';

  @override
  String get scannerManualEntryDialogTitle => 'Enter barcode';

  @override
  String get scannerManualEntryFieldHint => '8 to 14 digits';

  @override
  String get scannerManualEntryInvalid =>
      'That barcode doesn\'t look valid. Please check the digits and try again.';

  @override
  String get scannerManualEntrySubmit => 'Look up';

  @override
  String get searchDefaultLabel => 'Please enter a search word';

  @override
  String get searchFoodPage => 'Food';

  @override
  String get searchLabel => 'Search';

  @override
  String get searchProductsPage => 'Products';

  @override
  String get searchResultsLabel => 'Search results';

  @override
  String get selectGenderDialogLabel => 'Select Gender';

  @override
  String get selectHeightDialogLabel => 'Select Height';

  @override
  String get selectPalCategoryLabel => 'Select Activity Level';

  @override
  String get selectWeightDialogLabel => 'Select Weight';

  @override
  String selectionCountLabel(int count) {
    return '$count selected';
  }

  @override
  String get sendCrashReports => 'Send crash reports';

  @override
  String get servingLabel => 'Serving';

  @override
  String get servingSizeLabelImperial => 'One serving (oz/fl oz)';

  @override
  String get servingSizeLabelMetric => 'One serving';

  @override
  String get settingAboutLabel => 'About';

  @override
  String get settingFeedbackLabel => 'Feedback';

  @override
  String get settingsCalciumGoalDescription =>
      'Daily calcium target in milligrams. Default reference is 1000mg.';

  @override
  String get settingsCalciumGoalLabel => 'Calcium goal';

  @override
  String get settingsCaloriesTaperDescription =>
      'Reduces the daily deficit gradually so the last few kg don\'t feel like a wall.';

  @override
  String get settingsCaloriesTaperLabel =>
      'Adjust calorie goal as you approach target';

  @override
  String get settingsCustomMealsLabel => 'Custom Meals';

  @override
  String get settingsDayStartDescription =>
      'Choose the hour at which your day begins. Meals and activities logged before this hour count toward the previous day — useful if you work nights or eat late.';

  @override
  String settingsDayStartHourLabel(int hour) {
    return '$hour:00';
  }

  @override
  String get settingsDayStartHoursPickerLabel => 'Hours';

  @override
  String get settingsDayStartLabel => 'Day starts at';

  @override
  String get settingsDayStartMinutesPickerLabel => 'Minutes';

  @override
  String settingsDayStartTimeLabel(int hour, String minute) {
    return '$hour:$minute';
  }

  @override
  String get settingsDisclaimerLabel => 'Disclaimer';

  @override
  String get settingsDistanceLabel => 'Distance';

  @override
  String get settingsEnergyUnitLabel => 'Energy unit';

  @override
  String get settingsFibreGoalDescription =>
      'Daily fibre target in grams. Default varies by age and gender (21g to 38g).';

  @override
  String get settingsFibreGoalLabel => 'Fibre goal';

  @override
  String get settingsImperialLabel => 'Imperial (lbs, ft, oz)';

  @override
  String get settingsKcalAdjustmentLabel => 'Daily kcal adjustment';

  @override
  String get settingsKjAdjustmentLabel => 'Daily kJ adjustment';

  @override
  String get settingsKcalGoalInfoLabel => 'How your goal is calculated';

  @override
  String get settingsIronGoalDescription =>
      'Daily iron target in milligrams. Default varies by gender (8mg male, 18mg female, 14mg otherwise).';

  @override
  String get settingsIronGoalLabel => 'Iron goal';

  @override
  String get settingsCategoryAbout => 'About';

  @override
  String get settingsCategoryAppearance => 'Appearance';

  @override
  String get settingsCategoryData => 'Data';

  @override
  String get settingsCategoryDisplay => 'Display';

  @override
  String get settingsCategoryGoals => 'Goals & nutrition';

  @override
  String get settingsCategoryUnits => 'Units & energy';

  @override
  String get settingsLabel => 'Settings';

  @override
  String get settingsLanguageLabel => 'Language';

  @override
  String get settingsMaterialYouTitle => 'Use system colours';

  @override
  String get settingsMaterialYouSubtitle =>
      'Match your wallpaper accent on Android 12 and newer.';

  @override
  String get settingsAccentColourTitle => 'Accent colour';

  @override
  String get settingsAccentSubtitleMaterialYou => 'Material You';

  @override
  String get settingsAccentSubtitleCustom => 'Custom';

  @override
  String get settingsAccentSubtitleDefault => 'Default';

  @override
  String get settingsAccentPresetsHeader => 'Pick a colour';

  @override
  String get settingsAccentCustomColour => 'Custom colour…';

  @override
  String get settingsAccentCustomSubtitle =>
      'Open the hue picker for a precise choice';

  @override
  String get settingsAccentHexLabel => 'Hex code';

  @override
  String get settingsAccentHexInvalid =>
      'That hex code doesn’t look right — six digits, 0-9 and A-F.';

  @override
  String get settingsAccentHueTitle => 'Accent colour';

  @override
  String get settingsAccentHueDisabledHint =>
      'Turn off system colours to choose a custom accent.';

  @override
  String get settingsAccentHueReset => 'Reset';

  @override
  String get settingsMacroSplitLabel => 'Macro split';

  @override
  String get settingsLicensesLabel => 'Licenses';

  @override
  String get settingsMagnesiumGoalDescription =>
      'Daily magnesium target in milligrams. Default varies by gender (400mg male, 310mg female, 355mg otherwise).';

  @override
  String get settingsMagnesiumGoalLabel => 'Magnesium goal';

  @override
  String get settingsMassLabel => 'Mass';

  @override
  String get settingsMetricLabel => 'Metric (kg, cm, ml)';

  @override
  String get settingsNotificationsLabel => 'Daily Reminder';

  @override
  String settingsNotificationsTimeLabel(String time) {
    return 'Reminder time: $time';
  }

  @override
  String get settingsNutrientGoalsHint =>
      'Personal targets for every nutrient on the daily panel. The diary uses these in place of the default daily references whenever you set one.';

  @override
  String get settingsNutrientGoalsLabel => 'Nutrient goals';

  @override
  String get settingsNutrientsHelp =>
      'Choose which nutrients are visible on the daily panel. Hidden ones can be turned back on at any time.';

  @override
  String get settingsNutrientsLabel => 'Nutrients';

  @override
  String get settingsNutrientsSubtitle =>
      'Pick which nutrients appear on the diary panel';

  @override
  String get settingsPerMealKcalShareBreakfast => 'Breakfast';

  @override
  String get settingsPerMealKcalShareDescription =>
      'Split your daily kcal goal across breakfast, lunch, dinner, and snacks. The shares must add up to 100%.';

  @override
  String get settingsPerMealKcalShareDinner => 'Dinner';

  @override
  String get settingsPerMealKcalShareLabel => 'Per-meal kcal share';

  @override
  String get settingsPerMealKcalShareLunch => 'Lunch';

  @override
  String get settingsPerMealKcalShareSnack => 'Snack';

  @override
  String get settingsPotassiumGoalDescription =>
      'Daily potassium target in milligrams. Default reference is 3500mg.';

  @override
  String get settingsPotassiumGoalLabel => 'Potassium goal';

  @override
  String get settingsPrivacySettings => 'Privacy Settings';

  @override
  String get settingsDemoPrivacyNote =>
      'Crash reporting is unavailable while you are viewing sample data. Set up your own profile first.';

  @override
  String get settingsReportErrorLabel => 'Report Error';

  @override
  String get settingsSaturatedFatGoalDescription =>
      'Daily saturated fat cap in grams. Default reference is 20g.';

  @override
  String get settingsSaturatedFatGoalLabel => 'Saturated fat goal';

  @override
  String get settingsShowActivityTracking => 'Show Activity Tracking';

  @override
  String get settingsShowMealMacros => 'Show Meal Macros';

  @override
  String get settingsShowMicronutrientsLabel => 'Show Micronutrients';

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
      'Daily sodium cap in milligrams. Default reference is 2300mg.';

  @override
  String get settingsSodiumGoalLabel => 'Sodium goal';

  @override
  String get settingsSourceCodeLabel => 'Source Code';

  @override
  String get settingsSourcesLabel => 'Sources & References';

  @override
  String get settingsSugarsGoalDescription =>
      'Daily sugars cap in grams. Default reference is 50g.';

  @override
  String get settingsSugarsGoalLabel => 'Sugars goal';

  @override
  String get settingsSystemLabel => 'System';

  @override
  String get settingsThemeDarkLabel => 'Dark';

  @override
  String get settingsThemeLabel => 'Theme';

  @override
  String get settingsThemeLightLabel => 'Light';

  @override
  String get settingsThemeSystemDefaultLabel => 'System default';

  @override
  String get settingsUnitsLabel => 'Units';

  @override
  String get settingsFoodUnitsLabel => 'Food units';

  @override
  String get settingsHeightUnitsLabel => 'Height units';

  @override
  String get settingsBodyWeightUnitLabel => 'Body weight unit';

  @override
  String get settingsFoodUnitsMetric => 'Metric (g, kg, ml, l)';

  @override
  String get settingsFoodUnitsImperial => 'Imperial (lbs, oz, fl oz)';

  @override
  String get settingsHeightUnitsMetric => 'Metric (mm, cm, m)';

  @override
  String get settingsHeightUnitsImperial => 'Imperial (ft, in)';

  @override
  String get settingsVitaminB12GoalDescription =>
      'Daily vitamin B12 target in micrograms. Default reference is 2.4µg.';

  @override
  String get settingsVitaminB12GoalLabel => 'Vitamin B12 goal';

  @override
  String get settingsVitaminDGoalDescription =>
      'Daily vitamin D target in micrograms. Default reference is 15µg.';

  @override
  String get settingsVitaminDGoalLabel => 'Vitamin D goal';

  @override
  String get settingsVolumeLabel => 'Volume';

  @override
  String get shareActivityLabel => 'Share workout';

  @override
  String get shareCodeErrorLabel =>
      'Couldn\'t share the code. Try again or copy it instead.';

  @override
  String get shareCodeLabel => 'Share code';

  @override
  String get shareFoodLabel => 'Share food';

  @override
  String get shareMealLabel => 'Share meal';

  @override
  String get shareQrTooLargeLabel =>
      'This code is too large for a QR image. Copy or share the code as text instead.';

  @override
  String get shareQrUnavailableLabel =>
      'Couldn\'t create a QR image. Copy or share the code as text instead.';

  @override
  String get shareRecipeLabel => 'Share recipe';

  @override
  String get snackExample => 'e.g. apple, ice cream, chocolate ...';

  @override
  String get snackLabel => 'Snack';

  @override
  String get sodiumLabel => 'sodium';

  @override
  String get sourcesActivityDescription =>
      'Calories burned during an activity are estimated as MET × body weight (kg) × duration (hours), using values from the Adult Compendium of Physical Activities.';

  @override
  String get sourcesActivityTitle => 'Activity calories (MET values)';

  @override
  String get sourcesBmiDescription =>
      'BMI is computed as weight (kg) divided by height squared (m²). The health categories (underweight, normal, pre-obesity, obesity class I–III) follow the World Health Organization\'s adult BMI classification.';

  @override
  String get sourcesBmiTitle => 'Body Mass Index (BMI)';

  @override
  String get sourcesEnergyDescription =>
      'Daily calorie targets, basal metabolic rate, and physical activity coefficients use the equations from the Institute of Medicine. Source: Institute of Medicine (2005). Dietary Reference Intakes for Energy, Carbohydrate, Fiber, Fat, Fatty Acids, Cholesterol, Protein, and Amino Acids, Chapter 5 and Table 5-5.';

  @override
  String get sourcesEnergyTitle => 'Energy needs (TDEE, BMR & activity level)';

  @override
  String get sourcesIconTooltip => 'View sources';

  @override
  String get sourcesMacrosDescription =>
      'The default split of 60% carbohydrates, 25% fat, and 15% protein falls within the population nutrient intake ranges published by the WHO. You can adjust this in Settings → Calculations. Source: WHO Technical Report Series 916 (2003), Diet, Nutrition and the Prevention of Chronic Diseases.';

  @override
  String get sourcesMacrosTitle => 'Macronutrient distribution';

  @override
  String get sourcesNonBinaryDescription =>
      'Energy-expenditure research has historically used binary sex categories, so there is no single validated TDEE formula for non-binary people. OpenNutriTracker therefore lets you choose between an averaged reference, an estrogen-typical reference, or a testosterone-typical reference under Settings → Calculations. If an accurate number genuinely matters for your care, please speak to a clinician familiar with your hormone status.';

  @override
  String get sourcesNutrientReferenceTitle => 'Nutrient reference intakes';

  @override
  String get sourcesNutrientReferenceDescription =>
      'Daily reference amounts shown on the diary nutrient panel come from the Institute of Medicine\'s Dietary Reference Intakes summary, which covers per-nutrient targets for adults.';

  @override
  String get sourcesNonBinaryTitle => 'Non-binary calorie estimation';

  @override
  String get sourcesOpenSourceLabel => 'View source';

  @override
  String get sourcesScreenIntro =>
      'OpenNutriTracker uses well-established, peer-reviewed methodologies for every calculation it shows. The citations below link to the original sources so you can verify any number yourself.';

  @override
  String get sugarLabel => 'sugar';

  @override
  String get suggestedLabel => 'Suggested';

  @override
  String get suppliedLabel => 'supplied';

  @override
  String get transFatLabel => 'trans fat';

  @override
  String get unitLabel => 'Unit';

  @override
  String get vitaminALabel => 'vitamin A';

  @override
  String get vitaminB12Label => 'vitamin B12';

  @override
  String get vitaminB6Label => 'vitamin B6';

  @override
  String get vitaminCLabel => 'vitamin C';

  @override
  String get vitaminDLabel => 'vitamin D';

  @override
  String get warningLabel => 'Warning';

  @override
  String weeklyWeightGoalKgPerWeek(String rate) {
    return '$rate kg/week';
  }

  @override
  String get weeklyWeightGoalLabel => 'Weekly rate';

  @override
  String weeklyWeightGoalLbsPerWeek(String rate) {
    return '$rate lbs/week';
  }

  @override
  String get weeklyWeightGoalNoneLabel => 'Not set';

  @override
  String get weightHistoryAddEntry => 'Add entry';

  @override
  String get weightHistoryChartEmptyState =>
      'Log at least two days to see your trend.';

  @override
  String get weightHistoryDateLabel => 'Date';

  @override
  String get weightHistoryNoEntries =>
      'No weight readings yet. Add your first one to start tracking a trend.';

  @override
  String get weightHistoryNoteLabel => 'Note (optional)';

  @override
  String get weightHistoryWeightLabel => 'Weight';

  @override
  String get weightLabel => 'Weight';

  @override
  String yearsLabel(int age) {
    return '$age years';
  }

  @override
  String logWaterAmountLabel(int amount) {
    return 'Add $amount ml';
  }

  @override
  String logWaterAmountLabelFlOz(int amount) {
    return 'Add $amount fl.oz';
  }

  @override
  String get logWaterDialogTitle => 'Log water intake';

  @override
  String get logWaterNothingToUndoLabel => 'Nothing to undo';

  @override
  String get logWaterUndoLabel => 'Undo last';

  @override
  String get mlLabel => 'ml';

  @override
  String get settingsWaterGoalDescription =>
      'Used by the water chip on the home screen.';

  @override
  String get settingsWaterGoalLabel => 'Daily water goal';

  @override
  String waterChipLabel(int current, int goal) {
    return '$current / $goal ml';
  }

  @override
  String waterChipLabelFlOz(int current, int goal) {
    return '$current / $goal fl.oz';
  }

  @override
  String get zincLabel => 'zinc';

  @override
  String get profileFastingEntry => 'Fasting timer';

  @override
  String get fastingTitle => 'Fasting timer';

  @override
  String get fastingSubtitle =>
      'A simple timer for tracking time between meals. No streaks, no targets, just the clock.';

  @override
  String get fastingWarningTitle => 'Before you start';

  @override
  String get fastingWarningBody =>
      'Tracking fasting time can be helpful for some people and distressing for others, especially anyone with a history of disordered eating. If that\'s you, please look after yourself first. Support is available from BEAT (UK) and NEDA (US).';

  @override
  String get fastingWarningDecline => 'Not for me';

  @override
  String get fastingWarningAccept => 'I understand, enable timer';

  @override
  String get fastingPresetCustom => 'Custom';

  @override
  String get fastingStart => 'Start timer';

  @override
  String get fastingCancel => 'End fast';

  @override
  String get fastingCancelConfirmTitle => 'End fast now?';

  @override
  String get fastingCancelConfirmBody => 'This will close the current session.';

  @override
  String get fastingComplete => 'Session complete';

  @override
  String get fastingLinkBeat => 'BEAT (UK)';

  @override
  String get fastingLinkNeda => 'NEDA (US)';

  @override
  String get fastingElapsedLabel => 'Elapsed';

  @override
  String fastingRemainingValue(String value) {
    return '$value remaining';
  }

  @override
  String fastingTargetValue(String value) {
    return 'Target: $value';
  }

  @override
  String get hoursLabel => 'hours';

  @override
  String get dialogCloseLabel => 'Close';

  @override
  String get customMealsRowMoreTooltip => 'More actions';

  @override
  String get customMealsMergeAction => 'Merge with another custom food';

  @override
  String get customMealsMergePickerTitle =>
      'Pick the custom food to merge with';

  @override
  String get customMealsMergeChooseSurvivorTitle => 'Which one stays?';

  @override
  String get customMealsMergeContinueAction => 'Continue';

  @override
  String get customMealsMergeConfirmTitle => 'Merge custom foods?';

  @override
  String customMealsMergeConfirmContent(String loser, String winner) {
    return 'This will replace all entries logged with $loser so they show $winner instead, and remove $loser from your custom foods. This can\'t be undone.';
  }

  @override
  String get customMealsMergeConfirmAction => 'Merge';

  @override
  String customMealsMergeSuccessSnackbarOne(String winner) {
    return 'Merged — $winner now has 1 logged entry.';
  }

  @override
  String customMealsMergeSuccessSnackbarOther(int count, String winner) {
    return 'Merged — $winner now has $count logged entries.';
  }

  @override
  String fastingHomeChipBody(String remaining) {
    return 'Fasting · $remaining left';
  }

  @override
  String get fastingNotificationChannelName => 'Fasting timer';

  @override
  String get fastingNotificationChannelDescription =>
      'One-off pings when a fasting session reaches its target.';

  @override
  String get fastingNotificationCompleteTitle => 'Fasting session complete';

  @override
  String get fastingNotificationCompleteBody =>
      'Your target time has been reached.';

  @override
  String get profileImageLabel => 'Add a photo';

  @override
  String get profileImageReplace => 'Change photo';

  @override
  String get profileImageRemove => 'Remove photo';

  @override
  String get switchProfileLabel => 'Switch profile';

  @override
  String get addProfileLabel => 'Add profile';

  @override
  String get manageProfilesLabel => 'Manage profiles';

  @override
  String get editProfileTitle => 'Edit profile';

  @override
  String get profileNameLabel => 'Name';

  @override
  String get profileNameHint => 'Profile name';

  @override
  String get defaultProfileName => 'Profile 1';

  @override
  String get profileActiveLabel => 'Active';

  @override
  String get deleteProfileConfirmTitle => 'Delete profile?';

  @override
  String get deleteProfileConfirmContent =>
      'This permanently deletes the profile and all of its data and cannot be undone.';

  @override
  String get copyToProfileLabel => 'Copy to profile';

  @override
  String get copiedToProfileSnackbar => 'Meal copied to profile';

  @override
  String get copyActionLabel => 'Copy';

  @override
  String get quickAddActivityTitleLabel => 'Quick add activity';

  @override
  String get quickAddActivityDurationLabel => 'Duration (min, optional)';

  @override
  String get quickAddActivityEnergyLabelKcal => 'Energy burned (kcal)';

  @override
  String get quickAddActivityEnergyLabelKj => 'Energy burned (kJ)';

  @override
  String get quickAddActivityAddedSnack => 'Activity added';

  @override
  String get quickAddActivityNameLabel => 'Name (optional)';

  @override
  String get scannerLockOrientationTooltip => 'Lock to portrait';

  @override
  String get scannerUnlockOrientationTooltip => 'Allow rotation';

  @override
  String get bulkAddTitle => 'Add several items';

  @override
  String get bulkAddInputHint => '2 eggs, 100g toast, black coffee';

  @override
  String get bulkAddParseLabel => 'Find foods';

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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Log $count items',
      one: 'Log 1 item',
    );
    return '$_temp0';
  }

  @override
  String get bulkAddNoMatchLabel => 'Couldn\'t match this item';

  @override
  String get bulkAddUncertainLabel => 'Check this match';

  @override
  String get bulkAddSkipLabel => 'Skip';

  @override
  String get bulkAddIncludeLabel => 'Include';

  @override
  String get bulkAddChooseFoodLabel => 'Choose another food';

  @override
  String get bulkAddNothingToLogLabel => 'Nothing to log yet';

  @override
  String get bulkAddSearchFailedLabel => 'Couldn\'t search for these foods';

  @override
  String get bulkAddCheckAmountLabel => 'Check the unit for this amount';

  @override
  String get bulkAddDefaultAmountLabel => 'Amount not stated';

  @override
  String bulkAddErrorInvalidName(int number) {
    return 'Item $number: not a valid food name';
  }

  @override
  String bulkAddErrorQuantityTooSmall(int number) {
    return 'Item $number: quantity must be greater than 0';
  }

  @override
  String bulkAddErrorQuantityTooLarge(int number, int bound) {
    return 'Item $number: quantity must be $bound or less';
  }

  @override
  String get bulkAddRowQuantityInvalid =>
      'Enter a number with at most two decimals';

  @override
  String get bulkAddRowQuantityTooSmall => 'Quantity must be greater than 0';

  @override
  String bulkAddRowQuantityTooLarge(int bound) {
    return 'Quantity must be $bound or less';
  }

  @override
  String get settingsAiAssistLabel => 'AI meal assistance';

  @override
  String get settingsAiAssistNotConfiguredLabel => 'Off — no key saved';

  @override
  String get settingsAiAssistOnLabel => 'On';

  @override
  String get settingsAiAssistPausedLabel => 'Paused — key saved';

  @override
  String get settingsAiAssistEnabledLabel => 'Use AI assistance';

  @override
  String get aiAssistExperimentalLabel => 'Experimental';

  @override
  String get aiAssistExperimentalNote =>
      'This feature may change or be removed, and the providers and models offered may change with it.';

  @override
  String get aiConsentTitle => 'Before you turn this on';

  @override
  String get bulkAddModelHintLabel => 'A model can read this for you';

  @override
  String get bulkAddModelHintKeyLabel => 'With your own API key';

  @override
  String get aiConsentChangeProviderNote =>
      'You can change provider later. Each provider\'s terms are shown in Settings, and nothing you type or photograph is sent until you use the feature.';

  @override
  String get aiConsentOwnServerCheckNote =>
      'Saving your server\'s address also asks it which models it offers, and runs one setup check — a fixed example line and a sample photograph of ours, never anything of yours.';

  @override
  String get aiConsentAgreeLabel => 'I UNDERSTAND';

  @override
  String get aiAssistDisclosureCommon =>
      'Your diary and your profile are never sent. Nutrition values always come from the food databases, never from the model. The key is stored on this device only: OpenNutriTracker never sees it and does not pay for its use.';

  @override
  String get aiAssistDisclosureAnthropic =>
      'With a key saved, the text you type on the multi-item add screen — and any photo you choose to read there — is sent to Anthropic. Photos are sent for that one request and never saved.';

  @override
  String get aiAssistDisclosureOpenRouter =>
      'With a key saved, the text you type on the multi-item add screen — and any photo you choose to read there — is sent to OpenRouter, which forwards it to the provider serving your chosen model. OpenRouter also forwards an account-level identity to that provider on every request, and this cannot be switched off. It does not keep your content beyond routing the request, except as required for abuse detection, security, billing or legal compliance. The vendor serving your model keeps what it receives under its own policy.';

  @override
  String get aiAssistDisclosureOpenAI =>
      'With a key saved, the text you type on the multi-item add screen — and any photo you choose to read there — is sent to OpenAI. OpenAI keeps what you send for up to 30 days to monitor for abuse, and longer if the law requires it or it is reasonably necessary to protect its services or a third party from harm.';

  @override
  String get aiAssistProviderOwnServerLabel => 'Your own server';

  @override
  String get aiAssistEndpointFieldLabel => 'Server address';

  @override
  String get aiAssistModelFieldLabel => 'Model name';

  @override
  String aiAssistDisclosureOwnServerSecure(String host) {
    return 'With an address saved, the text you type on the multi-item add screen, and any photo you choose to read there, is sent to $host — a server you run. No third party receives it, and the project has no relationship with that machine and can promise nothing about what it keeps. The connection is encrypted.';
  }

  @override
  String aiAssistDisclosureOwnServerPlaintext(String host) {
    return 'With an address saved, the text you type on the multi-item add screen, and any photo you choose to read there, is sent to $host — a server you run. No third party receives it, and the project has no relationship with that machine and can promise nothing about what it keeps. This address is plain HTTP, so the connection is not encrypted: anything on the network between this phone and that server can read what is sent.';
  }

  @override
  String aiAssistDisclosureOwnServerGemini(String host) {
    return 'With an address saved, the text you type on the multi-item add screen, and any photo you choose to read there, is sent to Google\'s Gemini API at $host. This is not a server you run: Google receives it, and the project has no relationship with Google. On unpaid Gemini API use, Google may use what you send to improve its products and machine learning, and human reviewers may read it. On paid use, and on all use in the EEA, Switzerland and the UK, Google does not use it to improve its products, but logs it for a limited time to detect misuse.';
  }

  @override
  String get aiAssistEndpointInvalidLabel =>
      'Enter an address starting with http:// or https://';

  @override
  String get aiAssistModelRequiredLabel =>
      'Name the model this server should use.';

  @override
  String get aiAssistEndpointPublicPlaintextLabel =>
      'That address is public and unencrypted, so requests to it are refused. Use https, or a private address.';

  @override
  String get aiAssistProbeSectionLabel => 'Setup check';

  @override
  String aiAssistProbeRunningLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: 'a minute',
    );
    return 'Checking this server. The two checks run one after the other, so allow up to $_temp0 — you can close this, and the answer will be here when you come back.';
  }

  @override
  String get aiAssistProbeCheckLabel => 'Check this server';

  @override
  String get aiAssistProbeTextLabel => 'Meal text';

  @override
  String get aiAssistProbePhotoLabel => 'Photos';

  @override
  String get aiAssistProbePassedLabel =>
      'Checked — this server answered with items.';

  @override
  String get aiAssistProbeUnknownLabel => 'Not checked yet.';

  @override
  String get aiAssistProbeNoAnswerLabel =>
      'Checked — no answer came back, so nothing was learned about this server. Try again when it is awake and reachable.';

  @override
  String get aiAssistProbeTextFailedLabel =>
      'Checked — this model answered with no items. Typed meals are still read by the offline parser, and you can still try it.';

  @override
  String get aiAssistProbePhotoFailedLabel =>
      'Checked — this model answered with no items for a photo, so reading a photo is not offered for this server.';

  @override
  String get aiAssistLoadModelsLabel => 'Load models';

  @override
  String get aiAssistPickModelLabel => 'Choose a model';

  @override
  String aiAssistModelsUnreachableLabel(String host) {
    return 'Could not reach $host. It may be asleep, on another network, or behind a VPN — type the model name instead.';
  }

  @override
  String aiAssistModelsEmptyLabel(String host) {
    return '$host answered, and lists no models. Type the model name instead.';
  }

  @override
  String aiAssistModelsRejectedLabel(String host) {
    return '$host answered, but not with a model list. Check the address, or type the model name instead.';
  }

  @override
  String get aiAssistModelsInsecureLabel =>
      'Nothing was sent: that address is public and unencrypted. Use https, or type the model name instead.';

  @override
  String get aiAssistProviderLabel => 'Provider';

  @override
  String get aiAssistModelLabel => 'Model';

  @override
  String aiAssistServedByLabel(String provider) {
    return 'Served by $provider';
  }

  @override
  String get aiAssistModelRecommendedLabel => 'Recommended';

  @override
  String get aiAssistModelCheaperLabel =>
      'Cheaper, and weaker on poor-quality photos';

  @override
  String get aiAssistModelMoreItemsLabel => 'Lists more items from a photo';

  @override
  String get aiAssistModelCheapestLabel => 'Cheapest on this list';

  @override
  String get aiAssistModelCheaperThanRecommendedLabel =>
      'Cheaper than the recommended model';

  @override
  String get aiAssistNoKeyForProviderLabel => 'No key saved for this provider.';

  @override
  String aiAssistKeyFieldLabel(String provider) {
    return '$provider API key';
  }

  @override
  String get aiAssistKeySavedLabel => 'Key saved';

  @override
  String get aiAssistRemoveKeyLabel => 'Remove key';

  @override
  String get bulkAddReadByModelLabel => 'Read by AI — check each row';

  @override
  String get bulkAddModelKeyRejectedLabel =>
      'AI didn\'t run: your API key was rejected.';

  @override
  String get bulkAddModelUnsupportedLabel =>
      'AI didn\'t run: the selected model couldn\'t be used.';

  @override
  String get bulkAddModelNoCreditLabel =>
      'AI didn\'t run: your provider account is out of credit.';

  @override
  String get bulkAddModelInsecureServerLabel =>
      'AI didn\'t run: that address is public and unencrypted.';

  @override
  String get bulkAddModelTimedOutLabel =>
      'AI didn\'t run: your server didn\'t answer in time.';

  @override
  String bulkAddWaitElapsedLabel(int seconds) {
    return 'Waiting for your server · $seconds s';
  }

  @override
  String get bulkAddWaitModelLoadingLabel =>
      'Your server may be loading its model. The first request after a while can take a minute or two — that is normal.';

  @override
  String get bulkAddWaitCancelLabel => 'Cancel';

  @override
  String get bulkAddPhotoLabel => 'Read a photo';

  @override
  String get bulkAddPhotoDisclosureCommon =>
      'OpenNutriTracker keeps no copy of its own, and it is never included in your exports.';

  @override
  String get bulkAddPhotoDisclosureAnthropic =>
      'The photo is sent to Anthropic to identify the foods in it.';

  @override
  String bulkAddPhotoDisclosureOpenRouter(String provider) {
    return 'The photo is sent to OpenRouter, which forwards it to $provider to identify the foods in it.';
  }

  @override
  String get bulkAddPhotoDisclosureOpenAI =>
      'The photo is sent to OpenAI to identify the foods in it. OpenAI keeps it for up to 30 days to monitor for abuse, and longer if the law requires it or it is reasonably necessary to protect its services or a third party from harm.';

  @override
  String bulkAddPhotoDisclosureOwnServer(String host) {
    return 'The photo is sent to $host to identify the foods in it.';
  }

  @override
  String get bulkAddReadFromPhotoLabel =>
      'Read from a photo — check every food and amount';

  @override
  String get bulkAddPhotoUnavailableLabel =>
      'Turn on AI meal assistance in Settings to read photos';

  @override
  String get bulkAddPhotoKeyRejectedLabel =>
      'Your API key was rejected. Check it in Settings.';

  @override
  String get bulkAddPhotoCameraFailedLabel =>
      'Couldn\'t open the camera. Check camera permission and try again.';

  @override
  String get bulkAddPhotoFailedLabel =>
      'Couldn\'t read the photo. Check your connection and try again.';

  @override
  String get bulkAddPhotoUnreadableLabel =>
      'Couldn\'t use that image. Try another photo.';

  @override
  String get bulkAddPhotoUnsupportedLabel =>
      'That model can\'t read photos. Choose a different one in Settings, or type the items instead.';

  @override
  String get bulkAddPhotoNoCreditLabel =>
      'That request couldn\'t be paid for: your provider account is out of credit. Top up with your provider, or type the items instead.';

  @override
  String get bulkAddPhotoNoFoodLabel =>
      'No food found in that photo. Try another photo, or type the items instead.';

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
  String get settingsHealthSyncSubtitle => 'Import workouts';

  @override
  String healthSyncAutoImportLabel(String platform) {
    return 'Automatically import workouts from $platform';
  }

  @override
  String get healthSyncKcalMultiplierLabel => 'Workout calorie credit';

  @override
  String get healthSyncKcalMultiplierSubtitle =>
      'Your body typically compensates for exercise by burning fewer calories the rest of the day. 100% credits every workout calorie toward your daily goal.';

  @override
  String healthSyncKcalMultiplierValueLabel(int percent) {
    return '$percent%';
  }

  @override
  String healthSyncSuggestedLabel(int percent) {
    return 'Suggested for you: $percent%';
  }

  @override
  String get healthSyncImportNowLabel => 'Import now';

  @override
  String healthSyncLastImportLabel(String time) {
    return 'Last import: $time';
  }

  @override
  String get healthSyncNeverImportedLabel => 'No workouts imported yet';

  @override
  String healthSyncImportedCountLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts imported',
      one: '1 workout imported',
      zero: 'No new workouts',
    );
    return '$_temp0';
  }

  @override
  String healthSyncPermissionDeniedLabel(String platform) {
    return '$platform access was not granted. Allow OpenNutriTracker to read workouts to import them.';
  }

  @override
  String healthSyncDisclosureTitle(String platform) {
    return 'Import workouts from $platform?';
  }

  @override
  String healthSyncDisclosureBody(String platform) {
    return 'OpenNutriTracker will read your finished workouts from $platform — their type, when they happened, how long they lasted and the energy they report.\n\nWorkouts are filed in your diary as activities you can edit or delete, and the energy they report raises that day\'s calorie goal by a share you choose.';
  }

  @override
  String healthSyncDisclosureBodyFatAddendum(String platform) {
    return 'OpenNutriTracker will also read the most recent body fat percentage that $platform holds. The body fat reading is used to suggest what that share should be.';
  }

  @override
  String healthSyncDisclosureFooter(String platform) {
    return 'Nothing is written back to $platform, and none of it is sent anywhere — it stays on this device.\n\nYou can turn this off at any time, and doing so stops any further reading.';
  }

  @override
  String get healthSyncDisclosureContinueAction => 'Continue';

  @override
  String get healthSyncUnavailableLabel =>
      'Health data is not available on this device. Workout import needs Health Connect on Android or Apple Health on iOS.';

  @override
  String get sourcesEnergyCompensationTitle => 'Workout calorie credit';

  @override
  String get sourcesEnergyCompensationDescription =>
      'Imported workouts are credited with less than the energy your device reports. People compensate for exercise by burning fewer calories through the rest of the day — about 28% on average, and more at a higher body fat percentage. The suggested credit comes from that research and you can override it under Settings → Health sync. The energy itself is reported by the app or device that recorded the workout, not calculated with the app’s MET formula.';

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
