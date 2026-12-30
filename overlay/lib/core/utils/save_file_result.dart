/// fix26.57 (row31 R049): single verdict for FilePicker.saveFile
/// results. On web saveFile triggers a browser download and
/// returns null even on success — that is "download started",
/// never "user cancelled". On native null means the user
/// cancelled the save dialog. Every saveFile caller routes
/// through here so the prompt cannot drift per entry again
/// (sample CSV/JSON and the zip export still reported web
/// downloads as cancelled/no-op before this).
bool saveFileResultCountsAsSaved(Object? result, {required bool isWeb}) =>
    result != null || isWeb;
