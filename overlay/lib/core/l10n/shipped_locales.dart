/// The languages OpenNutriTracker ships, keyed by ARB language code, with
/// the name each shows in the in-app picker.
///
/// This is deliberately not "every `lib/l10n/intl_*.arb`": translations
/// arrive through Weblate while they are still being written, so an ARB
/// can be present and 1 % translated. A language is *shipped* when it is
/// listed here — and only then do users see it: `main.dart` resolves the
/// device locale against this list, Settings offers it, and
/// `tool/check_locales.dart` keeps `ios/Runner/Info.plist` and
/// `android/app/src/main/res/xml/locales_config.xml` in step with it.
///
/// Shipping a language: add its line here, run
/// `dart run tool/check_locales.dart --fix`, commit. Nothing else to edit
/// for the UI. Food names are a separate, broader list: if Open Food Facts
/// or the food backend carry the language, add it to `SupportedLanguage`
/// (`lib/core/utils/supported_language.dart`) so searches ask for it;
/// otherwise product names stay English, which is not a blocker.
///
/// Keys are bare language codes (`pt`, not `pt_BR`): Weblate is limited to
/// base languages (#1181), and resolution matches on the language code.
/// One deliberate exception: `zh_TW` (traditional Chinese, BUILD-13) ships
/// as a region variant with its ARB maintained in-repo; appLocales matches
/// the whole tag and parseLocaleCode rebuilds Locale('zh', 'TW').
///
/// Keep this file free of imports: `tool/check_locales.dart` runs outside
/// Flutter and reads the map directly.
const shippedLocales = <String, String>{
  'en': 'English',
  'de': 'Deutsch',
  'tr': 'Türkçe',
  'cs': 'Čeština',
  'it': 'Italiano',
  'uk': 'Українська',
  'zh': '简体中文',
  'zh_TW': '繁體中文',
  'pl': 'Polski',
  'sk': 'Slovenčina',
  'hu': 'Magyar',
  'es': 'Español',
  'ru': 'Русский',
};
