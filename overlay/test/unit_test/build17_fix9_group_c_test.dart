import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/styles/accent_colors.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/panel_compute_cache.dart';
import 'package:opennutritracker/features/scanner/util/scan_capture.dart';

/// BUILD 20261227-17 residual-fix group C (audit items 5–8):
/// accent labels, BUILD stamp, empty barcode, streak-0 wording.
void main() {
  group('item 6: BUILD stamp carries fix mark, three places in sync', () {
    test('batch stays 17, stamp is 20261227-17.fix9 everywhere', () {
      expect(AppConst.buildTag, '20261227-17.fix9');
      expect(panelComputeBuildTag, AppConst.buildTag);
      final html = File('web/index.html').readAsStringSync();
      final match = RegExp(r"var BUILD = '([^']+)'").firstMatch(html);
      expect(match, isNotNull, reason: 'BUILD stamp not found');
      expect(match!.group(1), AppConst.buildTag);
    });

    test('panel cache key carries the stamp (basis separation)', () {
      final key = panelComputeKey(
        panel: 'dailyNutrientPanel',
        weekly: false,
        anchor: DateTime(2026, 12, 27),
        records: (1, 2),
      );
      expect(key, startsWith('20261227-17.fix9|'));
    });
  });

  group('item 5: accent current colour named in four languages', () {
    test('every preset name is non-empty in zh/hant/es/en', () {
      expect(accentPresetNames.length, accentPresetColors.length);
      for (final names in accentPresetNames) {
        expect(names.$1, isNotEmpty);
        expect(names.$2, isNotEmpty);
        expect(names.$3, isNotEmpty);
        expect(names.$4, isNotEmpty);
      }
    });

    test('default + Sky resolve per language; unknown locale -> en', () {
      final sky = accentPresetColors[1];
      expect(accentPresetName(sky, const Locale('zh')), contains('蓝'));
      expect(
        accentPresetName(
          sky,
          const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
        ),
        contains('藍'),
      );
      expect(accentPresetName(sky, const Locale('es')), contains('Azul'));
      expect(accentPresetName(sky, const Locale('en')), contains('blue'));
      // Stated fallback: no name table for other locales -> English.
      expect(accentPresetName(sky, const Locale('de')), contains('blue'));
      expect(
        accentPresetName(accentPresetColors.first, const Locale('zh')),
        contains('默认'),
      );
    });

    test('custom colour has no preset name; hex is the label', () {
      expect(
        accentPresetName(const Color(0xFF123456), const Locale('zh')),
        isNull,
      );
      expect(accentHex(0xFF123456), '#123456');
    });

    test('picker source labels swatches and marks selection', () {
      final source = File(
        'lib/features/settings/presentation/widgets/'
        'accent_colour_screen.dart',
      ).readAsStringSync();
      expect(source, contains('accent-current-selection'));
      expect(source, contains('accentPresetName(color, locale)'));
      expect(source, contains('selected: selected'));
      // Nothing stored -> default preset marked selected.
      expect(source, contains('currentArgb == null && index == 0'));
      expect(source, contains('customActive'));
    });
  });

  group('item 7: empty / unusable barcode is explicit', () {
    test('no barcodes in capture -> noBarcode (no prompt)', () {
      final v = classifyScanCapture(const []);
      expect(v.kind, ScanCaptureKind.noBarcode);
      expect(v.code, isNull);
    });

    test('empty, null and whitespace values -> emptyOrUnusable', () {
      for (final raw in <String?>[null, '', '   ']) {
        final v = classifyScanCapture([(rawValue: raw, isProduct: true)]);
        expect(v.kind, ScanCaptureKind.emptyOrUnusable, reason: '$raw');
      }
    });

    test('non-product non-barcode code -> emptyOrUnusable', () {
      final v = classifyScanCapture([
        (rawValue: 'https://example.com/x', isProduct: false),
      ]);
      expect(v.kind, ScanCaptureKind.emptyOrUnusable);
    });

    test('product code wins over an empty sibling, trimmed', () {
      final v = classifyScanCapture([
        (rawValue: '', isProduct: false),
        (rawValue: ' 4006381333931 ', isProduct: true),
      ]);
      expect(v.kind, ScanCaptureKind.usableCode);
      expect(v.code, '4006381333931');
    });

    test('valid check-digit number usable even if typed unknown', () {
      // EAN-13 with valid check digit, detector type unknown.
      final v = classifyScanCapture([
        (rawValue: '4006381333931', isProduct: false),
      ]);
      expect(v.kind, ScanCaptureKind.usableCode);
      // Same length, broken check digit, unknown type: unusable.
      final bad = classifyScanCapture([
        (rawValue: '4006381333932', isProduct: false),
      ]);
      expect(bad.kind, ScanCaptureKind.emptyOrUnusable);
    });

    test('empty prompt names manual entry in four languages', () {
      expect(uiEmptyBarcodeText(const Locale('zh')), contains('手动输入'));
      expect(
        uiEmptyBarcodeText(
          const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
        ),
        contains('手動輸入'),
      );
      expect(uiEmptyBarcodeText(const Locale('es')), contains('a mano'));
      expect(uiEmptyBarcodeText(const Locale('en')), contains('type'));
      expect(uiEmptyBarcodeFieldText(const Locale('zh')), contains('为空'));
    });

    test('scanner source wires hint + manual empty validation', () {
      final source = File(
        'lib/features/scanner/scanner_screen.dart',
      ).readAsStringSync();
      expect(source, contains('classifyScanCapture'));
      expect(source, contains('scanner-empty-hint'));
      expect(source, contains('uiEmptyBarcodeFieldText'));
      expect(source, contains('initialBarcode.isEmpty'));
      // Manual entry remains reachable from the scanner body and
      // the failed state.
      expect(source, contains('scanner-manual-entry-open'));
      expect(source, contains('scanner-failed-manual-entry'));
    });
  });

  group('item 8: streak 0 wording does not mislead', () {
    String note({
      int current = 0,
      bool hasAny = true,
      bool todayRecorded = false,
      bool todayOnTrack = false,
      Locale locale = const Locale('zh'),
    }) => uiStreakNoteText(
      locale,
      current: current,
      hasAnyRecord: hasAny,
      todayRecorded: todayRecorded,
      todayOnTrack: todayOnTrack,
    );

    test('no records: not "missed today", says no records', () {
      final text = note(hasAny: false);
      expect(text, contains('暂无记录'));
      expect(text, isNot(contains('未达标')));
    });

    test('0 + today unrecorded: yesterday broke it, today pending', () {
      final text = note();
      expect(text, contains('今日尚未记录'));
      expect(text, contains('昨日未达标或无记录'));
      expect(text, isNot(contains('按截至昨日计')));
    });

    test('0 + today recorded off track: both days named', () {
      final text = note(todayRecorded: true);
      expect(text, contains('今日已记但未达标'));
      expect(text, contains('昨日也未达标或无记录'));
    });

    test('live streak: today unrecorded is not "not on track"', () {
      final text = note(current: 3);
      expect(text, contains('今日尚未记录'));
      expect(text, contains('不清零'));
      expect(text, isNot(contains('今日未达标')));
    });

    test('live streak: today recorded / on track keep old meaning', () {
      expect(note(current: 3, todayRecorded: true), contains('今日已记但未达标'));
      expect(
        note(current: 3, todayRecorded: true, todayOnTrack: true),
        contains('含今日'),
      );
    });

    test('four languages all present for the no-record case', () {
      expect(
        note(hasAny: false, locale: const Locale('en')),
        contains('No records'),
      );
      expect(
        note(hasAny: false, locale: const Locale('es')),
        contains('Sin registros'),
      );
      expect(
        note(
          hasAny: false,
          locale: const Locale.fromSubtags(
            languageCode: 'zh',
            scriptCode: 'Hant',
          ),
        ),
        contains('暫無記錄'),
      );
    });
  });
}
