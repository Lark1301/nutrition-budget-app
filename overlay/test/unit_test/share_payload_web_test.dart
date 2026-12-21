// Feedback 33 follow-up (GY screenshot 2026-12-21 19:32 CET):
// Share food on web failed with
// "Unsupported operation: _newZLibDeflateFilter" because the share
// payloads compressed with dart:io gzip, which does not exist on
// web. These tests exercise the pure-Dart codec path (no dart:io
// anywhere in the payload files) and pin backward compatibility:
// payloads gzipped by the old dart:io encoder (fixtures below were
// produced by a standard gzip encoder, same wire format) must
// still import, and new payloads must round-trip.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/share_payload_codec.dart';
import 'package:opennutritracker/features/home/domain/entity/shared_activity_payload.dart';
import 'package:opennutritracker/features/home/domain/entity/shared_meal_payload.dart';
import 'package:opennutritracker/features/recipes/domain/entity/shared_recipe_payload.dart';

// Old-format (dart:io gzip + base64url) fixtures.
const _oldMealPayload =
    'H4sIAAAAAAACA4s20lGIjgXiaKWXOxa-mN2tpKOQV5qTo6OglA5kmhroKBiaGAMJIAKxgUwgBSEh6qCqk0uLS_JzobpjQSbGxgIAMqMb7F0AAAA=';
const _oldRecipePayload =
    'H4sIAAAAAAACA4s21FFQera1-8X6qS8Xz3-xYaOSjkJeaU6OjoIREBkY6ChEG4JIQyA21VGwALLAUsaxQJlopZc7Fr6Y3Q3XA1aqlK4EZRmaGIPVgzQbAplACkKCVMcCTTCIBQAKm5vqgAAAAA==';
const _oldActivityPayload =
    'H4sIAAAAAAACA4s21FGIjlYqT8zJzsxLV9JRMDaIjY0FAAvPuKAWAAAA';

void main() {
  group('share payload codec (web path, no dart:io)', () {
    test('encode/decode round-trips UTF-8 JSON', () {
      const json = '[2,[],[["鸡蛋",null,"g",50]],[]]';
      final code = encodeSharePayloadJson(json);
      expect(utf8.decode(decodeSharePayloadBytes(code)), json);
    });

    test('new code is standard gzip (old native builds can read it)', () {
      final code = encodeSharePayloadJson('[1,[]]');
      final bytes = base64Url.decode(base64Url.normalize(code));
      // gzip magic header
      expect(bytes[0], 0x1f);
      expect(bytes[1], 0x8b);
    });

    test('meal payload: old gzip code imports, new code round-trips', () {
      final imported = SharedMealPayload.fromJsonString(_oldMealPayload);
      expect(imported.items, hasLength(1));
      expect(imported.items.single.name, '鸡蛋');
      expect(imported.items.single.amount, 50);

      final code = imported.toJsonString();
      final again = SharedMealPayload.fromJsonString(code);
      expect(again.items.single.name, '鸡蛋');
      expect(again.items.single.energyKcal100, 143);
    });

    test('recipe payload: old gzip code imports, new code round-trips', () {
      final imported = SharedRecipePayload.fromJsonString(_oldRecipePayload);
      expect(imported.name, '测试食谱');
      final again =
          SharedRecipePayload.fromJsonString(imported.toJsonString());
      expect(again.name, '测试食谱');
      expect(again.ingredients, hasLength(1));
    });

    test('activity payload: old gzip code imports, new code round-trips',
        () {
      final imported =
          SharedActivityPayload.fromJsonString(_oldActivityPayload);
      expect(imported.items.single.code, 'walking');
      final again =
          SharedActivityPayload.fromJsonString(imported.toJsonString());
      expect(again.items.single.duration, 30);
    });

    test('raw JSON fallback still works', () {
      final imported = SharedMealPayload.fromJsonString('[2,[],[],[]]');
      expect(imported.totalCount, 0);
    });
  });
}
