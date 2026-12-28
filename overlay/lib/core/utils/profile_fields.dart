import 'package:opennutritracker/core/domain/entity/user_entity.dart';

/// fix25 (GY ruling 2026-12-28): birthday/height/weight are
/// mandatory at onboarding and demo is not exempt. Legacy
/// profiles cannot hold nulls (non-nullable DBO fields), so a
/// "missing" field can only exist as a sentinel/out-of-range
/// value. Returns the invalid field ids; empty = complete.
List<String> invalidProfileFields(UserEntity user, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final invalid = <String>[];
  var age = today.year - user.birthday.year;
  if (today.month < user.birthday.month ||
      (today.month == user.birthday.month && today.day < user.birthday.day)) {
    age--;
  }
  if (age < 13 || age > 130) invalid.add('birthday');
  if (!user.heightCM.isFinite || user.heightCM < 30 || user.heightCM > 300) {
    invalid.add('height');
  }
  if (!user.weightKG.isFinite || user.weightKG < 2 || user.weightKG > 640) {
    invalid.add('weight');
  }
  return invalid;
}

