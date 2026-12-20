// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'env.dart';

// **************************************************************************
// EnviedGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
// generated_from: .env
final class _Env {
  static const List<int> _enviedkeysentryDns = <int>[
    3083739323,
    3576527156,
    1589916639,
    1895370946,
    1838879152,
    509184714,
    3928844234,
  ];

  static const List<int> _envieddatasentryDns = <int>[
    3083739391,
    3576527226,
    1589916556,
    1895370909,
    1838879205,
    509184664,
    3928844166,
  ];

  static final String sentryDns = String.fromCharCodes(
    List<int>.generate(
      _envieddatasentryDns.length,
      (int i) => i,
      growable: false,
    ).map((int i) => _envieddatasentryDns[i] ^ _enviedkeysentryDns[i]),
  );

  static const List<int> _enviedkeysupabaseProjectUrl = <int>[
    1934263360,
    434633859,
    1949083037,
    3516092981,
    1679452445,
    3770328502,
    3999009144,
    608230135,
    561499282,
    1310078931,
    1321513763,
  ];

  static const List<int> _envieddatasupabaseProjectUrl = <int>[
    1934263312,
    434633937,
    1949083090,
    3516093055,
    1679452504,
    3770328565,
    3999009068,
    608230056,
    561499335,
    1310078849,
    1321513839,
  ];

  static final String supabaseProjectUrl = String.fromCharCodes(
    List<int>.generate(
      _envieddatasupabaseProjectUrl.length,
      (int i) => i,
      growable: false,
    ).map(
      (int i) =>
          _envieddatasupabaseProjectUrl[i] ^ _enviedkeysupabaseProjectUrl[i],
    ),
  );

  static const List<int> _enviedkeysupabaseProjectAnonKey = <int>[
    2421655440,
    1995989522,
    1631002589,
    4063743990,
    3267484479,
    499137109,
    3942002496,
    1758689051,
  ];

  static const List<int> _envieddatasupabaseProjectAnonKey = <int>[
    2421655505,
    1995989596,
    1631002514,
    4063743928,
    3267484512,
    499137054,
    3942002437,
    1758689090,
  ];

  static final String supabaseProjectAnonKey = String.fromCharCodes(
    List<int>.generate(
      _envieddatasupabaseProjectAnonKey.length,
      (int i) => i,
      growable: false,
    ).map(
      (int i) =>
          _envieddatasupabaseProjectAnonKey[i] ^
          _enviedkeysupabaseProjectAnonKey[i],
    ),
  );
}
