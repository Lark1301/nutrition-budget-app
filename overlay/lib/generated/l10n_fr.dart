// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class SFr extends S {
  SFr([String locale = 'fr']) : super(locale);

  @override
  String get activityExample => 'par ex. course à pied, vélo, yoga...';

  @override
  String get activityLabel => 'Activité';

  @override
  String get addItemLabel => 'Ajouter un nouvel élément :';

  @override
  String get addLabel => 'Ajouter';

  @override
  String addToSectionLabel(String section) {
    return 'Add to $section';
  }

  @override
  String get additionalInfoLabelCompendium2011 =>
      'Informations fournies\n par le \nCompendium 2024\n des activités physiques';

  @override
  String get additionalInfoLabelCustom => 'Repas personnalisé';

  @override
  String get additionalInfoLabelFDC =>
      'Plus d\'informations sur\nFoodData Central';

  @override
  String additionalInfoLabelSource(String sourceName) {
    return 'Plus d\'informations sur\n$sourceName';
  }

  @override
  String get foodSourcesAlwaysEnabledLabel => 'Toujours activé';

  @override
  String get foodSourcesHelpText =>
      'Les résultats de recherche proviennent de ces bases de données alimentaires. Open Food Facts alimente la recherche de produits et de codes-barres et est toujours activé.';

  @override
  String get machineTranslatedNameHint => 'Nom traduit automatiquement';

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
      other: 'bouteilles',
      one: 'bouteille',
    );
    return '$_temp0';
  }

  @override
  String measureUnitCan(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'canettes',
      one: 'canette',
    );
    return '$_temp0';
  }

  @override
  String measureUnitCup(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tasses',
      one: 'tasse',
    );
    return '$_temp0';
  }

  @override
  String measureUnitEgg(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'œufs',
      one: 'œuf',
    );
    return '$_temp0';
  }

  @override
  String measureUnitPackage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'paquets',
      one: 'paquet',
    );
    return '$_temp0';
  }

  @override
  String measureUnitPiece(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pièces',
      one: 'pièce',
    );
    return '$_temp0';
  }

  @override
  String measureUnitPortion(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'portions',
      one: 'portion',
    );
    return '$_temp0';
  }

  @override
  String measureUnitServing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'portions',
      one: 'portion',
    );
    return '$_temp0';
  }

  @override
  String measureUnitSlice(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tranches',
      one: 'tranche',
    );
    return '$_temp0';
  }

  @override
  String measureUnitTablespoon(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cuillères à soupe',
      one: 'cuillère à soupe',
    );
    return '$_temp0';
  }

  @override
  String measureUnitTeaspoon(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cuillères à café',
      one: 'cuillère à café',
    );
    return '$_temp0';
  }

  @override
  String get settingsFoodSourcesLabel => 'Bases de données alimentaires';

  @override
  String get settingsFoodSourcesSubtitle =>
      'Choisissez les sources des résultats de recherche alimentaire';

  @override
  String get onboardingOtherOptionsLabel => 'Autres options';

  @override
  String get onboardingOtherOptionsSubtitle =>
      'Personnalisez l\'application — vous pourrez tout modifier plus tard dans les paramètres';

  @override
  String get additionalInfoLabelOFF =>
      'Plus d\'informations sur\nOpen Food Facts';

  @override
  String get additionalInfoLabelRecipe => 'Recette personnalisée';

  @override
  String get additionalInfoLabelUnknown => 'Élément de repas inconnu';

  @override
  String get ageLabel => 'Âge';

  @override
  String get allItemsLabel => 'Tout';

  @override
  String get alphaVersionName => '[Alpha]';

  @override
  String get appDescription =>
      'OpenNutriTracker est un compteur de calories et de nutriments gratuit, open source et respectueux de votre vie privée.';

  @override
  String get appLicenseLabel => 'Licence GPL-3.0';

  @override
  String get appTitle => 'OpenNutriTracker';

  @override
  String appVersionName(String versionNumber) {
    return 'Version $versionNumber';
  }

  @override
  String get barcodeInvalidEan13CheckDigit =>
      'Ce code-barres à 13 chiffres semble erroné : son dernier chiffre ne correspond pas aux autres';

  @override
  String get baseQuantityLabel =>
      'Les valeurs nutritionnelles sont indiquées pour';

  @override
  String get bmiInfo =>
      'L\'indice de masse corporelle (IMC) est un indice permettant de classer le surpoids et l\'obésité chez les adultes. Il est calculé en divisant le poids en kilogrammes par le carré de la taille en mètres (kg/m²).\n\nL\'IMC ne fait pas la différence entre la masse grasse et la masse musculaire et peut être trompeur pour certaines personnes.';

  @override
  String get bmiInfoClassificationSection => 'Classification de l\'OMS';

  @override
  String get bmiInfoFormulaSection => 'Formule';

  @override
  String get bmiInfoScreenTitle => 'Comment votre IMC est calculé';

  @override
  String get bmiLabel => 'IMC';

  @override
  String get breakfastExample => 'par ex. céréales, lait, café...';

  @override
  String get breakfastLabel => 'Petit-déjeuner';

  @override
  String get burnedLabel => 'brûlées';

  @override
  String get buttonNextLabel => 'SUIVANT';

  @override
  String get buttonResetLabel => 'Réinitialiser';

  @override
  String get buttonSaveLabel => 'Enregistrer';

  @override
  String get buttonStartLabel => 'COMMENCER';

  @override
  String get buttonYesLabel => 'OUI';

  @override
  String get calciumLabel => 'calcium';

  @override
  String get calculationsMacronutrientsDistributionLabel =>
      'Répartition des macronutriments';

  @override
  String calculationsMacrosDistribution(
    Object pctCarbs,
    Object pctFats,
    Object pctProteins,
  ) {
    return '$pctCarbs% glucides, $pctFats% lipides, $pctProteins% protéines';
  }

  @override
  String get calculationsRecommendedLabel => '(recommandé)';

  @override
  String get calculationsTDEEIOM2006Label =>
      'Équation de l\'Institute of Medicine (2005)';

  @override
  String get calculationsTDEELabel => 'Équation du TDEE';

  @override
  String calorieWidgetAccessibilityLabel(String consumed, String goal) {
    return '$consumed sur $goal kilocalories';
  }

  @override
  String get calorieWidgetDescription =>
      'Les calories consommées aujourd\'hui et votre objectif.';

  @override
  String calorieWidgetGoalLabel(String goal) {
    return 'sur $goal';
  }

  @override
  String get calorieWidgetOpenAppHint => 'Open the app';

  @override
  String get caloriesProfileAveragedLabel => 'Référence moyenne (par défaut)';

  @override
  String get caloriesProfileEstrogenTypicalLabel =>
      'Référence de type œstrogénique';

  @override
  String get caloriesProfileInfoBody =>
      'Il n\'existe pas de référence publiée pour les besoins caloriques des personnes non binaires. Les équations de référence sont basées sur des échantillons masculins et féminins. Par défaut, nous utilisons la moyenne des deux comme point de départ neutre, sans vous demander de divulguer davantage d\'informations sur votre corps. Le curseur des kcal dans les paramètres permet ensuite d\'ajuster la valeur selon vos besoins. Il s\'agit d\'une estimation de départ, pas d\'une valeur précise.';

  @override
  String get caloriesProfileInfoTitle => 'Référence calorique';

  @override
  String get caloriesProfileTestosteroneTypicalLabel =>
      'Référence de type testostéronique';

  @override
  String get carbohydrateLabel => 'glucides';

  @override
  String get carbsLabel => 'glucides';

  @override
  String get carbsLabelShort => 'c';

  @override
  String get cholesterolLabel => 'cholestérol';

  @override
  String get chooseWeeklyWeightGoalLabel =>
      'Objectif de variation hebdomadaire du poids';

  @override
  String get chooseWeightGoalLabel => 'Choisir un objectif de poids';

  @override
  String get clearOffCacheConfirmContent =>
      'Supprime les résultats de recherche et de scan mis en cache localement depuis Open Food Facts et FDC. Le cache se reconstruit automatiquement au fil de vos recherches et scans. Vos repas personnalisés ne sont pas affectés.';

  @override
  String get clearOffCacheConfirmTitle => 'Effacer les éléments en cache ?';

  @override
  String get clearOffCacheLabel => 'Effacer les éléments en cache';

  @override
  String clearOffCacheSubtitle(int count, String size) {
    return '$count élément(s) · $size';
  }

  @override
  String get cmLabel => 'cm';

  @override
  String get codeCopiedLabel => 'Code copié';

  @override
  String get copyCodeLabel => 'Copier le code';

  @override
  String get copyDialogTitle =>
      'Vers quel type de repas souhaitez-vous copier cet élément ?';

  @override
  String get copyOrDeleteTimeDialogContent =>
      'Avec « Copier à aujourd\'hui », vous pouvez copier ce repas à aujourd\'hui. Avec « Supprimer », vous pouvez supprimer le repas.';

  @override
  String get copyOrDeleteTimeDialogTitle => 'Que souhaitez-vous faire ?';

  @override
  String get createCustomDialogContent =>
      'Voulez-vous créer un repas personnalisé ?';

  @override
  String get createCustomDialogTitle => 'Créer un repas personnalisé ?';

  @override
  String get createRecipeTitle => 'Créer une recette';

  @override
  String get csvImportContributeOffAndroidLink => 'Android';

  @override
  String get csvImportContributeOffIosLink => 'iOS';

  @override
  String get csvImportContributeOffPrefix =>
      'Vous avez un code-barres ? Aidez tout le monde en ajoutant ce produit à Open Food Facts :';

  @override
  String get csvImportErrorLabel =>
      'Impossible de lire le fichier CSV. Vérifiez son format puis réessayez.';

  @override
  String csvImportPartialLabel(int imported, int skipped) {
    return '$imported repas importé(s) ; $skipped ligne(s) ignorée(s) en raison de données invalides.';
  }

  @override
  String csvImportSuccessLabel(int count) {
    return '$count repas importé(s).';
  }

  @override
  String get customActivityDescription =>
      'Saisissez directement les calories brûlées pour un exercice qui n\'est pas dans la liste ou provenant d\'un bracelet connecté';

  @override
  String get customActivityDescriptionKj =>
      'Saisissez directement les kilojoules brûlés pour un exercice qui n\'est pas dans la liste ou provenant d\'un bracelet connecté';

  @override
  String get customActivityKcalHint => 'par ex. 250';

  @override
  String get customActivityKcalLabel => 'Calories brûlées';

  @override
  String get customActivityName => 'Activité personnalisée';

  @override
  String get customActivityNameFieldHint => 'par ex. Trajet vélo du soir';

  @override
  String get customActivityNameFieldLabel => 'Nom (facultatif)';

  @override
  String get customActivityPickFromTemplate =>
      'Choisir parmi les modèles enregistrés';

  @override
  String get customActivitySaveAsTemplate =>
      'Enregistrer comme modèle pour la prochaine fois';

  @override
  String get customActivityTemplatesEmpty =>
      'Vous n\'avez encore enregistré aucun modèle. Cochez « Enregistrer comme modèle pour la prochaine fois » pour mémoriser cette activité personnalisée.';

  @override
  String get customMealBarcodeHint =>
      'Scanner ou saisir un code-barres pour retrouver ce repas plus tard';

  @override
  String get customMealBarcodeInvalid =>
      'Le code-barres doit contenir entre 8 et 14 chiffres';

  @override
  String get customMealBarcodeLabel => 'Code-barres';

  @override
  String get customMealBarcodeScanButton => 'Scanner le code-barres';

  @override
  String get customMealFormAdvanced => 'Avancé';

  @override
  String get customMealFormAdvancedHelp =>
      'Définissez les tailles et les valeurs pour 100 afin d\'obtenir une mise à l\'échelle précise.';

  @override
  String get customMealFormModeLabel => 'Vue formulaire';

  @override
  String get customMealFormSimple => 'Simple';

  @override
  String get customMealFormSimpleHelp =>
      'Saisissez les valeurs totales pour une portion.';

  @override
  String customMealFormSimpleFieldHelper(String unit) {
    return '$unit dans une portion';
  }

  @override
  String get customMealsDeleteConfirmContent =>
      'Toutes les entrées du journal utilisant ce repas seront également supprimées.';

  @override
  String get customMealsDeleteConfirmTitle =>
      'Supprimer le repas personnalisé ?';

  @override
  String get customMealsEmptyLabel => 'Aucun repas personnalisé enregistré.';

  @override
  String get dailyKcalAdjustmentLabel => 'Ajustement quotidien (kcal) :';

  @override
  String get dailyKjAdjustmentLabel => 'Ajustement quotidien (kJ) :';

  @override
  String get dataCollectionLabel =>
      'Envoyer des rapports d\'erreur pour aider à corriger les bugs. Aucune donnée relative à l\'alimentation ou au poids n\'est incluse.';

  @override
  String get deleteAllLabel => 'Tout supprimer';

  @override
  String get settingsDeleteAllDataLabel =>
      'Réinitialiser les données du profil';

  @override
  String get settingsDeleteAllDataSubtitle =>
      'Profil, repas, activités, historique du poids et sessions de jeûne';

  @override
  String get settingsDeleteAllDataConfirmTitle =>
      'Réinitialiser les données du profil ?';

  @override
  String get settingsDeleteAllDataConfirmContent =>
      'This removes your profile, meals, activities, weight history and fasting sessions for the current profile only. It also removes any AI provider key and server address, which are shared by every profile on this device. Shared content (custom meals, recipes, activity templates) and the Open Food Facts and USDA Food Data Central catalogues are not affected. This cannot be undone.';

  @override
  String get policyChangeNoticeTitle =>
      'Nous avons mis à jour la politique de confidentialité';

  @override
  String get policyChangeNoticeBody =>
      'Nothing the app does has changed. What changed is how much of it we tell you.\n\nServices that were always receiving your searches are now named. There is a new section covering health data, for the workout import you can switch on. And we now disclose the approximate location our food-search backend records alongside a request, and keeps for 24 hours.\n\nYour diary stays on your device, as it always has.';

  @override
  String get policyChangeNoticeReadAction => 'Read the policy';

  @override
  String get policyChangeNoticeDismissAction => 'Got it';

  @override
  String get settingsDeleteAllDataConfirmAction => 'Réinitialiser le profil';

  @override
  String get lowKcalWarningTitle =>
      'Cet objectif quotidien est particulièrement bas';

  @override
  String lowKcalWarningBody(int threshold) {
    return 'La plupart des adultes ne devraient pas consommer moins de $threshold kcal par jour pendant une période prolongée sans avis médical. Pensez à consulter un professionnel de santé avant de suivre un objectif aussi faible.';
  }

  @override
  String get lowKcalWarningViewDisclaimer => 'Voir l\'avertissement';

  @override
  String deleteSelectedRecipesConfirmTitle(int count) {
    return 'Supprimer $count recette(s) ?';
  }

  @override
  String get deleteTimeDialogContent =>
      'Voulez-vous supprimer l\'élément sélectionné ?';

  @override
  String get deleteTimeDialogPluralContent =>
      'Voulez-vous supprimer tous les éléments de ce repas ?';

  @override
  String get deleteTimeDialogPluralTitle => 'Supprimer les éléments ?';

  @override
  String get deleteTimeDialogTitle => 'Supprimer l\'élément ?';

  @override
  String get dialogCancelLabel => 'ANNULER';

  @override
  String get dialogCopyLabel => 'Copier à aujourd\'hui';

  @override
  String get dialogDeleteLabel => 'SUPPRIMER';

  @override
  String get dialogOKLabel => 'OK';

  @override
  String get diaryFutureDateWarning => 'Vous modifiez une date future';

  @override
  String get diaryLabel => 'Journal';

  @override
  String diaryMealKcalConsumedOfTarget(String consumed, String target) {
    return '$consumed / $target kcal';
  }

  @override
  String get diaryNutrientPanelDataDisclaimer =>
      'Seuls les nutriments suivis dans les repas enregistrés sont additionnés ici. Si un repas ne contient pas une valeur, il ne contribue pas au total de ce nutriment.';

  @override
  String get diaryNutrientPanelTitle => 'Nutriments du jour';

  @override
  String get driPanelInfoTitle => 'Apports de référence';

  @override
  String get driPanelInfoBody =>
      'Ces valeurs de référence proviennent des Apports Nutritionnels de Référence (DRI) de l\'Institute of Medicine pour les adultes et varient selon l\'âge et le sexe. Elles servent de point de repère, pas d\'objectif : vos besoins personnels peuvent être différents.';

  @override
  String get driPanelInfoLinkLabel =>
      'Source : Institute of Medicine – Dietary Reference Intakes';

  @override
  String driPanelReferenceLabel(String value) {
    return 'réf. $value';
  }

  @override
  String get diarySortByCarbs => 'Glucides (du plus élevé au plus faible)';

  @override
  String get diarySortByFat => 'Lipides (du plus élevé au plus faible)';

  @override
  String get diarySortByKcal => 'Calories (du plus élevé au plus faible)';

  @override
  String get diarySortByLabel => 'Trier par';

  @override
  String get diarySortByProtein => 'Protéines (du plus élevé au plus faible)';

  @override
  String get diarySortByTime => 'Date d\'ajout';

  @override
  String get dinnerExample => 'par ex. soupe, poulet, vin...';

  @override
  String get dinnerLabel => 'Dîner';

  @override
  String get discardChangesConfirmLabel => 'Ignorer';

  @override
  String get discardChangesContent =>
      'Les modifications non enregistrées seront perdues.';

  @override
  String get discardChangesTitle => 'Ignorer les modifications ?';

  @override
  String get disclaimerAcknowledgeLabel => 'I understand';

  @override
  String get disclaimerText =>
      'OpenNutriTracker n\'est pas une application médicale. Toutes les données fournies ne sont pas validées et doivent être utilisées avec prudence. Adoptez un mode de vie sain et consultez un professionnel de santé en cas de problème. L\'utilisation pendant une maladie, une grossesse ou l\'allaitement n\'est pas recommandée. Pour consulter les sources scientifiques utilisées dans les calculs, appuyez sur l\'icône d\'information depuis l\'écran d\'accueil ou le profil.';

  @override
  String get downloadSampleCsvAction => 'Exemples de repas (csv)';

  @override
  String get downloadSampleJsonAction => 'Exemples de repas (json)';

  @override
  String get downloadSampleRecipesCsvAction => 'Exemples de recettes (csv)';

  @override
  String get downloadSampleRecipesJsonAction => 'Exemples de recettes (json)';

  @override
  String get duplicateMealDialogContent =>
      'Cet aliment a déjà été ajouté à ce repas aujourd\'hui. L\'ajouter de nouveau ?';

  @override
  String get duplicateRecipeLabel => 'Doublon';

  @override
  String get duplicateRecipeNameSuffix => '(copie)';

  @override
  String get editItemDialogTitle => 'Modifier l\'élément';

  @override
  String get editMealLabel => 'Modifier le repas';

  @override
  String get editRecipeTitle => 'Modifier la recette';

  @override
  String get energyLabel => 'énergie';

  @override
  String get energyLeftLabel => 'restant';

  @override
  String get energyTooMuchLabel => 'excédent';

  @override
  String get energyUnitKcalLabel => 'Kilocalories (kcal)';

  @override
  String get energyUnitKjLabel => 'Kilojoules (kJ)';

  @override
  String get errorFetchingProductData =>
      'Erreur lors de la récupération des données du produit';

  @override
  String get errorLoadingActivities =>
      'Erreur lors du chargement des activités';

  @override
  String get errorLoadingFavourites => 'Error while loading favourites';

  @override
  String get errorMealSave =>
      'Erreur lors de l\'enregistrement du repas. Les informations saisies sont-elles correctes ?';

  @override
  String get errorOpeningBrowser => 'Erreur lors de l\'ouverture du navigateur';

  @override
  String get errorOpeningEmail =>
      'Erreur lors de l\'ouverture de l\'application de messagerie';

  @override
  String get errorProductNotFound => 'Produit introuvable';

  @override
  String get exportAction => 'Exporter';

  @override
  String get exportImportAppDataLabel =>
      'Exporter / Importer les données de l\'application';

  @override
  String get exportImportCsvRecipesNote =>
      'Le format CSV conserve vos activités, votre journal alimentaire et les jours suivis. Les recettes et les photos jointes sont uniquement exportées en JSON ; choisissez ce format si vous souhaitez les sauvegarder.';

  @override
  String get exportImportDescription =>
      'Vous pouvez exporter les données de l\'application dans un fichier zip et les importer ultérieurement. Cela est utile pour sauvegarder vos données ou les transférer vers un autre appareil.\n\nL\'application n\'utilise aucun service cloud pour stocker vos données.';

  @override
  String get exportImportErrorLabel => 'Erreur d\'exportation / importation';

  @override
  String get exportImportErrorUnreadableLabel =>
      'The selected file could not be read. Choose the .zip backup that OpenNutriTracker exported.';

  @override
  String get exportImportErrorWriteFailedLabel =>
      'The file could not be saved to the chosen location. Try a different folder.';

  @override
  String get exportImportSuccessLabel => 'Exportation / importation réussie';

  @override
  String get fatLabel => 'lipides';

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
  String get fiberLabel => 'fibres';

  @override
  String get flOzUnit => 'fl oz';

  @override
  String get ftLabel => 'pieds';

  @override
  String get inLabel => 'pouces';

  @override
  String get genderFemaleLabel => 'femme';

  @override
  String get genderLabel => 'Sexe';

  @override
  String get genderMaleLabel => 'homme';

  @override
  String get genderNonBinaryLabel => 'non binaire';

  @override
  String get goalGainWeight => 'Prendre du poids';

  @override
  String get goalLabel => 'Objectif';

  @override
  String get goalLoseWeight => 'Perdre du poids';

  @override
  String get goalMaintainWeight => 'Maintenir le poids';

  @override
  String get gramMilliliterUnit => 'g/ml';

  @override
  String get gramUnit => 'g';

  @override
  String get heightLabel => 'Taille';

  @override
  String get homeLabel => 'Accueil';

  @override
  String get homeFirstMealHint =>
      'Appuyez sur + pour enregistrer votre premier repas ou activité';

  @override
  String get homeDemoBannerLabel => 'Vous consultez des données d\'exemple';

  @override
  String get homeDemoBannerAction => 'Configurez votre profil';

  @override
  String get homeDemoBannerConfirmTitle => 'Configurer votre propre profil ?';

  @override
  String get homeDemoBannerConfirmContent =>
      'Les données d\'exemple seront supprimées et vous configurerez votre propre profil. Cette action est irréversible.';

  @override
  String get homeDemoBannerConfirmAction => 'Continuer';

  @override
  String get trendsDailyAverageLabel => 'Moyenne quotidienne';

  @override
  String get trendsLabel => 'Tendances';

  @override
  String get youLabel => 'Vous';

  @override
  String get trendsCaloriesLabel => 'Calories';

  @override
  String get trendsEnergyCompositionLabel => 'Daily energy composition';

  @override
  String get alcoholLabel => 'Alcohol';

  @override
  String get trendsEnergyCompositionNote =>
      'Converted from grams: protein/carbs 4, fat 9, alcohol 7 kcal/g, so totals can differ from recorded energy. Gaps are days with no record, not zero intake.';

  @override
  String get trendsDaysOnTrack => 'jours respectés cette semaine';

  @override
  String get trendsDayStreakLabel => 'jours consécutifs';

  @override
  String get trendsBestStreakLabel => 'meilleur résultat';

  @override
  String get trendsPerWeekSuffix => '/semaine';

  @override
  String get trendsWeeksToGoalLabel => 'semaines jusqu\'à l\'objectif';

  @override
  String get trendsWaterLabel => 'Eau';

  @override
  String get importAction => 'Importer';

  @override
  String get importActivityConfirmContent =>
      'Ces activités seront ajoutées à aujourd\'hui.';

  @override
  String importActivityConfirmTitle(int count) {
    return 'Importer $count activité(s) ?';
  }

  @override
  String get importActivityLabel => 'Importer un entraînement partagé';

  @override
  String get importActivitySuccessLabel => 'Entraînement importé';

  @override
  String get importCustomFoodDataDescription =>
      'Importez vos propres repas à partir d\'un fichier CSV ou en collant du JSON. Téléchargez un exemple pour voir le format attendu et les champs obligatoires.';

  @override
  String get importCustomFoodDataLabel => 'Importer des aliments personnalisés';

  @override
  String importMealConfirmContent(String mealType) {
    return 'Ces éléments seront ajoutés à votre $mealType.';
  }

  @override
  String importMealConfirmTitle(int count) {
    return 'Importer $count élément(s) ?';
  }

  @override
  String get importMealErrorLabel => 'Code QR invalide';

  @override
  String get importMealLabel => 'Importer un repas partagé';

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
  String get importMealSuccessLabel => 'Repas importé';

  @override
  String get importMealsCsvAction => 'Importer des repas (csv)';

  @override
  String get importMealsJsonAction => 'Importer des repas (json)';

  @override
  String importOffFetchFailedLabel(int count) {
    return 'Impossible de récupérer $count élément(s) depuis Open Food Facts.';
  }

  @override
  String importRecipeConfirmContent(int count) {
    return 'Importer cette recette contenant $count ingrédient(s) ?';
  }

  @override
  String get importRecipeErrorLabel =>
      'Impossible d\'analyser le code de la recette';

  @override
  String get importRecipeLabel => 'Importer une recette';

  @override
  String get importRecipeSuccessLabel => 'Recette importée';

  @override
  String get importRecipesCsvAction => 'Importer des recettes (csv)';

  @override
  String get importRecipesJsonAction => 'Importer des recettes (json)';

  @override
  String get inconsistentNutritionWarningBody =>
      'Ces valeurs ne correspondent pas tout à fait : les calories saisies ne correspondent pas à l\'énergie calculée à partir des glucides, des lipides et des protéines ci-dessous. Enregistrer quand même ou vérifier les valeurs ?';

  @override
  String get inconsistentNutritionWarningEdit => 'Vérifier à nouveau';

  @override
  String get inconsistentNutritionWarningSaveAnyway => 'Enregistrer quand même';

  @override
  String get inconsistentNutritionWarningTitle =>
      'Les valeurs ne correspondent pas';

  @override
  String get infoAddedActivityLabel => 'Nouvelle activité ajoutée';

  @override
  String get infoAddedIntakeLabel => 'Nouvel aliment ajouté';

  @override
  String get ironLabel => 'fer';

  @override
  String get itemDeletedSnackbar => 'Élément supprimé';

  @override
  String get itemUpdatedSnackbar => 'Élément mis à jour';

  @override
  String get kcalGoalInfoActivityExplanation =>
      'Les calories brûlées par les activités enregistrées sont ajoutées à votre objectif afin que votre déficit ou surplus prévu reste identique les jours d\'entraînement.';

  @override
  String get kcalGoalInfoActivitySection => 'Étape 4 · Exercice du jour';

  @override
  String get kcalGoalInfoAdjustmentExplanationFlat =>
      'Votre objectif de poids applique un ajustement quotidien fixe : −500 kcal pour perdre du poids, +500 kcal pour en prendre, 0 pour le maintenir.';

  @override
  String get kcalGoalInfoAdjustmentExplanationWeekly =>
      'Votre rythme hebdomadaire détermine l\'ajustement quotidien. 1 kg de graisse corporelle représente environ 7 700 kcal ; chaque kilogramme par semaine modifie donc l\'objectif d\'environ 1 100 kcal par jour.';

  @override
  String get kcalGoalInfoAdjustmentSection =>
      'Étape 2 · Ajustement de l\'objectif de poids';

  @override
  String get kcalGoalInfoAppliedAdjustmentLabel => 'Ajustement appliqué';

  @override
  String get kcalGoalInfoAveragedNote =>
      'Avec la référence moyenne, votre TDEE correspond à la moyenne des résultats des références masculine et féminine.';

  @override
  String get kcalGoalInfoBaseAdjustmentLabel => 'Ajustement de l\'objectif';

  @override
  String get kcalGoalInfoEstimateNote =>
      'Toutes les formules sont des estimations statistiques. Les besoins individuels peuvent varier. Votre objectif constitue un point de départ et ne remplace pas un avis médical.';

  @override
  String get kcalGoalInfoFemaleReferenceLabel => 'Référence féminine';

  @override
  String get kcalGoalInfoInputsSection => 'Vos informations';

  @override
  String get kcalGoalInfoIntro =>
      'Votre objectif calorique quotidien est calculé à partir d\'équations scientifiques publiées en utilisant uniquement les valeurs ci-dessous. Cette page affiche tous les paramètres entrant dans le calcul.';

  @override
  String get kcalGoalInfoLearnMoreLabel => 'Documentation complète du calcul';

  @override
  String get kcalGoalInfoMacroExplanation =>
      'Votre objectif calorique est réparti entre glucides, lipides et protéines selon votre répartition des macronutriments (par défaut : 60 % glucides, 25 % lipides, 15 % protéines, modifiable dans les paramètres). Les objectifs en grammes sont calculés à partir de leur densité énergétique : 4 kcal/g pour les glucides et les protéines, 9 kcal/g pour les lipides.';

  @override
  String get kcalGoalInfoMacroSection => 'Répartition des macronutriments';

  @override
  String get kcalGoalInfoMaleReferenceLabel => 'Référence masculine';

  @override
  String get kcalGoalInfoManualExplanation =>
      'Décalage fixe défini dans les paramètres lorsque vous savez que vos besoins diffèrent de l\'estimation.';

  @override
  String get kcalGoalInfoManualSection => 'Étape 3 · Ajustement manuel';

  @override
  String get kcalGoalInfoPaRowLabel => 'Coefficient d\'activité (PA)';

  @override
  String get kcalGoalInfoPalRowLabel => 'Niveau d\'activité physique (PAL)';

  @override
  String get kcalGoalInfoResultSection => 'Objectif calorique du jour';

  @override
  String get kcalGoalInfoTaperNote =>
      'Comme la réduction progressive vers le poids cible est activée, l\'ajustement diminue à mesure que vous approchez de votre objectif (effet maximal au-delà de 5 kg, maintien à moins de 1 kg).';

  @override
  String get kcalGoalInfoTdeeExplanation =>
      'Votre dépense énergétique quotidienne totale (TDEE), c\'est-à-dire l\'énergie que vous utilisez lors d\'une journée type, est estimée à l\'aide de l\'équation IOM 2005 en fonction de votre âge, poids, taille et niveau d\'activité.';

  @override
  String get kcalGoalInfoTdeeResultLabel => 'Votre TDEE';

  @override
  String get kcalGoalInfoTdeeSection => 'Étape 1 · Énergie de maintien (TDEE)';

  @override
  String get kcalLabel => 'kcal';

  @override
  String get kcalLeftLabel => 'kcal restantes';

  @override
  String get kcalTooMuchLabel => 'excédent de kcal';

  @override
  String get kgLabel => 'kg';

  @override
  String get kjLabel => 'kJ';

  @override
  String get hourShortLabel => 'h';

  @override
  String get minuteShortLabel => 'min';

  @override
  String get lbsLabel => 'lb';

  @override
  String get stLabel => 'st';

  @override
  String get lunchExample => 'par ex. pizza, salade, riz...';

  @override
  String get lunchLabel => 'Déjeuner';

  @override
  String get macroDistributionLabel => 'Répartition des macronutriments :';

  @override
  String get magnesiumLabel => 'magnésium';

  @override
  String get mealBrandsLabel => 'Marques';

  @override
  String get mealCarbsLabel => 'Glucides';

  @override
  String mealDetailCurrentSelectionLabel(String kcal) {
    return '(+$kcal kcal sélection actuelle)';
  }

  @override
  String mealDetailDayTotalLabel(String consumed, String goal) {
    return 'Total de la journée : $consumed / $goal';
  }

  @override
  String get mealEnergyLabel => 'Énergie';

  @override
  String get mealFatLabel => 'Lipides';

  @override
  String get mealImageLabel => 'Ajouter une photo';

  @override
  String get mealImagePickFromGallery => 'Choisir depuis la galerie';

  @override
  String get mealImageRemove => 'Supprimer la photo';

  @override
  String get mealImageReplace => 'Remplacer la photo';

  @override
  String get mealImageTakePhoto => 'Prendre une photo';

  @override
  String get mealKcalLabel => 'kcal';

  @override
  String get mealNameLabel => 'Nom du repas';

  @override
  String get mealNameValidationError =>
      'Le nom du repas doit contenir au moins une lettre';

  @override
  String mealNutrientsPerQtyLabel(String qty, String unit) {
    return 'Pour $qty $unit';
  }

  @override
  String get mealNutrientsTotalLabel => 'Quantité totale';

  @override
  String get mealPatternFiveSmall => 'Cinq petits repas';

  @override
  String get mealPatternMediterranean => 'Méditerranéen';

  @override
  String get mealPatternOmad => 'OMAD';

  @override
  String get mealPatternPresetsLabel => 'Préréglages rapides';

  @override
  String get mealPatternStandard => 'Standard';

  @override
  String get mealPatternTwoMeal => 'Deux repas';

  @override
  String get mealProteinLabel => 'Protéines';

  @override
  String get mealSizeLabel => 'Taille de l\'emballage';

  @override
  String get mealSizeLabelImperial => 'Taille de l\'emballage (oz/fl oz)';

  @override
  String get mealUnitLabel => 'Unité du repas';

  @override
  String get micronutrientsLabel => 'Micronutriments';

  @override
  String get milliliterUnit => 'ml';

  @override
  String get missingProductInfo =>
      'Le produit ne contient pas les informations obligatoires sur les kcal ou les macronutriments';

  @override
  String missingProductInfoFields(String fields) {
    return 'Missing: $fields';
  }

  @override
  String get monounsaturatedFatLabel => 'Graisses mono-insaturées';

  @override
  String get newCustomMealLabel => 'Nouvel aliment personnalisé';

  @override
  String get niacinLabel => 'Niacine (B3)';

  @override
  String get noActivityRecentlyAddedLabel =>
      'Aucune activité ajoutée récemment';

  @override
  String get noMealsRecentlyAddedLabel => 'Aucun repas ajouté récemment';

  @override
  String get noResultsFound => 'Aucun résultat trouvé';

  @override
  String get noResultsSubtitle =>
      'No foods matched that search. Try a different name, scan the barcode, or create your own.';

  @override
  String get noResultsScanBarcode => 'Scan barcode';

  @override
  String get noResultsCreateCustomFood => 'Create custom food';

  @override
  String get noResultsSearchAll => 'Search all';

  @override
  String get partialResultsNotice =>
      'One food source didn\'t respond. Some results might be missing.';

  @override
  String get partialResultsAllSourcesDownNotice =>
      'No online food source responded. Showing your saved foods only.';

  @override
  String get notAvailableLabel => 'N/A';

  @override
  String get nothingAddedLabel => 'Aucun élément ajouté';

  @override
  String get notificationsDailyReminderBody =>
      'N\'oubliez pas d\'enregistrer vos repas aujourd\'hui !';

  @override
  String get notificationsDailyReminderChannelName => 'Rappels quotidiens';

  @override
  String get notificationsDailyReminderChannelDescription =>
      'Rappel quotidien d\'enregistrement des repas';

  @override
  String get notificationsDailyReminderTitle => 'OpenNutriTracker';

  @override
  String get notificationsPermissionDeniedSnack =>
      'Autorisation des notifications refusée.';

  @override
  String get nutrientPanelAllHiddenLabel =>
      'Tous les nutriments sont masqués — activez-en dans Paramètres → Nutriments.';

  @override
  String get nutrientPanelLimitLabel => 'limite';

  @override
  String get nutrientPanelDayLabel => 'Jour';

  @override
  String get nutrientPanelWeekLabel => 'Semaine';

  @override
  String get nutritionInfoLabel => 'Informations nutritionnelles';

  @override
  String get nutritionalStatusNormalWeight => 'Poids normal';

  @override
  String get nutritionalStatusObeseClassI => 'Obésité de classe I';

  @override
  String get nutritionalStatusObeseClassII => 'Obésité de classe II';

  @override
  String get nutritionalStatusObeseClassIII => 'Obésité de classe III';

  @override
  String get nutritionalStatusPreObesity => 'Surpoids';

  @override
  String get nutritionalStatusRiskAverage => 'Moyen';

  @override
  String get nutritionalStatusRiskIncreased => 'Accru';

  @override
  String nutritionalStatusRiskLabel(String riskValue) {
    return 'Risque de comorbidités : $riskValue';
  }

  @override
  String get nutritionalStatusRiskLow =>
      'Faible\n(mais risque accru\nd\'autres problèmes cliniques)';

  @override
  String get nutritionalStatusRiskModerate => 'Modéré';

  @override
  String get nutritionalStatusRiskSevere => 'Sévère';

  @override
  String get nutritionalStatusRiskVerySevere => 'Très sévère';

  @override
  String get nutritionalStatusUnderweight => 'Insuffisance pondérale';

  @override
  String get offDisclaimer =>
      'Le présentoir de données fourni par cette application provient de la base de données Open Food Facts. Aucune garantie n\'est donnée quant à l\'exactitude, l\'exhaustivité ou la fiabilité des informations. Les données sont fournies « en l\'état » et la source d\'origine (Open Food Facts) ne pourra être tenue responsable des dommages résultant de leur utilisation.';

  @override
  String get onboardingActivityQuestionSubtitle =>
      'Quel est votre niveau d\'activité ? (hors séances d\'entraînement)';

  @override
  String get onboardingAdultEquationNotice =>
      'Calorie goals are calculated with adult reference equations. Under 19, check the result with a doctor or dietitian.';

  @override
  String get onboardingBirthdayHint => 'Saisir une date';

  @override
  String get onboardingBirthdayQuestionSubtitle =>
      'Quelle est votre date de naissance ?';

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
  String get onboardingEnterBirthdayLabel => 'Date de naissance';

  @override
  String get onboardingGenderQuestionSubtitle => 'Quel est votre sexe ?';

  @override
  String get onboardingGoalQuestionSubtitle =>
      'Quel est votre objectif de poids actuel ?';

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
  String get onboardingHeightExampleHintCm => 'par ex. 170';

  @override
  String get onboardingHeightExampleHintFt => 'par ex. 5,8';

  @override
  String get onboardingHeightQuestionSubtitle =>
      'Quelle est votre taille actuelle ?';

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
      'Pour commencer, l\'application a besoin de quelques informations vous concernant afin de calculer votre objectif calorique quotidien.\nToutes vos données sont stockées de manière sécurisée sur votre appareil.';

  @override
  String get onboardingIntroSourcesLinkLabel =>
      'Consulter nos sources pour les calculs médicaux';

  @override
  String get onboardingKcalPerDayLabel => 'kcal par jour';

  @override
  String get onboardingKjPerDayLabel => 'kJ par jour';

  @override
  String get onboardingNonBinaryDisclaimer =>
      'Il n\'existe pas de référence publiée pour les besoins caloriques des personnes non binaires. Par défaut, nous utilisons la moyenne des formules masculine et féminine : un point de départ, pas une estimation précise. Vous pouvez l\'ajuster à tout moment dans Paramètres → Calculs.';

  @override
  String get onboardingOverviewLabel => 'Vue d\'ensemble';

  @override
  String get onboardingSaveUserError => 'Saisie incorrecte, veuillez réessayer';

  @override
  String get onboardingTargetWeightHintOptional => 'Facultatif';

  @override
  String get onboardingTargetWeightSubtitle =>
      'Avez-vous un poids cible ? Vous pouvez laisser ce champ vide ou le modifier plus tard dans votre profil.';

  @override
  String get onboardingTryDemoLabel => 'Essayer la démo';

  @override
  String get onboardingTryDemoSubtitle =>
      'Ignorer la configuration et découvrir l\'application avec des données d\'exemple. Vous devez d\'abord accepter la politique de confidentialité.';

  @override
  String get onboardingTryDemoDisclaimer =>
      'Utilise uniquement des données fictives. Les rapports de plantage restent désactivés tant que vous ne les activez pas. Les photos d\'exemple et la recherche d\'aliments peuvent utiliser le réseau.';

  @override
  String get onboardingTryDemoError =>
      'Impossible de configurer la démo. Veuillez réessayer.';

  @override
  String get onboardingWeightExampleHintKg => 'par ex. 60';

  @override
  String get onboardingWeightExampleHintLbs => 'par ex. 132';

  @override
  String get onboardingWeightQuestionSubtitle =>
      'Quel est votre poids actuel ?';

  @override
  String get onboardingFoodUnitsSubtitle =>
      'Comment vous enregistrez vos aliments et boissons';

  @override
  String get onboardingWelcomeLabel => 'Bienvenue dans';

  @override
  String get onboardingWrongHeightLabel => 'Saisissez une taille valide';

  @override
  String get onboardingWrongWeightLabel => 'Saisissez un poids valide';

  @override
  String get onboardingYourGoalLabel => 'Votre objectif calorique :';

  @override
  String get onboardingYourMacrosGoalLabel =>
      'Vos objectifs en macronutriments :';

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
  String get paActiveVideoGames => 'jeux vidéo actifs';

  @override
  String get paActiveVideoGamesDesc =>
      'Wii Sports, Dance Dance Revolution, général';

  @override
  String get paAmericanFootballGeneral => 'football américain';

  @override
  String get paAmericanFootballGeneralDesc => 'touch, flag, général';

  @override
  String get paArcheryGeneral => 'tir à l\'arc';

  @override
  String get paArcheryGeneralDesc => 'hors chasse';

  @override
  String get paAutoRacing => 'course automobile';

  @override
  String get paAutoRacingDesc => 'monoplace';

  @override
  String get paBackpackingGeneral => 'randonnée avec sac à dos';

  @override
  String get paBackpackingGeneralDesc => 'général';

  @override
  String get paBadmintonGeneral => 'badminton';

  @override
  String get paBadmintonGeneralDesc => 'simple et double loisir, général';

  @override
  String get paBasketballGeneral => 'basket-ball';

  @override
  String get paBasketballGeneralDesc => 'général';

  @override
  String get paBicyclingGeneral => 'cyclisme';

  @override
  String get paBicyclingGeneralDesc => 'général';

  @override
  String get paBicyclingMountainGeneral => 'VTT';

  @override
  String get paBicyclingMountainGeneralDesc => 'général';

  @override
  String get paBicyclingStationaryGeneral => 'vélo d\'appartement';

  @override
  String get paBicyclingStationaryGeneralDesc => 'général';

  @override
  String get paBilliardsGeneral => 'billard';

  @override
  String get paBilliardsGeneralDesc => 'général';

  @override
  String get paBowlingGeneral => 'bowling';

  @override
  String get paBowlingGeneralDesc => 'général';

  @override
  String get paBoxingBag => 'boxe';

  @override
  String get paBoxingBagDesc => 'sac de frappe';

  @override
  String get paBoxingGeneral => 'boxe';

  @override
  String get paBoxingGeneralDesc => 'sur le ring, général';

  @override
  String get paBroomball => 'ballon sur glace';

  @override
  String get paBroomballDesc => 'général';

  @override
  String get paCalisthenicsGeneral => 'gymnastique au poids du corps';

  @override
  String get paCalisthenicsGeneralDesc =>
      'effort léger à modéré, général (par ex. exercices pour le dos)';

  @override
  String get paCalisthenicsVigorous => 'calisthenics (vigorous)';

  @override
  String get paCalisthenicsVigorousDesc =>
      'vigorous effort (e.g., pushups, sit-ups, pull-ups, jumping jacks, burpees)';

  @override
  String get paCanoeingGeneral => 'canoë';

  @override
  String get paCanoeingGeneralDesc => 'rame de loisir, général';

  @override
  String get paCatch => 'football ou baseball';

  @override
  String get paCatchDesc => 'jouer à se lancer la balle';

  @override
  String get paCheerleading => 'pom-pom girl';

  @override
  String get paCheerleadingDesc => 'mouvements gymniques en compétition';

  @override
  String get paChildrenGame => 'jeux d\'enfants';

  @override
  String get paChildrenGameDesc =>
      '(par ex. marelle, balle au prisonnier, jeux de cour, billes, jeux d\'arcade), effort modéré';

  @override
  String get paCircuitTraining => 'circuit training';

  @override
  String get paCircuitTrainingDesc =>
      'including kettlebells, some aerobic movement with minimal rest, vigorous intensity';

  @override
  String get paClimbingHillsNoLoadGeneral => 'montée de collines sans charge';

  @override
  String get paClimbingHillsNoLoadGeneralDesc => 'sans charge';

  @override
  String get paCricket => 'cricket';

  @override
  String get paCricketDesc => 'batte, lancer et défense';

  @override
  String get paCroquet => 'croquet';

  @override
  String get paCroquetDesc => 'général';

  @override
  String get paCrossCountrySkiing => 'ski de fond';

  @override
  String get paCrossCountrySkiingDesc => 'général';

  @override
  String get paCurling => 'curling';

  @override
  String get paCurlingDesc => 'général';

  @override
  String get paDancingAerobicGeneral => 'aérobic';

  @override
  String get paDancingAerobicGeneralDesc => 'général';

  @override
  String get paDancingGeneral => 'danse';

  @override
  String get paDancingGeneralDesc =>
      'par ex. disco, danse folklorique, claquettes irlandaises, line dance, polka, country';

  @override
  String get paDartsWall => 'fléchettes';

  @override
  String get paDartsWallDesc => 'murales ou sur pelouse';

  @override
  String get paDivingGeneral => 'plongée';

  @override
  String get paDivingGeneralDesc => 'plongée libre ou sous-marine, général';

  @override
  String get paDivingSpringboardPlatform => 'plongeon';

  @override
  String get paDivingSpringboardPlatformDesc => 'tremplin ou plateforme';

  @override
  String get paEllipticalTrainer => 'elliptical trainer';

  @override
  String get paFencing => 'escrime';

  @override
  String get paFencingDesc => 'général';

  @override
  String get paFrisbee => 'frisbee';

  @override
  String get paFrisbeeDesc => 'général';

  @override
  String get paGeneralDesc => 'général';

  @override
  String get paGolfGeneral => 'golf';

  @override
  String get paGolfGeneralDesc => 'général';

  @override
  String get paGymnasticsGeneral => 'gymnastique';

  @override
  String get paGymnasticsGeneralDesc => 'général';

  @override
  String get paHackySack => 'hacky sack';

  @override
  String get paHackySackDesc => 'général';

  @override
  String get paHandballGeneral => 'handball';

  @override
  String get paHandballGeneralDesc => 'général';

  @override
  String get paHangGliding => 'deltaplane';

  @override
  String get paHangGlidingDesc => 'général';

  @override
  String get paHeadingBicycling => 'vélo';

  @override
  String get paHeadingConditionalExercise => 'entraînement';

  @override
  String get paHeadingDancing => 'danse';

  @override
  String get paHeadingRunning => 'course à pied';

  @override
  String get paHeadingSports => 'sports';

  @override
  String get paHeadingWalking => 'marche';

  @override
  String get paHeadingWaterActivities => 'activités aquatiques';

  @override
  String get paHeadingWinterActivities => 'sports d\'hiver';

  @override
  String get paHighIntensityIntervalExercise =>
      'entraînement fractionné à haute intensité';

  @override
  String get paHighIntensityIntervalExerciseDesc => 'effort modéré';

  @override
  String get paHighIntensityIntervalExerciseVigorous =>
      'entraînement fractionné à haute intensité';

  @override
  String get paHighIntensityIntervalExerciseVigorousDesc =>
      'burpees, mountain climbers, squat jumps, Tabata, effort intense';

  @override
  String get paHikingCrossCountry => 'randonnée';

  @override
  String get paHikingCrossCountryDesc => 'cross-country';

  @override
  String get paHockeyField => 'hockey sur gazon';

  @override
  String get paHockeyFieldDesc => 'général';

  @override
  String get paHorseRidingGeneral => 'équitation';

  @override
  String get paHorseRidingGeneralDesc => 'général';

  @override
  String get paIceHockeyGeneral => 'hockey sur glace';

  @override
  String get paIceHockeyGeneralDesc => 'général';

  @override
  String get paIceSkatingGeneral => 'patinage sur glace';

  @override
  String get paIceSkatingGeneralDesc => 'général';

  @override
  String get paJaiAlai => 'jai alai';

  @override
  String get paJaiAlaiDesc => 'général';

  @override
  String get paJoggingGeneral => 'jogging';

  @override
  String get paJoggingGeneralDesc => 'général';

  @override
  String get paJuggling => 'jonglage';

  @override
  String get paJugglingDesc => 'général';

  @override
  String get paKayakingModerate => 'kayak';

  @override
  String get paKayakingModerateDesc => 'effort modéré';

  @override
  String get paKickball => 'kickball';

  @override
  String get paKickballDesc => 'général';

  @override
  String get paLacrosse => 'lacrosse';

  @override
  String get paLacrosseDesc => 'général';

  @override
  String get paLawnBowling => 'boules sur gazon';

  @override
  String get paLawnBowlingDesc => 'pétanque (bocce), extérieur';

  @override
  String get paMartialArtsModerate => 'arts martiaux';

  @override
  String get paMartialArtsModerateDesc =>
      'différents styles, rythme modéré (judo, jiu-jitsu, karaté, kick-boxing, taekwondo, taï-bo, boxe thaï)';

  @override
  String get paMartialArtsSlower => 'arts martiaux';

  @override
  String get paMartialArtsSlowerDesc =>
      'différents styles, rythme lent, débutants, entraînement';

  @override
  String get paMotoCross => 'motocross';

  @override
  String get paMotoCrossDesc => 'sports motorisés tout-terrain, quad, général';

  @override
  String get paMountainClimbing => 'escalade';

  @override
  String get paMountainClimbingDesc => 'escalade sur roche ou montagne';

  @override
  String get paNordicWalking => 'marche nordique';

  @override
  String get paOrienteering => 'course d\'orientation';

  @override
  String get paOrienteeringDesc => 'général';

  @override
  String get paPaddleBoarding => 'paddle';

  @override
  String get paPaddleBoardingDesc => 'debout';

  @override
  String get paPaddleBoat => 'pédalo';

  @override
  String get paPaddleBoatDesc => 'général';

  @override
  String get paPaddleball => 'paddle-ball';

  @override
  String get paPaddleballDesc => 'loisir, général';

  @override
  String get paPickleball => 'pickleball';

  @override
  String get paPilates => 'Pilates';

  @override
  String get paPoloHorse => 'polo';

  @override
  String get paPoloHorseDesc => 'à cheval';

  @override
  String get paRacquetball => 'racquetball';

  @override
  String get paRacquetballDesc => 'général';

  @override
  String get paResistanceTraining => 'musculation';

  @override
  String get paResistanceTrainingDesc =>
      'haltères, machines Nautilus ou universelles';

  @override
  String get paResistanceTrainingVigorous => 'musculation (intensive)';

  @override
  String get paResistanceTrainingVigorousDesc =>
      'effort intense, powerlifting ou culturisme';

  @override
  String get paRodeoSportGeneralModerate => 'rodéo';

  @override
  String get paRodeoSportGeneralModerateDesc => 'général, effort modéré';

  @override
  String get paRollerbladingLight => 'roller en ligne';

  @override
  String get paRollerbladingLightDesc => 'patin à roulettes en ligne';

  @override
  String get paRopeJumpingGeneral => 'corde à sauter';

  @override
  String get paRopeJumpingGeneralDesc =>
      'rythme modéré, 100 à 120 sauts/min, général';

  @override
  String get paRopeSkippingGeneral => 'Saut à la corde';

  @override
  String get paRopeSkippingGeneralDesc => 'général';

  @override
  String get paRowingMachine => 'rowing machine';

  @override
  String get paRugbyCompetitive => 'rugby';

  @override
  String get paRugbyCompetitiveDesc => 'à XV, en équipe, compétition';

  @override
  String get paRugbyNonCompetitive => 'rugby';

  @override
  String get paRugbyNonCompetitiveDesc => 'touch, loisir';

  @override
  String get paRunningGeneral => 'course à pied';

  @override
  String get paRunningGeneralDesc => 'général';

  @override
  String get paSailingGeneral => 'voile';

  @override
  String get paSailingGeneralDesc =>
      'voile sur bateau ou planche, planche à voile, voile sur glace, général';

  @override
  String get paShuffleboard => 'shuffleboard';

  @override
  String get paShuffleboardDesc => 'général';

  @override
  String get paSkateboardingGeneral => 'skateboard';

  @override
  String get paSkateboardingGeneralDesc => 'général, effort modéré';

  @override
  String get paSkatingRoller => 'patin à roulettes';

  @override
  String get paSkatingRollerDesc => 'général';

  @override
  String get paSkiingGeneral => 'ski';

  @override
  String get paSkiingGeneralDesc => 'général';

  @override
  String get paSkiingWaterWakeboarding => 'ski nautique';

  @override
  String get paSkiingWaterWakeboardingDesc => 'ski nautique ou wakeboard';

  @override
  String get paSkydiving => 'parachutisme';

  @override
  String get paSkydivingDesc => 'parachutisme, base jump, saut à l\'élastique';

  @override
  String get paSnorkeling => 'plongée avec tuba';

  @override
  String get paSnorkelingDesc => 'général';

  @override
  String get paSnowShovingModerate => 'déneigement';

  @override
  String get paSnowShovingModerateDesc => 'à la pelle, effort modéré';

  @override
  String get paSnowshoeing => 'raquettes à neige';

  @override
  String get paSoccerGeneral => 'football (soccer)';

  @override
  String get paSoccerGeneralDesc => 'loisir, général';

  @override
  String get paSoftballBaseballGeneral => 'softball / baseball';

  @override
  String get paSoftballBaseballGeneralDesc => 'balle rapide ou lente, général';

  @override
  String get paSquashGeneral => 'squash';

  @override
  String get paSquashGeneralDesc => 'général';

  @override
  String get paStairTreadmillErgometer => 'stair-treadmill ergometer';

  @override
  String get paStretching => 'étirements';

  @override
  String get paStretchingDesc => 'légers, général';

  @override
  String get paSurfing => 'surf';

  @override
  String get paSurfingDesc => 'surf ou bodyboard, général';

  @override
  String get paSwimmingGeneral => 'natation';

  @override
  String get paSwimmingGeneralDesc =>
      'faire du surplace, effort modéré, général';

  @override
  String get paTableTennisGeneral => 'tennis de table';

  @override
  String get paTableTennisGeneralDesc => 'ping-pong';

  @override
  String get paTaiChiQiGongGeneral => 'tai-chi, qi gong';

  @override
  String get paTaiChiQiGongGeneralDesc => 'général';

  @override
  String get paTennisGeneral => 'tennis';

  @override
  String get paTennisGeneralDesc => 'général';

  @override
  String get paTrackField1 => 'track and field (throws)';

  @override
  String get paTrackField1Desc => '(par ex. lancer du poids, disque, marteau)';

  @override
  String get paTrackField2 => 'track and field (jumps and javelin)';

  @override
  String get paTrackField2Desc =>
      '(par ex. saut en hauteur, saut en longueur, triple saut, javelot, saut à la perche)';

  @override
  String get paTrackField3 => 'track and field (hurdles)';

  @override
  String get paTrackField3Desc => '(par ex. steeple, haies)';

  @override
  String get paTrampolineLight => 'trampoline';

  @override
  String get paTrampolineLightDesc => 'loisir';

  @override
  String get paTreadmillRunning => 'course sur tapis roulant';

  @override
  String get paTreadmillRunningDesc => 'sur tapis roulant, général';

  @override
  String get paUnicyclingGeneral => 'monocycle';

  @override
  String get paUnicyclingGeneralDesc => 'général';

  @override
  String get paVolleyballGeneral => 'volley-ball';

  @override
  String get paVolleyballGeneralDesc =>
      'loisir, équipe de 6 à 9 joueurs, général';

  @override
  String get paWalkingForPleasure => 'marche';

  @override
  String get paWalkingForPleasureDesc => 'de loisir';

  @override
  String get paWalkingTheDog => 'promenade du chien';

  @override
  String get paWalkingTheDogDesc => 'général';

  @override
  String get paWallyball => 'wallyball';

  @override
  String get paWallyballDesc => 'général';

  @override
  String get paWaterAerobics => 'aquagym';

  @override
  String get paWaterAerobicsDesc => 'gymnastique aquatique, aquagym';

  @override
  String get paWaterPolo => 'water-polo';

  @override
  String get paWaterPoloDesc => 'général';

  @override
  String get paWaterVolleyball => 'volley-ball aquatique';

  @override
  String get paWaterVolleyballDesc => 'général';

  @override
  String get paWateraerobicsCalisthenics => 'aquagym';

  @override
  String get paWateraerobicsCalisthenicsDesc =>
      'gymnastique aquatique, aquagym';

  @override
  String get paWrestling => 'lutte';

  @override
  String get paWrestlingDesc => 'général';

  @override
  String get paYoga => 'yoga';

  @override
  String get paYogaDesc => 'general, hatha';

  @override
  String get palActiveDescriptionLabel =>
      'Principalement debout ou en marche au travail et actif pendant le temps libre';

  @override
  String get palActiveLabel => 'Actif';

  @override
  String get palLowActiveDescriptionLabel =>
      'par ex. assis ou debout au travail et activité légère pendant le temps libre';

  @override
  String get palLowLActiveLabel => 'Faiblement actif';

  @override
  String get palSedentaryDescriptionLabel =>
      'par ex. travail de bureau et temps libre principalement assis';

  @override
  String get palSedentaryLabel => 'Sédentaire';

  @override
  String get palVeryActiveDescriptionLabel =>
      'Principalement en marche, course ou port de charges au travail et actif pendant le temps libre';

  @override
  String get palVeryActiveLabel => 'Très actif';

  @override
  String get pasteCodeHint => 'Collez ici le code de partage du repas';

  @override
  String get pasteCodeLabel => 'Coller le code';

  @override
  String get per100gmlLabel => 'Pour 100 g/ml';

  @override
  String get perServingLabel => 'Par portion';

  @override
  String get phosphorusLabel => 'phosphore';

  @override
  String get polyunsaturatedFatLabel => 'graisses polyinsaturées';

  @override
  String get potassiumLabel => 'potassium';

  @override
  String get privacyPolicyLabel => 'Politique de confidentialité';

  @override
  String get profileLabel => 'Profil';

  @override
  String get profileTargetWeightClearAction => 'Effacer';

  @override
  String get profileTargetWeightLabel => 'Poids cible';

  @override
  String get profileTargetWeightNotSetLabel => 'Non défini';

  @override
  String get profileTargetWeightReached => 'Vous avez atteint votre objectif';

  @override
  String profileTargetWeightToGo(String value) {
    return '$value avant votre objectif';
  }

  @override
  String get profileWeightHistoryTitle => 'Historique du poids';

  @override
  String get proteinLabel => 'protéines';

  @override
  String get proteinLabelShort => 'p';

  @override
  String get quantityLabel => 'Quantité';

  @override
  String quickAddAddedSnack(String mealType) {
    return 'Ajouté à $mealType';
  }

  @override
  String get quickAddBottomSheetTitle => 'Ajout rapide';

  @override
  String get quickAddCardLabel => 'Ajout rapide';

  @override
  String get quickAddCarbsHint => 'Glucides (g, facultatif)';

  @override
  String get quickAddDefaultName => 'Ajout rapide';

  @override
  String get quickAddEnergyLabelKcal => 'Énergie (kcal)';

  @override
  String get quickAddEnergyLabelKj => 'Énergie (kJ)';

  @override
  String get quickAddFatHint => 'Lipides (g, facultatif)';

  @override
  String get quickAddProteinHint => 'Protéines (g, facultatif)';

  @override
  String get quickAddSubmitLabel => 'Ajouter';

  @override
  String get quickAddTitleHint => 'Titre';

  @override
  String get readLabel =>
      'J\'ai lu et j\'accepte la politique de confidentialité.';

  @override
  String get recentlyAddedLabel => 'Récents';

  @override
  String get recipeAddIngredientLabel => 'Ajouter un ingrédient';

  @override
  String get recipeDeleteConfirmContent =>
      'Les anciennes entrées du journal utilisant cette recette seront conservées.';

  @override
  String get recipeDeleteConfirmTitle => 'Supprimer la recette ?';

  @override
  String get recipeDescriptionLabel => 'Description (facultative)';

  @override
  String get recipeImageLabel => 'Ajouter une photo';

  @override
  String get recipeImagePickFromGallery => 'Choisir depuis la galerie';

  @override
  String get recipeImageRemove => 'Supprimer la photo';

  @override
  String get recipeImageReplace => 'Remplacer la photo';

  @override
  String get recipeImageTakePhoto => 'Prendre une photo';

  @override
  String get recipeIngredientAmountLabel => 'Quantité';

  @override
  String recipeIngredientCountLabel(int count) {
    return '$count ingrédient(s)';
  }

  @override
  String get recipeIngredientUnitLabel => 'Unité';

  @override
  String get recipeIngredientsLabel => 'Ingrédients';

  @override
  String get recipeInvalidTotalWeightLabel =>
      'Le poids total doit être supérieur à zéro';

  @override
  String get recipeLogCtaLabel => 'Enregistrer cette recette';

  @override
  String get recipeNameLabel => 'Nom de la recette';

  @override
  String get recipeNameRequiredLabel => 'La recette doit avoir un nom';

  @override
  String get recipeNeedsIngredientsLabel => 'Ajoutez au moins un ingrédient';

  @override
  String get recipeNoIngredientsLabel => 'Aucun ingrédient pour le moment';

  @override
  String get recipeNutritionPer100Label => 'Pour 100 g';

  @override
  String get recipeNutritionPreviewLabel => 'Valeurs nutritionnelles (total)';

  @override
  String get recipeSaveErrorLabel => 'Impossible d\'enregistrer la recette.';

  @override
  String get recipeSaveForLaterDescription =>
      'Activez cette option pour conserver ce repas dans votre liste enregistrée pour une prochaine fois. Désactivez-la pour un repas ponctuel.';

  @override
  String get recipeSaveForLaterLabel => 'Enregistrer pour la prochaine fois';

  @override
  String get recipeSaveLabel => 'Enregistrer la recette';

  @override
  String get recipeServingsCountHelper =>
      'Permet d\'enregistrer cette recette par portions plutôt qu\'en grammes.';

  @override
  String get recipeServingsCountLabel => 'Nombre de portions (facultatif)';

  @override
  String get recipeTagsHelper => 'Étiquettes';

  @override
  String get recipeTagsLabel =>
      'Séparées par des virgules, par ex. « petit-déjeuner, végétalien »';

  @override
  String get recipeTotalWeightCalculatedHelper =>
      'Calculated from ingredients. Liquids approximated as 1 ml ≈ 1 g.';

  @override
  String get recipeTotalWeightManualHelper =>
      'Entered manually, so changing ingredients won\'t change it.';

  @override
  String get recipeTotalWeightLabel => 'Poids total (g)';

  @override
  String get recipeTotalWeightUseIngredientTotalButton =>
      'Use ingredient total';

  @override
  String get recipesEmptyHint =>
      'Créez un repas à partir de plusieurs ingrédients et réutilisez-le comme n\'importe quel autre aliment.';

  @override
  String get recipesEmptyLabel => 'Aucune recette enregistrée';

  @override
  String get recipesFilterAllLabel => 'Toutes';

  @override
  String get recipesLabel => 'Recettes';

  @override
  String get recipesLoadErrorLabel =>
      'Impossible de charger les recettes. Réessayez plus tard.';

  @override
  String get reportErrorDialogText =>
      'Souhaitez-vous signaler cette erreur au développeur ?';

  @override
  String get retryLabel => 'Réessayer';

  @override
  String get saturatedFatLabel => 'graisses saturées';

  @override
  String get scanProductLabel => 'Scanner un produit';

  @override
  String get scannerManualEntryButton => 'Saisir le code manuellement';

  @override
  String get scannerManualEntryCancel => 'Annuler';

  @override
  String get scannerManualEntryDialogTitle => 'Saisir un code-barres';

  @override
  String get scannerManualEntryFieldHint => '8 à 14 chiffres';

  @override
  String get scannerManualEntryInvalid =>
      'Ce code-barres ne semble pas valide. Vérifiez les chiffres et réessayez.';

  @override
  String get scannerManualEntrySubmit => 'Rechercher';

  @override
  String get searchDefaultLabel => 'Veuillez saisir un terme de recherche';

  @override
  String get searchFoodPage => 'Aliments';

  @override
  String get searchLabel => 'Recherche';

  @override
  String get searchProductsPage => 'Produits';

  @override
  String get searchResultsLabel => 'Résultats de recherche';

  @override
  String get selectGenderDialogLabel => 'Sélectionner le sexe';

  @override
  String get selectHeightDialogLabel => 'Sélectionner la taille';

  @override
  String get selectPalCategoryLabel => 'Sélectionner le niveau d\'activité';

  @override
  String get selectWeightDialogLabel => 'Sélectionner le poids';

  @override
  String selectionCountLabel(int count) {
    return '$count sélectionné(s)';
  }

  @override
  String get sendCrashReports => 'Send crash reports';

  @override
  String get servingLabel => 'Portion';

  @override
  String get servingSizeLabelImperial => 'Une portion (oz/fl oz)';

  @override
  String get servingSizeLabelMetric => 'Une portion';

  @override
  String get settingAboutLabel => 'À propos';

  @override
  String get settingFeedbackLabel => 'Commentaires';

  @override
  String get settingsCalciumGoalDescription =>
      'Objectif quotidien de calcium en milligrammes. La valeur de référence par défaut est de 1000 mg.';

  @override
  String get settingsCalciumGoalLabel => 'Objectif de calcium';

  @override
  String get settingsCaloriesTaperDescription =>
      'Réduit progressivement le déficit calorique afin que les derniers kilos soient plus faciles à perdre.';

  @override
  String get settingsCaloriesTaperLabel =>
      'Ajuster l\'objectif calorique à l\'approche du poids cible';

  @override
  String get settingsCustomMealsLabel => 'Repas personnalisés';

  @override
  String get settingsDayStartDescription =>
      'Choisissez l\'heure à laquelle votre journée commence. Les repas et activités enregistrés avant cette heure seront comptabilisés pour la journée précédente — pratique si vous travaillez de nuit ou mangez tard.';

  @override
  String settingsDayStartHourLabel(int hour) {
    return '$hour:00';
  }

  @override
  String get settingsDayStartHoursPickerLabel => 'Heures';

  @override
  String get settingsDayStartLabel => 'La journée commence à';

  @override
  String get settingsDayStartMinutesPickerLabel => 'Minutes';

  @override
  String settingsDayStartTimeLabel(int hour, String minute) {
    return '$hour:$minute';
  }

  @override
  String get settingsDisclaimerLabel => 'Avertissement';

  @override
  String get settingsDistanceLabel => 'Distance';

  @override
  String get settingsEnergyUnitLabel => 'Unité d\'énergie';

  @override
  String get settingsFibreGoalDescription =>
      'Objectif quotidien de fibres en grammes. La valeur de référence par défaut est de 30 g.';

  @override
  String get settingsFibreGoalLabel => 'Objectif de fibres';

  @override
  String get settingsImperialLabel => 'Impérial (lb, ft, oz)';

  @override
  String get settingsKcalAdjustmentLabel => 'Ajustement quotidien (kcal)';

  @override
  String get settingsKjAdjustmentLabel => 'Daily kJ adjustment';

  @override
  String get settingsKcalGoalInfoLabel => 'Comment votre objectif est calculé';

  @override
  String get settingsIronGoalDescription =>
      'Objectif quotidien de fer en milligrammes. La valeur de référence dépend du sexe (8 mg homme, 18 mg femme, 14 mg sinon).';

  @override
  String get settingsIronGoalLabel => 'Objectif de fer';

  @override
  String get settingsCategoryAbout => 'À propos';

  @override
  String get settingsCategoryAppearance => 'Apparence';

  @override
  String get settingsCategoryData => 'Données';

  @override
  String get settingsCategoryDisplay => 'Affichage';

  @override
  String get settingsCategoryGoals => 'Objectifs et nutrition';

  @override
  String get settingsCategoryUnits => 'Unités et énergie';

  @override
  String get settingsLabel => 'Paramètres';

  @override
  String get settingsLanguageLabel => 'Langue';

  @override
  String get settingsMaterialYouTitle => 'Utiliser les couleurs du système';

  @override
  String get settingsMaterialYouSubtitle =>
      'Adapte la couleur d\'accent au fond d\'écran sur Android 12 et versions ultérieures.';

  @override
  String get settingsAccentColourTitle => 'Couleur d\'accent';

  @override
  String get settingsAccentSubtitleMaterialYou => 'Material You';

  @override
  String get settingsAccentSubtitleCustom => 'Personnalisée';

  @override
  String get settingsAccentSubtitleDefault => 'Par défaut';

  @override
  String get settingsAccentPresetsHeader => 'Choisir une couleur';

  @override
  String get settingsAccentCustomColour => 'Couleur personnalisée…';

  @override
  String get settingsAccentCustomSubtitle =>
      'Ouvrir le sélecteur de teinte pour un choix précis';

  @override
  String get settingsAccentHexLabel => 'Code hexadécimal';

  @override
  String get settingsAccentHexInvalid =>
      'Ce code hexadécimal semble invalide — il doit contenir six caractères (0-9 et A-F).';

  @override
  String get settingsAccentHueTitle => 'Couleur d\'accent';

  @override
  String get settingsAccentHueDisabledHint =>
      'Désactivez les couleurs du système pour choisir une couleur d\'accent personnalisée.';

  @override
  String get settingsAccentHueReset => 'Réinitialiser';

  @override
  String get settingsMacroSplitLabel => 'Répartition des macronutriments';

  @override
  String get settingsLicensesLabel => 'Licences';

  @override
  String get settingsMagnesiumGoalDescription =>
      'Objectif quotidien de magnésium en milligrammes. La valeur de référence dépend du sexe (400 mg homme, 310 mg femme, 355 mg sinon).';

  @override
  String get settingsMagnesiumGoalLabel => 'Objectif de magnésium';

  @override
  String get settingsMassLabel => 'Poids';

  @override
  String get settingsMetricLabel => 'Métrique (kg, cm, ml)';

  @override
  String get settingsNotificationsLabel => 'Rappel quotidien';

  @override
  String settingsNotificationsTimeLabel(String time) {
    return 'Heure du rappel : $time';
  }

  @override
  String get settingsNutrientGoalsHint =>
      'Objectifs personnalisés pour chaque nutriment affiché dans le panneau quotidien. Le journal utilise ces objectifs à la place des valeurs de référence par défaut lorsque vous en définissez.';

  @override
  String get settingsNutrientGoalsLabel => 'Objectifs nutritionnels';

  @override
  String get settingsNutrientsHelp =>
      'Choisissez les nutriments visibles dans le panneau quotidien. Les nutriments masqués peuvent être réactivés à tout moment.';

  @override
  String get settingsNutrientsLabel => 'Nutriments';

  @override
  String get settingsNutrientsSubtitle =>
      'Choisissez les nutriments affichés dans le journal';

  @override
  String get settingsPerMealKcalShareBreakfast => 'Petit-déjeuner';

  @override
  String get settingsPerMealKcalShareDescription =>
      'Répartissez votre objectif calorique quotidien entre le petit-déjeuner, le déjeuner, le dîner et les collations. Le total doit être de 100 %.';

  @override
  String get settingsPerMealKcalShareDinner => 'Dîner';

  @override
  String get settingsPerMealKcalShareLabel => 'Répartition des kcal par repas';

  @override
  String get settingsPerMealKcalShareLunch => 'Déjeuner';

  @override
  String get settingsPerMealKcalShareSnack => 'Collation';

  @override
  String get settingsPotassiumGoalDescription =>
      'Objectif quotidien de potassium en milligrammes. La valeur de référence par défaut est de 3500 mg.';

  @override
  String get settingsPotassiumGoalLabel => 'Objectif de potassium';

  @override
  String get settingsPrivacySettings => 'Paramètres de confidentialité';

  @override
  String get settingsDemoPrivacyNote =>
      'Le signalement des plantages n\'est pas disponible lorsque vous consultez les données d\'exemple. Configurez d\'abord votre propre profil.';

  @override
  String get settingsReportErrorLabel => 'Signaler une erreur';

  @override
  String get settingsSaturatedFatGoalDescription =>
      'Limite quotidienne de graisses saturées en grammes. La valeur de référence par défaut est de 20 g.';

  @override
  String get settingsSaturatedFatGoalLabel => 'Objectif de graisses saturées';

  @override
  String get settingsShowActivityTracking => 'Afficher le suivi des activités';

  @override
  String get settingsShowMealMacros => 'Afficher les macronutriments des repas';

  @override
  String get settingsShowMicronutrientsLabel => 'Afficher les micronutriments';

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
      'Limite quotidienne de sodium en milligrammes. La valeur de référence par défaut est de 2300 mg.';

  @override
  String get settingsSodiumGoalLabel => 'Objectif de sodium';

  @override
  String get settingsSourceCodeLabel => 'Code source';

  @override
  String get settingsSourcesLabel => 'Sources et références';

  @override
  String get settingsSugarsGoalDescription =>
      'Limite quotidienne de sucres en grammes. La valeur de référence par défaut est de 50 g.';

  @override
  String get settingsSugarsGoalLabel => 'Objectif de sucres';

  @override
  String get settingsSystemLabel => 'Système';

  @override
  String get settingsThemeDarkLabel => 'Sombre';

  @override
  String get settingsThemeLabel => 'Thème';

  @override
  String get settingsThemeLightLabel => 'Clair';

  @override
  String get settingsThemeSystemDefaultLabel => 'Par défaut du système';

  @override
  String get settingsUnitsLabel => 'Unités';

  @override
  String get settingsFoodUnitsLabel => 'Unités alimentaires';

  @override
  String get settingsHeightUnitsLabel => 'Unités de taille';

  @override
  String get settingsBodyWeightUnitLabel => 'Unité de poids corporel';

  @override
  String get settingsFoodUnitsMetric => 'Métrique (g, kg, ml, l)';

  @override
  String get settingsFoodUnitsImperial => 'Impérial (lb, oz, fl oz)';

  @override
  String get settingsHeightUnitsMetric => 'Métrique (mm, cm, m)';

  @override
  String get settingsHeightUnitsImperial => 'Impérial (ft, in)';

  @override
  String get settingsVitaminB12GoalDescription =>
      'Objectif quotidien de vitamine B12 en microgrammes. La valeur de référence par défaut est de 2,4 µg.';

  @override
  String get settingsVitaminB12GoalLabel => 'Objectif de vitamine B12';

  @override
  String get settingsVitaminDGoalDescription =>
      'Objectif quotidien de vitamine D en microgrammes. La valeur de référence par défaut est de 15 µg.';

  @override
  String get settingsVitaminDGoalLabel => 'Objectif de vitamine D';

  @override
  String get settingsVolumeLabel => 'Volume';

  @override
  String get shareActivityLabel => 'Partager un entraînement';

  @override
  String get shareCodeErrorLabel =>
      'Couldn\'t share the code. Try again or copy it instead.';

  @override
  String get shareCodeLabel => 'Code de partage';

  @override
  String get shareFoodLabel => 'Share food';

  @override
  String get shareMealLabel => 'Partager un repas';

  @override
  String get shareQrTooLargeLabel =>
      'This code is too large for a QR image. Copy or share the code as text instead.';

  @override
  String get shareQrUnavailableLabel =>
      'Couldn\'t create a QR image. Copy or share the code as text instead.';

  @override
  String get shareRecipeLabel => 'Partager une recette';

  @override
  String get snackExample => 'par ex. pomme, glace, chocolat...';

  @override
  String get snackLabel => 'Collation';

  @override
  String get sodiumLabel => 'sodium';

  @override
  String get sourcesActivityDescription =>
      'Les calories brûlées lors d\'une activité sont estimées selon la formule : MET × poids corporel (kg) × durée (heures), en utilisant les valeurs du Compendium des activités physiques pour adultes.';

  @override
  String get sourcesActivityTitle => 'Calories des activités (valeurs MET)';

  @override
  String get sourcesBmiDescription =>
      'L\'IMC est calculé en divisant le poids (kg) par la taille au carré (m²). Les catégories de santé (insuffisance pondérale, poids normal, surpoids, obésité classes I à III) suivent la classification de l\'Organisation mondiale de la Santé.';

  @override
  String get sourcesBmiTitle => 'Indice de masse corporelle (IMC)';

  @override
  String get sourcesEnergyDescription =>
      'Les objectifs caloriques quotidiens, le métabolisme de base et les coefficients d\'activité physique utilisent les équations de l\'Institute of Medicine. Source : Institute of Medicine (2005), Dietary Reference Intakes for Energy, Carbohydrate, Fiber, Fat, Fatty Acids, Cholesterol, Protein, and Amino Acids, chapitre 5 et tableau 5-5.';

  @override
  String get sourcesEnergyTitle =>
      'Besoins énergétiques (TDEE, BMR et niveau d\'activité)';

  @override
  String get sourcesIconTooltip => 'Voir les sources';

  @override
  String get sourcesMacrosDescription =>
      'La répartition par défaut de 60 % de glucides, 25 % de lipides et 15 % de protéines respecte les plages d\'apports recommandées par l\'OMS. Vous pouvez la modifier dans Paramètres → Calculs. Source : WHO Technical Report Series 916 (2003), Diet, Nutrition and the Prevention of Chronic Diseases.';

  @override
  String get sourcesMacrosTitle => 'Répartition des macronutriments';

  @override
  String get sourcesNonBinaryDescription =>
      'Les recherches sur la dépense énergétique utilisent historiquement une distinction binaire des sexes ; il n\'existe donc pas de formule TDEE validée pour les personnes non binaires. OpenNutriTracker vous permet de choisir entre une référence moyenne, une référence de type œstrogénique ou une référence de type testostéronique dans Paramètres → Calculs. Si une estimation très précise est importante pour votre prise en charge, consultez un professionnel de santé connaissant votre situation hormonale.';

  @override
  String get sourcesNutrientReferenceTitle =>
      'Apports nutritionnels de référence';

  @override
  String get sourcesNutrientReferenceDescription =>
      'Les valeurs de référence quotidiennes affichées dans le panneau des nutriments proviennent du résumé des Dietary Reference Intakes de l\'Institute of Medicine pour les adultes.';

  @override
  String get sourcesNonBinaryTitle =>
      'Estimation calorique pour les personnes non binaires';

  @override
  String get sourcesOpenSourceLabel => 'Voir la source';

  @override
  String get sourcesScreenIntro =>
      'OpenNutriTracker utilise des méthodes reconnues et évaluées par des pairs pour tous les calculs qu\'il affiche. Les références ci-dessous renvoient aux sources originales afin que vous puissiez vérifier chaque valeur.';

  @override
  String get sugarLabel => 'sucre';

  @override
  String get suggestedLabel => 'Suggested';

  @override
  String get suppliedLabel => 'fourni';

  @override
  String get transFatLabel => 'graisses trans';

  @override
  String get unitLabel => 'Unité';

  @override
  String get vitaminALabel => 'vitamine A';

  @override
  String get vitaminB12Label => 'vitamine B12';

  @override
  String get vitaminB6Label => 'vitamine B6';

  @override
  String get vitaminCLabel => 'vitamine C';

  @override
  String get vitaminDLabel => 'vitamine D';

  @override
  String get warningLabel => 'Avertissement';

  @override
  String weeklyWeightGoalKgPerWeek(String rate) {
    return '$rate kg/semaine';
  }

  @override
  String get weeklyWeightGoalLabel => 'Rythme hebdomadaire';

  @override
  String weeklyWeightGoalLbsPerWeek(String rate) {
    return '$rate lb/semaine';
  }

  @override
  String get weeklyWeightGoalNoneLabel => 'Non défini';

  @override
  String get weightHistoryAddEntry => 'Ajouter une entrée';

  @override
  String get weightHistoryChartEmptyState =>
      'Enregistrez au moins deux jours pour afficher votre tendance.';

  @override
  String get weightHistoryDateLabel => 'Date';

  @override
  String get weightHistoryNoEntries =>
      'Aucune mesure de poids pour le moment. Ajoutez-en une pour commencer à suivre votre évolution.';

  @override
  String get weightHistoryNoteLabel => 'Note (facultative)';

  @override
  String get weightHistoryWeightLabel => 'Poids';

  @override
  String get weightLabel => 'Poids';

  @override
  String yearsLabel(int age) {
    return '$age ans';
  }

  @override
  String logWaterAmountLabel(int amount) {
    return 'Ajouter $amount ml';
  }

  @override
  String logWaterAmountLabelFlOz(int amount) {
    return 'Add $amount fl.oz';
  }

  @override
  String get logWaterDialogTitle => 'Enregistrer une consommation d\'eau';

  @override
  String get logWaterNothingToUndoLabel => 'Rien à annuler';

  @override
  String get logWaterUndoLabel => 'Annuler la dernière action';

  @override
  String get mlLabel => 'ml';

  @override
  String get settingsWaterGoalDescription =>
      'Utilisé par l\'indicateur d\'eau sur l\'écran d\'accueil.';

  @override
  String get settingsWaterGoalLabel => 'Objectif quotidien d\'eau';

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
  String get profileFastingEntry => 'Minuteur de jeûne';

  @override
  String get fastingTitle => 'Minuteur de jeûne';

  @override
  String get fastingSubtitle =>
      'Un minuteur simple pour suivre le temps entre les repas. Pas de séries, pas d\'objectifs, seulement le temps écoulé.';

  @override
  String get fastingWarningTitle => 'Avant de commencer';

  @override
  String get fastingWarningBody =>
      'Le suivi du temps de jeûne peut être utile pour certaines personnes et difficile à vivre pour d\'autres, en particulier pour les personnes ayant des antécédents de troubles du comportement alimentaire. Si c\'est votre cas, prenez soin de vous avant tout. Une aide est disponible auprès de BEAT (Royaume-Uni) et de la NEDA (États-Unis).';

  @override
  String get fastingWarningDecline => 'Ce n\'est pas pour moi';

  @override
  String get fastingWarningAccept => 'Je comprends, activer le minuteur';

  @override
  String get fastingPresetCustom => 'Personnalisé';

  @override
  String get fastingStart => 'Démarrer le minuteur';

  @override
  String get fastingCancel => 'Terminer le jeûne';

  @override
  String get fastingCancelConfirmTitle => 'Terminer le jeûne maintenant ?';

  @override
  String get fastingCancelConfirmBody =>
      'Cette action mettra fin à la session en cours.';

  @override
  String get fastingComplete => 'Session terminée';

  @override
  String get fastingLinkBeat => 'BEAT (Royaume-Uni)';

  @override
  String get fastingLinkNeda => 'NEDA (États-Unis)';

  @override
  String get fastingElapsedLabel => 'Temps écoulé';

  @override
  String fastingRemainingValue(String value) {
    return '$value restant';
  }

  @override
  String fastingTargetValue(String value) {
    return 'Objectif : $value';
  }

  @override
  String get hoursLabel => 'heures';

  @override
  String get dialogCloseLabel => 'Fermer';

  @override
  String get customMealsRowMoreTooltip => 'Plus d\'actions';

  @override
  String get customMealsMergeAction =>
      'Fusionner avec un autre aliment personnalisé';

  @override
  String get customMealsMergePickerTitle =>
      'Choisissez l\'aliment personnalisé avec lequel fusionner';

  @override
  String get customMealsMergeChooseSurvivorTitle => 'Lequel conserver ?';

  @override
  String get customMealsMergeContinueAction => 'Continuer';

  @override
  String get customMealsMergeConfirmTitle =>
      'Fusionner les aliments personnalisés ?';

  @override
  String customMealsMergeConfirmContent(String loser, String winner) {
    return 'Cette opération remplacera toutes les entrées enregistrées avec $loser afin qu\'elles utilisent $winner à la place, puis supprimera $loser de vos aliments personnalisés. Cette action est irréversible.';
  }

  @override
  String get customMealsMergeConfirmAction => 'Fusionner';

  @override
  String customMealsMergeSuccessSnackbarOne(String winner) {
    return 'Fusion effectuée — $winner possède maintenant 1 entrée enregistrée.';
  }

  @override
  String customMealsMergeSuccessSnackbarOther(int count, String winner) {
    return 'Fusion effectuée — $winner possède maintenant $count entrées enregistrées.';
  }

  @override
  String fastingHomeChipBody(String remaining) {
    return 'Jeûne · $remaining restant';
  }

  @override
  String get fastingNotificationChannelName => 'Minuteur de jeûne';

  @override
  String get fastingNotificationChannelDescription =>
      'Notifications ponctuelles lorsqu\'une session de jeûne atteint son objectif.';

  @override
  String get fastingNotificationCompleteTitle => 'Session de jeûne terminée';

  @override
  String get fastingNotificationCompleteBody =>
      'Votre durée cible a été atteinte.';

  @override
  String get profileImageLabel => 'Ajouter une photo';

  @override
  String get profileImageReplace => 'Changer la photo';

  @override
  String get profileImageRemove => 'Supprimer la photo';

  @override
  String get switchProfileLabel => 'Changer de profil';

  @override
  String get addProfileLabel => 'Ajouter un profil';

  @override
  String get manageProfilesLabel => 'Gérer les profils';

  @override
  String get editProfileTitle => 'Modifier le profil';

  @override
  String get profileNameLabel => 'Nom';

  @override
  String get profileNameHint => 'Nom du profil';

  @override
  String get defaultProfileName => 'Profil 1';

  @override
  String get profileActiveLabel => 'Actif';

  @override
  String get deleteProfileConfirmTitle => 'Supprimer le profil ?';

  @override
  String get deleteProfileConfirmContent =>
      'Cette opération supprime définitivement le profil ainsi que toutes ses données et ne peut pas être annulée.';

  @override
  String get copyToProfileLabel => 'Copier vers le profil';

  @override
  String get copiedToProfileSnackbar => 'Repas copié vers le profil';

  @override
  String get copyActionLabel => 'Copier';

  @override
  String get quickAddActivityTitleLabel => 'Ajout rapide d\'une activité';

  @override
  String get quickAddActivityDurationLabel => 'Durée (min, facultatif)';

  @override
  String get quickAddActivityEnergyLabelKcal => 'Énergie dépensée (kcal)';

  @override
  String get quickAddActivityEnergyLabelKj => 'Énergie dépensée (kJ)';

  @override
  String get quickAddActivityAddedSnack => 'Activité ajoutée';

  @override
  String get quickAddActivityNameLabel => 'Nom (facultatif)';

  @override
  String get scannerLockOrientationTooltip => 'Verrouiller en mode portrait';

  @override
  String get scannerUnlockOrientationTooltip => 'Autoriser la rotation';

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
