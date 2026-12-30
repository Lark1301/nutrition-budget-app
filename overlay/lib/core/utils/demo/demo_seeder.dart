import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:logging/logging.dart';
import 'package:opennutritracker/core/data/dbo/intake_dbo.dart';
import 'package:opennutritracker/core/data/dbo/tracked_day_dbo.dart';
import 'package:opennutritracker/core/data/dbo/water_intake_dbo.dart';
import 'package:opennutritracker/core/data/dbo/weight_log_dbo.dart';
import 'package:opennutritracker/core/data/data_source/user_activity_dbo.dart';
import 'package:opennutritracker/core/data/repository/config_repository.dart';
import 'package:opennutritracker/core/data/repository/intake_repository.dart';
import 'package:opennutritracker/core/data/repository/tracked_day_repository.dart';
import 'package:opennutritracker/core/data/repository/user_activity_repository.dart';
import 'package:opennutritracker/core/data/repository/water_intake_repository.dart';
import 'package:opennutritracker/core/data/repository/weight_log_repository.dart';
import 'package:opennutritracker/core/domain/entity/profile_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_activity_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_gender_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_pal_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_weight_goal_entity.dart';
import 'package:opennutritracker/core/domain/entity/weight_log_entity.dart';
import 'package:opennutritracker/core/domain/usecase/add_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/add_user_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/delete_all_user_data_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_profiles_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/update_profile_usecase.dart';
import 'package:opennutritracker/core/utils/calc/calorie_goal_calc.dart';
import 'package:opennutritracker/core/utils/calc/macro_calc.dart';
import 'package:opennutritracker/core/utils/calc/met_calc.dart';
import 'package:opennutritracker/core/utils/demo/demo_content.dart';
import 'package:opennutritracker/core/utils/demo/demo_registry.dart';
import 'package:opennutritracker/core/utils/demo_data_signal.dart';
import 'package:opennutritracker/core/utils/extensions.dart';
import 'package:opennutritracker/core/utils/demo/unsplash_attribution.dart';
import 'package:opennutritracker/core/utils/hive_db_provider.dart';
import 'package:opennutritracker/core/utils/id_generator.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/user_image_storage.dart';
import 'package:opennutritracker/core/utils/url_const.dart';
import 'package:opennutritracker/core/utils/widget/calorie_widget_writer.dart';
import 'package:opennutritracker/features/fasting/data/repository/fasting_repository.dart';
import 'package:opennutritracker/features/fasting/domain/entity/fasting_session_entity.dart';
import 'package:opennutritracker/features/fasting/domain/usecase/acknowledge_fasting_warning_usecase.dart';
import 'package:path_provider/path_provider.dart';

final _log = Logger('DemoSeeder');

const _demoProfileName = 'Alex Demo';

/// What varies between the exhaustive dev QA fixture and the shorter,
/// always-on-track dataset shown to a prospective user who taps "try it
/// with sample data" before onboarding. Everything else — the food set,
/// the macro-targeting algorithm, recipes, activity pool — is identical
/// (see `demo_content.dart`).
class DemoSeedOptions {
  final int daysOfHistory;

  /// Chance any day beyond [guaranteedStreakDays] misses its calorie goal
  /// outright. Zero means every day lands on-track by construction — no
  /// separate "flattering" content needed, just this dial.
  final double missedDayProbability;
  final int guaranteedStreakDays;

  /// Weight-log starting point — the trend runs from this down to the
  /// demo user's current weight (87kg) across [daysOfHistory].
  final double startWeightKg;

  /// Dev fixture only: explicitly replace whatever is in the active
  /// profile and shared libraries. Onboarding demo seeding must
  /// never do this (P0-01) — it refuses a profile with real data
  /// instead of wiping it.
  final bool wipeExistingData;

  const DemoSeedOptions({
    required this.daysOfHistory,
    required this.missedDayProbability,
    required this.guaranteedStreakDays,
    required this.startWeightKg,
    this.wipeExistingData = false,
  });

  /// The exhaustive year-long QA fixture used by `lib/dev/main_dev.dart` —
  /// deliberately imperfect (missed days, a realistic weight-loss plateau)
  /// so every screen and edge case gets exercised.
  static const dev = DemoSeedOptions(
    daysOfHistory: 365,
    missedDayProbability: 0.10,
    guaranteedStreakDays: 15,
    startWeightKg: 96.0,
    wipeExistingData: true,
  );

  /// The public "try it with sample data" onboarding fixture — three
  /// weeks, always on-track, so a prospective user's first impression is
  /// a polished one. The weight trend runs the demo user's actual
  /// -0.4kg/week goal literally (unlike [dev]'s deliberately-undershot
  /// year-long plateau — a 3-week window is too short for a plateau to
  /// read as realistic).
  static const onboarding = DemoSeedOptions(
    daysOfHistory: 21,
    missedDayProbability: 0.0,
    guaranteedStreakDays: 21,
    startWeightKg: 87.0 + 0.4 * 3,
  );
}

/// Fills an empty (or already-demo) active profile with realistic
/// demo data — a named, photographed user
/// profile, daily meals sized to hit (and, per [options], rarely or never
/// exceed) both the calorie and macro goals, activities on roughly half
/// the days, noisy (not cyclical) weight/water history, several recipes,
/// a saved activity template, and fasting sessions in every state.
///
/// Builds every day's records in memory first and writes each box with a
/// single bulk `addAll` call — a sequential per-day/per-usecase await loop
/// would take minutes for [DemoSeedOptions.dev]'s 365 days.
///
/// Called from two places: `lib/dev/main_dev.dart` (dev-only, [DemoSeedOptions.dev])
/// and the onboarding intro page's "try it with sample data" link
/// ([DemoSeedOptions.onboarding], shipped in every build).
Future<void> seedDemoData(
  DemoSeedOptions options, {
  // fix25 (GY ruling): demo profile is NOT exempt from real
  // birthday/height/weight — onboarding passes the user's actual
  // values; only the dev fixture keeps the fictional persona.
  UserEntity? realUser,
}) async {
  _log.info('Seeding demo data (${options.daysOfHistory} days)...');
  // Reproducible fixture even when seedDemoData runs more than once in
  // the same process (exit demo → try sample data again, or repeated
  // `just dev_seed` hot-restarts that skip a full process restart).
  resetDemoRng();

  final db = locator<HiveDBProvider>();
  final profileId = db.activeProfileId;
  final activeBefore = locator<GetProfilesUsecase>().getActiveProfile();
  final existingRegistry = await readDemoRegistry(profileId);
  // On a reseed the registry still holds the identity from before
  // the first seed; the current profile is the demo persona and
  // must not become the "previous" identity.
  final previousProfileName =
      existingRegistry?.previousProfileName ?? activeBefore?.name;
  final previousProfileImagePath =
      existingRegistry?.previousProfileImagePath ?? activeBefore?.imagePath;

  if (options.wipeExistingData) {
    await _wipeActiveProfileAndDemoContent();
    await deleteDemoRegistry(profileId);
  } else if (existingRegistry != null &&
      existingRegistry.profileId == profileId) {
    // Reseeding demo data: remove exactly the previous sample rows.
    // Real rows added during the demo and the shared libraries stay.
    await clearRegisteredDemoRows(db, existingRegistry);
  } else {
    final configBefore = await locator<ConfigRepository>().getConfig();
    if (configBefore.isDemoData) {
      throw StateError(
        'Demo data without a registry cannot be reseeded safely; '
        'exit demo mode first.',
      );
    }
    if (_hasRealProfileData(db)) {
      throw StateError(
        'Refusing to seed demo data over a profile with real data.',
      );
    }
  }

  final now = DateTime.now();
  final startOfToday = DateTime(now.year, now.month, now.day);
  final user = realUser ?? _demoUser(startOfToday);
  // fix26.53 R036: registry + flag first, so a mid-seed failure
  // still leaves a visible, exitable demo instead of a stranded
  // half-seeded profile with no banner.
  await writeDemoRegistry(
    DemoRegistry(
      profileId: profileId,
      hasRealUserBasics: realUser != null,
      previousProfileName: previousProfileName,
      previousProfileImagePath: previousProfileImagePath,
    ),
  );
  await locator<AddConfigUsecase>().setConfigIsDemoData(true);
  await locator<AddUserUsecase>().addUser(user);
  await locator<AcknowledgeFastingWarningUseCase>()();

  // Hand-picked Unsplash photos, reused across every day's intake entries
  // — see unsplash_attribution.dart for why these are hardcoded photo ids
  // rather than a live search.
  final foods = await buildDemoFoods();
  await _setupActiveProfile();

  // Base (activity-free) goal, computed once — recomputing per day via the
  // async usecases would mean thousands of repeated Hive reads for a value
  // that doesn't change day to day for a fixed user/config.
  final config = await locator<ConfigRepository>().getConfig();
  final baseKcalGoal = CalorieGoalCalc.getTotalKcalGoal(
    user,
    0,
    kcalUserAdjustment: config.userKcalAdjustment,
    caloriesTaperEnabled: user.caloriesTaperEnabled,
  );
  final baseCarbsGoal = MacroCalc.getTotalCarbsGoal(
    baseKcalGoal,
    userCarbsGoal: config.userCarbGoalPct,
  );
  final baseFatGoal = MacroCalc.getTotalFatsGoal(
    baseKcalGoal,
    userFatsGoal: config.userFatGoalPct,
  );
  final baseProteinGoal = MacroCalc.getTotalProteinsGoal(
    baseKcalGoal,
    userProteinsGoal: config.userProteinGoalPct,
  );

  final intakeDBOs = <IntakeDBO>[];
  final activityDBOs = <UserActivityDBO>[];
  final trackedDayDBOs = <TrackedDayDBO>[];
  final waterIntakeDBOs = <WaterIntakeDBO>[];

  for (var daysAgo = options.daysOfHistory - 1; daysAgo >= 0; daysAgo--) {
    final day = startOfToday.subtract(Duration(days: daysAgo));

    // Activity on roughly half of all days, always including today so the
    // Home screen has something to show immediately after seeding.
    var activityBurnedKcal = 0.0;
    if (daysAgo == 0 || demoRng.nextDouble() < 0.5) {
      final activity =
          demoActivityPool[demoRng.nextInt(demoActivityPool.length)];
      final duration = 25.0 + demoRng.nextInt(40); // 25-64 min
      final burnedKcal = METCalc.getTotalBurnedKcal(user, activity, duration);
      activityBurnedKcal = burnedKcal;
      activityDBOs.add(
        UserActivityDBO.fromUserActivityEntity(
          UserActivityEntity(
            IdGenerator.getUniqueID(),
            duration,
            burnedKcal,
            jitteredTime(day, 18),
            activity,
          ),
        ),
      );
    }

    // Mirrors ActivityDetailBloc._updateTrackedDay: burned activity kcal
    // raises the day's calorie (and proportional macro) headroom.
    final dayKcalGoal = baseKcalGoal + activityBurnedKcal;
    final dayCarbsGoal =
        baseCarbsGoal + MacroCalc.getTotalCarbsGoal(activityBurnedKcal);
    final dayFatGoal =
        baseFatGoal + MacroCalc.getTotalFatsGoal(activityBurnedKcal);
    final dayProteinGoal =
        baseProteinGoal + MacroCalc.getTotalProteinsGoal(activityBurnedKcal);

    // The most recent [guaranteedStreakDays] are always on-track,
    // guaranteeing a current streak of that length (Trends' "current"
    // streak is the run ending today, within whichever window chip is
    // selected — the default 7d chip only ever looks at 7 days, so a
    // longer guaranteed run only shows once the 30d/90d/All chip is
    // picked). Beyond that, each day has a [missedDayProbability] chance
    // of missing the goal outright (an over- or under-shoot well past the
    // "on track" tolerance) — zero for the onboarding fixture, so every
    // day lands on-track by construction. The boundary day is always
    // forced to miss (rather than left to the random roll) so a nonzero
    // streak comes out to exactly [guaranteedStreakDays], not "at least".
    final isMissedDay =
        options.missedDayProbability > 0 &&
        (daysAgo == options.guaranteedStreakDays ||
            (daysAgo > options.guaranteedStreakDays &&
                demoRng.nextDouble() < options.missedDayProbability));
    final double deficit;
    if (isMissedDay) {
      final overate = demoRng.nextBool();
      // Over by 550-1449 kcal (exceeds the >500-over "on track" limit) or
      // under by 1050-1549 kcal (exceeds the >=1000-under limit) — see
      // TrackedDayEntity._hasExceededMaxKcalDifferenceGoal.
      deficit = overate
          ? -(550.0 + demoRng.nextInt(900))
          : (1050.0 + demoRng.nextInt(500));
    } else {
      // 200-749 kcal under goal — comfortably inside the "on track" band
      // and consistent with this demo user's "lose weight" goal. Random
      // rather than a fixed cycle so the calorie trend graph looks like
      // an actual person's data instead of a repeating sawtooth.
      deficit = 200.0 + demoRng.nextInt(550);
    }
    final targetKcal = dayKcalGoal - deficit;

    // Scale the day's macro targets by the same ratio as the calorie
    // target, so a day eaten under goal is also under its macro goals
    // (macros should "rarely exceed" per-goal, not just calories).
    final kcalRatio = targetKcal / dayKcalGoal;
    final targetMacros = (
      carbs: dayCarbsGoal * kcalRatio,
      fat: dayFatGoal * kcalRatio,
      protein: dayProteinGoal * kcalRatio,
    );

    final dayIntakes = buildDailyIntakes(day, targetMacros, foods);
    intakeDBOs.addAll(dayIntakes.map(IntakeDBO.fromIntakeEntity));

    final totalKcal = dayIntakes.fold(0.0, (sum, i) => sum + i.totalKcal);
    final totalCarbs = dayIntakes.fold(0.0, (sum, i) => sum + i.totalCarbsGram);
    final totalFat = dayIntakes.fold(0.0, (sum, i) => sum + i.totalFatsGram);
    final totalProtein = dayIntakes.fold(
      0.0,
      (sum, i) => sum + i.totalProteinsGram,
    );

    trackedDayDBOs.add(
      TrackedDayDBO(
        day: day,
        calorieGoal: dayKcalGoal,
        caloriesTracked: totalKcal,
        carbsGoal: dayCarbsGoal,
        carbsTracked: totalCarbs,
        fatGoal: dayFatGoal,
        fatTracked: totalFat,
        proteinGoal: dayProteinGoal,
        proteinTracked: totalProtein,
        // fix26.56 (row30): demo rows carry their split snapshot too.
        carbsGoalPct: dayKcalGoal > 0 ? dayCarbsGoal * 4 / dayKcalGoal : null,
        fatGoalPct: dayKcalGoal > 0 ? dayFatGoal * 9 / dayKcalGoal : null,
        proteinGoalPct: dayKcalGoal > 0
            ? dayProteinGoal * 4 / dayKcalGoal
            : null,
      ),
    );

    waterIntakeDBOs.addAll(
      buildDailyWater(day).map(WaterIntakeDBO.fromWaterIntakeEntity),
    );
  }

  final weightDBOs = _buildWeightLog(
    startOfToday,
    user.weightKG,
    options,
    startWeightKg: realUser == null ? null : user.weightKG + 1.2,
  );
  final fastingSessions = _buildFastingSessions(now, options.daysOfHistory);

  DemoRegistry registry({
    List<String> recipeIds = const [],
    List<({String name, double typicalKcal, String? notes})> templates =
        const [],
  }) => DemoRegistry(
    profileId: profileId,
    intakeIds: [for (final dbo in intakeDBOs) dbo.id],
    activityIds: [for (final dbo in activityDBOs) dbo.id],
    waterIds: [for (final dbo in waterIntakeDBOs) dbo.id],
    fastingIds: [for (final session in fastingSessions) session.id],
    weightByDayKey: {
      for (final dbo in weightDBOs) dbo.date.toParsedDay(): dbo.weightKg,
    },
    trackedDayKeys: [for (final dbo in trackedDayDBOs) dbo.day.toParsedDay()],
    recipeIds: recipeIds,
    templates: templates,
    previousProfileName: previousProfileName,
    previousProfileImagePath: previousProfileImagePath,
  );

  // Register before writing the bulk rows: if seeding is
  // interrupted, the rows that did land are still identifiable as
  // sample data and can be cleared without touching real data.
  await writeDemoRegistry(registry());

  await locator<IntakeRepository>().upsertAllIntakeDBOs(intakeDBOs);
  await locator<UserActivityRepository>().upsertAllUserActivityDBOs(
    activityDBOs,
  );
  await locator<TrackedDayRepository>().addAllTrackedDays(trackedDayDBOs);
  await locator<WaterIntakeRepository>().addAllEntries(waterIntakeDBOs);
  await locator<WeightLogRepository>().addAllEntries(weightDBOs);

  final fastingRepository = locator<FastingRepository>();
  for (final session in fastingSessions) {
    await fastingRepository.addSession(session);
  }

  final recipeIds = await seedRecipes(now, foods);
  final seededTemplate = await seedCustomActivityTemplate();
  // Final registry (with shared-library entries) lands before the
  // demo flag is set, so flag-on always implies rows are registered.
  await writeDemoRegistry(
    registry(recipeIds: recipeIds, templates: [?seededTemplate]),
  );

  // Marks the active profile as holding sample, not real, data — drives
  // the Home screen's demo-mode banner (see `main_screen.dart`) and, as a
  // side effect, lets `just dev_seed` exercise that same banner/exit flow.
  // Try Demo requires the privacy-policy checkbox first; persist that
  // acceptance and keep crash reporting off for the demo session (device-wide
  // consent must not silently ride along from a previous profile).
  final addConfig = locator<AddConfigUsecase>();
  await addConfig.setConfigHasAcceptedPolicy(true);
  // Same reasoning as the onboarding bloc: this user has just read the
  // current policy, so they are not who the change notice is for. Without
  // this, Try Demo lands on Home and immediately reports a change (#887).
  await addConfig.setConfigPolicyNoticeRevisionSeen(URLConst.policyRevision);
  await addConfig.setConfigHasAcceptedAnonymousData(false);
  await addConfig.setConfigIsDemoData(true);

  _log.info('Demo data seeded.');
}

/// Full wipe, retained only for the dev fixture and for legacy
/// demo data seeded before the registry existed (where sample rows
/// cannot be told apart from real additions). Onboarding seeding
/// and registered demo exit never call this (P0-01).
Future<void> _wipeActiveProfileAndDemoContent() async {
  await locator<DeleteAllUserDataUsecase>().deleteAll();
  final hiveDBProvider = locator<HiveDBProvider>();
  await hiveDBProvider.customMealBox.clear();
  await hiveDBProvider.recipeBox.clear();
  await hiveDBProvider.customActivityTemplateBox.clear();
}

bool _hasRealProfileData(HiveDBProvider db) =>
    db.userBox.isNotEmpty ||
    db.intakeBox.isNotEmpty ||
    db.userActivityBox.isNotEmpty ||
    db.trackedDayBox.isNotEmpty ||
    db.weightLogBox.isNotEmpty ||
    db.waterIntakeBox.isNotEmpty ||
    db.fastingBox.isNotEmpty ||
    db.favouriteMealBox.isNotEmpty;

/// Restores the profile identity the seed replaced, but only while
/// the profile still carries the demo persona. If the user renamed
/// it or changed its photo during the demo, their identity wins and
/// nothing is deleted.
Future<void> _restoreProfileIdentity(DemoRegistry registry) async {
  final active = locator<GetProfilesUsecase>().getActiveProfile();
  if (active == null || active.name != _demoProfileName) return;
  if (active.imagePath != null &&
      active.imagePath != registry.previousProfileImagePath) {
    await UserImageStorage.delete(active.imagePath!);
  }
  await locator<UpdateProfileUsecase>().updateProfile(
    ProfileEntity(
      id: active.id,
      name: registry.previousProfileName ?? '',
      createdAt: active.createdAt,
      boxSuffix: active.boxSuffix,
      imagePath: registry.previousProfileImagePath,
    ),
  );
}

/// Called when the user taps "Set up your profile" on the demo-mode
/// banner to leave demo mode (P0-01).
///
/// With a registry, exactly the seeded rows are deleted: real rows
/// added during the demo, imports, and the rest of the shared
/// custom-meal/recipe/template libraries survive, and the pre-demo
/// profile name/photo are restored. The demo body profile is
/// cleared so onboarding starts fresh.
///
/// Legacy demo data has no registry, so sample rows cannot be
/// separated safely; the explicit banner exit keeps the old full
/// wipe for that case only.
/// fix26.53 R036: importing real data into a demo profile is a
/// first real record — clear sample rows first, keep the user.
Future<void> clearDemoBeforeRealImport() async {
  // fix26.57 (row31 baseline): import usecases also run in tests
  // without a locator; no registered config means no demo state
  // to clear, never a crash that fails the whole import.
  if (!locator.isRegistered<ConfigRepository>()) return;
  final config = await locator<ConfigRepository>().getConfig();
  if (!config.isDemoData) return;
  final db = locator<HiveDBProvider>();
  final registry = await readDemoRegistry(db.activeProfileId);
  if (registry != null) await clearRegisteredDemoRows(db, registry);
  await locator<AddConfigUsecase>().setConfigIsDemoData(false);
  DemoDataSignal.notifyCleared();
}

Future<void> exitDemoMode() async {
  final db = locator<HiveDBProvider>();
  final profileId = db.activeProfileId;
  final registry = await readDemoRegistry(profileId);

  if (registry != null && registry.profileId == profileId) {
    await clearRegisteredDemoRows(db, registry);
    // Real basics the user typed for the demo are theirs; only
    // the fictional persona's user row is cleared.
    if (!registry.hasRealUserBasics) await db.userBox.clear();
    await _restoreProfileIdentity(registry);
    await locator<AddConfigUsecase>().setConfigIsDemoData(false);
    DemoDataSignal.notifyCleared();
    try {
      await HomeWidgetCalorieStore().clear();
    } catch (e) {
      _log.warning('Could not clear calorie widget on demo exit: $e');
    }
    return;
  }

  final active = locator<GetProfilesUsecase>().getActiveProfile();
  await _wipeActiveProfileAndDemoContent();
  await deleteDemoRegistry(profileId);
  if (active != null) {
    if (active.imagePath != null) {
      await UserImageStorage.delete(active.imagePath!);
    }
    await locator<UpdateProfileUsecase>().updateProfile(
      ProfileEntity(
        id: active.id,
        name: '',
        createdAt: active.createdAt,
        boxSuffix: active.boxSuffix,
        imagePath: null,
      ),
    );
  }
  await locator<AddConfigUsecase>().setConfigIsDemoData(false);
}

/// 178cm / 87kg puts BMI at ~27.5 ("overweight") — solidly outside the
/// normal 18.5-24.9 range regardless of [DemoSeedOptions] duration, since
/// [_buildWeightLog] never lets the trend dip below this figure either.
UserEntity _demoUser(DateTime startOfToday) => UserEntity(
  birthday: DateTime(startOfToday.year - 29, 4, 12),
  heightCM: 178,
  weightKG: 87,
  gender: UserGenderEntity.male,
  goal: UserWeightGoalEntity.loseWeight,
  pal: UserPALEntity.active,
  weeklyWeightGoalKg: -0.4,
);

/// The one hand-picked Unsplash portrait used for the demo profile's
/// avatar (see unsplash_attribution.dart) — bundled at
/// [assets/demo/alex_demo_avatar.jpg] so Try Demo needs no network for
/// the headshot. Meal thumbnails are bundled the same way under
/// `assets/demo/meals/` and copied in by `_importMealPhoto` in
/// demo_content.dart.
const _profilePhotoId = '1651684215020-f7a5b6610f23';
const _profileAvatarAsset = 'assets/demo/alex_demo_avatar.jpg';

/// Renames the active profile and, best-effort, copies the bundled Unsplash
/// portrait into local profile image storage, recording the photographer
/// credit in a sidecar file (read back by `profile_editor_screen.dart`).
/// Asset/storage failures are swallowed — a missing avatar shouldn't
/// abort the whole seed.
Future<void> _setupActiveProfile() async {
  final active = locator<GetProfilesUsecase>().getActiveProfile();
  if (active == null) return;

  String? imagePath;
  try {
    final bytes = (await rootBundle.load(
      _profileAvatarAsset,
    )).buffer.asUint8List();
    final tempDir = await getTemporaryDirectory();
    final tempFile = File('${tempDir.path}/demo_profile_avatar_source.jpg');
    try {
      await tempFile.writeAsBytes(bytes, flush: true);
      imagePath = await UserImageStorage.importFrom(
        kind: UserImageKind.profile,
        ownerId: active.id,
        sourcePath: tempFile.path,
      );
      final credit = unsplashCreditForUrl(unsplashImageUrl(_profilePhotoId));
      if (credit != null) {
        await UserImageStorage.writeCredit(
          imagePath,
          name: credit.name,
          profileUrl: credit.profileUrl,
        );
      }
    } finally {
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
    }
  } catch (e) {
    _log.warning('Could not import bundled demo profile picture: $e');
  }

  await locator<UpdateProfileUsecase>().updateProfile(
    ProfileEntity(
      id: active.id,
      name: _demoProfileName,
      createdAt: active.createdAt,
      boxSuffix: active.boxSuffix,
      imagePath: imagePath ?? active.imagePath,
    ),
  );
}

/// Weigh-ins roughly every 2 days (frequent enough that the Trends 7-day
/// window always has several, unlike a weekly cadence which could land
/// zero or one point inside any given 7-day range) trending from
/// [DemoSeedOptions.startWeightKg] down to the user's current weight, with
/// randomised jitter so the chart doesn't look like a perfectly straight
/// or perfectly formulaic line.
List<WeightLogDBO> _buildWeightLog(
  DateTime startOfToday,
  double currentWeightKg,
  DemoSeedOptions options, {
  double? startWeightKg,
}) {
  final startKg = startWeightKg ?? options.startWeightKg;
  final entries = <WeightLogDBO>[];
  final totalDays = options.daysOfHistory - 1;

  var daysAgo = totalDays;
  while (daysAgo > 0) {
    final progress = totalDays == 0 ? 1.0 : 1 - daysAgo / totalDays;
    final trendWeight = startKg + (currentWeightKg - startKg) * progress;
    final jitter = (demoRng.nextDouble() - 0.5) * 0.6; // +/- 0.3kg
    entries.add(
      WeightLogDBO.fromWeightLogEntity(
        WeightLogEntity(
          date: startOfToday.subtract(Duration(days: daysAgo)),
          weightKg: double.parse((trendWeight + jitter).toStringAsFixed(1)),
        ),
      ),
    );
    daysAgo -= 2 + demoRng.nextInt(2); // every 2-3 days
  }
  // Today's exact current weight, matching the profile — no jitter, so it
  // stays consistent with what the Home/Profile screens show elsewhere.
  entries.add(
    WeightLogDBO.fromWeightLogEntity(
      WeightLogEntity(date: startOfToday, weightKg: currentWeightKg),
    ),
  );
  return entries;
}

/// A fasting session roughly every 9-14 days across [daysOfHistory] —
/// mostly completed, occasionally broken early — plus one still in
/// progress so the fasting timer has something live to show right after
/// seeding.
List<FastingSessionEntity> _buildFastingSessions(
  DateTime now,
  int daysOfHistory,
) {
  final sessions = <FastingSessionEntity>[];
  var daysAgo = daysOfHistory - 1;
  while (daysAgo >= 3) {
    final start = now.subtract(Duration(days: daysAgo, hours: 8));
    final targetMinutes = 14 * 60 + demoRng.nextInt(181); // 14-17h
    final brokeEarly = demoRng.nextDouble() < 0.08;
    sessions.add(
      FastingSessionEntity(
        id: IdGenerator.getUniqueID(),
        startedAt: start,
        targetDurationMinutes: targetMinutes,
        completedAt: brokeEarly
            ? null
            : start.add(Duration(minutes: targetMinutes + 5)),
        cancelledAt: brokeEarly
            ? start.add(Duration(hours: 3 + demoRng.nextInt(3)))
            : null,
      ),
    );
    daysAgo -= 9 + demoRng.nextInt(6);
  }

  sessions.add(
    FastingSessionEntity(
      id: IdGenerator.getUniqueID(),
      startedAt: now.subtract(const Duration(hours: 5)),
      targetDurationMinutes: 16 * 60,
    ),
  );
  return sessions;
}
