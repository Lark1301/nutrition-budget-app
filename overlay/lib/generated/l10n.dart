// GENERATED CODE - DO NOT MODIFY BY HAND
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'l10n_ar.dart';
import 'l10n_cs.dart';
import 'l10n_de.dart';
import 'l10n_en.dart';
import 'l10n_es.dart';
import 'l10n_fr.dart';
import 'l10n_hu.dart';
import 'l10n_it.dart';
import 'l10n_nl.dart';
import 'l10n_pl.dart';
import 'l10n_ru.dart';
import 'l10n_sk.dart';
import 'l10n_sv.dart';
import 'l10n_tr.dart';
import 'l10n_uk.dart';
import 'l10n_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of S
/// returned by `S.of(context)`.
///
/// Applications need to include `S.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: S.localizationsDelegates,
///   supportedLocales: S.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the S.supportedLocales
/// property.
abstract class S {
  S(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static S of(BuildContext context) {
    return Localizations.of<S>(context, S)!;
  }

  static const LocalizationsDelegate<S> delegate = _SDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ar'),
    Locale('cs'),
    Locale('de'),
    Locale('es'),
    Locale('fr'),
    Locale('hu'),
    Locale('it'),
    Locale('nl'),
    Locale('pl'),
    Locale('ru'),
    Locale('sk'),
    Locale('sv'),
    Locale('tr'),
    Locale('uk'),
    Locale('zh'),
    Locale('zh', 'TW'),
  ];

  /// No description provided for @activityExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. running, biking, yoga ...'**
  String get activityExample;

  /// No description provided for @activityLabel.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activityLabel;

  /// No description provided for @addItemLabel.
  ///
  /// In en, this message translates to:
  /// **'Add new Item:'**
  String get addItemLabel;

  /// No description provided for @addLabel.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addLabel;

  /// Screen reader label of the plus at the foot of a meal or activity list, e.g. 'Add to Breakfast'.
  ///
  /// In en, this message translates to:
  /// **'Add to {section}'**
  String addToSectionLabel(String section);

  /// No description provided for @additionalInfoLabelCompendium2011.
  ///
  /// In en, this message translates to:
  /// **'Information provided\n by the \n\'2024 Compendium\n of Physical Activities\''**
  String get additionalInfoLabelCompendium2011;

  /// No description provided for @additionalInfoLabelCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom Meal Item'**
  String get additionalInfoLabelCustom;

  /// No description provided for @additionalInfoLabelFDC.
  ///
  /// In en, this message translates to:
  /// **'More Information at\nFoodData Central'**
  String get additionalInfoLabelFDC;

  /// No description provided for @additionalInfoLabelSource.
  ///
  /// In en, this message translates to:
  /// **'More Information at\n{sourceName}'**
  String additionalInfoLabelSource(String sourceName);

  /// No description provided for @foodSourcesAlwaysEnabledLabel.
  ///
  /// In en, this message translates to:
  /// **'Always enabled'**
  String get foodSourcesAlwaysEnabledLabel;

  /// No description provided for @foodSourcesHelpText.
  ///
  /// In en, this message translates to:
  /// **'Search results come from these food databases. Open Food Facts powers the product and barcode search and is always enabled.'**
  String get foodSourcesHelpText;

  /// No description provided for @machineTranslatedNameHint.
  ///
  /// In en, this message translates to:
  /// **'Name translated automatically'**
  String get machineTranslatedNameHint;

  /// No description provided for @measureUnitBar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{bar} other{bars}}'**
  String measureUnitBar(num count);

  /// No description provided for @measureUnitBottle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{bottle} other{bottles}}'**
  String measureUnitBottle(num count);

  /// No description provided for @measureUnitCan.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{can} other{cans}}'**
  String measureUnitCan(num count);

  /// No description provided for @measureUnitCup.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{cup} other{cups}}'**
  String measureUnitCup(num count);

  /// No description provided for @measureUnitEgg.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{egg} other{eggs}}'**
  String measureUnitEgg(num count);

  /// No description provided for @measureUnitPackage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{package} other{packages}}'**
  String measureUnitPackage(num count);

  /// No description provided for @measureUnitPiece.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{piece} other{pieces}}'**
  String measureUnitPiece(num count);

  /// No description provided for @measureUnitPortion.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{portion} other{portions}}'**
  String measureUnitPortion(num count);

  /// No description provided for @measureUnitServing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{serving} other{servings}}'**
  String measureUnitServing(num count);

  /// No description provided for @measureUnitSlice.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{slice} other{slices}}'**
  String measureUnitSlice(num count);

  /// No description provided for @measureUnitTablespoon.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{tablespoon} other{tablespoons}}'**
  String measureUnitTablespoon(num count);

  /// No description provided for @measureUnitTeaspoon.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{teaspoon} other{teaspoons}}'**
  String measureUnitTeaspoon(num count);

  /// No description provided for @settingsFoodSourcesLabel.
  ///
  /// In en, this message translates to:
  /// **'Food databases'**
  String get settingsFoodSourcesLabel;

  /// No description provided for @settingsFoodSourcesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose where food search results come from'**
  String get settingsFoodSourcesSubtitle;

  /// No description provided for @onboardingOtherOptionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Other options'**
  String get onboardingOtherOptionsLabel;

  /// No description provided for @onboardingOtherOptionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Personalize the app — you can change everything later in Settings'**
  String get onboardingOtherOptionsSubtitle;

  /// No description provided for @additionalInfoLabelOFF.
  ///
  /// In en, this message translates to:
  /// **'More Information at\nOpenFoodFacts'**
  String get additionalInfoLabelOFF;

  /// No description provided for @additionalInfoLabelRecipe.
  ///
  /// In en, this message translates to:
  /// **'Custom Recipe'**
  String get additionalInfoLabelRecipe;

  /// No description provided for @additionalInfoLabelUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown Meal Item'**
  String get additionalInfoLabelUnknown;

  /// No description provided for @ageLabel.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get ageLabel;

  /// No description provided for @allItemsLabel.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allItemsLabel;

  /// No description provided for @alphaVersionName.
  ///
  /// In en, this message translates to:
  /// **'[Alpha]'**
  String get alphaVersionName;

  /// No description provided for @appDescription.
  ///
  /// In en, this message translates to:
  /// **'NutriTier is a free and open-source calorie and nutrient tracker that respects your privacy.'**
  String get appDescription;

  /// No description provided for @appLicenseLabel.
  ///
  /// In en, this message translates to:
  /// **'GPL-3.0 license'**
  String get appLicenseLabel;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'NutriTier'**
  String get appTitle;

  /// No description provided for @appVersionName.
  ///
  /// In en, this message translates to:
  /// **'Version {versionNumber}'**
  String appVersionName(String versionNumber);

  /// No description provided for @barcodeInvalidEan13CheckDigit.
  ///
  /// In en, this message translates to:
  /// **'This 13-digit barcode looks miskeyed: its last digit doesn\'t match the rest'**
  String get barcodeInvalidEan13CheckDigit;

  /// No description provided for @baseQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Nutrition is per'**
  String get baseQuantityLabel;

  /// No description provided for @bmiInfo.
  ///
  /// In en, this message translates to:
  /// **'Body Mass Index (BMI) is a index to classify overweight and obesity in adults. It is defined as weight in kilograms divided by the square of height in meters (kg/m²).\n\nBMI does not differentiate between fat and muscle mass and can be misleading for some individuals.'**
  String get bmiInfo;

  /// No description provided for @bmiInfoClassificationSection.
  ///
  /// In en, this message translates to:
  /// **'WHO classification'**
  String get bmiInfoClassificationSection;

  /// No description provided for @bmiInfoFormulaSection.
  ///
  /// In en, this message translates to:
  /// **'Formula'**
  String get bmiInfoFormulaSection;

  /// No description provided for @bmiInfoScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'How your BMI is calculated'**
  String get bmiInfoScreenTitle;

  /// No description provided for @bmiLabel.
  ///
  /// In en, this message translates to:
  /// **'BMI'**
  String get bmiLabel;

  /// No description provided for @breakfastExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. cereal, milk, coffee ...'**
  String get breakfastExample;

  /// No description provided for @breakfastLabel.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get breakfastLabel;

  /// No description provided for @burnedLabel.
  ///
  /// In en, this message translates to:
  /// **'burned'**
  String get burnedLabel;

  /// No description provided for @buttonNextLabel.
  ///
  /// In en, this message translates to:
  /// **'NEXT'**
  String get buttonNextLabel;

  /// No description provided for @buttonResetLabel.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get buttonResetLabel;

  /// No description provided for @buttonSaveLabel.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get buttonSaveLabel;

  /// No description provided for @buttonStartLabel.
  ///
  /// In en, this message translates to:
  /// **'START'**
  String get buttonStartLabel;

  /// No description provided for @buttonYesLabel.
  ///
  /// In en, this message translates to:
  /// **'YES'**
  String get buttonYesLabel;

  /// No description provided for @calciumLabel.
  ///
  /// In en, this message translates to:
  /// **'calcium'**
  String get calciumLabel;

  /// No description provided for @calculationsMacronutrientsDistributionLabel.
  ///
  /// In en, this message translates to:
  /// **'Macros distribution'**
  String get calculationsMacronutrientsDistributionLabel;

  /// No description provided for @calculationsMacrosDistribution.
  ///
  /// In en, this message translates to:
  /// **'{pctCarbs}% carbs, {pctFats}% fats, {pctProteins}% proteins'**
  String calculationsMacrosDistribution(
    Object pctCarbs,
    Object pctFats,
    Object pctProteins,
  );

  /// No description provided for @calculationsRecommendedLabel.
  ///
  /// In en, this message translates to:
  /// **'(recommended)'**
  String get calculationsRecommendedLabel;

  /// No description provided for @calculationsTDEEIOM2006Label.
  ///
  /// In en, this message translates to:
  /// **'Institute of Medicine Equation (2005)'**
  String get calculationsTDEEIOM2006Label;

  /// No description provided for @calculationsTDEELabel.
  ///
  /// In en, this message translates to:
  /// **'TDEE equation'**
  String get calculationsTDEELabel;

  /// Spoken by VoiceOver for the iOS home-screen calorie widget.
  ///
  /// In en, this message translates to:
  /// **'{consumed} of {goal} kilocalories'**
  String calorieWidgetAccessibilityLabel(String consumed, String goal);

  /// Subtitle of the calorie widget in the iOS widget gallery.
  ///
  /// In en, this message translates to:
  /// **'Today\'s calories eaten and your goal.'**
  String get calorieWidgetDescription;

  /// Shown under the kcal eaten inside the calorie widget's progress ring, e.g. 'of 2000'.
  ///
  /// In en, this message translates to:
  /// **'of {goal}'**
  String calorieWidgetGoalLabel(String goal);

  /// Calorie widget placeholder, shown until the app has written today's figures.
  ///
  /// In en, this message translates to:
  /// **'Open the app'**
  String get calorieWidgetOpenAppHint;

  /// No description provided for @caloriesProfileAveragedLabel.
  ///
  /// In en, this message translates to:
  /// **'Averaged reference (default)'**
  String get caloriesProfileAveragedLabel;

  /// No description provided for @caloriesProfileEstrogenTypicalLabel.
  ///
  /// In en, this message translates to:
  /// **'Estrogen-typical reference'**
  String get caloriesProfileEstrogenTypicalLabel;

  /// No description provided for @caloriesProfileInfoBody.
  ///
  /// In en, this message translates to:
  /// **'There isn\'t a published non-binary calorie baseline — the reference equations are built around male and female samples. We use an average of the two by default, a neutral starting point that doesn\'t ask you to disclose more about your body. The kcal slider in Settings is always available to fine-tune; this is a starting point, not a precise estimate.'**
  String get caloriesProfileInfoBody;

  /// No description provided for @caloriesProfileInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Calorie reference'**
  String get caloriesProfileInfoTitle;

  /// No description provided for @caloriesProfileTestosteroneTypicalLabel.
  ///
  /// In en, this message translates to:
  /// **'Testosterone-typical reference'**
  String get caloriesProfileTestosteroneTypicalLabel;

  /// No description provided for @carbohydrateLabel.
  ///
  /// In en, this message translates to:
  /// **'carbohydrate'**
  String get carbohydrateLabel;

  /// No description provided for @carbsLabel.
  ///
  /// In en, this message translates to:
  /// **'carbs'**
  String get carbsLabel;

  /// No description provided for @carbsLabelShort.
  ///
  /// In en, this message translates to:
  /// **'c'**
  String get carbsLabelShort;

  /// No description provided for @cholesterolLabel.
  ///
  /// In en, this message translates to:
  /// **'cholesterol'**
  String get cholesterolLabel;

  /// No description provided for @chooseWeeklyWeightGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Weekly weight rate'**
  String get chooseWeeklyWeightGoalLabel;

  /// No description provided for @chooseWeightGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Choose Weight Goal'**
  String get chooseWeightGoalLabel;

  /// No description provided for @clearOffCacheConfirmContent.
  ///
  /// In en, this message translates to:
  /// **'Removes the locally cached search and scan results from Open Food Facts and FDC. The cache rebuilds automatically as you search and scan products. Your custom meals are not affected.'**
  String get clearOffCacheConfirmContent;

  /// No description provided for @clearOffCacheConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear cached items?'**
  String get clearOffCacheConfirmTitle;

  /// No description provided for @clearOffCacheLabel.
  ///
  /// In en, this message translates to:
  /// **'Clear cached items'**
  String get clearOffCacheLabel;

  /// No description provided for @clearOffCacheSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} item(s) · {size}'**
  String clearOffCacheSubtitle(int count, String size);

  /// No description provided for @cmLabel.
  ///
  /// In en, this message translates to:
  /// **'cm'**
  String get cmLabel;

  /// No description provided for @codeCopiedLabel.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get codeCopiedLabel;

  /// No description provided for @copyCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get copyCodeLabel;

  /// No description provided for @copyDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Which meal type do you want to copy to?'**
  String get copyDialogTitle;

  /// No description provided for @copyOrDeleteTimeDialogContent.
  ///
  /// In en, this message translates to:
  /// **'With \"Copy to today\" you can copy the meal to today. With \"Delete\" you can delete the meal.'**
  String get copyOrDeleteTimeDialogContent;

  /// No description provided for @copyOrDeleteTimeDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you want to do?'**
  String get copyOrDeleteTimeDialogTitle;

  /// No description provided for @createCustomDialogContent.
  ///
  /// In en, this message translates to:
  /// **'Do you want create a custom meal item?'**
  String get createCustomDialogContent;

  /// No description provided for @createCustomDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Create custom meal item?'**
  String get createCustomDialogTitle;

  /// No description provided for @createRecipeTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Recipe'**
  String get createRecipeTitle;

  /// No description provided for @csvImportContributeOffAndroidLink.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get csvImportContributeOffAndroidLink;

  /// No description provided for @csvImportContributeOffIosLink.
  ///
  /// In en, this message translates to:
  /// **'iOS'**
  String get csvImportContributeOffIosLink;

  /// No description provided for @csvImportContributeOffPrefix.
  ///
  /// In en, this message translates to:
  /// **'Have a barcode? Help everyone by contributing the product to Open Food Facts:'**
  String get csvImportContributeOffPrefix;

  /// No description provided for @csvImportErrorLabel.
  ///
  /// In en, this message translates to:
  /// **'Could not read CSV file. Check the format and try again.'**
  String get csvImportErrorLabel;

  /// No description provided for @csvImportPartialLabel.
  ///
  /// In en, this message translates to:
  /// **'Imported {imported} meal(s); {skipped} row(s) were skipped due to invalid data.'**
  String csvImportPartialLabel(int imported, int skipped);

  /// No description provided for @csvImportSuccessLabel.
  ///
  /// In en, this message translates to:
  /// **'Imported {count} meal(s).'**
  String csvImportSuccessLabel(int count);

  /// No description provided for @customActivityDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter calories burned directly, for workouts that aren\'t in the list or readings from a fitness tracker'**
  String get customActivityDescription;

  /// No description provided for @customActivityDescriptionKj.
  ///
  /// In en, this message translates to:
  /// **'Enter kilojoules burned directly, for workouts that aren\'t in the list or readings from a fitness tracker'**
  String get customActivityDescriptionKj;

  /// No description provided for @customActivityKcalHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 250'**
  String get customActivityKcalHint;

  /// No description provided for @customActivityKcalLabel.
  ///
  /// In en, this message translates to:
  /// **'Calories burned'**
  String get customActivityKcalLabel;

  /// No description provided for @customActivityName.
  ///
  /// In en, this message translates to:
  /// **'Custom activity'**
  String get customActivityName;

  /// No description provided for @customActivityNameFieldHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Evening bike commute'**
  String get customActivityNameFieldHint;

  /// No description provided for @customActivityNameFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get customActivityNameFieldLabel;

  /// No description provided for @customActivityPickFromTemplate.
  ///
  /// In en, this message translates to:
  /// **'Pick from saved templates'**
  String get customActivityPickFromTemplate;

  /// No description provided for @customActivitySaveAsTemplate.
  ///
  /// In en, this message translates to:
  /// **'Save as template for next time'**
  String get customActivitySaveAsTemplate;

  /// No description provided for @customActivityTemplatesEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t saved any templates yet. Tick \"Save as template for next time\" to remember a Custom activity for later.'**
  String get customActivityTemplatesEmpty;

  /// No description provided for @customMealBarcodeHint.
  ///
  /// In en, this message translates to:
  /// **'Scan or type a barcode to recall this meal later'**
  String get customMealBarcodeHint;

  /// No description provided for @customMealBarcodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Barcode must be 8 to 14 digits'**
  String get customMealBarcodeInvalid;

  /// No description provided for @customMealBarcodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get customMealBarcodeLabel;

  /// No description provided for @customMealBarcodeScanButton.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get customMealBarcodeScanButton;

  /// No description provided for @customMealFormAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get customMealFormAdvanced;

  /// No description provided for @customMealFormAdvancedHelp.
  ///
  /// In en, this message translates to:
  /// **'Set the sizes and per-100 values for precise scaling.'**
  String get customMealFormAdvancedHelp;

  /// No description provided for @customMealFormModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Form view'**
  String get customMealFormModeLabel;

  /// No description provided for @customMealFormSimple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get customMealFormSimple;

  /// No description provided for @customMealFormSimpleHelp.
  ///
  /// In en, this message translates to:
  /// **'Type the totals for one serving.'**
  String get customMealFormSimpleHelp;

  /// No description provided for @customMealFormSimpleFieldHelper.
  ///
  /// In en, this message translates to:
  /// **'{unit} in one serving'**
  String customMealFormSimpleFieldHelper(String unit);

  /// No description provided for @customMealsDeleteConfirmContent.
  ///
  /// In en, this message translates to:
  /// **'All diary entries in this profile that use this meal will also be removed.'**
  String get customMealsDeleteConfirmContent;

  /// No description provided for @customMealsDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete custom meal?'**
  String get customMealsDeleteConfirmTitle;

  /// No description provided for @customMealsEmptyLabel.
  ///
  /// In en, this message translates to:
  /// **'No custom meals saved yet.'**
  String get customMealsEmptyLabel;

  /// No description provided for @dailyKcalAdjustmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily Kcal adjustment:'**
  String get dailyKcalAdjustmentLabel;

  /// No description provided for @dailyKjAdjustmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily kJ adjustment:'**
  String get dailyKjAdjustmentLabel;

  /// No description provided for @dataCollectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Send crash reports to help fix bugs. No food log or weight data is included.'**
  String get dataCollectionLabel;

  /// No description provided for @deleteAllLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete all'**
  String get deleteAllLabel;

  /// No description provided for @settingsDeleteAllDataLabel.
  ///
  /// In en, this message translates to:
  /// **'Reset profile data'**
  String get settingsDeleteAllDataLabel;

  /// No description provided for @settingsDeleteAllDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Profile, meals, activities, weight history and fasting sessions'**
  String get settingsDeleteAllDataSubtitle;

  /// No description provided for @settingsDeleteAllDataConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset profile data?'**
  String get settingsDeleteAllDataConfirmTitle;

  /// No description provided for @settingsDeleteAllDataConfirmContent.
  ///
  /// In en, this message translates to:
  /// **'This removes your profile, meals, activities, weight history and fasting sessions for the current profile only. It also removes any AI provider key and server address, which are shared by every profile on this device. Shared content (custom meals, recipes, activity templates) and the Open Food Facts and USDA Food Data Central catalogues are not affected. This cannot be undone.'**
  String get settingsDeleteAllDataConfirmContent;

  /// No description provided for @policyChangeNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'We updated the privacy policy'**
  String get policyChangeNoticeTitle;

  /// No description provided for @policyChangeNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing the app does has changed. What changed is how much of it we tell you.\n\nServices that were always receiving your searches are now named. There is a new section covering health data, for the workout import you can switch on. And we now disclose the approximate location our food-search backend records alongside a request, and keeps for 24 hours.\n\nYour diary stays on your device, as it always has.'**
  String get policyChangeNoticeBody;

  /// No description provided for @policyChangeNoticeReadAction.
  ///
  /// In en, this message translates to:
  /// **'Read the policy'**
  String get policyChangeNoticeReadAction;

  /// No description provided for @policyChangeNoticeDismissAction.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get policyChangeNoticeDismissAction;

  /// No description provided for @settingsDeleteAllDataConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Reset profile'**
  String get settingsDeleteAllDataConfirmAction;

  /// No description provided for @lowKcalWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'This daily target is on the low side'**
  String get lowKcalWarningTitle;

  /// No description provided for @lowKcalWarningBody.
  ///
  /// In en, this message translates to:
  /// **'Most adults shouldn\'t eat fewer than {threshold} kcal a day for any length of time without medical guidance. Please consider speaking with a healthcare professional before sticking with a target this low.'**
  String lowKcalWarningBody(int threshold);

  /// No description provided for @lowKcalWarningViewDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'View disclaimer'**
  String get lowKcalWarningViewDisclaimer;

  /// No description provided for @deleteSelectedRecipesConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {count} recipe(s)?'**
  String deleteSelectedRecipesConfirmTitle(int count);

  /// No description provided for @deleteTimeDialogContent.
  ///
  /// In en, this message translates to:
  /// **'Do you want to delete the selected item?'**
  String get deleteTimeDialogContent;

  /// No description provided for @deleteTimeDialogPluralContent.
  ///
  /// In en, this message translates to:
  /// **'Do you want to delete all items of this meal?'**
  String get deleteTimeDialogPluralContent;

  /// No description provided for @deleteTimeDialogPluralTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Items?'**
  String get deleteTimeDialogPluralTitle;

  /// No description provided for @deleteTimeDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Item?'**
  String get deleteTimeDialogTitle;

  /// No description provided for @dialogCancelLabel.
  ///
  /// In en, this message translates to:
  /// **'CANCEL'**
  String get dialogCancelLabel;

  /// No description provided for @dialogCopyLabel.
  ///
  /// In en, this message translates to:
  /// **'Copy to today'**
  String get dialogCopyLabel;

  /// No description provided for @dialogDeleteLabel.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get dialogDeleteLabel;

  /// No description provided for @dialogOKLabel.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get dialogOKLabel;

  /// No description provided for @diaryFutureDateWarning.
  ///
  /// In en, this message translates to:
  /// **'You are editing a future date'**
  String get diaryFutureDateWarning;

  /// No description provided for @diaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Diary'**
  String get diaryLabel;

  /// No description provided for @diaryMealKcalConsumedOfTarget.
  ///
  /// In en, this message translates to:
  /// **'{consumed} / {target} {unit}'**
  String diaryMealKcalConsumedOfTarget(
    String consumed,
    String target,
    String unit,
  );

  /// No description provided for @diaryNutrientPanelDataDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Only nutrients tracked on the meals you logged are summed here. A meal missing a value contributes nothing to that nutrient — so these totals may underreport.'**
  String get diaryNutrientPanelDataDisclaimer;

  /// No description provided for @diaryNutrientPanelTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s nutrients'**
  String get diaryNutrientPanelTitle;

  /// No description provided for @driPanelInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Reference intake'**
  String get driPanelInfoTitle;

  /// No description provided for @driPanelInfoBody.
  ///
  /// In en, this message translates to:
  /// **'These reference amounts come from the IOM Dietary Reference Intakes for adults and vary by age and gender. They\'re a point of reference, not a target — your own needs may differ.'**
  String get driPanelInfoBody;

  /// No description provided for @driPanelInfoLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Source: IOM Dietary Reference Intakes'**
  String get driPanelInfoLinkLabel;

  /// No description provided for @driPanelReferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'ref {value}'**
  String driPanelReferenceLabel(String value);

  /// No description provided for @diarySortByCarbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs (high to low)'**
  String get diarySortByCarbs;

  /// No description provided for @diarySortByFat.
  ///
  /// In en, this message translates to:
  /// **'Fat (high to low)'**
  String get diarySortByFat;

  /// No description provided for @diarySortByKcal.
  ///
  /// In en, this message translates to:
  /// **'Calories (high to low)'**
  String get diarySortByKcal;

  /// No description provided for @diarySortByLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get diarySortByLabel;

  /// No description provided for @diarySortByProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein (high to low)'**
  String get diarySortByProtein;

  /// No description provided for @diarySortByTime.
  ///
  /// In en, this message translates to:
  /// **'Time added'**
  String get diarySortByTime;

  /// No description provided for @dinnerExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. soup, chicken, wine ...'**
  String get dinnerExample;

  /// No description provided for @dinnerLabel.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get dinnerLabel;

  /// No description provided for @discardChangesConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardChangesConfirmLabel;

  /// No description provided for @discardChangesContent.
  ///
  /// In en, this message translates to:
  /// **'Your unsaved changes will be lost.'**
  String get discardChangesContent;

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChangesTitle;

  /// No description provided for @disclaimerAcknowledgeLabel.
  ///
  /// In en, this message translates to:
  /// **'I understand'**
  String get disclaimerAcknowledgeLabel;

  /// No description provided for @disclaimerText.
  ///
  /// In en, this message translates to:
  /// **'NutriTier is not a medical application. All data provided is not validated and should be used with caution. Please maintain a healthy lifestyle and consult a professional if you have any problems. Use during illness, pregnancy or lactation is not recommended. For the peer-reviewed sources behind each calculation, tap the info icon on the Home or Profile screen.'**
  String get disclaimerText;

  /// No description provided for @downloadSampleCsvAction.
  ///
  /// In en, this message translates to:
  /// **'Sample meals (csv)'**
  String get downloadSampleCsvAction;

  /// No description provided for @downloadSampleJsonAction.
  ///
  /// In en, this message translates to:
  /// **'Sample meals (json)'**
  String get downloadSampleJsonAction;

  /// No description provided for @downloadSampleRecipesCsvAction.
  ///
  /// In en, this message translates to:
  /// **'Sample recipes (csv)'**
  String get downloadSampleRecipesCsvAction;

  /// No description provided for @downloadSampleRecipesJsonAction.
  ///
  /// In en, this message translates to:
  /// **'Sample recipes (json)'**
  String get downloadSampleRecipesJsonAction;

  /// No description provided for @duplicateMealDialogContent.
  ///
  /// In en, this message translates to:
  /// **'This food has already been added to this meal today. Add it again?'**
  String get duplicateMealDialogContent;

  /// No description provided for @duplicateRecipeLabel.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicateRecipeLabel;

  /// No description provided for @duplicateRecipeNameSuffix.
  ///
  /// In en, this message translates to:
  /// **'(copy)'**
  String get duplicateRecipeNameSuffix;

  /// No description provided for @editItemDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get editItemDialogTitle;

  /// No description provided for @editMealLabel.
  ///
  /// In en, this message translates to:
  /// **'Edit meal'**
  String get editMealLabel;

  /// No description provided for @editRecipeTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Recipe'**
  String get editRecipeTitle;

  /// No description provided for @energyLabel.
  ///
  /// In en, this message translates to:
  /// **'energy'**
  String get energyLabel;

  /// No description provided for @energyLeftLabel.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get energyLeftLabel;

  /// No description provided for @energyTooMuchLabel.
  ///
  /// In en, this message translates to:
  /// **'too much'**
  String get energyTooMuchLabel;

  /// No description provided for @energyUnitKcalLabel.
  ///
  /// In en, this message translates to:
  /// **'Kilocalories (kcal)'**
  String get energyUnitKcalLabel;

  /// No description provided for @energyUnitKjLabel.
  ///
  /// In en, this message translates to:
  /// **'Kilojoules (kJ)'**
  String get energyUnitKjLabel;

  /// No description provided for @errorFetchingProductData.
  ///
  /// In en, this message translates to:
  /// **'Error while fetching product data'**
  String get errorFetchingProductData;

  /// No description provided for @errorLoadingActivities.
  ///
  /// In en, this message translates to:
  /// **'Error while loading activities'**
  String get errorLoadingActivities;

  /// No description provided for @errorLoadingFavourites.
  ///
  /// In en, this message translates to:
  /// **'Error while loading favourites'**
  String get errorLoadingFavourites;

  /// No description provided for @errorMealSave.
  ///
  /// In en, this message translates to:
  /// **'Error while saving meal. Did you input the correct meal information?'**
  String get errorMealSave;

  /// No description provided for @errorOpeningBrowser.
  ///
  /// In en, this message translates to:
  /// **'Error while opening browser app'**
  String get errorOpeningBrowser;

  /// No description provided for @errorOpeningEmail.
  ///
  /// In en, this message translates to:
  /// **'Error while opening email app'**
  String get errorOpeningEmail;

  /// No description provided for @errorProductNotFound.
  ///
  /// In en, this message translates to:
  /// **'Product not found'**
  String get errorProductNotFound;

  /// No description provided for @exportAction.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportAction;

  /// No description provided for @exportImportAppDataLabel.
  ///
  /// In en, this message translates to:
  /// **'Export / Import App Data'**
  String get exportImportAppDataLabel;

  /// No description provided for @exportImportCsvRecipesNote.
  ///
  /// In en, this message translates to:
  /// **'CSV keeps your activity, meal log and tracked days. Recipes, favourites and any photos you\'ve attached are JSON-only — switch to JSON if you want them in your backup.'**
  String get exportImportCsvRecipesNote;

  /// No description provided for @exportImportDescription.
  ///
  /// In en, this message translates to:
  /// **'You can export the app data to a zip file and import it later. This is useful if you want to backup your data or transfer it to another device.\n\nThe app does not use any cloud service to store your data.'**
  String get exportImportDescription;

  /// No description provided for @exportImportErrorLabel.
  ///
  /// In en, this message translates to:
  /// **'Export / Import error'**
  String get exportImportErrorLabel;

  /// No description provided for @exportImportErrorUnreadableLabel.
  ///
  /// In en, this message translates to:
  /// **'The selected file could not be read. Choose the .zip backup that NutriTier exported.'**
  String get exportImportErrorUnreadableLabel;

  /// No description provided for @exportImportErrorWriteFailedLabel.
  ///
  /// In en, this message translates to:
  /// **'The file could not be saved to the chosen location. Try a different folder.'**
  String get exportImportErrorWriteFailedLabel;

  /// No description provided for @exportImportSuccessLabel.
  ///
  /// In en, this message translates to:
  /// **'Export / Import successful'**
  String get exportImportSuccessLabel;

  /// No description provided for @fatLabel.
  ///
  /// In en, this message translates to:
  /// **'fat'**
  String get fatLabel;

  /// No description provided for @fatLabelShort.
  ///
  /// In en, this message translates to:
  /// **'f'**
  String get fatLabelShort;

  /// No description provided for @favouriteAddTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add to favourites'**
  String get favouriteAddTooltip;

  /// No description provided for @favouriteRemoveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get favouriteRemoveTooltip;

  /// No description provided for @favouritesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the star on any food or meal to keep it here, ready to log.'**
  String get favouritesEmptySubtitle;

  /// No description provided for @favouritesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No favourites yet'**
  String get favouritesEmptyTitle;

  /// No description provided for @favouritesLabel.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get favouritesLabel;

  /// No description provided for @fiberLabel.
  ///
  /// In en, this message translates to:
  /// **'fiber'**
  String get fiberLabel;

  /// No description provided for @flOzUnit.
  ///
  /// In en, this message translates to:
  /// **'fl.oz'**
  String get flOzUnit;

  /// No description provided for @ftLabel.
  ///
  /// In en, this message translates to:
  /// **'ft'**
  String get ftLabel;

  /// No description provided for @inLabel.
  ///
  /// In en, this message translates to:
  /// **'in'**
  String get inLabel;

  /// No description provided for @genderFemaleLabel.
  ///
  /// In en, this message translates to:
  /// **'female'**
  String get genderFemaleLabel;

  /// No description provided for @genderLabel.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get genderLabel;

  /// No description provided for @genderMaleLabel.
  ///
  /// In en, this message translates to:
  /// **'male'**
  String get genderMaleLabel;

  /// No description provided for @genderNonBinaryLabel.
  ///
  /// In en, this message translates to:
  /// **'non-binary'**
  String get genderNonBinaryLabel;

  /// No description provided for @goalGainWeight.
  ///
  /// In en, this message translates to:
  /// **'Gain Weight'**
  String get goalGainWeight;

  /// No description provided for @goalLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goalLabel;

  /// No description provided for @goalLoseWeight.
  ///
  /// In en, this message translates to:
  /// **'Lose Weight'**
  String get goalLoseWeight;

  /// No description provided for @goalMaintainWeight.
  ///
  /// In en, this message translates to:
  /// **'Maintain Weight'**
  String get goalMaintainWeight;

  /// No description provided for @gramMilliliterUnit.
  ///
  /// In en, this message translates to:
  /// **'g/ml'**
  String get gramMilliliterUnit;

  /// No description provided for @gramUnit.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get gramUnit;

  /// No description provided for @heightLabel.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get heightLabel;

  /// No description provided for @homeLabel.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeLabel;

  /// No description provided for @homeFirstMealHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + to log your first meal or activity'**
  String get homeFirstMealHint;

  /// No description provided for @homeDemoBannerLabel.
  ///
  /// In en, this message translates to:
  /// **'You\'re viewing sample data'**
  String get homeDemoBannerLabel;

  /// No description provided for @homeDemoBannerAction.
  ///
  /// In en, this message translates to:
  /// **'Set up your profile'**
  String get homeDemoBannerAction;

  /// No description provided for @homeDemoBannerConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your own profile?'**
  String get homeDemoBannerConfirmTitle;

  /// No description provided for @homeDemoBannerConfirmContent.
  ///
  /// In en, this message translates to:
  /// **'Sample data will be cleared and you\'ll set up your own profile. This cannot be undone.'**
  String get homeDemoBannerConfirmContent;

  /// No description provided for @homeDemoBannerConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get homeDemoBannerConfirmAction;

  /// No description provided for @trendsDailyAverageLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily average'**
  String get trendsDailyAverageLabel;

  /// No description provided for @trendsLabel.
  ///
  /// In en, this message translates to:
  /// **'Trends'**
  String get trendsLabel;

  /// No description provided for @youLabel.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youLabel;

  /// No description provided for @trendsCaloriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get trendsCaloriesLabel;

  /// No description provided for @trendsEnergyCompositionLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily energy composition'**
  String get trendsEnergyCompositionLabel;

  /// No description provided for @alcoholLabel.
  ///
  /// In en, this message translates to:
  /// **'Alcohol'**
  String get alcoholLabel;

  /// No description provided for @trendsEnergyCompositionNote.
  ///
  /// In en, this message translates to:
  /// **'Converted from grams: protein/net carbs 4, fiber 2, fat 9, alcohol 7 kcal/g, so totals can differ from recorded energy. Gaps are days with no record, not zero intake.'**
  String get trendsEnergyCompositionNote;

  /// No description provided for @trendsDaysOnTrack.
  ///
  /// In en, this message translates to:
  /// **'days on track this week'**
  String get trendsDaysOnTrack;

  /// No description provided for @trendsDayStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'day streak'**
  String get trendsDayStreakLabel;

  /// No description provided for @trendsBestStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'best'**
  String get trendsBestStreakLabel;

  /// No description provided for @trendsPerWeekSuffix.
  ///
  /// In en, this message translates to:
  /// **'/week'**
  String get trendsPerWeekSuffix;

  /// No description provided for @trendsWeeksToGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'weeks to goal'**
  String get trendsWeeksToGoalLabel;

  /// No description provided for @trendsWaterLabel.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get trendsWaterLabel;

  /// No description provided for @importAction.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importAction;

  /// No description provided for @importActivityConfirmContent.
  ///
  /// In en, this message translates to:
  /// **'These activities will be added to today.'**
  String get importActivityConfirmContent;

  /// No description provided for @importActivityConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Import {count} activities?'**
  String importActivityConfirmTitle(int count);

  /// No description provided for @importActivityLabel.
  ///
  /// In en, this message translates to:
  /// **'Import shared workout'**
  String get importActivityLabel;

  /// No description provided for @importActivitySuccessLabel.
  ///
  /// In en, this message translates to:
  /// **'Workout imported'**
  String get importActivitySuccessLabel;

  /// No description provided for @importCustomFoodDataDescription.
  ///
  /// In en, this message translates to:
  /// **'Import your own meals from a CSV file or by pasting JSON. Download a sample to see the expected shape and required fields.'**
  String get importCustomFoodDataDescription;

  /// No description provided for @importCustomFoodDataLabel.
  ///
  /// In en, this message translates to:
  /// **'Import Custom Food Data'**
  String get importCustomFoodDataLabel;

  /// No description provided for @importMealConfirmContent.
  ///
  /// In en, this message translates to:
  /// **'These items will be added to your {mealType}.'**
  String importMealConfirmContent(String mealType);

  /// No description provided for @importMealConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Import {count} items?'**
  String importMealConfirmTitle(int count);

  /// No description provided for @importMealErrorLabel.
  ///
  /// In en, this message translates to:
  /// **'Invalid QR code'**
  String get importMealErrorLabel;

  /// No description provided for @importMealLabel.
  ///
  /// In en, this message translates to:
  /// **'Import shared meal'**
  String get importMealLabel;

  /// No description provided for @sharedMealParseLabel.
  ///
  /// In en, this message translates to:
  /// **'Parse'**
  String get sharedMealParseLabel;

  /// No description provided for @sharedMealInvalidCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid shared meal code.'**
  String get sharedMealInvalidCodeLabel;

  /// No description provided for @sharedMealUnnamedLabel.
  ///
  /// In en, this message translates to:
  /// **'Unnamed food'**
  String get sharedMealUnnamedLabel;

  /// No description provided for @sharedMealUnavailableLabel.
  ///
  /// In en, this message translates to:
  /// **'Unavailable — this item will be skipped.'**
  String get sharedMealUnavailableLabel;

  /// No description provided for @sharedMealTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get sharedMealTotalLabel;

  /// No description provided for @sharedMealPartialTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total (incomplete)'**
  String get sharedMealPartialTotalLabel;

  /// No description provided for @importMealSuccessLabel.
  ///
  /// In en, this message translates to:
  /// **'Meal imported'**
  String get importMealSuccessLabel;

  /// No description provided for @importMealsCsvAction.
  ///
  /// In en, this message translates to:
  /// **'Import meals (csv)'**
  String get importMealsCsvAction;

  /// No description provided for @importMealsJsonAction.
  ///
  /// In en, this message translates to:
  /// **'Import meals (json)'**
  String get importMealsJsonAction;

  /// No description provided for @importOffFetchFailedLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} item(s) could not be fetched from OpenFoodFacts.'**
  String importOffFetchFailedLabel(int count);

  /// No description provided for @importRecipeConfirmContent.
  ///
  /// In en, this message translates to:
  /// **'Import this recipe with {count} ingredient(s)?'**
  String importRecipeConfirmContent(int count);

  /// No description provided for @importRecipeErrorLabel.
  ///
  /// In en, this message translates to:
  /// **'Could not parse recipe code'**
  String get importRecipeErrorLabel;

  /// No description provided for @importRecipeLabel.
  ///
  /// In en, this message translates to:
  /// **'Import recipe'**
  String get importRecipeLabel;

  /// No description provided for @importRecipeSuccessLabel.
  ///
  /// In en, this message translates to:
  /// **'Recipe imported'**
  String get importRecipeSuccessLabel;

  /// No description provided for @importRecipesCsvAction.
  ///
  /// In en, this message translates to:
  /// **'Import recipes (csv)'**
  String get importRecipesCsvAction;

  /// No description provided for @importRecipesJsonAction.
  ///
  /// In en, this message translates to:
  /// **'Import recipes (json)'**
  String get importRecipesJsonAction;

  /// No description provided for @inconsistentNutritionWarningBody.
  ///
  /// In en, this message translates to:
  /// **'These values don\'t quite line up — the calories you\'ve entered don\'t match the energy in the carbs, fat and protein below. Save anyway, or take a second look?'**
  String get inconsistentNutritionWarningBody;

  /// No description provided for @inconsistentNutritionWarningEdit.
  ///
  /// In en, this message translates to:
  /// **'Take another look'**
  String get inconsistentNutritionWarningEdit;

  /// No description provided for @inconsistentNutritionWarningSaveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get inconsistentNutritionWarningSaveAnyway;

  /// No description provided for @inconsistentNutritionWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Numbers don\'t quite line up'**
  String get inconsistentNutritionWarningTitle;

  /// No description provided for @infoAddedActivityLabel.
  ///
  /// In en, this message translates to:
  /// **'Added new activity'**
  String get infoAddedActivityLabel;

  /// No description provided for @infoAddedIntakeLabel.
  ///
  /// In en, this message translates to:
  /// **'Added new intake'**
  String get infoAddedIntakeLabel;

  /// No description provided for @ironLabel.
  ///
  /// In en, this message translates to:
  /// **'iron'**
  String get ironLabel;

  /// No description provided for @itemDeletedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Item deleted'**
  String get itemDeletedSnackbar;

  /// No description provided for @itemUpdatedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Item updated'**
  String get itemUpdatedSnackbar;

  /// No description provided for @kcalGoalInfoActivityExplanation.
  ///
  /// In en, this message translates to:
  /// **'Calories burned by logged activities are added on top of your goal, so your planned deficit or surplus stays the same on training days.'**
  String get kcalGoalInfoActivityExplanation;

  /// No description provided for @kcalGoalInfoActivitySection.
  ///
  /// In en, this message translates to:
  /// **'Step 4 · Today\'s exercise'**
  String get kcalGoalInfoActivitySection;

  /// No description provided for @kcalGoalInfoAdjustmentExplanationFlat.
  ///
  /// In en, this message translates to:
  /// **'Your weight goal applies a fixed daily adjustment: −500 kcal to lose, +500 kcal to gain, 0 to maintain.'**
  String get kcalGoalInfoAdjustmentExplanationFlat;

  /// No description provided for @kcalGoalInfoAdjustmentExplanationWeekly.
  ///
  /// In en, this message translates to:
  /// **'Your weekly rate sets the daily adjustment. 1 kg of body fat stores about 7,700 kcal, so each kg per week shifts the goal by about 1,100 kcal per day.'**
  String get kcalGoalInfoAdjustmentExplanationWeekly;

  /// No description provided for @kcalGoalInfoAdjustmentSection.
  ///
  /// In en, this message translates to:
  /// **'Step 2 · Weight-goal adjustment'**
  String get kcalGoalInfoAdjustmentSection;

  /// No description provided for @kcalGoalInfoAppliedAdjustmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Applied adjustment'**
  String get kcalGoalInfoAppliedAdjustmentLabel;

  /// No description provided for @kcalGoalInfoAveragedNote.
  ///
  /// In en, this message translates to:
  /// **'With the averaged reference, your TDEE is the midpoint of the male and female reference results.'**
  String get kcalGoalInfoAveragedNote;

  /// No description provided for @kcalGoalInfoBaseAdjustmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal adjustment'**
  String get kcalGoalInfoBaseAdjustmentLabel;

  /// No description provided for @kcalGoalInfoEstimateNote.
  ///
  /// In en, this message translates to:
  /// **'All formulas are population-level estimates — individual needs vary. Your goal is a starting point, not medical advice.'**
  String get kcalGoalInfoEstimateNote;

  /// No description provided for @kcalGoalInfoFemaleReferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Female reference'**
  String get kcalGoalInfoFemaleReferenceLabel;

  /// No description provided for @kcalGoalInfoInputsSection.
  ///
  /// In en, this message translates to:
  /// **'Your inputs'**
  String get kcalGoalInfoInputsSection;

  /// No description provided for @kcalGoalInfoIntro.
  ///
  /// In en, this message translates to:
  /// **'Your daily calorie goal is computed from published scientific equations using only the values below. This page shows every number that goes into today\'s goal.'**
  String get kcalGoalInfoIntro;

  /// No description provided for @kcalGoalInfoLearnMoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Full calculation documentation'**
  String get kcalGoalInfoLearnMoreLabel;

  /// No description provided for @kcalGoalInfoMacroExplanation.
  ///
  /// In en, this message translates to:
  /// **'Your calorie goal is split into carbs, fat, and protein using your macro split (default: 60 % carbs, 25 % fat, 15 % protein — adjustable in Settings). Gram targets follow from the energy densities: carbohydrates and protein provide 4 kcal per gram, fat 9 kcal per gram.'**
  String get kcalGoalInfoMacroExplanation;

  /// No description provided for @kcalGoalInfoMacroSection.
  ///
  /// In en, this message translates to:
  /// **'Macronutrient distribution'**
  String get kcalGoalInfoMacroSection;

  /// No description provided for @kcalGoalInfoMaleReferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Male reference'**
  String get kcalGoalInfoMaleReferenceLabel;

  /// No description provided for @kcalGoalInfoManualExplanation.
  ///
  /// In en, this message translates to:
  /// **'A fixed offset you set yourself in Settings, for when you know your needs differ from the estimate.'**
  String get kcalGoalInfoManualExplanation;

  /// No description provided for @kcalGoalInfoManualSection.
  ///
  /// In en, this message translates to:
  /// **'Step 3 · Manual adjustment'**
  String get kcalGoalInfoManualSection;

  /// No description provided for @kcalGoalInfoPaRowLabel.
  ///
  /// In en, this message translates to:
  /// **'Activity coefficient (PA)'**
  String get kcalGoalInfoPaRowLabel;

  /// No description provided for @kcalGoalInfoPalRowLabel.
  ///
  /// In en, this message translates to:
  /// **'Physical activity level (PAL)'**
  String get kcalGoalInfoPalRowLabel;

  /// No description provided for @kcalGoalInfoResultSection.
  ///
  /// In en, this message translates to:
  /// **'Today\'s calorie goal'**
  String get kcalGoalInfoResultSection;

  /// No description provided for @kcalGoalInfoTaperNote.
  ///
  /// In en, this message translates to:
  /// **'Because the target-weight taper is on, the adjustment is scaled down as you approach your target weight (full effect beyond 5 kg, maintenance within 1 kg).'**
  String get kcalGoalInfoTaperNote;

  /// No description provided for @kcalGoalInfoTdeeExplanation.
  ///
  /// In en, this message translates to:
  /// **'Your total daily energy expenditure (TDEE) — the energy you use on a typical day — is estimated with the IOM 2005 equation from your age, weight, height, and activity level.'**
  String get kcalGoalInfoTdeeExplanation;

  /// No description provided for @kcalGoalInfoTdeeResultLabel.
  ///
  /// In en, this message translates to:
  /// **'Your TDEE'**
  String get kcalGoalInfoTdeeResultLabel;

  /// No description provided for @kcalGoalInfoTdeeSection.
  ///
  /// In en, this message translates to:
  /// **'Step 1 · Maintenance energy (TDEE)'**
  String get kcalGoalInfoTdeeSection;

  /// No description provided for @kcalLabel.
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get kcalLabel;

  /// No description provided for @kcalLeftLabel.
  ///
  /// In en, this message translates to:
  /// **'kcal left'**
  String get kcalLeftLabel;

  /// No description provided for @kcalTooMuchLabel.
  ///
  /// In en, this message translates to:
  /// **'kcal too much'**
  String get kcalTooMuchLabel;

  /// No description provided for @kgLabel.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get kgLabel;

  /// No description provided for @kjLabel.
  ///
  /// In en, this message translates to:
  /// **'kJ'**
  String get kjLabel;

  /// Short unit after a number of hours, e.g. '4 h', read by a screen reader on the day boundary slider.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get hourShortLabel;

  /// Short unit after a duration of activity in minutes, e.g. '30 min'.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minuteShortLabel;

  /// No description provided for @lbsLabel.
  ///
  /// In en, this message translates to:
  /// **'lbs'**
  String get lbsLabel;

  /// No description provided for @stLabel.
  ///
  /// In en, this message translates to:
  /// **'st'**
  String get stLabel;

  /// No description provided for @lunchExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. pizza, salad, rice ...'**
  String get lunchExample;

  /// No description provided for @lunchLabel.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get lunchLabel;

  /// No description provided for @macroDistributionLabel.
  ///
  /// In en, this message translates to:
  /// **'Macronutrient Distribution:'**
  String get macroDistributionLabel;

  /// No description provided for @magnesiumLabel.
  ///
  /// In en, this message translates to:
  /// **'magnesium'**
  String get magnesiumLabel;

  /// No description provided for @mealBrandsLabel.
  ///
  /// In en, this message translates to:
  /// **'Brands'**
  String get mealBrandsLabel;

  /// No description provided for @mealCarbsLabel.
  ///
  /// In en, this message translates to:
  /// **'Carbohydrates'**
  String get mealCarbsLabel;

  /// No description provided for @mealDetailCurrentSelectionLabel.
  ///
  /// In en, this message translates to:
  /// **'(+{kcal} kcal current selection)'**
  String mealDetailCurrentSelectionLabel(String kcal);

  /// No description provided for @mealDetailDayTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Day total: {consumed} / {goal}'**
  String mealDetailDayTotalLabel(String consumed, String goal);

  /// No description provided for @mealEnergyLabel.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get mealEnergyLabel;

  /// No description provided for @mealFatLabel.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get mealFatLabel;

  /// No description provided for @mealImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get mealImageLabel;

  /// No description provided for @mealImagePickFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get mealImagePickFromGallery;

  /// No description provided for @mealImageRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get mealImageRemove;

  /// No description provided for @mealImageReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace photo'**
  String get mealImageReplace;

  /// No description provided for @mealImageTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get mealImageTakePhoto;

  /// No description provided for @mealKcalLabel.
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get mealKcalLabel;

  /// No description provided for @mealNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Meal name'**
  String get mealNameLabel;

  /// No description provided for @mealNameValidationError.
  ///
  /// In en, this message translates to:
  /// **'Meal name must contain at least one letter'**
  String get mealNameValidationError;

  /// No description provided for @mealNutrientsPerQtyLabel.
  ///
  /// In en, this message translates to:
  /// **'Per {qty} {unit}'**
  String mealNutrientsPerQtyLabel(String qty, String unit);

  /// No description provided for @mealNutrientsTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total amount'**
  String get mealNutrientsTotalLabel;

  /// No description provided for @mealPatternFiveSmall.
  ///
  /// In en, this message translates to:
  /// **'Five-small'**
  String get mealPatternFiveSmall;

  /// No description provided for @mealPatternMediterranean.
  ///
  /// In en, this message translates to:
  /// **'Mediterranean'**
  String get mealPatternMediterranean;

  /// No description provided for @mealPatternOmad.
  ///
  /// In en, this message translates to:
  /// **'OMAD'**
  String get mealPatternOmad;

  /// No description provided for @mealPatternPresetsLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick presets'**
  String get mealPatternPresetsLabel;

  /// No description provided for @mealPatternStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get mealPatternStandard;

  /// No description provided for @mealPatternTwoMeal.
  ///
  /// In en, this message translates to:
  /// **'Two-meal'**
  String get mealPatternTwoMeal;

  /// No description provided for @mealProteinLabel.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get mealProteinLabel;

  /// No description provided for @mealSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Pack size'**
  String get mealSizeLabel;

  /// No description provided for @mealSizeLabelImperial.
  ///
  /// In en, this message translates to:
  /// **'Pack size (oz/fl oz)'**
  String get mealSizeLabelImperial;

  /// No description provided for @mealUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Meal unit'**
  String get mealUnitLabel;

  /// No description provided for @micronutrientsLabel.
  ///
  /// In en, this message translates to:
  /// **'Micronutrients'**
  String get micronutrientsLabel;

  /// No description provided for @milliliterUnit.
  ///
  /// In en, this message translates to:
  /// **'ml'**
  String get milliliterUnit;

  /// No description provided for @missingProductInfo.
  ///
  /// In en, this message translates to:
  /// **'Product missing required kcal or macronutrients information'**
  String get missingProductInfo;

  /// Under the missing-information warning on the food detail screen; names the required values the food lacks. {fields} is a comma-separated list of the nutrient labels, e.g. 'Missing: fat, protein'.
  ///
  /// In en, this message translates to:
  /// **'Missing: {fields}'**
  String missingProductInfoFields(String fields);

  /// No description provided for @monounsaturatedFatLabel.
  ///
  /// In en, this message translates to:
  /// **'monounsaturated fat'**
  String get monounsaturatedFatLabel;

  /// No description provided for @newCustomMealLabel.
  ///
  /// In en, this message translates to:
  /// **'New Custom Food'**
  String get newCustomMealLabel;

  /// No description provided for @niacinLabel.
  ///
  /// In en, this message translates to:
  /// **'niacin (B3)'**
  String get niacinLabel;

  /// No description provided for @noActivityRecentlyAddedLabel.
  ///
  /// In en, this message translates to:
  /// **'No activity recently added'**
  String get noActivityRecentlyAddedLabel;

  /// No description provided for @noMealsRecentlyAddedLabel.
  ///
  /// In en, this message translates to:
  /// **'No meals recently added'**
  String get noMealsRecentlyAddedLabel;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsFound;

  /// No description provided for @noResultsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No foods matched that search. Try a different name, scan the barcode, or create your own.'**
  String get noResultsSubtitle;

  /// No description provided for @noResultsScanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get noResultsScanBarcode;

  /// No description provided for @noResultsCreateCustomFood.
  ///
  /// In en, this message translates to:
  /// **'Create custom food'**
  String get noResultsCreateCustomFood;

  /// No description provided for @noResultsSearchAll.
  ///
  /// In en, this message translates to:
  /// **'Search all'**
  String get noResultsSearchAll;

  /// No description provided for @partialResultsNotice.
  ///
  /// In en, this message translates to:
  /// **'One food source didn\'t respond. Some results might be missing.'**
  String get partialResultsNotice;

  /// No description provided for @partialResultsAllSourcesDownNotice.
  ///
  /// In en, this message translates to:
  /// **'No online food source responded. Showing your saved foods only.'**
  String get partialResultsAllSourcesDownNotice;

  /// No description provided for @notAvailableLabel.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get notAvailableLabel;

  /// No description provided for @nothingAddedLabel.
  ///
  /// In en, this message translates to:
  /// **'Nothing added'**
  String get nothingAddedLabel;

  /// No description provided for @notificationsDailyReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Don\'t forget to log your meals today!'**
  String get notificationsDailyReminderBody;

  /// No description provided for @notificationsDailyReminderChannelName.
  ///
  /// In en, this message translates to:
  /// **'Daily Reminders'**
  String get notificationsDailyReminderChannelName;

  /// No description provided for @notificationsDailyReminderChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Daily meal logging reminder'**
  String get notificationsDailyReminderChannelDescription;

  /// No description provided for @notificationsDailyReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'NutriTier'**
  String get notificationsDailyReminderTitle;

  /// No description provided for @notificationsPermissionDeniedSnack.
  ///
  /// In en, this message translates to:
  /// **'Notification permission denied.'**
  String get notificationsPermissionDeniedSnack;

  /// No description provided for @nutrientPanelAllHiddenLabel.
  ///
  /// In en, this message translates to:
  /// **'All nutrients hidden — turn some on in Settings → Nutrients.'**
  String get nutrientPanelAllHiddenLabel;

  /// No description provided for @nutrientPanelLimitLabel.
  ///
  /// In en, this message translates to:
  /// **'limit'**
  String get nutrientPanelLimitLabel;

  /// No description provided for @nutrientPanelDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get nutrientPanelDayLabel;

  /// No description provided for @nutrientPanelWeekLabel.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get nutrientPanelWeekLabel;

  /// No description provided for @nutritionInfoLabel.
  ///
  /// In en, this message translates to:
  /// **'Nutrition Information'**
  String get nutritionInfoLabel;

  /// No description provided for @nutritionalStatusNormalWeight.
  ///
  /// In en, this message translates to:
  /// **'Normal Weight'**
  String get nutritionalStatusNormalWeight;

  /// No description provided for @nutritionalStatusObeseClassI.
  ///
  /// In en, this message translates to:
  /// **'Obesity Class I'**
  String get nutritionalStatusObeseClassI;

  /// No description provided for @nutritionalStatusObeseClassII.
  ///
  /// In en, this message translates to:
  /// **'Obesity Class II'**
  String get nutritionalStatusObeseClassII;

  /// No description provided for @nutritionalStatusObeseClassIII.
  ///
  /// In en, this message translates to:
  /// **'Obesity Class III'**
  String get nutritionalStatusObeseClassIII;

  /// No description provided for @nutritionalStatusPreObesity.
  ///
  /// In en, this message translates to:
  /// **'Pre-obesity'**
  String get nutritionalStatusPreObesity;

  /// No description provided for @nutritionalStatusRiskAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get nutritionalStatusRiskAverage;

  /// No description provided for @nutritionalStatusRiskIncreased.
  ///
  /// In en, this message translates to:
  /// **'Increased'**
  String get nutritionalStatusRiskIncreased;

  /// No description provided for @nutritionalStatusRiskLabel.
  ///
  /// In en, this message translates to:
  /// **'Risk of comorbidities: {riskValue}'**
  String nutritionalStatusRiskLabel(String riskValue);

  /// No description provided for @nutritionalStatusRiskLow.
  ///
  /// In en, this message translates to:
  /// **'Low \n(but risk of other \nclinical problems increased)'**
  String get nutritionalStatusRiskLow;

  /// No description provided for @nutritionalStatusRiskModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get nutritionalStatusRiskModerate;

  /// No description provided for @nutritionalStatusRiskSevere.
  ///
  /// In en, this message translates to:
  /// **'Severe'**
  String get nutritionalStatusRiskSevere;

  /// No description provided for @nutritionalStatusRiskVerySevere.
  ///
  /// In en, this message translates to:
  /// **'Very severe'**
  String get nutritionalStatusRiskVerySevere;

  /// No description provided for @nutritionalStatusUnderweight.
  ///
  /// In en, this message translates to:
  /// **'Underweight'**
  String get nutritionalStatusUnderweight;

  /// No description provided for @offDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'The data provided to you by this app are retrieved from the Open Food Facts database. No guarantees can be made for the accuracy, completeness, or reliability of the information provided. The data are provided \"as is\" and the originating source for the data (Open Food Facts) is not liable for any damages arising out of the use of the data.'**
  String get offDisclaimer;

  /// No description provided for @onboardingActivityQuestionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How active are you? (without workouts)'**
  String get onboardingActivityQuestionSubtitle;

  /// No description provided for @onboardingAdultEquationNotice.
  ///
  /// In en, this message translates to:
  /// **'Calorie goals are calculated with adult reference equations. Under 19, check the result with a doctor or dietitian.'**
  String get onboardingAdultEquationNotice;

  /// No description provided for @onboardingBirthdayHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Date'**
  String get onboardingBirthdayHint;

  /// No description provided for @onboardingBirthdayQuestionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When is your birthday?'**
  String get onboardingBirthdayQuestionSubtitle;

  /// No description provided for @onboardingBlockedActivitySnack.
  ///
  /// In en, this message translates to:
  /// **'Select your activity level to continue'**
  String get onboardingBlockedActivitySnack;

  /// No description provided for @onboardingBlockedBodySnack.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid height and weight to continue'**
  String get onboardingBlockedBodySnack;

  /// No description provided for @onboardingBlockedDemoPolicySnack.
  ///
  /// In en, this message translates to:
  /// **'Accept the privacy policy to try the demo'**
  String get onboardingBlockedDemoPolicySnack;

  /// No description provided for @onboardingBlockedGoalSnack.
  ///
  /// In en, this message translates to:
  /// **'Select your weight goal to continue'**
  String get onboardingBlockedGoalSnack;

  /// No description provided for @onboardingBlockedOverviewSnack.
  ///
  /// In en, this message translates to:
  /// **'Some details are missing. Go back and complete the previous steps.'**
  String get onboardingBlockedOverviewSnack;

  /// No description provided for @onboardingBlockedPolicySnack.
  ///
  /// In en, this message translates to:
  /// **'Accept the privacy policy to continue'**
  String get onboardingBlockedPolicySnack;

  /// No description provided for @onboardingBlockedProfileSnack.
  ///
  /// In en, this message translates to:
  /// **'Select your gender and enter your birthday to continue'**
  String get onboardingBlockedProfileSnack;

  /// No description provided for @onboardingEnterBirthdayLabel.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get onboardingEnterBirthdayLabel;

  /// No description provided for @onboardingGenderQuestionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s your gender?'**
  String get onboardingGenderQuestionSubtitle;

  /// No description provided for @onboardingGoalQuestionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s your current weight goal?'**
  String get onboardingGoalQuestionSubtitle;

  /// No description provided for @onboardingFoodSourcesEnabledCount.
  ///
  /// In en, this message translates to:
  /// **'{enabled} of {total} enabled'**
  String onboardingFoodSourcesEnabledCount(int enabled, int total);

  /// No description provided for @onboardingGoalSuggestedBadge.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get onboardingGoalSuggestedBadge;

  /// No description provided for @onboardingGoalSuggestionBmi.
  ///
  /// In en, this message translates to:
  /// **'Your BMI is {bmi} — WHO: {status}.'**
  String onboardingGoalSuggestionBmi(String bmi, String status);

  /// No description provided for @onboardingGoalSuggestionTarget.
  ///
  /// In en, this message translates to:
  /// **'Based on the target weight you entered.'**
  String get onboardingGoalSuggestionTarget;

  /// No description provided for @onboardingHeightExampleHintCm.
  ///
  /// In en, this message translates to:
  /// **'e.g. 170'**
  String get onboardingHeightExampleHintCm;

  /// No description provided for @onboardingHeightExampleHintFt.
  ///
  /// In en, this message translates to:
  /// **'e.g. 5.8'**
  String get onboardingHeightExampleHintFt;

  /// No description provided for @onboardingHeightQuestionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s your current height?'**
  String get onboardingHeightQuestionSubtitle;

  /// No description provided for @onboardingHealthyRangeApply.
  ///
  /// In en, this message translates to:
  /// **'Use {weight}'**
  String onboardingHealthyRangeApply(String weight);

  /// No description provided for @onboardingHealthyRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Healthy range for {height}: {range}'**
  String onboardingHealthyRangeLabel(String height, String range);

  /// No description provided for @onboardingHealthyRangeSource.
  ///
  /// In en, this message translates to:
  /// **'WHO, BMI 18.5–24.9'**
  String get onboardingHealthyRangeSource;

  /// No description provided for @onboardingImplausibleChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get onboardingImplausibleChange;

  /// No description provided for @onboardingImplausibleHeightBody.
  ///
  /// In en, this message translates to:
  /// **'{value} is an unusual height. Keep it?'**
  String onboardingImplausibleHeightBody(String value);

  /// No description provided for @onboardingImplausibleKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get onboardingImplausibleKeep;

  /// No description provided for @onboardingImplausibleTitle.
  ///
  /// In en, this message translates to:
  /// **'Double-check this value'**
  String get onboardingImplausibleTitle;

  /// No description provided for @onboardingImplausibleWeightBody.
  ///
  /// In en, this message translates to:
  /// **'{value} is an unusual weight. Keep it?'**
  String onboardingImplausibleWeightBody(String value);

  /// No description provided for @onboardingIntroDescription.
  ///
  /// In en, this message translates to:
  /// **'To start, the app needs some information about you to calculate your daily calorie goal.\nAll information about you is stored securely on your device.'**
  String get onboardingIntroDescription;

  /// No description provided for @onboardingIntroSourcesLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Read our medical calculation sources'**
  String get onboardingIntroSourcesLinkLabel;

  /// No description provided for @onboardingKcalPerDayLabel.
  ///
  /// In en, this message translates to:
  /// **'kcal per day'**
  String get onboardingKcalPerDayLabel;

  /// No description provided for @onboardingKjPerDayLabel.
  ///
  /// In en, this message translates to:
  /// **'kJ per day'**
  String get onboardingKjPerDayLabel;

  /// No description provided for @onboardingNonBinaryDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'There\'s no published non-binary calorie baseline, so by default we use an average of the male and female formulas — a starting point, not a precise estimate. You can fine-tune anytime in Settings → Calculations.'**
  String get onboardingNonBinaryDisclaimer;

  /// No description provided for @onboardingOverviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get onboardingOverviewLabel;

  /// No description provided for @onboardingSaveUserError.
  ///
  /// In en, this message translates to:
  /// **'Wrong input, please try again'**
  String get onboardingSaveUserError;

  /// No description provided for @onboardingTargetWeightHintOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get onboardingTargetWeightHintOptional;

  /// No description provided for @onboardingTargetWeightSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Is there a weight you\'re working towards? You can leave this blank or change it later in Profile.'**
  String get onboardingTargetWeightSubtitle;

  /// No description provided for @onboardingTryDemoLabel.
  ///
  /// In en, this message translates to:
  /// **'Try Demo'**
  String get onboardingTryDemoLabel;

  /// No description provided for @onboardingTryDemoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Skip setup and explore the app with sample data. Accept the privacy policy first.'**
  String get onboardingTryDemoSubtitle;

  /// No description provided for @onboardingTryDemoDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Uses only fictional sample data. Crash reports stay off unless you enable them later. Sample photos and food search may use the network.'**
  String get onboardingTryDemoDisclaimer;

  /// No description provided for @onboardingTryDemoError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t set up the demo. Please try again.'**
  String get onboardingTryDemoError;

  /// No description provided for @onboardingWeightExampleHintKg.
  ///
  /// In en, this message translates to:
  /// **'e.g. 60'**
  String get onboardingWeightExampleHintKg;

  /// No description provided for @onboardingWeightExampleHintLbs.
  ///
  /// In en, this message translates to:
  /// **'e.g. 132'**
  String get onboardingWeightExampleHintLbs;

  /// No description provided for @onboardingWeightQuestionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s your current weight?'**
  String get onboardingWeightQuestionSubtitle;

  /// No description provided for @onboardingFoodUnitsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How you log food and drinks'**
  String get onboardingFoodUnitsSubtitle;

  /// No description provided for @onboardingWelcomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Welcome to'**
  String get onboardingWelcomeLabel;

  /// No description provided for @onboardingWrongHeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Enter correct height'**
  String get onboardingWrongHeightLabel;

  /// No description provided for @onboardingWrongWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Enter correct weight'**
  String get onboardingWrongWeightLabel;

  /// No description provided for @onboardingYourGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Your calorie goal:'**
  String get onboardingYourGoalLabel;

  /// No description provided for @onboardingYourMacrosGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Your macronutrient goals:'**
  String get onboardingYourMacrosGoalLabel;

  /// No description provided for @onboardingPageProgressSemantic.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String onboardingPageProgressSemantic(int current, int total);

  /// Under the macro gram targets on the onboarding overview. Says the values are not edited here and where they can be changed. {category} is the Settings group name and {item} the row name, both filled in from their own strings.
  ///
  /// In en, this message translates to:
  /// **'You can change these later in Settings → {category} → {item}.'**
  String onboardingMacrosChangeLaterHint(String category, String item);

  /// No description provided for @ozUnit.
  ///
  /// In en, this message translates to:
  /// **'oz'**
  String get ozUnit;

  /// No description provided for @paActiveVideoGames.
  ///
  /// In en, this message translates to:
  /// **'active video games'**
  String get paActiveVideoGames;

  /// No description provided for @paActiveVideoGamesDesc.
  ///
  /// In en, this message translates to:
  /// **'Wii Sports, Dance Dance Revolution, general'**
  String get paActiveVideoGamesDesc;

  /// No description provided for @paAmericanFootballGeneral.
  ///
  /// In en, this message translates to:
  /// **'American football'**
  String get paAmericanFootballGeneral;

  /// No description provided for @paAmericanFootballGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'touch, flag, general'**
  String get paAmericanFootballGeneralDesc;

  /// No description provided for @paArcheryGeneral.
  ///
  /// In en, this message translates to:
  /// **'archery'**
  String get paArcheryGeneral;

  /// No description provided for @paArcheryGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'non-hunting'**
  String get paArcheryGeneralDesc;

  /// No description provided for @paAutoRacing.
  ///
  /// In en, this message translates to:
  /// **'auto racing'**
  String get paAutoRacing;

  /// No description provided for @paAutoRacingDesc.
  ///
  /// In en, this message translates to:
  /// **'open wheel'**
  String get paAutoRacingDesc;

  /// No description provided for @paBackpackingGeneral.
  ///
  /// In en, this message translates to:
  /// **'backpacking'**
  String get paBackpackingGeneral;

  /// No description provided for @paBackpackingGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paBackpackingGeneralDesc;

  /// No description provided for @paBadmintonGeneral.
  ///
  /// In en, this message translates to:
  /// **'badminton'**
  String get paBadmintonGeneral;

  /// No description provided for @paBadmintonGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'social singles and doubles, general'**
  String get paBadmintonGeneralDesc;

  /// No description provided for @paBasketballGeneral.
  ///
  /// In en, this message translates to:
  /// **'basketball'**
  String get paBasketballGeneral;

  /// No description provided for @paBasketballGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paBasketballGeneralDesc;

  /// No description provided for @paBicyclingGeneral.
  ///
  /// In en, this message translates to:
  /// **'bicycling'**
  String get paBicyclingGeneral;

  /// No description provided for @paBicyclingGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paBicyclingGeneralDesc;

  /// No description provided for @paBicyclingMountainGeneral.
  ///
  /// In en, this message translates to:
  /// **'bicycling, mountain'**
  String get paBicyclingMountainGeneral;

  /// No description provided for @paBicyclingMountainGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paBicyclingMountainGeneralDesc;

  /// No description provided for @paBicyclingStationaryGeneral.
  ///
  /// In en, this message translates to:
  /// **'bicycling, stationary'**
  String get paBicyclingStationaryGeneral;

  /// No description provided for @paBicyclingStationaryGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paBicyclingStationaryGeneralDesc;

  /// No description provided for @paBilliardsGeneral.
  ///
  /// In en, this message translates to:
  /// **'billiards'**
  String get paBilliardsGeneral;

  /// No description provided for @paBilliardsGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paBilliardsGeneralDesc;

  /// No description provided for @paBowlingGeneral.
  ///
  /// In en, this message translates to:
  /// **'bowling'**
  String get paBowlingGeneral;

  /// No description provided for @paBowlingGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paBowlingGeneralDesc;

  /// No description provided for @paBoxingBag.
  ///
  /// In en, this message translates to:
  /// **'boxing (punching bag)'**
  String get paBoxingBag;

  /// No description provided for @paBoxingBagDesc.
  ///
  /// In en, this message translates to:
  /// **'punching bag'**
  String get paBoxingBagDesc;

  /// No description provided for @paBoxingGeneral.
  ///
  /// In en, this message translates to:
  /// **'boxing'**
  String get paBoxingGeneral;

  /// No description provided for @paBoxingGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'in ring, general'**
  String get paBoxingGeneralDesc;

  /// No description provided for @paBroomball.
  ///
  /// In en, this message translates to:
  /// **'broomball'**
  String get paBroomball;

  /// No description provided for @paBroomballDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paBroomballDesc;

  /// No description provided for @paCalisthenicsGeneral.
  ///
  /// In en, this message translates to:
  /// **'calisthenics'**
  String get paCalisthenicsGeneral;

  /// No description provided for @paCalisthenicsGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'light or moderate effort, general (e.g., back exercises)'**
  String get paCalisthenicsGeneralDesc;

  /// No description provided for @paCalisthenicsVigorous.
  ///
  /// In en, this message translates to:
  /// **'calisthenics (vigorous)'**
  String get paCalisthenicsVigorous;

  /// No description provided for @paCalisthenicsVigorousDesc.
  ///
  /// In en, this message translates to:
  /// **'vigorous effort (e.g., pushups, sit-ups, pull-ups, jumping jacks, burpees)'**
  String get paCalisthenicsVigorousDesc;

  /// No description provided for @paCanoeingGeneral.
  ///
  /// In en, this message translates to:
  /// **'canoeing'**
  String get paCanoeingGeneral;

  /// No description provided for @paCanoeingGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'rowing, for pleasure, general'**
  String get paCanoeingGeneralDesc;

  /// No description provided for @paCatch.
  ///
  /// In en, this message translates to:
  /// **'football or baseball'**
  String get paCatch;

  /// No description provided for @paCatchDesc.
  ///
  /// In en, this message translates to:
  /// **'playing catch'**
  String get paCatchDesc;

  /// No description provided for @paCheerleading.
  ///
  /// In en, this message translates to:
  /// **'cheerleading'**
  String get paCheerleading;

  /// No description provided for @paCheerleadingDesc.
  ///
  /// In en, this message translates to:
  /// **'gymnastic moves, competitive'**
  String get paCheerleadingDesc;

  /// No description provided for @paChildrenGame.
  ///
  /// In en, this message translates to:
  /// **'children\'s games'**
  String get paChildrenGame;

  /// No description provided for @paChildrenGameDesc.
  ///
  /// In en, this message translates to:
  /// **'(e.g., hopscotch, 4-square, dodgeball, playground apparatus, t-ball, tetherball, marbles, arcade games), moderate effort'**
  String get paChildrenGameDesc;

  /// No description provided for @paCircuitTraining.
  ///
  /// In en, this message translates to:
  /// **'circuit training'**
  String get paCircuitTraining;

  /// No description provided for @paCircuitTrainingDesc.
  ///
  /// In en, this message translates to:
  /// **'including kettlebells, some aerobic movement with minimal rest, vigorous intensity'**
  String get paCircuitTrainingDesc;

  /// No description provided for @paClimbingHillsNoLoadGeneral.
  ///
  /// In en, this message translates to:
  /// **'climbing hills, no load'**
  String get paClimbingHillsNoLoadGeneral;

  /// No description provided for @paClimbingHillsNoLoadGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'no load'**
  String get paClimbingHillsNoLoadGeneralDesc;

  /// No description provided for @paCricket.
  ///
  /// In en, this message translates to:
  /// **'cricket'**
  String get paCricket;

  /// No description provided for @paCricketDesc.
  ///
  /// In en, this message translates to:
  /// **'batting, bowling, fielding'**
  String get paCricketDesc;

  /// No description provided for @paCroquet.
  ///
  /// In en, this message translates to:
  /// **'croquet'**
  String get paCroquet;

  /// No description provided for @paCroquetDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paCroquetDesc;

  /// No description provided for @paCrossCountrySkiing.
  ///
  /// In en, this message translates to:
  /// **'cross-country skiing'**
  String get paCrossCountrySkiing;

  /// No description provided for @paCrossCountrySkiingDesc.
  ///
  /// In en, this message translates to:
  /// **'cross-country, general'**
  String get paCrossCountrySkiingDesc;

  /// No description provided for @paCurling.
  ///
  /// In en, this message translates to:
  /// **'curling'**
  String get paCurling;

  /// No description provided for @paCurlingDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paCurlingDesc;

  /// No description provided for @paDancingAerobicGeneral.
  ///
  /// In en, this message translates to:
  /// **'aerobic'**
  String get paDancingAerobicGeneral;

  /// No description provided for @paDancingAerobicGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paDancingAerobicGeneralDesc;

  /// No description provided for @paDancingGeneral.
  ///
  /// In en, this message translates to:
  /// **'general dancing'**
  String get paDancingGeneral;

  /// No description provided for @paDancingGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'e.g. disco, folk, Irish step dancing, line dancing, polka, contra, country'**
  String get paDancingGeneralDesc;

  /// No description provided for @paDartsWall.
  ///
  /// In en, this message translates to:
  /// **'darts'**
  String get paDartsWall;

  /// No description provided for @paDartsWallDesc.
  ///
  /// In en, this message translates to:
  /// **'wall or lawn'**
  String get paDartsWallDesc;

  /// No description provided for @paDivingGeneral.
  ///
  /// In en, this message translates to:
  /// **'diving'**
  String get paDivingGeneral;

  /// No description provided for @paDivingGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'skindiving, scuba diving, general'**
  String get paDivingGeneralDesc;

  /// No description provided for @paDivingSpringboardPlatform.
  ///
  /// In en, this message translates to:
  /// **'springboard or platform diving'**
  String get paDivingSpringboardPlatform;

  /// No description provided for @paDivingSpringboardPlatformDesc.
  ///
  /// In en, this message translates to:
  /// **'springboard or platform'**
  String get paDivingSpringboardPlatformDesc;

  /// No description provided for @paEllipticalTrainer.
  ///
  /// In en, this message translates to:
  /// **'elliptical trainer'**
  String get paEllipticalTrainer;

  /// No description provided for @paFencing.
  ///
  /// In en, this message translates to:
  /// **'fencing'**
  String get paFencing;

  /// No description provided for @paFencingDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paFencingDesc;

  /// No description provided for @paFrisbee.
  ///
  /// In en, this message translates to:
  /// **'frisbee playing'**
  String get paFrisbee;

  /// No description provided for @paFrisbeeDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paFrisbeeDesc;

  /// No description provided for @paGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paGeneralDesc;

  /// No description provided for @paGolfGeneral.
  ///
  /// In en, this message translates to:
  /// **'golf'**
  String get paGolfGeneral;

  /// No description provided for @paGolfGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paGolfGeneralDesc;

  /// No description provided for @paGymnasticsGeneral.
  ///
  /// In en, this message translates to:
  /// **'gymnastics'**
  String get paGymnasticsGeneral;

  /// No description provided for @paGymnasticsGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paGymnasticsGeneralDesc;

  /// No description provided for @paHackySack.
  ///
  /// In en, this message translates to:
  /// **'hacky sack'**
  String get paHackySack;

  /// No description provided for @paHackySackDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paHackySackDesc;

  /// No description provided for @paHandballGeneral.
  ///
  /// In en, this message translates to:
  /// **'handball'**
  String get paHandballGeneral;

  /// No description provided for @paHandballGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paHandballGeneralDesc;

  /// No description provided for @paHangGliding.
  ///
  /// In en, this message translates to:
  /// **'hang gliding'**
  String get paHangGliding;

  /// No description provided for @paHangGlidingDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paHangGlidingDesc;

  /// No description provided for @paHeadingBicycling.
  ///
  /// In en, this message translates to:
  /// **'bicycling'**
  String get paHeadingBicycling;

  /// No description provided for @paHeadingConditionalExercise.
  ///
  /// In en, this message translates to:
  /// **'conditioning exercise'**
  String get paHeadingConditionalExercise;

  /// No description provided for @paHeadingDancing.
  ///
  /// In en, this message translates to:
  /// **'dancing'**
  String get paHeadingDancing;

  /// No description provided for @paHeadingRunning.
  ///
  /// In en, this message translates to:
  /// **'running'**
  String get paHeadingRunning;

  /// No description provided for @paHeadingSports.
  ///
  /// In en, this message translates to:
  /// **'sports'**
  String get paHeadingSports;

  /// No description provided for @paHeadingWalking.
  ///
  /// In en, this message translates to:
  /// **'walking'**
  String get paHeadingWalking;

  /// No description provided for @paHeadingWaterActivities.
  ///
  /// In en, this message translates to:
  /// **'water activities'**
  String get paHeadingWaterActivities;

  /// No description provided for @paHeadingWinterActivities.
  ///
  /// In en, this message translates to:
  /// **'winter activities'**
  String get paHeadingWinterActivities;

  /// No description provided for @paHighIntensityIntervalExercise.
  ///
  /// In en, this message translates to:
  /// **'high intensity interval exercise'**
  String get paHighIntensityIntervalExercise;

  /// No description provided for @paHighIntensityIntervalExerciseDesc.
  ///
  /// In en, this message translates to:
  /// **'moderate effort'**
  String get paHighIntensityIntervalExerciseDesc;

  /// No description provided for @paHighIntensityIntervalExerciseVigorous.
  ///
  /// In en, this message translates to:
  /// **'vigorous high intensity interval exercise'**
  String get paHighIntensityIntervalExerciseVigorous;

  /// No description provided for @paHighIntensityIntervalExerciseVigorousDesc.
  ///
  /// In en, this message translates to:
  /// **'burpees, mountain climbers, squat jumps, Tabata, vigorous effort'**
  String get paHighIntensityIntervalExerciseVigorousDesc;

  /// No description provided for @paHikingCrossCountry.
  ///
  /// In en, this message translates to:
  /// **'hiking'**
  String get paHikingCrossCountry;

  /// No description provided for @paHikingCrossCountryDesc.
  ///
  /// In en, this message translates to:
  /// **'cross country'**
  String get paHikingCrossCountryDesc;

  /// No description provided for @paHockeyField.
  ///
  /// In en, this message translates to:
  /// **'hockey, field'**
  String get paHockeyField;

  /// No description provided for @paHockeyFieldDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paHockeyFieldDesc;

  /// No description provided for @paHorseRidingGeneral.
  ///
  /// In en, this message translates to:
  /// **'horseback riding'**
  String get paHorseRidingGeneral;

  /// No description provided for @paHorseRidingGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paHorseRidingGeneralDesc;

  /// No description provided for @paIceHockeyGeneral.
  ///
  /// In en, this message translates to:
  /// **'ice hockey'**
  String get paIceHockeyGeneral;

  /// No description provided for @paIceHockeyGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paIceHockeyGeneralDesc;

  /// No description provided for @paIceSkatingGeneral.
  ///
  /// In en, this message translates to:
  /// **'ice skating'**
  String get paIceSkatingGeneral;

  /// No description provided for @paIceSkatingGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paIceSkatingGeneralDesc;

  /// No description provided for @paJaiAlai.
  ///
  /// In en, this message translates to:
  /// **'jai alai'**
  String get paJaiAlai;

  /// No description provided for @paJaiAlaiDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paJaiAlaiDesc;

  /// No description provided for @paJoggingGeneral.
  ///
  /// In en, this message translates to:
  /// **'jogging'**
  String get paJoggingGeneral;

  /// No description provided for @paJoggingGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paJoggingGeneralDesc;

  /// No description provided for @paJuggling.
  ///
  /// In en, this message translates to:
  /// **'juggling'**
  String get paJuggling;

  /// No description provided for @paJugglingDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paJugglingDesc;

  /// No description provided for @paKayakingModerate.
  ///
  /// In en, this message translates to:
  /// **'kayaking'**
  String get paKayakingModerate;

  /// No description provided for @paKayakingModerateDesc.
  ///
  /// In en, this message translates to:
  /// **'moderate effort'**
  String get paKayakingModerateDesc;

  /// No description provided for @paKickball.
  ///
  /// In en, this message translates to:
  /// **'kickball'**
  String get paKickball;

  /// No description provided for @paKickballDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paKickballDesc;

  /// No description provided for @paLacrosse.
  ///
  /// In en, this message translates to:
  /// **'lacrosse'**
  String get paLacrosse;

  /// No description provided for @paLacrosseDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paLacrosseDesc;

  /// No description provided for @paLawnBowling.
  ///
  /// In en, this message translates to:
  /// **'lawn bowling'**
  String get paLawnBowling;

  /// No description provided for @paLawnBowlingDesc.
  ///
  /// In en, this message translates to:
  /// **'bocce ball, outdoor'**
  String get paLawnBowlingDesc;

  /// No description provided for @paMartialArtsModerate.
  ///
  /// In en, this message translates to:
  /// **'martial arts'**
  String get paMartialArtsModerate;

  /// No description provided for @paMartialArtsModerateDesc.
  ///
  /// In en, this message translates to:
  /// **'different types, moderate pace (e.g., judo, jujitsu, karate, kick boxing, tae kwan do, tai-bo, Muay Thai boxing)'**
  String get paMartialArtsModerateDesc;

  /// No description provided for @paMartialArtsSlower.
  ///
  /// In en, this message translates to:
  /// **'martial arts (slower pace)'**
  String get paMartialArtsSlower;

  /// No description provided for @paMartialArtsSlowerDesc.
  ///
  /// In en, this message translates to:
  /// **'different types, slower pace, novice performers, practice'**
  String get paMartialArtsSlowerDesc;

  /// No description provided for @paMotoCross.
  ///
  /// In en, this message translates to:
  /// **'moto-cross'**
  String get paMotoCross;

  /// No description provided for @paMotoCrossDesc.
  ///
  /// In en, this message translates to:
  /// **'off-road motor sports, all-terrain vehicle, general'**
  String get paMotoCrossDesc;

  /// No description provided for @paMountainClimbing.
  ///
  /// In en, this message translates to:
  /// **'climbing'**
  String get paMountainClimbing;

  /// No description provided for @paMountainClimbingDesc.
  ///
  /// In en, this message translates to:
  /// **'rock or mountain climbing'**
  String get paMountainClimbingDesc;

  /// No description provided for @paNordicWalking.
  ///
  /// In en, this message translates to:
  /// **'nordic walking'**
  String get paNordicWalking;

  /// No description provided for @paOrienteering.
  ///
  /// In en, this message translates to:
  /// **'orienteering'**
  String get paOrienteering;

  /// No description provided for @paOrienteeringDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paOrienteeringDesc;

  /// No description provided for @paPaddleBoarding.
  ///
  /// In en, this message translates to:
  /// **'paddle boarding'**
  String get paPaddleBoarding;

  /// No description provided for @paPaddleBoardingDesc.
  ///
  /// In en, this message translates to:
  /// **'standing'**
  String get paPaddleBoardingDesc;

  /// No description provided for @paPaddleBoat.
  ///
  /// In en, this message translates to:
  /// **'paddle boat'**
  String get paPaddleBoat;

  /// No description provided for @paPaddleBoatDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paPaddleBoatDesc;

  /// No description provided for @paPaddleball.
  ///
  /// In en, this message translates to:
  /// **'paddleball'**
  String get paPaddleball;

  /// No description provided for @paPaddleballDesc.
  ///
  /// In en, this message translates to:
  /// **'casual, general'**
  String get paPaddleballDesc;

  /// No description provided for @paPickleball.
  ///
  /// In en, this message translates to:
  /// **'pickleball'**
  String get paPickleball;

  /// No description provided for @paPilates.
  ///
  /// In en, this message translates to:
  /// **'pilates'**
  String get paPilates;

  /// No description provided for @paPoloHorse.
  ///
  /// In en, this message translates to:
  /// **'polo'**
  String get paPoloHorse;

  /// No description provided for @paPoloHorseDesc.
  ///
  /// In en, this message translates to:
  /// **'on horseback'**
  String get paPoloHorseDesc;

  /// No description provided for @paRacquetball.
  ///
  /// In en, this message translates to:
  /// **'racquetball'**
  String get paRacquetball;

  /// No description provided for @paRacquetballDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paRacquetballDesc;

  /// No description provided for @paResistanceTraining.
  ///
  /// In en, this message translates to:
  /// **'resistance training'**
  String get paResistanceTraining;

  /// No description provided for @paResistanceTrainingDesc.
  ///
  /// In en, this message translates to:
  /// **'weight lifting, free weight, nautilus or universal'**
  String get paResistanceTrainingDesc;

  /// No description provided for @paResistanceTrainingVigorous.
  ///
  /// In en, this message translates to:
  /// **'resistance training (vigorous)'**
  String get paResistanceTrainingVigorous;

  /// No description provided for @paResistanceTrainingVigorousDesc.
  ///
  /// In en, this message translates to:
  /// **'vigorous effort, powerlifting or bodybuilding'**
  String get paResistanceTrainingVigorousDesc;

  /// No description provided for @paRodeoSportGeneralModerate.
  ///
  /// In en, this message translates to:
  /// **'rodeo sports'**
  String get paRodeoSportGeneralModerate;

  /// No description provided for @paRodeoSportGeneralModerateDesc.
  ///
  /// In en, this message translates to:
  /// **'general, moderate effort'**
  String get paRodeoSportGeneralModerateDesc;

  /// No description provided for @paRollerbladingLight.
  ///
  /// In en, this message translates to:
  /// **'rollerblading'**
  String get paRollerbladingLight;

  /// No description provided for @paRollerbladingLightDesc.
  ///
  /// In en, this message translates to:
  /// **'in-line skating'**
  String get paRollerbladingLightDesc;

  /// No description provided for @paRopeJumpingGeneral.
  ///
  /// In en, this message translates to:
  /// **'rope jumping'**
  String get paRopeJumpingGeneral;

  /// No description provided for @paRopeJumpingGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'moderate pace, 100-120 skips/min, general, 2 foot skip, plain bounce'**
  String get paRopeJumpingGeneralDesc;

  /// No description provided for @paRopeSkippingGeneral.
  ///
  /// In en, this message translates to:
  /// **'rope skipping'**
  String get paRopeSkippingGeneral;

  /// No description provided for @paRopeSkippingGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paRopeSkippingGeneralDesc;

  /// No description provided for @paRowingMachine.
  ///
  /// In en, this message translates to:
  /// **'rowing machine'**
  String get paRowingMachine;

  /// No description provided for @paRugbyCompetitive.
  ///
  /// In en, this message translates to:
  /// **'rugby'**
  String get paRugbyCompetitive;

  /// No description provided for @paRugbyCompetitiveDesc.
  ///
  /// In en, this message translates to:
  /// **'union, team, competitive'**
  String get paRugbyCompetitiveDesc;

  /// No description provided for @paRugbyNonCompetitive.
  ///
  /// In en, this message translates to:
  /// **'touch rugby'**
  String get paRugbyNonCompetitive;

  /// No description provided for @paRugbyNonCompetitiveDesc.
  ///
  /// In en, this message translates to:
  /// **'touch, non-competitive'**
  String get paRugbyNonCompetitiveDesc;

  /// No description provided for @paRunningGeneral.
  ///
  /// In en, this message translates to:
  /// **'running'**
  String get paRunningGeneral;

  /// No description provided for @paRunningGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paRunningGeneralDesc;

  /// No description provided for @paSailingGeneral.
  ///
  /// In en, this message translates to:
  /// **'sailing'**
  String get paSailingGeneral;

  /// No description provided for @paSailingGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'boat and board sailing, windsurfing, ice sailing, general'**
  String get paSailingGeneralDesc;

  /// No description provided for @paShuffleboard.
  ///
  /// In en, this message translates to:
  /// **'shuffleboard'**
  String get paShuffleboard;

  /// No description provided for @paShuffleboardDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paShuffleboardDesc;

  /// No description provided for @paSkateboardingGeneral.
  ///
  /// In en, this message translates to:
  /// **'skateboarding'**
  String get paSkateboardingGeneral;

  /// No description provided for @paSkateboardingGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general, moderate effort'**
  String get paSkateboardingGeneralDesc;

  /// No description provided for @paSkatingRoller.
  ///
  /// In en, this message translates to:
  /// **'roller skating'**
  String get paSkatingRoller;

  /// No description provided for @paSkatingRollerDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paSkatingRollerDesc;

  /// No description provided for @paSkiingGeneral.
  ///
  /// In en, this message translates to:
  /// **'skiing'**
  String get paSkiingGeneral;

  /// No description provided for @paSkiingGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paSkiingGeneralDesc;

  /// No description provided for @paSkiingWaterWakeboarding.
  ///
  /// In en, this message translates to:
  /// **'water skiing'**
  String get paSkiingWaterWakeboarding;

  /// No description provided for @paSkiingWaterWakeboardingDesc.
  ///
  /// In en, this message translates to:
  /// **'water or wakeboarding'**
  String get paSkiingWaterWakeboardingDesc;

  /// No description provided for @paSkydiving.
  ///
  /// In en, this message translates to:
  /// **'skydiving'**
  String get paSkydiving;

  /// No description provided for @paSkydivingDesc.
  ///
  /// In en, this message translates to:
  /// **'skydiving, base jumping, bungee jumping'**
  String get paSkydivingDesc;

  /// No description provided for @paSnorkeling.
  ///
  /// In en, this message translates to:
  /// **'snorkeling'**
  String get paSnorkeling;

  /// No description provided for @paSnorkelingDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paSnorkelingDesc;

  /// No description provided for @paSnowShovingModerate.
  ///
  /// In en, this message translates to:
  /// **'snow shoveling'**
  String get paSnowShovingModerate;

  /// No description provided for @paSnowShovingModerateDesc.
  ///
  /// In en, this message translates to:
  /// **'by hand, moderate effort'**
  String get paSnowShovingModerateDesc;

  /// No description provided for @paSnowshoeing.
  ///
  /// In en, this message translates to:
  /// **'snowshoeing'**
  String get paSnowshoeing;

  /// No description provided for @paSoccerGeneral.
  ///
  /// In en, this message translates to:
  /// **'soccer'**
  String get paSoccerGeneral;

  /// No description provided for @paSoccerGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'casual, general'**
  String get paSoccerGeneralDesc;

  /// No description provided for @paSoftballBaseballGeneral.
  ///
  /// In en, this message translates to:
  /// **'softball / baseball'**
  String get paSoftballBaseballGeneral;

  /// No description provided for @paSoftballBaseballGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'fast or slow pitch, general'**
  String get paSoftballBaseballGeneralDesc;

  /// No description provided for @paSquashGeneral.
  ///
  /// In en, this message translates to:
  /// **'squash'**
  String get paSquashGeneral;

  /// No description provided for @paSquashGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paSquashGeneralDesc;

  /// No description provided for @paStairTreadmillErgometer.
  ///
  /// In en, this message translates to:
  /// **'stair-treadmill ergometer'**
  String get paStairTreadmillErgometer;

  /// No description provided for @paStretching.
  ///
  /// In en, this message translates to:
  /// **'stretching'**
  String get paStretching;

  /// No description provided for @paStretchingDesc.
  ///
  /// In en, this message translates to:
  /// **'mild, general'**
  String get paStretchingDesc;

  /// No description provided for @paSurfing.
  ///
  /// In en, this message translates to:
  /// **'surfing'**
  String get paSurfing;

  /// No description provided for @paSurfingDesc.
  ///
  /// In en, this message translates to:
  /// **'body or board, general'**
  String get paSurfingDesc;

  /// No description provided for @paSwimmingGeneral.
  ///
  /// In en, this message translates to:
  /// **'swimming'**
  String get paSwimmingGeneral;

  /// No description provided for @paSwimmingGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'treading water, moderate effort, general'**
  String get paSwimmingGeneralDesc;

  /// No description provided for @paTableTennisGeneral.
  ///
  /// In en, this message translates to:
  /// **'table tennis'**
  String get paTableTennisGeneral;

  /// No description provided for @paTableTennisGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'table tennis, ping pong'**
  String get paTableTennisGeneralDesc;

  /// No description provided for @paTaiChiQiGongGeneral.
  ///
  /// In en, this message translates to:
  /// **'tai chi, qi gong'**
  String get paTaiChiQiGongGeneral;

  /// No description provided for @paTaiChiQiGongGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paTaiChiQiGongGeneralDesc;

  /// No description provided for @paTennisGeneral.
  ///
  /// In en, this message translates to:
  /// **'tennis'**
  String get paTennisGeneral;

  /// No description provided for @paTennisGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paTennisGeneralDesc;

  /// No description provided for @paTrackField1.
  ///
  /// In en, this message translates to:
  /// **'track and field (throws)'**
  String get paTrackField1;

  /// No description provided for @paTrackField1Desc.
  ///
  /// In en, this message translates to:
  /// **'(e.g. shot, discus, hammer throw)'**
  String get paTrackField1Desc;

  /// No description provided for @paTrackField2.
  ///
  /// In en, this message translates to:
  /// **'track and field (jumps and javelin)'**
  String get paTrackField2;

  /// No description provided for @paTrackField2Desc.
  ///
  /// In en, this message translates to:
  /// **'(e.g. high jump, long jump, triple jump, javelin, pole vault)'**
  String get paTrackField2Desc;

  /// No description provided for @paTrackField3.
  ///
  /// In en, this message translates to:
  /// **'track and field (hurdles)'**
  String get paTrackField3;

  /// No description provided for @paTrackField3Desc.
  ///
  /// In en, this message translates to:
  /// **'(e.g. steeplechase, hurdles)'**
  String get paTrackField3Desc;

  /// No description provided for @paTrampolineLight.
  ///
  /// In en, this message translates to:
  /// **'trampoline'**
  String get paTrampolineLight;

  /// No description provided for @paTrampolineLightDesc.
  ///
  /// In en, this message translates to:
  /// **'recreational'**
  String get paTrampolineLightDesc;

  /// No description provided for @paTreadmillRunning.
  ///
  /// In en, this message translates to:
  /// **'running on treadmill'**
  String get paTreadmillRunning;

  /// No description provided for @paTreadmillRunningDesc.
  ///
  /// In en, this message translates to:
  /// **'on treadmill, general'**
  String get paTreadmillRunningDesc;

  /// No description provided for @paUnicyclingGeneral.
  ///
  /// In en, this message translates to:
  /// **'unicycling'**
  String get paUnicyclingGeneral;

  /// No description provided for @paUnicyclingGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paUnicyclingGeneralDesc;

  /// No description provided for @paVolleyballGeneral.
  ///
  /// In en, this message translates to:
  /// **'volleyball'**
  String get paVolleyballGeneral;

  /// No description provided for @paVolleyballGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'non-competitive, 6 - 9 member team, general'**
  String get paVolleyballGeneralDesc;

  /// No description provided for @paWalkingForPleasure.
  ///
  /// In en, this message translates to:
  /// **'walking'**
  String get paWalkingForPleasure;

  /// No description provided for @paWalkingForPleasureDesc.
  ///
  /// In en, this message translates to:
  /// **'for pleasure'**
  String get paWalkingForPleasureDesc;

  /// No description provided for @paWalkingTheDog.
  ///
  /// In en, this message translates to:
  /// **'walking the dog'**
  String get paWalkingTheDog;

  /// No description provided for @paWalkingTheDogDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paWalkingTheDogDesc;

  /// No description provided for @paWallyball.
  ///
  /// In en, this message translates to:
  /// **'wallyball'**
  String get paWallyball;

  /// No description provided for @paWallyballDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paWallyballDesc;

  /// No description provided for @paWaterAerobics.
  ///
  /// In en, this message translates to:
  /// **'water exercise'**
  String get paWaterAerobics;

  /// No description provided for @paWaterAerobicsDesc.
  ///
  /// In en, this message translates to:
  /// **'water aerobics, water calisthenics'**
  String get paWaterAerobicsDesc;

  /// No description provided for @paWaterPolo.
  ///
  /// In en, this message translates to:
  /// **'water polo'**
  String get paWaterPolo;

  /// No description provided for @paWaterPoloDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paWaterPoloDesc;

  /// No description provided for @paWaterVolleyball.
  ///
  /// In en, this message translates to:
  /// **'water volleyball'**
  String get paWaterVolleyball;

  /// No description provided for @paWaterVolleyballDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paWaterVolleyballDesc;

  /// No description provided for @paWateraerobicsCalisthenics.
  ///
  /// In en, this message translates to:
  /// **'water aerobics'**
  String get paWateraerobicsCalisthenics;

  /// No description provided for @paWateraerobicsCalisthenicsDesc.
  ///
  /// In en, this message translates to:
  /// **'water aerobics, water calisthenics'**
  String get paWateraerobicsCalisthenicsDesc;

  /// No description provided for @paWrestling.
  ///
  /// In en, this message translates to:
  /// **'wrestling'**
  String get paWrestling;

  /// No description provided for @paWrestlingDesc.
  ///
  /// In en, this message translates to:
  /// **'general'**
  String get paWrestlingDesc;

  /// No description provided for @paYoga.
  ///
  /// In en, this message translates to:
  /// **'yoga'**
  String get paYoga;

  /// No description provided for @paYogaDesc.
  ///
  /// In en, this message translates to:
  /// **'general, hatha'**
  String get paYogaDesc;

  /// No description provided for @palActiveDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Mostly standing or walking in job and active free time activities'**
  String get palActiveDescriptionLabel;

  /// No description provided for @palActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get palActiveLabel;

  /// No description provided for @palLowActiveDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'e.g. sitting or standing in job and light free time activities'**
  String get palLowActiveDescriptionLabel;

  /// No description provided for @palLowLActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Low Active'**
  String get palLowLActiveLabel;

  /// No description provided for @palSedentaryDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'e.g. office job and mostly sitting free time activities'**
  String get palSedentaryDescriptionLabel;

  /// No description provided for @palSedentaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Sedentary'**
  String get palSedentaryLabel;

  /// No description provided for @palVeryActiveDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Mostly walking, running or carrying weight in job and active free time activities'**
  String get palVeryActiveDescriptionLabel;

  /// No description provided for @palVeryActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Very Active'**
  String get palVeryActiveLabel;

  /// No description provided for @pasteCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Paste the shared meal code here'**
  String get pasteCodeHint;

  /// No description provided for @pasteCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Paste code'**
  String get pasteCodeLabel;

  /// No description provided for @per100gmlLabel.
  ///
  /// In en, this message translates to:
  /// **'Per 100g/ml'**
  String get per100gmlLabel;

  /// No description provided for @perServingLabel.
  ///
  /// In en, this message translates to:
  /// **'Per Serving'**
  String get perServingLabel;

  /// No description provided for @phosphorusLabel.
  ///
  /// In en, this message translates to:
  /// **'phosphorus'**
  String get phosphorusLabel;

  /// No description provided for @polyunsaturatedFatLabel.
  ///
  /// In en, this message translates to:
  /// **'polyunsaturated fat'**
  String get polyunsaturatedFatLabel;

  /// No description provided for @potassiumLabel.
  ///
  /// In en, this message translates to:
  /// **'potassium'**
  String get potassiumLabel;

  /// No description provided for @privacyPolicyLabel.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicyLabel;

  /// No description provided for @profileLabel.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileLabel;

  /// No description provided for @profileTargetWeightClearAction.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get profileTargetWeightClearAction;

  /// No description provided for @profileTargetWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Target weight'**
  String get profileTargetWeightLabel;

  /// No description provided for @profileTargetWeightNotSetLabel.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get profileTargetWeightNotSetLabel;

  /// No description provided for @profileTargetWeightReached.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached your target'**
  String get profileTargetWeightReached;

  /// No description provided for @profileTargetWeightToGo.
  ///
  /// In en, this message translates to:
  /// **'{value} to your target'**
  String profileTargetWeightToGo(String value);

  /// No description provided for @profileWeightHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Weight history'**
  String get profileWeightHistoryTitle;

  /// No description provided for @proteinLabel.
  ///
  /// In en, this message translates to:
  /// **'protein'**
  String get proteinLabel;

  /// No description provided for @proteinLabelShort.
  ///
  /// In en, this message translates to:
  /// **'p'**
  String get proteinLabelShort;

  /// No description provided for @quantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantityLabel;

  /// No description provided for @quickAddAddedSnack.
  ///
  /// In en, this message translates to:
  /// **'Added to {mealType}'**
  String quickAddAddedSnack(String mealType);

  /// No description provided for @quickAddBottomSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get quickAddBottomSheetTitle;

  /// No description provided for @quickAddCardLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get quickAddCardLabel;

  /// No description provided for @quickAddCarbsHint.
  ///
  /// In en, this message translates to:
  /// **'Carbs (g, optional)'**
  String get quickAddCarbsHint;

  /// No description provided for @quickAddDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get quickAddDefaultName;

  /// No description provided for @quickAddEnergyLabelKcal.
  ///
  /// In en, this message translates to:
  /// **'Energy (kcal)'**
  String get quickAddEnergyLabelKcal;

  /// No description provided for @quickAddEnergyLabelKj.
  ///
  /// In en, this message translates to:
  /// **'Energy (kJ)'**
  String get quickAddEnergyLabelKj;

  /// No description provided for @quickAddFatHint.
  ///
  /// In en, this message translates to:
  /// **'Fat (g, optional)'**
  String get quickAddFatHint;

  /// No description provided for @quickAddProteinHint.
  ///
  /// In en, this message translates to:
  /// **'Protein (g, optional)'**
  String get quickAddProteinHint;

  /// No description provided for @quickAddSubmitLabel.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get quickAddSubmitLabel;

  /// No description provided for @quickAddTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get quickAddTitleHint;

  /// No description provided for @readLabel.
  ///
  /// In en, this message translates to:
  /// **'I have read and accept the privacy policy.'**
  String get readLabel;

  /// No description provided for @recentlyAddedLabel.
  ///
  /// In en, this message translates to:
  /// **'Recently'**
  String get recentlyAddedLabel;

  /// No description provided for @recipeAddIngredientLabel.
  ///
  /// In en, this message translates to:
  /// **'Add Ingredient'**
  String get recipeAddIngredientLabel;

  /// No description provided for @recipeDeleteConfirmContent.
  ///
  /// In en, this message translates to:
  /// **'Past diary entries logged from this recipe will be kept.'**
  String get recipeDeleteConfirmContent;

  /// No description provided for @recipeDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete recipe?'**
  String get recipeDeleteConfirmTitle;

  /// No description provided for @recipeDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get recipeDescriptionLabel;

  /// No description provided for @recipeImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get recipeImageLabel;

  /// No description provided for @recipeImagePickFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get recipeImagePickFromGallery;

  /// No description provided for @recipeImageRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get recipeImageRemove;

  /// No description provided for @recipeImageReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace photo'**
  String get recipeImageReplace;

  /// No description provided for @recipeImageTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get recipeImageTakePhoto;

  /// No description provided for @recipeIngredientAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get recipeIngredientAmountLabel;

  /// No description provided for @recipeIngredientCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} ingredient(s)'**
  String recipeIngredientCountLabel(int count);

  /// No description provided for @recipeIngredientUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get recipeIngredientUnitLabel;

  /// No description provided for @recipeIngredientsLabel.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get recipeIngredientsLabel;

  /// No description provided for @recipeInvalidTotalWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Total weight must be greater than zero'**
  String get recipeInvalidTotalWeightLabel;

  /// No description provided for @recipeLogCtaLabel.
  ///
  /// In en, this message translates to:
  /// **'Log this Recipe'**
  String get recipeLogCtaLabel;

  /// No description provided for @recipeNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Recipe name'**
  String get recipeNameLabel;

  /// No description provided for @recipeNameRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Recipe needs a name'**
  String get recipeNameRequiredLabel;

  /// No description provided for @recipeNeedsIngredientsLabel.
  ///
  /// In en, this message translates to:
  /// **'Add at least one ingredient'**
  String get recipeNeedsIngredientsLabel;

  /// No description provided for @recipeNoIngredientsLabel.
  ///
  /// In en, this message translates to:
  /// **'No ingredients yet'**
  String get recipeNoIngredientsLabel;

  /// No description provided for @recipeNutritionPer100Label.
  ///
  /// In en, this message translates to:
  /// **'Per 100 g'**
  String get recipeNutritionPer100Label;

  /// No description provided for @recipeNutritionPreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Nutrition (total)'**
  String get recipeNutritionPreviewLabel;

  /// No description provided for @recipeSaveErrorLabel.
  ///
  /// In en, this message translates to:
  /// **'Could not save recipe.'**
  String get recipeSaveErrorLabel;

  /// No description provided for @recipeSaveForLaterDescription.
  ///
  /// In en, this message translates to:
  /// **'Turn this on to keep this meal in your saved list for next time. Leave it off for a one-off you won\'t eat again.'**
  String get recipeSaveForLaterDescription;

  /// No description provided for @recipeSaveForLaterLabel.
  ///
  /// In en, this message translates to:
  /// **'Save for next time'**
  String get recipeSaveForLaterLabel;

  /// No description provided for @recipeSaveLabel.
  ///
  /// In en, this message translates to:
  /// **'Save Recipe'**
  String get recipeSaveLabel;

  /// No description provided for @recipeServingsCountHelper.
  ///
  /// In en, this message translates to:
  /// **'Lets you log this recipe by serving instead of grams.'**
  String get recipeServingsCountHelper;

  /// No description provided for @recipeServingsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Servings (optional)'**
  String get recipeServingsCountLabel;

  /// No description provided for @recipeTagsHelper.
  ///
  /// In en, this message translates to:
  /// **'Comma-separated, e.g. \"breakfast, vegan\"'**
  String get recipeTagsHelper;

  /// No description provided for @recipeTagsLabel.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get recipeTagsLabel;

  /// No description provided for @recipeTotalWeightCalculatedHelper.
  ///
  /// In en, this message translates to:
  /// **'Calculated from ingredients. Liquids approximated as 1 ml ≈ 1 g.'**
  String get recipeTotalWeightCalculatedHelper;

  /// No description provided for @recipeTotalWeightManualHelper.
  ///
  /// In en, this message translates to:
  /// **'Entered manually, so changing ingredients won\'t change it.'**
  String get recipeTotalWeightManualHelper;

  /// No description provided for @recipeTotalWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Total weight (g)'**
  String get recipeTotalWeightLabel;

  /// No description provided for @recipeTotalWeightUseIngredientTotalButton.
  ///
  /// In en, this message translates to:
  /// **'Use ingredient total'**
  String get recipeTotalWeightUseIngredientTotalButton;

  /// No description provided for @recipesEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Build a meal from multiple ingredients and reuse it like any other food.'**
  String get recipesEmptyHint;

  /// No description provided for @recipesEmptyLabel.
  ///
  /// In en, this message translates to:
  /// **'No recipes yet'**
  String get recipesEmptyLabel;

  /// No description provided for @recipesFilterAllLabel.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get recipesFilterAllLabel;

  /// No description provided for @recipesLabel.
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get recipesLabel;

  /// No description provided for @recipesLoadErrorLabel.
  ///
  /// In en, this message translates to:
  /// **'Could not load recipes. Try again later.'**
  String get recipesLoadErrorLabel;

  /// No description provided for @reportErrorDialogText.
  ///
  /// In en, this message translates to:
  /// **'Do you want to report an error to the developer?'**
  String get reportErrorDialogText;

  /// No description provided for @retryLabel.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryLabel;

  /// No description provided for @saturatedFatLabel.
  ///
  /// In en, this message translates to:
  /// **'saturated fat'**
  String get saturatedFatLabel;

  /// No description provided for @scanProductLabel.
  ///
  /// In en, this message translates to:
  /// **'Scan Product'**
  String get scanProductLabel;

  /// No description provided for @scannerManualEntryButton.
  ///
  /// In en, this message translates to:
  /// **'Type code manually'**
  String get scannerManualEntryButton;

  /// No description provided for @scannerManualEntryCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get scannerManualEntryCancel;

  /// No description provided for @scannerManualEntryDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter barcode'**
  String get scannerManualEntryDialogTitle;

  /// No description provided for @scannerManualEntryFieldHint.
  ///
  /// In en, this message translates to:
  /// **'8 to 14 digits'**
  String get scannerManualEntryFieldHint;

  /// No description provided for @scannerManualEntryInvalid.
  ///
  /// In en, this message translates to:
  /// **'That barcode doesn\'t look valid. Please check the digits and try again.'**
  String get scannerManualEntryInvalid;

  /// No description provided for @scannerManualEntrySubmit.
  ///
  /// In en, this message translates to:
  /// **'Look up'**
  String get scannerManualEntrySubmit;

  /// No description provided for @searchDefaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Please enter a search word'**
  String get searchDefaultLabel;

  /// No description provided for @searchFoodPage.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get searchFoodPage;

  /// No description provided for @searchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchLabel;

  /// No description provided for @searchProductsPage.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get searchProductsPage;

  /// No description provided for @searchResultsLabel.
  ///
  /// In en, this message translates to:
  /// **'Search results'**
  String get searchResultsLabel;

  /// No description provided for @selectGenderDialogLabel.
  ///
  /// In en, this message translates to:
  /// **'Select Gender'**
  String get selectGenderDialogLabel;

  /// No description provided for @selectHeightDialogLabel.
  ///
  /// In en, this message translates to:
  /// **'Select Height'**
  String get selectHeightDialogLabel;

  /// No description provided for @selectPalCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Select Activity Level'**
  String get selectPalCategoryLabel;

  /// No description provided for @selectWeightDialogLabel.
  ///
  /// In en, this message translates to:
  /// **'Select Weight'**
  String get selectWeightDialogLabel;

  /// No description provided for @selectionCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectionCountLabel(int count);

  /// No description provided for @sendCrashReports.
  ///
  /// In en, this message translates to:
  /// **'Send crash reports'**
  String get sendCrashReports;

  /// No description provided for @servingLabel.
  ///
  /// In en, this message translates to:
  /// **'Serving'**
  String get servingLabel;

  /// No description provided for @servingSizeLabelImperial.
  ///
  /// In en, this message translates to:
  /// **'One serving (oz/fl oz)'**
  String get servingSizeLabelImperial;

  /// No description provided for @servingSizeLabelMetric.
  ///
  /// In en, this message translates to:
  /// **'One serving'**
  String get servingSizeLabelMetric;

  /// No description provided for @settingAboutLabel.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingAboutLabel;

  /// No description provided for @settingFeedbackLabel.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get settingFeedbackLabel;

  /// No description provided for @settingsCalciumGoalDescription.
  ///
  /// In en, this message translates to:
  /// **'Daily calcium target in milligrams. Default reference is 1000mg.'**
  String get settingsCalciumGoalDescription;

  /// No description provided for @settingsCalciumGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Calcium goal'**
  String get settingsCalciumGoalLabel;

  /// No description provided for @settingsCaloriesTaperDescription.
  ///
  /// In en, this message translates to:
  /// **'Reduces the daily deficit gradually so the last few kg don\'t feel like a wall.'**
  String get settingsCaloriesTaperDescription;

  /// No description provided for @settingsCaloriesTaperLabel.
  ///
  /// In en, this message translates to:
  /// **'Adjust calorie goal as you approach target'**
  String get settingsCaloriesTaperLabel;

  /// No description provided for @settingsCustomMealsLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom Meals'**
  String get settingsCustomMealsLabel;

  /// No description provided for @settingsDayStartDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose the hour at which your day begins. Meals and activities logged before this hour count toward the previous day — useful if you work nights or eat late.'**
  String get settingsDayStartDescription;

  /// No description provided for @settingsDayStartHourLabel.
  ///
  /// In en, this message translates to:
  /// **'{hour}:00'**
  String settingsDayStartHourLabel(int hour);

  /// No description provided for @settingsDayStartHoursPickerLabel.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get settingsDayStartHoursPickerLabel;

  /// No description provided for @settingsDayStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Day starts at'**
  String get settingsDayStartLabel;

  /// No description provided for @settingsDayStartMinutesPickerLabel.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get settingsDayStartMinutesPickerLabel;

  /// No description provided for @settingsDayStartTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'{hour}:{minute}'**
  String settingsDayStartTimeLabel(int hour, String minute);

  /// No description provided for @settingsDisclaimerLabel.
  ///
  /// In en, this message translates to:
  /// **'Disclaimer'**
  String get settingsDisclaimerLabel;

  /// No description provided for @settingsDistanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get settingsDistanceLabel;

  /// No description provided for @settingsEnergyUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Energy unit'**
  String get settingsEnergyUnitLabel;

  /// No description provided for @settingsFibreGoalDescription.
  ///
  /// In en, this message translates to:
  /// **'Daily fibre target in grams. Default varies by age and gender (21g to 38g).'**
  String get settingsFibreGoalDescription;

  /// No description provided for @settingsFibreGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Fibre goal'**
  String get settingsFibreGoalLabel;

  /// No description provided for @settingsImperialLabel.
  ///
  /// In en, this message translates to:
  /// **'Imperial (lbs, ft, oz)'**
  String get settingsImperialLabel;

  /// No description provided for @settingsKcalAdjustmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily kcal adjustment'**
  String get settingsKcalAdjustmentLabel;

  /// No description provided for @settingsKjAdjustmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily kJ adjustment'**
  String get settingsKjAdjustmentLabel;

  /// No description provided for @settingsKcalGoalInfoLabel.
  ///
  /// In en, this message translates to:
  /// **'How your goal is calculated'**
  String get settingsKcalGoalInfoLabel;

  /// No description provided for @settingsIronGoalDescription.
  ///
  /// In en, this message translates to:
  /// **'Daily iron target in milligrams. Default varies by gender (8mg male, 18mg female, 14mg otherwise).'**
  String get settingsIronGoalDescription;

  /// No description provided for @settingsIronGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Iron goal'**
  String get settingsIronGoalLabel;

  /// No description provided for @settingsCategoryAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsCategoryAbout;

  /// No description provided for @settingsCategoryAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsCategoryAppearance;

  /// No description provided for @settingsCategoryData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsCategoryData;

  /// No description provided for @settingsCategoryDisplay.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get settingsCategoryDisplay;

  /// No description provided for @settingsCategoryGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals & nutrition'**
  String get settingsCategoryGoals;

  /// No description provided for @settingsCategoryUnits.
  ///
  /// In en, this message translates to:
  /// **'Units & energy'**
  String get settingsCategoryUnits;

  /// No description provided for @settingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsLabel;

  /// No description provided for @settingsLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageLabel;

  /// No description provided for @settingsMaterialYouTitle.
  ///
  /// In en, this message translates to:
  /// **'Use system colours'**
  String get settingsMaterialYouTitle;

  /// No description provided for @settingsMaterialYouSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Match your wallpaper accent on Android 12 and newer.'**
  String get settingsMaterialYouSubtitle;

  /// No description provided for @settingsAccentColourTitle.
  ///
  /// In en, this message translates to:
  /// **'Accent colour'**
  String get settingsAccentColourTitle;

  /// No description provided for @settingsAccentSubtitleMaterialYou.
  ///
  /// In en, this message translates to:
  /// **'Material You'**
  String get settingsAccentSubtitleMaterialYou;

  /// No description provided for @settingsAccentSubtitleCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get settingsAccentSubtitleCustom;

  /// No description provided for @settingsAccentSubtitleDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get settingsAccentSubtitleDefault;

  /// No description provided for @settingsAccentPresetsHeader.
  ///
  /// In en, this message translates to:
  /// **'Pick a colour'**
  String get settingsAccentPresetsHeader;

  /// No description provided for @settingsAccentCustomColour.
  ///
  /// In en, this message translates to:
  /// **'Custom colour…'**
  String get settingsAccentCustomColour;

  /// No description provided for @settingsAccentCustomSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open the hue picker for a precise choice'**
  String get settingsAccentCustomSubtitle;

  /// No description provided for @settingsAccentHexLabel.
  ///
  /// In en, this message translates to:
  /// **'Hex code'**
  String get settingsAccentHexLabel;

  /// No description provided for @settingsAccentHexInvalid.
  ///
  /// In en, this message translates to:
  /// **'That hex code doesn’t look right — six digits, 0-9 and A-F.'**
  String get settingsAccentHexInvalid;

  /// No description provided for @settingsAccentHueTitle.
  ///
  /// In en, this message translates to:
  /// **'Accent colour'**
  String get settingsAccentHueTitle;

  /// No description provided for @settingsAccentHueDisabledHint.
  ///
  /// In en, this message translates to:
  /// **'Turn off system colours to choose a custom accent.'**
  String get settingsAccentHueDisabledHint;

  /// No description provided for @settingsAccentHueReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get settingsAccentHueReset;

  /// No description provided for @settingsMacroSplitLabel.
  ///
  /// In en, this message translates to:
  /// **'Macro split'**
  String get settingsMacroSplitLabel;

  /// No description provided for @settingsLicensesLabel.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get settingsLicensesLabel;

  /// No description provided for @settingsMagnesiumGoalDescription.
  ///
  /// In en, this message translates to:
  /// **'Daily magnesium target in milligrams. Default varies by gender (400mg male, 310mg female, 355mg otherwise).'**
  String get settingsMagnesiumGoalDescription;

  /// No description provided for @settingsMagnesiumGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Magnesium goal'**
  String get settingsMagnesiumGoalLabel;

  /// No description provided for @settingsMassLabel.
  ///
  /// In en, this message translates to:
  /// **'Mass'**
  String get settingsMassLabel;

  /// No description provided for @settingsMetricLabel.
  ///
  /// In en, this message translates to:
  /// **'Metric (kg, cm, ml)'**
  String get settingsMetricLabel;

  /// No description provided for @settingsNotificationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily Reminder'**
  String get settingsNotificationsLabel;

  /// No description provided for @settingsNotificationsTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder time: {time}'**
  String settingsNotificationsTimeLabel(String time);

  /// No description provided for @settingsNutrientGoalsHint.
  ///
  /// In en, this message translates to:
  /// **'Personal targets for every nutrient on the daily panel. The diary uses these in place of the default daily references whenever you set one.'**
  String get settingsNutrientGoalsHint;

  /// No description provided for @settingsNutrientGoalsLabel.
  ///
  /// In en, this message translates to:
  /// **'Nutrient goals'**
  String get settingsNutrientGoalsLabel;

  /// No description provided for @settingsNutrientsHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose which nutrients are visible on the daily panel. Hidden ones can be turned back on at any time.'**
  String get settingsNutrientsHelp;

  /// No description provided for @settingsNutrientsLabel.
  ///
  /// In en, this message translates to:
  /// **'Nutrients'**
  String get settingsNutrientsLabel;

  /// No description provided for @settingsNutrientsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick which nutrients appear on the diary panel'**
  String get settingsNutrientsSubtitle;

  /// No description provided for @settingsPerMealKcalShareBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get settingsPerMealKcalShareBreakfast;

  /// No description provided for @settingsPerMealKcalShareDescription.
  ///
  /// In en, this message translates to:
  /// **'Split your daily kcal goal across breakfast, lunch, dinner, and snacks. The shares must add up to 100%.'**
  String get settingsPerMealKcalShareDescription;

  /// No description provided for @settingsPerMealKcalShareDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get settingsPerMealKcalShareDinner;

  /// No description provided for @settingsPerMealKcalShareLabel.
  ///
  /// In en, this message translates to:
  /// **'Per-meal kcal share'**
  String get settingsPerMealKcalShareLabel;

  /// No description provided for @settingsPerMealKcalShareLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get settingsPerMealKcalShareLunch;

  /// No description provided for @settingsPerMealKcalShareSnack.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get settingsPerMealKcalShareSnack;

  /// No description provided for @settingsPotassiumGoalDescription.
  ///
  /// In en, this message translates to:
  /// **'Daily potassium target in milligrams. Default reference is 3500mg.'**
  String get settingsPotassiumGoalDescription;

  /// No description provided for @settingsPotassiumGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Potassium goal'**
  String get settingsPotassiumGoalLabel;

  /// No description provided for @settingsPrivacySettings.
  ///
  /// In en, this message translates to:
  /// **'Privacy Settings'**
  String get settingsPrivacySettings;

  /// No description provided for @settingsDemoPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Crash reporting is unavailable while you are viewing sample data. Set up your own profile first.'**
  String get settingsDemoPrivacyNote;

  /// No description provided for @settingsReportErrorLabel.
  ///
  /// In en, this message translates to:
  /// **'Report Error'**
  String get settingsReportErrorLabel;

  /// No description provided for @settingsSaturatedFatGoalDescription.
  ///
  /// In en, this message translates to:
  /// **'Daily saturated fat cap in grams. Default reference is 20g.'**
  String get settingsSaturatedFatGoalDescription;

  /// No description provided for @settingsSaturatedFatGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Saturated fat goal'**
  String get settingsSaturatedFatGoalLabel;

  /// No description provided for @settingsShowActivityTracking.
  ///
  /// In en, this message translates to:
  /// **'Show Activity Tracking'**
  String get settingsShowActivityTracking;

  /// No description provided for @settingsShowMealMacros.
  ///
  /// In en, this message translates to:
  /// **'Show Meal Macros'**
  String get settingsShowMealMacros;

  /// No description provided for @settingsShowMicronutrientsLabel.
  ///
  /// In en, this message translates to:
  /// **'Show Micronutrients'**
  String get settingsShowMicronutrientsLabel;

  /// Settings switch (#1518). Off hides Snap meal, the AI badges and AI meal assistance, and stops anything being sent to an AI model.
  ///
  /// In en, this message translates to:
  /// **'Show AI Features'**
  String get settingsShowAiFeaturesLabel;

  /// No description provided for @settingsShowAiFeaturesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Snap meal and AI meal assistance. While off, nothing is sent to an AI model.'**
  String get settingsShowAiFeaturesSubtitle;

  /// No description provided for @settingsDefaultToRawFoodUnitsLabel.
  ///
  /// In en, this message translates to:
  /// **'Default to weight or volume, not servings'**
  String get settingsDefaultToRawFoodUnitsLabel;

  /// No description provided for @settingsDefaultToRawFoodUnitsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When a food has a serving, log by weight or volume instead. You can still pick servings from the unit dropdown.'**
  String get settingsDefaultToRawFoodUnitsSubtitle;

  /// No description provided for @settingsSodiumGoalDescription.
  ///
  /// In en, this message translates to:
  /// **'Daily sodium cap in milligrams. Default reference is 2300mg.'**
  String get settingsSodiumGoalDescription;

  /// No description provided for @settingsSodiumGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Sodium goal'**
  String get settingsSodiumGoalLabel;

  /// No description provided for @settingsSourceCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Source Code'**
  String get settingsSourceCodeLabel;

  /// No description provided for @settingsSourcesLabel.
  ///
  /// In en, this message translates to:
  /// **'Sources & References'**
  String get settingsSourcesLabel;

  /// No description provided for @settingsSugarsGoalDescription.
  ///
  /// In en, this message translates to:
  /// **'Daily sugars cap in grams. Default reference is 50g.'**
  String get settingsSugarsGoalDescription;

  /// No description provided for @settingsSugarsGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Sugars goal'**
  String get settingsSugarsGoalLabel;

  /// No description provided for @settingsSystemLabel.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsSystemLabel;

  /// No description provided for @settingsThemeDarkLabel.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDarkLabel;

  /// No description provided for @settingsThemeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeLabel;

  /// No description provided for @settingsThemeLightLabel.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLightLabel;

  /// No description provided for @settingsThemeSystemDefaultLabel.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsThemeSystemDefaultLabel;

  /// No description provided for @settingsUnitsLabel.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get settingsUnitsLabel;

  /// No description provided for @settingsFoodUnitsLabel.
  ///
  /// In en, this message translates to:
  /// **'Food units'**
  String get settingsFoodUnitsLabel;

  /// No description provided for @settingsHeightUnitsLabel.
  ///
  /// In en, this message translates to:
  /// **'Height units'**
  String get settingsHeightUnitsLabel;

  /// No description provided for @settingsBodyWeightUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Body weight unit'**
  String get settingsBodyWeightUnitLabel;

  /// No description provided for @settingsFoodUnitsMetric.
  ///
  /// In en, this message translates to:
  /// **'Metric (g, kg, ml, l)'**
  String get settingsFoodUnitsMetric;

  /// No description provided for @settingsFoodUnitsImperial.
  ///
  /// In en, this message translates to:
  /// **'Imperial (lbs, oz, fl oz)'**
  String get settingsFoodUnitsImperial;

  /// No description provided for @settingsHeightUnitsMetric.
  ///
  /// In en, this message translates to:
  /// **'Metric (mm, cm, m)'**
  String get settingsHeightUnitsMetric;

  /// No description provided for @settingsHeightUnitsImperial.
  ///
  /// In en, this message translates to:
  /// **'Imperial (ft, in)'**
  String get settingsHeightUnitsImperial;

  /// No description provided for @settingsVitaminB12GoalDescription.
  ///
  /// In en, this message translates to:
  /// **'Daily vitamin B12 target in micrograms. Default reference is 2.4µg.'**
  String get settingsVitaminB12GoalDescription;

  /// No description provided for @settingsVitaminB12GoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Vitamin B12 goal'**
  String get settingsVitaminB12GoalLabel;

  /// No description provided for @settingsVitaminDGoalDescription.
  ///
  /// In en, this message translates to:
  /// **'Daily vitamin D target in micrograms. Default reference is 15µg.'**
  String get settingsVitaminDGoalDescription;

  /// No description provided for @settingsVitaminDGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Vitamin D goal'**
  String get settingsVitaminDGoalLabel;

  /// No description provided for @settingsVolumeLabel.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get settingsVolumeLabel;

  /// No description provided for @shareActivityLabel.
  ///
  /// In en, this message translates to:
  /// **'Share workout'**
  String get shareActivityLabel;

  /// No description provided for @shareCodeErrorLabel.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t share the code. Try again or copy it instead.'**
  String get shareCodeErrorLabel;

  /// No description provided for @shareCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Share code'**
  String get shareCodeLabel;

  /// No description provided for @shareFoodLabel.
  ///
  /// In en, this message translates to:
  /// **'Share food'**
  String get shareFoodLabel;

  /// No description provided for @shareMealLabel.
  ///
  /// In en, this message translates to:
  /// **'Share meal'**
  String get shareMealLabel;

  /// No description provided for @shareQrTooLargeLabel.
  ///
  /// In en, this message translates to:
  /// **'This code is too large for a QR image. Copy or share the code as text instead.'**
  String get shareQrTooLargeLabel;

  /// No description provided for @shareQrUnavailableLabel.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create a QR image. Copy or share the code as text instead.'**
  String get shareQrUnavailableLabel;

  /// No description provided for @shareRecipeLabel.
  ///
  /// In en, this message translates to:
  /// **'Share recipe'**
  String get shareRecipeLabel;

  /// No description provided for @snackExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. apple, ice cream, chocolate ...'**
  String get snackExample;

  /// No description provided for @snackLabel.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get snackLabel;

  /// No description provided for @sodiumLabel.
  ///
  /// In en, this message translates to:
  /// **'sodium'**
  String get sodiumLabel;

  /// No description provided for @sourcesActivityDescription.
  ///
  /// In en, this message translates to:
  /// **'Calories burned during an activity are estimated as MET × body weight (kg) × duration (hours), using values from the Adult Compendium of Physical Activities.'**
  String get sourcesActivityDescription;

  /// No description provided for @sourcesActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity calories (MET values)'**
  String get sourcesActivityTitle;

  /// No description provided for @sourcesBmiDescription.
  ///
  /// In en, this message translates to:
  /// **'BMI is computed as weight (kg) divided by height squared (m²). The health categories (underweight, normal, pre-obesity, obesity class I–III) follow the World Health Organization\'s adult BMI classification.'**
  String get sourcesBmiDescription;

  /// No description provided for @sourcesBmiTitle.
  ///
  /// In en, this message translates to:
  /// **'Body Mass Index (BMI)'**
  String get sourcesBmiTitle;

  /// No description provided for @sourcesEnergyDescription.
  ///
  /// In en, this message translates to:
  /// **'Daily calorie targets, basal metabolic rate, and physical activity coefficients use the equations from the Institute of Medicine. Source: Institute of Medicine (2005). Dietary Reference Intakes for Energy, Carbohydrate, Fiber, Fat, Fatty Acids, Cholesterol, Protein, and Amino Acids, Chapter 5 and Table 5-5.'**
  String get sourcesEnergyDescription;

  /// No description provided for @sourcesEnergyTitle.
  ///
  /// In en, this message translates to:
  /// **'Energy needs (TDEE, BMR & activity level)'**
  String get sourcesEnergyTitle;

  /// No description provided for @sourcesIconTooltip.
  ///
  /// In en, this message translates to:
  /// **'View sources'**
  String get sourcesIconTooltip;

  /// No description provided for @sourcesMacrosDescription.
  ///
  /// In en, this message translates to:
  /// **'The default split of 60% carbohydrates, 25% fat, and 15% protein falls within the population nutrient intake ranges published by the WHO. You can adjust this in Settings → Calculations. Source: WHO Technical Report Series 916 (2003), Diet, Nutrition and the Prevention of Chronic Diseases.'**
  String get sourcesMacrosDescription;

  /// No description provided for @sourcesMacrosTitle.
  ///
  /// In en, this message translates to:
  /// **'Macronutrient distribution'**
  String get sourcesMacrosTitle;

  /// No description provided for @sourcesNonBinaryDescription.
  ///
  /// In en, this message translates to:
  /// **'Energy-expenditure research has historically used binary sex categories, so there is no single validated TDEE formula for non-binary people. NutriTier therefore lets you choose between an averaged reference, an estrogen-typical reference, or a testosterone-typical reference under Settings → Calculations. If an accurate number genuinely matters for your care, please speak to a clinician familiar with your hormone status.'**
  String get sourcesNonBinaryDescription;

  /// No description provided for @sourcesNutrientReferenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Nutrient reference intakes'**
  String get sourcesNutrientReferenceTitle;

  /// No description provided for @sourcesNutrientReferenceDescription.
  ///
  /// In en, this message translates to:
  /// **'Daily reference amounts shown on the diary nutrient panel come from the Institute of Medicine\'s Dietary Reference Intakes summary, which covers per-nutrient targets for adults.'**
  String get sourcesNutrientReferenceDescription;

  /// No description provided for @sourcesNonBinaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Non-binary calorie estimation'**
  String get sourcesNonBinaryTitle;

  /// No description provided for @sourcesOpenSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'View source'**
  String get sourcesOpenSourceLabel;

  /// No description provided for @sourcesScreenIntro.
  ///
  /// In en, this message translates to:
  /// **'NutriTier uses well-established, peer-reviewed methodologies for every calculation it shows. The citations below link to the original sources so you can verify any number yourself.'**
  String get sourcesScreenIntro;

  /// No description provided for @sugarLabel.
  ///
  /// In en, this message translates to:
  /// **'sugar'**
  String get sugarLabel;

  /// No description provided for @suggestedLabel.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get suggestedLabel;

  /// No description provided for @suppliedLabel.
  ///
  /// In en, this message translates to:
  /// **'supplied'**
  String get suppliedLabel;

  /// No description provided for @transFatLabel.
  ///
  /// In en, this message translates to:
  /// **'trans fat'**
  String get transFatLabel;

  /// No description provided for @unitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unitLabel;

  /// No description provided for @vitaminALabel.
  ///
  /// In en, this message translates to:
  /// **'vitamin A'**
  String get vitaminALabel;

  /// No description provided for @vitaminB12Label.
  ///
  /// In en, this message translates to:
  /// **'vitamin B12'**
  String get vitaminB12Label;

  /// No description provided for @vitaminB6Label.
  ///
  /// In en, this message translates to:
  /// **'vitamin B6'**
  String get vitaminB6Label;

  /// No description provided for @vitaminCLabel.
  ///
  /// In en, this message translates to:
  /// **'vitamin C'**
  String get vitaminCLabel;

  /// No description provided for @vitaminDLabel.
  ///
  /// In en, this message translates to:
  /// **'vitamin D'**
  String get vitaminDLabel;

  /// No description provided for @warningLabel.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get warningLabel;

  /// No description provided for @weeklyWeightGoalKgPerWeek.
  ///
  /// In en, this message translates to:
  /// **'{rate} kg/week'**
  String weeklyWeightGoalKgPerWeek(String rate);

  /// No description provided for @weeklyWeightGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Weekly rate'**
  String get weeklyWeightGoalLabel;

  /// No description provided for @weeklyWeightGoalLbsPerWeek.
  ///
  /// In en, this message translates to:
  /// **'{rate} lbs/week'**
  String weeklyWeightGoalLbsPerWeek(String rate);

  /// No description provided for @weeklyWeightGoalNoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get weeklyWeightGoalNoneLabel;

  /// No description provided for @weightHistoryAddEntry.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get weightHistoryAddEntry;

  /// No description provided for @weightHistoryChartEmptyState.
  ///
  /// In en, this message translates to:
  /// **'Log at least two days to see your trend.'**
  String get weightHistoryChartEmptyState;

  /// No description provided for @weightHistoryDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get weightHistoryDateLabel;

  /// No description provided for @weightHistoryNoEntries.
  ///
  /// In en, this message translates to:
  /// **'No weight readings yet. Add your first one to start tracking a trend.'**
  String get weightHistoryNoEntries;

  /// No description provided for @weightHistoryNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get weightHistoryNoteLabel;

  /// No description provided for @weightHistoryWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weightHistoryWeightLabel;

  /// No description provided for @weightLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weightLabel;

  /// No description provided for @yearsLabel.
  ///
  /// In en, this message translates to:
  /// **'{age} years'**
  String yearsLabel(int age);

  /// No description provided for @logWaterAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Add {amount} ml'**
  String logWaterAmountLabel(int amount);

  /// No description provided for @logWaterAmountLabelFlOz.
  ///
  /// In en, this message translates to:
  /// **'Add {amount} fl.oz'**
  String logWaterAmountLabelFlOz(int amount);

  /// No description provided for @logWaterDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Log water intake'**
  String get logWaterDialogTitle;

  /// No description provided for @logWaterNothingToUndoLabel.
  ///
  /// In en, this message translates to:
  /// **'Nothing to undo'**
  String get logWaterNothingToUndoLabel;

  /// No description provided for @logWaterUndoLabel.
  ///
  /// In en, this message translates to:
  /// **'Undo last'**
  String get logWaterUndoLabel;

  /// No description provided for @mlLabel.
  ///
  /// In en, this message translates to:
  /// **'ml'**
  String get mlLabel;

  /// No description provided for @settingsWaterGoalDescription.
  ///
  /// In en, this message translates to:
  /// **'Used by the water chip on the home screen.'**
  String get settingsWaterGoalDescription;

  /// No description provided for @settingsWaterGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily water goal'**
  String get settingsWaterGoalLabel;

  /// No description provided for @waterChipLabel.
  ///
  /// In en, this message translates to:
  /// **'{current} / {goal} ml'**
  String waterChipLabel(int current, int goal);

  /// No description provided for @waterChipLabelFlOz.
  ///
  /// In en, this message translates to:
  /// **'{current} / {goal} fl.oz'**
  String waterChipLabelFlOz(int current, int goal);

  /// No description provided for @zincLabel.
  ///
  /// In en, this message translates to:
  /// **'zinc'**
  String get zincLabel;

  /// No description provided for @profileFastingEntry.
  ///
  /// In en, this message translates to:
  /// **'Fasting timer'**
  String get profileFastingEntry;

  /// No description provided for @fastingTitle.
  ///
  /// In en, this message translates to:
  /// **'Fasting timer'**
  String get fastingTitle;

  /// No description provided for @fastingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A simple timer for tracking time between meals. No streaks, no targets, just the clock.'**
  String get fastingSubtitle;

  /// No description provided for @fastingWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you start'**
  String get fastingWarningTitle;

  /// No description provided for @fastingWarningBody.
  ///
  /// In en, this message translates to:
  /// **'Tracking fasting time can be helpful for some people and distressing for others, especially anyone with a history of disordered eating. If that\'s you, please look after yourself first. Support is available from BEAT (UK) and NEDA (US).'**
  String get fastingWarningBody;

  /// No description provided for @fastingWarningDecline.
  ///
  /// In en, this message translates to:
  /// **'Not for me'**
  String get fastingWarningDecline;

  /// No description provided for @fastingWarningAccept.
  ///
  /// In en, this message translates to:
  /// **'I understand, enable timer'**
  String get fastingWarningAccept;

  /// No description provided for @fastingPresetCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get fastingPresetCustom;

  /// No description provided for @fastingStart.
  ///
  /// In en, this message translates to:
  /// **'Start timer'**
  String get fastingStart;

  /// No description provided for @fastingCancel.
  ///
  /// In en, this message translates to:
  /// **'End fast'**
  String get fastingCancel;

  /// No description provided for @fastingCancelConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'End fast now?'**
  String get fastingCancelConfirmTitle;

  /// No description provided for @fastingCancelConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will close the current session.'**
  String get fastingCancelConfirmBody;

  /// No description provided for @fastingComplete.
  ///
  /// In en, this message translates to:
  /// **'Session complete'**
  String get fastingComplete;

  /// No description provided for @fastingLinkBeat.
  ///
  /// In en, this message translates to:
  /// **'BEAT (UK)'**
  String get fastingLinkBeat;

  /// No description provided for @fastingLinkNeda.
  ///
  /// In en, this message translates to:
  /// **'NEDA (US)'**
  String get fastingLinkNeda;

  /// No description provided for @fastingElapsedLabel.
  ///
  /// In en, this message translates to:
  /// **'Elapsed'**
  String get fastingElapsedLabel;

  /// No description provided for @fastingRemainingValue.
  ///
  /// In en, this message translates to:
  /// **'{value} remaining'**
  String fastingRemainingValue(String value);

  /// No description provided for @fastingTargetValue.
  ///
  /// In en, this message translates to:
  /// **'Target: {value}'**
  String fastingTargetValue(String value);

  /// No description provided for @hoursLabel.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get hoursLabel;

  /// No description provided for @dialogCloseLabel.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get dialogCloseLabel;

  /// No description provided for @customMealsRowMoreTooltip.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get customMealsRowMoreTooltip;

  /// No description provided for @customMealsMergeAction.
  ///
  /// In en, this message translates to:
  /// **'Merge with another custom food'**
  String get customMealsMergeAction;

  /// No description provided for @customMealsMergePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick the custom food to merge with'**
  String get customMealsMergePickerTitle;

  /// No description provided for @customMealsMergeChooseSurvivorTitle.
  ///
  /// In en, this message translates to:
  /// **'Which one stays?'**
  String get customMealsMergeChooseSurvivorTitle;

  /// No description provided for @customMealsMergeContinueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get customMealsMergeContinueAction;

  /// No description provided for @customMealsMergeConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge custom foods?'**
  String get customMealsMergeConfirmTitle;

  /// No description provided for @customMealsMergeConfirmContent.
  ///
  /// In en, this message translates to:
  /// **'This will replace all entries logged with {loser} so they show {winner} instead, and remove {loser} from your custom foods. This can\'t be undone.'**
  String customMealsMergeConfirmContent(String loser, String winner);

  /// No description provided for @customMealsMergeConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get customMealsMergeConfirmAction;

  /// No description provided for @customMealsMergeSuccessSnackbarOne.
  ///
  /// In en, this message translates to:
  /// **'Merged — {winner} now has 1 logged entry.'**
  String customMealsMergeSuccessSnackbarOne(String winner);

  /// No description provided for @customMealsMergeSuccessSnackbarOther.
  ///
  /// In en, this message translates to:
  /// **'Merged — {winner} now has {count} logged entries.'**
  String customMealsMergeSuccessSnackbarOther(int count, String winner);

  /// No description provided for @fastingHomeChipBody.
  ///
  /// In en, this message translates to:
  /// **'Fasting · {remaining} left'**
  String fastingHomeChipBody(String remaining);

  /// No description provided for @fastingNotificationChannelName.
  ///
  /// In en, this message translates to:
  /// **'Fasting timer'**
  String get fastingNotificationChannelName;

  /// No description provided for @fastingNotificationChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'One-off pings when a fasting session reaches its target.'**
  String get fastingNotificationChannelDescription;

  /// No description provided for @fastingNotificationCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Fasting session complete'**
  String get fastingNotificationCompleteTitle;

  /// No description provided for @fastingNotificationCompleteBody.
  ///
  /// In en, this message translates to:
  /// **'Your target time has been reached.'**
  String get fastingNotificationCompleteBody;

  /// No description provided for @profileImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get profileImageLabel;

  /// No description provided for @profileImageReplace.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get profileImageReplace;

  /// No description provided for @profileImageRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get profileImageRemove;

  /// No description provided for @switchProfileLabel.
  ///
  /// In en, this message translates to:
  /// **'Switch profile'**
  String get switchProfileLabel;

  /// No description provided for @addProfileLabel.
  ///
  /// In en, this message translates to:
  /// **'Add profile'**
  String get addProfileLabel;

  /// No description provided for @manageProfilesLabel.
  ///
  /// In en, this message translates to:
  /// **'Manage profiles'**
  String get manageProfilesLabel;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfileTitle;

  /// No description provided for @profileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileNameLabel;

  /// No description provided for @profileNameHint.
  ///
  /// In en, this message translates to:
  /// **'Profile name'**
  String get profileNameHint;

  /// No description provided for @defaultProfileName.
  ///
  /// In en, this message translates to:
  /// **'Profile 1'**
  String get defaultProfileName;

  /// No description provided for @profileActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get profileActiveLabel;

  /// No description provided for @deleteProfileConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete profile?'**
  String get deleteProfileConfirmTitle;

  /// No description provided for @deleteProfileConfirmContent.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes the profile and all of its data and cannot be undone.'**
  String get deleteProfileConfirmContent;

  /// No description provided for @copyToProfileLabel.
  ///
  /// In en, this message translates to:
  /// **'Copy to profile'**
  String get copyToProfileLabel;

  /// No description provided for @copiedToProfileSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Meal copied to profile'**
  String get copiedToProfileSnackbar;

  /// No description provided for @copyActionLabel.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyActionLabel;

  /// No description provided for @quickAddActivityTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick add activity'**
  String get quickAddActivityTitleLabel;

  /// No description provided for @quickAddActivityDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration (min, optional)'**
  String get quickAddActivityDurationLabel;

  /// No description provided for @quickAddActivityEnergyLabelKcal.
  ///
  /// In en, this message translates to:
  /// **'Energy burned (kcal)'**
  String get quickAddActivityEnergyLabelKcal;

  /// No description provided for @quickAddActivityEnergyLabelKj.
  ///
  /// In en, this message translates to:
  /// **'Energy burned (kJ)'**
  String get quickAddActivityEnergyLabelKj;

  /// No description provided for @quickAddActivityAddedSnack.
  ///
  /// In en, this message translates to:
  /// **'Activity added'**
  String get quickAddActivityAddedSnack;

  /// No description provided for @quickAddActivityNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get quickAddActivityNameLabel;

  /// No description provided for @scannerLockOrientationTooltip.
  ///
  /// In en, this message translates to:
  /// **'Lock to portrait'**
  String get scannerLockOrientationTooltip;

  /// No description provided for @scannerUnlockOrientationTooltip.
  ///
  /// In en, this message translates to:
  /// **'Allow rotation'**
  String get scannerUnlockOrientationTooltip;

  /// No description provided for @bulkAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add several items'**
  String get bulkAddTitle;

  /// No description provided for @bulkAddInputHint.
  ///
  /// In en, this message translates to:
  /// **'2 eggs, 100g toast, black coffee'**
  String get bulkAddInputHint;

  /// No description provided for @bulkAddParseLabel.
  ///
  /// In en, this message translates to:
  /// **'Find foods'**
  String get bulkAddParseLabel;

  /// No description provided for @voiceInputStartTooltip.
  ///
  /// In en, this message translates to:
  /// **'Speak your meal'**
  String get voiceInputStartTooltip;

  /// No description provided for @voiceInputStopTooltip.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get voiceInputStopTooltip;

  /// No description provided for @voiceInputLanguageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Dictation language: {language}. Tap to switch.'**
  String voiceInputLanguageTooltip(String language);

  /// No description provided for @voiceInputPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow microphone and speech recognition access to dictate a meal.'**
  String get voiceInputPermissionDenied;

  /// No description provided for @voiceInputUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition is not available on this device.'**
  String get voiceInputUnavailable;

  /// No description provided for @bulkAddSubmitLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Log 1 item} other{Log {count} items}}'**
  String bulkAddSubmitLabel(int count);

  /// No description provided for @bulkAddNoMatchLabel.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t match this item'**
  String get bulkAddNoMatchLabel;

  /// No description provided for @bulkAddUncertainLabel.
  ///
  /// In en, this message translates to:
  /// **'Check this match'**
  String get bulkAddUncertainLabel;

  /// No description provided for @bulkAddSkipLabel.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get bulkAddSkipLabel;

  /// No description provided for @bulkAddIncludeLabel.
  ///
  /// In en, this message translates to:
  /// **'Include'**
  String get bulkAddIncludeLabel;

  /// No description provided for @bulkAddChooseFoodLabel.
  ///
  /// In en, this message translates to:
  /// **'Choose another food'**
  String get bulkAddChooseFoodLabel;

  /// No description provided for @bulkAddNothingToLogLabel.
  ///
  /// In en, this message translates to:
  /// **'Nothing to log yet'**
  String get bulkAddNothingToLogLabel;

  /// No description provided for @bulkAddSearchFailedLabel.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search for these foods'**
  String get bulkAddSearchFailedLabel;

  /// No description provided for @bulkAddCheckAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Check the unit for this amount'**
  String get bulkAddCheckAmountLabel;

  /// No description provided for @bulkAddDefaultAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount not stated'**
  String get bulkAddDefaultAmountLabel;

  /// No description provided for @bulkAddErrorInvalidName.
  ///
  /// In en, this message translates to:
  /// **'Item {number}: not a valid food name'**
  String bulkAddErrorInvalidName(int number);

  /// No description provided for @bulkAddErrorQuantityTooSmall.
  ///
  /// In en, this message translates to:
  /// **'Item {number}: quantity must be greater than 0'**
  String bulkAddErrorQuantityTooSmall(int number);

  /// No description provided for @bulkAddErrorQuantityTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Item {number}: quantity must be {bound} or less'**
  String bulkAddErrorQuantityTooLarge(int number, int bound);

  /// No description provided for @bulkAddRowQuantityInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number with at most two decimals'**
  String get bulkAddRowQuantityInvalid;

  /// No description provided for @bulkAddRowQuantityTooSmall.
  ///
  /// In en, this message translates to:
  /// **'Quantity must be greater than 0'**
  String get bulkAddRowQuantityTooSmall;

  /// No description provided for @bulkAddRowQuantityTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Quantity must be {bound} or less'**
  String bulkAddRowQuantityTooLarge(int bound);

  /// No description provided for @settingsAiAssistLabel.
  ///
  /// In en, this message translates to:
  /// **'AI meal assistance'**
  String get settingsAiAssistLabel;

  /// No description provided for @settingsAiAssistNotConfiguredLabel.
  ///
  /// In en, this message translates to:
  /// **'Off — no key saved'**
  String get settingsAiAssistNotConfiguredLabel;

  /// No description provided for @settingsAiAssistOnLabel.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsAiAssistOnLabel;

  /// No description provided for @settingsAiAssistPausedLabel.
  ///
  /// In en, this message translates to:
  /// **'Paused — key saved'**
  String get settingsAiAssistPausedLabel;

  /// No description provided for @settingsAiAssistEnabledLabel.
  ///
  /// In en, this message translates to:
  /// **'Use AI assistance'**
  String get settingsAiAssistEnabledLabel;

  /// No description provided for @aiAssistExperimentalLabel.
  ///
  /// In en, this message translates to:
  /// **'Experimental'**
  String get aiAssistExperimentalLabel;

  /// No description provided for @aiAssistExperimentalNote.
  ///
  /// In en, this message translates to:
  /// **'This feature may change or be removed, and the providers and models offered may change with it.'**
  String get aiAssistExperimentalNote;

  /// No description provided for @aiConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you turn this on'**
  String get aiConsentTitle;

  /// No description provided for @bulkAddModelHintLabel.
  ///
  /// In en, this message translates to:
  /// **'A model can read this for you'**
  String get bulkAddModelHintLabel;

  /// No description provided for @bulkAddModelHintKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'With your own API key'**
  String get bulkAddModelHintKeyLabel;

  /// No description provided for @aiConsentChangeProviderNote.
  ///
  /// In en, this message translates to:
  /// **'You can change provider later. Each provider\'s terms are shown in Settings, and nothing you type or photograph is sent until you use the feature.'**
  String get aiConsentChangeProviderNote;

  /// No description provided for @aiConsentOwnServerCheckNote.
  ///
  /// In en, this message translates to:
  /// **'Saving your server\'s address also asks it which models it offers, and runs one setup check — a fixed example line and a sample photograph of ours, never anything of yours.'**
  String get aiConsentOwnServerCheckNote;

  /// No description provided for @aiConsentAgreeLabel.
  ///
  /// In en, this message translates to:
  /// **'I UNDERSTAND'**
  String get aiConsentAgreeLabel;

  /// No description provided for @aiAssistDisclosureCommon.
  ///
  /// In en, this message translates to:
  /// **'Your diary and your profile are never sent. Nutrition values always come from the food databases, never from the model. The key is stored on this device only: NutriTier never sees it and does not pay for its use.'**
  String get aiAssistDisclosureCommon;

  /// No description provided for @aiAssistDisclosureAnthropic.
  ///
  /// In en, this message translates to:
  /// **'With a key saved, the text you type on the multi-item add screen — and any photo you choose to read there — is sent to Anthropic. Photos are sent for that one request and never saved.'**
  String get aiAssistDisclosureAnthropic;

  /// No description provided for @aiAssistDisclosureOpenRouter.
  ///
  /// In en, this message translates to:
  /// **'With a key saved, the text you type on the multi-item add screen — and any photo you choose to read there — is sent to OpenRouter, which forwards it to the provider serving your chosen model. OpenRouter also forwards an account-level identity to that provider on every request, and this cannot be switched off. It does not keep your content beyond routing the request, except as required for abuse detection, security, billing or legal compliance. The vendor serving your model keeps what it receives under its own policy.'**
  String get aiAssistDisclosureOpenRouter;

  /// No description provided for @aiAssistDisclosureOpenAI.
  ///
  /// In en, this message translates to:
  /// **'With a key saved, the text you type on the multi-item add screen — and any photo you choose to read there — is sent to OpenAI. OpenAI keeps what you send for up to 30 days to monitor for abuse, and longer if the law requires it or it is reasonably necessary to protect its services or a third party from harm.'**
  String get aiAssistDisclosureOpenAI;

  /// No description provided for @aiAssistProviderOwnServerLabel.
  ///
  /// In en, this message translates to:
  /// **'Your own server'**
  String get aiAssistProviderOwnServerLabel;

  /// No description provided for @aiAssistEndpointFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get aiAssistEndpointFieldLabel;

  /// No description provided for @aiAssistModelFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Model name'**
  String get aiAssistModelFieldLabel;

  /// No description provided for @aiAssistDisclosureOwnServerSecure.
  ///
  /// In en, this message translates to:
  /// **'With an address saved, the text you type on the multi-item add screen, and any photo you choose to read there, is sent to {host} — a server you run. No third party receives it, and the project has no relationship with that machine and can promise nothing about what it keeps. The connection is encrypted.'**
  String aiAssistDisclosureOwnServerSecure(String host);

  /// No description provided for @aiAssistDisclosureOwnServerPlaintext.
  ///
  /// In en, this message translates to:
  /// **'With an address saved, the text you type on the multi-item add screen, and any photo you choose to read there, is sent to {host} — a server you run. No third party receives it, and the project has no relationship with that machine and can promise nothing about what it keeps. This address is plain HTTP, so the connection is not encrypted: anything on the network between this phone and that server can read what is sent.'**
  String aiAssistDisclosureOwnServerPlaintext(String host);

  /// No description provided for @aiAssistDisclosureOwnServerGemini.
  ///
  /// In en, this message translates to:
  /// **'With an address saved, the text you type on the multi-item add screen, and any photo you choose to read there, is sent to Google\'s Gemini API at {host}. This is not a server you run: Google receives it, and the project has no relationship with Google. On unpaid Gemini API use, Google may use what you send to improve its products and machine learning, and human reviewers may read it. On paid use, and on all use in the EEA, Switzerland and the UK, Google does not use it to improve its products, but logs it for a limited time to detect misuse.'**
  String aiAssistDisclosureOwnServerGemini(String host);

  /// No description provided for @aiAssistEndpointInvalidLabel.
  ///
  /// In en, this message translates to:
  /// **'Enter an address starting with http:// or https://'**
  String get aiAssistEndpointInvalidLabel;

  /// No description provided for @aiAssistModelRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Name the model this server should use.'**
  String get aiAssistModelRequiredLabel;

  /// No description provided for @aiAssistEndpointPublicPlaintextLabel.
  ///
  /// In en, this message translates to:
  /// **'That address is public and unencrypted, so requests to it are refused. Use https, or a private address.'**
  String get aiAssistEndpointPublicPlaintextLabel;

  /// No description provided for @aiAssistProbeSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Setup check'**
  String get aiAssistProbeSectionLabel;

  /// No description provided for @aiAssistProbeRunningLabel.
  ///
  /// In en, this message translates to:
  /// **'Checking this server. The two checks run one after the other, so allow up to {minutes, plural, one{a minute} other{{minutes} minutes}} — you can close this, and the answer will be here when you come back.'**
  String aiAssistProbeRunningLabel(int minutes);

  /// No description provided for @aiAssistProbeCheckLabel.
  ///
  /// In en, this message translates to:
  /// **'Check this server'**
  String get aiAssistProbeCheckLabel;

  /// No description provided for @aiAssistProbeTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Meal text'**
  String get aiAssistProbeTextLabel;

  /// No description provided for @aiAssistProbePhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get aiAssistProbePhotoLabel;

  /// No description provided for @aiAssistProbePassedLabel.
  ///
  /// In en, this message translates to:
  /// **'Checked — this server answered with items.'**
  String get aiAssistProbePassedLabel;

  /// No description provided for @aiAssistProbeUnknownLabel.
  ///
  /// In en, this message translates to:
  /// **'Not checked yet.'**
  String get aiAssistProbeUnknownLabel;

  /// No description provided for @aiAssistProbeNoAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Checked — no answer came back, so nothing was learned about this server. Try again when it is awake and reachable.'**
  String get aiAssistProbeNoAnswerLabel;

  /// No description provided for @aiAssistProbeTextFailedLabel.
  ///
  /// In en, this message translates to:
  /// **'Checked — this model answered with no items. Typed meals are still read by the offline parser, and you can still try it.'**
  String get aiAssistProbeTextFailedLabel;

  /// No description provided for @aiAssistProbePhotoFailedLabel.
  ///
  /// In en, this message translates to:
  /// **'Checked — this model answered with no items for a photo, so reading a photo is not offered for this server.'**
  String get aiAssistProbePhotoFailedLabel;

  /// No description provided for @aiAssistLoadModelsLabel.
  ///
  /// In en, this message translates to:
  /// **'Load models'**
  String get aiAssistLoadModelsLabel;

  /// No description provided for @aiAssistPickModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Choose a model'**
  String get aiAssistPickModelLabel;

  /// No description provided for @aiAssistModelsUnreachableLabel.
  ///
  /// In en, this message translates to:
  /// **'Could not reach {host}. It may be asleep, on another network, or behind a VPN — type the model name instead.'**
  String aiAssistModelsUnreachableLabel(String host);

  /// No description provided for @aiAssistModelsEmptyLabel.
  ///
  /// In en, this message translates to:
  /// **'{host} answered, and lists no models. Type the model name instead.'**
  String aiAssistModelsEmptyLabel(String host);

  /// No description provided for @aiAssistModelsRejectedLabel.
  ///
  /// In en, this message translates to:
  /// **'{host} answered, but not with a model list. Check the address, or type the model name instead.'**
  String aiAssistModelsRejectedLabel(String host);

  /// No description provided for @aiAssistModelsInsecureLabel.
  ///
  /// In en, this message translates to:
  /// **'Nothing was sent: that address is public and unencrypted. Use https, or type the model name instead.'**
  String get aiAssistModelsInsecureLabel;

  /// No description provided for @aiAssistProviderLabel.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get aiAssistProviderLabel;

  /// No description provided for @aiAssistModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get aiAssistModelLabel;

  /// No description provided for @aiAssistServedByLabel.
  ///
  /// In en, this message translates to:
  /// **'Served by {provider}'**
  String aiAssistServedByLabel(String provider);

  /// No description provided for @aiAssistModelRecommendedLabel.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get aiAssistModelRecommendedLabel;

  /// No description provided for @aiAssistModelCheaperLabel.
  ///
  /// In en, this message translates to:
  /// **'Cheaper, and weaker on poor-quality photos'**
  String get aiAssistModelCheaperLabel;

  /// No description provided for @aiAssistModelMoreItemsLabel.
  ///
  /// In en, this message translates to:
  /// **'Lists more items from a photo'**
  String get aiAssistModelMoreItemsLabel;

  /// No description provided for @aiAssistModelCheapestLabel.
  ///
  /// In en, this message translates to:
  /// **'Cheapest on this list'**
  String get aiAssistModelCheapestLabel;

  /// Note under a model in the AI settings: it costs less than the first (recommended) model. A price fact only, no claim about quality.
  ///
  /// In en, this message translates to:
  /// **'Cheaper than the recommended model'**
  String get aiAssistModelCheaperThanRecommendedLabel;

  /// No description provided for @aiAssistNoKeyForProviderLabel.
  ///
  /// In en, this message translates to:
  /// **'No key saved for this provider.'**
  String get aiAssistNoKeyForProviderLabel;

  /// No description provided for @aiAssistKeyFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'{provider} API key'**
  String aiAssistKeyFieldLabel(String provider);

  /// No description provided for @aiAssistKeySavedLabel.
  ///
  /// In en, this message translates to:
  /// **'Key saved'**
  String get aiAssistKeySavedLabel;

  /// No description provided for @aiAssistRemoveKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Remove key'**
  String get aiAssistRemoveKeyLabel;

  /// No description provided for @bulkAddReadByModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Read by AI — check each row'**
  String get bulkAddReadByModelLabel;

  /// No description provided for @bulkAddModelKeyRejectedLabel.
  ///
  /// In en, this message translates to:
  /// **'AI didn\'t run: your API key was rejected.'**
  String get bulkAddModelKeyRejectedLabel;

  /// No description provided for @bulkAddModelUnsupportedLabel.
  ///
  /// In en, this message translates to:
  /// **'AI didn\'t run: the selected model couldn\'t be used.'**
  String get bulkAddModelUnsupportedLabel;

  /// No description provided for @bulkAddModelNoCreditLabel.
  ///
  /// In en, this message translates to:
  /// **'AI didn\'t run: your provider account is out of credit.'**
  String get bulkAddModelNoCreditLabel;

  /// No description provided for @bulkAddModelInsecureServerLabel.
  ///
  /// In en, this message translates to:
  /// **'AI didn\'t run: that address is public and unencrypted.'**
  String get bulkAddModelInsecureServerLabel;

  /// No description provided for @bulkAddModelTimedOutLabel.
  ///
  /// In en, this message translates to:
  /// **'AI didn\'t run: your server didn\'t answer in time.'**
  String get bulkAddModelTimedOutLabel;

  /// No description provided for @bulkAddWaitElapsedLabel.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your server · {seconds} s'**
  String bulkAddWaitElapsedLabel(int seconds);

  /// No description provided for @bulkAddWaitModelLoadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Your server may be loading its model. The first request after a while can take a minute or two — that is normal.'**
  String get bulkAddWaitModelLoadingLabel;

  /// No description provided for @bulkAddWaitCancelLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get bulkAddWaitCancelLabel;

  /// No description provided for @bulkAddPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Read a photo'**
  String get bulkAddPhotoLabel;

  /// No description provided for @bulkAddPhotoDisclosureCommon.
  ///
  /// In en, this message translates to:
  /// **'NutriTier keeps no copy of its own, and it is never included in your exports.'**
  String get bulkAddPhotoDisclosureCommon;

  /// No description provided for @bulkAddPhotoDisclosureAnthropic.
  ///
  /// In en, this message translates to:
  /// **'The photo is sent to Anthropic to identify the foods in it.'**
  String get bulkAddPhotoDisclosureAnthropic;

  /// No description provided for @bulkAddPhotoDisclosureOpenRouter.
  ///
  /// In en, this message translates to:
  /// **'The photo is sent to OpenRouter, which forwards it to {provider} to identify the foods in it.'**
  String bulkAddPhotoDisclosureOpenRouter(String provider);

  /// No description provided for @bulkAddPhotoDisclosureOpenAI.
  ///
  /// In en, this message translates to:
  /// **'The photo is sent to OpenAI to identify the foods in it. OpenAI keeps it for up to 30 days to monitor for abuse, and longer if the law requires it or it is reasonably necessary to protect its services or a third party from harm.'**
  String get bulkAddPhotoDisclosureOpenAI;

  /// No description provided for @bulkAddPhotoDisclosureOwnServer.
  ///
  /// In en, this message translates to:
  /// **'The photo is sent to {host} to identify the foods in it.'**
  String bulkAddPhotoDisclosureOwnServer(String host);

  /// No description provided for @bulkAddReadFromPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Read from a photo — check every food and amount'**
  String get bulkAddReadFromPhotoLabel;

  /// No description provided for @bulkAddPhotoUnavailableLabel.
  ///
  /// In en, this message translates to:
  /// **'Turn on AI meal assistance in Settings to read photos'**
  String get bulkAddPhotoUnavailableLabel;

  /// No description provided for @bulkAddPhotoKeyRejectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Your API key was rejected. Check it in Settings.'**
  String get bulkAddPhotoKeyRejectedLabel;

  /// No description provided for @bulkAddPhotoCameraFailedLabel.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the camera. Check camera permission and try again.'**
  String get bulkAddPhotoCameraFailedLabel;

  /// No description provided for @bulkAddPhotoFailedLabel.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the photo. Check your connection and try again.'**
  String get bulkAddPhotoFailedLabel;

  /// No description provided for @bulkAddPhotoUnreadableLabel.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t use that image. Try another photo.'**
  String get bulkAddPhotoUnreadableLabel;

  /// No description provided for @bulkAddPhotoUnsupportedLabel.
  ///
  /// In en, this message translates to:
  /// **'That model can\'t read photos. Choose a different one in Settings, or type the items instead.'**
  String get bulkAddPhotoUnsupportedLabel;

  /// No description provided for @bulkAddPhotoNoCreditLabel.
  ///
  /// In en, this message translates to:
  /// **'That request couldn\'t be paid for: your provider account is out of credit. Top up with your provider, or type the items instead.'**
  String get bulkAddPhotoNoCreditLabel;

  /// No description provided for @bulkAddPhotoNoFoodLabel.
  ///
  /// In en, this message translates to:
  /// **'No food found in that photo. Try another photo, or type the items instead.'**
  String get bulkAddPhotoNoFoodLabel;

  /// No description provided for @addMealSnapMealLabel.
  ///
  /// In en, this message translates to:
  /// **'Snap meal'**
  String get addMealSnapMealLabel;

  /// No description provided for @addMealDescribeLabel.
  ///
  /// In en, this message translates to:
  /// **'Describe'**
  String get addMealDescribeLabel;

  /// No description provided for @bulkAddReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review items'**
  String get bulkAddReviewTitle;

  /// No description provided for @bulkAddUpdateMatchesLabel.
  ///
  /// In en, this message translates to:
  /// **'Update matches'**
  String get bulkAddUpdateMatchesLabel;

  /// No description provided for @bulkAddYourPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Your photo'**
  String get bulkAddYourPhotoLabel;

  /// No description provided for @bulkAddRetakeLabel.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get bulkAddRetakeLabel;

  /// No description provided for @addToListLabel.
  ///
  /// In en, this message translates to:
  /// **'Add to list'**
  String get addToListLabel;

  /// No description provided for @bulkAddToListLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add 1 item} other{Add {count} items}}'**
  String bulkAddToListLabel(int count);

  /// No description provided for @logTrayTitle.
  ///
  /// In en, this message translates to:
  /// **'To log · {count}'**
  String logTrayTitle(int count);

  /// No description provided for @logTrayRemoveLabel.
  ///
  /// In en, this message translates to:
  /// **'Remove from list'**
  String get logTrayRemoveLabel;

  /// No description provided for @logTrayAddedLabel.
  ///
  /// In en, this message translates to:
  /// **'Added to list'**
  String get logTrayAddedLabel;

  /// No description provided for @logTrayLogFailedLabel.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t log these items. Try again.'**
  String get logTrayLogFailedLabel;

  /// No description provided for @settingsHealthSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import workouts'**
  String get settingsHealthSyncSubtitle;

  /// No description provided for @healthSyncAutoImportLabel.
  ///
  /// In en, this message translates to:
  /// **'Automatically import workouts from {platform}'**
  String healthSyncAutoImportLabel(String platform);

  /// No description provided for @healthSyncKcalMultiplierLabel.
  ///
  /// In en, this message translates to:
  /// **'Workout calorie credit'**
  String get healthSyncKcalMultiplierLabel;

  /// No description provided for @healthSyncKcalMultiplierSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your body typically compensates for exercise by burning fewer calories the rest of the day. 100% credits every workout calorie toward your daily goal.'**
  String get healthSyncKcalMultiplierSubtitle;

  /// No description provided for @healthSyncKcalMultiplierValueLabel.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String healthSyncKcalMultiplierValueLabel(int percent);

  /// No description provided for @healthSyncSuggestedLabel.
  ///
  /// In en, this message translates to:
  /// **'Suggested for you: {percent}%'**
  String healthSyncSuggestedLabel(int percent);

  /// No description provided for @healthSyncImportNowLabel.
  ///
  /// In en, this message translates to:
  /// **'Import now'**
  String get healthSyncImportNowLabel;

  /// No description provided for @healthSyncLastImportLabel.
  ///
  /// In en, this message translates to:
  /// **'Last import: {time}'**
  String healthSyncLastImportLabel(String time);

  /// No description provided for @healthSyncNeverImportedLabel.
  ///
  /// In en, this message translates to:
  /// **'No workouts imported yet'**
  String get healthSyncNeverImportedLabel;

  /// No description provided for @healthSyncImportedCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No new workouts} one{1 workout imported} other{{count} workouts imported}}'**
  String healthSyncImportedCountLabel(num count);

  /// No description provided for @healthSyncPermissionDeniedLabel.
  ///
  /// In en, this message translates to:
  /// **'{platform} access was not granted. Allow NutriTier to read workouts to import them.'**
  String healthSyncPermissionDeniedLabel(String platform);

  /// No description provided for @healthSyncDisclosureTitle.
  ///
  /// In en, this message translates to:
  /// **'Import workouts from {platform}?'**
  String healthSyncDisclosureTitle(String platform);

  /// No description provided for @healthSyncDisclosureBody.
  ///
  /// In en, this message translates to:
  /// **'NutriTier will read your finished workouts from {platform} — their type, when they happened, how long they lasted and the energy they report.\n\nWorkouts are filed in your diary as activities you can edit or delete, and the energy they report raises that day\'s calorie goal by a share you choose.'**
  String healthSyncDisclosureBody(String platform);

  /// No description provided for @healthSyncDisclosureBodyFatAddendum.
  ///
  /// In en, this message translates to:
  /// **'NutriTier will also read the most recent body fat percentage that {platform} holds. The body fat reading is used to suggest what that share should be.'**
  String healthSyncDisclosureBodyFatAddendum(String platform);

  /// No description provided for @healthSyncDisclosureFooter.
  ///
  /// In en, this message translates to:
  /// **'Nothing is written back to {platform}, and none of it is sent anywhere — it stays on this device.\n\nYou can turn this off at any time, and doing so stops any further reading.'**
  String healthSyncDisclosureFooter(String platform);

  /// No description provided for @healthSyncDisclosureContinueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get healthSyncDisclosureContinueAction;

  /// No description provided for @healthSyncUnavailableLabel.
  ///
  /// In en, this message translates to:
  /// **'Health data is not available on this device. Workout import needs Health Connect on Android or Apple Health on iOS.'**
  String get healthSyncUnavailableLabel;

  /// No description provided for @sourcesEnergyCompensationTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout calorie credit'**
  String get sourcesEnergyCompensationTitle;

  /// No description provided for @sourcesEnergyCompensationDescription.
  ///
  /// In en, this message translates to:
  /// **'Imported workouts are credited with less than the energy your device reports. People compensate for exercise by burning fewer calories through the rest of the day — about 28% on average, and more at a higher body fat percentage. The suggested credit comes from that research and you can override it under Settings → Health sync. The energy itself is reported by the app or device that recorded the workout, not calculated with the app’s MET formula.'**
  String get sourcesEnergyCompensationDescription;

  /// No description provided for @settingsSupportLabel.
  ///
  /// In en, this message translates to:
  /// **'Support NutriTier'**
  String get settingsSupportLabel;

  /// No description provided for @settingsSupportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tip, translate, code, rate'**
  String get settingsSupportSubtitle;

  /// No description provided for @supportHeader.
  ///
  /// In en, this message translates to:
  /// **'NutriTier is free, ad-free and open source, built by volunteers. If it helps you, here are a few ways to help it back.'**
  String get supportHeader;

  /// No description provided for @supportGroupSpreadWord.
  ///
  /// In en, this message translates to:
  /// **'Spread the word'**
  String get supportGroupSpreadWord;

  /// No description provided for @supportGroupSkills.
  ///
  /// In en, this message translates to:
  /// **'Give your skills'**
  String get supportGroupSkills;

  /// No description provided for @supportGroupMoney.
  ///
  /// In en, this message translates to:
  /// **'Give money'**
  String get supportGroupMoney;

  /// No description provided for @supportRateTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate the app'**
  String get supportRateTitle;

  /// No description provided for @supportRateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A rating helps others find NutriTier.'**
  String get supportRateSubtitle;

  /// No description provided for @supportShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share with a friend'**
  String get supportShareTitle;

  /// No description provided for @supportShareSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send a link through any app.'**
  String get supportShareSubtitle;

  /// No description provided for @supportStarTitle.
  ///
  /// In en, this message translates to:
  /// **'Star on GitHub'**
  String get supportStarTitle;

  /// No description provided for @supportStarSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show the project some love where developers look.'**
  String get supportStarSubtitle;

  /// No description provided for @supportTranslateTitle.
  ///
  /// In en, this message translates to:
  /// **'Help translate'**
  String get supportTranslateTitle;

  /// No description provided for @supportTranslateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Translate in your browser on Weblate. No coding needed.'**
  String get supportTranslateSubtitle;

  /// No description provided for @supportReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a bug or idea'**
  String get supportReportTitle;

  /// No description provided for @supportReportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open an issue on GitHub. Others can see and vote on it.'**
  String get supportReportSubtitle;

  /// No description provided for @supportCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Contribute code'**
  String get supportCodeTitle;

  /// No description provided for @supportCodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Flutter and Dart. Start with the contributing guide.'**
  String get supportCodeSubtitle;

  /// No description provided for @supportTipTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave a tip'**
  String get supportTipTitle;

  /// No description provided for @supportTipSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A one-time tip through the store. Unlocks nothing — it just helps.'**
  String get supportTipSubtitle;

  /// No description provided for @supportTipSmall.
  ///
  /// In en, this message translates to:
  /// **'Small tip'**
  String get supportTipSmall;

  /// No description provided for @supportTipMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium tip'**
  String get supportTipMedium;

  /// No description provided for @supportTipLarge.
  ///
  /// In en, this message translates to:
  /// **'Large tip'**
  String get supportTipLarge;

  /// No description provided for @supportTipThanksTitle.
  ///
  /// In en, this message translates to:
  /// **'Thank you!'**
  String get supportTipThanksTitle;

  /// No description provided for @supportTipThanksBody.
  ///
  /// In en, this message translates to:
  /// **'Your {tipName} ({price}) helps keep NutriTier free.'**
  String supportTipThanksBody(String tipName, String price);

  /// No description provided for @supportTipLeft.
  ///
  /// In en, this message translates to:
  /// **'You left a tip — thank you!'**
  String get supportTipLeft;

  /// No description provided for @supportTipLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load tips. Tips work in the App Store and Google Play versions of the app.'**
  String get supportTipLoadFailed;

  /// No description provided for @supportTipPending.
  ///
  /// In en, this message translates to:
  /// **'Your tip is waiting for the payment to go through.'**
  String get supportTipPending;

  /// No description provided for @supportTipFailed.
  ///
  /// In en, this message translates to:
  /// **'The tip didn\'t go through.'**
  String get supportTipFailed;

  /// No description provided for @supportShareLinks.
  ///
  /// In en, this message translates to:
  /// **'App Store: {appStoreUrl}\nGoogle Play: {playStoreUrl}'**
  String supportShareLinks(String appStoreUrl, String playStoreUrl);

  /// Screen reader label of the Diary calendar's left arrow.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get calendarPreviousMonthLabel;

  /// Screen reader label of the Diary calendar's right arrow.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get calendarNextMonthLabel;

  /// Tooltip and screen reader label of the delete button on a recipe ingredient row.
  ///
  /// In en, this message translates to:
  /// **'Remove ingredient'**
  String get removeIngredientLabel;

  /// No description provided for @supplementLabel.
  ///
  /// In en, this message translates to:
  /// **'Supplements'**
  String get supplementLabel;

  /// No description provided for @addFoodLabel.
  ///
  /// In en, this message translates to:
  /// **'Add food'**
  String get addFoodLabel;

  /// No description provided for @addSupplementLabel.
  ///
  /// In en, this message translates to:
  /// **'Add supplement'**
  String get addSupplementLabel;

  /// No description provided for @literUnit.
  ///
  /// In en, this message translates to:
  /// **'L'**
  String get literUnit;

  /// No description provided for @dryResidueLabel.
  ///
  /// In en, this message translates to:
  /// **'dry residue'**
  String get dryResidueLabel;

  /// No description provided for @bicarbonateLabel.
  ///
  /// In en, this message translates to:
  /// **'bicarbonate'**
  String get bicarbonateLabel;

  /// No description provided for @chlorideLabel.
  ///
  /// In en, this message translates to:
  /// **'chloride'**
  String get chlorideLabel;

  /// No description provided for @quickAddMineralsHint.
  ///
  /// In en, this message translates to:
  /// **'Minerals (optional)'**
  String get quickAddMineralsHint;

  /// No description provided for @quickAddPer100Hint.
  ///
  /// In en, this message translates to:
  /// **'Values per 100 g/ml as on the label. Water labels in mg/L: per 100 ml = mg/L / 10.'**
  String get quickAddPer100Hint;

  /// No description provided for @quickAddTotalHint.
  ///
  /// In en, this message translates to:
  /// **'Values are totals for this entry.'**
  String get quickAddTotalHint;

  /// No description provided for @quickAddAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get quickAddAmountLabel;

  /// No description provided for @quickAddBasisTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get quickAddBasisTotalLabel;

  /// No description provided for @quickAddBasisPer100Label.
  ///
  /// In en, this message translates to:
  /// **'Per 100 g/ml'**
  String get quickAddBasisPer100Label;
}

class _SDelegate extends LocalizationsDelegate<S> {
  const _SDelegate();

  @override
  Future<S> load(Locale locale) {
    return SynchronousFuture<S>(lookupS(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'cs',
    'de',
    'en',
    'es',
    'fr',
    'hu',
    'it',
    'nl',
    'pl',
    'ru',
    'sk',
    'sv',
    'tr',
    'uk',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_SDelegate old) => false;
}

S lookupS(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'TW':
            return SZhTw();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return SAr();
    case 'cs':
      return SCs();
    case 'de':
      return SDe();
    case 'en':
      return SEn();
    case 'es':
      return SEs();
    case 'fr':
      return SFr();
    case 'hu':
      return SHu();
    case 'it':
      return SIt();
    case 'nl':
      return SNl();
    case 'pl':
      return SPl();
    case 'ru':
      return SRu();
    case 'sk':
      return SSk();
    case 'sv':
      return SSv();
    case 'tr':
      return STr();
    case 'uk':
      return SUk();
    case 'zh':
      return SZh();
  }

  throw FlutterError(
    'S.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
