import 'dart:convert';

import 'package:logging/logging.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:opennutritracker/core/data/data_source/config_data_source.dart';
import 'package:opennutritracker/core/data/dbo/intake_type_dbo.dart';
import 'package:opennutritracker/core/data/dbo/tracked_day_dbo.dart';
import 'package:opennutritracker/core/domain/entity/config_entity.dart';
import 'package:opennutritracker/core/utils/calc/day_boundary_calc.dart';
import 'package:opennutritracker/core/utils/demo_data_signal.dart';
import 'package:opennutritracker/core/utils/extensions.dart';
import 'package:opennutritracker/core/utils/hive_db_provider.dart';
import 'package:opennutritracker/core/utils/tracked_day_lock.dart';
import 'package:opennutritracker/core/utils/tracked_day_reconciler.dart';

final _log = Logger('DemoRegistry');

/// Registry of exactly the rows one demo seed wrote (P0-01).
///
/// Demo data used to be indistinguishable from real data once
/// seeded: the first real record only cleared the isDemoData
/// flag and left every sample row in place, so sample meals
/// kept counting into totals, trends, recent/frequent lists and
/// exports. The seed now records the ids of everything it
/// writes, and leaving demo mode (banner exit or first real
/// record) deletes exactly those rows — real rows added during
/// the demo (water, weight, imports, custom foods in the shared
/// libraries, another profile's data) are never touched.
///
/// Stored in SharedPreferences keyed by profile id: it must
/// survive restarts, must not live in a per-profile Hive box
/// that a wipe clears, and carries no personal data beyond row
/// ids and the profile's pre-demo name/photo path (restored on
/// exit so switching a real library to demo and back loses
/// nothing).
class DemoRegistry {
  final String profileId;
  final List<String> intakeIds;
  final List<String> activityIds;
  final List<String> waterIds;
  final List<String> fastingIds;

  /// Weight rows are keyed by day, so the seeded value rides
  /// along: a row the user overwrote with their own weigh-in
  /// during the demo no longer matches and is kept.
  final Map<String, double> weightByDayKey;

  /// Tracked-day row keys (yyyy-MM-dd) the seed created.
  final List<String> trackedDayKeys;

  /// Seeded recipes live in the SHARED recipe library; only
  /// these ids are removed on exit, never the whole library.
  final List<String> recipeIds;

  /// Seeded activity templates (shared library, keyed by name):
  /// name + the seeded values, so a template the user edited
  /// during the demo is kept, and a pre-existing real template
  /// the seed skipped is never registered.
  final List<({String name, double typicalKcal, String? notes})> templates;

  /// Profile identity before the seed renamed it to the demo
  /// persona; restored on exit.
  final bool hasRealUserBasics;
  final String? previousProfileName;
  final String? previousProfileImagePath;

  const DemoRegistry({
    required this.profileId,
    this.intakeIds = const [],
    this.activityIds = const [],
    this.waterIds = const [],
    this.fastingIds = const [],
    this.weightByDayKey = const {},
    this.trackedDayKeys = const [],
    this.recipeIds = const [],
    this.templates = const [],
    this.hasRealUserBasics = false,
    this.previousProfileName,
    this.previousProfileImagePath,
  });

  static String prefsKey(String profileId) => 'demo_registry_v1_$profileId';

  Map<String, dynamic> toJson() => {
    'profileId': profileId,
    'intakeIds': intakeIds,
    'activityIds': activityIds,
    'waterIds': waterIds,
    'fastingIds': fastingIds,
    'weightByDayKey': weightByDayKey,
    'trackedDayKeys': trackedDayKeys,
    'recipeIds': recipeIds,
    'templates': [
      for (final t in templates)
        {'name': t.name, 'typicalKcal': t.typicalKcal, 'notes': t.notes},
    ],
    'hasRealUserBasics': hasRealUserBasics,
    'previousProfileName': previousProfileName,
    'previousProfileImagePath': previousProfileImagePath,
  };

  static DemoRegistry? fromJson(Object? raw) {
    if (raw is! Map) return null;
    List<String> ids(String key) => [
      for (final v in (raw[key] as List? ?? const []))
        if (v is String) v,
    ];
    final profileId = raw['profileId'];
    if (profileId is! String || profileId.isEmpty) return null;
    final weights = <String, double>{};
    final rawWeights = raw['weightByDayKey'];
    if (rawWeights is Map) {
      rawWeights.forEach((k, v) {
        if (k is String && v is num) weights[k] = v.toDouble();
      });
    }
    return DemoRegistry(
      profileId: profileId,
      intakeIds: ids('intakeIds'),
      activityIds: ids('activityIds'),
      waterIds: ids('waterIds'),
      fastingIds: ids('fastingIds'),
      weightByDayKey: weights,
      trackedDayKeys: ids('trackedDayKeys'),
      recipeIds: ids('recipeIds'),
      templates: [
        for (final t in (raw['templates'] as List? ?? const []))
          if (t is Map && t['name'] is String && t['typicalKcal'] is num)
            (
              name: t['name'] as String,
              typicalKcal: (t['typicalKcal'] as num).toDouble(),
              notes: t['notes'] as String?,
            ),
      ],
      hasRealUserBasics: raw['hasRealUserBasics'] == true,
      previousProfileName: raw['previousProfileName'] as String?,
      previousProfileImagePath: raw['previousProfileImagePath'] as String?,
    );
  }
}

Future<DemoRegistry?> readDemoRegistry(String profileId) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(DemoRegistry.prefsKey(profileId));
    if (raw == null) return null;
    return DemoRegistry.fromJson(jsonDecode(raw));
  } catch (e) {
    _log.warning('Could not read demo registry: $e');
    return null;
  }
}

Future<void> writeDemoRegistry(DemoRegistry registry) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(
    DemoRegistry.prefsKey(registry.profileId),
    jsonEncode(registry.toJson()),
  );
}

Future<void> deleteDemoRegistry(String profileId) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(DemoRegistry.prefsKey(profileId));
  } catch (e) {
    _log.warning('Could not delete demo registry: $e');
  }
}

/// Deletes exactly the rows [registry] recorded from the active
/// profile's boxes plus the seeded shared-library entries, then
/// reconciles tracked-day rows against what remains (totals
/// re-summed from surviving entries, demo activity credit
/// removed from goals) and drops seeded tracked-day rows that
/// no longer list anything, so trends/exports see no sample
/// residue. Rows not in the registry — real data added during
/// the demo, imports, other profiles, the rest of the shared
/// libraries — are untouched.
///
/// The caller must have the registry's profile active. Runs
/// under the tracked-day lock (reentrant: the first-real-record
/// hook fires inside writers that already hold it).
Future<void> clearRegisteredDemoRows(
  HiveDBProvider db,
  DemoRegistry registry,
) async {
  await withTrackedDayLock(() async {
    final config = ConfigEntity.fromConfigDBO(
      ConfigDataSource(db).getConfigNow(),
    );
    final offset = DayBoundaryCalc.totalMinutesOf(
      config.dayStartOffsetHours,
      config.dayStartOffsetMinutes,
    );
    String activityKey(DateTime date, String? externalId) =>
        DayBoundaryCalc.dayKeyOf(
          date,
          offset,
          clockReading: externalId != null,
        );

    // What each tracked-day row's goal currently credits, before
    // the demo activities go: reconcile then removes exactly the
    // demo share of the goal and keeps any real activity credit.
    final creditedBurned = <String, double>{};
    for (final activity in db.userActivityBox.values) {
      final key = activityKey(activity.date, activity.externalId);
      creditedBurned[key] =
          (creditedBurned[key] ?? 0) +
          (activity.burnedKcal.isFinite ? activity.burnedKcal : 0);
    }

    Future<void> deleteByIds<T>(
      Iterable<MapEntry<dynamic, T>> entries,
      Set<String> ids,
      String Function(T) idOf,
      Future<void> Function(List<dynamic>) deleteKeys,
    ) async {
      if (ids.isEmpty) return;
      final keys = [
        for (final entry in entries)
          if (ids.contains(idOf(entry.value))) entry.key,
      ];
      if (keys.isNotEmpty) await deleteKeys(keys);
    }

    await deleteByIds(
      db.intakeBox.toMap().entries,
      registry.intakeIds.toSet(),
      (dbo) => dbo.id,
      db.intakeBox.deleteAll,
    );
    await deleteByIds(
      db.userActivityBox.toMap().entries,
      registry.activityIds.toSet(),
      (dbo) => dbo.id,
      db.userActivityBox.deleteAll,
    );
    await deleteByIds(
      db.waterIntakeBox.toMap().entries,
      registry.waterIds.toSet(),
      (dbo) => dbo.id,
      db.waterIntakeBox.deleteAll,
    );
    await deleteByIds(
      db.fastingBox.toMap().entries,
      registry.fastingIds.toSet(),
      (dbo) => dbo.id,
      db.fastingBox.deleteAll,
    );
    await deleteByIds(
      db.recipeBox.toMap().entries,
      registry.recipeIds.toSet(),
      (dbo) => dbo.id,
      db.recipeBox.deleteAll,
    );

    // Weight rows: only the exact seeded value on its day. A
    // weigh-in the user logged over it during the demo differs
    // and stays.
    if (registry.weightByDayKey.isNotEmpty) {
      final keys = <dynamic>[];
      for (final entry in db.weightLogBox.toMap().entries) {
        final seeded = registry.weightByDayKey[entry.value.date.toParsedDay()];
        if (seeded != null && (entry.value.weightKg - seeded).abs() < 1e-9) {
          keys.add(entry.key);
        }
      }
      if (keys.isNotEmpty) await db.weightLogBox.deleteAll(keys);
    }

    // Seeded templates only, and only while they still hold the
    // seeded values (an edited template is the user's now).
    if (registry.templates.isNotEmpty) {
      final keys = <dynamic>[];
      for (final entry in db.customActivityTemplateBox.toMap().entries) {
        final dbo = entry.value;
        final seeded = registry.templates.any(
          (t) =>
              t.name == dbo.name &&
              t.typicalKcal == dbo.typicalKcal &&
              t.notes == dbo.notes,
        );
        if (seeded) keys.add(entry.key);
      }
      if (keys.isNotEmpty) {
        await db.customActivityTemplateBox.deleteAll(keys);
      }
    }

    // Tracked days: totals/goals reconciled against survivors,
    // then seeded rows listing nothing are removed outright so
    // no zeroed sample day lingers in trends.
    await reconcileTrackedDays(
      db,
      offsetMinutes: offset,
      creditedBurned: creditedBurned,
    );
    if (registry.trackedDayKeys.isNotEmpty) {
      final listedKeys = <String>{
        for (final dbo in db.intakeBox.values)
          DayBoundaryCalc.dayKeyOf(dbo.dateTime, offset),
        for (final dbo in db.userActivityBox.values)
          activityKey(dbo.date, dbo.externalId),
      };
      final keys = [
        for (final key in registry.trackedDayKeys)
          if (!listedKeys.contains(key) &&
              db.trackedDayBox.containsKey(key) &&
              // fix16: seeded rows carry no per-nutrient goals, so a
              // non-null goal is the user's own setting made during
              // the demo — deleting the row silently reset it to
              // un-customised. Keep such rows (totals already
              // reconciled to survivors above, so no sample amount
              // lingers); only pure sample rows are removed.
              !trackedDayHasUserNutrientGoals(db.trackedDayBox.get(key)!))
            key,
      ];
      if (keys.isNotEmpty) await db.trackedDayBox.deleteAll(keys);
    }
  });
  await deleteDemoRegistry(registry.profileId);
  _log.info('Cleared registered demo rows for ${registry.profileId}');
}

/// First real record while sample data is active (P0-01): clear
/// exactly the registered sample rows BEFORE the real record is
/// stored (the usecase hook runs first), so the real record
/// never mixes with sample rows in totals, trends,
/// recent/frequent lists or exports, and its tracked-day update
/// starts from reconciled rows. Real rows added during the demo
/// survive; the profile name/photo the seed replaced are
/// restored via [restoreProfile]. The demo body profile stays
/// until the user sets up their own — deleting it here would
/// strand the in-flight add with no user to log against.
///
/// Legacy demo data seeded before the registry existed has no
/// row list to clear safely: only the flag is cleared (the
/// banner exit remains the consented full-wipe path), rather
/// than blanket-deleting rows that may include real additions
/// or an imported library.

/// Legacy demo fingerprint (17修复循环, fix13): name ->
/// (kcal, carbs, fat, protein) per 100g hand-written demo
/// constants, plus the meal slots buildDailyIntakes can put
/// each food in.
const _legacyDemoFoods =
    <String, ((double, double, double, double), Set<IntakeTypeDBO>)>{
      'Oatmeal': (
        (150, 27, 3, 5),
        {IntakeTypeDBO.breakfast, IntakeTypeDBO.dinner},
      ),
      'Brown rice': (
        (123, 26, 1, 3),
        {IntakeTypeDBO.breakfast, IntakeTypeDBO.dinner},
      ),
      'Wholegrain bread': (
        (265, 49, 3.5, 9),
        {IntakeTypeDBO.breakfast, IntakeTypeDBO.dinner},
      ),
      'Chicken breast': ((165, 0, 3.6, 31), {IntakeTypeDBO.lunch}),
      'Greek yogurt': ((59, 3.6, 0.4, 10), {IntakeTypeDBO.lunch}),
      'Salmon fillet': ((208, 0, 13, 20), {IntakeTypeDBO.lunch}),
      'Olive oil': ((884, 0, 100, 0), {IntakeTypeDBO.dinner}),
      'Almonds': ((579, 22, 50, 21), {IntakeTypeDBO.snack}),
      'Banana': ((89, 23, 0.3, 1.1), {IntakeTypeDBO.snack}),
      'Apple': ((52, 14, 0.2, 0.3), {IntakeTypeDBO.snack}),
      'Broccoli': ((35, 7, 0.4, 2.4), {IntakeTypeDBO.dinner}),
    };

/// Demo activity pool codes (demo_content.dart demoActivityPool).
const _legacyDemoActivityCodes = {'12150', '01015', '03015'};

/// Identify legacy (pre-registry) demo rows by group fingerprint.
///
/// fix12 required the seed clock hours (8/13/16/19) verbatim and
/// one dominant meal code per food (>=80%), and only ran while
/// the demo flag was still on. Workers legacy data survived the
/// first real record because any of these can differ in the
/// wild: the flag was already cleared by an earlier first
/// record, the rows are read in another timezone than they were
/// seeded in (cloud vs device browser shifts every hour), or
/// the profile was seeded more than once (each seed mints new
/// meal codes, so no code reaches 80%). The fingerprint now
/// rests on what cannot drift: exact name+macro tuple, the
/// meal slot the seeder puts the food in, and the seed time
/// pattern minute<45 / second=0 (jitteredTime) — a real record
/// logged at a wall-clock second of exactly 0, in the demo
/// slot, with the demo constants, repeated across >=50 rows /
/// >=10 days / >=8 foods, is not a plausible real library.
/// Rows whose meal code spans <4 distinct days are dropped
/// (one-off real copies); multiple seed codes per food are all
/// kept. Below the group gate returns null (flag-only, never
/// guess-delete).
///
/// Demo activities/water are included so tracked-day rows can
/// actually be removed (calendar dots): activity = pool code,
/// integer duration 25-64, seed time pattern, exactly one hour
/// before that day's demo dinner hour (timezone-proof), no
/// external id / user kcal. Water = 200-600ml in 100ml steps,
/// seed time pattern, hour offset {0,3,7,10,13} from that
/// day's demo breakfast hour, and only on days with >=2 such
/// rows (the seeder writes 2-4/day). Weight/fasting rows are
/// not guessed at.
DemoRegistry? identifyLegacyDemoRegistry(HiveDBProvider db, String profileId) {
  bool seedTime(DateTime at) => at.minute < 45 && at.second == 0;
  String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  final matched =
      <
        ({
          String id,
          String name,
          String? code,
          DateTime at,
          IntakeTypeDBO type,
        })
      >[];
  for (final dbo in db.intakeBox.values) {
    final fp = _legacyDemoFoods[dbo.meal.name];
    if (fp == null || !fp.$2.contains(dbo.type)) continue;
    final n = dbo.meal.nutriments;
    bool eq(double? v, double e) => v != null && (v - e).abs() < 1e-9;
    if (!eq(n.energyKcal100, fp.$1.$1) ||
        !eq(n.carbohydrates100, fp.$1.$2) ||
        !eq(n.fat100, fp.$1.$3) ||
        !eq(n.proteins100, fp.$1.$4)) {
      continue;
    }
    if (!seedTime(dbo.dateTime)) continue;
    matched.add((
      id: dbo.id,
      name: dbo.meal.name!,
      code: dbo.meal.code,
      at: dbo.dateTime,
      type: dbo.type,
    ));
  }

  // Keep only meal codes that recur across >=4 distinct days:
  // every seed's code does; a real one-off copy does not.
  final codeDays = <String, Set<String>>{};
  for (final m in matched) {
    codeDays.putIfAbsent('${m.name}|${m.code}', () => {}).add(dayKey(m.at));
  }
  final kept = [
    for (final m in matched)
      if ((codeDays['${m.name}|${m.code}']?.length ?? 0) >= 4) m,
  ];
  final days = {for (final m in kept) dayKey(m.at)};
  final foods = {for (final m in kept) m.name};
  if (kept.length < 50 || days.length < 10 || foods.length < 8) return null;

  // Per-day demo breakfast/dinner hour anchors (timezone-proof
  // relative offsets for activity/water identification).
  final breakfastHour = <String, int>{};
  final dinnerHour = <String, int>{};
  for (final m in kept) {
    if (m.type == IntakeTypeDBO.breakfast) {
      breakfastHour[dayKey(m.at)] = m.at.hour;
    }
    if (m.type == IntakeTypeDBO.dinner) dinnerHour[dayKey(m.at)] = m.at.hour;
  }

  final activityIds = <String>[];
  for (final dbo in db.userActivityBox.values) {
    if (!_legacyDemoActivityCodes.contains(dbo.physicalActivityDBO.code)) {
      continue;
    }
    if (dbo.externalId != null || dbo.userKcal != null) continue;
    if (dbo.duration != dbo.duration.roundToDouble() ||
        dbo.duration < 25 ||
        dbo.duration > 64) {
      continue;
    }
    if (!seedTime(dbo.date)) continue;
    final dinner = dinnerHour[dayKey(dbo.date)];
    if (dinner == null || dbo.date.hour != (dinner - 1) % 24) continue;
    activityIds.add(dbo.id);
  }

  final waterByDay = <String, List<String>>{};
  for (final dbo in db.waterIntakeBox.values) {
    final amount = dbo.amountMl;
    if (amount < 200 || amount > 600 || amount % 100 != 0) continue;
    if (!seedTime(dbo.dateTime)) continue;
    final breakfast = breakfastHour[dayKey(dbo.dateTime)];
    if (breakfast == null) continue;
    if (!{0, 3, 7, 10, 13}.contains((dbo.dateTime.hour - breakfast) % 24)) {
      continue;
    }
    waterByDay.putIfAbsent(dayKey(dbo.dateTime), () => []).add(dbo.id);
  }
  final waterIds = [
    for (final ids in waterByDay.values)
      if (ids.length >= 2) ...ids,
  ];

  return DemoRegistry(
    profileId: profileId,
    intakeIds: [for (final m in kept) m.id],
    activityIds: activityIds,
    waterIds: waterIds,
    trackedDayKeys: days.toList(),
  );
}

Future<bool> clearDemoOnFirstRealRecord({
  required HiveDBProvider db,
  required String profileId,
  required Future<bool> Function() readIsDemoData,
  required Future<void> Function(bool) writeIsDemoData,
  required Future<void> Function(DemoRegistry registry) restoreProfile,

  /// The active profile still carries the demo persona
  /// ('Alex Demo'). Legacy rows whose first real record already
  /// cleared the flag (fix12 and earlier) are otherwise never
  /// re-examined; the persona plus the strict group fingerprint
  /// is the safe re-entry. A renamed profile is the user's and
  /// is never touched.
  bool isDemoPersona = false,
}) async {
  final isDemo = await readIsDemoData();
  if (!isDemo && !isDemoPersona) return false;
  var clearedAny = false;
  final registry = await readDemoRegistry(profileId);
  if (registry != null && registry.profileId == profileId) {
    await clearRegisteredDemoRows(db, registry);
    await restoreProfile(registry);
    clearedAny = true;
  }
  // Legacy rows can coexist with a registry (seeded before it
  // existed, then reseeded): identify whatever sample rows
  // remain after the registered clear.
  final legacy = identifyLegacyDemoRegistry(db, profileId);
  if (legacy != null) {
    await clearRegisteredDemoRows(db, legacy);
    _log.info('Cleared legacy demo rows by fingerprint for $profileId');
    clearedAny = true;
  } else if (!clearedAny) {
    _log.warning(
      'Demo data without a registry for $profileId; '
      'fingerprint gate not met, clearing the flag only',
    );
  }
  if (!isDemo && !clearedAny) return false;
  if (isDemo) await writeIsDemoData(false);
  DemoDataSignal.notifyCleared();
  return true;
}

/// True when a tracked-day row carries any user-set per-nutrient
/// goal. Demo-seeded rows have all ten null, so a non-null value
/// can only be the user's own setting (fix16).
bool trackedDayHasUserNutrientGoals(TrackedDayDBO row) =>
    row.fibreGoal != null ||
    row.satFatGoal != null ||
    row.sugarsGoal != null ||
    row.sodiumGoal != null ||
    row.calciumGoal != null ||
    row.ironGoal != null ||
    row.potassiumGoal != null ||
    row.vitaminDGoal != null ||
    row.vitaminB12Goal != null ||
    row.magnesiumGoal != null;
