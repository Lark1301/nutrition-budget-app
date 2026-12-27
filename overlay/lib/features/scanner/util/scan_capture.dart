import 'package:opennutritracker/features/scanner/util/barcode_check_digit.dart';

/// What one camera capture amounts to for the product scanner
/// (audit-20261227-17 residual item 7). Before this, a capture
/// whose barcodes were all empty-valued or non-product types was
/// silently dropped frame after frame — a blank, hintless camera.
/// The screen now says so and points at manual entry.
enum ScanCaptureKind {
  /// A usable product code was read; [ScanCaptureVerdict.code]
  /// carries it (trimmed).
  usableCode,

  /// The camera detected something, but nothing usable: every
  /// value was null/empty/whitespace, or a non-product code that
  /// is not a valid retail barcode number either.
  emptyOrUnusable,

  /// Nothing detected in this capture — the normal per-frame
  /// state while aiming; never prompt on this.
  noBarcode,
}

typedef ScanCaptureVerdict = ({ScanCaptureKind kind, String? code});

/// Classify one capture's barcodes. [barcodes] is the capture
/// reduced to what the verdict needs — the raw value and whether
/// the detector typed it as a product code — so this stays
/// unit-testable without the camera plugin types.
///
/// A numeric value with a valid EAN/UPC/GTIN check digit counts
/// as usable whatever type the detector assigned: print quality
/// and angle make it label real retail codes `unknown` (the
/// edit-meal scanner already accepts them on the same rule).
/// Shared-payload (app QR) codes are classified by the caller
/// before this runs and never reach here as a verdict.
ScanCaptureVerdict classifyScanCapture(
  Iterable<({String? rawValue, bool isProduct})> barcodes,
) {
  var sawUnusable = false;
  for (final barcode in barcodes) {
    final raw = barcode.rawValue?.trim();
    if (raw == null || raw.isEmpty) {
      sawUnusable = true;
      continue;
    }
    if (barcode.isProduct || isValidBarcodeCheckDigit(raw)) {
      return (kind: ScanCaptureKind.usableCode, code: raw);
    }
    sawUnusable = true;
  }
  return (
    kind: sawUnusable
        ? ScanCaptureKind.emptyOrUnusable
        : ScanCaptureKind.noBarcode,
    code: null,
  );
}
