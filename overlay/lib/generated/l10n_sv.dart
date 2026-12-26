// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class SSv extends S {
  SSv([String locale = 'sv']) : super(locale);

  @override
  String get activityExample => 't.ex. löpning, cykling, yoga …';

  @override
  String get activityLabel => 'Aktivitet';

  @override
  String get addItemLabel => 'Lägg till ny post:';

  @override
  String get addLabel => 'Lägg till';

  @override
  String addToSectionLabel(String section) {
    return 'Add to $section';
  }

  @override
  String get additionalInfoLabelCompendium2011 =>
      'Uppgifter från\n\'2024 Compendium\nof Physical Activities\'';

  @override
  String get additionalInfoLabelCustom => 'Eget livsmedel';

  @override
  String get additionalInfoLabelFDC => 'Mer information på\nFoodData Central';

  @override
  String additionalInfoLabelSource(String sourceName) {
    return 'Mer information på\n$sourceName';
  }

  @override
  String get foodSourcesAlwaysEnabledLabel => 'Alltid aktiverad';

  @override
  String get foodSourcesHelpText =>
      'Sökresultaten hämtas från dessa livsmedelsdatabaser. Open Food Facts används för produkt- och streckkodssökning och är alltid aktiverad.';

  @override
  String get machineTranslatedNameHint => 'Namnet har översatts automatiskt';

  @override
  String measureUnitBar(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'bars',
      one: 'bar',
    );
    return '$_temp0';
  }

  @override
  String measureUnitBottle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'flaskor',
      one: 'flaska',
    );
    return '$_temp0';
  }

  @override
  String measureUnitCan(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'burkar',
      one: 'burk',
    );
    return '$_temp0';
  }

  @override
  String measureUnitCup(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cups',
      one: 'cup',
    );
    return '$_temp0';
  }

  @override
  String measureUnitEgg(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ägg',
      one: 'ägg',
    );
    return '$_temp0';
  }

  @override
  String measureUnitPackage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'förpackningar',
      one: 'förpackning',
    );
    return '$_temp0';
  }

  @override
  String measureUnitPiece(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'stycken',
      one: 'styck',
    );
    return '$_temp0';
  }

  @override
  String measureUnitPortion(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'portioner',
      one: 'portion',
    );
    return '$_temp0';
  }

  @override
  String measureUnitServing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'portioner',
      one: 'portion',
    );
    return '$_temp0';
  }

  @override
  String measureUnitSlice(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'skivor',
      one: 'skiva',
    );
    return '$_temp0';
  }

  @override
  String measureUnitTablespoon(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'matskedar',
      one: 'matsked',
    );
    return '$_temp0';
  }

  @override
  String measureUnitTeaspoon(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'teskedar',
      one: 'tesked',
    );
    return '$_temp0';
  }

  @override
  String get settingsFoodSourcesLabel => 'Livsmedelsdatabaser';

  @override
  String get settingsFoodSourcesSubtitle =>
      'Välj vilka källor som används vid livsmedelssökning';

  @override
  String get onboardingOtherOptionsLabel => 'Övriga alternativ';

  @override
  String get onboardingOtherOptionsSubtitle =>
      'Anpassa appen – du kan ändra allt senare i inställningarna';

  @override
  String get additionalInfoLabelOFF => 'Mer information på\nOpen Food Facts';

  @override
  String get additionalInfoLabelRecipe => 'Eget recept';

  @override
  String get additionalInfoLabelUnknown => 'Okänt livsmedel';

  @override
  String get ageLabel => 'Ålder';

  @override
  String get allItemsLabel => 'Alla';

  @override
  String get alphaVersionName => '[Alfa]';

  @override
  String get appDescription =>
      'OpenNutriTracker är en kostnadsfri app med öppen källkod som hjälper dig att följa ditt kalori- och näringsintag och respekterar din integritet.';

  @override
  String get appLicenseLabel => 'GPL-3.0-licens';

  @override
  String get appTitle => 'OpenNutriTracker';

  @override
  String appVersionName(String versionNumber) {
    return 'Version $versionNumber';
  }

  @override
  String get barcodeInvalidEan13CheckDigit =>
      'Den här 13-siffriga streckkoden verkar vara felskriven: den sista siffran stämmer inte med resten';

  @override
  String get baseQuantityLabel => 'Näringsvärden anges per';

  @override
  String get bmiInfo =>
      'Kroppsmasseindex (BMI) är ett mått som används för att klassificera övervikt och fetma hos vuxna. Det beräknas genom att vikten i kilogram delas med längden i meter i kvadrat (kg/m²).\n\nBMI skiljer inte mellan fett- och muskelmassa och kan vara missvisande för vissa personer.';

  @override
  String get bmiInfoClassificationSection => 'WHO:s klassificering';

  @override
  String get bmiInfoFormulaSection => 'Formel';

  @override
  String get bmiInfoScreenTitle => 'Så beräknas ditt BMI';

  @override
  String get bmiLabel => 'BMI';

  @override
  String get breakfastExample => 't.ex. flingor, mjölk, kaffe …';

  @override
  String get breakfastLabel => 'Frukost';

  @override
  String get burnedLabel => 'förbränt';

  @override
  String get buttonNextLabel => 'NÄSTA';

  @override
  String get buttonResetLabel => 'Återställ';

  @override
  String get buttonSaveLabel => 'Spara';

  @override
  String get buttonStartLabel => 'STARTA';

  @override
  String get buttonYesLabel => 'JA';

  @override
  String get calciumLabel => 'kalcium';

  @override
  String get calculationsMacronutrientsDistributionLabel =>
      'Fördelning av makronäringsämnen';

  @override
  String calculationsMacrosDistribution(
    Object pctCarbs,
    Object pctFats,
    Object pctProteins,
  ) {
    return '$pctCarbs % kolhydrater, $pctFats % fett, $pctProteins % protein';
  }

  @override
  String get calculationsRecommendedLabel => '(rekommenderas)';

  @override
  String get calculationsTDEEIOM2006Label =>
      'Ekvation från Institute of Medicine (2005)';

  @override
  String get calculationsTDEELabel =>
      'Ekvation för total daglig energiförbrukning (TDEE)';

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
      'Genomsnitt av referensvärdena (standard)';

  @override
  String get caloriesProfileEstrogenTypicalLabel =>
      'Referensvärde för typisk östrogenprofil';

  @override
  String get caloriesProfileInfoBody =>
      'Det finns inget publicerat grundvärde för kaloribehov hos icke-binära personer – referensekvationerna bygger på grupper av män respektive kvinnor. Som standard använder vi ett genomsnitt av de två, en neutral utgångspunkt som inte kräver att du lämnar fler uppgifter om din kropp. Du kan alltid finjustera värdet med kcal-reglaget i inställningarna. Det är en utgångspunkt, ingen exakt uppskattning.';

  @override
  String get caloriesProfileInfoTitle => 'Referensvärde för kaloribehov';

  @override
  String get caloriesProfileTestosteroneTypicalLabel =>
      'Referensvärde för typisk testosteronprofil';

  @override
  String get carbohydrateLabel => 'kolhydrater';

  @override
  String get carbsLabel => 'kolhydrater';

  @override
  String get carbsLabelShort => 'k';

  @override
  String get cholesterolLabel => 'kolesterol';

  @override
  String get chooseWeeklyWeightGoalLabel => 'Viktförändring per vecka';

  @override
  String get chooseWeightGoalLabel => 'Välj viktmål';

  @override
  String get clearOffCacheConfirmContent =>
      'Tar bort lokalt cachelagrade sök- och skanningsresultat från Open Food Facts och FDC. Cachen byggs automatiskt upp igen när du söker efter och skannar produkter. Dina egna livsmedel påverkas inte.';

  @override
  String get clearOffCacheConfirmTitle => 'Rensa cachelagrade poster?';

  @override
  String get clearOffCacheLabel => 'Rensa cachelagrade poster';

  @override
  String clearOffCacheSubtitle(int count, String size) {
    return 'Antal poster: $count · $size';
  }

  @override
  String get cmLabel => 'cm';

  @override
  String get codeCopiedLabel => 'Koden har kopierats';

  @override
  String get copyCodeLabel => 'Kopiera kod';

  @override
  String get copyDialogTitle => 'Vilken måltidstyp vill du kopiera till?';

  @override
  String get copyOrDeleteTimeDialogContent =>
      'Med ”Kopiera till i dag” kan du kopiera måltiden till dagens datum. Med ”RADERA” kan du radera måltiden.';

  @override
  String get copyOrDeleteTimeDialogTitle => 'Vad vill du göra?';

  @override
  String get createCustomDialogContent => 'Vill du skapa ett eget livsmedel?';

  @override
  String get createCustomDialogTitle => 'Skapa eget livsmedel?';

  @override
  String get createRecipeTitle => 'Skapa recept';

  @override
  String get csvImportContributeOffAndroidLink => 'Android';

  @override
  String get csvImportContributeOffIosLink => 'iOS';

  @override
  String get csvImportContributeOffPrefix =>
      'Har du en streckkod? Hjälp andra genom att lägga till produkten i Open Food Facts:';

  @override
  String get csvImportErrorLabel =>
      'Kunde inte läsa CSV-filen. Kontrollera formatet och försök igen.';

  @override
  String csvImportPartialLabel(int imported, int skipped) {
    return 'Importerade livsmedel: $imported. Överhoppade rader på grund av ogiltiga data: $skipped.';
  }

  @override
  String csvImportSuccessLabel(int count) {
    return 'Importerade livsmedel: $count.';
  }

  @override
  String get customActivityDescription =>
      'Ange förbrända kalorier direkt för träningspass som saknas i listan eller för värden från en aktivitetsmätare';

  @override
  String get customActivityDescriptionKj =>
      'Ange förbränd energi i kilojoule direkt för träningspass som saknas i listan eller för värden från en aktivitetsmätare';

  @override
  String get customActivityKcalHint => 't.ex. 250';

  @override
  String get customActivityKcalLabel => 'Förbrända kalorier';

  @override
  String get customActivityName => 'Egen aktivitet';

  @override
  String get customActivityNameFieldHint => 't.ex. Cykeltur hem från jobbet';

  @override
  String get customActivityNameFieldLabel => 'Namn (valfritt)';

  @override
  String get customActivityPickFromTemplate => 'Välj bland sparade mallar';

  @override
  String get customActivitySaveAsTemplate => 'Spara som mall till nästa gång';

  @override
  String get customActivityTemplatesEmpty =>
      'Du har inte sparat några mallar ännu. Markera ”Spara som mall till nästa gång” för att spara en egen aktivitet för senare användning.';

  @override
  String get customMealBarcodeHint =>
      'Skanna eller skriv en streckkod för att hitta det här livsmedlet igen senare';

  @override
  String get customMealBarcodeInvalid =>
      'Streckkoden måste bestå av 8 till 14 siffror';

  @override
  String get customMealBarcodeLabel => 'Streckkod';

  @override
  String get customMealBarcodeScanButton => 'Skanna streckkod';

  @override
  String get customMealFormAdvanced => 'Avancerat';

  @override
  String get customMealFormAdvancedHelp =>
      'Ange storlekar och värden per 100 enheter för exakt omräkning.';

  @override
  String get customMealFormModeLabel => 'Formulärvy';

  @override
  String get customMealFormSimple => 'Enkelt';

  @override
  String get customMealFormSimpleHelp => 'Ange totalvärdena för en portion.';

  @override
  String customMealFormSimpleFieldHelper(String unit) {
    return '$unit i en portion';
  }

  @override
  String get customMealsDeleteConfirmContent =>
      'Alla dagboksposter som använder det här livsmedlet tas också bort.';

  @override
  String get customMealsDeleteConfirmTitle => 'Radera eget livsmedel?';

  @override
  String get customMealsEmptyLabel => 'Inga egna livsmedel har sparats ännu.';

  @override
  String get dailyKcalAdjustmentLabel => 'Daglig justering i kcal:';

  @override
  String get dailyKjAdjustmentLabel => 'Daglig justering i kJ:';

  @override
  String get dataCollectionLabel =>
      'Skicka kraschrapporter för att hjälpa till att åtgärda fel. Inga uppgifter om dina måltider eller din vikt ingår.';

  @override
  String get deleteAllLabel => 'Radera allt';

  @override
  String get settingsDeleteAllDataLabel => 'Återställ profildata';

  @override
  String get settingsDeleteAllDataSubtitle =>
      'Profil, måltider, aktiviteter, vikthistorik och fasteperioder';

  @override
  String get settingsDeleteAllDataConfirmTitle => 'Återställa profildata?';

  @override
  String get settingsDeleteAllDataConfirmContent =>
      'Detta tar bort profil, måltider, aktiviteter, vikthistorik och fasteperioder endast för den aktuella profilen. Även eventuell nyckel till AI-leverantören och serveradress tas bort. Dessa delas av alla profiler på den här enheten. Gemensamt innehåll (egna livsmedel, recept och aktivitetsmallar) samt katalogerna från Open Food Facts och USDA Food Data Central påverkas inte. Detta kan inte ångras.';

  @override
  String get policyChangeNoticeTitle => 'Vi har uppdaterat integritetspolicyn';

  @override
  String get policyChangeNoticeBody =>
      'Appens funktioner har inte ändrats. Vi har däremot blivit tydligare med hur de fungerar.\n\nTjänsterna som alltid har tagit emot dina sökningar namnges nu. Ett nytt avsnitt om hälsodata beskriver importen av träningspass som du kan aktivera. Vi informerar nu också om den ungefärliga plats som vår server för livsmedelssökning registrerar tillsammans med en förfrågan och sparar i 24 timmar.\n\nDin dagbok stannar på din enhet, precis som tidigare.';

  @override
  String get policyChangeNoticeReadAction => 'Läs policyn';

  @override
  String get policyChangeNoticeDismissAction => 'Jag förstår';

  @override
  String get settingsDeleteAllDataConfirmAction => 'Återställ profil';

  @override
  String get lowKcalWarningTitle => 'Det här dagsmålet är ganska lågt';

  @override
  String lowKcalWarningBody(int threshold) {
    return 'De flesta vuxna bör inte äta mindre än $threshold kcal per dag under någon längre tid utan medicinsk vägledning. Överväg att prata med hälso- och sjukvårdspersonal innan du fortsätter med ett så lågt mål.';
  }

  @override
  String get lowKcalWarningViewDisclaimer => 'Visa ansvarsfriskrivning';

  @override
  String deleteSelectedRecipesConfirmTitle(int count) {
    return 'Radera $count recept?';
  }

  @override
  String get deleteTimeDialogContent => 'Vill du radera den valda posten?';

  @override
  String get deleteTimeDialogPluralContent =>
      'Vill du radera alla poster i den här måltiden?';

  @override
  String get deleteTimeDialogPluralTitle => 'Radera poster?';

  @override
  String get deleteTimeDialogTitle => 'Radera post?';

  @override
  String get dialogCancelLabel => 'AVBRYT';

  @override
  String get dialogCopyLabel => 'Kopiera till i dag';

  @override
  String get dialogDeleteLabel => 'RADERA';

  @override
  String get dialogOKLabel => 'OK';

  @override
  String get diaryFutureDateWarning => 'Du redigerar ett framtida datum';

  @override
  String get diaryLabel => 'Dagbok';

  @override
  String diaryMealKcalConsumedOfTarget(String consumed, String target) {
    return '$consumed / $target kcal';
  }

  @override
  String get diaryNutrientPanelDataDisclaimer =>
      'Här summeras endast näringsämnen som har registrerats för dina måltider. Om ett värde saknas för en måltid räknas den inte med för det näringsämnet. Summorna kan därför vara för låga.';

  @override
  String get diaryNutrientPanelTitle => 'Dagens näringsintag';

  @override
  String get driPanelInfoTitle => 'Referensintag';

  @override
  String get driPanelInfoBody =>
      'Dessa referensvärden kommer från IOM:s Dietary Reference Intakes för vuxna och varierar med ålder och kön. De är jämförelsevärden, inte mål – dina egna behov kan vara annorlunda.';

  @override
  String get driPanelInfoLinkLabel => 'Källa: IOM Dietary Reference Intakes';

  @override
  String driPanelReferenceLabel(String value) {
    return 'ref. $value';
  }

  @override
  String get diarySortByCarbs => 'Kolhydrater (mest först)';

  @override
  String get diarySortByFat => 'Fett (mest först)';

  @override
  String get diarySortByKcal => 'Kalorier (flest först)';

  @override
  String get diarySortByLabel => 'Sortera efter';

  @override
  String get diarySortByProtein => 'Protein (mest först)';

  @override
  String get diarySortByTime => 'Tidpunkt då posten lades till';

  @override
  String get dinnerExample => 't.ex. soppa, kyckling, vin …';

  @override
  String get dinnerLabel => 'Middag';

  @override
  String get discardChangesConfirmLabel => 'Förkasta';

  @override
  String get discardChangesContent => 'Dina osparade ändringar går förlorade.';

  @override
  String get discardChangesTitle => 'Förkasta ändringar?';

  @override
  String get disclaimerAcknowledgeLabel => 'Jag förstår';

  @override
  String get disclaimerText =>
      'OpenNutriTracker är inte en medicinsk app. Uppgifterna som tillhandahålls är inte validerade och bör användas med försiktighet. Eftersträva en hälsosam livsstil och kontakta hälso- och sjukvårdspersonal om du har problem. Användning vid sjukdom, graviditet eller amning rekommenderas inte. Tryck på informationsikonen på startsidan eller profilsidan för att se de vetenskapligt granskade källorna bakom varje beräkning.';

  @override
  String get downloadSampleCsvAction => 'Exempellivsmedel (csv)';

  @override
  String get downloadSampleJsonAction => 'Exempellivsmedel (json)';

  @override
  String get downloadSampleRecipesCsvAction => 'Exempelrecept (csv)';

  @override
  String get downloadSampleRecipesJsonAction => 'Exempelrecept (json)';

  @override
  String get duplicateMealDialogContent =>
      'Det här livsmedlet har redan lagts till i den här måltiden i dag. Vill du lägga till det igen?';

  @override
  String get duplicateRecipeLabel => 'Duplicera';

  @override
  String get duplicateRecipeNameSuffix => '(kopia)';

  @override
  String get editItemDialogTitle => 'Redigera post';

  @override
  String get editMealLabel => 'Redigera måltid';

  @override
  String get editRecipeTitle => 'Redigera recept';

  @override
  String get energyLabel => 'energi';

  @override
  String get energyLeftLabel => 'kvar';

  @override
  String get energyTooMuchLabel => 'för mycket';

  @override
  String get energyUnitKcalLabel => 'Kilokalorier (kcal)';

  @override
  String get energyUnitKjLabel => 'Kilojoule (kJ)';

  @override
  String get errorFetchingProductData => 'Kunde inte hämta produktuppgifter';

  @override
  String get errorLoadingActivities => 'Kunde inte läsa in aktiviteter';

  @override
  String get errorLoadingFavourites => 'Error while loading favourites';

  @override
  String get errorMealSave =>
      'Kunde inte spara måltiden. Har du angett rätt måltidsuppgifter?';

  @override
  String get errorOpeningBrowser => 'Kunde inte öppna webbläsaren';

  @override
  String get errorOpeningEmail => 'Kunde inte öppna e-postappen';

  @override
  String get errorProductNotFound => 'Produkten hittades inte';

  @override
  String get exportAction => 'Exportera';

  @override
  String get exportImportAppDataLabel => 'Exportera/importera appdata';

  @override
  String get exportImportCsvRecipesNote =>
      'CSV bevarar dina aktiviteter, din måltidslogg och dina registrerade dagar. Recept och bifogade foton kan bara sparas i JSON-format – välj JSON om du vill ha med dem i säkerhetskopian.';

  @override
  String get exportImportDescription =>
      'Du kan exportera appdata till en zip-fil och importera dem senare. Det är användbart om du vill säkerhetskopiera dina data eller flytta dem till en annan enhet.\n\nAppen använder ingen molntjänst för att lagra dina data.';

  @override
  String get exportImportErrorLabel => 'Exporten/importen misslyckades';

  @override
  String get exportImportErrorUnreadableLabel =>
      'Den valda filen kunde inte läsas. Välj säkerhetskopian i zip-format som exporterades från OpenNutriTracker.';

  @override
  String get exportImportErrorWriteFailedLabel =>
      'Filen kunde inte sparas på den valda platsen. Försök med en annan mapp.';

  @override
  String get exportImportSuccessLabel => 'Exporten/importen slutfördes';

  @override
  String get fatLabel => 'fett';

  @override
  String get fatLabelShort => 'f';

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
  String get fiberLabel => 'fiber';

  @override
  String get flOzUnit => 'fl.oz';

  @override
  String get ftLabel => 'ft';

  @override
  String get inLabel => 'in';

  @override
  String get genderFemaleLabel => 'kvinna';

  @override
  String get genderLabel => 'Kön';

  @override
  String get genderMaleLabel => 'man';

  @override
  String get genderNonBinaryLabel => 'icke-binär';

  @override
  String get goalGainWeight => 'Gå upp i vikt';

  @override
  String get goalLabel => 'Mål';

  @override
  String get goalLoseWeight => 'Gå ner i vikt';

  @override
  String get goalMaintainWeight => 'Behålla vikten';

  @override
  String get gramMilliliterUnit => 'g/ml';

  @override
  String get gramUnit => 'g';

  @override
  String get heightLabel => 'Längd';

  @override
  String get homeLabel => 'Hem';

  @override
  String get homeFirstMealHint =>
      'Tryck på + för att registrera din första måltid eller aktivitet';

  @override
  String get homeDemoBannerLabel => 'Du visar exempeldata';

  @override
  String get homeDemoBannerAction => 'Ställ in din profil';

  @override
  String get homeDemoBannerConfirmTitle => 'Ställa in din egen profil?';

  @override
  String get homeDemoBannerConfirmContent =>
      'Exempeldata rensas och du får ställa in din egen profil. Detta kan inte ångras.';

  @override
  String get homeDemoBannerConfirmAction => 'Fortsätt';

  @override
  String get trendsDailyAverageLabel => 'Dagsgenomsnitt';

  @override
  String get trendsLabel => 'Trender';

  @override
  String get youLabel => 'Du';

  @override
  String get trendsCaloriesLabel => 'Kalorier';

  @override
  String get trendsEnergyCompositionLabel => 'Daily energy composition';

  @override
  String get alcoholLabel => 'Alcohol';

  @override
  String get trendsEnergyCompositionNote =>
      'Converted from grams: protein/carbs 4, fat 9, alcohol 7 kcal/g, so totals can differ from recorded energy. Gaps are days with no record, not zero intake.';

  @override
  String get trendsDaysOnTrack => 'dagar inom målintervallet den här veckan';

  @override
  String get trendsDayStreakLabel => 'dagar i rad';

  @override
  String get trendsBestStreakLabel => 'rekord';

  @override
  String get trendsPerWeekSuffix => '/vecka';

  @override
  String get trendsWeeksToGoalLabel => 'veckor till målet';

  @override
  String get trendsWaterLabel => 'Vatten';

  @override
  String get importAction => 'Importera';

  @override
  String get importActivityConfirmContent =>
      'Dessa aktiviteter läggs till för i dag.';

  @override
  String importActivityConfirmTitle(int count) {
    return 'Importera aktiviteter ($count)?';
  }

  @override
  String get importActivityLabel => 'Importera delat träningspass';

  @override
  String get importActivitySuccessLabel => 'Träningspasset har importerats';

  @override
  String get importCustomFoodDataDescription =>
      'Importera dina egna livsmedel från en CSV-fil eller genom att klistra in JSON. Hämta en exempelfil för att se formatet och vilka fält som krävs.';

  @override
  String get importCustomFoodDataLabel => 'Importera egna livsmedelsdata';

  @override
  String importMealConfirmContent(String mealType) {
    return 'Dessa livsmedel läggs till i din måltid: $mealType.';
  }

  @override
  String importMealConfirmTitle(int count) {
    return 'Importera $count livsmedel?';
  }

  @override
  String get importMealErrorLabel => 'Ogiltig QR-kod';

  @override
  String get importMealLabel => 'Importera delad måltid';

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
  String get importMealSuccessLabel => 'Måltiden har importerats';

  @override
  String get importMealsCsvAction => 'Importera livsmedel (csv)';

  @override
  String get importMealsJsonAction => 'Importera livsmedel (json)';

  @override
  String importOffFetchFailedLabel(int count) {
    return 'Antal livsmedel som inte kunde hämtas från Open Food Facts: $count.';
  }

  @override
  String importRecipeConfirmContent(int count) {
    return 'Importera det här receptet? Antal ingredienser: $count.';
  }

  @override
  String get importRecipeErrorLabel => 'Kunde inte tolka receptkoden';

  @override
  String get importRecipeLabel => 'Importera recept';

  @override
  String get importRecipeSuccessLabel => 'Receptet har importerats';

  @override
  String get importRecipesCsvAction => 'Importera recept (csv)';

  @override
  String get importRecipesJsonAction => 'Importera recept (json)';

  @override
  String get inconsistentNutritionWarningBody =>
      'Värdena stämmer inte riktigt överens – kalorierna du har angett motsvarar inte energin i kolhydraterna, fettet och proteinet nedan. Vill du spara ändå eller kontrollera en gång till?';

  @override
  String get inconsistentNutritionWarningEdit => 'Kontrollera igen';

  @override
  String get inconsistentNutritionWarningSaveAnyway => 'Spara ändå';

  @override
  String get inconsistentNutritionWarningTitle =>
      'Värdena stämmer inte riktigt överens';

  @override
  String get infoAddedActivityLabel => 'Ny aktivitet tillagd';

  @override
  String get infoAddedIntakeLabel => 'Nytt intag tillagt';

  @override
  String get ironLabel => 'järn';

  @override
  String get itemDeletedSnackbar => 'Posten har raderats';

  @override
  String get itemUpdatedSnackbar => 'Posten har uppdaterats';

  @override
  String get kcalGoalInfoActivityExplanation =>
      'Kalorier som förbränns genom registrerade aktiviteter läggs till i ditt mål så att ditt planerade underskott eller överskott är detsamma även på träningsdagar.';

  @override
  String get kcalGoalInfoActivitySection => 'Steg 4 · Dagens träning';

  @override
  String get kcalGoalInfoAdjustmentExplanationFlat =>
      'Ditt viktmål ger en fast daglig justering: −500 kcal för att gå ner i vikt, +500 kcal för att gå upp i vikt och 0 för att behålla vikten.';

  @override
  String get kcalGoalInfoAdjustmentExplanationWeekly =>
      'Din valda viktförändring per vecka avgör den dagliga justeringen. 1 kg kroppsfett innehåller cirka 7 700 kcal, så varje kg per vecka ändrar målet med cirka 1 100 kcal per dag.';

  @override
  String get kcalGoalInfoAdjustmentSection => 'Steg 2 · Justering för viktmål';

  @override
  String get kcalGoalInfoAppliedAdjustmentLabel => 'Tillämpad justering';

  @override
  String get kcalGoalInfoAveragedNote =>
      'Med det genomsnittliga referensvärdet blir din totala dagliga energiförbrukning (TDEE) medelvärdet av resultaten för män respektive kvinnor.';

  @override
  String get kcalGoalInfoBaseAdjustmentLabel => 'Justering för mål';

  @override
  String get kcalGoalInfoEstimateNote =>
      'Alla formler ger uppskattningar på befolkningsnivå – individuella behov varierar. Ditt mål är en utgångspunkt, inte medicinsk rådgivning.';

  @override
  String get kcalGoalInfoFemaleReferenceLabel => 'Referensvärde för kvinnor';

  @override
  String get kcalGoalInfoInputsSection => 'Dina angivna värden';

  @override
  String get kcalGoalInfoIntro =>
      'Ditt dagliga energimål beräknas med publicerade vetenskapliga ekvationer och enbart de värden som visas nedan. Den här sidan visar alla värden som ingår i dagens mål.';

  @override
  String get kcalGoalInfoLearnMoreLabel =>
      'Fullständig dokumentation av beräkningarna';

  @override
  String get kcalGoalInfoMacroExplanation =>
      'Ditt energimål fördelas mellan kolhydrater, fett och protein enligt din valda fördelning av makronäringsämnen (standard: 60 % kolhydrater, 25 % fett och 15 % protein – kan ändras i inställningarna). Målen i gram beräknas utifrån energiinnehållet: kolhydrater och protein ger 4 kcal per gram, fett ger 9 kcal per gram.';

  @override
  String get kcalGoalInfoMacroSection => 'Fördelning av makronäringsämnen';

  @override
  String get kcalGoalInfoMaleReferenceLabel => 'Referensvärde för män';

  @override
  String get kcalGoalInfoManualExplanation =>
      'En fast justering som du själv anger i inställningarna när du vet att dina behov skiljer sig från uppskattningen.';

  @override
  String get kcalGoalInfoManualSection => 'Steg 3 · Manuell justering';

  @override
  String get kcalGoalInfoPaRowLabel => 'Aktivitetskoefficient (PA)';

  @override
  String get kcalGoalInfoPalRowLabel => 'Fysisk aktivitetsnivå (PAL)';

  @override
  String get kcalGoalInfoResultSection => 'Dagens energimål';

  @override
  String get kcalGoalInfoTaperNote =>
      'Eftersom nedtrappningen nära målvikten är aktiverad minskas justeringen när du närmar dig målvikten (full effekt vid mer än 5 kg kvar och viktbalans inom 1 kg).';

  @override
  String get kcalGoalInfoTdeeExplanation =>
      'Din totala dagliga energiförbrukning (TDEE) – den energi du använder under en vanlig dag – uppskattas med IOM:s ekvation från 2005 utifrån din ålder, vikt, längd och aktivitetsnivå.';

  @override
  String get kcalGoalInfoTdeeResultLabel =>
      'Din totala dagliga energiförbrukning (TDEE)';

  @override
  String get kcalGoalInfoTdeeSection => 'Steg 1 · Energi för viktbalans (TDEE)';

  @override
  String get kcalLabel => 'kcal';

  @override
  String get kcalLeftLabel => 'kcal kvar';

  @override
  String get kcalTooMuchLabel => 'kcal för mycket';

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
  String get lunchExample => 't.ex. pizza, sallad, ris …';

  @override
  String get lunchLabel => 'Lunch';

  @override
  String get macroDistributionLabel => 'Fördelning av makronäringsämnen:';

  @override
  String get magnesiumLabel => 'magnesium';

  @override
  String get mealBrandsLabel => 'Varumärken';

  @override
  String get mealCarbsLabel => 'Kolhydrater';

  @override
  String mealDetailCurrentSelectionLabel(String kcal) {
    return '(+$kcal kcal från aktuellt val)';
  }

  @override
  String mealDetailDayTotalLabel(String consumed, String goal) {
    return 'Totalt för dagen: $consumed / $goal';
  }

  @override
  String get mealEnergyLabel => 'Energi';

  @override
  String get mealFatLabel => 'Fett';

  @override
  String get mealImageLabel => 'Lägg till ett foto';

  @override
  String get mealImagePickFromGallery => 'Välj från galleriet';

  @override
  String get mealImageRemove => 'Ta bort foto';

  @override
  String get mealImageReplace => 'Byt foto';

  @override
  String get mealImageTakePhoto => 'Ta foto';

  @override
  String get mealKcalLabel => 'kcal';

  @override
  String get mealNameLabel => 'Livsmedlets namn';

  @override
  String get mealNameValidationError =>
      'Livsmedlets namn måste innehålla minst en bokstav';

  @override
  String mealNutrientsPerQtyLabel(String qty, String unit) {
    return 'Per $qty $unit';
  }

  @override
  String get mealNutrientsTotalLabel => 'Total mängd';

  @override
  String get mealPatternFiveSmall => 'Fem små måltider';

  @override
  String get mealPatternMediterranean => 'Medelhav';

  @override
  String get mealPatternOmad => 'OMAD';

  @override
  String get mealPatternPresetsLabel => 'Snabbval';

  @override
  String get mealPatternStandard => 'Standard';

  @override
  String get mealPatternTwoMeal => 'Två måltider';

  @override
  String get mealProteinLabel => 'Protein';

  @override
  String get mealSizeLabel => 'Förpackningsstorlek';

  @override
  String get mealSizeLabelImperial => 'Förpackningsstorlek (oz/fl oz)';

  @override
  String get mealUnitLabel => 'Livsmedlets enhet';

  @override
  String get micronutrientsLabel => 'Mikronäringsämnen';

  @override
  String get milliliterUnit => 'ml';

  @override
  String get missingProductInfo =>
      'Produkten saknar obligatoriska uppgifter om kalorier eller makronäringsämnen';

  @override
  String missingProductInfoFields(String fields) {
    return 'Missing: $fields';
  }

  @override
  String get monounsaturatedFatLabel => 'enkelomättat fett';

  @override
  String get newCustomMealLabel => 'Nytt eget livsmedel';

  @override
  String get niacinLabel => 'niacin (B3)';

  @override
  String get noActivityRecentlyAddedLabel =>
      'Ingen aktivitet har lagts till nyligen';

  @override
  String get noMealsRecentlyAddedLabel =>
      'Inga måltider har lagts till nyligen';

  @override
  String get noResultsFound => 'Inga resultat hittades';

  @override
  String get noResultsSubtitle =>
      'Inga livsmedel matchade sökningen. Prova ett annat namn, skanna streckkoden eller skapa ett eget livsmedel.';

  @override
  String get noResultsScanBarcode => 'Skanna streckkod';

  @override
  String get noResultsCreateCustomFood => 'Skapa eget livsmedel';

  @override
  String get noResultsSearchAll => 'Search all';

  @override
  String get partialResultsNotice =>
      'One food source didn\'t respond. Some results might be missing.';

  @override
  String get partialResultsAllSourcesDownNotice =>
      'No online food source responded. Showing your saved foods only.';

  @override
  String get notAvailableLabel => 'Ej tillgängligt';

  @override
  String get nothingAddedLabel => 'Inget tillagt';

  @override
  String get notificationsDailyReminderBody =>
      'Glöm inte att registrera dina måltider i dag!';

  @override
  String get notificationsDailyReminderChannelName => 'Dagliga påminnelser';

  @override
  String get notificationsDailyReminderChannelDescription =>
      'Daglig påminnelse om att registrera måltider';

  @override
  String get notificationsDailyReminderTitle => 'OpenNutriTracker';

  @override
  String get notificationsPermissionDeniedSnack =>
      'Tillstånd att visa aviseringar nekades.';

  @override
  String get nutrientPanelAllHiddenLabel =>
      'Alla näringsämnen är dolda – aktivera några under Inställningar → Näringsämnen.';

  @override
  String get nutrientPanelLimitLabel => 'gräns';

  @override
  String get nutrientPanelDayLabel => 'Dag';

  @override
  String get nutrientPanelWeekLabel => 'Vecka';

  @override
  String get nutritionInfoLabel => 'Näringsinformation';

  @override
  String get nutritionalStatusNormalWeight => 'Normalvikt';

  @override
  String get nutritionalStatusObeseClassI => 'Fetma grad I';

  @override
  String get nutritionalStatusObeseClassII => 'Fetma grad II';

  @override
  String get nutritionalStatusObeseClassIII => 'Fetma grad III';

  @override
  String get nutritionalStatusPreObesity => 'Övervikt';

  @override
  String get nutritionalStatusRiskAverage => 'Genomsnittlig';

  @override
  String get nutritionalStatusRiskIncreased => 'Ökad';

  @override
  String nutritionalStatusRiskLabel(String riskValue) {
    return 'Risk för följdsjukdomar: $riskValue';
  }

  @override
  String get nutritionalStatusRiskLow =>
      'Låg\n(men ökad risk för andra\nhälsoproblem)';

  @override
  String get nutritionalStatusRiskModerate => 'Måttlig';

  @override
  String get nutritionalStatusRiskSevere => 'Hög';

  @override
  String get nutritionalStatusRiskVerySevere => 'Mycket hög';

  @override
  String get nutritionalStatusUnderweight => 'Undervikt';

  @override
  String get offDisclaimer =>
      'Uppgifterna i den här appen hämtas från databasen Open Food Facts. Inga garantier lämnas för att informationen är korrekt, fullständig eller tillförlitlig. Uppgifterna tillhandahålls i befintligt skick, och den ursprungliga datakällan (Open Food Facts) ansvarar inte för skador som uppstår till följd av att uppgifterna används.';

  @override
  String get onboardingActivityQuestionSubtitle =>
      'Hur aktiv är du? (utan träningspass)';

  @override
  String get onboardingAdultEquationNotice =>
      'Energimålen beräknas med referensekvationer för vuxna. Är du under 19 år, kontrollera resultatet med en läkare eller dietist.';

  @override
  String get onboardingBirthdayHint => 'Ange datum';

  @override
  String get onboardingBirthdayQuestionSubtitle => 'När är du född?';

  @override
  String get onboardingBlockedActivitySnack =>
      'Välj din aktivitetsnivå för att fortsätta';

  @override
  String get onboardingBlockedBodySnack =>
      'Ange giltiga värden för längd och vikt för att fortsätta';

  @override
  String get onboardingBlockedDemoPolicySnack =>
      'Godkänn integritetspolicyn för att prova demon';

  @override
  String get onboardingBlockedGoalSnack =>
      'Välj ditt viktmål för att fortsätta';

  @override
  String get onboardingBlockedOverviewSnack =>
      'Vissa uppgifter saknas. Gå tillbaka och slutför de föregående stegen.';

  @override
  String get onboardingBlockedPolicySnack =>
      'Godkänn integritetspolicyn för att fortsätta';

  @override
  String get onboardingBlockedProfileSnack =>
      'Välj ditt kön och ange ditt födelsedatum för att fortsätta';

  @override
  String get onboardingEnterBirthdayLabel => 'Födelsedatum';

  @override
  String get onboardingGenderQuestionSubtitle => 'Vilket kön har du?';

  @override
  String get onboardingGoalQuestionSubtitle => 'Vad är ditt nuvarande viktmål?';

  @override
  String onboardingFoodSourcesEnabledCount(int enabled, int total) {
    return '$enabled av $total aktiverade';
  }

  @override
  String get onboardingGoalSuggestedBadge => 'Föreslaget';

  @override
  String onboardingGoalSuggestionBmi(String bmi, String status) {
    return 'Ditt BMI är $bmi – WHO: $status.';
  }

  @override
  String get onboardingGoalSuggestionTarget =>
      'Baserat på den målvikt du angav.';

  @override
  String get onboardingHeightExampleHintCm => 't.ex. 170';

  @override
  String get onboardingHeightExampleHintFt => 't.ex. 5,8';

  @override
  String get onboardingHeightQuestionSubtitle => 'Hur lång är du?';

  @override
  String onboardingHealthyRangeApply(String weight) {
    return 'Använd $weight';
  }

  @override
  String onboardingHealthyRangeLabel(String height, String range) {
    return 'Hälsosamt viktintervall för $height: $range';
  }

  @override
  String get onboardingHealthyRangeSource => 'WHO, BMI 18,5–24,9';

  @override
  String get onboardingImplausibleChange => 'Ändra';

  @override
  String onboardingImplausibleHeightBody(String value) {
    return '$value är en ovanlig längd. Vill du behålla värdet?';
  }

  @override
  String get onboardingImplausibleKeep => 'Behåll';

  @override
  String get onboardingImplausibleTitle => 'Kontrollera värdet en gång till';

  @override
  String onboardingImplausibleWeightBody(String value) {
    return '$value är en ovanlig vikt. Vill du behålla värdet?';
  }

  @override
  String get onboardingIntroDescription =>
      'För att komma igång behöver appen några uppgifter om dig för att beräkna ditt dagliga energimål.\nAlla uppgifter om dig lagras säkert på din enhet.';

  @override
  String get onboardingIntroSourcesLinkLabel =>
      'Läs källorna till våra medicinska beräkningar';

  @override
  String get onboardingKcalPerDayLabel => 'kcal per dag';

  @override
  String get onboardingKjPerDayLabel => 'kJ per dag';

  @override
  String get onboardingNonBinaryDisclaimer =>
      'Det finns inga publicerade referensvärden för kaloribehov hos icke-binära personer. Därför använder vi som standard ett medelvärde av formlerna för män och kvinnor – en utgångspunkt, inte en exakt uppskattning. Du kan när som helst finjustera detta under Inställningar → Beräkningar.';

  @override
  String get onboardingOverviewLabel => 'Översikt';

  @override
  String get onboardingSaveUserError => 'Felaktiga uppgifter, försök igen';

  @override
  String get onboardingTargetWeightHintOptional => 'Valfritt';

  @override
  String get onboardingTargetWeightSubtitle =>
      'Har du en vikt som du vill nå? Du kan lämna fältet tomt eller ändra det senare under Profil.';

  @override
  String get onboardingTryDemoLabel => 'Prova demon';

  @override
  String get onboardingTryDemoSubtitle =>
      'Hoppa över inställningarna och utforska appen med exempeldata. Godkänn integritetspolicyn först.';

  @override
  String get onboardingTryDemoDisclaimer =>
      'Endast fiktiva exempeldata används. Kraschrapporter är avstängda om du inte aktiverar dem senare. Exempelbilder och livsmedelssökningar kan använda nätverket.';

  @override
  String get onboardingTryDemoError =>
      'Det gick inte att förbereda demon. Försök igen.';

  @override
  String get onboardingWeightExampleHintKg => 't.ex. 60';

  @override
  String get onboardingWeightExampleHintLbs => 't.ex. 132';

  @override
  String get onboardingWeightQuestionSubtitle => 'Vad väger du just nu?';

  @override
  String get onboardingFoodUnitsSubtitle => 'Hur du registrerar mat och dryck';

  @override
  String get onboardingWelcomeLabel => 'Välkommen till';

  @override
  String get onboardingWrongHeightLabel => 'Ange en giltig längd';

  @override
  String get onboardingWrongWeightLabel => 'Ange en giltig vikt';

  @override
  String get onboardingYourGoalLabel => 'Ditt energimål:';

  @override
  String get onboardingYourMacrosGoalLabel => 'Dina mål för makronäringsämnen:';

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
  String get paActiveVideoGames => 'aktiva tv-spel';

  @override
  String get paActiveVideoGamesDesc =>
      'Wii Sports, Dance Dance Revolution, allmänt';

  @override
  String get paAmericanFootballGeneral => 'amerikansk fotboll';

  @override
  String get paAmericanFootballGeneralDesc =>
      'touchfotboll, flaggfotboll, allmänt';

  @override
  String get paArcheryGeneral => 'bågskytte';

  @override
  String get paArcheryGeneralDesc => 'utan jakt';

  @override
  String get paAutoRacing => 'bilsport';

  @override
  String get paAutoRacingDesc => 'formelbilar';

  @override
  String get paBackpackingGeneral => 'vandring med ryggsäck';

  @override
  String get paBackpackingGeneralDesc => 'allmänt';

  @override
  String get paBadmintonGeneral => 'badminton';

  @override
  String get paBadmintonGeneralDesc =>
      'singel och dubbel på motionsnivå, allmänt';

  @override
  String get paBasketballGeneral => 'basket';

  @override
  String get paBasketballGeneralDesc => 'allmänt';

  @override
  String get paBicyclingGeneral => 'cykling';

  @override
  String get paBicyclingGeneralDesc => 'allmänt';

  @override
  String get paBicyclingMountainGeneral => 'mountainbikecykling';

  @override
  String get paBicyclingMountainGeneralDesc => 'allmänt';

  @override
  String get paBicyclingStationaryGeneral => 'motionscykling';

  @override
  String get paBicyclingStationaryGeneralDesc => 'allmänt';

  @override
  String get paBilliardsGeneral => 'biljard';

  @override
  String get paBilliardsGeneralDesc => 'allmänt';

  @override
  String get paBowlingGeneral => 'bowling';

  @override
  String get paBowlingGeneralDesc => 'allmänt';

  @override
  String get paBoxingBag => 'boxning';

  @override
  String get paBoxingBagDesc => 'träning med boxningssäck';

  @override
  String get paBoxingGeneral => 'boxning';

  @override
  String get paBoxingGeneralDesc => 'i ring, allmänt';

  @override
  String get paBroomball => 'broomball';

  @override
  String get paBroomballDesc => 'allmänt';

  @override
  String get paCalisthenicsGeneral => 'kroppsviktsträning';

  @override
  String get paCalisthenicsGeneralDesc =>
      'lätt eller måttlig ansträngning, allmänt (t.ex. ryggövningar)';

  @override
  String get paCalisthenicsVigorous => 'calisthenics (vigorous)';

  @override
  String get paCalisthenicsVigorousDesc =>
      'vigorous effort (e.g., pushups, sit-ups, pull-ups, jumping jacks, burpees)';

  @override
  String get paCanoeingGeneral => 'kanotpaddling';

  @override
  String get paCanoeingGeneralDesc => 'rodd på fritiden, allmänt';

  @override
  String get paCatch => 'amerikansk fotboll eller baseboll';

  @override
  String get paCatchDesc => 'kasta och fånga boll';

  @override
  String get paCheerleading => 'cheerleading';

  @override
  String get paCheerleadingDesc => 'gymnastiska rörelser, tävling';

  @override
  String get paChildrenGame => 'barnlekar';

  @override
  String get paChildrenGameDesc =>
      '(t.ex. hoppa hage, four square, dodgeball, lekredskap, teeboll, tetherball, kulspel, arkadspel), måttlig ansträngning';

  @override
  String get paCircuitTraining => 'circuit training';

  @override
  String get paCircuitTrainingDesc =>
      'including kettlebells, some aerobic movement with minimal rest, vigorous intensity';

  @override
  String get paClimbingHillsNoLoadGeneral =>
      'gång i uppförsbackar utan packning';

  @override
  String get paClimbingHillsNoLoadGeneralDesc => 'utan packning';

  @override
  String get paCricket => 'cricket';

  @override
  String get paCricketDesc => 'slag, kast och fältspel';

  @override
  String get paCroquet => 'krocket';

  @override
  String get paCroquetDesc => 'allmänt';

  @override
  String get paCrossCountrySkiing => 'längdskidåkning';

  @override
  String get paCrossCountrySkiingDesc => 'längdskidåkning, allmänt';

  @override
  String get paCurling => 'curling';

  @override
  String get paCurlingDesc => 'allmänt';

  @override
  String get paDancingAerobicGeneral => 'aerobics';

  @override
  String get paDancingAerobicGeneralDesc => 'allmänt';

  @override
  String get paDancingGeneral => 'dans';

  @override
  String get paDancingGeneralDesc =>
      't.ex. disco, folkdans, irländsk stepdans, linedance, polka, kontradans, countrydans';

  @override
  String get paDartsWall => 'dart';

  @override
  String get paDartsWallDesc => 'på vägg eller gräsmatta';

  @override
  String get paDivingGeneral => 'dykning';

  @override
  String get paDivingGeneralDesc => 'fridykning, apparatdykning, allmänt';

  @override
  String get paDivingSpringboardPlatform =>
      'simhopp från svikt eller plattform';

  @override
  String get paDivingSpringboardPlatformDesc => 'från svikt eller plattform';

  @override
  String get paEllipticalTrainer => 'elliptical trainer';

  @override
  String get paFencing => 'fäktning';

  @override
  String get paFencingDesc => 'allmänt';

  @override
  String get paFrisbee => 'frisbeespel';

  @override
  String get paFrisbeeDesc => 'allmänt';

  @override
  String get paGeneralDesc => 'allmänt';

  @override
  String get paGolfGeneral => 'golf';

  @override
  String get paGolfGeneralDesc => 'allmänt';

  @override
  String get paGymnasticsGeneral => 'gymnastik';

  @override
  String get paGymnasticsGeneralDesc => 'allmänt';

  @override
  String get paHackySack => 'hacky sack';

  @override
  String get paHackySackDesc => 'allmänt';

  @override
  String get paHandballGeneral => 'amerikansk handboll';

  @override
  String get paHandballGeneralDesc => 'allmänt';

  @override
  String get paHangGliding => 'hängflygning';

  @override
  String get paHangGlidingDesc => 'allmänt';

  @override
  String get paHeadingBicycling => 'cykling';

  @override
  String get paHeadingConditionalExercise => 'fysisk träning';

  @override
  String get paHeadingDancing => 'dans';

  @override
  String get paHeadingRunning => 'löpning';

  @override
  String get paHeadingSports => 'idrott';

  @override
  String get paHeadingWalking => 'gång';

  @override
  String get paHeadingWaterActivities => 'vattenaktiviteter';

  @override
  String get paHeadingWinterActivities => 'vinteraktiviteter';

  @override
  String get paHighIntensityIntervalExercise => 'högintensiv intervallträning';

  @override
  String get paHighIntensityIntervalExerciseDesc => 'måttlig ansträngning';

  @override
  String get paHighIntensityIntervalExerciseVigorous =>
      'högintensiv intervallträning';

  @override
  String get paHighIntensityIntervalExerciseVigorousDesc =>
      'burpees, mountain climbers, upphopp från knäböj, tabata, hög intensitet';

  @override
  String get paHikingCrossCountry => 'vandring';

  @override
  String get paHikingCrossCountryDesc => 'i terräng';

  @override
  String get paHockeyField => 'landhockey';

  @override
  String get paHockeyFieldDesc => 'allmänt';

  @override
  String get paHorseRidingGeneral => 'ridning';

  @override
  String get paHorseRidingGeneralDesc => 'allmänt';

  @override
  String get paIceHockeyGeneral => 'ishockey';

  @override
  String get paIceHockeyGeneralDesc => 'allmänt';

  @override
  String get paIceSkatingGeneral => 'skridskoåkning';

  @override
  String get paIceSkatingGeneralDesc => 'allmänt';

  @override
  String get paJaiAlai => 'jai alai';

  @override
  String get paJaiAlaiDesc => 'allmänt';

  @override
  String get paJoggingGeneral => 'joggning';

  @override
  String get paJoggingGeneralDesc => 'allmänt';

  @override
  String get paJuggling => 'jonglering';

  @override
  String get paJugglingDesc => 'allmänt';

  @override
  String get paKayakingModerate => 'kajakpaddling';

  @override
  String get paKayakingModerateDesc => 'måttlig ansträngning';

  @override
  String get paKickball => 'kickball';

  @override
  String get paKickballDesc => 'allmänt';

  @override
  String get paLacrosse => 'lacrosse';

  @override
  String get paLacrosseDesc => 'allmänt';

  @override
  String get paLawnBowling => 'bowls';

  @override
  String get paLawnBowlingDesc => 'boccia utomhus';

  @override
  String get paMartialArtsModerate => 'kampsport';

  @override
  String get paMartialArtsModerateDesc =>
      'olika typer, måttligt tempo (t.ex. judo, jujutsu, karate, kickboxning, taekwondo, tai-bo, thaiboxning)';

  @override
  String get paMartialArtsSlower => 'kampsport';

  @override
  String get paMartialArtsSlowerDesc =>
      'olika typer, långsammare tempo, nybörjare, övning';

  @override
  String get paMotoCross => 'motocross';

  @override
  String get paMotoCrossDesc => 'motorsport i terräng, terrängfordon, allmänt';

  @override
  String get paMountainClimbing => 'klättring';

  @override
  String get paMountainClimbingDesc => 'klipp- eller bergsklättring';

  @override
  String get paNordicWalking => 'stavgång';

  @override
  String get paOrienteering => 'orientering';

  @override
  String get paOrienteeringDesc => 'allmänt';

  @override
  String get paPaddleBoarding => 'paddling på SUP-bräda';

  @override
  String get paPaddleBoardingDesc => 'stående';

  @override
  String get paPaddleBoat => 'trampbåt';

  @override
  String get paPaddleBoatDesc => 'allmänt';

  @override
  String get paPaddleball => 'paddleball';

  @override
  String get paPaddleballDesc => 'på motionsnivå, allmänt';

  @override
  String get paPickleball => 'pickleball';

  @override
  String get paPilates => 'pilates';

  @override
  String get paPoloHorse => 'polo';

  @override
  String get paPoloHorseDesc => 'till häst';

  @override
  String get paRacquetball => 'racquetball';

  @override
  String get paRacquetballDesc => 'allmänt';

  @override
  String get paResistanceTraining => 'styrketräning';

  @override
  String get paResistanceTrainingDesc =>
      'träning med vikter, fria vikter, Nautilus- eller Universal-maskiner';

  @override
  String get paResistanceTrainingVigorous => 'styrketräning (hög intensitet)';

  @override
  String get paResistanceTrainingVigorousDesc =>
      'hög intensitet, styrkelyft eller kroppsbyggning';

  @override
  String get paRodeoSportGeneralModerate => 'rodeo';

  @override
  String get paRodeoSportGeneralModerateDesc => 'allmänt, måttlig ansträngning';

  @override
  String get paRollerbladingLight => 'inlinesåkning';

  @override
  String get paRollerbladingLightDesc => 'åkning på inlines';

  @override
  String get paRopeJumpingGeneral => 'hopprep';

  @override
  String get paRopeJumpingGeneralDesc =>
      'måttligt tempo, 100–120 hopp/min, allmänt, enkla jämfotahopp';

  @override
  String get paRopeSkippingGeneral => 'hopprep';

  @override
  String get paRopeSkippingGeneralDesc => 'allmänt';

  @override
  String get paRowingMachine => 'rowing machine';

  @override
  String get paRugbyCompetitive => 'rugby';

  @override
  String get paRugbyCompetitiveDesc => 'rugby union, lagspel, tävling';

  @override
  String get paRugbyNonCompetitive => 'rugby';

  @override
  String get paRugbyNonCompetitiveDesc => 'touchrugby, utan tävling';

  @override
  String get paRunningGeneral => 'löpning';

  @override
  String get paRunningGeneralDesc => 'allmänt';

  @override
  String get paSailingGeneral => 'segling';

  @override
  String get paSailingGeneralDesc =>
      'segling med båt eller bräda, vindsurfing, issegling, allmänt';

  @override
  String get paShuffleboard => 'shuffleboard';

  @override
  String get paShuffleboardDesc => 'allmänt';

  @override
  String get paSkateboardingGeneral => 'skateboardåkning';

  @override
  String get paSkateboardingGeneralDesc => 'allmänt, måttlig ansträngning';

  @override
  String get paSkatingRoller => 'rullskridskoåkning';

  @override
  String get paSkatingRollerDesc => 'allmänt';

  @override
  String get paSkiingGeneral => 'skidåkning';

  @override
  String get paSkiingGeneralDesc => 'allmänt';

  @override
  String get paSkiingWaterWakeboarding => 'vattenskidåkning';

  @override
  String get paSkiingWaterWakeboardingDesc => 'vattenskidor eller wakeboard';

  @override
  String get paSkydiving => 'fallskärmshoppning';

  @override
  String get paSkydivingDesc => 'fallskärmshoppning, basehoppning, bungyjump';

  @override
  String get paSnorkeling => 'snorkling';

  @override
  String get paSnorkelingDesc => 'allmänt';

  @override
  String get paSnowShovingModerate => 'snöskottning';

  @override
  String get paSnowShovingModerateDesc => 'för hand, måttlig ansträngning';

  @override
  String get paSnowshoeing => 'snöskovandring';

  @override
  String get paSoccerGeneral => 'fotboll';

  @override
  String get paSoccerGeneralDesc => 'på motionsnivå, allmänt';

  @override
  String get paSoftballBaseballGeneral => 'softboll/baseboll';

  @override
  String get paSoftballBaseballGeneralDesc =>
      'snabba eller långsamma kast, allmänt';

  @override
  String get paSquashGeneral => 'squash';

  @override
  String get paSquashGeneralDesc => 'allmänt';

  @override
  String get paStairTreadmillErgometer => 'stair-treadmill ergometer';

  @override
  String get paStretching => 'stretchning';

  @override
  String get paStretchingDesc => 'lätt, allmänt';

  @override
  String get paSurfing => 'surfning';

  @override
  String get paSurfingDesc => 'med kroppen eller på bräda, allmänt';

  @override
  String get paSwimmingGeneral => 'simning';

  @override
  String get paSwimmingGeneralDesc =>
      'trampa vatten, måttlig ansträngning, allmänt';

  @override
  String get paTableTennisGeneral => 'bordtennis';

  @override
  String get paTableTennisGeneralDesc => 'bordtennis, pingis';

  @override
  String get paTaiChiQiGongGeneral => 'tai chi, qigong';

  @override
  String get paTaiChiQiGongGeneralDesc => 'allmänt';

  @override
  String get paTennisGeneral => 'tennis';

  @override
  String get paTennisGeneralDesc => 'allmänt';

  @override
  String get paTrackField1 => 'track and field (throws)';

  @override
  String get paTrackField1Desc => '(t.ex. kulstötning, diskus, släggkastning)';

  @override
  String get paTrackField2 => 'track and field (jumps and javelin)';

  @override
  String get paTrackField2Desc =>
      '(t.ex. höjdhopp, längdhopp, tresteg, spjutkastning, stavhopp)';

  @override
  String get paTrackField3 => 'track and field (hurdles)';

  @override
  String get paTrackField3Desc => '(t.ex. hinderlöpning, häcklöpning)';

  @override
  String get paTrampolineLight => 'studsmatta';

  @override
  String get paTrampolineLightDesc => 'på fritiden';

  @override
  String get paTreadmillRunning => 'löpning på löpband';

  @override
  String get paTreadmillRunningDesc => 'på löpband, allmänt';

  @override
  String get paUnicyclingGeneral => 'enhjulingscykling';

  @override
  String get paUnicyclingGeneralDesc => 'allmänt';

  @override
  String get paVolleyballGeneral => 'volleyboll';

  @override
  String get paVolleyballGeneralDesc =>
      'utan tävling, lag med 6–9 spelare, allmänt';

  @override
  String get paWalkingForPleasure => 'promenad';

  @override
  String get paWalkingForPleasureDesc => 'på fritiden';

  @override
  String get paWalkingTheDog => 'hundpromenad';

  @override
  String get paWalkingTheDogDesc => 'allmänt';

  @override
  String get paWallyball => 'wallyball';

  @override
  String get paWallyballDesc => 'allmänt';

  @override
  String get paWaterAerobics => 'vattenträning';

  @override
  String get paWaterAerobicsDesc => 'vattenaerobics, vattengymnastik';

  @override
  String get paWaterPolo => 'vattenpolo';

  @override
  String get paWaterPoloDesc => 'allmänt';

  @override
  String get paWaterVolleyball => 'vattenvolleyboll';

  @override
  String get paWaterVolleyballDesc => 'allmänt';

  @override
  String get paWateraerobicsCalisthenics => 'vattenaerobics';

  @override
  String get paWateraerobicsCalisthenicsDesc =>
      'vattenaerobics, vattengymnastik';

  @override
  String get paWrestling => 'brottning';

  @override
  String get paWrestlingDesc => 'allmänt';

  @override
  String get paYoga => 'yoga';

  @override
  String get paYogaDesc => 'general, hatha';

  @override
  String get palActiveDescriptionLabel =>
      'Mestadels stående eller gående arbete och fysiskt aktiva fritidssysselsättningar';

  @override
  String get palActiveLabel => 'Aktiv';

  @override
  String get palLowActiveDescriptionLabel =>
      'T.ex. sittande eller stående arbete och lätt fysisk aktivitet på fritiden';

  @override
  String get palLowLActiveLabel => 'Lätt aktiv';

  @override
  String get palSedentaryDescriptionLabel =>
      'T.ex. kontorsarbete och mestadels stillasittande fritidssysselsättningar';

  @override
  String get palSedentaryLabel => 'Stillasittande';

  @override
  String get palVeryActiveDescriptionLabel =>
      'Arbete där du oftast går, springer eller bär tungt och fysiskt aktiva fritidssysselsättningar';

  @override
  String get palVeryActiveLabel => 'Mycket aktiv';

  @override
  String get pasteCodeHint => 'Klistra in koden för den delade måltiden här';

  @override
  String get pasteCodeLabel => 'Klistra in kod';

  @override
  String get per100gmlLabel => 'Per 100 g/ml';

  @override
  String get perServingLabel => 'Per portion';

  @override
  String get phosphorusLabel => 'fosfor';

  @override
  String get polyunsaturatedFatLabel => 'fleromättat fett';

  @override
  String get potassiumLabel => 'kalium';

  @override
  String get privacyPolicyLabel => 'Integritetspolicy';

  @override
  String get profileLabel => 'Profil';

  @override
  String get profileTargetWeightClearAction => 'Rensa';

  @override
  String get profileTargetWeightLabel => 'Målvikt';

  @override
  String get profileTargetWeightNotSetLabel => 'Inte angiven';

  @override
  String get profileTargetWeightReached => 'Du har nått din målvikt';

  @override
  String profileTargetWeightToGo(String value) {
    return '$value kvar till din målvikt';
  }

  @override
  String get profileWeightHistoryTitle => 'Vikthistorik';

  @override
  String get proteinLabel => 'protein';

  @override
  String get proteinLabelShort => 'p';

  @override
  String get quantityLabel => 'Mängd';

  @override
  String quickAddAddedSnack(String mealType) {
    return 'Tillagt i $mealType';
  }

  @override
  String get quickAddBottomSheetTitle => 'Snabbregistrering';

  @override
  String get quickAddCardLabel => 'Snabbregistrering';

  @override
  String get quickAddCarbsHint => 'Kolhydrater (g, valfritt)';

  @override
  String get quickAddDefaultName => 'Snabbregistrering';

  @override
  String get quickAddEnergyLabelKcal => 'Energi (kcal)';

  @override
  String get quickAddEnergyLabelKj => 'Energi (kJ)';

  @override
  String get quickAddFatHint => 'Fett (g, valfritt)';

  @override
  String get quickAddProteinHint => 'Protein (g, valfritt)';

  @override
  String get quickAddSubmitLabel => 'Lägg till';

  @override
  String get quickAddTitleHint => 'Titel';

  @override
  String get readLabel => 'Jag har läst och godkänner integritetspolicyn.';

  @override
  String get recentlyAddedLabel => 'Senaste';

  @override
  String get recipeAddIngredientLabel => 'Lägg till ingrediens';

  @override
  String get recipeDeleteConfirmContent =>
      'Tidigare dagboksregistreringar från det här receptet sparas.';

  @override
  String get recipeDeleteConfirmTitle => 'Ta bort receptet?';

  @override
  String get recipeDescriptionLabel => 'Beskrivning (valfritt)';

  @override
  String get recipeImageLabel => 'Lägg till ett foto';

  @override
  String get recipeImagePickFromGallery => 'Välj från galleriet';

  @override
  String get recipeImageRemove => 'Ta bort foto';

  @override
  String get recipeImageReplace => 'Byt foto';

  @override
  String get recipeImageTakePhoto => 'Ta foto';

  @override
  String get recipeIngredientAmountLabel => 'Mängd';

  @override
  String recipeIngredientCountLabel(int count) {
    return 'Ingredienser: $count';
  }

  @override
  String get recipeIngredientUnitLabel => 'Enhet';

  @override
  String get recipeIngredientsLabel => 'Ingredienser';

  @override
  String get recipeInvalidTotalWeightLabel =>
      'Den totala vikten måste vara större än noll';

  @override
  String get recipeLogCtaLabel => 'Registrera det här receptet';

  @override
  String get recipeNameLabel => 'Receptnamn';

  @override
  String get recipeNameRequiredLabel => 'Receptet behöver ett namn';

  @override
  String get recipeNeedsIngredientsLabel => 'Lägg till minst en ingrediens';

  @override
  String get recipeNoIngredientsLabel => 'Inga ingredienser ännu';

  @override
  String get recipeNutritionPer100Label => 'Per 100 g';

  @override
  String get recipeNutritionPreviewLabel => 'Näringsinnehåll (totalt)';

  @override
  String get recipeSaveErrorLabel => 'Det gick inte att spara receptet.';

  @override
  String get recipeSaveForLaterDescription =>
      'Aktivera för att spara måltiden i din lista till nästa gång. Låt vara avstängt om det är en engångsmåltid som du inte kommer att äta igen.';

  @override
  String get recipeSaveForLaterLabel => 'Spara till nästa gång';

  @override
  String get recipeSaveLabel => 'Spara recept';

  @override
  String get recipeServingsCountHelper =>
      'Gör att du kan registrera receptet i portioner i stället för gram.';

  @override
  String get recipeServingsCountLabel => 'Antal portioner (valfritt)';

  @override
  String get recipeTagsHelper =>
      'Avgränsa med kommatecken, t.ex. ”frukost, veganskt”';

  @override
  String get recipeTagsLabel => 'Taggar';

  @override
  String get recipeTotalWeightCalculatedHelper =>
      'Calculated from ingredients. Liquids approximated as 1 ml ≈ 1 g.';

  @override
  String get recipeTotalWeightManualHelper =>
      'Entered manually, so changing ingredients won\'t change it.';

  @override
  String get recipeTotalWeightLabel => 'Total vikt (g)';

  @override
  String get recipeTotalWeightUseIngredientTotalButton =>
      'Use ingredient total';

  @override
  String get recipesEmptyHint =>
      'Skapa en måltid av flera ingredienser och återanvänd den som vilket annat livsmedel som helst.';

  @override
  String get recipesEmptyLabel => 'Inga recept ännu';

  @override
  String get recipesFilterAllLabel => 'Alla';

  @override
  String get recipesLabel => 'Recept';

  @override
  String get recipesLoadErrorLabel =>
      'Det gick inte att läsa in recepten. Försök igen senare.';

  @override
  String get reportErrorDialogText =>
      'Vill du rapportera ett fel till utvecklaren?';

  @override
  String get retryLabel => 'Försök igen';

  @override
  String get saturatedFatLabel => 'mättat fett';

  @override
  String get scanProductLabel => 'Skanna produkt';

  @override
  String get scannerManualEntryButton => 'Ange koden manuellt';

  @override
  String get scannerManualEntryCancel => 'Avbryt';

  @override
  String get scannerManualEntryDialogTitle => 'Ange streckkod';

  @override
  String get scannerManualEntryFieldHint => '8 till 14 siffror';

  @override
  String get scannerManualEntryInvalid =>
      'Streckkoden verkar inte vara giltig. Kontrollera siffrorna och försök igen.';

  @override
  String get scannerManualEntrySubmit => 'Sök';

  @override
  String get searchDefaultLabel => 'Ange ett sökord';

  @override
  String get searchFoodPage => 'Livsmedel';

  @override
  String get searchLabel => 'Sök';

  @override
  String get searchProductsPage => 'Produkter';

  @override
  String get searchResultsLabel => 'Sökresultat';

  @override
  String get selectGenderDialogLabel => 'Välj kön';

  @override
  String get selectHeightDialogLabel => 'Ange längd';

  @override
  String get selectPalCategoryLabel => 'Välj aktivitetsnivå';

  @override
  String get selectWeightDialogLabel => 'Ange vikt';

  @override
  String selectionCountLabel(int count) {
    return 'Valda: $count';
  }

  @override
  String get sendCrashReports => 'Skicka kraschrapporter';

  @override
  String get servingLabel => 'Portion';

  @override
  String get servingSizeLabelImperial => 'En portion (oz/fl oz)';

  @override
  String get servingSizeLabelMetric => 'En portion';

  @override
  String get settingAboutLabel => 'Om';

  @override
  String get settingFeedbackLabel => 'Återkoppling';

  @override
  String get settingsCalciumGoalDescription =>
      'Dagligt mål för kalcium i milligram. Standardvärdet är 1 000 mg.';

  @override
  String get settingsCalciumGoalLabel => 'Kalciummål';

  @override
  String get settingsCaloriesTaperDescription =>
      'Minskar det dagliga energiunderskottet gradvis så att det inte känns lika svårt att gå ner de sista kilona.';

  @override
  String get settingsCaloriesTaperLabel =>
      'Justera energimålet när du närmar dig målvikten';

  @override
  String get settingsCustomMealsLabel => 'Egna livsmedel';

  @override
  String get settingsDayStartDescription =>
      'Välj klockslaget då din dag börjar. Måltider och aktiviteter som registreras före detta klockslag räknas till föregående dag – praktiskt om du arbetar på natten eller äter sent.';

  @override
  String settingsDayStartHourLabel(int hour) {
    return '$hour:00';
  }

  @override
  String get settingsDayStartHoursPickerLabel => 'Timmar';

  @override
  String get settingsDayStartLabel => 'Dagen börjar kl.';

  @override
  String get settingsDayStartMinutesPickerLabel => 'Minuter';

  @override
  String settingsDayStartTimeLabel(int hour, String minute) {
    return '$hour:$minute';
  }

  @override
  String get settingsDisclaimerLabel => 'Ansvarsfriskrivning';

  @override
  String get settingsDistanceLabel => 'Avstånd';

  @override
  String get settingsEnergyUnitLabel => 'Energienhet';

  @override
  String get settingsFibreGoalDescription =>
      'Dagligt mål för fiber i gram. Standardvärdet är 30 g.';

  @override
  String get settingsFibreGoalLabel => 'Fibermål';

  @override
  String get settingsImperialLabel => 'Brittiska måttenheter (lbs, ft, oz)';

  @override
  String get settingsKcalAdjustmentLabel => 'Daglig justering i kcal';

  @override
  String get settingsKjAdjustmentLabel => 'Daily kJ adjustment';

  @override
  String get settingsKcalGoalInfoLabel => 'Så beräknas ditt mål';

  @override
  String get settingsIronGoalDescription =>
      'Dagligt mål för järn i milligram. Standardvärdet varierar med kön (8 mg för män, 18 mg för kvinnor, annars 14 mg).';

  @override
  String get settingsIronGoalLabel => 'Järnmål';

  @override
  String get settingsCategoryAbout => 'Om';

  @override
  String get settingsCategoryAppearance => 'Utseende';

  @override
  String get settingsCategoryData => 'Data';

  @override
  String get settingsCategoryDisplay => 'Visning';

  @override
  String get settingsCategoryGoals => 'Mål och näring';

  @override
  String get settingsCategoryUnits => 'Enheter och energi';

  @override
  String get settingsLabel => 'Inställningar';

  @override
  String get settingsLanguageLabel => 'Språk';

  @override
  String get settingsMaterialYouTitle => 'Använd systemets färger';

  @override
  String get settingsMaterialYouSubtitle =>
      'Matcha bakgrundsbildens accentfärg i Android 12 och senare.';

  @override
  String get settingsAccentColourTitle => 'Accentfärg';

  @override
  String get settingsAccentSubtitleMaterialYou => 'Material You';

  @override
  String get settingsAccentSubtitleCustom => 'Egen';

  @override
  String get settingsAccentSubtitleDefault => 'Standard';

  @override
  String get settingsAccentPresetsHeader => 'Välj en färg';

  @override
  String get settingsAccentCustomColour => 'Egen färg…';

  @override
  String get settingsAccentCustomSubtitle =>
      'Öppna nyansväljaren för ett exakt färgval';

  @override
  String get settingsAccentHexLabel => 'Hexkod';

  @override
  String get settingsAccentHexInvalid =>
      'Hexkoden verkar inte stämma. Den ska bestå av sex tecken: 0–9 och A–F.';

  @override
  String get settingsAccentHueTitle => 'Accentfärg';

  @override
  String get settingsAccentHueDisabledHint =>
      'Stäng av systemets färger för att välja en egen accentfärg.';

  @override
  String get settingsAccentHueReset => 'Återställ';

  @override
  String get settingsMacroSplitLabel => 'Fördelning av makronäringsämnen';

  @override
  String get settingsLicensesLabel => 'Licenser';

  @override
  String get settingsMagnesiumGoalDescription =>
      'Dagligt mål för magnesium i milligram. Standardvärdet varierar med kön (400 mg för män, 310 mg för kvinnor, annars 355 mg).';

  @override
  String get settingsMagnesiumGoalLabel => 'Magnesiummål';

  @override
  String get settingsMassLabel => 'Massa';

  @override
  String get settingsMetricLabel => 'Metriska måttenheter (kg, cm, ml)';

  @override
  String get settingsNotificationsLabel => 'Daglig påminnelse';

  @override
  String settingsNotificationsTimeLabel(String time) {
    return 'Tid för påminnelse: $time';
  }

  @override
  String get settingsNutrientGoalsHint =>
      'Personliga mål för varje näringsämne i dagsöversikten. När du anger ett eget mål använder dagboken det i stället för det dagliga standardvärdet.';

  @override
  String get settingsNutrientGoalsLabel => 'Näringsmål';

  @override
  String get settingsNutrientsHelp =>
      'Välj vilka näringsämnen som ska visas i dagsöversikten. Du kan när som helst visa dolda näringsämnen igen.';

  @override
  String get settingsNutrientsLabel => 'Näringsämnen';

  @override
  String get settingsNutrientsSubtitle =>
      'Välj vilka näringsämnen som visas i dagboksöversikten';

  @override
  String get settingsPerMealKcalShareBreakfast => 'Frukost';

  @override
  String get settingsPerMealKcalShareDescription =>
      'Fördela ditt dagliga energimål mellan frukost, lunch, middag och mellanmål. Andelarna måste bli 100 % tillsammans.';

  @override
  String get settingsPerMealKcalShareDinner => 'Middag';

  @override
  String get settingsPerMealKcalShareLabel => 'Andel av energimålet per måltid';

  @override
  String get settingsPerMealKcalShareLunch => 'Lunch';

  @override
  String get settingsPerMealKcalShareSnack => 'Mellanmål';

  @override
  String get settingsPotassiumGoalDescription =>
      'Dagligt mål för kalium i milligram. Standardvärdet är 3 500 mg.';

  @override
  String get settingsPotassiumGoalLabel => 'Kaliummål';

  @override
  String get settingsPrivacySettings => 'Integritetsinställningar';

  @override
  String get settingsDemoPrivacyNote =>
      'Kraschrapportering är inte tillgänglig när du visar exempeldata. Skapa din egen profil först.';

  @override
  String get settingsReportErrorLabel => 'Rapportera fel';

  @override
  String get settingsSaturatedFatGoalDescription =>
      'Daglig övre gräns för mättat fett i gram. Standardvärdet är 20 g.';

  @override
  String get settingsSaturatedFatGoalLabel => 'Mål för mättat fett';

  @override
  String get settingsShowActivityTracking => 'Visa aktivitetsregistrering';

  @override
  String get settingsShowMealMacros => 'Visa måltidernas makronäringsämnen';

  @override
  String get settingsShowMicronutrientsLabel => 'Visa mikronäringsämnen';

  @override
  String get settingsShowAiFeaturesLabel => 'Show AI Features';

  @override
  String get settingsShowAiFeaturesSubtitle =>
      'Snap meal and AI meal assistance. While off, nothing is sent to an AI model.';

  @override
  String get settingsDefaultToRawFoodUnitsLabel =>
      'Använd vikt eller volym som standard i stället för portioner';

  @override
  String get settingsDefaultToRawFoodUnitsSubtitle =>
      'Registrera livsmedel med en angiven portionsstorlek i vikt eller volym i stället. Du kan fortfarande välja portioner i listan över enheter.';

  @override
  String get settingsSodiumGoalDescription =>
      'Daglig övre gräns för natrium i milligram. Standardvärdet är 2 300 mg.';

  @override
  String get settingsSodiumGoalLabel => 'Natriummål';

  @override
  String get settingsSourceCodeLabel => 'Källkod';

  @override
  String get settingsSourcesLabel => 'Källor och referenser';

  @override
  String get settingsSugarsGoalDescription =>
      'Daglig övre gräns för sockerarter i gram. Standardvärdet är 50 g.';

  @override
  String get settingsSugarsGoalLabel => 'Mål för sockerarter';

  @override
  String get settingsSystemLabel => 'System';

  @override
  String get settingsThemeDarkLabel => 'Mörkt';

  @override
  String get settingsThemeLabel => 'Tema';

  @override
  String get settingsThemeLightLabel => 'Ljust';

  @override
  String get settingsThemeSystemDefaultLabel => 'Systemstandard';

  @override
  String get settingsUnitsLabel => 'Enheter';

  @override
  String get settingsFoodUnitsLabel => 'Enheter för livsmedel';

  @override
  String get settingsHeightUnitsLabel => 'Enheter för kroppslängd';

  @override
  String get settingsBodyWeightUnitLabel => 'Enhet för kroppsvikt';

  @override
  String get settingsFoodUnitsMetric => 'Metriska måttenheter (g, kg, ml, l)';

  @override
  String get settingsFoodUnitsImperial =>
      'Brittiska måttenheter (lbs, oz, fl oz)';

  @override
  String get settingsHeightUnitsMetric => 'Metriska måttenheter (mm, cm, m)';

  @override
  String get settingsHeightUnitsImperial => 'Brittiska måttenheter (ft, in)';

  @override
  String get settingsVitaminB12GoalDescription =>
      'Dagligt mål för vitamin B12 i mikrogram. Standardvärdet är 2,4 µg.';

  @override
  String get settingsVitaminB12GoalLabel => 'Mål för vitamin B12';

  @override
  String get settingsVitaminDGoalDescription =>
      'Dagligt mål för vitamin D i mikrogram. Standardvärdet är 15 µg.';

  @override
  String get settingsVitaminDGoalLabel => 'Mål för vitamin D';

  @override
  String get settingsVolumeLabel => 'Volym';

  @override
  String get shareActivityLabel => 'Dela träningspass';

  @override
  String get shareCodeErrorLabel =>
      'Couldn\'t share the code. Try again or copy it instead.';

  @override
  String get shareCodeLabel => 'Dela kod';

  @override
  String get shareFoodLabel => 'Share food';

  @override
  String get shareMealLabel => 'Dela måltid';

  @override
  String get shareQrTooLargeLabel =>
      'This code is too large for a QR image. Copy or share the code as text instead.';

  @override
  String get shareQrUnavailableLabel =>
      'Couldn\'t create a QR image. Copy or share the code as text instead.';

  @override
  String get shareRecipeLabel => 'Dela recept';

  @override
  String get snackExample => 't.ex. äpple, glass, choklad …';

  @override
  String get snackLabel => 'Mellanmål';

  @override
  String get sodiumLabel => 'natrium';

  @override
  String get sourcesActivityDescription =>
      'Kaloriförbrukningen under en aktivitet uppskattas som MET × kroppsvikt (kg) × varaktighet (timmar), med värden från Adult Compendium of Physical Activities.';

  @override
  String get sourcesActivityTitle =>
      'Aktiviteternas kaloriförbrukning (MET-värden)';

  @override
  String get sourcesBmiDescription =>
      'BMI beräknas som vikten (kg) dividerad med längden i kvadrat (m²). Hälsokategorierna (undervikt, normalvikt, övervikt, fetma grad I–III) följer Världshälsoorganisationens BMI-klassificering för vuxna.';

  @override
  String get sourcesBmiTitle => 'Kroppsmasseindex (BMI)';

  @override
  String get sourcesEnergyDescription =>
      'Dagliga energimål, basalmetabolism och koefficienter för fysisk aktivitet beräknas med formler från Institute of Medicine. Källa: Institute of Medicine (2005). Dietary Reference Intakes for Energy, Carbohydrate, Fiber, Fat, Fatty Acids, Cholesterol, Protein, and Amino Acids, kapitel 5 och tabell 5-5.';

  @override
  String get sourcesEnergyTitle => 'Energibehov (TDEE, BMR och aktivitetsnivå)';

  @override
  String get sourcesIconTooltip => 'Visa källor';

  @override
  String get sourcesMacrosDescription =>
      'Standardfördelningen med 60 % kolhydrater, 25 % fett och 15 % protein ligger inom de intervall för befolkningens näringsintag som WHO har publicerat. Du kan justera fördelningen under Inställningar → Beräkningar. Källa: WHO Technical Report Series 916 (2003), Diet, Nutrition and the Prevention of Chronic Diseases.';

  @override
  String get sourcesMacrosTitle => 'Fördelning av makronäringsämnen';

  @override
  String get sourcesNonBinaryDescription =>
      'Forskning om energiförbrukning har historiskt utgått från två könskategorier. Det finns därför ingen enskild validerad formel för total daglig energiförbrukning (TDEE) för icke-binära personer. I OpenNutriTracker kan du därför välja mellan ett genomsnittligt referensvärde, ett referensvärde för typisk östrogenprofil eller ett referensvärde för typisk testosteronprofil under Inställningar → Beräkningar. Om ett exakt värde har betydelse för din vård bör du tala med vårdpersonal som känner till din hormonstatus.';

  @override
  String get sourcesNutrientReferenceTitle => 'Referensvärden för näringsintag';

  @override
  String get sourcesNutrientReferenceDescription =>
      'De dagliga referensvärdena i dagbokens näringsöversikt kommer från sammanfattningen av Dietary Reference Intakes från Institute of Medicine, som anger mål för vuxna för respektive näringsämne.';

  @override
  String get sourcesNonBinaryTitle =>
      'Uppskattning av kaloribehov för icke-binära';

  @override
  String get sourcesOpenSourceLabel => 'Visa källa';

  @override
  String get sourcesScreenIntro =>
      'OpenNutriTracker använder väletablerade, vetenskapligt granskade metoder för alla beräkningar som visas. Referenserna nedan länkar till originalkällorna så att du själv kan kontrollera varje värde.';

  @override
  String get sugarLabel => 'sockerarter';

  @override
  String get suggestedLabel => 'Föreslaget';

  @override
  String get suppliedLabel => 'tillfört';

  @override
  String get transFatLabel => 'transfett';

  @override
  String get unitLabel => 'Enhet';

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
  String get warningLabel => 'Varning';

  @override
  String weeklyWeightGoalKgPerWeek(String rate) {
    return '$rate kg/vecka';
  }

  @override
  String get weeklyWeightGoalLabel => 'Viktförändring per vecka';

  @override
  String weeklyWeightGoalLbsPerWeek(String rate) {
    return '$rate lbs/vecka';
  }

  @override
  String get weeklyWeightGoalNoneLabel => 'Inte angivet';

  @override
  String get weightHistoryAddEntry => 'Lägg till registrering';

  @override
  String get weightHistoryChartEmptyState =>
      'Registrera vikten under minst två dagar för att se din trend.';

  @override
  String get weightHistoryDateLabel => 'Datum';

  @override
  String get weightHistoryNoEntries =>
      'Inga viktmätningar ännu. Lägg till din första för att börja följa trenden.';

  @override
  String get weightHistoryNoteLabel => 'Anteckning (valfritt)';

  @override
  String get weightHistoryWeightLabel => 'Vikt';

  @override
  String get weightLabel => 'Vikt';

  @override
  String yearsLabel(int age) {
    return '$age år';
  }

  @override
  String logWaterAmountLabel(int amount) {
    return 'Lägg till $amount ml';
  }

  @override
  String logWaterAmountLabelFlOz(int amount) {
    return 'Add $amount fl.oz';
  }

  @override
  String get logWaterDialogTitle => 'Registrera vattenintag';

  @override
  String get logWaterNothingToUndoLabel => 'Inget att ångra';

  @override
  String get logWaterUndoLabel => 'Ångra senaste';

  @override
  String get mlLabel => 'ml';

  @override
  String get settingsWaterGoalDescription =>
      'Används av vattenindikatorn på startskärmen.';

  @override
  String get settingsWaterGoalLabel => 'Dagligt mål för vattenintag';

  @override
  String waterChipLabel(int current, int goal) {
    return '$current / $goal ml';
  }

  @override
  String waterChipLabelFlOz(int current, int goal) {
    return '$current / $goal fl.oz';
  }

  @override
  String get zincLabel => 'zink';

  @override
  String get profileFastingEntry => 'Fastetimer';

  @override
  String get fastingTitle => 'Fastetimer';

  @override
  String get fastingSubtitle =>
      'En enkel timer för att följa tiden mellan måltiderna. Inga sviter att hålla igång, inga mål, bara klockan.';

  @override
  String get fastingWarningTitle => 'Innan du börjar';

  @override
  String get fastingWarningBody =>
      'Att följa tiden du fastar kan vara till hjälp för vissa och påfrestande för andra, särskilt om du har haft problem med ätandet. Om det gäller dig, sätt ditt välmående först. Stöd finns hos BEAT (Storbritannien) och NEDA (USA).';

  @override
  String get fastingWarningDecline => 'Inget för mig';

  @override
  String get fastingWarningAccept => 'Jag förstår, aktivera timern';

  @override
  String get fastingPresetCustom => 'Egen';

  @override
  String get fastingStart => 'Starta timern';

  @override
  String get fastingCancel => 'Avsluta fastan';

  @override
  String get fastingCancelConfirmTitle => 'Avsluta fastan nu?';

  @override
  String get fastingCancelConfirmBody =>
      'Detta avslutar den pågående fasteperioden.';

  @override
  String get fastingComplete => 'Fasteperioden är avslutad';

  @override
  String get fastingLinkBeat => 'BEAT (Storbritannien)';

  @override
  String get fastingLinkNeda => 'NEDA (USA)';

  @override
  String get fastingElapsedLabel => 'Förfluten tid';

  @override
  String fastingRemainingValue(String value) {
    return '$value kvar';
  }

  @override
  String fastingTargetValue(String value) {
    return 'Mål: $value';
  }

  @override
  String get hoursLabel => 'timmar';

  @override
  String get dialogCloseLabel => 'Stäng';

  @override
  String get customMealsRowMoreTooltip => 'Fler åtgärder';

  @override
  String get customMealsMergeAction => 'Slå ihop med ett annat eget livsmedel';

  @override
  String get customMealsMergePickerTitle =>
      'Välj det egna livsmedel som du vill slå ihop med';

  @override
  String get customMealsMergeChooseSurvivorTitle => 'Vilket ska behållas?';

  @override
  String get customMealsMergeContinueAction => 'Fortsätt';

  @override
  String get customMealsMergeConfirmTitle => 'Slå ihop egna livsmedel?';

  @override
  String customMealsMergeConfirmContent(String loser, String winner) {
    return 'Alla registreringar med $loser ändras så att de visar $winner i stället, och $loser tas bort från dina egna livsmedel. Detta kan inte ångras.';
  }

  @override
  String get customMealsMergeConfirmAction => 'Slå ihop';

  @override
  String customMealsMergeSuccessSnackbarOne(String winner) {
    return 'Sammanslagningen är klar – $winner har nu 1 registrering.';
  }

  @override
  String customMealsMergeSuccessSnackbarOther(int count, String winner) {
    return 'Sammanslagningen är klar – $winner har nu $count registreringar.';
  }

  @override
  String fastingHomeChipBody(String remaining) {
    return 'Fasta · $remaining kvar';
  }

  @override
  String get fastingNotificationChannelName => 'Fastetimer';

  @override
  String get fastingNotificationChannelDescription =>
      'Enstaka aviseringar när en fasteperiod når den inställda tiden.';

  @override
  String get fastingNotificationCompleteTitle => 'Fasteperioden är avslutad';

  @override
  String get fastingNotificationCompleteBody =>
      'Din inställda tid har uppnåtts.';

  @override
  String get profileImageLabel => 'Lägg till ett foto';

  @override
  String get profileImageReplace => 'Byt foto';

  @override
  String get profileImageRemove => 'Ta bort foto';

  @override
  String get switchProfileLabel => 'Byt profil';

  @override
  String get addProfileLabel => 'Lägg till profil';

  @override
  String get manageProfilesLabel => 'Hantera profiler';

  @override
  String get editProfileTitle => 'Redigera profil';

  @override
  String get profileNameLabel => 'Namn';

  @override
  String get profileNameHint => 'Profilnamn';

  @override
  String get defaultProfileName => 'Profil 1';

  @override
  String get profileActiveLabel => 'Aktiv';

  @override
  String get deleteProfileConfirmTitle => 'Ta bort profilen?';

  @override
  String get deleteProfileConfirmContent =>
      'Detta tar permanent bort profilen och alla dess data och kan inte ångras.';

  @override
  String get copyToProfileLabel => 'Kopiera till profil';

  @override
  String get copiedToProfileSnackbar => 'Måltiden har kopierats till profilen';

  @override
  String get copyActionLabel => 'Kopiera';

  @override
  String get quickAddActivityTitleLabel => 'Snabbregistrering av aktivitet';

  @override
  String get quickAddActivityDurationLabel => 'Varaktighet (min, valfritt)';

  @override
  String get quickAddActivityEnergyLabelKcal => 'Förbrukad energi (kcal)';

  @override
  String get quickAddActivityEnergyLabelKj => 'Förbrukad energi (kJ)';

  @override
  String get quickAddActivityAddedSnack => 'Aktiviteten har lagts till';

  @override
  String get quickAddActivityNameLabel => 'Namn (valfritt)';

  @override
  String get scannerLockOrientationTooltip => 'Lås till stående läge';

  @override
  String get scannerUnlockOrientationTooltip => 'Tillåt rotation';

  @override
  String get bulkAddTitle => 'Lägg till flera livsmedel';

  @override
  String get bulkAddInputHint => '2 ägg, 100 g rostat bröd, svart kaffe';

  @override
  String get bulkAddParseLabel => 'Hitta livsmedel';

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
    return 'Registrera $count livsmedel';
  }

  @override
  String get bulkAddNoMatchLabel =>
      'Det gick inte att hitta ett matchande livsmedel';

  @override
  String get bulkAddUncertainLabel => 'Kontrollera den här träffen';

  @override
  String get bulkAddSkipLabel => 'Hoppa över';

  @override
  String get bulkAddIncludeLabel => 'Ta med';

  @override
  String get bulkAddChooseFoodLabel => 'Välj ett annat livsmedel';

  @override
  String get bulkAddNothingToLogLabel => 'Inget att registrera ännu';

  @override
  String get bulkAddSearchFailedLabel =>
      'Det gick inte att söka efter dessa livsmedel';

  @override
  String get bulkAddCheckAmountLabel =>
      'Kontrollera enheten för den här mängden';

  @override
  String get bulkAddDefaultAmountLabel => 'Mängd saknas';

  @override
  String bulkAddErrorInvalidName(int number) {
    return 'Livsmedel $number: ogiltigt livsmedelsnamn';
  }

  @override
  String bulkAddErrorQuantityTooSmall(int number) {
    return 'Livsmedel $number: mängden måste vara större än 0';
  }

  @override
  String bulkAddErrorQuantityTooLarge(int number, int bound) {
    return 'Livsmedel $number: mängden får vara högst $bound';
  }

  @override
  String get bulkAddRowQuantityInvalid =>
      'Ange ett tal med högst två decimaler';

  @override
  String get bulkAddRowQuantityTooSmall => 'Mängden måste vara större än 0';

  @override
  String bulkAddRowQuantityTooLarge(int bound) {
    return 'Mängden får vara högst $bound';
  }

  @override
  String get settingsAiAssistLabel => 'AI-hjälp för måltider';

  @override
  String get settingsAiAssistNotConfiguredLabel => 'Av – ingen nyckel sparad';

  @override
  String get settingsAiAssistOnLabel => 'På';

  @override
  String get settingsAiAssistPausedLabel => 'Pausad – nyckel sparad';

  @override
  String get settingsAiAssistEnabledLabel => 'Använd AI-hjälp';

  @override
  String get aiAssistExperimentalLabel => 'Experimentell';

  @override
  String get aiAssistExperimentalNote =>
      'Funktionen kan ändras eller tas bort, och tillgängliga leverantörer och modeller kan ändras samtidigt.';

  @override
  String get aiConsentTitle => 'Innan du aktiverar funktionen';

  @override
  String get bulkAddModelHintLabel => 'En modell kan tolka detta åt dig';

  @override
  String get bulkAddModelHintKeyLabel => 'Med din egen API-nyckel';

  @override
  String get aiConsentChangeProviderNote =>
      'Du kan byta leverantör senare. Varje leverantörs villkor visas i Inställningar, och inget du skriver eller fotograferar skickas förrän du använder funktionen.';

  @override
  String get aiConsentOwnServerCheckNote =>
      'När du sparar serveradressen tillfrågas servern också om vilka modeller den erbjuder, och en inställningskontroll körs med en förutbestämd exempelrad och ett exempelfoto från oss – aldrig något av ditt material.';

  @override
  String get aiConsentAgreeLabel => 'JAG FÖRSTÅR';

  @override
  String get aiAssistDisclosureCommon =>
      'Din dagbok och din profil skickas aldrig. Näringsvärden kommer alltid från livsmedelsdatabaserna, aldrig från modellen. Nyckeln sparas endast på den här enheten: OpenNutriTracker får aldrig se den och betalar inte för användningen.';

  @override
  String get aiAssistDisclosureAnthropic =>
      'När en nyckel har sparats skickas texten som du skriver på skärmen för att lägga till flera livsmedel – och eventuella foton som du väljer att tolka där – till Anthropic. Foton skickas för den enskilda förfrågan och sparas aldrig.';

  @override
  String get aiAssistDisclosureOpenRouter =>
      'När en nyckel har sparats skickas texten som du skriver på skärmen för att lägga till flera livsmedel – och eventuella foton som du väljer att tolka där – till OpenRouter, som vidarebefordrar materialet till leverantören som kör din valda modell. OpenRouter vidarebefordrar också en kontoknuten identitet till leverantören vid varje förfrågan, och detta kan inte stängas av. OpenRouter sparar inte ditt innehåll utöver vad som behövs för att förmedla förfrågan, utom när det krävs för att upptäcka missbruk, för säkerhet eller fakturering eller för att följa lagen. Leverantören som kör modellen sparar det den tar emot enligt sin egen policy.';

  @override
  String get aiAssistDisclosureOpenAI =>
      'När en nyckel har sparats skickas texten som du skriver på skärmen för att lägga till flera livsmedel – och eventuella foton som du väljer att tolka där – till OpenAI. OpenAI sparar det du skickar i upp till 30 dagar för att övervaka missbruk, och längre om lagen kräver det eller om det skäligen behövs för att skydda tjänsterna eller en tredje part från skada.';

  @override
  String get aiAssistProviderOwnServerLabel => 'Din egen server';

  @override
  String get aiAssistEndpointFieldLabel => 'Serveradress';

  @override
  String get aiAssistModelFieldLabel => 'Modellnamn';

  @override
  String aiAssistDisclosureOwnServerSecure(String host) {
    return 'När en adress har sparats skickas texten som du skriver på skärmen för att lägga till flera livsmedel, och eventuella foton som du väljer att tolka där, till $host – en server som du driver. Ingen tredje part tar emot materialet, och projektet har ingen koppling till den datorn och kan inte lova något om vad den sparar. Anslutningen är krypterad.';
  }

  @override
  String aiAssistDisclosureOwnServerPlaintext(String host) {
    return 'När en adress har sparats skickas texten som du skriver på skärmen för att lägga till flera livsmedel, och eventuella foton som du väljer att tolka där, till $host – en server som du driver. Ingen tredje part tar emot materialet, och projektet har ingen koppling till den datorn och kan inte lova något om vad den sparar. Adressen använder vanlig HTTP, så anslutningen är inte krypterad: enheter längs nätverksvägen mellan den här telefonen och servern kan läsa det som skickas.';
  }

  @override
  String aiAssistDisclosureOwnServerGemini(String host) {
    return 'With an address saved, the text you type on the multi-item add screen, and any photo you choose to read there, is sent to Google\'s Gemini API at $host. This is not a server you run: Google receives it, and the project has no relationship with Google. On unpaid Gemini API use, Google may use what you send to improve its products and machine learning, and human reviewers may read it. On paid use, and on all use in the EEA, Switzerland and the UK, Google does not use it to improve its products, but logs it for a limited time to detect misuse.';
  }

  @override
  String get aiAssistEndpointInvalidLabel =>
      'Ange en adress som börjar med http:// eller https://';

  @override
  String get aiAssistModelRequiredLabel =>
      'Ange namnet på modellen som servern ska använda.';

  @override
  String get aiAssistEndpointPublicPlaintextLabel =>
      'Adressen är offentlig och okrypterad, så förfrågningar till den nekas. Använd https eller en privat adress.';

  @override
  String get aiAssistProbeSectionLabel => 'Inställningskontroll';

  @override
  String aiAssistProbeRunningLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minuter',
      one: 'en minut',
    );
    return 'Kontrollerar servern. De två kontrollerna körs efter varandra, så det kan ta upp till $_temp0. Du kan stänga detta; svaret finns här när du kommer tillbaka.';
  }

  @override
  String get aiAssistProbeCheckLabel => 'Kontrollera servern';

  @override
  String get aiAssistProbeTextLabel => 'Måltidstext';

  @override
  String get aiAssistProbePhotoLabel => 'Foton';

  @override
  String get aiAssistProbePassedLabel =>
      'Kontrollerad – servern svarade med livsmedel.';

  @override
  String get aiAssistProbeUnknownLabel => 'Inte kontrollerad ännu.';

  @override
  String get aiAssistProbeNoAnswerLabel =>
      'Kontrollerad – inget svar kom, så kontrollen gav ingen information om servern. Försök igen när den är igång och går att nå.';

  @override
  String get aiAssistProbeTextFailedLabel =>
      'Kontrollerad – modellen svarade utan livsmedel. Den lokala texttolkningen fungerar fortfarande för inskrivna måltider, och du kan fortfarande prova modellen.';

  @override
  String get aiAssistProbePhotoFailedLabel =>
      'Kontrollerad – modellen svarade utan livsmedel för ett foto, så fototolkning är inte tillgänglig för den här servern.';

  @override
  String get aiAssistLoadModelsLabel => 'Läs in modeller';

  @override
  String get aiAssistPickModelLabel => 'Välj en modell';

  @override
  String aiAssistModelsUnreachableLabel(String host) {
    return 'Det gick inte att nå $host. Servern kan vara i viloläge, på ett annat nätverk eller bakom ett VPN. Ange modellnamnet manuellt i stället.';
  }

  @override
  String aiAssistModelsEmptyLabel(String host) {
    return '$host svarade men listar inga modeller. Ange modellnamnet manuellt i stället.';
  }

  @override
  String aiAssistModelsRejectedLabel(String host) {
    return '$host svarade, men inte med en modellista. Kontrollera adressen eller ange modellnamnet manuellt i stället.';
  }

  @override
  String get aiAssistModelsInsecureLabel =>
      'Inget skickades: adressen är offentlig och okrypterad. Använd https eller ange modellnamnet manuellt i stället.';

  @override
  String get aiAssistProviderLabel => 'Leverantör';

  @override
  String get aiAssistModelLabel => 'Modell';

  @override
  String aiAssistServedByLabel(String provider) {
    return 'Körs av $provider';
  }

  @override
  String get aiAssistModelRecommendedLabel => 'Rekommenderad';

  @override
  String get aiAssistModelCheaperLabel =>
      'Billigare och sämre på foton av låg kvalitet';

  @override
  String get aiAssistModelMoreItemsLabel =>
      'Identifierar fler livsmedel i ett foto';

  @override
  String get aiAssistModelCheapestLabel => 'Billigast i den här listan';

  @override
  String get aiAssistModelCheaperThanRecommendedLabel =>
      'Cheaper than the recommended model';

  @override
  String get aiAssistNoKeyForProviderLabel =>
      'Ingen nyckel har sparats för den här leverantören.';

  @override
  String aiAssistKeyFieldLabel(String provider) {
    return 'API-nyckel för $provider';
  }

  @override
  String get aiAssistKeySavedLabel => 'Nyckeln har sparats';

  @override
  String get aiAssistRemoveKeyLabel => 'Ta bort nyckel';

  @override
  String get bulkAddReadByModelLabel => 'Tolkat av AI – kontrollera varje rad';

  @override
  String get bulkAddModelKeyRejectedLabel =>
      'AI-tolkningen kördes inte: din API-nyckel avvisades.';

  @override
  String get bulkAddModelUnsupportedLabel =>
      'AI-tolkningen kördes inte: den valda modellen kunde inte användas.';

  @override
  String get bulkAddModelNoCreditLabel =>
      'AI-tolkningen kördes inte: saldot på ditt konto hos leverantören är slut.';

  @override
  String get bulkAddModelInsecureServerLabel =>
      'AI-tolkningen kördes inte: adressen är offentlig och okrypterad.';

  @override
  String get bulkAddModelTimedOutLabel =>
      'AI-tolkningen kördes inte: servern svarade inte i tid.';

  @override
  String bulkAddWaitElapsedLabel(int seconds) {
    return 'Väntar på servern · $seconds s';
  }

  @override
  String get bulkAddWaitModelLoadingLabel =>
      'Servern kan hålla på att läsa in modellen. Den första förfrågan efter en tids uppehåll kan ta en eller två minuter. Det är normalt.';

  @override
  String get bulkAddWaitCancelLabel => 'Avbryt';

  @override
  String get bulkAddPhotoLabel => 'Tolka ett foto';

  @override
  String get bulkAddPhotoDisclosureCommon =>
      'OpenNutriTracker sparar ingen egen kopia, och fotot tas aldrig med i dina exporter.';

  @override
  String get bulkAddPhotoDisclosureAnthropic =>
      'Fotot skickas till Anthropic för att identifiera livsmedlen i det.';

  @override
  String bulkAddPhotoDisclosureOpenRouter(String provider) {
    return 'Fotot skickas till OpenRouter, som vidarebefordrar det till $provider för att identifiera livsmedlen i det.';
  }

  @override
  String get bulkAddPhotoDisclosureOpenAI =>
      'Fotot skickas till OpenAI för att identifiera livsmedlen i det. OpenAI sparar fotot i upp till 30 dagar för att övervaka missbruk, och längre om lagen kräver det eller om det skäligen behövs för att skydda tjänsterna eller en tredje part från skada.';

  @override
  String bulkAddPhotoDisclosureOwnServer(String host) {
    return 'Fotot skickas till $host för att identifiera livsmedlen i det.';
  }

  @override
  String get bulkAddReadFromPhotoLabel =>
      'Tolkat från ett foto – kontrollera varje livsmedel och mängd';

  @override
  String get bulkAddPhotoUnavailableLabel =>
      'Aktivera AI-hjälp för måltider i Inställningar för att tolka foton';

  @override
  String get bulkAddPhotoKeyRejectedLabel =>
      'Din API-nyckel avvisades. Kontrollera den i Inställningar.';

  @override
  String get bulkAddPhotoCameraFailedLabel =>
      'Det gick inte att öppna kameran. Kontrollera kamerabehörigheten och försök igen.';

  @override
  String get bulkAddPhotoFailedLabel =>
      'Det gick inte att tolka fotot. Kontrollera anslutningen och försök igen.';

  @override
  String get bulkAddPhotoUnreadableLabel =>
      'Det gick inte att använda bilden. Prova ett annat foto.';

  @override
  String get bulkAddPhotoUnsupportedLabel =>
      'Modellen kan inte tolka foton. Välj en annan i Inställningar eller skriv in livsmedlen i stället.';

  @override
  String get bulkAddPhotoNoCreditLabel =>
      'Förfrågan kunde inte betalas: saldot på ditt konto hos leverantören är slut. Fyll på saldot hos leverantören eller skriv in livsmedlen i stället.';

  @override
  String get bulkAddPhotoNoFoodLabel =>
      'Inga livsmedel hittades i fotot. Prova ett annat foto eller skriv in livsmedlen i stället.';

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
  String get settingsHealthSyncSubtitle => 'Importera träningspass';

  @override
  String healthSyncAutoImportLabel(String platform) {
    return 'Importera träningspass automatiskt från $platform';
  }

  @override
  String get healthSyncKcalMultiplierLabel =>
      'Tillgodoräknade träningskalorier';

  @override
  String get healthSyncKcalMultiplierSubtitle =>
      'Kroppen kompenserar vanligtvis för träning genom att förbruka färre kalorier resten av dagen. Med 100 % räknas varje träningskalori till godo i ditt dagliga mål.';

  @override
  String healthSyncKcalMultiplierValueLabel(int percent) {
    return '$percent %';
  }

  @override
  String healthSyncSuggestedLabel(int percent) {
    return 'Föreslaget för dig: $percent %';
  }

  @override
  String get healthSyncImportNowLabel => 'Importera nu';

  @override
  String healthSyncLastImportLabel(String time) {
    return 'Senaste import: $time';
  }

  @override
  String get healthSyncNeverImportedLabel =>
      'Inga träningspass har importerats ännu';

  @override
  String healthSyncImportedCountLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count träningspass har importerats',
      one: '1 träningspass har importerats',
      zero: 'Inga nya träningspass',
    );
    return '$_temp0';
  }

  @override
  String healthSyncPermissionDeniedLabel(String platform) {
    return 'Åtkomst till $platform beviljades inte. Tillåt OpenNutriTracker att läsa träningspass för att kunna importera dem.';
  }

  @override
  String healthSyncDisclosureTitle(String platform) {
    return 'Importera träningspass från $platform?';
  }

  @override
  String healthSyncDisclosureBody(String platform) {
    return 'OpenNutriTracker läser dina avslutade träningspass från $platform: typen av träning, när passen ägde rum, hur länge de varade och den angivna energiförbrukningen.\n\nTräningspassen sparas i dagboken som aktiviteter som du kan redigera eller ta bort. Den angivna energiförbrukningen höjer dagens energimål med en andel som du väljer.';
  }

  @override
  String healthSyncDisclosureBodyFatAddendum(String platform) {
    return 'OpenNutriTracker läser också den senast registrerade kroppsfettprocenten i $platform. Värdet används för att föreslå hur stor andelen ska vara.';
  }

  @override
  String healthSyncDisclosureFooter(String platform) {
    return 'Inget skrivs tillbaka till $platform, och inget skickas någonstans – allt stannar på den här enheten.\n\nDu kan stänga av funktionen när som helst. Då slutar appen läsa in uppgifter.';
  }

  @override
  String get healthSyncDisclosureContinueAction => 'Fortsätt';

  @override
  String get healthSyncUnavailableLabel =>
      'Hälsodata är inte tillgängliga på den här enheten. Import av träningspass kräver Health Connect på Android eller Apple Health på iOS.';

  @override
  String get sourcesEnergyCompensationTitle =>
      'Tillgodoräknade träningskalorier';

  @override
  String get sourcesEnergyCompensationDescription =>
      'För importerade träningspass räknas en mindre energimängd till godo än den som enheten anger. Människor kompenserar för träning genom att förbruka färre kalorier under resten av dagen – ungefär 28 % i genomsnitt, och mer vid högre kroppsfettprocent. Den föreslagna andelen bygger på denna forskning och kan ändras under Inställningar → Hälsosynkronisering. Själva energiförbrukningen anges av appen eller enheten som registrerade träningspasset och beräknas inte med appens MET-formel.';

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
