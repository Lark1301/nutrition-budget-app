import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Locale-independent numeric parse for user-typed/stored text: accepts a
/// decimal comma or dot, and thousands separators in either convention
/// ("1.500,5" es / "1,500.5" en both 1500.5). Null for blank/garbage.
double? parseLenientDouble(String? text) {
  if (text == null) return null;
  var t = text.trim().replaceAll(' ', '');
  if (t.isEmpty) return null;
  final hasComma = t.contains(','), hasDot = t.contains('.');
  if (hasComma && hasDot) {
    if (t.lastIndexOf(',') > t.lastIndexOf('.')) {
      t = t.replaceAll('.', '').replaceAll(',', '.');
    } else {
      t = t.replaceAll(',', '');
    }
  } else if (hasComma) {
    t = t.replaceAll(',', '.');
  }
  final v = double.tryParse(t);
  return (v != null && v.isFinite) ? v : null;
}

/// Display counterpart of [parseLenientDouble]: decimal separator follows
/// the locale (es "0,83", en/zh "0.83"), fixed [digits] places.
String formatDecimalForLocale(
  double value,
  String localeName, {
  int digits = 2,
}) => NumberFormat.decimalPatternDigits(
  locale: localeName,
  decimalDigits: digits,
).format(value);

/// Editable-field prefill: keeps the stored fraction (145.5, not 145) so
/// reopening and re-saving never changes the value; separator follows the
/// locale (es "145,5"). Whole values stay plain ("146").
String formatEditableDecimal(double value, String localeName) {
  var s = value.toString();
  if (s.endsWith('.0')) s = s.substring(0, s.length - 2);
  return localeName.startsWith('es') ? s.replaceAll('.', ',') : s;
}

extension Cast on Object? {
  double? asDoubleOrNull() {
    double? value;
    if (this is int) {
      final intValue = this as int;
      value = intValue.toDouble();
    } else if (this is double) {
      value = this as double;
    } else if (this is String) {
      final stringValue = this as String;
      // double.parse() accepts the literal strings "NaN"/"Infinity"/
      // "-Infinity" and otherwise throws on garbage input. Upstream food
      // APIs (notably Open Food Facts) occasionally carry exactly that kind
      // of malformed nutriment value, which would otherwise silently poison
      // downstream macro calculations (e.g. NaN.toInt() throwing in the
      // diary's macro rings).
      value = parseLenientDouble(stringValue);
      if (value != null && !value.isFinite) value = null;
    } else {
      value = null;
    }

    return value;
  }
}

extension CastString on String {
  String? toStringOrNull() {
    if (isEmpty) {
      return null;
    } else {
      return this;
    }
  }

  double? toDoubleOrNull() {
    if (isEmpty) {
      return null;
    } else {
      final value = double.tryParse(this);
      return (value != null && value.isFinite) ? value : null;
    }
  }

  /// Like [toDoubleOrNull], but also accepts a comma as the decimal mark and
  /// ignores surrounding whitespace. For text that was stored rather than
  /// typed into a [CustomTextInputFormatter] field, such as a meal quantity
  /// that arrived as `"137,0"` from a decimal-comma locale.
  double? toLenientDoubleOrNull() => parseLenientDouble(this);

  /// This text with a decimal comma turned into a period (`"137,0"` becomes
  /// `"137.0"`), so it parses everywhere. Text that is not a number, or that
  /// has no comma, is returned unchanged.
  String withDotDecimal() {
    if (!contains(',')) return this;
    return toLenientDoubleOrNull()?.toString() ?? this;
  }
}

extension Round on double {
  double roundToPrecision(int n) {
    int fac = pow(10, n).toInt();
    return (this * fac).round() / fac;
  }
}

extension DisplayDouble on double? {
  String toStringOrEmpty() {
    if (this == null) {
      return "";
    } else {
      return toString();
    }
  }
}

extension FormatString on DateTime {
  String toParsedDay() => DateFormat('yyyy-MM-dd').format(this);
}

extension ColorExtension on Color {
  /// Converts the color to a hexadecimal string.
  String toHex() {
    final red = (r * 255).toInt().toRadixString(16).padLeft(2, '0');
    final green = (g * 255).toInt().toRadixString(16).padLeft(2, '0');
    final blue = (b * 255).toInt().toRadixString(16).padLeft(2, '0');

    return '#'
            '$red$green$blue'
        .toUpperCase();
  }
}
