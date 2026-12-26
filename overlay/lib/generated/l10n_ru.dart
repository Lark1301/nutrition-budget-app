// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class SRu extends S {
  SRu([String locale = 'ru']) : super(locale);

  @override
  String get activityExample => 'напр. бег, велосипед, йога ...';

  @override
  String get activityLabel => 'Активность';

  @override
  String get addItemLabel => 'Добавить элемент:';

  @override
  String get addLabel => 'Добавить';

  @override
  String addToSectionLabel(String section) {
    return 'Add to $section';
  }

  @override
  String get additionalInfoLabelCompendium2011 =>
      'Информация предоставлена\n «Сборником\n физических активностей\n 2024»';

  @override
  String get additionalInfoLabelCustom => 'Свой продукт';

  @override
  String get additionalInfoLabelFDC => 'Подробнее на\nFoodData Central';

  @override
  String additionalInfoLabelSource(String sourceName) {
    return 'Подробнее на\n$sourceName';
  }

  @override
  String get foodSourcesAlwaysEnabledLabel => 'Всегда включено';

  @override
  String get foodSourcesHelpText =>
      'Результаты поиска приходят из этих баз продуктов. Open Food Facts обеспечивает поиск товаров и по штрихкоду и всегда включён.';

  @override
  String get machineTranslatedNameHint => 'Название переведено автоматически';

  @override
  String measureUnitBar(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'батончика',
      many: 'батончиков',
      few: 'батончика',
      one: 'батончик',
    );
    return '$_temp0';
  }

  @override
  String measureUnitBottle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'бутылки',
      many: 'бутылок',
      few: 'бутылки',
      one: 'бутылка',
    );
    return '$_temp0';
  }

  @override
  String measureUnitCan(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'банки',
      many: 'банок',
      few: 'банки',
      one: 'банка',
    );
    return '$_temp0';
  }

  @override
  String measureUnitCup(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'чашки',
      many: 'чашек',
      few: 'чашки',
      one: 'чашка',
    );
    return '$_temp0';
  }

  @override
  String measureUnitEgg(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'яйца',
      many: 'яиц',
      few: 'яйца',
      one: 'яйцо',
    );
    return '$_temp0';
  }

  @override
  String measureUnitPackage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'упаковки',
      many: 'упаковок',
      few: 'упаковки',
      one: 'упаковка',
    );
    return '$_temp0';
  }

  @override
  String measureUnitPiece(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'штуки',
      many: 'штук',
      few: 'штуки',
      one: 'штука',
    );
    return '$_temp0';
  }

  @override
  String measureUnitPortion(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'порции',
      many: 'порций',
      few: 'порции',
      one: 'порция',
    );
    return '$_temp0';
  }

  @override
  String measureUnitServing(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'порции',
      many: 'порций',
      few: 'порции',
      one: 'порция',
    );
    return '$_temp0';
  }

  @override
  String measureUnitSlice(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'кусочка',
      many: 'кусочков',
      few: 'кусочка',
      one: 'кусочек',
    );
    return '$_temp0';
  }

  @override
  String measureUnitTablespoon(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'столовой ложки',
      many: 'столовых ложек',
      few: 'столовые ложки',
      one: 'столовая ложка',
    );
    return '$_temp0';
  }

  @override
  String measureUnitTeaspoon(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'чайной ложки',
      many: 'чайных ложек',
      few: 'чайные ложки',
      one: 'чайная ложка',
    );
    return '$_temp0';
  }

  @override
  String get settingsFoodSourcesLabel => 'Базы продуктов';

  @override
  String get settingsFoodSourcesSubtitle =>
      'Выберите, откуда берутся результаты поиска продуктов';

  @override
  String get onboardingOtherOptionsLabel => 'Другие настройки';

  @override
  String get onboardingOtherOptionsSubtitle =>
      'Настройте приложение под себя — всё можно изменить позже в Настройках';

  @override
  String get additionalInfoLabelOFF => 'Подробнее на\nOpenFoodFacts';

  @override
  String get additionalInfoLabelRecipe => 'Свой рецепт';

  @override
  String get additionalInfoLabelUnknown => 'Неизвестный продукт';

  @override
  String get ageLabel => 'Возраст';

  @override
  String get allItemsLabel => 'Все';

  @override
  String get alphaVersionName => '[Альфа]';

  @override
  String get appDescription =>
      'OpenNutriTracker — бесплатный трекер калорий и нутриентов с открытым кодом, уважающий вашу приватность.';

  @override
  String get appLicenseLabel => 'Лицензия GPL-3.0';

  @override
  String get appTitle => 'OpenNutriTracker';

  @override
  String appVersionName(String versionNumber) {
    return 'Версия $versionNumber';
  }

  @override
  String get barcodeInvalidEan13CheckDigit =>
      'Похоже, этот 13-значный штрихкод введён с ошибкой: последняя цифра не совпадает с остальными';

  @override
  String get baseQuantityLabel => 'Пищевая ценность указана на';

  @override
  String get bmiInfo =>
      'Индекс массы тела (ИМТ) — показатель для классификации избыточного веса и ожирения у взрослых. Он определяется как масса тела в килограммах, делённая на квадрат роста в метрах (кг/м²).\n\nИМТ не различает жировую и мышечную массу и может вводить в заблуждение для некоторых людей.';

  @override
  String get bmiInfoClassificationSection => 'Классификация ВОЗ';

  @override
  String get bmiInfoFormulaSection => 'Формула';

  @override
  String get bmiInfoScreenTitle => 'Как рассчитывается ваш ИМТ';

  @override
  String get bmiLabel => 'ИМТ';

  @override
  String get breakfastExample => 'напр. хлопья, молоко, кофе ...';

  @override
  String get breakfastLabel => 'Завтрак';

  @override
  String get burnedLabel => 'сожжено';

  @override
  String get buttonNextLabel => 'ДАЛЕЕ';

  @override
  String get buttonResetLabel => 'Сбросить';

  @override
  String get buttonSaveLabel => 'Сохранить';

  @override
  String get buttonStartLabel => 'НАЧАТЬ';

  @override
  String get buttonYesLabel => 'ДА';

  @override
  String get calciumLabel => 'кальций';

  @override
  String get calculationsMacronutrientsDistributionLabel =>
      'Распределение макросов';

  @override
  String calculationsMacrosDistribution(
    Object pctCarbs,
    Object pctFats,
    Object pctProteins,
  ) {
    return '$pctCarbs% углеводов, $pctFats% жиров, $pctProteins% белков';
  }

  @override
  String get calculationsRecommendedLabel => '(рекомендуется)';

  @override
  String get calculationsTDEEIOM2006Label =>
      'Уравнение Института медицины (2005)';

  @override
  String get calculationsTDEELabel => 'Уравнение расчёта TDEE';

  @override
  String calorieWidgetAccessibilityLabel(String consumed, String goal) {
    return '$consumed из $goal килокалорий';
  }

  @override
  String get calorieWidgetDescription =>
      'Съеденные сегодня килокалории и Ваша цель.';

  @override
  String calorieWidgetGoalLabel(String goal) {
    return 'из $goal';
  }

  @override
  String get calorieWidgetOpenAppHint => 'Открыть приложение';

  @override
  String get caloriesProfileAveragedLabel =>
      'Усреднённый ориентир (по умолчанию)';

  @override
  String get caloriesProfileEstrogenTypicalLabel =>
      'Эстроген-типичный ориентир';

  @override
  String get caloriesProfileInfoBody =>
      'Опубликованного ориентира по калориям для небинарных людей не существует — формулы построены на мужской и женской выборках. По умолчанию мы используем среднее двух — нейтральную отправную точку, не требующую раскрывать больше о своём теле. Ползунок ккал в Настройках всегда доступен для точной настройки; это отправная точка, а не точная оценка.';

  @override
  String get caloriesProfileInfoTitle => 'Ориентир по калориям';

  @override
  String get caloriesProfileTestosteroneTypicalLabel =>
      'Тестостерон-типичный ориентир';

  @override
  String get carbohydrateLabel => 'углеводы';

  @override
  String get carbsLabel => 'углеводы';

  @override
  String get carbsLabelShort => 'у';

  @override
  String get cholesterolLabel => 'холестерин';

  @override
  String get chooseWeeklyWeightGoalLabel => 'Темп изменения веса в неделю';

  @override
  String get chooseWeightGoalLabel => 'Выберите цель по весу';

  @override
  String get clearOffCacheConfirmContent =>
      'Удаляет локально сохранённые результаты поиска и сканирования из Open Food Facts и FDC. Кэш восстановится автоматически по мере поиска и сканирования продуктов. На ваши свои продукты это не влияет.';

  @override
  String get clearOffCacheConfirmTitle => 'Очистить кэш?';

  @override
  String get clearOffCacheLabel => 'Очистить кэш';

  @override
  String clearOffCacheSubtitle(int count, String size) {
    return '$count элемент(ов) · $size';
  }

  @override
  String get cmLabel => 'см';

  @override
  String get codeCopiedLabel => 'Код скопирован';

  @override
  String get copyCodeLabel => 'Скопировать код';

  @override
  String get copyDialogTitle => 'В какой приём пищи скопировать?';

  @override
  String get copyOrDeleteTimeDialogContent =>
      'С помощью «Скопировать на сегодня» можно скопировать приём пищи на сегодня. С помощью «Удалить» можно удалить его.';

  @override
  String get copyOrDeleteTimeDialogTitle => 'Что вы хотите сделать?';

  @override
  String get createCustomDialogContent => 'Создать свой продукт?';

  @override
  String get createCustomDialogTitle => 'Создать свой продукт?';

  @override
  String get createRecipeTitle => 'Создать рецепт';

  @override
  String get csvImportContributeOffAndroidLink => 'Android';

  @override
  String get csvImportContributeOffIosLink => 'iOS';

  @override
  String get csvImportContributeOffPrefix =>
      'Есть штрихкод? Помогите всем — добавьте продукт в Open Food Facts:';

  @override
  String get csvImportErrorLabel =>
      'Не удалось прочитать CSV-файл. Проверьте формат и попробуйте снова.';

  @override
  String csvImportPartialLabel(int imported, int skipped) {
    return 'Импортировано $imported приём(ов) пищи; $skipped строк(и) пропущено из-за некорректных данных.';
  }

  @override
  String csvImportSuccessLabel(int count) {
    return 'Импортировано $count приём(ов) пищи.';
  }

  @override
  String get customActivityDescription =>
      'Введите сожжённые калории напрямую — для тренировок, которых нет в списке, или показаний фитнес-трекера';

  @override
  String get customActivityDescriptionKj =>
      'Введите сожжённые килоджоули напрямую — для тренировок, которых нет в списке, или показаний фитнес-трекера';

  @override
  String get customActivityKcalHint => 'напр. 250';

  @override
  String get customActivityKcalLabel => 'Сожжено калорий';

  @override
  String get customActivityName => 'Своя активность';

  @override
  String get customActivityNameFieldHint =>
      'напр. Вечерняя поездка на велосипеде';

  @override
  String get customActivityNameFieldLabel => 'Название (необязательно)';

  @override
  String get customActivityPickFromTemplate =>
      'Выбрать из сохранённых шаблонов';

  @override
  String get customActivitySaveAsTemplate => 'Сохранить как шаблон на будущее';

  @override
  String get customActivityTemplatesEmpty =>
      'У вас пока нет сохранённых шаблонов. Отметьте «Сохранить как шаблон на будущее», чтобы запомнить активность.';

  @override
  String get customMealBarcodeHint =>
      'Отсканируйте или введите штрихкод, чтобы находить этот продукт позже';

  @override
  String get customMealBarcodeInvalid =>
      'Штрихкод должен содержать от 8 до 14 цифр';

  @override
  String get customMealBarcodeLabel => 'Штрихкод';

  @override
  String get customMealBarcodeScanButton => 'Сканировать штрихкод';

  @override
  String get customMealFormAdvanced => 'Расширенно';

  @override
  String get customMealFormAdvancedHelp =>
      'Задайте размеры и значения на 100 г для точного масштабирования.';

  @override
  String get customMealFormModeLabel => 'Вид формы';

  @override
  String get customMealFormSimple => 'Просто';

  @override
  String get customMealFormSimpleHelp =>
      'Введите суммарные значения на одну порцию.';

  @override
  String customMealFormSimpleFieldHelper(String unit) {
    return '$unit в одной порции';
  }

  @override
  String get customMealsDeleteConfirmContent =>
      'Все записи в дневнике с этим продуктом также будут удалены.';

  @override
  String get customMealsDeleteConfirmTitle => 'Удалить свой продукт?';

  @override
  String get customMealsEmptyLabel => 'Своих продуктов пока не сохранено.';

  @override
  String get dailyKcalAdjustmentLabel => 'Дневная корректировка ккал:';

  @override
  String get dailyKjAdjustmentLabel => 'Дневная корректировка кДж:';

  @override
  String get dataCollectionLabel =>
      'Отправьте отчет о вылете, чтобы помочь исправить ошибки. Журнал еды или данные о весе не будут включены.';

  @override
  String get deleteAllLabel => 'Удалить все';

  @override
  String get settingsDeleteAllDataLabel => 'Сбросить данные профиля';

  @override
  String get settingsDeleteAllDataSubtitle =>
      'Профиль, приёмы пищи, активности, история веса и сессии голодания';

  @override
  String get settingsDeleteAllDataConfirmTitle => 'Сбросить данные профиля?';

  @override
  String get settingsDeleteAllDataConfirmContent =>
      'Это удаляет ваш профиль, питание, деятельность, историю веса и сеансы голодания только для текущего профиля. Он также удаляет любой ключ провайдера ИИ и адрес сервера, которые разделены каждым профилем на этом устройстве. Общее содержание (таможенные приемы, рецепты, шаблоны деятельности) и Open Food Facts и каталоги USDA Food Data Central не затрагиваются. Это нельзя отменить.';

  @override
  String get policyChangeNoticeTitle =>
      'Мы обновили политику конфиденциальности';

  @override
  String get policyChangeNoticeBody =>
      'Ничто в работе приложения не изменилось. Что изменилось, так это то, как много мы Вам говорим.\n\nСервисы, которые всегда получали ваши поисквые запросы, теперь явно названы. Существует новый раздел, охватывающий данные о здоровье, для импорта тренировок, который Вы можете включить. И теперь мы раскрываем приблизительное местоположение, которое наши сервера записывают вместе с запросом и держат в течение 24 часов.\n\nВаш дневник остается на вашем устройстве, как всегда.';

  @override
  String get policyChangeNoticeReadAction => 'Прочитать политику';

  @override
  String get policyChangeNoticeDismissAction => 'Понятно';

  @override
  String get settingsDeleteAllDataConfirmAction => 'Сбросить профиль';

  @override
  String get lowKcalWarningTitle => 'Эта дневная норма довольно низкая';

  @override
  String lowKcalWarningBody(int threshold) {
    return 'Большинству взрослых не стоит долго питаться менее чем на $threshold ккал в день без наблюдения врача. Прежде чем придерживаться такой низкой нормы, стоит посоветоваться со специалистом.';
  }

  @override
  String get lowKcalWarningViewDisclaimer => 'Посмотреть предупреждение';

  @override
  String deleteSelectedRecipesConfirmTitle(int count) {
    return 'Удалить $count рецепт(ов)?';
  }

  @override
  String get deleteTimeDialogContent => 'Удалить выбранный элемент?';

  @override
  String get deleteTimeDialogPluralContent =>
      'Удалить все элементы этого приёма пищи?';

  @override
  String get deleteTimeDialogPluralTitle => 'Удалить элементы?';

  @override
  String get deleteTimeDialogTitle => 'Удалить элемент?';

  @override
  String get dialogCancelLabel => 'ОТМЕНА';

  @override
  String get dialogCopyLabel => 'Скопировать на сегодня';

  @override
  String get dialogDeleteLabel => 'УДАЛИТЬ';

  @override
  String get dialogOKLabel => 'ОК';

  @override
  String get diaryFutureDateWarning => 'Вы редактируете будущую дату';

  @override
  String get diaryLabel => 'Дневник';

  @override
  String diaryMealKcalConsumedOfTarget(String consumed, String target) {
    return '$consumed / $target ккал';
  }

  @override
  String get diaryNutrientPanelDataDisclaimer =>
      'Здесь суммируются только нутриенты, отслеженные в занесённых приёмах пищи. Приём пищи без указанного значения не вносит вклад в этот нутриент — поэтому итоги могут быть занижены.';

  @override
  String get diaryNutrientPanelTitle => 'Нутриенты сегодня';

  @override
  String get driPanelInfoTitle => 'Рекомендуемая норма потребления';

  @override
  String get driPanelInfoBody =>
      'Эти нормы взяты из справочника рекомендуемых норм потребления IOM для взрослых и зависят от возраста и пола. Это ориентир, а не цель — ваши личные потребности могут отличаться.';

  @override
  String get driPanelInfoLinkLabel => 'Источник: IOM Dietary Reference Intakes';

  @override
  String driPanelReferenceLabel(String value) {
    return 'норма $value';
  }

  @override
  String get diarySortByCarbs => 'Углеводы (по убыванию)';

  @override
  String get diarySortByFat => 'Жиры (по убыванию)';

  @override
  String get diarySortByKcal => 'Калории (по убыванию)';

  @override
  String get diarySortByLabel => 'Сортировать по';

  @override
  String get diarySortByProtein => 'Белки (по убыванию)';

  @override
  String get diarySortByTime => 'Время добавления';

  @override
  String get dinnerExample => 'напр. суп, курица, вино ...';

  @override
  String get dinnerLabel => 'Ужин';

  @override
  String get discardChangesConfirmLabel => 'Отменить';

  @override
  String get discardChangesContent => 'Несохранённые изменения будут потеряны.';

  @override
  String get discardChangesTitle => 'Отменить изменения?';

  @override
  String get disclaimerAcknowledgeLabel => 'Я понимаю';

  @override
  String get disclaimerText =>
      'OpenNutriTracker не является медицинским приложением. Все предоставленные данные не проверены и должны использоваться с осторожностью. Пожалуйста, придерживайтесь здорового образа жизни и консультируйтесь со специалистом при возникновении проблем. Использование во время болезни, беременности или лактации не рекомендуется. Рецензируемые источники для каждого расчёта доступны по значку информации на главном экране или экране профиля.';

  @override
  String get downloadSampleCsvAction => 'Пример приёмов пищи (csv)';

  @override
  String get downloadSampleJsonAction => 'Пример приёмов пищи (json)';

  @override
  String get downloadSampleRecipesCsvAction => 'Пример рецептов (csv)';

  @override
  String get downloadSampleRecipesJsonAction => 'Пример рецептов (json)';

  @override
  String get duplicateMealDialogContent =>
      'Этот продукт уже добавлен в этот приём пищи сегодня. Добавить ещё раз?';

  @override
  String get duplicateRecipeLabel => 'Дублировать';

  @override
  String get duplicateRecipeNameSuffix => '(копия)';

  @override
  String get editItemDialogTitle => 'Изменить элемент';

  @override
  String get editMealLabel => 'Изменить приём пищи';

  @override
  String get editRecipeTitle => 'Изменить рецепт';

  @override
  String get energyLabel => 'энергия';

  @override
  String get energyLeftLabel => 'осталось';

  @override
  String get energyTooMuchLabel => 'превышено';

  @override
  String get energyUnitKcalLabel => 'Килокалории (ккал)';

  @override
  String get energyUnitKjLabel => 'Килоджоули (кДж)';

  @override
  String get errorFetchingProductData =>
      'Ошибка при получении данных о продукте';

  @override
  String get errorLoadingActivities => 'Ошибка при загрузке активностей';

  @override
  String get errorLoadingFavourites => 'Ошибка при загрузке избранного';

  @override
  String get errorMealSave =>
      'Ошибка при сохранении приёма пищи. Проверьте правильность введённых данных.';

  @override
  String get errorOpeningBrowser => 'Ошибка при открытии браузера';

  @override
  String get errorOpeningEmail => 'Ошибка при открытии почтового приложения';

  @override
  String get errorProductNotFound => 'Продукт не найден';

  @override
  String get exportAction => 'Экспорт';

  @override
  String get exportImportAppDataLabel => 'Экспорт / импорт данных приложения';

  @override
  String get exportImportCsvRecipesNote =>
      'CSV сохраняет активности, дневник питания и отслеженные дни. Рецепты и прикреплённые фото доступны только в JSON — переключитесь на JSON, если хотите сохранить их в резервной копии.';

  @override
  String get exportImportDescription =>
      'Вы можете экспортировать данные приложения в zip-файл и импортировать их позже. Это полезно для резервного копирования или переноса на другое устройство.\n\nПриложение не использует облачные сервисы для хранения ваших данных.';

  @override
  String get exportImportErrorLabel => 'Ошибка экспорта / импорта';

  @override
  String get exportImportErrorUnreadableLabel =>
      'Не удалось прочитать выбранный файл. Выберите .zip бэкап, который экспортировал OpenNutriTracker.';

  @override
  String get exportImportErrorWriteFailedLabel =>
      'Не удалось сохранить файл по выбранному пути. Попробуйте другую папку.';

  @override
  String get exportImportSuccessLabel => 'Экспорт / импорт выполнены успешно';

  @override
  String get fatLabel => 'жиры';

  @override
  String get fatLabelShort => 'ж';

  @override
  String get favouriteAddTooltip => 'Добавить в избранное';

  @override
  String get favouriteRemoveTooltip => 'Убрать из избранного';

  @override
  String get favouritesEmptySubtitle =>
      'Нажмите на звезду на любом продукте или еде, чтобы сохранить здесь, под рукой.';

  @override
  String get favouritesEmptyTitle => 'Пока в избранном пусто';

  @override
  String get favouritesLabel => 'Избранное';

  @override
  String get fiberLabel => 'клетчатка';

  @override
  String get flOzUnit => 'жидк.унц.';

  @override
  String get ftLabel => 'фут';

  @override
  String get inLabel => 'дюйм';

  @override
  String get genderFemaleLabel => 'женский';

  @override
  String get genderLabel => 'Пол';

  @override
  String get genderMaleLabel => 'мужской';

  @override
  String get genderNonBinaryLabel => 'небинарный';

  @override
  String get goalGainWeight => 'Набрать вес';

  @override
  String get goalLabel => 'Цель';

  @override
  String get goalLoseWeight => 'Сбросить вес';

  @override
  String get goalMaintainWeight => 'Поддерживать вес';

  @override
  String get gramMilliliterUnit => 'г/мл';

  @override
  String get gramUnit => 'г';

  @override
  String get heightLabel => 'Рост';

  @override
  String get homeLabel => 'Главная';

  @override
  String get homeFirstMealHint =>
      'Нажмите +, чтобы добавить первый приём пищи или активность';

  @override
  String get homeDemoBannerLabel => 'Вы просматриваете демо-данные';

  @override
  String get homeDemoBannerAction => 'Настроить свой профиль';

  @override
  String get homeDemoBannerConfirmTitle => 'Настроить свой профиль?';

  @override
  String get homeDemoBannerConfirmContent =>
      'Демо-данные будут удалены, и вы настроите свой профиль. Отменить это нельзя.';

  @override
  String get homeDemoBannerConfirmAction => 'Продолжить';

  @override
  String get trendsDailyAverageLabel => 'Среднее в день';

  @override
  String get trendsLabel => 'Тенденции';

  @override
  String get youLabel => 'Вы';

  @override
  String get trendsCaloriesLabel => 'Калории';

  @override
  String get trendsEnergyCompositionLabel => 'Daily energy composition';

  @override
  String get alcoholLabel => 'Alcohol';

  @override
  String get trendsEnergyCompositionNote =>
      'Converted from grams: protein/carbs 4, fat 9, alcohol 7 kcal/g, so totals can differ from recorded energy. Gaps are days with no record, not zero intake.';

  @override
  String get trendsDaysOnTrack => 'дней в норме на этой неделе';

  @override
  String get trendsDayStreakLabel => 'дней подряд';

  @override
  String get trendsBestStreakLabel => 'лучший результат';

  @override
  String get trendsPerWeekSuffix => '/неделю';

  @override
  String get trendsWeeksToGoalLabel => 'недель до цели';

  @override
  String get trendsWaterLabel => 'Вода';

  @override
  String get importAction => 'Импорт';

  @override
  String get importActivityConfirmContent =>
      'Эти активности будут добавлены на сегодня.';

  @override
  String importActivityConfirmTitle(int count) {
    return 'Импортировать $count активностей?';
  }

  @override
  String get importActivityLabel => 'Импортировать тренировку';

  @override
  String get importActivitySuccessLabel => 'Тренировка импортирована';

  @override
  String get importCustomFoodDataDescription =>
      'Импортируйте свои продукты из CSV-файла или вставив JSON. Скачайте пример, чтобы увидеть ожидаемый формат и обязательные поля.';

  @override
  String get importCustomFoodDataLabel => 'Импорт своих продуктов';

  @override
  String importMealConfirmContent(String mealType) {
    return 'Эти элементы будут добавлены в $mealType.';
  }

  @override
  String importMealConfirmTitle(int count) {
    return 'Импортировать $count элемент(ов)?';
  }

  @override
  String get importMealErrorLabel => 'Неверный QR-код';

  @override
  String get importMealLabel => 'Импортировать приём пищи';

  @override
  String get sharedMealParseLabel => 'Parse';

  @override
  String get sharedMealInvalidCodeLabel => 'Enter a valid shared meal code.';

  @override
  String get sharedMealUnnamedLabel => 'Продукт без имени';

  @override
  String get sharedMealUnavailableLabel =>
      'Недоступно — этот элемент будет пропущен.';

  @override
  String get sharedMealTotalLabel => 'Итого';

  @override
  String get sharedMealPartialTotalLabel => 'Итого (неполный)';

  @override
  String get importMealSuccessLabel => 'Приём пищи импортирован';

  @override
  String get importMealsCsvAction => 'Импорт приёмов пищи (csv)';

  @override
  String get importMealsJsonAction => 'Импорт приёмов пищи (json)';

  @override
  String importOffFetchFailedLabel(int count) {
    return 'Не удалось загрузить $count элемент(ов) из OpenFoodFacts.';
  }

  @override
  String importRecipeConfirmContent(int count) {
    return 'Импортировать этот рецепт с $count ингредиент(ами)?';
  }

  @override
  String get importRecipeErrorLabel => 'Не удалось распознать код рецепта';

  @override
  String get importRecipeLabel => 'Импортировать рецепт';

  @override
  String get importRecipeSuccessLabel => 'Рецепт импортирован';

  @override
  String get importRecipesCsvAction => 'Импорт рецептов (csv)';

  @override
  String get importRecipesJsonAction => 'Импорт рецептов (json)';

  @override
  String get inconsistentNutritionWarningBody =>
      'Значения не сходятся — введённые калории не соответствуют энергии из углеводов, жиров и белков ниже. Сохранить как есть или проверить ещё раз?';

  @override
  String get inconsistentNutritionWarningEdit => 'Проверить ещё раз';

  @override
  String get inconsistentNutritionWarningSaveAnyway => 'Сохранить как есть';

  @override
  String get inconsistentNutritionWarningTitle => 'Числа не сходятся';

  @override
  String get infoAddedActivityLabel => 'Добавлена новая активность';

  @override
  String get infoAddedIntakeLabel => 'Добавлен новый приём пищи';

  @override
  String get ironLabel => 'железо';

  @override
  String get itemDeletedSnackbar => 'Элемент удалён';

  @override
  String get itemUpdatedSnackbar => 'Элемент обновлён';

  @override
  String get kcalGoalInfoActivityExplanation =>
      'Калории, сожжённые в занесённых активностях, добавляются сверх вашей цели, поэтому запланированный дефицит или профицит остаётся прежним в дни тренировок.';

  @override
  String get kcalGoalInfoActivitySection => 'Шаг 4 · Сегодняшняя активность';

  @override
  String get kcalGoalInfoAdjustmentExplanationFlat =>
      'Ваша цель по весу задаёт фиксированную дневную корректировку: −500 ккал для похудения, +500 ккал для набора, 0 для поддержания.';

  @override
  String get kcalGoalInfoAdjustmentExplanationWeekly =>
      'Ваш недельный темп задаёт дневную корректировку. 1 кг жировой массы хранит около 7700 ккал, поэтому каждый кг в неделю сдвигает цель примерно на 1100 ккал в день.';

  @override
  String get kcalGoalInfoAdjustmentSection =>
      'Шаг 2 · Корректировка по цели веса';

  @override
  String get kcalGoalInfoAppliedAdjustmentLabel => 'Применённая корректировка';

  @override
  String get kcalGoalInfoAveragedNote =>
      'При усреднённом ориентире ваш TDEE — это среднее значение между мужским и женским ориентирами.';

  @override
  String get kcalGoalInfoBaseAdjustmentLabel => 'Корректировка цели';

  @override
  String get kcalGoalInfoEstimateNote =>
      'Все формулы — это оценки на уровне популяции, индивидуальные потребности отличаются. Ваша цель — отправная точка, а не медицинская рекомендация.';

  @override
  String get kcalGoalInfoFemaleReferenceLabel => 'Женский ориентир';

  @override
  String get kcalGoalInfoInputsSection => 'Ваши данные';

  @override
  String get kcalGoalInfoIntro =>
      'Ваша дневная норма калорий рассчитывается по опубликованным научным уравнениям, используя только значения ниже. На этой странице показано каждое число, влияющее на сегодняшнюю норму.';

  @override
  String get kcalGoalInfoLearnMoreLabel => 'Полная документация по расчёту';

  @override
  String get kcalGoalInfoMacroExplanation =>
      'Ваша норма калорий делится на углеводы, жиры и белки по вашему распределению макросов (по умолчанию: 60% углеводов, 25% жиров, 15% белков — можно изменить в Настройках). Граммовые нормы следуют из энергетической плотности: углеводы и белки дают 4 ккал на грамм, жиры — 9 ккал на грамм.';

  @override
  String get kcalGoalInfoMacroSection => 'Распределение макронутриентов';

  @override
  String get kcalGoalInfoMaleReferenceLabel => 'Мужской ориентир';

  @override
  String get kcalGoalInfoManualExplanation =>
      'Фиксированная поправка, которую вы задаёте сами в Настройках, если знаете, что ваши потребности отличаются от оценки.';

  @override
  String get kcalGoalInfoManualSection => 'Шаг 3 · Ручная корректировка';

  @override
  String get kcalGoalInfoPaRowLabel => 'Коэффициент активности (PA)';

  @override
  String get kcalGoalInfoPalRowLabel => 'Уровень физической активности (PAL)';

  @override
  String get kcalGoalInfoResultSection => 'Сегодняшняя норма калорий';

  @override
  String get kcalGoalInfoTaperNote =>
      'Так как включено плавное снижение к целевому весу, корректировка уменьшается по мере приближения к цели (полный эффект при разнице более 5 кг, поддержание в пределах 1 кг).';

  @override
  String get kcalGoalInfoTdeeExplanation =>
      'Ваш общий дневной расход энергии (TDEE) — энергия, которую вы тратите за обычный день — оценивается по уравнению IOM 2005 на основе возраста, веса, роста и уровня активности.';

  @override
  String get kcalGoalInfoTdeeResultLabel => 'Ваш TDEE';

  @override
  String get kcalGoalInfoTdeeSection => 'Шаг 1 · Энергия поддержания (TDEE)';

  @override
  String get kcalLabel => 'ккал';

  @override
  String get kcalLeftLabel => 'ккал осталось';

  @override
  String get kcalTooMuchLabel => 'ккал превышено';

  @override
  String get kgLabel => 'кг';

  @override
  String get kjLabel => 'кДж';

  @override
  String get hourShortLabel => 'h';

  @override
  String get minuteShortLabel => 'мин';

  @override
  String get lbsLabel => 'фунт';

  @override
  String get stLabel => 'стоун';

  @override
  String get lunchExample => 'напр. пицца, салат, рис ...';

  @override
  String get lunchLabel => 'Обед';

  @override
  String get macroDistributionLabel => 'Распределение макронутриентов:';

  @override
  String get magnesiumLabel => 'магний';

  @override
  String get mealBrandsLabel => 'Бренды';

  @override
  String get mealCarbsLabel => 'Углеводы';

  @override
  String mealDetailCurrentSelectionLabel(String kcal) {
    return '(+$kcal ккал текущий выбор)';
  }

  @override
  String mealDetailDayTotalLabel(String consumed, String goal) {
    return 'Итого за день: $consumed / $goal';
  }

  @override
  String get mealEnergyLabel => 'Энергия';

  @override
  String get mealFatLabel => 'Жиры';

  @override
  String get mealImageLabel => 'Добавить фото';

  @override
  String get mealImagePickFromGallery => 'Выбрать из галереи';

  @override
  String get mealImageRemove => 'Удалить фото';

  @override
  String get mealImageReplace => 'Заменить фото';

  @override
  String get mealImageTakePhoto => 'Сделать фото';

  @override
  String get mealKcalLabel => 'ккал';

  @override
  String get mealNameLabel => 'Название продукта';

  @override
  String get mealNameValidationError =>
      'Название должно содержать хотя бы одну букву';

  @override
  String mealNutrientsPerQtyLabel(String qty, String unit) {
    return 'На $qty $unit';
  }

  @override
  String get mealNutrientsTotalLabel => 'Общее количество';

  @override
  String get mealPatternFiveSmall => 'Пять малых приёмов';

  @override
  String get mealPatternMediterranean => 'Средиземноморский';

  @override
  String get mealPatternOmad => 'OMAD (одно блюдо в день)';

  @override
  String get mealPatternPresetsLabel => 'Быстрые шаблоны';

  @override
  String get mealPatternStandard => 'Стандартный';

  @override
  String get mealPatternTwoMeal => 'Два приёма пищи';

  @override
  String get mealProteinLabel => 'Белки';

  @override
  String get mealSizeLabel => 'Размер упаковки';

  @override
  String get mealSizeLabelImperial => 'Размер упаковки (унц./жидк.унц.)';

  @override
  String get mealUnitLabel => 'Единица измерения';

  @override
  String get micronutrientsLabel => 'Микронутриенты';

  @override
  String get milliliterUnit => 'мл';

  @override
  String get missingProductInfo =>
      'У продукта не хватает данных о калорийности или макронутриентах';

  @override
  String missingProductInfoFields(String fields) {
    return 'Missing: $fields';
  }

  @override
  String get monounsaturatedFatLabel => 'мононенасыщенные жиры';

  @override
  String get newCustomMealLabel => 'Новый свой продукт';

  @override
  String get niacinLabel => 'ниацин (B3)';

  @override
  String get noActivityRecentlyAddedLabel =>
      'Активности недавно не добавлялись';

  @override
  String get noMealsRecentlyAddedLabel => 'Приёмы пищи недавно не добавлялись';

  @override
  String get noResultsFound => 'Ничего не найдено';

  @override
  String get noResultsSubtitle =>
      'Продукты по поиску не найдены. Попробуйте другое название, отсканируйте штрих-код или создайте свой.';

  @override
  String get noResultsScanBarcode => 'Сканировать штрихкод';

  @override
  String get noResultsCreateCustomFood => 'Создать свой продукт';

  @override
  String get noResultsSearchAll => 'Поиск везде';

  @override
  String get partialResultsNotice =>
      'Один из источников данных не ответил. Некоторые результаты могут отсутствовать.';

  @override
  String get partialResultsAllSourcesDownNotice =>
      'Ни один онлайн источник данных не ответил. Показаны только сохраненные продукты.';

  @override
  String get notAvailableLabel => 'Н/Д';

  @override
  String get nothingAddedLabel => 'Ничего не добавлено';

  @override
  String get notificationsDailyReminderBody =>
      'Не забудьте занести сегодняшние приёмы пищи!';

  @override
  String get notificationsDailyReminderChannelName => 'Ежедневные напоминания';

  @override
  String get notificationsDailyReminderChannelDescription =>
      'Ежедневное напоминание о занесении приёмов пищи';

  @override
  String get notificationsDailyReminderTitle => 'OpenNutriTracker';

  @override
  String get notificationsPermissionDeniedSnack =>
      'В разрешении на уведомления отказано.';

  @override
  String get nutrientPanelAllHiddenLabel =>
      'Все нутриенты скрыты — включите нужные в Настройках → Нутриенты.';

  @override
  String get nutrientPanelLimitLabel => 'лимит';

  @override
  String get nutrientPanelDayLabel => 'День';

  @override
  String get nutrientPanelWeekLabel => 'Неделя';

  @override
  String get nutritionInfoLabel => 'Информация о пищевой ценности';

  @override
  String get nutritionalStatusNormalWeight => 'Норма';

  @override
  String get nutritionalStatusObeseClassI => 'Ожирение I степени';

  @override
  String get nutritionalStatusObeseClassII => 'Ожирение II степени';

  @override
  String get nutritionalStatusObeseClassIII => 'Ожирение III степени';

  @override
  String get nutritionalStatusPreObesity => 'Предожирение';

  @override
  String get nutritionalStatusRiskAverage => 'Средний';

  @override
  String get nutritionalStatusRiskIncreased => 'Повышенный';

  @override
  String nutritionalStatusRiskLabel(String riskValue) {
    return 'Риск сопутствующих заболеваний: $riskValue';
  }

  @override
  String get nutritionalStatusRiskLow =>
      'Низкий \n(но риск других \nклинических проблем повышен)';

  @override
  String get nutritionalStatusRiskModerate => 'Умеренный';

  @override
  String get nutritionalStatusRiskSevere => 'Высокий';

  @override
  String get nutritionalStatusRiskVerySevere => 'Очень высокий';

  @override
  String get nutritionalStatusUnderweight => 'Недостаточный вес';

  @override
  String get offDisclaimer =>
      'Данные, предоставляемые этим приложением, получены из базы Open Food Facts. Не может быть гарантирована точность, полнота или достоверность предоставленной информации. Данные предоставляются «как есть», и первоисточник данных (Open Food Facts) не несёт ответственности за любой ущерб, возникший в результате использования этих данных.';

  @override
  String get onboardingActivityQuestionSubtitle =>
      'Насколько вы активны? (без учёта тренировок)';

  @override
  String get onboardingAdultEquationNotice =>
      'Цели калорий рассчитаны с помощью уравнений для взрослых. В возрасте до 19, проконсультируйтесь с врачом или диетологом.';

  @override
  String get onboardingBirthdayHint => 'Введите дату';

  @override
  String get onboardingBirthdayQuestionSubtitle => 'Когда у вас день рождения?';

  @override
  String get onboardingBlockedActivitySnack =>
      'Выберите уровень вашей активности, чтобы продолжить';

  @override
  String get onboardingBlockedBodySnack =>
      'Введите корректные рост и вес, чтобы продолжить';

  @override
  String get onboardingBlockedDemoPolicySnack =>
      'Примите политику конфиденциальности, чтобы попробовать демо';

  @override
  String get onboardingBlockedGoalSnack =>
      'Выберите целевой вес, чтобы продолжить';

  @override
  String get onboardingBlockedOverviewSnack =>
      'Некоторые детали отсутствуют. Вернитесь и завершите предыдущие шаги.';

  @override
  String get onboardingBlockedPolicySnack =>
      'Прмите политику конфеденциальности, чтобы продолжить';

  @override
  String get onboardingBlockedProfileSnack =>
      'Введите пол и дату рождения, чтобы продолжить';

  @override
  String get onboardingEnterBirthdayLabel => 'Дата рождения';

  @override
  String get onboardingGenderQuestionSubtitle => 'Какой у вас пол?';

  @override
  String get onboardingGoalQuestionSubtitle =>
      'Какая у вас сейчас цель по весу?';

  @override
  String onboardingFoodSourcesEnabledCount(int enabled, int total) {
    return '$enabled из $total включены';
  }

  @override
  String get onboardingGoalSuggestedBadge => 'Предлагаем';

  @override
  String onboardingGoalSuggestionBmi(String bmi, String status) {
    return 'Ваш ИМТ $bmi — ВОЗ: $status.';
  }

  @override
  String get onboardingGoalSuggestionTarget =>
      'На основе введенного целевого веса.';

  @override
  String get onboardingHeightExampleHintCm => 'напр. 170';

  @override
  String get onboardingHeightExampleHintFt => 'напр. 5.8';

  @override
  String get onboardingHeightQuestionSubtitle => 'Какой у вас сейчас рост?';

  @override
  String onboardingHealthyRangeApply(String weight) {
    return 'Использовать $weight';
  }

  @override
  String onboardingHealthyRangeLabel(String height, String range) {
    return 'Здоровый диапазон для $height: $range';
  }

  @override
  String get onboardingHealthyRangeSource => 'ВОЗ, ИМТ 18.5–24.9';

  @override
  String get onboardingImplausibleChange => 'Изменить';

  @override
  String onboardingImplausibleHeightBody(String value) {
    return '$value необычный рост. Оставить?';
  }

  @override
  String get onboardingImplausibleKeep => 'Оставить';

  @override
  String get onboardingImplausibleTitle => 'Перепроверьте значение';

  @override
  String onboardingImplausibleWeightBody(String value) {
    return '$value необычный вес. Оставить?';
  }

  @override
  String get onboardingIntroDescription =>
      'Для начала приложению нужна некоторая информация о вас, чтобы рассчитать вашу дневную норму калорий.\nВся информация о вас надёжно хранится на вашем устройстве.';

  @override
  String get onboardingIntroSourcesLinkLabel =>
      'Прочитать источники наших медицинских расчётов';

  @override
  String get onboardingKcalPerDayLabel => 'ккал в день';

  @override
  String get onboardingKjPerDayLabel => 'кДж в день';

  @override
  String get onboardingNonBinaryDisclaimer =>
      'Опубликованного ориентира по калориям для небинарных людей не существует, поэтому по умолчанию мы используем среднее мужской и женской формул — отправную точку, а не точную оценку. Вы можете точно настроить это в любой момент в Настройках → Расчёты.';

  @override
  String get onboardingOverviewLabel => 'Обзор';

  @override
  String get onboardingSaveUserError => 'Неверные данные, попробуйте снова';

  @override
  String get onboardingTargetWeightHintOptional => 'Необязательно';

  @override
  String get onboardingTargetWeightSubtitle =>
      'Есть ли вес, к которому вы стремитесь? Можно оставить пустым или изменить позже в Профиле.';

  @override
  String get onboardingTryDemoLabel => 'Попробовать демо';

  @override
  String get onboardingTryDemoSubtitle =>
      'Пропустить настройку и изучить приложение на примерных данных. Сначала примите политику конфиденциальности.';

  @override
  String get onboardingTryDemoDisclaimer =>
      'Используются только вымышленные примерные данные. Отчёты о сбоях остаются выключенными, пока вы их не включите. Примерные фото и поиск продуктов могут использовать сеть.';

  @override
  String get onboardingTryDemoError =>
      'Не удалось настроить демо-режим. Попробуйте снова.';

  @override
  String get onboardingWeightExampleHintKg => 'напр. 60';

  @override
  String get onboardingWeightExampleHintLbs => 'напр. 132';

  @override
  String get onboardingWeightQuestionSubtitle => 'Какой у вас сейчас вес?';

  @override
  String get onboardingFoodUnitsSubtitle => 'Как вы заносите еду и напитки';

  @override
  String get onboardingWelcomeLabel => 'Добро пожаловать в';

  @override
  String get onboardingWrongHeightLabel => 'Введите корректный рост';

  @override
  String get onboardingWrongWeightLabel => 'Введите корректный вес';

  @override
  String get onboardingYourGoalLabel => 'Ваша норма калорий:';

  @override
  String get onboardingYourMacrosGoalLabel => 'Ваши цели по макронутриентам:';

  @override
  String onboardingPageProgressSemantic(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String onboardingMacrosChangeLaterHint(String category, String item) {
    return 'You can change these later in Settings → $category → $item.';
  }

  @override
  String get ozUnit => 'унц.';

  @override
  String get paActiveVideoGames => 'активные видеоигры';

  @override
  String get paActiveVideoGamesDesc =>
      'Wii Sports, Dance Dance Revolution, общее';

  @override
  String get paAmericanFootballGeneral => 'Американский футбол';

  @override
  String get paAmericanFootballGeneralDesc => 'тач, флаг, общее';

  @override
  String get paArcheryGeneral => 'стрельба из лука';

  @override
  String get paArcheryGeneralDesc => 'не охота';

  @override
  String get paAutoRacing => 'автогонки';

  @override
  String get paAutoRacingDesc => 'открытые колёса';

  @override
  String get paBackpackingGeneral => 'поход с рюкзаком';

  @override
  String get paBackpackingGeneralDesc => 'общее';

  @override
  String get paBadmintonGeneral => 'бадминтон';

  @override
  String get paBadmintonGeneralDesc =>
      'любительские одиночные и парные игры, общее';

  @override
  String get paBasketballGeneral => 'баскетбол';

  @override
  String get paBasketballGeneralDesc => 'общее';

  @override
  String get paBicyclingGeneral => 'велосипед';

  @override
  String get paBicyclingGeneralDesc => 'общее';

  @override
  String get paBicyclingMountainGeneral => 'горный велосипед';

  @override
  String get paBicyclingMountainGeneralDesc => 'общее';

  @override
  String get paBicyclingStationaryGeneral => 'велотренажёр';

  @override
  String get paBicyclingStationaryGeneralDesc => 'общее';

  @override
  String get paBilliardsGeneral => 'бильярд';

  @override
  String get paBilliardsGeneralDesc => 'общее';

  @override
  String get paBowlingGeneral => 'боулинг';

  @override
  String get paBowlingGeneralDesc => 'общее';

  @override
  String get paBoxingBag => 'бокс (боксерская груша)';

  @override
  String get paBoxingBagDesc => 'боксёрская груша';

  @override
  String get paBoxingGeneral => 'бокс';

  @override
  String get paBoxingGeneralDesc => 'на ринге, общее';

  @override
  String get paBroomball => 'брумбол';

  @override
  String get paBroomballDesc => 'общее';

  @override
  String get paCalisthenicsGeneral => 'калистеника';

  @override
  String get paCalisthenicsGeneralDesc =>
      'лёгкая или умеренная нагрузка, общее (напр., упражнения для спины)';

  @override
  String get paCalisthenicsVigorous => 'калистеника (интенсивная)';

  @override
  String get paCalisthenicsVigorousDesc =>
      'интенсивная нагрузка (прим.: отжимания, приседания, подтягивания, прыжки, берпи)';

  @override
  String get paCanoeingGeneral => 'каноэ';

  @override
  String get paCanoeingGeneralDesc => 'гребля для удовольствия, общее';

  @override
  String get paCatch => 'футбол или бейсбол';

  @override
  String get paCatchDesc => 'игра в мяч на ловлю';

  @override
  String get paCheerleading => 'чирлидинг';

  @override
  String get paCheerleadingDesc => 'гимнастические элементы, соревновательный';

  @override
  String get paChildrenGame => 'детские игры';

  @override
  String get paChildrenGameDesc =>
      '(напр., классики, четыре квадрата, вышибалы, детская площадка, тибол, тезербол, шарики, аркадные игры), умеренная нагрузка';

  @override
  String get paCircuitTraining => 'круговая тренировка';

  @override
  String get paCircuitTrainingDesc =>
      'включая упражнения с гирей, некоторые аэробные упражнения с минимальным отдыхом, высокая интенсивность';

  @override
  String get paClimbingHillsNoLoadGeneral => 'подъём в гору без груза';

  @override
  String get paClimbingHillsNoLoadGeneralDesc => 'без груза';

  @override
  String get paCricket => 'крикет';

  @override
  String get paCricketDesc => 'бэттинг, боулинг, полевая игра';

  @override
  String get paCroquet => 'крокет';

  @override
  String get paCroquetDesc => 'общее';

  @override
  String get paCrossCountrySkiing => 'лыжи (беговые)';

  @override
  String get paCrossCountrySkiingDesc => 'беговые лыжи, общее';

  @override
  String get paCurling => 'керлинг';

  @override
  String get paCurlingDesc => 'общее';

  @override
  String get paDancingAerobicGeneral => 'аэробика';

  @override
  String get paDancingAerobicGeneralDesc => 'общее';

  @override
  String get paDancingGeneral => 'танцы';

  @override
  String get paDancingGeneralDesc =>
      'напр. диско, народные, ирландские, лайн-данс, полька, контра, кантри';

  @override
  String get paDartsWall => 'дартс';

  @override
  String get paDartsWallDesc => 'настенный или на лужайке';

  @override
  String get paDivingGeneral => 'дайвинг';

  @override
  String get paDivingGeneralDesc => 'подводное плавание, скуба-дайвинг, общее';

  @override
  String get paDivingSpringboardPlatform => 'прыжки в воду с платформы';

  @override
  String get paDivingSpringboardPlatformDesc => 'с трамплина или вышки';

  @override
  String get paEllipticalTrainer => 'эллиптический тренажёр';

  @override
  String get paFencing => 'фехтование';

  @override
  String get paFencingDesc => 'общее';

  @override
  String get paFrisbee => 'фрисби';

  @override
  String get paFrisbeeDesc => 'общее';

  @override
  String get paGeneralDesc => 'общее';

  @override
  String get paGolfGeneral => 'гольф';

  @override
  String get paGolfGeneralDesc => 'общее';

  @override
  String get paGymnasticsGeneral => 'гимнастика';

  @override
  String get paGymnasticsGeneralDesc => 'общее';

  @override
  String get paHackySack => 'хэки-сэк';

  @override
  String get paHackySackDesc => 'общее';

  @override
  String get paHandballGeneral => 'гандбол';

  @override
  String get paHandballGeneralDesc => 'общее';

  @override
  String get paHangGliding => 'дельтапланеризм';

  @override
  String get paHangGlidingDesc => 'общее';

  @override
  String get paHeadingBicycling => 'велосипед';

  @override
  String get paHeadingConditionalExercise => 'кондиционные упражнения';

  @override
  String get paHeadingDancing => 'танцы';

  @override
  String get paHeadingRunning => 'бег';

  @override
  String get paHeadingSports => 'спорт';

  @override
  String get paHeadingWalking => 'ходьба';

  @override
  String get paHeadingWaterActivities => 'водные активности';

  @override
  String get paHeadingWinterActivities => 'зимние активности';

  @override
  String get paHighIntensityIntervalExercise =>
      'высокоинтенсивная интервальная тренировка';

  @override
  String get paHighIntensityIntervalExerciseDesc => 'умеренная нагрузка';

  @override
  String get paHighIntensityIntervalExerciseVigorous =>
      'высокоинтенсивная интервальная тренировка';

  @override
  String get paHighIntensityIntervalExerciseVigorousDesc =>
      'берпи, скалолаз, прыжки из приседа, табата, высокая нагрузка';

  @override
  String get paHikingCrossCountry => 'хайкинг';

  @override
  String get paHikingCrossCountryDesc => 'по пересечённой местности';

  @override
  String get paHockeyField => 'хоккей на траве';

  @override
  String get paHockeyFieldDesc => 'общее';

  @override
  String get paHorseRidingGeneral => 'верховая езда';

  @override
  String get paHorseRidingGeneralDesc => 'общее';

  @override
  String get paIceHockeyGeneral => 'хоккей на льду';

  @override
  String get paIceHockeyGeneralDesc => 'общее';

  @override
  String get paIceSkatingGeneral => 'катание на коньках';

  @override
  String get paIceSkatingGeneralDesc => 'общее';

  @override
  String get paJaiAlai => 'хай-алай';

  @override
  String get paJaiAlaiDesc => 'общее';

  @override
  String get paJoggingGeneral => 'трусца (джоггинг)';

  @override
  String get paJoggingGeneralDesc => 'общее';

  @override
  String get paJuggling => 'жонглирование';

  @override
  String get paJugglingDesc => 'общее';

  @override
  String get paKayakingModerate => 'каякинг';

  @override
  String get paKayakingModerateDesc => 'умеренная нагрузка';

  @override
  String get paKickball => 'кикбол';

  @override
  String get paKickballDesc => 'общее';

  @override
  String get paLacrosse => 'лакросс';

  @override
  String get paLacrosseDesc => 'общее';

  @override
  String get paLawnBowling => 'боулинг на траве';

  @override
  String get paLawnBowlingDesc => 'петанк, на улице';

  @override
  String get paMartialArtsModerate => 'боевые искусства';

  @override
  String get paMartialArtsModerateDesc =>
      'разные виды, умеренный темп (напр., дзюдо, джиу-джитсу, карате, кикбоксинг, тхэквондо, тай-бо, муай-тай)';

  @override
  String get paMartialArtsSlower => 'боевые искусства (медленный темп)';

  @override
  String get paMartialArtsSlowerDesc =>
      'разные виды, медленный темп, новички, отработка техники';

  @override
  String get paMotoCross => 'мотокросс';

  @override
  String get paMotoCrossDesc => 'внедорожный мотоспорт, квадроциклы, общее';

  @override
  String get paMountainClimbing => 'скалолазание';

  @override
  String get paMountainClimbingDesc => 'скалолазание или горное восхождение';

  @override
  String get paNordicWalking => 'скандинавская ходьба';

  @override
  String get paOrienteering => 'спортивное ориентирование';

  @override
  String get paOrienteeringDesc => 'общее';

  @override
  String get paPaddleBoarding => 'сапсёрфинг';

  @override
  String get paPaddleBoardingDesc => 'стоя';

  @override
  String get paPaddleBoat => 'педальная лодка';

  @override
  String get paPaddleBoatDesc => 'общее';

  @override
  String get paPaddleball => 'паддлбол';

  @override
  String get paPaddleballDesc => 'непринуждённо, общее';

  @override
  String get paPickleball => 'пиклбол';

  @override
  String get paPilates => 'пилатес';

  @override
  String get paPoloHorse => 'поло';

  @override
  String get paPoloHorseDesc => 'верхом на лошади';

  @override
  String get paRacquetball => 'рэкетбол';

  @override
  String get paRacquetballDesc => 'общее';

  @override
  String get paResistanceTraining => 'силовая тренировка';

  @override
  String get paResistanceTrainingDesc =>
      'поднятие тяжестей, свободные веса, тренажёры';

  @override
  String get paResistanceTrainingVigorous => 'силовая тренировка (интенсивная)';

  @override
  String get paResistanceTrainingVigorousDesc =>
      'высокая нагрузка, пауэрлифтинг или бодибилдинг';

  @override
  String get paRodeoSportGeneralModerate => 'родео';

  @override
  String get paRodeoSportGeneralModerateDesc => 'общее, умеренная нагрузка';

  @override
  String get paRollerbladingLight => 'роллер-блейды';

  @override
  String get paRollerbladingLightDesc => 'катание на роликовых коньках';

  @override
  String get paRopeJumpingGeneral => 'скакалка';

  @override
  String get paRopeJumpingGeneralDesc =>
      'умеренный темп, 100-120 прыжков/мин, общее, на двух ногах, простой прыжок';

  @override
  String get paRopeSkippingGeneral => 'прыжки со скакалкой';

  @override
  String get paRopeSkippingGeneralDesc => 'общее';

  @override
  String get paRowingMachine => 'гребный тренажёр';

  @override
  String get paRugbyCompetitive => 'регби';

  @override
  String get paRugbyCompetitiveDesc => 'юнион, команда, соревновательный';

  @override
  String get paRugbyNonCompetitive => 'контактный регби';

  @override
  String get paRugbyNonCompetitiveDesc => 'тач-регби, несоревновательный';

  @override
  String get paRunningGeneral => 'бег';

  @override
  String get paRunningGeneralDesc => 'общее';

  @override
  String get paSailingGeneral => 'парусный спорт';

  @override
  String get paSailingGeneralDesc =>
      'яхтинг и виндсёрфинг, буерный спорт, общее';

  @override
  String get paShuffleboard => 'шаффлборд';

  @override
  String get paShuffleboardDesc => 'общее';

  @override
  String get paSkateboardingGeneral => 'скейтбординг';

  @override
  String get paSkateboardingGeneralDesc => 'общее, умеренная нагрузка';

  @override
  String get paSkatingRoller => 'роликовые коньки';

  @override
  String get paSkatingRollerDesc => 'общее';

  @override
  String get paSkiingGeneral => 'лыжи';

  @override
  String get paSkiingGeneralDesc => 'общее';

  @override
  String get paSkiingWaterWakeboarding => 'водные лыжи';

  @override
  String get paSkiingWaterWakeboardingDesc => 'водные лыжи или вейкбординг';

  @override
  String get paSkydiving => 'прыжки с парашютом';

  @override
  String get paSkydivingDesc => 'скайдайвинг, бейс-джампинг, банджи-джампинг';

  @override
  String get paSnorkeling => 'снорклинг';

  @override
  String get paSnorkelingDesc => 'общее';

  @override
  String get paSnowShovingModerate => 'уборка снега';

  @override
  String get paSnowShovingModerateDesc => 'вручную, умеренная нагрузка';

  @override
  String get paSnowshoeing => 'снегоступы';

  @override
  String get paSoccerGeneral => 'футбол';

  @override
  String get paSoccerGeneralDesc => 'непринуждённо, общее';

  @override
  String get paSoftballBaseballGeneral => 'софтбол / бейсбол';

  @override
  String get paSoftballBaseballGeneralDesc =>
      'быстрая или медленная подача, общее';

  @override
  String get paSquashGeneral => 'сквош';

  @override
  String get paSquashGeneralDesc => 'общее';

  @override
  String get paStairTreadmillErgometer => 'Тренажер лестница';

  @override
  String get paStretching => 'растяжка';

  @override
  String get paStretchingDesc => 'лёгкая, общая';

  @override
  String get paSurfing => 'сёрфинг';

  @override
  String get paSurfingDesc => 'боди- или борд-сёрфинг, общее';

  @override
  String get paSwimmingGeneral => 'плавание';

  @override
  String get paSwimmingGeneralDesc =>
      'работа ногами на месте, умеренная нагрузка, общее';

  @override
  String get paTableTennisGeneral => 'настольный теннис';

  @override
  String get paTableTennisGeneralDesc => 'настольный теннис, пинг-понг';

  @override
  String get paTaiChiQiGongGeneral => 'тай-чи, цигун';

  @override
  String get paTaiChiQiGongGeneralDesc => 'общее';

  @override
  String get paTennisGeneral => 'теннис';

  @override
  String get paTennisGeneralDesc => 'общее';

  @override
  String get paTrackField1 => 'track and field (throws)';

  @override
  String get paTrackField1Desc =>
      '(напр., толкание ядра, метание диска, молота)';

  @override
  String get paTrackField2 => 'track and field (jumps and javelin)';

  @override
  String get paTrackField2Desc =>
      '(напр., прыжки в высоту, в длину, тройной, метание копья, прыжки с шестом)';

  @override
  String get paTrackField3 => 'track and field (hurdles)';

  @override
  String get paTrackField3Desc => '(напр., стипль-чез, барьерный бег)';

  @override
  String get paTrampolineLight => 'батут';

  @override
  String get paTrampolineLightDesc => 'любительский';

  @override
  String get paTreadmillRunning => 'бег на беговой дорожке';

  @override
  String get paTreadmillRunningDesc => 'на беговой дорожке, общее';

  @override
  String get paUnicyclingGeneral => 'одноколёсный велосипед';

  @override
  String get paUnicyclingGeneralDesc => 'общее';

  @override
  String get paVolleyballGeneral => 'волейбол';

  @override
  String get paVolleyballGeneralDesc =>
      'несоревновательный, команда 6-9 человек, общее';

  @override
  String get paWalkingForPleasure => 'ходьба';

  @override
  String get paWalkingForPleasureDesc => 'для удовольствия';

  @override
  String get paWalkingTheDog => 'выгул собаки';

  @override
  String get paWalkingTheDogDesc => 'общее';

  @override
  String get paWallyball => 'уоллибол';

  @override
  String get paWallyballDesc => 'общее';

  @override
  String get paWaterAerobics => 'водная гимнастика';

  @override
  String get paWaterAerobicsDesc => 'аквааэробика, водная калистеника';

  @override
  String get paWaterPolo => 'водное поло';

  @override
  String get paWaterPoloDesc => 'общее';

  @override
  String get paWaterVolleyball => 'водный волейбол';

  @override
  String get paWaterVolleyballDesc => 'общее';

  @override
  String get paWateraerobicsCalisthenics => 'аквааэробика';

  @override
  String get paWateraerobicsCalisthenicsDesc =>
      'аквааэробика, водная калистеника';

  @override
  String get paWrestling => 'борьба';

  @override
  String get paWrestlingDesc => 'общее';

  @override
  String get paYoga => 'йога';

  @override
  String get paYogaDesc => 'общая, хатха';

  @override
  String get palActiveDescriptionLabel =>
      'В основном стоя или ходьба на работе и активный отдых';

  @override
  String get palActiveLabel => 'Активный';

  @override
  String get palLowActiveDescriptionLabel =>
      'напр., сидя или стоя на работе и лёгкий отдых';

  @override
  String get palLowLActiveLabel => 'Слабоактивный';

  @override
  String get palSedentaryDescriptionLabel =>
      'напр., офисная работа и в основном сидячий отдых';

  @override
  String get palSedentaryLabel => 'Сидячий образ жизни';

  @override
  String get palVeryActiveDescriptionLabel =>
      'В основном ходьба, бег или переноска тяжестей на работе и активный отдых';

  @override
  String get palVeryActiveLabel => 'Очень активный';

  @override
  String get pasteCodeHint => 'Вставьте сюда код общего приёма пищи';

  @override
  String get pasteCodeLabel => 'Вставить код';

  @override
  String get per100gmlLabel => 'На 100 г/мл';

  @override
  String get perServingLabel => 'На порцию';

  @override
  String get phosphorusLabel => 'фосфор';

  @override
  String get polyunsaturatedFatLabel => 'полиненасыщенные жиры';

  @override
  String get potassiumLabel => 'калий';

  @override
  String get privacyPolicyLabel => 'Политика конфиденциальности';

  @override
  String get profileLabel => 'Профиль';

  @override
  String get profileTargetWeightClearAction => 'Очистить';

  @override
  String get profileTargetWeightLabel => 'Целевой вес';

  @override
  String get profileTargetWeightNotSetLabel => 'Не задан';

  @override
  String get profileTargetWeightReached => 'Вы достигли своей цели';

  @override
  String profileTargetWeightToGo(String value) {
    return '$value до цели';
  }

  @override
  String get profileWeightHistoryTitle => 'История веса';

  @override
  String get proteinLabel => 'белки';

  @override
  String get proteinLabelShort => 'б';

  @override
  String get quantityLabel => 'Количество';

  @override
  String quickAddAddedSnack(String mealType) {
    return 'Добавлено в $mealType';
  }

  @override
  String get quickAddBottomSheetTitle => 'Быстрое добавление';

  @override
  String get quickAddCardLabel => 'Быстрое добавление';

  @override
  String get quickAddCarbsHint => 'Углеводы (г, необязательно)';

  @override
  String get quickAddDefaultName => 'Быстрое добавление';

  @override
  String get quickAddEnergyLabelKcal => 'Энергия (ккал)';

  @override
  String get quickAddEnergyLabelKj => 'Энергия (кДж)';

  @override
  String get quickAddFatHint => 'Жиры (г, необязательно)';

  @override
  String get quickAddProteinHint => 'Белки (г, необязательно)';

  @override
  String get quickAddSubmitLabel => 'Добавить';

  @override
  String get quickAddTitleHint => 'Название';

  @override
  String get readLabel =>
      'Я прочитал(а) и принимаю политику конфиденциальности.';

  @override
  String get recentlyAddedLabel => 'Недавние';

  @override
  String get recipeAddIngredientLabel => 'Добавить ингредиент';

  @override
  String get recipeDeleteConfirmContent =>
      'Прошлые записи в дневнике с этим рецептом будут сохранены.';

  @override
  String get recipeDeleteConfirmTitle => 'Удалить рецепт?';

  @override
  String get recipeDescriptionLabel => 'Описание (необязательно)';

  @override
  String get recipeImageLabel => 'Добавить фото';

  @override
  String get recipeImagePickFromGallery => 'Выбрать из галереи';

  @override
  String get recipeImageRemove => 'Удалить фото';

  @override
  String get recipeImageReplace => 'Заменить фото';

  @override
  String get recipeImageTakePhoto => 'Сделать фото';

  @override
  String get recipeIngredientAmountLabel => 'Количество';

  @override
  String recipeIngredientCountLabel(int count) {
    return '$count ингредиент(ов)';
  }

  @override
  String get recipeIngredientUnitLabel => 'Единица';

  @override
  String get recipeIngredientsLabel => 'Ингредиенты';

  @override
  String get recipeInvalidTotalWeightLabel =>
      'Общий вес должен быть больше нуля';

  @override
  String get recipeLogCtaLabel => 'Занести этот рецепт';

  @override
  String get recipeNameLabel => 'Название рецепта';

  @override
  String get recipeNameRequiredLabel => 'Рецепту нужно название';

  @override
  String get recipeNeedsIngredientsLabel => 'Добавьте хотя бы один ингредиент';

  @override
  String get recipeNoIngredientsLabel => 'Ингредиентов пока нет';

  @override
  String get recipeNutritionPer100Label => 'На 100 г';

  @override
  String get recipeNutritionPreviewLabel => 'Пищевая ценность (всего)';

  @override
  String get recipeSaveErrorLabel => 'Не удалось сохранить рецепт.';

  @override
  String get recipeSaveForLaterDescription =>
      'Включите, чтобы сохранить этот приём пищи в списке для использования в будущем. Оставьте выключенным для разового блюда.';

  @override
  String get recipeSaveForLaterLabel => 'Сохранить на будущее';

  @override
  String get recipeSaveLabel => 'Сохранить рецепт';

  @override
  String get recipeServingsCountHelper =>
      'Позволяет заносить этот рецепт по порциям вместо граммов.';

  @override
  String get recipeServingsCountLabel => 'Порций (необязательно)';

  @override
  String get recipeTagsHelper => 'Через запятую, напр. «завтрак, веган»';

  @override
  String get recipeTagsLabel => 'Теги';

  @override
  String get recipeTotalWeightCalculatedHelper =>
      'По умолчанию — сумма ингредиентов. Жидкости приблизительно считаются как 1 мл ≈ 1 г.';

  @override
  String get recipeTotalWeightManualHelper =>
      'Введено вручную, поэтому изменение ингредиентов не изменит его.';

  @override
  String get recipeTotalWeightLabel => 'Общий вес (г)';

  @override
  String get recipeTotalWeightUseIngredientTotalButton =>
      'Использовать суммарный вес ингредиентов';

  @override
  String get recipesEmptyHint =>
      'Соберите блюдо из нескольких ингредиентов и используйте его повторно как любой другой продукт.';

  @override
  String get recipesEmptyLabel => 'Рецептов пока нет';

  @override
  String get recipesFilterAllLabel => 'Все';

  @override
  String get recipesLabel => 'Рецепты';

  @override
  String get recipesLoadErrorLabel =>
      'Не удалось загрузить рецепты. Попробуйте позже.';

  @override
  String get reportErrorDialogText => 'Сообщить разработчику об ошибке?';

  @override
  String get retryLabel => 'Повторить';

  @override
  String get saturatedFatLabel => 'насыщенные жиры';

  @override
  String get scanProductLabel => 'Сканировать продукт';

  @override
  String get scannerManualEntryButton => 'Ввести код вручную';

  @override
  String get scannerManualEntryCancel => 'Отмена';

  @override
  String get scannerManualEntryDialogTitle => 'Введите штрихкод';

  @override
  String get scannerManualEntryFieldHint => 'от 8 до 14 цифр';

  @override
  String get scannerManualEntryInvalid =>
      'Этот штрихкод выглядит некорректным. Проверьте цифры и попробуйте снова.';

  @override
  String get scannerManualEntrySubmit => 'Найти';

  @override
  String get searchDefaultLabel => 'Введите слово для поиска';

  @override
  String get searchFoodPage => 'Еда';

  @override
  String get searchLabel => 'Поиск';

  @override
  String get searchProductsPage => 'Продукты';

  @override
  String get searchResultsLabel => 'Результаты поиска';

  @override
  String get selectGenderDialogLabel => 'Выберите пол';

  @override
  String get selectHeightDialogLabel => 'Выберите рост';

  @override
  String get selectPalCategoryLabel => 'Выберите уровень активности';

  @override
  String get selectWeightDialogLabel => 'Выберите вес';

  @override
  String selectionCountLabel(int count) {
    return 'выбрано: $count';
  }

  @override
  String get sendCrashReports => 'Отправить отчет о вылете';

  @override
  String get servingLabel => 'Порция';

  @override
  String get servingSizeLabelImperial => 'Одна порция (унц./жидк.унц.)';

  @override
  String get servingSizeLabelMetric => 'Одна порция';

  @override
  String get settingAboutLabel => 'О приложении';

  @override
  String get settingFeedbackLabel => 'Обратная связь';

  @override
  String get settingsCalciumGoalDescription =>
      'Дневная норма кальция в миллиграммах. По умолчанию — 1000 мг.';

  @override
  String get settingsCalciumGoalLabel => 'Норма кальция';

  @override
  String get settingsCaloriesTaperDescription =>
      'Постепенно снижает дневной дефицит, чтобы последние килограммы давались легче.';

  @override
  String get settingsCaloriesTaperLabel =>
      'Корректировать норму калорий по мере приближения к цели';

  @override
  String get settingsCustomMealsLabel => 'Свои продукты';

  @override
  String get settingsDayStartDescription =>
      'Выберите час, с которого начинается ваш день. Приёмы пищи и активности, занесённые до этого часа, засчитываются в предыдущий день — полезно, если вы работаете по ночам или едите поздно.';

  @override
  String settingsDayStartHourLabel(int hour) {
    return '$hour:00';
  }

  @override
  String get settingsDayStartHoursPickerLabel => 'Часы';

  @override
  String get settingsDayStartLabel => 'День начинается в';

  @override
  String get settingsDayStartMinutesPickerLabel => 'Минуты';

  @override
  String settingsDayStartTimeLabel(int hour, String minute) {
    return '$hour:$minute';
  }

  @override
  String get settingsDisclaimerLabel => 'Предупреждение';

  @override
  String get settingsDistanceLabel => 'Расстояние';

  @override
  String get settingsEnergyUnitLabel => 'Единица энергии';

  @override
  String get settingsFibreGoalDescription =>
      'Дневная норма клетчатки в граммах. По умолчанию варьируется по возрасту и полу (от 21г до 38г).';

  @override
  String get settingsFibreGoalLabel => 'Норма клетчатки';

  @override
  String get settingsImperialLabel => 'Имперская (фунты, футы, унции)';

  @override
  String get settingsKcalAdjustmentLabel => 'Дневная корректировка ккал';

  @override
  String get settingsKjAdjustmentLabel => 'Ежедневная корректировка кДж';

  @override
  String get settingsKcalGoalInfoLabel => 'Как рассчитывается ваша норма';

  @override
  String get settingsIronGoalDescription =>
      'Дневная норма железа в миллиграммах. По умолчанию зависит от пола (8 мг мужчины, 18 мг женщины, 14 мг для остальных).';

  @override
  String get settingsIronGoalLabel => 'Норма железа';

  @override
  String get settingsCategoryAbout => 'О приложении';

  @override
  String get settingsCategoryAppearance => 'Внешний вид';

  @override
  String get settingsCategoryData => 'Данные';

  @override
  String get settingsCategoryDisplay => 'Отображение';

  @override
  String get settingsCategoryGoals => 'Цели и питание';

  @override
  String get settingsCategoryUnits => 'Единицы и энергия';

  @override
  String get settingsLabel => 'Настройки';

  @override
  String get settingsLanguageLabel => 'Язык';

  @override
  String get settingsMaterialYouTitle => 'Использовать системные цвета';

  @override
  String get settingsMaterialYouSubtitle =>
      'Подстроить под акцент обоев на Android 12 и новее.';

  @override
  String get settingsAccentColourTitle => 'Акцентный цвет';

  @override
  String get settingsAccentSubtitleMaterialYou => 'Material You';

  @override
  String get settingsAccentSubtitleCustom => 'Свой';

  @override
  String get settingsAccentSubtitleDefault => 'По умолчанию';

  @override
  String get settingsAccentPresetsHeader => 'Выберите цвет';

  @override
  String get settingsAccentCustomColour => 'Свой цвет…';

  @override
  String get settingsAccentCustomSubtitle =>
      'Открыть выбор оттенка для точной настройки';

  @override
  String get settingsAccentHexLabel => 'Hex-код';

  @override
  String get settingsAccentHexInvalid =>
      'Этот hex-код выглядит некорректным — шесть символов, 0-9 и A-F.';

  @override
  String get settingsAccentHueTitle => 'Акцентный цвет';

  @override
  String get settingsAccentHueDisabledHint =>
      'Отключите системные цвета, чтобы выбрать свой акцент.';

  @override
  String get settingsAccentHueReset => 'Сбросить';

  @override
  String get settingsMacroSplitLabel => 'Распределение макросов';

  @override
  String get settingsLicensesLabel => 'Лицензии';

  @override
  String get settingsMagnesiumGoalDescription =>
      'Дневная норма магния в миллиграммах. По умолчанию зависит от пола (400 мг мужчины, 310 мг женщины, 355 мг для остальных).';

  @override
  String get settingsMagnesiumGoalLabel => 'Норма магния';

  @override
  String get settingsMassLabel => 'Масса';

  @override
  String get settingsMetricLabel => 'Метрическая (кг, см, мл)';

  @override
  String get settingsNotificationsLabel => 'Ежедневное напоминание';

  @override
  String settingsNotificationsTimeLabel(String time) {
    return 'Время напоминания: $time';
  }

  @override
  String get settingsNutrientGoalsHint =>
      'Личные нормы для каждого нутриента на дневной панели. Дневник использует их вместо стандартных норм, если вы задали свою.';

  @override
  String get settingsNutrientGoalsLabel => 'Нормы нутриентов';

  @override
  String get settingsNutrientsHelp =>
      'Выберите, какие нутриенты отображаются на дневной панели. Скрытые можно включить обратно в любой момент.';

  @override
  String get settingsNutrientsLabel => 'Нутриенты';

  @override
  String get settingsNutrientsSubtitle =>
      'Выберите, какие нутриенты отображаются на панели дневника';

  @override
  String get settingsPerMealKcalShareBreakfast => 'Завтрак';

  @override
  String get settingsPerMealKcalShareDescription =>
      'Распределите дневную норму ккал между завтраком, обедом, ужином и перекусами. Доли должны в сумме давать 100%.';

  @override
  String get settingsPerMealKcalShareDinner => 'Ужин';

  @override
  String get settingsPerMealKcalShareLabel => 'Доля ккал по приёмам пищи';

  @override
  String get settingsPerMealKcalShareLunch => 'Обед';

  @override
  String get settingsPerMealKcalShareSnack => 'Перекус';

  @override
  String get settingsPotassiumGoalDescription =>
      'Дневная норма калия в миллиграммах. По умолчанию — 3500 мг.';

  @override
  String get settingsPotassiumGoalLabel => 'Норма калия';

  @override
  String get settingsPrivacySettings => 'Настройки конфиденциальности';

  @override
  String get settingsDemoPrivacyNote =>
      'Отчёты о сбоях недоступны при просмотре демо-данных. Сначала настройте свой профиль.';

  @override
  String get settingsReportErrorLabel => 'Сообщить об ошибке';

  @override
  String get settingsSaturatedFatGoalDescription =>
      'Дневной лимит насыщенных жиров в граммах. По умолчанию — 20 г.';

  @override
  String get settingsSaturatedFatGoalLabel => 'Норма насыщенных жиров';

  @override
  String get settingsShowActivityTracking =>
      'Показывать отслеживание активности';

  @override
  String get settingsShowMealMacros => 'Показывать макросы приёма пищи';

  @override
  String get settingsShowMicronutrientsLabel => 'Показывать микронутриенты';

  @override
  String get settingsShowAiFeaturesLabel => 'Show AI Features';

  @override
  String get settingsShowAiFeaturesSubtitle =>
      'Snap meal and AI meal assistance. While off, nothing is sent to an AI model.';

  @override
  String get settingsDefaultToRawFoodUnitsLabel =>
      'По умолчанию использовать вес или объем, а не порции';

  @override
  String get settingsDefaultToRawFoodUnitsSubtitle =>
      'Когда продукт имеет порции, записывать вес или объем. Вы всё ещё можете выбрать порции в меню единиц измерения.';

  @override
  String get settingsSodiumGoalDescription =>
      'Дневной лимит натрия в миллиграммах. По умолчанию — 2300 мг.';

  @override
  String get settingsSodiumGoalLabel => 'Норма натрия';

  @override
  String get settingsSourceCodeLabel => 'Исходный код';

  @override
  String get settingsSourcesLabel => 'Источники и ссылки';

  @override
  String get settingsSugarsGoalDescription =>
      'Дневной лимит сахара в граммах. По умолчанию — 50 г.';

  @override
  String get settingsSugarsGoalLabel => 'Норма сахара';

  @override
  String get settingsSystemLabel => 'Системная';

  @override
  String get settingsThemeDarkLabel => 'Тёмная';

  @override
  String get settingsThemeLabel => 'Тема';

  @override
  String get settingsThemeLightLabel => 'Светлая';

  @override
  String get settingsThemeSystemDefaultLabel => 'Как в системе';

  @override
  String get settingsUnitsLabel => 'Единицы измерения';

  @override
  String get settingsFoodUnitsLabel => 'Единицы продуктов';

  @override
  String get settingsHeightUnitsLabel => 'Единицы роста';

  @override
  String get settingsBodyWeightUnitLabel => 'Единица веса тела';

  @override
  String get settingsFoodUnitsMetric => 'Метрическая (г, кг, мл, л)';

  @override
  String get settingsFoodUnitsImperial => 'Имперская (фунты, унции, жидк.унц.)';

  @override
  String get settingsHeightUnitsMetric => 'Метрическая (мм, см, м)';

  @override
  String get settingsHeightUnitsImperial => 'Имперская (футы, дюймы)';

  @override
  String get settingsVitaminB12GoalDescription =>
      'Дневная норма витамина B12 в микрограммах. По умолчанию — 2,4 мкг.';

  @override
  String get settingsVitaminB12GoalLabel => 'Норма витамина B12';

  @override
  String get settingsVitaminDGoalDescription =>
      'Дневная норма витамина D в микрограммах. По умолчанию — 15 мкг.';

  @override
  String get settingsVitaminDGoalLabel => 'Норма витамина D';

  @override
  String get settingsVolumeLabel => 'Объём';

  @override
  String get shareActivityLabel => 'Поделиться тренировкой';

  @override
  String get shareCodeErrorLabel =>
      'Couldn\'t share the code. Try again or copy it instead.';

  @override
  String get shareCodeLabel => 'Поделиться кодом';

  @override
  String get shareFoodLabel => 'Share food';

  @override
  String get shareMealLabel => 'Поделиться приёмом пищи';

  @override
  String get shareQrTooLargeLabel =>
      'This code is too large for a QR image. Copy or share the code as text instead.';

  @override
  String get shareQrUnavailableLabel =>
      'Couldn\'t create a QR image. Copy or share the code as text instead.';

  @override
  String get shareRecipeLabel => 'Поделиться рецептом';

  @override
  String get snackExample => 'напр. яблоко, мороженое, шоколад ...';

  @override
  String get snackLabel => 'Перекус';

  @override
  String get sodiumLabel => 'натрий';

  @override
  String get sourcesActivityDescription =>
      'Калории, сожжённые во время активности, оцениваются как МЕТ × масса тела (кг) × продолжительность (часы), по значениям из «Сборника физических активностей для взрослых».';

  @override
  String get sourcesActivityTitle => 'Калории активности (значения МЕТ)';

  @override
  String get sourcesBmiDescription =>
      'ИМТ рассчитывается как вес (кг), делённый на квадрат роста (м²). Категории (недостаточный вес, норма, предожирение, ожирение I–III степени) следуют классификации ИМТ взрослых от Всемирной организации здравоохранения.';

  @override
  String get sourcesBmiTitle => 'Индекс массы тела (ИМТ)';

  @override
  String get sourcesEnergyDescription =>
      'Дневные нормы калорий, базовый обмен веществ и коэффициенты физической активности используют уравнения Института медицины. Источник: Institute of Medicine (2005). Dietary Reference Intakes for Energy, Carbohydrate, Fiber, Fat, Fatty Acids, Cholesterol, Protein, and Amino Acids, глава 5 и таблица 5-5.';

  @override
  String get sourcesEnergyTitle =>
      'Потребности в энергии (TDEE, BMR и уровень активности)';

  @override
  String get sourcesIconTooltip => 'Посмотреть источники';

  @override
  String get sourcesMacrosDescription =>
      'Распределение по умолчанию (60% углеводов, 25% жиров, 15% белков) находится в пределах диапазонов потребления, опубликованных ВОЗ. Можно изменить в Настройках → Расчёты. Источник: WHO Technical Report Series 916 (2003), Diet, Nutrition and the Prevention of Chronic Diseases.';

  @override
  String get sourcesMacrosTitle => 'Распределение макронутриентов';

  @override
  String get sourcesNonBinaryDescription =>
      'Исследования расхода энергии исторически использовали бинарные категории пола, поэтому единой проверенной формулы TDEE для небинарных людей не существует. Поэтому OpenNutriTracker позволяет выбрать усреднённый, эстроген-типичный или тестостерон-типичный ориентир в Настройках → Расчёты. Если точное число действительно важно для вашего лечения, обратитесь к врачу, знакомому с вашим гормональным статусом.';

  @override
  String get sourcesNutrientReferenceTitle =>
      'Рекомендуемые нормы потребления нутриентов';

  @override
  String get sourcesNutrientReferenceDescription =>
      'Дневные нормы, показанные на панели нутриентов дневника, взяты из сводки рекомендуемых норм потребления Института медицины, охватывающей нормы по каждому нутриенту для взрослых.';

  @override
  String get sourcesNonBinaryTitle => 'Оценка калорий для небинарных людей';

  @override
  String get sourcesOpenSourceLabel => 'Посмотреть источник';

  @override
  String get sourcesScreenIntro =>
      'OpenNutriTracker использует проверенные, рецензируемые методики для каждого показанного расчёта. Ссылки ниже ведут на первоисточники, чтобы вы могли сами проверить любое число.';

  @override
  String get sugarLabel => 'сахар';

  @override
  String get suggestedLabel => 'Предлагаем';

  @override
  String get suppliedLabel => 'предоставлено';

  @override
  String get transFatLabel => 'трансжиры';

  @override
  String get unitLabel => 'Единица';

  @override
  String get vitaminALabel => 'витамин A';

  @override
  String get vitaminB12Label => 'витамин B12';

  @override
  String get vitaminB6Label => 'витамин B6';

  @override
  String get vitaminCLabel => 'витамин C';

  @override
  String get vitaminDLabel => 'витамин D';

  @override
  String get warningLabel => 'Предупреждение';

  @override
  String weeklyWeightGoalKgPerWeek(String rate) {
    return '$rate кг/неделю';
  }

  @override
  String get weeklyWeightGoalLabel => 'Недельный темп';

  @override
  String weeklyWeightGoalLbsPerWeek(String rate) {
    return '$rate фунт/неделю';
  }

  @override
  String get weeklyWeightGoalNoneLabel => 'Не задан';

  @override
  String get weightHistoryAddEntry => 'Добавить запись';

  @override
  String get weightHistoryChartEmptyState =>
      'Занесите хотя бы два дня, чтобы увидеть тенденцию.';

  @override
  String get weightHistoryDateLabel => 'Дата';

  @override
  String get weightHistoryNoEntries =>
      'Показаний веса пока нет. Добавьте первое, чтобы начать отслеживать тенденцию.';

  @override
  String get weightHistoryNoteLabel => 'Заметка (необязательно)';

  @override
  String get weightHistoryWeightLabel => 'Вес';

  @override
  String get weightLabel => 'Вес';

  @override
  String yearsLabel(int age) {
    return '$age лет';
  }

  @override
  String logWaterAmountLabel(int amount) {
    return 'Добавить $amount мл';
  }

  @override
  String logWaterAmountLabelFlOz(int amount) {
    return 'Add $amount fl.oz';
  }

  @override
  String get logWaterDialogTitle => 'Занести приём воды';

  @override
  String get logWaterNothingToUndoLabel => 'Нечего отменять';

  @override
  String get logWaterUndoLabel => 'Отменить последнее';

  @override
  String get mlLabel => 'мл';

  @override
  String get settingsWaterGoalDescription =>
      'Используется чипом воды на главном экране.';

  @override
  String get settingsWaterGoalLabel => 'Дневная норма воды';

  @override
  String waterChipLabel(int current, int goal) {
    return '$current / $goal мл';
  }

  @override
  String waterChipLabelFlOz(int current, int goal) {
    return '$current / $goal fl.oz';
  }

  @override
  String get zincLabel => 'цинк';

  @override
  String get profileFastingEntry => 'Таймер голодания';

  @override
  String get fastingTitle => 'Таймер голодания';

  @override
  String get fastingSubtitle =>
      'Простой таймер для отслеживания времени между приёмами пищи. Без серий, без целей — просто часы.';

  @override
  String get fastingWarningTitle => 'Перед началом';

  @override
  String get fastingWarningBody =>
      'Отслеживание времени голодания может быть полезным для одних людей и тревожным для других, особенно для тех, у кого в прошлом были расстройства пищевого поведения. Если это про вас, пожалуйста, позаботьтесь о себе в первую очередь. Поддержка доступна от BEAT (Великобритания) и NEDA (США).';

  @override
  String get fastingWarningDecline => 'Это не для меня';

  @override
  String get fastingWarningAccept => 'Понимаю, включить таймер';

  @override
  String get fastingPresetCustom => 'Свой';

  @override
  String get fastingStart => 'Начать таймер';

  @override
  String get fastingCancel => 'Завершить голодание';

  @override
  String get fastingCancelConfirmTitle => 'Завершить голодание сейчас?';

  @override
  String get fastingCancelConfirmBody => 'Это закроет текущую сессию.';

  @override
  String get fastingComplete => 'Сессия завершена';

  @override
  String get fastingLinkBeat => 'BEAT (Великобритания)';

  @override
  String get fastingLinkNeda => 'NEDA (США)';

  @override
  String get fastingElapsedLabel => 'Прошло';

  @override
  String fastingRemainingValue(String value) {
    return 'осталось $value';
  }

  @override
  String fastingTargetValue(String value) {
    return 'Цель: $value';
  }

  @override
  String get hoursLabel => 'часы';

  @override
  String get dialogCloseLabel => 'Закрыть';

  @override
  String get customMealsRowMoreTooltip => 'Ещё действия';

  @override
  String get customMealsMergeAction => 'Объединить с другим своим продуктом';

  @override
  String get customMealsMergePickerTitle =>
      'Выберите свой продукт для объединения';

  @override
  String get customMealsMergeChooseSurvivorTitle => 'Какой из них останется?';

  @override
  String get customMealsMergeContinueAction => 'Продолжить';

  @override
  String get customMealsMergeConfirmTitle => 'Объединить свои продукты?';

  @override
  String customMealsMergeConfirmContent(String loser, String winner) {
    return 'Это заменит все записи с $loser на $winner и удалит $loser из ваших своих продуктов. Отменить это нельзя.';
  }

  @override
  String get customMealsMergeConfirmAction => 'Объединить';

  @override
  String customMealsMergeSuccessSnackbarOne(String winner) {
    return 'Объединено — у $winner теперь 1 запись.';
  }

  @override
  String customMealsMergeSuccessSnackbarOther(int count, String winner) {
    return 'Объединено — у $winner теперь $count записей.';
  }

  @override
  String fastingHomeChipBody(String remaining) {
    return 'Голодание · осталось $remaining';
  }

  @override
  String get fastingNotificationChannelName => 'Таймер голодания';

  @override
  String get fastingNotificationChannelDescription =>
      'Разовые уведомления по достижении цели сессии голодания.';

  @override
  String get fastingNotificationCompleteTitle => 'Сессия голодания завершена';

  @override
  String get fastingNotificationCompleteBody => 'Вы достигли целевого времени.';

  @override
  String get profileImageLabel => 'Добавить фото';

  @override
  String get profileImageReplace => 'Изменить фото';

  @override
  String get profileImageRemove => 'Удалить фото';

  @override
  String get switchProfileLabel => 'Сменить профиль';

  @override
  String get addProfileLabel => 'Добавить профиль';

  @override
  String get manageProfilesLabel => 'Управление профилями';

  @override
  String get editProfileTitle => 'Изменить профиль';

  @override
  String get profileNameLabel => 'Имя';

  @override
  String get profileNameHint => 'Название профиля';

  @override
  String get defaultProfileName => 'Профиль 1';

  @override
  String get profileActiveLabel => 'Активный';

  @override
  String get deleteProfileConfirmTitle => 'Удалить профиль?';

  @override
  String get deleteProfileConfirmContent =>
      'Это навсегда удалит профиль и все его данные, отменить это нельзя.';

  @override
  String get copyToProfileLabel => 'Скопировать в профиль';

  @override
  String get copiedToProfileSnackbar => 'Приём пищи скопирован в профиль';

  @override
  String get copyActionLabel => 'Копировать';

  @override
  String get quickAddActivityTitleLabel => 'Быстрое добавление активности';

  @override
  String get quickAddActivityDurationLabel =>
      'Длительность (мин, необязательно)';

  @override
  String get quickAddActivityEnergyLabelKcal => 'Сожжено энергии (ккал)';

  @override
  String get quickAddActivityEnergyLabelKj => 'Сожжено энергии (кДж)';

  @override
  String get quickAddActivityAddedSnack => 'Активность добавлена';

  @override
  String get quickAddActivityNameLabel => 'Название (необязательно)';

  @override
  String get scannerLockOrientationTooltip => 'Закрепить книжную ориентацию';

  @override
  String get scannerUnlockOrientationTooltip => 'Разрешить поворот';

  @override
  String get bulkAddTitle => 'Добавить несколько пунктов';

  @override
  String get bulkAddInputHint => '2 яйца, 100 г тостов, черный кофе';

  @override
  String get bulkAddParseLabel => 'Найти продукты';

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
    return 'Записать $count позиций';
  }

  @override
  String get bulkAddNoMatchLabel => 'Couldn\'t match this item';

  @override
  String get bulkAddUncertainLabel => 'Check this match';

  @override
  String get bulkAddSkipLabel => 'Пропустить';

  @override
  String get bulkAddIncludeLabel => 'Добавить';

  @override
  String get bulkAddChooseFoodLabel => 'Choose another food';

  @override
  String get bulkAddNothingToLogLabel => 'Пока нечего записывать';

  @override
  String get bulkAddSearchFailedLabel => 'Couldn\'t search for these foods';

  @override
  String get bulkAddCheckAmountLabel =>
      'Проверьте единицы для этого количества';

  @override
  String get bulkAddDefaultAmountLabel => 'Количество не указано';

  @override
  String bulkAddErrorInvalidName(int number) {
    return 'Позиция $number: некорректное название продукта';
  }

  @override
  String bulkAddErrorQuantityTooSmall(int number) {
    return 'Позиция $number: количесто должно быть больше 0';
  }

  @override
  String bulkAddErrorQuantityTooLarge(int number, int bound) {
    return 'Позиция $number: количество должно быть $bound или меньше';
  }

  @override
  String get bulkAddRowQuantityInvalid => 'Введите число с точностью до сотых';

  @override
  String get bulkAddRowQuantityTooSmall => 'Количество должно быть больше 0';

  @override
  String bulkAddRowQuantityTooLarge(int bound) {
    return 'Количество должно быть $bound или меньше';
  }

  @override
  String get settingsAiAssistLabel => 'ИИ помощник';

  @override
  String get settingsAiAssistNotConfiguredLabel => 'Выключен — нет ключа';

  @override
  String get settingsAiAssistOnLabel => 'Включен';

  @override
  String get settingsAiAssistPausedLabel => 'Приостановлен — ключ сохранен';

  @override
  String get settingsAiAssistEnabledLabel => 'Использовать ИИ помощника';

  @override
  String get aiAssistExperimentalLabel => 'Экспериментальный';

  @override
  String get aiAssistExperimentalNote =>
      'Эта функция может быть изменена или удалена, и предлагаемые провайдеры и модели тоже могут измениться.';

  @override
  String get aiConsentTitle => 'Прежде чем включить';

  @override
  String get bulkAddModelHintLabel => 'Модель может прочесть это для Вас';

  @override
  String get bulkAddModelHintKeyLabel => 'С собственным API-ключом';

  @override
  String get aiConsentChangeProviderNote =>
      'Вы можете изменить провайдера позже. Условия каждого провайдера отображаются в Настройках, и ничего из того, что вы вводите или фотографируете, не отправляется до тех пор, пока вы не используете эту функцию.';

  @override
  String get aiConsentOwnServerCheckNote =>
      'Сохранение адреса вашего сервера также спрашивает, какие модели он предлагает, и запускает одну проверку настройки — фиксированную строку-пример и пример фотографии от нас, никогда из вашего.';

  @override
  String get aiConsentAgreeLabel => 'Я ПОНИМАЮ';

  @override
  String get aiAssistDisclosureCommon =>
      'Ваш дневник и ваш профиль никогда не отправляются. Пищевая ценность всегда приходят из баз данных продуктов, никогда не из модели. Ключ хранится только на этом устройстве: OpenNutriTracker никогда не видит его и не платит за его использование.';

  @override
  String get aiAssistDisclosureAnthropic =>
      'С сохраненным ключом текст, который вы вводите на экране добавления нескольких элементов и любая фотография, которую вы выбираете распознать там, отправляется в Anthropic. Фотографии отправляются для этого одного запроса и никогда не сохраняются.';

  @override
  String get aiAssistDisclosureOpenRouter =>
      'С сохраненным ключом текст, который вы вводите на экране добавления нескольких элементов и любая фотография, которую вы выбираете распознать там, отправляется в OpenRouter, которая перенаправляет их провайдеру, предоставляющему услуги выбранной модели. OpenRouter также перенаправляет данные аккаунта этому провайдеру с каждым запросом, это не может быть отключено. OpenRouter не держит содержание запроса ни для чего, кроме маршрутизации, обнаружения недобросовестного использования, соблюдения безопасности, выставления счетов и проверки на соответствие законодательству. Поставщик модели обрабатывает и сохраняет Вашу информацию по своей политике конфиденциальности.';

  @override
  String get aiAssistDisclosureOpenAI =>
      'С сохраненным ключом текст, который вы вводите на экране добавления нескольких элементов и любая фотография, которую вы выбираете распознать там, отправляется в OpenAI. OpenAI сохраняет отправляемое им в течение 30 дней, чтобы мониторить на недобросовестное использование и дольше, если того требует закон или если это необходимо, чтобы защитить их сервисы или совместителей от вреда.';

  @override
  String get aiAssistProviderOwnServerLabel => 'Ваш собственный сервер';

  @override
  String get aiAssistEndpointFieldLabel => 'Адрес сервера';

  @override
  String get aiAssistModelFieldLabel => 'Название модели';

  @override
  String aiAssistDisclosureOwnServerSecure(String host) {
    return 'С сохраненным адресом текст, который вы вводите на экране добавления нескольких элементов и любая фотография, которую вы выбираете распознать там, отправляется на $host — сервер, который содержите Вы. Ни одна третья сторона не получает Ваш запрос, данный проект не имеет связи с сервером и не может обещать ничего о том, что он сохраняет. Соединение зашифровано.';
  }

  @override
  String aiAssistDisclosureOwnServerPlaintext(String host) {
    return 'С сохраненным адресом текст, который вы вводите на экране добавления нескольких элементов и любая фотография, которую вы выбираете распознать там, отправляется на $host — сервер, который содержите Вы. Ни одна третья сторона не получает Ваш запрос, данный проект не имеет связи с сервером и не может обещать ничего о том, что он сохраняет. Этот адрес — простой HTTP, так что соединение не зашифровано: все в сети могут читать трафик между этим телефоном и сервером.';
  }

  @override
  String aiAssistDisclosureOwnServerGemini(String host) {
    return 'With an address saved, the text you type on the multi-item add screen, and any photo you choose to read there, is sent to Google\'s Gemini API at $host. This is not a server you run: Google receives it, and the project has no relationship with Google. On unpaid Gemini API use, Google may use what you send to improve its products and machine learning, and human reviewers may read it. On paid use, and on all use in the EEA, Switzerland and the UK, Google does not use it to improve its products, but logs it for a limited time to detect misuse.';
  }

  @override
  String get aiAssistEndpointInvalidLabel =>
      'Введите адрес, начинающийся с http:// или https://';

  @override
  String get aiAssistModelRequiredLabel =>
      'Назовите модель, которую должен использовать этот сервер.';

  @override
  String get aiAssistEndpointPublicPlaintextLabel =>
      'Этот адрес является публичным и незашифрованным, поэтому запросы на него отклоняются. Используйте https, или частный адрес.';

  @override
  String get aiAssistProbeSectionLabel => 'Проверка установки';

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
  String get aiAssistProbeCheckLabel => 'Проверить этот сервер';

  @override
  String get aiAssistProbeTextLabel => 'Meal text';

  @override
  String get aiAssistProbePhotoLabel => 'Фотографии';

  @override
  String get aiAssistProbePassedLabel =>
      'Checked — this server answered with items.';

  @override
  String get aiAssistProbeUnknownLabel => 'Not checked yet.';

  @override
  String get aiAssistProbeNoAnswerLabel =>
      'Проверили — ответа не вернулось, поэтому ничего не узнали об этом сервере. Попробуйте снова, когда он доступен.';

  @override
  String get aiAssistProbeTextFailedLabel =>
      'Checked — this model answered with no items. Typed meals are still read by the offline parser, and you can still try it.';

  @override
  String get aiAssistProbePhotoFailedLabel =>
      'Checked — this model answered with no items for a photo, so reading a photo is not offered for this server.';

  @override
  String get aiAssistLoadModelsLabel => 'Загрузить модели';

  @override
  String get aiAssistPickModelLabel => 'Выберите модель';

  @override
  String aiAssistModelsUnreachableLabel(String host) {
    return 'Невозможно достичь $host. Он может быть выключен, в другой сети или за VPN — вместо этого введите имя модели.';
  }

  @override
  String aiAssistModelsEmptyLabel(String host) {
    return '$host ответил, и не предоставил список моделей. Введите название модели вручную.';
  }

  @override
  String aiAssistModelsRejectedLabel(String host) {
    return '$host ответил, но не списком моделей. Проверьте адрес или введите название модели вручную.';
  }

  @override
  String get aiAssistModelsInsecureLabel =>
      'Ничего не было отправлено: этот адрес является публичным и незашифрованным. Используйте https или введите название модели вручную.';

  @override
  String get aiAssistProviderLabel => 'Провайдер';

  @override
  String get aiAssistModelLabel => 'Модель';

  @override
  String aiAssistServedByLabel(String provider) {
    return 'Предоставлено $provider';
  }

  @override
  String get aiAssistModelRecommendedLabel => 'Рекомендовано';

  @override
  String get aiAssistModelCheaperLabel =>
      'Дешевле и слабее на некачественных фотографиях';

  @override
  String get aiAssistModelMoreItemsLabel => 'Lists more items from a photo';

  @override
  String get aiAssistModelCheapestLabel => 'Самая дешёвая в списке';

  @override
  String get aiAssistModelCheaperThanRecommendedLabel =>
      'Cheaper than the recommended model';

  @override
  String get aiAssistNoKeyForProviderLabel =>
      'Нет сохраненного ключа для этого провайдера.';

  @override
  String aiAssistKeyFieldLabel(String provider) {
    return 'API ключ $provider';
  }

  @override
  String get aiAssistKeySavedLabel => 'Ключ сохранен';

  @override
  String get aiAssistRemoveKeyLabel => 'Удалить ключ';

  @override
  String get bulkAddReadByModelLabel => 'Read by AI — check each row';

  @override
  String get bulkAddModelKeyRejectedLabel =>
      'ИИ не сработал: ваш API ключ был отклонен.';

  @override
  String get bulkAddModelUnsupportedLabel =>
      'ИИ не сработал: не удалось использовать выбранную модель.';

  @override
  String get bulkAddModelNoCreditLabel =>
      'ИИ не сработал: на вашем аккаунте у провайдера исчерпан баланс.';

  @override
  String get bulkAddModelInsecureServerLabel =>
      'ИИ не сработал: этот адрес является публичным и незашифрованным.';

  @override
  String get bulkAddModelTimedOutLabel =>
      'ИИ не сработал: ваш сервер не ответил вовремя.';

  @override
  String bulkAddWaitElapsedLabel(int seconds) {
    return 'Ожидание вашего сервера · $seconds с';
  }

  @override
  String get bulkAddWaitModelLoadingLabel =>
      'Ваш сервер может загружать свою модель. Первый запрос после простоя может занять минуту или две, это нормально.';

  @override
  String get bulkAddWaitCancelLabel => 'Отмена';

  @override
  String get bulkAddPhotoLabel => 'Read a photo';

  @override
  String get bulkAddPhotoDisclosureCommon =>
      'OpenNutriTracker не хранит копию фото, и она никогда не экспортируется.';

  @override
  String get bulkAddPhotoDisclosureAnthropic =>
      'Фото отправляется Antrhopic, чтобы идентифицировать продукты на нём.';

  @override
  String bulkAddPhotoDisclosureOpenRouter(String provider) {
    return 'Фото отправляется в OpenRouter, который передает его $provider для идентификации продуктов на нём.';
  }

  @override
  String get bulkAddPhotoDisclosureOpenAI =>
      'Фото отправляется в OpenAI для идентификации продуктов на нем. OpenAI держит его до 30 дней для мониторинга за злоупотреблениями, и дольше, если закон требует этого или оно необходимо для защиты их сервисов или третьей стороны от вреда.';

  @override
  String bulkAddPhotoDisclosureOwnServer(String host) {
    return 'Фотография отправляется на $host, чтобы идентифицировать продукты на ней.';
  }

  @override
  String get bulkAddReadFromPhotoLabel =>
      'Read from a photo — check every food and amount';

  @override
  String get bulkAddPhotoUnavailableLabel =>
      'Включите помощь ИИ в настройках для чтения фотографий';

  @override
  String get bulkAddPhotoKeyRejectedLabel =>
      'Ваш API ключ был отклонён. Проверьте его в Настройках.';

  @override
  String get bulkAddPhotoCameraFailedLabel =>
      'Не удалось открыть камеру. Проверьте разрешение на камеру и попробуйте ещё раз.';

  @override
  String get bulkAddPhotoFailedLabel =>
      'Не удалось распознать фото. Проверьте соединение и попробуйте ещё раз.';

  @override
  String get bulkAddPhotoUnreadableLabel =>
      'Не удалось использовать это изображение. Попробуйте другое фото.';

  @override
  String get bulkAddPhotoUnsupportedLabel =>
      'Эта модель не может распознавать фотографии. Выберите другую в Настройках или введите позиции вручную.';

  @override
  String get bulkAddPhotoNoCreditLabel =>
      'Не удалось оплатить запрос: на Вашей учетной записи закончился баланс. Пополните у провайдера или введите позиции вручную.';

  @override
  String get bulkAddPhotoNoFoodLabel =>
      'Не удалось распознать еду на фото. Попробуйте другое фото или введите позиции вручную.';

  @override
  String get addMealSnapMealLabel => 'Snap meal';

  @override
  String get addMealDescribeLabel => 'Describe';

  @override
  String get bulkAddReviewTitle => 'Просмотреть элементы';

  @override
  String get bulkAddUpdateMatchesLabel => 'Update matches';

  @override
  String get bulkAddYourPhotoLabel => 'Ваше фото';

  @override
  String get bulkAddRetakeLabel => 'Retake';

  @override
  String get addToListLabel => 'Добавить в список';

  @override
  String bulkAddToListLabel(int count) {
    return 'Добавить $count элементов';
  }

  @override
  String logTrayTitle(int count) {
    return 'To log · $count';
  }

  @override
  String get logTrayRemoveLabel => 'Удалить из списка';

  @override
  String get logTrayAddedLabel => 'Добавлено в список';

  @override
  String get logTrayLogFailedLabel =>
      'Не удалось записать эти позции. Попробуйте ещё раз.';

  @override
  String get settingsHealthSyncSubtitle => 'Импорт тренировок';

  @override
  String healthSyncAutoImportLabel(String platform) {
    return 'Автоматически импортировать тренировки из $platform';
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
    return 'Предложено для Вас: $percent%';
  }

  @override
  String get healthSyncImportNowLabel => 'Импортировать сейчас';

  @override
  String healthSyncLastImportLabel(String time) {
    return 'Последний импорт: $time';
  }

  @override
  String get healthSyncNeverImportedLabel =>
      'Пока нет импортированных тренировок';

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
    return 'Доступ к $platform не был предоставлен. Дайте разрешение OpenNutriTracker читать тренировки и импортировать их.';
  }

  @override
  String healthSyncDisclosureTitle(String platform) {
    return 'Импортировать тренировки из $platform?';
  }

  @override
  String healthSyncDisclosureBody(String platform) {
    return 'OpenNutriTracker будет видеть Ваши завершенные тренировки в $platform — их тип, когда они проходили, как долго они длились и сколько энергозатрат они зафиксировали.\n\nТренировки записаны в Вашем дневнике как активности, которые можно редактировать и удалять, а энергозатраты этих тренировок поднимают цель по калориям в этот день на ту часть, которую Вы выберете.';
  }

  @override
  String healthSyncDisclosureBodyFatAddendum(String platform) {
    return 'OpenNutriTracker также сможет видеть последний отчет о проценте жира, который есть в $platform. Этот процент жира будет использован, чтобы предложить эту долю.';
  }

  @override
  String healthSyncDisclosureFooter(String platform) {
    return 'Ничего не записывается в $platform и ничего никуда не отправляется — все остается на устройстве.\n\nВы можете отключить это в любое время, что остановит доступ к информации.';
  }

  @override
  String get healthSyncDisclosureContinueAction => 'Продолжить';

  @override
  String get healthSyncUnavailableLabel =>
      'Данные о состоянии здоровья на этом устройстве отсутствуют. Для импорта тренировок необходимы Health Connect на Android или Apple Health на iOS.';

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
