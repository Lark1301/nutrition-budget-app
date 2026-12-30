import 'dart:ui' show Locale;

import 'package:opennutritracker/core/domain/entity/physical_activity_entity.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';

/// Activity picker grouping (GY 2026-12-20): everyday movement first,
/// gym items second, specialist sports last. Classification is by
/// Compendium code with the activity type as fallback, so search
/// results group the same way as the full list.
enum ActivityCategory { daily, gym, professional }

extension ActivityCategoryLabel on ActivityCategory {
  String get labelZh => switch (this) {
    ActivityCategory.daily => '日常活动',
    ActivityCategory.gym => '健身房项目',
    ActivityCategory.professional => '专业运动',
  };

  /// Four-language display label (row27). Callers with a locale
  /// should use this instead of [labelZh], which stays for the
  /// existing Chinese-only call site/tests.
  String labelFor(Locale locale) => switch (this) {
    ActivityCategory.daily => uiText(
      locale,
      zh: '日常活动',
      hant: '日常活動',
      es: 'Actividad diaria',
      en: 'Daily activity',
    ),
    ActivityCategory.gym => uiText(
      locale,
      zh: '健身房项目',
      hant: '健身房項目',
      es: 'Gimnasio',
      en: 'Gym',
    ),
    ActivityCategory.professional => uiText(
      locale,
      zh: '专业运动',
      hant: '專業運動',
      es: 'Deporte especializado',
      en: 'Specialist sport',
    ),
  };
}

/// Everyday activities, in the order they should surface: walking and
/// stairs/downhill first, then jogging/running and other daily
/// movement. Codes are 2024 Adult Compendium codes.
const dailyActivityOrder = <String>[
  '17160', // walking for pleasure
  '17165', // walking the dog
  '17170', // nordic walking
  '17080', // hiking
  '17010', // backpacking
  '12020', // jogging
  '12150', // running
  '01015', // bicycling, general
  '03015', // dancing, aerobic general
  '15670', // tai chi / qi gong
  '15135', // children's games
  '15750', // active video games
  '19252', // snow shoveling
];

/// Gym-floor items that are not typed conditioningExercise in the
/// Compendium data (stationary bike, treadmill, pool classes…).
const gymActivityCodes = <String>{
  '02010', // stationary bicycling
  '12180', // treadmill running
  '02120', // water aerobics
  '18355', // water aerobics / calisthenics
  '18350', // swimming, general (pool laps)
  '02068', // rope skipping
  '15551', // rope jumping
};

ActivityCategory activityCategoryOf(PhysicalActivityEntity activity) {
  if (dailyActivityOrder.contains(activity.code)) {
    return ActivityCategory.daily;
  }
  if (gymActivityCodes.contains(activity.code) ||
      activity.type == PhysicalActivityTypeEntity.conditioningExercise) {
    return ActivityCategory.gym;
  }
  // Everything else — ball/racket/combat/water/winter sports such as
  // water polo (18360) and martial arts (15425/15430) — is specialist.
  return ActivityCategory.professional;
}

/// Group [activities] in display order: daily (in
/// [dailyActivityOrder] order), then gym, then professional; within
/// gym/professional the incoming order is preserved. Empty groups are
/// omitted.
List<(ActivityCategory, List<PhysicalActivityEntity>)> groupActivities(
  List<PhysicalActivityEntity> activities,
) {
  final daily = <PhysicalActivityEntity>[];
  final gym = <PhysicalActivityEntity>[];
  final professional = <PhysicalActivityEntity>[];
  for (final activity in activities) {
    switch (activityCategoryOf(activity)) {
      case ActivityCategory.daily:
        daily.add(activity);
      case ActivityCategory.gym:
        gym.add(activity);
      case ActivityCategory.professional:
        professional.add(activity);
    }
  }
  daily.sort(
    (a, b) => dailyActivityOrder
        .indexOf(a.code)
        .compareTo(dailyActivityOrder.indexOf(b.code)),
  );
  return [
    if (daily.isNotEmpty) (ActivityCategory.daily, daily),
    if (gym.isNotEmpty) (ActivityCategory.gym, gym),
    if (professional.isNotEmpty) (ActivityCategory.professional, professional),
  ];
}
