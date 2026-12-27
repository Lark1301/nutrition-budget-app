import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/domain/entity/physical_activity_entity.dart';
import 'package:opennutritracker/features/add_activity/presentation/activity_category.dart';

PhysicalActivityEntity activity(String code, PhysicalActivityTypeEntity type) =>
    PhysicalActivityEntity(code, code, '', 5, const [], type);

void main() {
  group('activity three categories', () {
    test('daily first (walk/jog/run), gym, then professional', () {
      final groups = groupActivities([
        activity('18360', PhysicalActivityTypeEntity.waterActivities),
        activity('15430', PhysicalActivityTypeEntity.sport),
        activity('02050', PhysicalActivityTypeEntity.conditioningExercise),
        activity('12150', PhysicalActivityTypeEntity.running),
        activity('17160', PhysicalActivityTypeEntity.sport),
        activity('12020', PhysicalActivityTypeEntity.running),
        activity('02010', PhysicalActivityTypeEntity.bicycling),
      ]);
      expect(groups.map((g) => g.$1), [
        ActivityCategory.daily,
        ActivityCategory.gym,
        ActivityCategory.professional,
      ]);
      // Walking before jogging before running inside daily.
      expect(groups[0].$2.map((a) => a.code), ['17160', '12020', '12150']);
      expect(groups[1].$2.map((a) => a.code), ['02050', '02010']);
      // Water polo and martial arts are professional.
      expect(groups[2].$2.map((a) => a.code), ['18360', '15430']);
    });

    test('empty groups omitted; labels are the three tiers', () {
      final groups = groupActivities([
        activity('17165', PhysicalActivityTypeEntity.sport),
      ]);
      expect(groups, hasLength(1));
      expect(ActivityCategory.daily.labelZh, '日常活动');
      expect(ActivityCategory.gym.labelZh, '健身房项目');
      expect(ActivityCategory.professional.labelZh, '专业运动');
    });
  });
}
