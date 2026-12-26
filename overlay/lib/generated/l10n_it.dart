// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class SIt extends S {
  SIt([String locale = 'it']) : super(locale);

  @override
  String get activityExample => 'es. corsa, bicicletta, yoga ...';

  @override
  String get activityLabel => 'Attività';

  @override
  String get addItemLabel => 'Aggiungi nuovo alimento:';

  @override
  String get addLabel => 'Aggiungi';

  @override
  String addToSectionLabel(String section) {
    return 'Add to $section';
  }

  @override
  String get additionalInfoLabelCompendium2011 =>
      'Informazioni fornite\ndal\n\'2024 Compendium\ndelle Attività Fisiche\'';

  @override
  String get additionalInfoLabelCustom => 'Alimento personalizzato';

  @override
  String get additionalInfoLabelFDC =>
      'Maggiori informazioni su\nFoodData Central';

  @override
  String additionalInfoLabelSource(String sourceName) {
    return 'Maggiori informazioni su\n$sourceName';
  }

  @override
  String get foodSourcesAlwaysEnabledLabel => 'Sempre attivo';

  @override
  String get foodSourcesHelpText =>
      'I risultati di ricerca provengono da questi database alimentari. Open Food Facts alimenta la ricerca di prodotti e codici a barre ed è sempre attivo.';

  @override
  String get machineTranslatedNameHint => 'Nome tradotto automaticamente';

  @override
  String measureUnitBar(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'barrette',
      one: 'barretta',
    );
    return '$_temp0';
  }

  @override
  String measureUnitBottle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'bottiglie',
      one: 'bottiglia',
    );
    return '$_temp0';
  }

  @override
  String measureUnitCan(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'lattine',
      one: 'lattina',
    );
    return '$_temp0';
  }

  @override
  String measureUnitCup(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tazze',
      one: 'tazza',
    );
    return '$_temp0';
  }

  @override
  String measureUnitEgg(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'uova',
      one: 'uovo',
    );
    return '$_temp0';
  }

  @override
  String measureUnitPackage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'confezioni',
      one: 'confezione',
    );
    return '$_temp0';
  }

  @override
  String measureUnitPiece(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pezzi',
      one: 'pezzo',
    );
    return '$_temp0';
  }

  @override
  String measureUnitPortion(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'porzioni',
      one: 'porzione',
    );
    return '$_temp0';
  }

  @override
  String measureUnitServing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'porzioni',
      one: 'porzione',
    );
    return '$_temp0';
  }

  @override
  String measureUnitSlice(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'fette',
      one: 'fetta',
    );
    return '$_temp0';
  }

  @override
  String measureUnitTablespoon(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cucchiai',
      one: 'cucchiaio',
    );
    return '$_temp0';
  }

  @override
  String measureUnitTeaspoon(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cucchiaini',
      one: 'cucchiaino',
    );
    return '$_temp0';
  }

  @override
  String get settingsFoodSourcesLabel => 'Database alimentari';

  @override
  String get settingsFoodSourcesSubtitle =>
      'Scegli da dove provengono i risultati di ricerca';

  @override
  String get onboardingOtherOptionsLabel => 'Altre opzioni';

  @override
  String get onboardingOtherOptionsSubtitle =>
      'Personalizza l\'app — potrai cambiare tutto in seguito nelle impostazioni';

  @override
  String get additionalInfoLabelOFF =>
      'Maggiori informazioni su\nOpenFoodFacts';

  @override
  String get additionalInfoLabelRecipe => 'Ricetta personalizzata';

  @override
  String get additionalInfoLabelUnknown => 'Alimento sconosciuto';

  @override
  String get ageLabel => 'Età';

  @override
  String get allItemsLabel => 'Tutti';

  @override
  String get alphaVersionName => '[Alpha]';

  @override
  String get appDescription =>
      'OpenNutriTracker è un tracker di calorie e nutrienti gratuito e open-source che rispetta la tua privacy.';

  @override
  String get appLicenseLabel => 'Licenza GPL-3.0';

  @override
  String get appTitle => 'OpenNutriTracker';

  @override
  String appVersionName(String versionNumber) {
    return 'Versione $versionNumber';
  }

  @override
  String get barcodeInvalidEan13CheckDigit =>
      'Questo codice a barre a 13 cifre sembra digitato male, l\'ultima cifra non corrisponde alle altre';

  @override
  String get baseQuantityLabel => 'Valori nutrizionali per';

  @override
  String get bmiInfo =>
      'L\'Indice di Massa Corporea (BMI) è un indice per classificare sovrappeso e obesità negli adulti. È definito come peso in chilogrammi diviso per l\'altezza in metri al quadrato (kg/m²).\n\nIl BMI non differenzia tra massa grassa e muscolare e può essere fuorviante per alcune persone.';

  @override
  String get bmiInfoClassificationSection => 'Classificazione OMS';

  @override
  String get bmiInfoFormulaSection => 'Formula';

  @override
  String get bmiInfoScreenTitle => 'Come viene calcolato il tuo BMI';

  @override
  String get bmiLabel => 'BMI';

  @override
  String get breakfastExample => 'es. cereali, latte, caffè ...';

  @override
  String get breakfastLabel => 'Colazione';

  @override
  String get burnedLabel => 'bruciate';

  @override
  String get buttonNextLabel => 'AVANTI';

  @override
  String get buttonResetLabel => 'Resetta';

  @override
  String get buttonSaveLabel => 'Salva';

  @override
  String get buttonStartLabel => 'INIZIA';

  @override
  String get buttonYesLabel => 'SI';

  @override
  String get calciumLabel => 'calcio';

  @override
  String get calculationsMacronutrientsDistributionLabel =>
      'Distribuzione dei macronutrienti';

  @override
  String calculationsMacrosDistribution(
    Object pctCarbs,
    Object pctFats,
    Object pctProteins,
  ) {
    return '$pctCarbs% carboidrati, $pctFats% grassi, $pctProteins% proteine';
  }

  @override
  String get calculationsRecommendedLabel => '(consigliato)';

  @override
  String get calculationsTDEEIOM2006Label =>
      'Equazione dell\'Istituto di Medicina (2005)';

  @override
  String get calculationsTDEELabel => 'Equazione TDEE';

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
  String get caloriesProfileAveragedLabel => 'Riferimento medio (predefinito)';

  @override
  String get caloriesProfileEstrogenTypicalLabel =>
      'Riferimento di tipo estrogenico';

  @override
  String get caloriesProfileInfoBody =>
      'Non esiste una base calorica pubblicata per persone non binarie — le equazioni di riferimento si basano su campioni maschili e femminili. Per impostazione predefinita usiamo la media delle due, un punto di partenza neutrale che non ti chiede di rivelare nulla in più sul tuo corpo. Il cursore kcal in Impostazioni è sempre disponibile per la regolazione fine; questo è un punto di partenza, non una stima precisa.';

  @override
  String get caloriesProfileInfoTitle => 'Riferimento calorie';

  @override
  String get caloriesProfileTestosteroneTypicalLabel =>
      'Riferimento di tipo testosteronico';

  @override
  String get carbohydrateLabel => 'carboidrati';

  @override
  String get carbsLabel => 'carboidrati';

  @override
  String get carbsLabelShort => 'c';

  @override
  String get cholesterolLabel => 'colesterolo';

  @override
  String get chooseWeeklyWeightGoalLabel => 'Ritmo peso settimanale';

  @override
  String get chooseWeightGoalLabel => 'Scegli obiettivo di peso';

  @override
  String get clearOffCacheConfirmContent =>
      'Rimuove i risultati di ricerca e scansione memorizzati localmente da Open Food Facts e FDC. La cache si ricostruisce automaticamente quando cerchi e scansioni prodotti. I tuoi pasti personalizzati non vengono toccati.';

  @override
  String get clearOffCacheConfirmTitle => 'Svuotare la cache?';

  @override
  String get clearOffCacheLabel => 'Svuota cache';

  @override
  String clearOffCacheSubtitle(int count, String size) {
    return '$count elementi · $size';
  }

  @override
  String get cmLabel => 'cm';

  @override
  String get codeCopiedLabel => 'Codice copiato';

  @override
  String get copyCodeLabel => 'Copia codice';

  @override
  String get copyDialogTitle => 'Quale tipo di pasto vuoi copiare?';

  @override
  String get copyOrDeleteTimeDialogContent =>
      'Con \"Copia a oggi\" puoi duplicare il pasto nella giornata odierna. Con \"Elimina\" puoi rimuovere il pasto.';

  @override
  String get copyOrDeleteTimeDialogTitle => 'Cosa vuoi fare?';

  @override
  String get createCustomDialogContent =>
      'Vuoi creare un alimento personalizzato per il pasto?';

  @override
  String get createCustomDialogTitle => 'Creare un alimento personalizzato?';

  @override
  String get createRecipeTitle => 'Crea ricetta';

  @override
  String get csvImportContributeOffAndroidLink => 'Android';

  @override
  String get csvImportContributeOffIosLink => 'iOS';

  @override
  String get csvImportContributeOffPrefix =>
      'Hai un codice a barre? Contribuisci il prodotto a Open Food Facts:';

  @override
  String get csvImportErrorLabel =>
      'Impossibile leggere il file CSV. Controlla il formato e riprova.';

  @override
  String csvImportPartialLabel(int imported, int skipped) {
    return 'Importati $imported pasti; $skipped righe ignorate per dati non validi.';
  }

  @override
  String csvImportSuccessLabel(int count) {
    return 'Importati $count pasti.';
  }

  @override
  String get customActivityDescription =>
      'Inserisci direttamente le calorie bruciate, per allenamenti non in elenco o letture da un fitness tracker';

  @override
  String get customActivityDescriptionKj =>
      'Inserisci direttamente i kilojoule bruciati, per allenamenti non in elenco o letture da un fitness tracker';

  @override
  String get customActivityKcalHint => 'es. 250';

  @override
  String get customActivityKcalLabel => 'Calorie bruciate';

  @override
  String get customActivityName => 'Attività personalizzata';

  @override
  String get customActivityNameFieldHint => 'es. Tragitto serale in bici';

  @override
  String get customActivityNameFieldLabel => 'Nome (facoltativo)';

  @override
  String get customActivityPickFromTemplate => 'Scegli da modelli salvati';

  @override
  String get customActivitySaveAsTemplate =>
      'Salva come modello per la prossima volta';

  @override
  String get customActivityTemplatesEmpty =>
      'Non hai ancora salvato modelli. Spunta «Salva come modello per la prossima volta» per ricordare un\'attività personalizzata da riutilizzare.';

  @override
  String get customMealBarcodeHint =>
      'Scansiona o digita un codice a barre per richiamare questo pasto in seguito';

  @override
  String get customMealBarcodeInvalid =>
      'Il codice a barre deve avere da 8 a 14 cifre';

  @override
  String get customMealBarcodeLabel => 'Codice a barre';

  @override
  String get customMealBarcodeScanButton => 'Scansiona codice a barre';

  @override
  String get customMealFormAdvanced => 'Avanzato';

  @override
  String get customMealFormAdvancedHelp =>
      'Imposta le dimensioni e i valori per 100 g/ml per un calcolo preciso.';

  @override
  String get customMealFormModeLabel => 'Vista del modulo';

  @override
  String get customMealFormSimple => 'Semplice';

  @override
  String get customMealFormSimpleHelp => 'Inserisci i totali per una porzione.';

  @override
  String customMealFormSimpleFieldHelper(String unit) {
    return '$unit per porzione';
  }

  @override
  String get customMealsDeleteConfirmContent =>
      'Tutte le voci del diario che utilizzano questo pasto verranno rimosse.';

  @override
  String get customMealsDeleteConfirmTitle =>
      'Eliminare il pasto personalizzato?';

  @override
  String get customMealsEmptyLabel => 'Nessun pasto personalizzato salvato.';

  @override
  String get dailyKcalAdjustmentLabel => 'Regolazione kcal giornaliere:';

  @override
  String get dailyKjAdjustmentLabel => 'Regolazione kJ giornalieri:';

  @override
  String get dataCollectionLabel =>
      'Invia segnalazioni di arresto per aiutarci a correggere i bug. Non vengono inclusi diario alimentare o peso.';

  @override
  String get deleteAllLabel => 'Elimina tutto';

  @override
  String get settingsDeleteAllDataLabel => 'Reimposta i dati del profilo';

  @override
  String get settingsDeleteAllDataSubtitle =>
      'Profilo, pasti, attività, cronologia del peso e digiuni';

  @override
  String get settingsDeleteAllDataConfirmTitle =>
      'Reimpostare i dati del profilo?';

  @override
  String get settingsDeleteAllDataConfirmContent =>
      'Questa operazione rimuove il tuo profilo, i pasti, le attività, la cronologia del peso e i digiuni, solo per il profilo corrente. Rimuove anche l\'eventuale chiave API e l\'indirizzo del server delle funzioni IA, condivisi da tutti i profili su questo dispositivo. I contenuti condivisi (pasti personalizzati, ricette, modelli di attività) e i cataloghi Open Food Facts e USDA Food Data Central non vengono modificati. L\'operazione non può essere annullata.';

  @override
  String get policyChangeNoticeTitle =>
      'Abbiamo aggiornato l’informativa sulla privacy';

  @override
  String get policyChangeNoticeBody =>
      'Non è cambiato nulla in ciò che fa l’app. È cambiato quanto te ne diciamo.\n\nI servizi che hanno sempre ricevuto le tue ricerche ora sono indicati per nome. C’è una nuova sezione sui dati sanitari, per l’importazione degli allenamenti che puoi attivare. E ora dichiariamo la posizione approssimativa che il nostro backend di ricerca alimenti registra insieme a una richiesta e conserva per 24 ore.\n\nIl tuo diario resta sul tuo dispositivo, come sempre.';

  @override
  String get policyChangeNoticeReadAction => 'Leggi l’informativa';

  @override
  String get policyChangeNoticeDismissAction => 'Ho capito';

  @override
  String get settingsDeleteAllDataConfirmAction => 'Reimposta profilo';

  @override
  String get lowKcalWarningTitle =>
      'Questo obiettivo giornaliero è piuttosto basso';

  @override
  String lowKcalWarningBody(int threshold) {
    return 'Gli adulti non dovrebbero assumere meno di $threshold kcal al giorno per periodi prolungati senza una guida medica. Valuta di parlare con un professionista sanitario prima di mantenere un obiettivo così basso.';
  }

  @override
  String get lowKcalWarningViewDisclaimer => 'Mostra avviso';

  @override
  String deleteSelectedRecipesConfirmTitle(int count) {
    return 'Eliminare $count ricetta/e?';
  }

  @override
  String get deleteTimeDialogContent =>
      'Vuoi eliminare l\'alimento selezionato?';

  @override
  String get deleteTimeDialogPluralContent =>
      'Vuoi eliminare tutti gli elementi di questo pasto?';

  @override
  String get deleteTimeDialogPluralTitle => 'Eliminare gli elementi?';

  @override
  String get deleteTimeDialogTitle => 'Eliminare l\'alimento?';

  @override
  String get dialogCancelLabel => 'ANNULLA';

  @override
  String get dialogCopyLabel => 'Copia a oggi';

  @override
  String get dialogDeleteLabel => 'ELIMINA';

  @override
  String get dialogOKLabel => 'OK';

  @override
  String get diaryFutureDateWarning => 'Stai modificando una data futura';

  @override
  String get diaryLabel => 'Diario';

  @override
  String diaryMealKcalConsumedOfTarget(String consumed, String target) {
    return '$consumed / $target kcal';
  }

  @override
  String get diaryNutrientPanelDataDisclaimer =>
      'Vengono sommati solo i nutrienti registrati sui pasti che hai inserito. Un pasto senza un valore non contribuisce a quel nutriente — i totali potrebbero quindi essere sottostimati.';

  @override
  String get diaryNutrientPanelTitle => 'Nutrienti di oggi';

  @override
  String get driPanelInfoTitle => 'Apporto di riferimento';

  @override
  String get driPanelInfoBody =>
      'Questi valori di riferimento provengono dai Dietary Reference Intakes dell\'IOM per adulti e variano in base a età e genere. Sono un riferimento, non un obiettivo — le tue esigenze possono essere diverse.';

  @override
  String get driPanelInfoLinkLabel => 'Fonte: IOM Dietary Reference Intakes';

  @override
  String driPanelReferenceLabel(String value) {
    return 'rif. $value';
  }

  @override
  String get diarySortByCarbs => 'Carboidrati (dal più alto al più basso)';

  @override
  String get diarySortByFat => 'Grassi (dal più alto al più basso)';

  @override
  String get diarySortByKcal => 'Calorie (dal più alto al più basso)';

  @override
  String get diarySortByLabel => 'Ordina per';

  @override
  String get diarySortByProtein => 'Proteine (dal più alto al più basso)';

  @override
  String get diarySortByTime => 'Ora di aggiunta';

  @override
  String get dinnerExample => 'es. zuppa, pollo, vino ...';

  @override
  String get dinnerLabel => 'Cena';

  @override
  String get discardChangesConfirmLabel => 'Annulla';

  @override
  String get discardChangesContent =>
      'Le modifiche non salvate andranno perse.';

  @override
  String get discardChangesTitle => 'Annullare le modifiche?';

  @override
  String get disclaimerAcknowledgeLabel => 'Ho capito';

  @override
  String get disclaimerText =>
      'OpenNutriTracker non è un\'applicazione medica. Tutti i dati forniti non sono validati e dovrebbero essere utilizzati con cautela. Mantieni uno stile di vita sano e consulta un professionista se hai problemi. L\'uso durante malattie, gravidanza o allattamento non è raccomandato. Per le fonti sottoposte a peer review di ogni calcolo, tocca l\'icona informativa nella schermata Home o Profilo.';

  @override
  String get downloadSampleCsvAction => 'Pasti di esempio (csv)';

  @override
  String get downloadSampleJsonAction => 'Pasti di esempio (json)';

  @override
  String get downloadSampleRecipesCsvAction => 'Ricette di esempio (csv)';

  @override
  String get downloadSampleRecipesJsonAction => 'Ricette di esempio (json)';

  @override
  String get duplicateMealDialogContent =>
      'Questo alimento è già stato aggiunto a questo pasto oggi. Aggiungerlo di nuovo?';

  @override
  String get duplicateRecipeLabel => 'Duplica';

  @override
  String get duplicateRecipeNameSuffix => '(copia)';

  @override
  String get editItemDialogTitle => 'Modifica alimento';

  @override
  String get editMealLabel => 'Modifica pasto';

  @override
  String get editRecipeTitle => 'Modifica ricetta';

  @override
  String get energyLabel => 'energia';

  @override
  String get energyLeftLabel => 'rimanenti';

  @override
  String get energyTooMuchLabel => 'in eccesso';

  @override
  String get energyUnitKcalLabel => 'Kilocalorie (kcal)';

  @override
  String get energyUnitKjLabel => 'Kilojoule (kJ)';

  @override
  String get errorFetchingProductData =>
      'Errore durante il recupero dei dati del prodotto';

  @override
  String get errorLoadingActivities =>
      'Errore durante il caricamento delle attività';

  @override
  String get errorLoadingFavourites => 'Error while loading favourites';

  @override
  String get errorMealSave =>
      'Errore durante il salvataggio del pasto. Hai inserito informazioni corrette?';

  @override
  String get errorOpeningBrowser => 'Errore durante l\'apertura del browser';

  @override
  String get errorOpeningEmail => 'Errore durante l\'apertura dell\'app email';

  @override
  String get errorProductNotFound => 'Prodotto non trovato';

  @override
  String get exportAction => 'Esporta';

  @override
  String get exportImportAppDataLabel => 'Esporta / Importa dati app';

  @override
  String get exportImportCsvRecipesNote =>
      'Il CSV conserva attività, registro pasti e giorni tracciati. Le ricette e le foto allegate restano solo nel JSON — passa a JSON se vuoi includerle nel backup.';

  @override
  String get exportImportDescription =>
      'Puoi esportare i dati dell\'app in un file zip e importarli successivamente. Utile per backup o trasferimento su un altro dispositivo.\n\nL\'app non utilizza servizi cloud per memorizzare i tuoi dati.';

  @override
  String get exportImportErrorLabel => 'Errore di esportazione / importazione';

  @override
  String get exportImportErrorUnreadableLabel =>
      'Impossibile leggere il file selezionato. Scegli il backup .zip esportato da OpenNutriTracker.';

  @override
  String get exportImportErrorWriteFailedLabel =>
      'Impossibile salvare il file nella posizione scelta. Prova una cartella diversa.';

  @override
  String get exportImportSuccessLabel => 'Esportazione / Importazione riuscita';

  @override
  String get fatLabel => 'grassi';

  @override
  String get fatLabelShort => 'g';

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
  String get fiberLabel => 'fibre';

  @override
  String get flOzUnit => 'fl.oz';

  @override
  String get ftLabel => 'ft';

  @override
  String get inLabel => 'in';

  @override
  String get genderFemaleLabel => 'femmina';

  @override
  String get genderLabel => 'Sesso';

  @override
  String get genderMaleLabel => 'maschio';

  @override
  String get genderNonBinaryLabel => 'non binario';

  @override
  String get goalGainWeight => 'Aumentare peso';

  @override
  String get goalLabel => 'Obiettivo';

  @override
  String get goalLoseWeight => 'Perdere peso';

  @override
  String get goalMaintainWeight => 'Mantenere peso';

  @override
  String get gramMilliliterUnit => 'g/ml';

  @override
  String get gramUnit => 'g';

  @override
  String get heightLabel => 'Altezza';

  @override
  String get homeLabel => 'Home';

  @override
  String get homeFirstMealHint =>
      'Tocca + per registrare il tuo primo pasto o attività';

  @override
  String get homeDemoBannerLabel => 'Stai visualizzando dati di esempio';

  @override
  String get homeDemoBannerAction => 'Configura il tuo profilo';

  @override
  String get homeDemoBannerConfirmTitle => 'Configurare il tuo profilo?';

  @override
  String get homeDemoBannerConfirmContent =>
      'I dati di esempio verranno cancellati e configurerai il tuo profilo. Questa operazione non può essere annullata.';

  @override
  String get homeDemoBannerConfirmAction => 'Continua';

  @override
  String get trendsDailyAverageLabel => 'Media giornaliera';

  @override
  String get trendsLabel => 'Andamento';

  @override
  String get youLabel => 'Tu';

  @override
  String get trendsCaloriesLabel => 'Calorie';

  @override
  String get trendsEnergyCompositionLabel => 'Daily energy composition';

  @override
  String get alcoholLabel => 'Alcohol';

  @override
  String get trendsEnergyCompositionNote =>
      'Converted from grams: protein/carbs 4, fat 9, alcohol 7 kcal/g, so totals can differ from recorded energy. Gaps are days with no record, not zero intake.';

  @override
  String get trendsDaysOnTrack => 'giorni in linea questa settimana';

  @override
  String get trendsDayStreakLabel => 'giorni di fila';

  @override
  String get trendsBestStreakLabel => 'record';

  @override
  String get trendsPerWeekSuffix => '/settimana';

  @override
  String get trendsWeeksToGoalLabel => 'settimane all\'obiettivo';

  @override
  String get trendsWaterLabel => 'Acqua';

  @override
  String get importAction => 'Importa';

  @override
  String get importActivityConfirmContent =>
      'Queste attività verranno aggiunte a oggi.';

  @override
  String importActivityConfirmTitle(int count) {
    return 'Importare $count attività?';
  }

  @override
  String get importActivityLabel => 'Importa allenamento condiviso';

  @override
  String get importActivitySuccessLabel => 'Allenamento importato';

  @override
  String get importCustomFoodDataDescription =>
      'Importa i tuoi pasti da un file CSV o incollando JSON. Scarica un esempio per vedere la forma attesa e i campi obbligatori.';

  @override
  String get importCustomFoodDataLabel =>
      'Importa dati alimentari personalizzati';

  @override
  String importMealConfirmContent(String mealType) {
    return 'Questi elementi verranno aggiunti a $mealType.';
  }

  @override
  String importMealConfirmTitle(int count) {
    return 'Importare $count voci?';
  }

  @override
  String get importMealErrorLabel => 'Codice QR non valido';

  @override
  String get importMealLabel => 'Importa pasto condiviso';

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
  String get importMealSuccessLabel => 'Pasto importato';

  @override
  String get importMealsCsvAction => 'Importa pasti (csv)';

  @override
  String get importMealsJsonAction => 'Importa pasti (json)';

  @override
  String importOffFetchFailedLabel(int count) {
    return '$count elemento/i non è stato possibile recuperare da OpenFoodFacts.';
  }

  @override
  String importRecipeConfirmContent(int count) {
    return 'Importare questa ricetta con $count ingrediente(i)?';
  }

  @override
  String get importRecipeErrorLabel =>
      'Impossibile leggere il codice della ricetta';

  @override
  String get importRecipeLabel => 'Importa ricetta';

  @override
  String get importRecipeSuccessLabel => 'Ricetta importata';

  @override
  String get importRecipesCsvAction => 'Importa ricette (csv)';

  @override
  String get importRecipesJsonAction => 'Importa ricette (json)';

  @override
  String get inconsistentNutritionWarningBody =>
      'Questi valori non sembrano tornare — le calorie inserite non corrispondono all\'energia di carboidrati, grassi e proteine. Salvare comunque o controllare di nuovo?';

  @override
  String get inconsistentNutritionWarningEdit => 'Controlla di nuovo';

  @override
  String get inconsistentNutritionWarningSaveAnyway => 'Salva comunque';

  @override
  String get inconsistentNutritionWarningTitle => 'I numeri non tornano';

  @override
  String get infoAddedActivityLabel => 'Nuova attività aggiunta';

  @override
  String get infoAddedIntakeLabel => 'Nuova assunzione aggiunta';

  @override
  String get ironLabel => 'ferro';

  @override
  String get itemDeletedSnackbar => 'alimento eliminato';

  @override
  String get itemUpdatedSnackbar => 'Alimento aggiornato';

  @override
  String get kcalGoalInfoActivityExplanation =>
      'Le calorie bruciate con le attività registrate si aggiungono all\'obiettivo, così il deficit o surplus pianificato resta uguale nei giorni di allenamento.';

  @override
  String get kcalGoalInfoActivitySection => 'Passo 4 · Attività di oggi';

  @override
  String get kcalGoalInfoAdjustmentExplanationFlat =>
      'Il tuo obiettivo di peso applica una correzione giornaliera fissa: −500 kcal per dimagrire, +500 kcal per aumentare, 0 per mantenere.';

  @override
  String get kcalGoalInfoAdjustmentExplanationWeekly =>
      'Il ritmo settimanale determina la correzione giornaliera. 1 kg di grasso corporeo immagazzina circa 7.700 kcal, quindi ogni kg a settimana sposta l\'obiettivo di circa 1.100 kcal al giorno.';

  @override
  String get kcalGoalInfoAdjustmentSection =>
      'Passo 2 · Correzione per l\'obiettivo di peso';

  @override
  String get kcalGoalInfoAppliedAdjustmentLabel => 'Correzione applicata';

  @override
  String get kcalGoalInfoAveragedNote =>
      'Con il riferimento mediato, il tuo TDEE è il punto medio tra il risultato di riferimento maschile e femminile.';

  @override
  String get kcalGoalInfoBaseAdjustmentLabel => 'Correzione dell\'obiettivo';

  @override
  String get kcalGoalInfoEstimateNote =>
      'Tutte le formule sono stime a livello di popolazione — i bisogni individuali variano. L\'obiettivo è un punto di partenza, non un consiglio medico.';

  @override
  String get kcalGoalInfoFemaleReferenceLabel => 'Riferimento femminile';

  @override
  String get kcalGoalInfoInputsSection => 'I tuoi dati';

  @override
  String get kcalGoalInfoIntro =>
      'Il tuo obiettivo calorico giornaliero viene calcolato con equazioni scientifiche pubblicate usando solo i valori qui sotto. Questa pagina mostra ogni numero che contribuisce all\'obiettivo di oggi.';

  @override
  String get kcalGoalInfoLearnMoreLabel =>
      'Documentazione completa del calcolo';

  @override
  String get kcalGoalInfoMacroExplanation =>
      'Il tuo obiettivo calorico viene suddiviso in carboidrati, grassi e proteine secondo la tua ripartizione dei macro (predefinita: 60 % carboidrati, 25 % grassi, 15 % proteine — modificabile nelle Impostazioni). I grammi derivano dalle densità energetiche: carboidrati e proteine forniscono 4 kcal per grammo, i grassi 9 kcal per grammo.';

  @override
  String get kcalGoalInfoMacroSection => 'Distribuzione dei macronutrienti';

  @override
  String get kcalGoalInfoMaleReferenceLabel => 'Riferimento maschile';

  @override
  String get kcalGoalInfoManualExplanation =>
      'Uno scostamento fisso che imposti tu stesso nelle Impostazioni, per quando sai che il tuo fabbisogno differisce dalla stima.';

  @override
  String get kcalGoalInfoManualSection => 'Passo 3 · Correzione manuale';

  @override
  String get kcalGoalInfoPaRowLabel => 'Coefficiente di attività (PA)';

  @override
  String get kcalGoalInfoPalRowLabel => 'Livello di attività fisica (PAL)';

  @override
  String get kcalGoalInfoResultSection => 'Obiettivo calorico di oggi';

  @override
  String get kcalGoalInfoTaperNote =>
      'Poiché la riduzione graduale verso il peso obiettivo è attiva, la correzione diminuisce man mano che ti avvicini al peso obiettivo (effetto pieno oltre 5 kg, mantenimento entro 1 kg).';

  @override
  String get kcalGoalInfoTdeeExplanation =>
      'Il tuo dispendio energetico giornaliero totale (TDEE) — l\'energia che consumi in una giornata tipica — è stimato con l\'equazione IOM 2005 da età, peso, altezza e livello di attività.';

  @override
  String get kcalGoalInfoTdeeResultLabel => 'Il tuo TDEE';

  @override
  String get kcalGoalInfoTdeeSection =>
      'Passo 1 · Energia di mantenimento (TDEE)';

  @override
  String get kcalLabel => 'kcal';

  @override
  String get kcalLeftLabel => 'kcal rimanenti';

  @override
  String get kcalTooMuchLabel => 'kcal in eccesso';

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
  String get lunchExample => 'es. pizza, insalata, riso ...';

  @override
  String get lunchLabel => 'Pranzo';

  @override
  String get macroDistributionLabel => 'Distribuzione dei macronutrienti:';

  @override
  String get magnesiumLabel => 'magnesio';

  @override
  String get mealBrandsLabel => 'Marche';

  @override
  String get mealCarbsLabel => 'Carboidrati';

  @override
  String mealDetailCurrentSelectionLabel(String kcal) {
    return '(+$kcal kcal selezione attuale)';
  }

  @override
  String mealDetailDayTotalLabel(String consumed, String goal) {
    return 'Totale giornaliero: $consumed / $goal';
  }

  @override
  String get mealEnergyLabel => 'Energia';

  @override
  String get mealFatLabel => 'Grassi';

  @override
  String get mealImageLabel => 'Aggiungi una foto';

  @override
  String get mealImagePickFromGallery => 'Scegli dalla galleria';

  @override
  String get mealImageRemove => 'Rimuovi foto';

  @override
  String get mealImageReplace => 'Sostituisci foto';

  @override
  String get mealImageTakePhoto => 'Scatta una foto';

  @override
  String get mealKcalLabel => 'kcal per';

  @override
  String get mealNameLabel => 'Nome pasto';

  @override
  String get mealNameValidationError =>
      'Il nome del pasto deve contenere almeno una lettera';

  @override
  String mealNutrientsPerQtyLabel(String qty, String unit) {
    return 'Per $qty $unit';
  }

  @override
  String get mealNutrientsTotalLabel => 'Quantità totale';

  @override
  String get mealPatternFiveSmall => 'Cinque piccoli';

  @override
  String get mealPatternMediterranean => 'Mediterranea';

  @override
  String get mealPatternOmad => 'Un pasto';

  @override
  String get mealPatternPresetsLabel => 'Preset rapidi';

  @override
  String get mealPatternStandard => 'Standard';

  @override
  String get mealPatternTwoMeal => 'Due pasti';

  @override
  String get mealProteinLabel => 'Proteine';

  @override
  String get mealSizeLabel => 'Dimensione confezione';

  @override
  String get mealSizeLabelImperial => 'Dimensione confezione (oz/fl oz)';

  @override
  String get mealUnitLabel => 'Unità pasto';

  @override
  String get micronutrientsLabel => 'Micronutrienti';

  @override
  String get milliliterUnit => 'ml';

  @override
  String get missingProductInfo =>
      'Prodotto senza informazioni su kcal o macronutrienti';

  @override
  String missingProductInfoFields(String fields) {
    return 'Missing: $fields';
  }

  @override
  String get monounsaturatedFatLabel => 'grassi monoinsaturi';

  @override
  String get newCustomMealLabel => 'Nuovo alimento personalizzato';

  @override
  String get niacinLabel => 'niacina (B3)';

  @override
  String get noActivityRecentlyAddedLabel =>
      'Nessuna attività aggiunta di recente';

  @override
  String get noMealsRecentlyAddedLabel => 'Nessun pasto aggiunto di recente';

  @override
  String get noResultsFound => 'Nessun risultato trovato';

  @override
  String get noResultsSubtitle =>
      'Nessun alimento corrisponde a questa ricerca. Prova un altro nome, scansiona il codice a barre o creane uno personalizzato.';

  @override
  String get noResultsScanBarcode => 'Scansiona codice a barre';

  @override
  String get noResultsCreateCustomFood => 'Crea alimento personalizzato';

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
  String get nothingAddedLabel => 'Niente aggiunto';

  @override
  String get notificationsDailyReminderBody =>
      'Non dimenticare di registrare i tuoi pasti oggi!';

  @override
  String get notificationsDailyReminderChannelName => 'Promemoria giornalieri';

  @override
  String get notificationsDailyReminderChannelDescription =>
      'Promemoria giornaliero per registrare i pasti';

  @override
  String get notificationsDailyReminderTitle => 'OpenNutriTracker';

  @override
  String get notificationsPermissionDeniedSnack =>
      'Autorizzazione alle notifiche negata.';

  @override
  String get nutrientPanelAllHiddenLabel =>
      'Tutti i nutrienti nascosti — attivane alcuni in Impostazioni → Nutrienti.';

  @override
  String get nutrientPanelLimitLabel => 'limite';

  @override
  String get nutrientPanelDayLabel => 'Giorno';

  @override
  String get nutrientPanelWeekLabel => 'Settimana';

  @override
  String get nutritionInfoLabel => 'Informazioni nutrizionali';

  @override
  String get nutritionalStatusNormalWeight => 'Peso normale';

  @override
  String get nutritionalStatusObeseClassI => 'Obesità di classe I';

  @override
  String get nutritionalStatusObeseClassII => 'Obesità di classe II';

  @override
  String get nutritionalStatusObeseClassIII => 'Obesità di classe III';

  @override
  String get nutritionalStatusPreObesity => 'Pre-obesità';

  @override
  String get nutritionalStatusRiskAverage => 'Medio';

  @override
  String get nutritionalStatusRiskIncreased => 'Aumentato';

  @override
  String nutritionalStatusRiskLabel(String riskValue) {
    return 'Rischio di comorbilità: $riskValue';
  }

  @override
  String get nutritionalStatusRiskLow =>
      'Basso\n(ma rischio di altri\nproblemi clinici aumentato)';

  @override
  String get nutritionalStatusRiskModerate => 'Moderato';

  @override
  String get nutritionalStatusRiskSevere => 'Grave';

  @override
  String get nutritionalStatusRiskVerySevere => 'Molto grave';

  @override
  String get nutritionalStatusUnderweight => 'Sottopeso';

  @override
  String get offDisclaimer =>
      'I dati forniti da questa app provengono dal database Open Food Facts. Non è possibile garantire l\'accuratezza, la completezza o l\'affidabilità delle informazioni fornite. I dati sono forniti \"così come sono\" e la fonte originale (Open Food Facts) non è responsabile per eventuali danni derivanti dall\'uso dei dati.';

  @override
  String get onboardingActivityQuestionSubtitle =>
      'Quanto sei attivo? (senza allenamenti)';

  @override
  String get onboardingAdultEquationNotice =>
      'Gli obiettivi calorici sono calcolati con equazioni di riferimento per adulti. Sotto i 19 anni, verifica il risultato con un medico o un dietista.';

  @override
  String get onboardingBirthdayHint => 'Inserisci data';

  @override
  String get onboardingBirthdayQuestionSubtitle =>
      'Quando è il tuo compleanno?';

  @override
  String get onboardingBlockedActivitySnack =>
      'Seleziona il tuo livello di attività per continuare';

  @override
  String get onboardingBlockedBodySnack =>
      'Inserisci un\'altezza e un peso validi per continuare';

  @override
  String get onboardingBlockedDemoPolicySnack =>
      'Accetta l\'informativa sulla privacy per provare la demo';

  @override
  String get onboardingBlockedGoalSnack =>
      'Seleziona il tuo obiettivo di peso per continuare';

  @override
  String get onboardingBlockedOverviewSnack =>
      'Mancano alcuni dati. Torna indietro e completa i passaggi precedenti.';

  @override
  String get onboardingBlockedPolicySnack =>
      'Accetta l\'informativa sulla privacy per continuare';

  @override
  String get onboardingBlockedProfileSnack =>
      'Seleziona il tuo sesso e inserisci la data di nascita per continuare';

  @override
  String get onboardingEnterBirthdayLabel => 'Data di nascita';

  @override
  String get onboardingGenderQuestionSubtitle => 'Qual è il tuo sesso?';

  @override
  String get onboardingGoalQuestionSubtitle =>
      'Qual è il tuo obiettivo di peso attuale?';

  @override
  String onboardingFoodSourcesEnabledCount(int enabled, int total) {
    return '$enabled di $total attivi';
  }

  @override
  String get onboardingGoalSuggestedBadge => 'Consigliato';

  @override
  String onboardingGoalSuggestionBmi(String bmi, String status) {
    return 'Il tuo BMI è $bmi — OMS: $status.';
  }

  @override
  String get onboardingGoalSuggestionTarget =>
      'In base al peso obiettivo che hai inserito.';

  @override
  String get onboardingHeightExampleHintCm => 'es. 170';

  @override
  String get onboardingHeightExampleHintFt => 'es. 5.8';

  @override
  String get onboardingHeightQuestionSubtitle =>
      'Qual è la tua altezza attuale?';

  @override
  String onboardingHealthyRangeApply(String weight) {
    return 'Usa $weight';
  }

  @override
  String onboardingHealthyRangeLabel(String height, String range) {
    return 'Intervallo sano per $height: $range';
  }

  @override
  String get onboardingHealthyRangeSource => 'OMS, BMI 18,5–24,9';

  @override
  String get onboardingImplausibleChange => 'Modifica';

  @override
  String onboardingImplausibleHeightBody(String value) {
    return '$value è un\'altezza insolita. Mantenerla?';
  }

  @override
  String get onboardingImplausibleKeep => 'Mantieni';

  @override
  String get onboardingImplausibleTitle => 'Ricontrolla questo valore';

  @override
  String onboardingImplausibleWeightBody(String value) {
    return '$value è un peso insolito. Mantenerlo?';
  }

  @override
  String get onboardingIntroDescription =>
      'Per iniziare, l\'app ha bisogno di alcune informazioni su di te per calcolare il tuo obiettivo calorico giornaliero.\nTutte le informazioni su di te sono memorizzate in modo sicuro sul tuo dispositivo.';

  @override
  String get onboardingIntroSourcesLinkLabel =>
      'Consulta le fonti dei nostri calcoli medici';

  @override
  String get onboardingKcalPerDayLabel => 'kcal al giorno';

  @override
  String get onboardingKjPerDayLabel => 'kJ al giorno';

  @override
  String get onboardingNonBinaryDisclaimer =>
      'Non esiste una base calorica pubblicata per persone non binarie, quindi per impostazione predefinita usiamo una media delle formule maschili e femminili — un punto di partenza, non una stima precisa. Puoi regolare in qualsiasi momento da Impostazioni → Calcoli.';

  @override
  String get onboardingOverviewLabel => 'Panoramica';

  @override
  String get onboardingSaveUserError => 'Dati errati, riprova';

  @override
  String get onboardingTargetWeightHintOptional => 'Facoltativo';

  @override
  String get onboardingTargetWeightSubtitle =>
      'C\'è un peso che vuoi raggiungere? Puoi lasciare vuoto o modificarlo più tardi dal Profilo.';

  @override
  String get onboardingTryDemoLabel => 'Prova la demo';

  @override
  String get onboardingTryDemoSubtitle =>
      'Salta la configurazione ed esplora l\'app con dati di esempio. Accetta prima l\'informativa sulla privacy.';

  @override
  String get onboardingTryDemoDisclaimer =>
      'Usa solo dati di esempio fittizi. I report di crash restano disattivati finché non li attivi in seguito. Foto di esempio e ricerca alimenti possono usare la rete.';

  @override
  String get onboardingTryDemoError => 'Impossibile avviare la demo. Riprova.';

  @override
  String get onboardingWeightExampleHintKg => 'es. 60';

  @override
  String get onboardingWeightExampleHintLbs => 'es. 132';

  @override
  String get onboardingWeightQuestionSubtitle => 'Qual è il tuo peso attuale?';

  @override
  String get onboardingFoodUnitsSubtitle => 'Come registri cibo e bevande';

  @override
  String get onboardingWelcomeLabel => 'Benvenuto in';

  @override
  String get onboardingWrongHeightLabel => 'Inserisci un\'altezza corretta';

  @override
  String get onboardingWrongWeightLabel => 'Inserisci un peso corretto';

  @override
  String get onboardingYourGoalLabel => 'Il tuo obiettivo calorico:';

  @override
  String get onboardingYourMacrosGoalLabel =>
      'I tuoi obiettivi di macronutrienti:';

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
  String get paActiveVideoGames => 'videogiochi attivi';

  @override
  String get paActiveVideoGamesDesc =>
      'Wii Sports, Dance Dance Revolution, generale';

  @override
  String get paAmericanFootballGeneral => 'Football americano';

  @override
  String get paAmericanFootballGeneralDesc => 'touch, flag, generale';

  @override
  String get paArcheryGeneral => 'tiro con l\'arco';

  @override
  String get paArcheryGeneralDesc => 'non per caccia';

  @override
  String get paAutoRacing => 'auto da corsa';

  @override
  String get paAutoRacingDesc => 'open wheel';

  @override
  String get paBackpackingGeneral => 'escursionismo';

  @override
  String get paBackpackingGeneralDesc => 'generale';

  @override
  String get paBadmintonGeneral => 'badminton';

  @override
  String get paBadmintonGeneralDesc => 'singoli e doppi sociali, generale';

  @override
  String get paBasketballGeneral => 'pallacanestro';

  @override
  String get paBasketballGeneralDesc => 'generale';

  @override
  String get paBicyclingGeneral => 'ciclismo';

  @override
  String get paBicyclingGeneralDesc => 'generale';

  @override
  String get paBicyclingMountainGeneral => 'ciclismo, montagna';

  @override
  String get paBicyclingMountainGeneralDesc => 'generale';

  @override
  String get paBicyclingStationaryGeneral => 'ciclismo, stazionario';

  @override
  String get paBicyclingStationaryGeneralDesc => 'generale';

  @override
  String get paBilliardsGeneral => 'biliardo';

  @override
  String get paBilliardsGeneralDesc => 'generale';

  @override
  String get paBowlingGeneral => 'bowling';

  @override
  String get paBowlingGeneralDesc => 'generale';

  @override
  String get paBoxingBag => 'boxe';

  @override
  String get paBoxingBagDesc => 'punching bag';

  @override
  String get paBoxingGeneral => 'boxe';

  @override
  String get paBoxingGeneralDesc => 'nel ring, generale';

  @override
  String get paBroomball => 'broomball';

  @override
  String get paBroomballDesc => 'generale';

  @override
  String get paCalisthenicsGeneral => 'calisthenics';

  @override
  String get paCalisthenicsGeneralDesc =>
      'sforzo leggero o moderato, generale (es. esercizi per la schiena)';

  @override
  String get paCalisthenicsVigorous => 'calisthenics (vigorous)';

  @override
  String get paCalisthenicsVigorousDesc =>
      'vigorous effort (e.g., pushups, sit-ups, pull-ups, jumping jacks, burpees)';

  @override
  String get paCanoeingGeneral => 'canoa';

  @override
  String get paCanoeingGeneralDesc => 'remare, per piacere, generale';

  @override
  String get paCatch => 'football o baseball';

  @override
  String get paCatchDesc => 'giocare a palla';

  @override
  String get paCheerleading => 'cheerleading';

  @override
  String get paCheerleadingDesc => 'movimenti ginnici, competitivo';

  @override
  String get paChildrenGame => 'giochi per bambini';

  @override
  String get paChildrenGameDesc =>
      '(es. campana, 4-square, palla avvelenata, attrezzi da playground, t-ball, tetherball, biglie, giochi da sala), sforzo moderato';

  @override
  String get paCircuitTraining => 'circuit training';

  @override
  String get paCircuitTrainingDesc =>
      'including kettlebells, some aerobic movement with minimal rest, vigorous intensity';

  @override
  String get paClimbingHillsNoLoadGeneral =>
      'arrampicata su colline, senza carico';

  @override
  String get paClimbingHillsNoLoadGeneralDesc => 'senza carico';

  @override
  String get paCricket => 'cricket';

  @override
  String get paCricketDesc => 'battuta, lancio, fielding';

  @override
  String get paCroquet => 'croquet';

  @override
  String get paCroquetDesc => 'generale';

  @override
  String get paCrossCountrySkiing => 'sci di fondo';

  @override
  String get paCrossCountrySkiingDesc => 'fondo, generale';

  @override
  String get paCurling => 'curling';

  @override
  String get paCurlingDesc => 'generale';

  @override
  String get paDancingAerobicGeneral => 'aerobica';

  @override
  String get paDancingAerobicGeneralDesc => 'generale';

  @override
  String get paDancingGeneral => 'danza generale';

  @override
  String get paDancingGeneralDesc =>
      'es. disco, folk, danza irlandese, line dance, polka, contra, country';

  @override
  String get paDartsWall => 'freccette';

  @override
  String get paDartsWallDesc => 'da muro o da giardino';

  @override
  String get paDivingGeneral => 'immersioni';

  @override
  String get paDivingGeneralDesc => 'apnea, subacquea, generale';

  @override
  String get paDivingSpringboardPlatform => 'Tuffi (da piattaforma)';

  @override
  String get paDivingSpringboardPlatformDesc => 'trampolino o piattaforma';

  @override
  String get paEllipticalTrainer => 'elliptical trainer';

  @override
  String get paFencing => 'scherma';

  @override
  String get paFencingDesc => 'generale';

  @override
  String get paFrisbee => 'giocare a frisbee';

  @override
  String get paFrisbeeDesc => 'generale';

  @override
  String get paGeneralDesc => 'generale';

  @override
  String get paGolfGeneral => 'golf';

  @override
  String get paGolfGeneralDesc => 'generale';

  @override
  String get paGymnasticsGeneral => 'ginnastica';

  @override
  String get paGymnasticsGeneralDesc => 'generale';

  @override
  String get paHackySack => 'hacky sack';

  @override
  String get paHackySackDesc => 'generale';

  @override
  String get paHandballGeneral => 'pallamano';

  @override
  String get paHandballGeneralDesc => 'generale';

  @override
  String get paHangGliding => 'deltaplano';

  @override
  String get paHangGlidingDesc => 'generale';

  @override
  String get paHeadingBicycling => 'ciclismo';

  @override
  String get paHeadingConditionalExercise => 'esercizi condizionali';

  @override
  String get paHeadingDancing => 'danza';

  @override
  String get paHeadingRunning => 'corsa';

  @override
  String get paHeadingSports => 'sport';

  @override
  String get paHeadingWalking => 'camminata';

  @override
  String get paHeadingWaterActivities => 'attività acquatiche';

  @override
  String get paHeadingWinterActivities => 'attività invernali';

  @override
  String get paHighIntensityIntervalExercise =>
      'allenamento intervallato ad alta intensità';

  @override
  String get paHighIntensityIntervalExerciseDesc => 'sforzo moderato';

  @override
  String get paHighIntensityIntervalExerciseVigorous =>
      'allenamento intervallato ad alta intensità';

  @override
  String get paHighIntensityIntervalExerciseVigorousDesc =>
      'burpees, mountain climber, squat jump, Tabata, sforzo intenso';

  @override
  String get paHikingCrossCountry => 'escursionismo';

  @override
  String get paHikingCrossCountryDesc => 'escursionismo di fondo';

  @override
  String get paHockeyField => 'hockey su prato';

  @override
  String get paHockeyFieldDesc => 'generale';

  @override
  String get paHorseRidingGeneral => 'equitazione';

  @override
  String get paHorseRidingGeneralDesc => 'generale';

  @override
  String get paIceHockeyGeneral => 'hockey su ghiaccio';

  @override
  String get paIceHockeyGeneralDesc => 'generale';

  @override
  String get paIceSkatingGeneral => 'pattinaggio su ghiaccio';

  @override
  String get paIceSkatingGeneralDesc => 'generale';

  @override
  String get paJaiAlai => 'jai alai';

  @override
  String get paJaiAlaiDesc => 'generale';

  @override
  String get paJoggingGeneral => 'jogging';

  @override
  String get paJoggingGeneralDesc => 'generale';

  @override
  String get paJuggling => 'giocoleria';

  @override
  String get paJugglingDesc => 'generale';

  @override
  String get paKayakingModerate => 'kayak';

  @override
  String get paKayakingModerateDesc => 'sforzo moderato';

  @override
  String get paKickball => 'calcio';

  @override
  String get paKickballDesc => 'generale';

  @override
  String get paLacrosse => 'lacrosse';

  @override
  String get paLacrosseDesc => 'generale';

  @override
  String get paLawnBowling => 'bocce';

  @override
  String get paLawnBowlingDesc => 'bocce, all\'aperto';

  @override
  String get paMartialArtsModerate => 'arti marziali';

  @override
  String get paMartialArtsModerateDesc =>
      'diversi tipi, ritmo moderato (es. judo, jujitsu, karate, kick boxing, tae kwan do, tai-bo, Muay Thai boxing)';

  @override
  String get paMartialArtsSlower => 'arti marziali';

  @override
  String get paMartialArtsSlowerDesc =>
      'diversi tipi, ritmo lento, principianti, pratica';

  @override
  String get paMotoCross => 'motocross';

  @override
  String get paMotoCrossDesc =>
      'sport motoristici off-road, veicoli fuoristrada, generale';

  @override
  String get paMountainClimbing => 'arrampicata';

  @override
  String get paMountainClimbingDesc => 'roccia o montagna';

  @override
  String get paNordicWalking => 'nordic walking';

  @override
  String get paOrienteering => 'orienteering';

  @override
  String get paOrienteeringDesc => 'generale';

  @override
  String get paPaddleBoarding => 'paddle boarding';

  @override
  String get paPaddleBoardingDesc => 'in piedi';

  @override
  String get paPaddleBoat => 'pedalò';

  @override
  String get paPaddleBoatDesc => 'generale';

  @override
  String get paPaddleball => 'paddleball';

  @override
  String get paPaddleballDesc => 'casuale, generale';

  @override
  String get paPickleball => 'pickleball';

  @override
  String get paPilates => 'pilates';

  @override
  String get paPoloHorse => 'polo';

  @override
  String get paPoloHorseDesc => 'a cavallo';

  @override
  String get paRacquetball => 'racquetball';

  @override
  String get paRacquetballDesc => 'generale';

  @override
  String get paResistanceTraining => 'allenamento con i pesi';

  @override
  String get paResistanceTrainingDesc =>
      'sollevamento pesi, pesi liberi, nautilus o universal';

  @override
  String get paResistanceTrainingVigorous => 'allenamento di forza (intenso)';

  @override
  String get paResistanceTrainingVigorousDesc =>
      'sforzo intenso, powerlifting o bodybuilding';

  @override
  String get paRodeoSportGeneralModerate => 'sport da rodeo';

  @override
  String get paRodeoSportGeneralModerateDesc => 'generale, sforzo moderato';

  @override
  String get paRollerbladingLight => 'pattinaggio in linea';

  @override
  String get paRollerbladingLightDesc => 'pattinaggio in linea';

  @override
  String get paRopeJumpingGeneral => 'salto con la corda';

  @override
  String get paRopeJumpingGeneralDesc =>
      'ritmo moderato, 100-120 salti/min, generale, salto a due piedi, rimbalzo semplice';

  @override
  String get paRopeSkippingGeneral => 'salto della corda';

  @override
  String get paRopeSkippingGeneralDesc => 'generale';

  @override
  String get paRowingMachine => 'rowing machine';

  @override
  String get paRugbyCompetitive => 'rugby';

  @override
  String get paRugbyCompetitiveDesc => 'union, squadra, competitivo';

  @override
  String get paRugbyNonCompetitive => 'rugby';

  @override
  String get paRugbyNonCompetitiveDesc => 'touch, non competitivo';

  @override
  String get paRunningGeneral => 'corsa';

  @override
  String get paRunningGeneralDesc => 'generale';

  @override
  String get paSailingGeneral => 'vela';

  @override
  String get paSailingGeneralDesc =>
      'barca e windsurf, vela su ghiaccio, generale';

  @override
  String get paShuffleboard => 'shuffleboard';

  @override
  String get paShuffleboardDesc => 'generale';

  @override
  String get paSkateboardingGeneral => 'skateboard';

  @override
  String get paSkateboardingGeneralDesc => 'generale, sforzo moderato';

  @override
  String get paSkatingRoller => 'pattinaggio a rotelle';

  @override
  String get paSkatingRollerDesc => 'generale';

  @override
  String get paSkiingGeneral => 'sci';

  @override
  String get paSkiingGeneralDesc => 'generale';

  @override
  String get paSkiingWaterWakeboarding => 'sci d\'acqua';

  @override
  String get paSkiingWaterWakeboardingDesc => 'acqua o wakeboard';

  @override
  String get paSkydiving => 'paracadutismo';

  @override
  String get paSkydivingDesc => 'paracadutismo, base jumping, bungee jumping';

  @override
  String get paSnorkeling => 'snorkeling';

  @override
  String get paSnorkelingDesc => 'generale';

  @override
  String get paSnowShovingModerate => 'spalare neve';

  @override
  String get paSnowShovingModerateDesc => 'a mano, sforzo moderato';

  @override
  String get paSnowshoeing => 'racchette da neve';

  @override
  String get paSoccerGeneral => 'calcio';

  @override
  String get paSoccerGeneralDesc => 'casuale, generale';

  @override
  String get paSoftballBaseballGeneral => 'softball / baseball';

  @override
  String get paSoftballBaseballGeneralDesc => 'lancio veloce o lento, generale';

  @override
  String get paSquashGeneral => 'squash';

  @override
  String get paSquashGeneralDesc => 'generale';

  @override
  String get paStairTreadmillErgometer => 'stair-treadmill ergometer';

  @override
  String get paStretching => 'stretching';

  @override
  String get paStretchingDesc => 'leggero, generale';

  @override
  String get paSurfing => 'surf';

  @override
  String get paSurfingDesc => 'body o board, generale';

  @override
  String get paSwimmingGeneral => 'nuoto';

  @override
  String get paSwimmingGeneralDesc =>
      'stare a galla, sforzo moderato, generale';

  @override
  String get paTableTennisGeneral => 'tennis da tavolo';

  @override
  String get paTableTennisGeneralDesc => 'tennis da tavolo, ping pong';

  @override
  String get paTaiChiQiGongGeneral => 'tai chi, qi gong';

  @override
  String get paTaiChiQiGongGeneralDesc => 'generale';

  @override
  String get paTennisGeneral => 'tennis';

  @override
  String get paTennisGeneralDesc => 'generale';

  @override
  String get paTrackField1 => 'track and field (throws)';

  @override
  String get paTrackField1Desc => '(es. peso, disco, martello)';

  @override
  String get paTrackField2 => 'track and field (jumps and javelin)';

  @override
  String get paTrackField2Desc =>
      '(es. salto in alto, salto in lungo, triplo salto, giavellotto, salto con l\'asta)';

  @override
  String get paTrackField3 => 'track and field (hurdles)';

  @override
  String get paTrackField3Desc => '(es. steeplechase, ostacoli)';

  @override
  String get paTrampolineLight => 'trampolino';

  @override
  String get paTrampolineLightDesc => 'ricreativo';

  @override
  String get paTreadmillRunning => 'corsa sul tapis roulant';

  @override
  String get paTreadmillRunningDesc => 'sul tapis roulant, generale';

  @override
  String get paUnicyclingGeneral => 'monociclo';

  @override
  String get paUnicyclingGeneralDesc => 'generale';

  @override
  String get paVolleyballGeneral => 'pallavolo';

  @override
  String get paVolleyballGeneralDesc =>
      'non competitivo, squadra da 6-9 membri, generale';

  @override
  String get paWalkingForPleasure => 'camminata';

  @override
  String get paWalkingForPleasureDesc => 'per piacere';

  @override
  String get paWalkingTheDog => 'passeggiare con il cane';

  @override
  String get paWalkingTheDogDesc => 'generale';

  @override
  String get paWallyball => 'wallyball';

  @override
  String get paWallyballDesc => 'generale';

  @override
  String get paWaterAerobics => 'esercizi in acqua';

  @override
  String get paWaterAerobicsDesc => 'acquagym, calistenia in acqua';

  @override
  String get paWaterPolo => 'pallanuoto';

  @override
  String get paWaterPoloDesc => 'generale';

  @override
  String get paWaterVolleyball => 'pallavolo in acqua';

  @override
  String get paWaterVolleyballDesc => 'generale';

  @override
  String get paWateraerobicsCalisthenics => 'acquagym';

  @override
  String get paWateraerobicsCalisthenicsDesc => 'acquagym, calistenia in acqua';

  @override
  String get paWrestling => 'wrestling';

  @override
  String get paWrestlingDesc => 'generale';

  @override
  String get paYoga => 'yoga';

  @override
  String get paYogaDesc => 'general, hatha';

  @override
  String get palActiveDescriptionLabel =>
      'Lavoro prevalentemente in piedi o camminando e attività attive nel tempo libero';

  @override
  String get palActiveLabel => 'Attivo';

  @override
  String get palLowActiveDescriptionLabel =>
      'es. lavoro seduto o in piedi e attività leggere nel tempo libero';

  @override
  String get palLowLActiveLabel => 'Poco attivo';

  @override
  String get palSedentaryDescriptionLabel =>
      'es. lavoro d\'ufficio e tempo libero prevalentemente seduto';

  @override
  String get palSedentaryLabel => 'Sedentario';

  @override
  String get palVeryActiveDescriptionLabel =>
      'Lavoro prevalentemente camminando, correndo o trasportando pesi e attività attive nel tempo libero';

  @override
  String get palVeryActiveLabel => 'Molto attivo';

  @override
  String get pasteCodeHint => 'Incolla qui il codice del pasto condiviso';

  @override
  String get pasteCodeLabel => 'Incolla codice';

  @override
  String get per100gmlLabel => 'Per 100g/ml';

  @override
  String get perServingLabel => 'Per porzione';

  @override
  String get phosphorusLabel => 'fosforo';

  @override
  String get polyunsaturatedFatLabel => 'grassi polinsaturi';

  @override
  String get potassiumLabel => 'potassio';

  @override
  String get privacyPolicyLabel => 'Privacy policy';

  @override
  String get profileLabel => 'Profilo';

  @override
  String get profileTargetWeightClearAction => 'Cancella';

  @override
  String get profileTargetWeightLabel => 'Peso obiettivo';

  @override
  String get profileTargetWeightNotSetLabel => 'Non impostato';

  @override
  String get profileTargetWeightReached => 'Hai raggiunto il tuo obiettivo';

  @override
  String profileTargetWeightToGo(String value) {
    return '$value al tuo obiettivo';
  }

  @override
  String get profileWeightHistoryTitle => 'Cronologia del peso';

  @override
  String get proteinLabel => 'proteine';

  @override
  String get proteinLabelShort => 'p';

  @override
  String get quantityLabel => 'Quantità';

  @override
  String quickAddAddedSnack(String mealType) {
    return 'Aggiunto a $mealType';
  }

  @override
  String get quickAddBottomSheetTitle => 'Aggiunta rapida';

  @override
  String get quickAddCardLabel => 'Aggiunta rapida';

  @override
  String get quickAddCarbsHint => 'Carboidrati (g, opzionale)';

  @override
  String get quickAddDefaultName => 'Aggiunta rapida';

  @override
  String get quickAddEnergyLabelKcal => 'Energia (kcal)';

  @override
  String get quickAddEnergyLabelKj => 'Energia (kJ)';

  @override
  String get quickAddFatHint => 'Grassi (g, opzionale)';

  @override
  String get quickAddProteinHint => 'Proteine (g, opzionale)';

  @override
  String get quickAddSubmitLabel => 'Aggiungi';

  @override
  String get quickAddTitleHint => 'Titolo';

  @override
  String get readLabel => 'Ho letto e accetto la privacy policy.';

  @override
  String get recentlyAddedLabel => 'Recenti';

  @override
  String get recipeAddIngredientLabel => 'Aggiungi ingrediente';

  @override
  String get recipeDeleteConfirmContent =>
      'Le voci del diario registrate da questa ricetta saranno mantenute.';

  @override
  String get recipeDeleteConfirmTitle => 'Eliminare ricetta?';

  @override
  String get recipeDescriptionLabel => 'Descrizione (opzionale)';

  @override
  String get recipeImageLabel => 'Aggiungi una foto';

  @override
  String get recipeImagePickFromGallery => 'Scegli dalla galleria';

  @override
  String get recipeImageRemove => 'Rimuovi foto';

  @override
  String get recipeImageReplace => 'Sostituisci foto';

  @override
  String get recipeImageTakePhoto => 'Scatta una foto';

  @override
  String get recipeIngredientAmountLabel => 'Quantità';

  @override
  String recipeIngredientCountLabel(int count) {
    return '$count ingrediente/i';
  }

  @override
  String get recipeIngredientUnitLabel => 'Unità';

  @override
  String get recipeIngredientsLabel => 'Ingredienti';

  @override
  String get recipeInvalidTotalWeightLabel =>
      'Il peso totale deve essere maggiore di zero';

  @override
  String get recipeLogCtaLabel => 'Registra questa ricetta';

  @override
  String get recipeNameLabel => 'Nome della ricetta';

  @override
  String get recipeNameRequiredLabel => 'La ricetta ha bisogno di un nome';

  @override
  String get recipeNeedsIngredientsLabel => 'Aggiungi almeno un ingrediente';

  @override
  String get recipeNoIngredientsLabel => 'Nessun ingrediente ancora';

  @override
  String get recipeNutritionPer100Label => 'Per 100 g';

  @override
  String get recipeNutritionPreviewLabel => 'Nutrizione (totale)';

  @override
  String get recipeSaveErrorLabel => 'Impossibile salvare la ricetta.';

  @override
  String get recipeSaveForLaterDescription =>
      'Attiva questa opzione per mantenere il pasto nella tua lista salvata per la prossima volta. Lasciala disattivata per un pasto occasionale che non mangerai più.';

  @override
  String get recipeSaveForLaterLabel => 'Salva per la prossima volta';

  @override
  String get recipeSaveLabel => 'Salva ricetta';

  @override
  String get recipeServingsCountHelper =>
      'Permette di registrare questa ricetta per porzioni invece che in grammi.';

  @override
  String get recipeServingsCountLabel => 'Porzioni (opzionale)';

  @override
  String get recipeTagsHelper =>
      'Separati da virgola, es. \"colazione, vegano\"';

  @override
  String get recipeTagsLabel => 'Tag';

  @override
  String get recipeTotalWeightCalculatedHelper =>
      'Calculated from ingredients. Liquids approximated as 1 ml ≈ 1 g.';

  @override
  String get recipeTotalWeightManualHelper =>
      'Entered manually, so changing ingredients won\'t change it.';

  @override
  String get recipeTotalWeightLabel => 'Peso totale (g)';

  @override
  String get recipeTotalWeightUseIngredientTotalButton =>
      'Use ingredient total';

  @override
  String get recipesEmptyHint =>
      'Crea un pasto da più ingredienti e riutilizzalo come qualsiasi altro alimento.';

  @override
  String get recipesEmptyLabel => 'Nessuna ricetta ancora';

  @override
  String get recipesFilterAllLabel => 'Tutti';

  @override
  String get recipesLabel => 'Ricette';

  @override
  String get recipesLoadErrorLabel =>
      'Impossibile caricare le ricette. Riprova più tardi.';

  @override
  String get reportErrorDialogText =>
      'Vuoi segnalare un errore allo sviluppatore?';

  @override
  String get retryLabel => 'Riprova';

  @override
  String get saturatedFatLabel => 'grassi saturi';

  @override
  String get scanProductLabel => 'Scansiona prodotto';

  @override
  String get scannerManualEntryButton => 'Inserisci il codice manualmente';

  @override
  String get scannerManualEntryCancel => 'Annulla';

  @override
  String get scannerManualEntryDialogTitle => 'Inserisci il codice a barre';

  @override
  String get scannerManualEntryFieldHint => 'Da 8 a 14 cifre';

  @override
  String get scannerManualEntryInvalid =>
      'Questo codice a barre non sembra valido. Controlla le cifre e riprova.';

  @override
  String get scannerManualEntrySubmit => 'Cerca';

  @override
  String get searchDefaultLabel => 'Inserisci una parola da cercare';

  @override
  String get searchFoodPage => 'Cibo';

  @override
  String get searchLabel => 'Cerca';

  @override
  String get searchProductsPage => 'Prodotti';

  @override
  String get searchResultsLabel => 'Risultati di ricerca';

  @override
  String get selectGenderDialogLabel => 'Seleziona sesso';

  @override
  String get selectHeightDialogLabel => 'Seleziona altezza';

  @override
  String get selectPalCategoryLabel => 'Seleziona livello di attività';

  @override
  String get selectWeightDialogLabel => 'Seleziona peso';

  @override
  String selectionCountLabel(int count) {
    return '$count selezionati';
  }

  @override
  String get sendCrashReports => 'Invia segnalazioni di arresto';

  @override
  String get servingLabel => 'Porzione';

  @override
  String get servingSizeLabelImperial => 'Una porzione (oz/fl oz)';

  @override
  String get servingSizeLabelMetric => 'Una porzione';

  @override
  String get settingAboutLabel => 'Informazioni';

  @override
  String get settingFeedbackLabel => 'Feedback';

  @override
  String get settingsCalciumGoalDescription =>
      'Obiettivo giornaliero di calcio in milligrammi. Il valore di riferimento predefinito è 1000 mg.';

  @override
  String get settingsCalciumGoalLabel => 'Obiettivo calcio';

  @override
  String get settingsCaloriesTaperDescription =>
      'Riduce gradualmente il deficit giornaliero così gli ultimi chili non sembrano un muro.';

  @override
  String get settingsCaloriesTaperLabel =>
      'Adatta l\'obiettivo calorico mentre ti avvicini al tuo peso obiettivo';

  @override
  String get settingsCustomMealsLabel => 'Pasti personalizzati';

  @override
  String get settingsDayStartDescription =>
      'Scegli l\'ora in cui inizia la tua giornata. I pasti e le attività registrati prima di questa ora verranno conteggiati nel giorno precedente — utile per chi lavora di notte o mangia tardi.';

  @override
  String settingsDayStartHourLabel(int hour) {
    return '$hour:00';
  }

  @override
  String get settingsDayStartHoursPickerLabel => 'Ore';

  @override
  String get settingsDayStartLabel => 'Il giorno inizia alle';

  @override
  String get settingsDayStartMinutesPickerLabel => 'Minuti';

  @override
  String settingsDayStartTimeLabel(int hour, String minute) {
    return '$hour:$minute';
  }

  @override
  String get settingsDisclaimerLabel => 'Disclaimer';

  @override
  String get settingsDistanceLabel => 'Distanza';

  @override
  String get settingsEnergyUnitLabel => 'Unità di energia';

  @override
  String get settingsFibreGoalDescription =>
      'Obiettivo giornaliero di fibre in grammi. Il valore di riferimento predefinito è 30 g.';

  @override
  String get settingsFibreGoalLabel => 'Obiettivo fibre';

  @override
  String get settingsImperialLabel => 'Imperiale (lbs, ft, oz)';

  @override
  String get settingsKcalAdjustmentLabel => 'Aggiustamento kcal giornaliero';

  @override
  String get settingsKjAdjustmentLabel => 'Daily kJ adjustment';

  @override
  String get settingsKcalGoalInfoLabel =>
      'Come viene calcolato il tuo obiettivo';

  @override
  String get settingsIronGoalDescription =>
      'Obiettivo giornaliero di ferro in milligrammi. Il valore predefinito dipende dal genere (8 mg uomo, 18 mg donna, 14 mg altrimenti).';

  @override
  String get settingsIronGoalLabel => 'Obiettivo ferro';

  @override
  String get settingsCategoryAbout => 'Informazioni';

  @override
  String get settingsCategoryAppearance => 'Aspetto';

  @override
  String get settingsCategoryData => 'Dati';

  @override
  String get settingsCategoryDisplay => 'Visualizzazione';

  @override
  String get settingsCategoryGoals => 'Obiettivi e nutrizione';

  @override
  String get settingsCategoryUnits => 'Unità ed energia';

  @override
  String get settingsLabel => 'Impostazioni';

  @override
  String get settingsLanguageLabel => 'Lingua';

  @override
  String get settingsMaterialYouTitle => 'Usa i colori di sistema';

  @override
  String get settingsMaterialYouSubtitle =>
      'Riprende il colore d\'accento dello sfondo su Android 12 e versioni successive.';

  @override
  String get settingsAccentColourTitle => 'Colore d\'accento';

  @override
  String get settingsAccentSubtitleMaterialYou => 'Material You';

  @override
  String get settingsAccentSubtitleCustom => 'Personalizzato';

  @override
  String get settingsAccentSubtitleDefault => 'Predefinito';

  @override
  String get settingsAccentPresetsHeader => 'Scegli un colore';

  @override
  String get settingsAccentCustomColour => 'Colore personalizzato…';

  @override
  String get settingsAccentCustomSubtitle =>
      'Apri il selettore di tonalità per una scelta precisa';

  @override
  String get settingsAccentHexLabel => 'Codice esadecimale';

  @override
  String get settingsAccentHexInvalid =>
      'Quel codice esadecimale non sembra giusto — sei caratteri, 0-9 e A-F.';

  @override
  String get settingsAccentHueTitle => 'Colore d\'accento';

  @override
  String get settingsAccentHueDisabledHint =>
      'Disattiva i colori di sistema per scegliere un accento personalizzato.';

  @override
  String get settingsAccentHueReset => 'Reimposta';

  @override
  String get settingsMacroSplitLabel => 'Distribuzione macro';

  @override
  String get settingsLicensesLabel => 'Licenze';

  @override
  String get settingsMagnesiumGoalDescription =>
      'Obiettivo giornaliero di magnesio in milligrammi. Il valore predefinito dipende dal genere (400 mg uomo, 310 mg donna, 355 mg altrimenti).';

  @override
  String get settingsMagnesiumGoalLabel => 'Obiettivo magnesio';

  @override
  String get settingsMassLabel => 'Massa';

  @override
  String get settingsMetricLabel => 'Metrico (kg, cm, ml)';

  @override
  String get settingsNotificationsLabel => 'Promemoria giornaliero';

  @override
  String settingsNotificationsTimeLabel(String time) {
    return 'Orario promemoria: $time';
  }

  @override
  String get settingsNutrientGoalsHint =>
      'Obiettivi personali per ogni nutriente del pannello giornaliero. Il diario li utilizza al posto dei valori di riferimento predefiniti ogni volta che ne imposti uno.';

  @override
  String get settingsNutrientGoalsLabel => 'Obiettivi nutrizionali';

  @override
  String get settingsNutrientsHelp =>
      'Scegli quali nutrienti sono visibili nel pannello giornaliero. Quelli nascosti possono essere riattivati in qualsiasi momento.';

  @override
  String get settingsNutrientsLabel => 'Nutrienti';

  @override
  String get settingsNutrientsSubtitle =>
      'Scegli quali nutrienti compaiono nel pannello del diario';

  @override
  String get settingsPerMealKcalShareBreakfast => 'Colazione';

  @override
  String get settingsPerMealKcalShareDescription =>
      'Distribuisci il tuo obiettivo giornaliero di kcal tra colazione, pranzo, cena e spuntini. Le quote devono sommare al 100%.';

  @override
  String get settingsPerMealKcalShareDinner => 'Cena';

  @override
  String get settingsPerMealKcalShareLabel => 'Quota kcal per pasto';

  @override
  String get settingsPerMealKcalShareLunch => 'Pranzo';

  @override
  String get settingsPerMealKcalShareSnack => 'Spuntino';

  @override
  String get settingsPotassiumGoalDescription =>
      'Obiettivo giornaliero di potassio in milligrammi. Il valore di riferimento predefinito è 3500 mg.';

  @override
  String get settingsPotassiumGoalLabel => 'Obiettivo potassio';

  @override
  String get settingsPrivacySettings => 'Impostazioni privacy';

  @override
  String get settingsDemoPrivacyNote =>
      'I report di crash non sono disponibili mentre visualizzi dati di esempio. Configura prima il tuo profilo.';

  @override
  String get settingsReportErrorLabel => 'Segnala errore';

  @override
  String get settingsSaturatedFatGoalDescription =>
      'Limite giornaliero di grassi saturi in grammi. Il valore di riferimento predefinito è 20 g.';

  @override
  String get settingsSaturatedFatGoalLabel => 'Obiettivo grassi saturi';

  @override
  String get settingsShowActivityTracking => 'Mostra tracciamento attività';

  @override
  String get settingsShowMealMacros => 'Mostra macro pasto';

  @override
  String get settingsShowMicronutrientsLabel => 'Mostra micronutrienti';

  @override
  String get settingsShowAiFeaturesLabel => 'Show AI Features';

  @override
  String get settingsShowAiFeaturesSubtitle =>
      'Snap meal and AI meal assistance. While off, nothing is sent to an AI model.';

  @override
  String get settingsDefaultToRawFoodUnitsLabel =>
      'Predefinito per peso o volume, non per porzione';

  @override
  String get settingsDefaultToRawFoodUnitsSubtitle =>
      'Quando un cibo ha una porzione, registralo per peso o volume. Puoi comunque scegliere le porzioni dal menù a cascata delle unità.';

  @override
  String get settingsSodiumGoalDescription =>
      'Limite giornaliero di sodio in milligrammi. Il valore di riferimento predefinito è 2300 mg.';

  @override
  String get settingsSodiumGoalLabel => 'Obiettivo sodio';

  @override
  String get settingsSourceCodeLabel => 'Codice sorgente';

  @override
  String get settingsSourcesLabel => 'Fonti e riferimenti';

  @override
  String get settingsSugarsGoalDescription =>
      'Limite giornaliero di zuccheri in grammi. Il valore di riferimento predefinito è 50 g.';

  @override
  String get settingsSugarsGoalLabel => 'Obiettivo zuccheri';

  @override
  String get settingsSystemLabel => 'Sistema';

  @override
  String get settingsThemeDarkLabel => 'Scuro';

  @override
  String get settingsThemeLabel => 'Tema';

  @override
  String get settingsThemeLightLabel => 'Chiaro';

  @override
  String get settingsThemeSystemDefaultLabel => 'Predefinito del sistema';

  @override
  String get settingsUnitsLabel => 'Unità';

  @override
  String get settingsFoodUnitsLabel => 'Unità alimenti';

  @override
  String get settingsHeightUnitsLabel => 'Unità altezza';

  @override
  String get settingsBodyWeightUnitLabel => 'Unità peso corporeo';

  @override
  String get settingsFoodUnitsMetric => 'Metrico (g, kg, ml, l)';

  @override
  String get settingsFoodUnitsImperial => 'Imperiale (lbs, oz, fl oz)';

  @override
  String get settingsHeightUnitsMetric => 'Metrico (mm, cm, m)';

  @override
  String get settingsHeightUnitsImperial => 'Imperiale (ft, in)';

  @override
  String get settingsVitaminB12GoalDescription =>
      'Obiettivo giornaliero di vitamina B12 in microgrammi. Il valore di riferimento predefinito è 2,4 µg.';

  @override
  String get settingsVitaminB12GoalLabel => 'Obiettivo vitamina B12';

  @override
  String get settingsVitaminDGoalDescription =>
      'Obiettivo giornaliero di vitamina D in microgrammi. Il valore di riferimento predefinito è 15 µg.';

  @override
  String get settingsVitaminDGoalLabel => 'Obiettivo vitamina D';

  @override
  String get settingsVolumeLabel => 'Volume';

  @override
  String get shareActivityLabel => 'Condividi allenamento';

  @override
  String get shareCodeErrorLabel =>
      'Couldn\'t share the code. Try again or copy it instead.';

  @override
  String get shareCodeLabel => 'Condividi codice';

  @override
  String get shareFoodLabel => 'Share food';

  @override
  String get shareMealLabel => 'Condividi pasto';

  @override
  String get shareQrTooLargeLabel =>
      'This code is too large for a QR image. Copy or share the code as text instead.';

  @override
  String get shareQrUnavailableLabel =>
      'Couldn\'t create a QR image. Copy or share the code as text instead.';

  @override
  String get shareRecipeLabel => 'Condividi ricetta';

  @override
  String get snackExample => 'es. mela, gelato, cioccolato ...';

  @override
  String get snackLabel => 'Spuntino';

  @override
  String get sodiumLabel => 'sodio';

  @override
  String get sourcesActivityDescription =>
      'Le calorie bruciate durante un\'attività si stimano come MET × peso corporeo (kg) × durata (ore), usando i valori dell\'Adult Compendium of Physical Activities.';

  @override
  String get sourcesActivityTitle => 'Calorie dall\'attività (valori MET)';

  @override
  String get sourcesBmiDescription =>
      'Il BMI si calcola come peso (kg) diviso il quadrato dell\'altezza (m²). Le categorie di salute (sottopeso, normopeso, pre-obesità, obesità di classe I–III) seguono la classificazione del BMI per adulti dell\'Organizzazione Mondiale della Sanità.';

  @override
  String get sourcesBmiTitle => 'Indice di Massa Corporea (BMI)';

  @override
  String get sourcesEnergyDescription =>
      'Gli obiettivi calorici giornalieri, il metabolismo basale e i coefficienti di attività fisica si basano sulle equazioni dell\'Institute of Medicine. Fonte: Institute of Medicine (2005). Dietary Reference Intakes for Energy, Carbohydrate, Fiber, Fat, Fatty Acids, Cholesterol, Protein, and Amino Acids, capitolo 5 e tabella 5-5.';

  @override
  String get sourcesEnergyTitle =>
      'Fabbisogno energetico (TDEE, BMR e livello di attività)';

  @override
  String get sourcesIconTooltip => 'Vedi le fonti';

  @override
  String get sourcesMacrosDescription =>
      'La distribuzione predefinita di 60% carboidrati, 25% grassi e 15% proteine rientra negli intervalli raccomandati dall\'OMS. Puoi modificarla in Impostazioni → Calcoli. Fonte: WHO Technical Report Series 916 (2003), Diet, Nutrition and the Prevention of Chronic Diseases.';

  @override
  String get sourcesMacrosTitle => 'Distribuzione dei macronutrienti';

  @override
  String get sourcesNonBinaryDescription =>
      'La ricerca sul dispendio energetico ha storicamente usato solo categorie binarie di sesso, quindi non esiste una formula TDEE validata per le persone non binarie. OpenNutriTracker permette quindi di scegliere tra un riferimento medio, un riferimento di tipo estrogenico e uno di tipo testosteronico in Impostazioni → Calcoli. Se per te è davvero importante un valore accurato, ti consigliamo di parlarne con un medico che conosca il tuo profilo ormonale.';

  @override
  String get sourcesNutrientReferenceTitle =>
      'Apporti nutrizionali di riferimento';

  @override
  String get sourcesNutrientReferenceDescription =>
      'Gli apporti giornalieri mostrati nel pannello nutrienti del diario provengono dal rapporto di sintesi delle Dietary Reference Intakes dell\'Institute of Medicine, che copre gli obiettivi per ciascun nutriente negli adulti.';

  @override
  String get sourcesNonBinaryTitle => 'Stima calorica per persone non binarie';

  @override
  String get sourcesOpenSourceLabel => 'Apri la fonte';

  @override
  String get sourcesScreenIntro =>
      'OpenNutriTracker utilizza per ogni calcolo metodologie consolidate e sottoposte a peer review. I riferimenti seguenti rimandano alle fonti originali, così puoi verificare ogni numero in autonomia.';

  @override
  String get sugarLabel => 'zuccheri';

  @override
  String get suggestedLabel => 'Suggerito';

  @override
  String get suppliedLabel => 'assunte';

  @override
  String get transFatLabel => 'grassi trans';

  @override
  String get unitLabel => 'Unità';

  @override
  String get vitaminALabel => 'vitamina A';

  @override
  String get vitaminB12Label => 'vitamina B12';

  @override
  String get vitaminB6Label => 'vitamina B6';

  @override
  String get vitaminCLabel => 'vitamina C';

  @override
  String get vitaminDLabel => 'vitamina D';

  @override
  String get warningLabel => 'Avviso';

  @override
  String weeklyWeightGoalKgPerWeek(String rate) {
    return '$rate kg/settimana';
  }

  @override
  String get weeklyWeightGoalLabel => 'Ritmo settimanale';

  @override
  String weeklyWeightGoalLbsPerWeek(String rate) {
    return '$rate lbs/settimana';
  }

  @override
  String get weeklyWeightGoalNoneLabel => 'Non impostato';

  @override
  String get weightHistoryAddEntry => 'Aggiungi voce';

  @override
  String get weightHistoryChartEmptyState =>
      'Registra almeno due giorni per vedere l\'andamento.';

  @override
  String get weightHistoryDateLabel => 'Data';

  @override
  String get weightHistoryNoEntries =>
      'Nessuna registrazione del peso. Aggiungi la prima per iniziare a seguire l\'andamento.';

  @override
  String get weightHistoryNoteLabel => 'Nota (facoltativa)';

  @override
  String get weightHistoryWeightLabel => 'Peso';

  @override
  String get weightLabel => 'Peso';

  @override
  String yearsLabel(int age) {
    return '$age anni';
  }

  @override
  String logWaterAmountLabel(int amount) {
    return 'Aggiungi $amount ml';
  }

  @override
  String logWaterAmountLabelFlOz(int amount) {
    return 'Add $amount fl.oz';
  }

  @override
  String get logWaterDialogTitle => 'Registra acqua bevuta';

  @override
  String get logWaterNothingToUndoLabel => 'Niente da annullare';

  @override
  String get logWaterUndoLabel => 'Annulla ultimo';

  @override
  String get mlLabel => 'ml';

  @override
  String get settingsWaterGoalDescription =>
      'Usato dal contatore d\'acqua nella schermata principale.';

  @override
  String get settingsWaterGoalLabel => 'Obiettivo idrico giornaliero';

  @override
  String waterChipLabel(int current, int goal) {
    return '$current / $goal ml';
  }

  @override
  String waterChipLabelFlOz(int current, int goal) {
    return '$current / $goal fl.oz';
  }

  @override
  String get zincLabel => 'zinco';

  @override
  String get profileFastingEntry => 'Timer di digiuno';

  @override
  String get fastingTitle => 'Timer di digiuno';

  @override
  String get fastingSubtitle =>
      'Un semplice timer per il tempo tra i pasti. Nessuna serie, nessun obiettivo, solo l\'orologio.';

  @override
  String get fastingWarningTitle => 'Prima di iniziare';

  @override
  String get fastingWarningBody =>
      'Tenere traccia dei tempi di digiuno può aiutare alcune persone e turbarne altre, in particolare chi ha alle spalle un disturbo alimentare. Se è il tuo caso, prenditi prima cura di te. Puoi trovare sostegno presso BEAT (UK) e NEDA (US).';

  @override
  String get fastingWarningDecline => 'Non fa per me';

  @override
  String get fastingWarningAccept => 'Ho capito, attiva il timer';

  @override
  String get fastingPresetCustom => 'Personalizzato';

  @override
  String get fastingStart => 'Avvia timer';

  @override
  String get fastingCancel => 'Termina digiuno';

  @override
  String get fastingCancelConfirmTitle => 'Terminare il digiuno?';

  @override
  String get fastingCancelConfirmBody => 'Chiuderà la sessione corrente.';

  @override
  String get fastingComplete => 'Sessione completata';

  @override
  String get fastingLinkBeat => 'BEAT (UK)';

  @override
  String get fastingLinkNeda => 'NEDA (US)';

  @override
  String get fastingElapsedLabel => 'Trascorso';

  @override
  String fastingRemainingValue(String value) {
    return '$value rimanenti';
  }

  @override
  String fastingTargetValue(String value) {
    return 'Obiettivo: $value';
  }

  @override
  String get hoursLabel => 'ore';

  @override
  String get dialogCloseLabel => 'Chiudi';

  @override
  String get customMealsRowMoreTooltip => 'Altre azioni';

  @override
  String get customMealsMergeAction =>
      'Unisci a un altro alimento personalizzato';

  @override
  String get customMealsMergePickerTitle =>
      'Scegli l\'alimento personalizzato da unire';

  @override
  String get customMealsMergeChooseSurvivorTitle => 'Quale rimane?';

  @override
  String get customMealsMergeContinueAction => 'Continua';

  @override
  String get customMealsMergeConfirmTitle =>
      'Unire gli alimenti personalizzati?';

  @override
  String customMealsMergeConfirmContent(String loser, String winner) {
    return 'Tutte le voci registrate con $loser verranno sostituite e mostrate come $winner, e $loser sarà rimosso dai tuoi alimenti personalizzati. Questa operazione non può essere annullata.';
  }

  @override
  String get customMealsMergeConfirmAction => 'Unisci';

  @override
  String customMealsMergeSuccessSnackbarOne(String winner) {
    return 'Unito — $winner ora ha 1 voce registrata.';
  }

  @override
  String customMealsMergeSuccessSnackbarOther(int count, String winner) {
    return 'Unito — $winner ora ha $count voci registrate.';
  }

  @override
  String fastingHomeChipBody(String remaining) {
    return 'Digiuno · $remaining rimanenti';
  }

  @override
  String get fastingNotificationChannelName => 'Timer del digiuno';

  @override
  String get fastingNotificationChannelDescription =>
      'Notifiche occasionali quando un digiuno raggiunge il suo obiettivo.';

  @override
  String get fastingNotificationCompleteTitle =>
      'Sessione di digiuno completata';

  @override
  String get fastingNotificationCompleteBody =>
      'Il tuo tempo obiettivo è stato raggiunto.';

  @override
  String get profileImageLabel => 'Aggiungi una foto';

  @override
  String get profileImageReplace => 'Cambia foto';

  @override
  String get profileImageRemove => 'Rimuovi foto';

  @override
  String get switchProfileLabel => 'Cambia profilo';

  @override
  String get addProfileLabel => 'Aggiungi profilo';

  @override
  String get manageProfilesLabel => 'Gestisci profili';

  @override
  String get editProfileTitle => 'Modifica profilo';

  @override
  String get profileNameLabel => 'Nome';

  @override
  String get profileNameHint => 'Nome profilo';

  @override
  String get defaultProfileName => 'Profilo 1';

  @override
  String get profileActiveLabel => 'Attivo';

  @override
  String get deleteProfileConfirmTitle => 'Eliminare il profilo?';

  @override
  String get deleteProfileConfirmContent =>
      'Questa operazione elimina definitivamente il profilo e tutti i suoi dati e non può essere annullata.';

  @override
  String get copyToProfileLabel => 'Copia nel profilo';

  @override
  String get copiedToProfileSnackbar => 'Pasto copiato nel profilo';

  @override
  String get copyActionLabel => 'Copia';

  @override
  String get quickAddActivityTitleLabel => 'Aggiunta rapida attività';

  @override
  String get quickAddActivityDurationLabel => 'Durata (min, facoltativo)';

  @override
  String get quickAddActivityEnergyLabelKcal => 'Energia bruciata (kcal)';

  @override
  String get quickAddActivityEnergyLabelKj => 'Energia bruciata (kJ)';

  @override
  String get quickAddActivityAddedSnack => 'Attività aggiunta';

  @override
  String get quickAddActivityNameLabel => 'Nome (facoltativo)';

  @override
  String get scannerLockOrientationTooltip => 'Blocca in verticale';

  @override
  String get scannerUnlockOrientationTooltip => 'Consenti rotazione';

  @override
  String get bulkAddTitle => 'Aggiungi più alimenti';

  @override
  String get bulkAddInputHint => '2 uova, 100g pane tostato, caffè nero';

  @override
  String get bulkAddParseLabel => 'Cerca alimenti';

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
    return 'Registra $count alimenti';
  }

  @override
  String get bulkAddNoMatchLabel =>
      'Nessuna corrispondenza per questo alimento';

  @override
  String get bulkAddUncertainLabel => 'Verifica questa corrispondenza';

  @override
  String get bulkAddSkipLabel => 'Salta';

  @override
  String get bulkAddIncludeLabel => 'Includi';

  @override
  String get bulkAddChooseFoodLabel => 'Scegli un altro alimento';

  @override
  String get bulkAddNothingToLogLabel => 'Niente da registrare';

  @override
  String get bulkAddSearchFailedLabel => 'Ricerca degli alimenti non riuscita';

  @override
  String get bulkAddCheckAmountLabel => 'Controlla l\'unità di questa quantità';

  @override
  String get bulkAddDefaultAmountLabel => 'Quantità non indicata';

  @override
  String bulkAddErrorInvalidName(int number) {
    return 'Voce $number: nome dell\'alimento non valido';
  }

  @override
  String bulkAddErrorQuantityTooSmall(int number) {
    return 'Voce $number: la quantità deve essere maggiore di 0';
  }

  @override
  String bulkAddErrorQuantityTooLarge(int number, int bound) {
    return 'Voce $number: la quantità non può superare $bound';
  }

  @override
  String get bulkAddRowQuantityInvalid =>
      'Inserisci un numero con al massimo due decimali';

  @override
  String get bulkAddRowQuantityTooSmall =>
      'La quantità deve essere maggiore di 0';

  @override
  String bulkAddRowQuantityTooLarge(int bound) {
    return 'La quantità non può superare $bound';
  }

  @override
  String get settingsAiAssistLabel => 'Assistenza AI';

  @override
  String get settingsAiAssistNotConfiguredLabel =>
      'Disattivata — nessuna chiave salvata';

  @override
  String get settingsAiAssistOnLabel => 'Attiva';

  @override
  String get settingsAiAssistPausedLabel => 'In pausa — chiave salvata';

  @override
  String get settingsAiAssistEnabledLabel => 'Usa l\'assistenza AI';

  @override
  String get aiAssistExperimentalLabel => 'Sperimentale';

  @override
  String get aiAssistExperimentalNote =>
      'Questa funzione può cambiare o essere rimossa, e i fornitori e i modelli offerti possono cambiare con essa.';

  @override
  String get aiConsentTitle => 'Prima di attivarlo';

  @override
  String get bulkAddModelHintLabel => 'Un modello può leggerlo per te';

  @override
  String get bulkAddModelHintKeyLabel => 'Con la tua chiave API';

  @override
  String get aiConsentChangeProviderNote =>
      'Puoi cambiare fornitore in seguito. Le condizioni di ciascun fornitore sono nelle impostazioni e non viene inviato nulla di ciò che digiti o fotografi finché non usi la funzione.';

  @override
  String get aiConsentOwnServerCheckNote =>
      'Quando salvi l\'indirizzo del tuo server, l\'app gli chiede anche quali modelli offre ed esegue un\'unica verifica della configurazione — una riga di esempio fissa e una nostra foto di esempio, mai nulla di tuo.';

  @override
  String get aiConsentAgreeLabel => 'HO CAPITO';

  @override
  String get aiAssistDisclosureCommon =>
      'Il tuo diario e il tuo profilo non vengono mai inviati. I valori nutrizionali provengono sempre dai database alimentari, mai dal modello. La chiave è salvata solo su questo dispositivo: OpenNutriTracker non la vede mai e non paga per il suo utilizzo.';

  @override
  String get aiAssistDisclosureAnthropic =>
      'Con una chiave salvata, il testo che digiti nella schermata di aggiunta multipla — e ogni foto che scegli di far leggere lì — viene inviato ad Anthropic. Le foto vengono inviate solo per quella singola richiesta e mai salvate.';

  @override
  String get aiAssistDisclosureOpenRouter =>
      'Con una chiave salvata, il testo che digiti nella schermata di aggiunta multipla — e ogni foto che scegli di far leggere lì — viene inviato a OpenRouter, che lo inoltra al fornitore del modello scelto. A ogni richiesta OpenRouter trasmette inoltre a quel fornitore un identificativo di account, e questo non può essere disattivato. I tuoi contenuti non vengono conservati oltre l\'instradamento della richiesta, salvo quanto necessario per il rilevamento degli abusi, la sicurezza, la fatturazione o gli obblighi di legge. Il fornitore che serve il tuo modello conserva quanto riceve secondo le proprie politiche.';

  @override
  String get aiAssistDisclosureOpenAI =>
      'Con una chiave salvata, il testo che digiti nella schermata di aggiunta multipla — e ogni foto che scegli di far leggere lì — viene inviato a OpenAI. OpenAI conserva quanto invii fino a 30 giorni per il rilevamento degli abusi, e più a lungo se lo richiede la legge o se è ragionevolmente necessario per proteggere i propri servizi o terzi da danni.';

  @override
  String get aiAssistProviderOwnServerLabel => 'Il tuo server';

  @override
  String get aiAssistEndpointFieldLabel => 'Indirizzo del server';

  @override
  String get aiAssistModelFieldLabel => 'Nome del modello';

  @override
  String aiAssistDisclosureOwnServerSecure(String host) {
    return 'Con un indirizzo salvato, il testo che digiti nella schermata di aggiunta multipla, e ogni foto che scegli di far leggere lì, viene inviato a $host — un server gestito da te. Nessuna terza parte lo riceve, e il progetto non ha alcun rapporto con quella macchina e non può promettere nulla su ciò che conserva. La connessione è cifrata.';
  }

  @override
  String aiAssistDisclosureOwnServerPlaintext(String host) {
    return 'Con un indirizzo salvato, il testo che digiti nella schermata di aggiunta multipla, e ogni foto che scegli di far leggere lì, viene inviato a $host — un server gestito da te. Nessuna terza parte lo riceve, e il progetto non ha alcun rapporto con quella macchina e non può promettere nulla su ciò che conserva. Questo indirizzo è HTTP in chiaro, quindi la connessione non è cifrata: qualsiasi cosa sulla rete fra questo telefono e quel server può leggere ciò che viene inviato.';
  }

  @override
  String aiAssistDisclosureOwnServerGemini(String host) {
    return 'With an address saved, the text you type on the multi-item add screen, and any photo you choose to read there, is sent to Google\'s Gemini API at $host. This is not a server you run: Google receives it, and the project has no relationship with Google. On unpaid Gemini API use, Google may use what you send to improve its products and machine learning, and human reviewers may read it. On paid use, and on all use in the EEA, Switzerland and the UK, Google does not use it to improve its products, but logs it for a limited time to detect misuse.';
  }

  @override
  String get aiAssistEndpointInvalidLabel =>
      'Inserisci un indirizzo che inizi con http:// o https://';

  @override
  String get aiAssistModelRequiredLabel =>
      'Indica il nome del modello che questo server deve usare.';

  @override
  String get aiAssistEndpointPublicPlaintextLabel =>
      'Questo indirizzo è pubblico e non cifrato, quindi le richieste verso di esso vengono rifiutate. Usa https o un indirizzo privato.';

  @override
  String get aiAssistProbeSectionLabel => 'Verifica della configurazione';

  @override
  String aiAssistProbeRunningLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minuti',
      one: 'un minuto',
    );
    return 'Verifica del server in corso. I due controlli vengono eseguiti uno dopo l\'altro, quindi può richiedere fino a $_temp0: puoi chiudere questa finestra, la risposta sarà qui quando torni.';
  }

  @override
  String get aiAssistProbeCheckLabel => 'Verifica il server';

  @override
  String get aiAssistProbeTextLabel => 'Testo del pasto';

  @override
  String get aiAssistProbePhotoLabel => 'Foto';

  @override
  String get aiAssistProbePassedLabel =>
      'Verificato: questo server ha risposto con degli elementi.';

  @override
  String get aiAssistProbeUnknownLabel => 'Non ancora verificato.';

  @override
  String get aiAssistProbeNoAnswerLabel =>
      'Verificato: non è arrivata alcuna risposta, quindi non si è appreso nulla su questo server. Riprova quando è acceso e raggiungibile.';

  @override
  String get aiAssistProbeTextFailedLabel =>
      'Verificato: questo modello non ha restituito alcun elemento. I pasti scritti vengono comunque letti dall\'analizzatore offline e puoi provarci lo stesso.';

  @override
  String get aiAssistProbePhotoFailedLabel =>
      'Verificato: questo modello non ha restituito alcun elemento per una foto, quindi la lettura delle foto non viene offerta per questo server.';

  @override
  String get aiAssistLoadModelsLabel => 'Carica i modelli';

  @override
  String get aiAssistPickModelLabel => 'Scegli un modello';

  @override
  String aiAssistModelsUnreachableLabel(String host) {
    return 'Non è stato possibile raggiungere $host. Potrebbe essere in sospensione, su un\'altra rete o dietro una VPN spenta: scrivi invece il nome del modello.';
  }

  @override
  String aiAssistModelsEmptyLabel(String host) {
    return '$host ha risposto e non elenca alcun modello. Scrivi il nome del modello.';
  }

  @override
  String aiAssistModelsRejectedLabel(String host) {
    return '$host ha risposto, ma non con un elenco di modelli. Controlla l\'indirizzo, oppure scrivi il nome del modello.';
  }

  @override
  String get aiAssistModelsInsecureLabel =>
      'Non è stato inviato nulla: quell\'indirizzo è pubblico e non cifrato. Usa https, oppure scrivi il nome del modello.';

  @override
  String get aiAssistProviderLabel => 'Fornitore';

  @override
  String get aiAssistModelLabel => 'Modello';

  @override
  String aiAssistServedByLabel(String provider) {
    return 'Fornito da $provider';
  }

  @override
  String get aiAssistModelRecommendedLabel => 'Consigliato';

  @override
  String get aiAssistModelCheaperLabel =>
      'Più economico, ma meno affidabile con foto di bassa qualità';

  @override
  String get aiAssistModelMoreItemsLabel => 'Elenca più voci da una foto';

  @override
  String get aiAssistModelCheapestLabel => 'Il più economico dell\'elenco';

  @override
  String get aiAssistModelCheaperThanRecommendedLabel =>
      'Cheaper than the recommended model';

  @override
  String get aiAssistNoKeyForProviderLabel =>
      'Nessuna chiave salvata per questo fornitore.';

  @override
  String aiAssistKeyFieldLabel(String provider) {
    return 'Chiave API $provider';
  }

  @override
  String get aiAssistKeySavedLabel => 'Chiave salvata';

  @override
  String get aiAssistRemoveKeyLabel => 'Rimuovi chiave';

  @override
  String get bulkAddReadByModelLabel => 'Letto dall\'AI — controlla ogni riga';

  @override
  String get bulkAddModelKeyRejectedLabel =>
      'IA non usata: la tua chiave API è stata rifiutata.';

  @override
  String get bulkAddModelUnsupportedLabel =>
      'IA non usata: il modello scelto non è utilizzabile.';

  @override
  String get bulkAddModelNoCreditLabel =>
      'L\'IA non è stata eseguita: il credito del tuo account provider è esaurito.';

  @override
  String get bulkAddModelInsecureServerLabel =>
      'L\'IA non è stata eseguita: indirizzo pubblico e non cifrato.';

  @override
  String get bulkAddModelTimedOutLabel =>
      'L\'IA non è stata eseguita: il tuo server non ha risposto in tempo.';

  @override
  String bulkAddWaitElapsedLabel(int seconds) {
    return 'In attesa del tuo server · $seconds s';
  }

  @override
  String get bulkAddWaitModelLoadingLabel =>
      'Il tuo server potrebbe star caricando il modello. La prima richiesta dopo un po\' di tempo può richiedere uno o due minuti: è normale.';

  @override
  String get bulkAddWaitCancelLabel => 'Annulla';

  @override
  String get bulkAddPhotoLabel => 'Leggi una foto';

  @override
  String get bulkAddPhotoDisclosureCommon =>
      'OpenNutriTracker non ne conserva alcuna copia e la foto non finisce mai nelle tue esportazioni.';

  @override
  String get bulkAddPhotoDisclosureAnthropic =>
      'La foto viene inviata ad Anthropic per riconoscere gli alimenti che contiene.';

  @override
  String bulkAddPhotoDisclosureOpenRouter(String provider) {
    return 'La foto viene inviata a OpenRouter, che la inoltra a $provider per riconoscere gli alimenti che contiene.';
  }

  @override
  String get bulkAddPhotoDisclosureOpenAI =>
      'La foto viene inviata a OpenAI per riconoscere gli alimenti che contiene. OpenAI la conserva fino a 30 giorni per il rilevamento degli abusi, e più a lungo se lo richiede la legge o se è ragionevolmente necessario per proteggere i propri servizi o terzi da danni.';

  @override
  String bulkAddPhotoDisclosureOwnServer(String host) {
    return 'La foto viene inviata a $host per riconoscere gli alimenti che contiene.';
  }

  @override
  String get bulkAddReadFromPhotoLabel =>
      'Letto da una foto — controlla ogni alimento e quantità';

  @override
  String get bulkAddPhotoUnavailableLabel =>
      'Attiva l\'assistenza AI ai pasti nelle impostazioni per leggere le foto';

  @override
  String get bulkAddPhotoKeyRejectedLabel =>
      'La tua chiave API è stata rifiutata. Controllala nelle impostazioni.';

  @override
  String get bulkAddPhotoCameraFailedLabel =>
      'Impossibile aprire la fotocamera. Controlla l\'autorizzazione della fotocamera e riprova.';

  @override
  String get bulkAddPhotoFailedLabel =>
      'Impossibile leggere la foto. Controlla la connessione e riprova.';

  @override
  String get bulkAddPhotoUnreadableLabel =>
      'Impossibile usare quell\'immagine. Prova un\'altra foto.';

  @override
  String get bulkAddPhotoUnsupportedLabel =>
      'Questo modello non può leggere le foto. Scegline un altro nelle impostazioni o digita le voci.';

  @override
  String get bulkAddPhotoNoCreditLabel =>
      'Impossibile pagare questa richiesta: il credito del tuo account provider è esaurito. Ricaricalo presso il provider, oppure inserisci gli alimenti manualmente.';

  @override
  String get bulkAddPhotoNoFoodLabel =>
      'Nessun alimento riconosciuto in questa foto. Prova un\'altra foto o digita le voci.';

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
  String get settingsHealthSyncSubtitle => 'Importa gli allenamenti';

  @override
  String healthSyncAutoImportLabel(String platform) {
    return 'Importa automaticamente gli allenamenti da $platform';
  }

  @override
  String get healthSyncKcalMultiplierLabel =>
      'Credito calorico degli allenamenti';

  @override
  String get healthSyncKcalMultiplierSubtitle =>
      'Il corpo di solito compensa l’attività fisica bruciando meno calorie nel resto della giornata. Con il 100% ogni caloria dell’allenamento viene accreditata sull’obiettivo giornaliero.';

  @override
  String healthSyncKcalMultiplierValueLabel(int percent) {
    return '$percent%';
  }

  @override
  String healthSyncSuggestedLabel(int percent) {
    return 'Consigliato per te: $percent%';
  }

  @override
  String get healthSyncImportNowLabel => 'Importa ora';

  @override
  String healthSyncLastImportLabel(String time) {
    return 'Ultima importazione: $time';
  }

  @override
  String get healthSyncNeverImportedLabel =>
      'Nessun allenamento importato finora';

  @override
  String healthSyncImportedCountLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count allenamenti importati',
      one: '1 allenamento importato',
      zero: 'Nessun nuovo allenamento',
    );
    return '$_temp0';
  }

  @override
  String healthSyncPermissionDeniedLabel(String platform) {
    return 'Accesso a $platform non concesso. Consenti a OpenNutriTracker di leggere gli allenamenti per importarli.';
  }

  @override
  String healthSyncDisclosureTitle(String platform) {
    return 'Importare gli allenamenti da $platform?';
  }

  @override
  String healthSyncDisclosureBody(String platform) {
    return 'OpenNutriTracker leggerà i tuoi allenamenti conclusi da $platform — tipo, quando si sono svolti, quanto sono durati e l\'energia che riportano.\n\nGli allenamenti vengono inseriti nel diario come attività che puoi modificare o eliminare; l\'energia riportata aumenta l\'obiettivo calorico di quel giorno di una quota che scegli tu.';
  }

  @override
  String healthSyncDisclosureBodyFatAddendum(String platform) {
    return 'OpenNutriTracker leggerà anche l\'ultima percentuale di massa grassa registrata su $platform. Il dato sulla massa grassa serve a suggerire quale debba essere quella quota.';
  }

  @override
  String healthSyncDisclosureFooter(String platform) {
    return 'Nulla viene riscritto su $platform e nulla viene inviato altrove: resta su questo dispositivo.\n\nPuoi disattivarlo in qualsiasi momento, e da quel momento non viene letto altro.';
  }

  @override
  String get healthSyncDisclosureContinueAction => 'Continua';

  @override
  String get healthSyncUnavailableLabel =>
      'I dati sulla salute non sono disponibili su questo dispositivo. L’importazione degli allenamenti richiede Health Connect su Android o Apple Health su iOS.';

  @override
  String get sourcesEnergyCompensationTitle =>
      'Credito calorico degli allenamenti';

  @override
  String get sourcesEnergyCompensationDescription =>
      'Gli allenamenti importati vengono accreditati con un’energia inferiore a quella riportata dal dispositivo. Le persone compensano l’attività fisica bruciando meno calorie nel resto della giornata: in media circa il 28%, di più con una massa grassa elevata. Il valore consigliato deriva da questa ricerca e puoi modificarlo in Impostazioni → Sincronizzazione salute. L’energia è quella riportata dall’app o dal dispositivo che ha registrato l’allenamento, non è calcolata con la formula MET dell’app.';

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
