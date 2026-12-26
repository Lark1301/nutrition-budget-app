import 'dart:convert';

import 'package:archive/archive.dart';

/// Web-compatible gzip codec for share payloads.
///
/// `dart:io`'s gzip throws `Unsupported operation:
/// _newZLibDeflateFilter` on web, which broke Share food in the PWA
/// (feedback 33 follow-up, GY screenshot 2026-12-21). The `archive`
/// package's gzip encoder/decoder is pure Dart, so it runs on web
/// and native alike.
///
/// The wire format is unchanged — standard gzip bytes, base64url —
/// so payloads produced before this change still decode, and new
/// payloads still decode in older native builds.
String encodeSharePayloadJson(String json) {
  final compressed = GZipEncoder().encode(utf8.encode(json));
  return base64Url.encode(compressed);
}

/// Decode a share payload string to its decompressed bytes.
/// Throws on malformed input; callers fall back to raw JSON.
List<int> decodeSharePayloadBytes(String input) {
  final bytes = base64Url.decode(base64Url.normalize(input));
  return GZipDecoder().decodeBytes(bytes);
}
