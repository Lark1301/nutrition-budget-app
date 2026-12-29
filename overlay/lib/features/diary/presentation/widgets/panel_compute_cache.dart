import 'dart:collection';

import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';

/// 卡顿治理 (audit 2026-12-26 §6, panel part): the two diary panels
/// used to redo their full evaluation inside every `build` — both
/// windows in the daily panel, every estimate scope plus per-row
/// measured/missing detail scans in the budget panel — so any parent
/// rebuild (scroll, intake drag, toggle) paid the whole cost again,
/// and the rolling-7-day load ran 7 days x 5 meal queries serially.
///
/// This file is the shared, panel-local machinery for that fix:
///
///  * [panelComputeKey] + [PanelComputeMemo]: memoise a panel's
///    computed results under a key that covers EVERY input the
///    numbers depend on — the intake record set (content
///    fingerprint, not list identity), the anchor date, the
///    displayed window, body weight and the rest of the profile
///    inputs, and [panelComputeBuildTag] — so a changed record,
///    date, window, weight or calculation basis can never serve
///    stale numbers, while an unchanged rebuild is a map lookup.
///  * [intakeListFingerprint] / [intakeRecordListFingerprint]:
///    content hashes over every field the budget adapter/engine
///    reads. Hashing is O(records x fields) with no name matching
///    or estimate-table work, far cheaper than one evaluation.
///  * [fetchPanelWeek]: the 7-day load as one [Future.wait] over
///    all day x meal queries, assembled back in the exact order
///    the old serial loop produced (day offset 0..6, meal order as
///    passed), so totals and detail ordering are unchanged.
///
/// The memo lives in panel State (in-memory only, nothing is
/// persisted), so it can never outlive the build that computed it;
/// the build tag in the key is belt-and-braces so that if this
/// cache ever becomes longer-lived, a basis change still misses.

/// Mirror of the web BUILD stamp (`web/index.html`, `var BUILD`)
/// and `AppConst.buildTag`. Bump together with them whenever a
/// release changes any nutrient calculation basis (definitions,
/// adapter routing, estimate tables): the tag is part of every
/// cache key, so old-basis results can never be served under a
/// new basis. A unit test asserts the three stay in sync.
///
/// `.fix18` (edit-refresh fix, includes fix16): the batch is
/// still 17, the suffix distinguishes the residual-fix build.
/// Cache-key impact is one in-memory miss per panel — the memo
/// is panel-State only, nothing persisted is keyed by this tag,
/// so no stored data is invalidated or migrated.
const String panelComputeBuildTag = '20261227-17.fix26.35';

/// Two-lane content fingerprint. Two independent hash lanes make
/// an accidental collision (which would serve stale numbers)
/// negligible, while staying a pair of ints — building a giant
/// string key from every field on every rebuild would defeat the
/// purpose.
typedef PanelFingerprint = (int, int);

class _FingerprintBuilder {
  int _a = 0x2545;
  int _b = 0x9e37;

  void add(Object? value) {
    _a = Object.hash(_a, value);
    _b = Object.hash(value, _b, 0x51f7);
  }

  PanelFingerprint build() => (_a, _b);
}

/// Fingerprint of an intake list covering every field the budget
/// adapter, the estimate matcher and the panels read: identity,
/// amount/unit/type/date, meal name/brands/source/units (name and
/// brands drive category/specific-food estimate matching and the
/// beverage-water ratio), and every nutriment field including the
/// extra-nutrient map and the estimated-id list. Order matters:
/// detail lists render in record order. If a future calculation
/// reads a new field, add it here — a field missing from the
/// fingerprint is a stale-number bug.
PanelFingerprint intakeListFingerprint(List<IntakeEntity> intakes) {
  final fp = _FingerprintBuilder()..add(intakes.length);
  for (final intake in intakes) {
    fp
      ..add(intake.id)
      ..add(intake.amount)
      ..add(intake.unit)
      ..add(intake.type)
      ..add(intake.dateTime.microsecondsSinceEpoch);
    final meal = intake.meal;
    fp
      ..add(meal.code)
      ..add(meal.name)
      ..add(meal.brands)
      ..add(meal.url)
      ..add(meal.mealQuantity)
      ..add(meal.mealUnit)
      ..add(meal.servingQuantity)
      ..add(meal.servingUnit)
      ..add(meal.servingSize)
      ..add(meal.source);
    final n = meal.nutriments;
    fp
      ..add(n.energyKcal100)
      ..add(n.carbohydrates100)
      ..add(n.fat100)
      ..add(n.proteins100)
      ..add(n.sugars100)
      ..add(n.saturatedFat100)
      ..add(n.fiber100)
      ..add(n.monounsaturatedFat100)
      ..add(n.polyunsaturatedFat100)
      ..add(n.transFat100)
      ..add(n.cholesterol100)
      ..add(n.sodium100)
      ..add(n.salt100)
      ..add(n.saltSodiumBasis)
      ..add(n.potassium100)
      ..add(n.magnesium100)
      ..add(n.calcium100)
      ..add(n.iron100)
      ..add(n.zinc100)
      ..add(n.phosphorus100)
      ..add(n.vitaminA100)
      ..add(n.vitaminC100)
      ..add(n.vitaminD100)
      ..add(n.vitaminB6100)
      ..add(n.vitaminB12100)
      ..add(n.niacin100)
      ..add(n.dryResidue100)
      ..add(n.bicarbonate100)
      ..add(n.chloride100);
    final extra = n.extraNutrients100;
    if (extra == null) {
      fp.add(null);
    } else {
      final keys = extra.keys.toList()..sort();
      fp.add(keys.length);
      for (final key in keys) {
        fp
          ..add(key)
          ..add(extra[key]);
      }
    }
    final estimated = n.estimatedNutrientIds;
    if (estimated == null) {
      fp.add(null);
    } else {
      // Membership is what matters, not list order.
      final sorted = [...estimated]..sort();
      fp.add(sorted.length);
      for (final id in sorted) {
        fp.add(id);
      }
    }
  }
  return fp.build();
}

/// Fingerprint of engine [IntakeRecord]s (the quick-water records
/// the budget panel merges in): date, source and every amount.
PanelFingerprint intakeRecordListFingerprint(List<IntakeRecord> records) {
  final fp = _FingerprintBuilder()..add(records.length);
  for (final record in records) {
    fp
      ..add(record.date.microsecondsSinceEpoch)
      ..add(record.source);
    final keys = record.amounts.keys.toList()..sort();
    fp.add(keys.length);
    for (final key in keys) {
      fp
        ..add(key)
        ..add(record.amounts[key]);
    }
  }
  return fp.build();
}

/// Cache key for one panel computation. Covers the build tag
/// (calculation basis), which panel, the displayed window, the
/// anchor DATE (time of day is normalised away — the engine
/// evaluates whole calendar days, and a `DateTime.now()` anchor
/// must not miss the cache on every rebuild), the record-set
/// fingerprint, and every extra scalar input the caller passes in
/// [inputs] (sex, age, body weight, height, activity, reference
/// energy, quick-water fingerprint, ...). Callers must pass every
/// input their computation reads; when in doubt, add it — an
/// extra key part only costs a recompute, a missing one serves
/// stale numbers.
String panelComputeKey({
  required String panel,
  required bool weekly,
  required DateTime anchor,
  required PanelFingerprint records,
  Map<String, Object?> inputs = const {},
}) {
  final day =
      '${anchor.year.toString().padLeft(4, '0')}-'
      '${anchor.month.toString().padLeft(2, '0')}-'
      '${anchor.day.toString().padLeft(2, '0')}';
  final inputKeys = inputs.keys.toList()..sort();
  final buffer = StringBuffer()
    ..write(panelComputeBuildTag)
    ..write('|')
    ..write(panel)
    ..write(weekly ? '|week|' : '|day|')
    ..write(day)
    ..write('|')
    ..write(records.$1)
    ..write('.')
    ..write(records.$2);
  for (final key in inputKeys) {
    buffer
      ..write('|')
      ..write(key)
      ..write('=')
      ..write(inputs[key]);
  }
  return buffer.toString();
}

/// Small LRU memo for panel computations. Capacity defaults to 4:
/// both windows of the current day plus the previous day/window
/// stay warm (day/week toggling and paging back a day are instant),
/// and nothing unbounded accumulates while paging through history.
class PanelComputeMemo<T> {
  PanelComputeMemo({this.capacity = 4});

  final int capacity;
  final LinkedHashMap<String, T> _entries = LinkedHashMap();

  /// How many times a value was actually computed (cache misses).
  /// Exposed for tests and debugging; not shown in the UI.
  int computeCount = 0;

  T get(String key, T Function() compute) {
    if (_entries.containsKey(key)) {
      // Re-insert as most-recently-used.
      final hit = _entries.remove(key) as T;
      _entries[key] = hit;
      return hit;
    }
    computeCount++;
    final value = compute();
    _entries[key] = value;
    while (_entries.length > capacity) {
      _entries.remove(_entries.keys.first);
    }
    return value;
  }

  void clear() => _entries.clear();
}

/// Fetch the rolling 7 days ending on [anchor] (anchor day first,
/// then the previous 6) with every day x fetcher query in flight
/// at once via [Future.wait], instead of the old serial loop
/// (7 days x 5 meals = 35 sequential database round-trips).
///
/// Assembly order is exactly the serial loop's order — day offset
/// 0..6, and within a day the [fetchers] order (breakfast, lunch,
/// dinner, snack, supplement) — regardless of completion order,
/// so sums and per-record detail ordering do not change. If any
/// query fails the returned future fails (after the rest settle,
/// [Future.wait]'s default), matching the old all-or-nothing
/// fallback in the panels.
Future<List<T>> fetchPanelWeek<T>({
  required DateTime anchor,
  required List<Future<List<T>> Function(DateTime day)> fetchers,
}) async {
  final anchorDay = DateTime(anchor.year, anchor.month, anchor.day);
  final futures = <Future<List<T>>>[
    for (var offset = 0; offset < 7; offset++)
      for (final fetch in fetchers)
        // Future.sync starts the query now and turns a synchronous
        // throw (e.g. an unregistered locator) into a future error,
        // so one bad fetcher cannot stop the others from launching.
        Future<List<T>>.sync(
          () => fetch(anchorDay.subtract(Duration(days: offset))),
        ),
  ];
  final chunks = await Future.wait(futures);
  return [for (final chunk in chunks) ...chunk];
}
