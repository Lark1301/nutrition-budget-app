// Mirrors the in-app language choice where the web splash can
// read it before Flutter (and Hive/IndexedDB) has loaded
// (fix26.48, row27): a saved Spanish UI must not boot through a
// Chinese splash just because the browser language is Chinese.
// No-op off the web.
export 'splash_locale_mirror_stub.dart'
    if (dart.library.js_interop) 'splash_locale_mirror_web.dart';
