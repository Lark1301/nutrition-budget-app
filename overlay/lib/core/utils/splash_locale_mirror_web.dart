import 'dart:js_interop';

@JS('localStorage.setItem')
external void _setItem(JSString key, JSString value);

@JS('localStorage.removeItem')
external void _removeItem(JSString key);

/// Key read by web/index.html before the engine loads. Keep in
/// sync with the splash script.
const splashLocaleStorageKey = 'nutritier-splash-locale';

void mirrorSplashLocale(String? localeName) {
  try {
    if (localeName == null || localeName.isEmpty) {
      _removeItem(splashLocaleStorageKey.toJS);
    } else {
      _setItem(splashLocaleStorageKey.toJS, localeName.toJS);
    }
  } catch (_) {
    // Private mode / storage disabled: splash falls back to the
    // browser language; never block a language change on it.
  }
}
