import 'package:opennutritracker/core/data/repository/user_repository.dart';
import 'package:opennutritracker/core/data/repository/weight_log_repository.dart';
import 'package:opennutritracker/core/domain/entity/weight_log_entity.dart';

class DeleteWeightLogUsecase {
  final WeightLogRepository _weightLogRepository;
  final UserRepository? userRepository;
  final DateTime Function() clock;

  /// Configured day-boundary offset in minutes (0 = midnight),
  /// same injection as AddWeightLogUsecase (fix26.63): "today"
  /// for the profile-revert decision is the logical day, so a
  /// calendar-tomorrow log deleted at 02:00 under a 04:00 boundary
  /// is still a future entry and never touches the profile.
  final Future<int> Function()? boundaryMinutes;

  DeleteWeightLogUsecase(
    this._weightLogRepository, {
    this.userRepository,
    this.boundaryMinutes,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now;

  /// Deletes the stored row [entry] was read from: the one filed under
  /// [WeightLogEntity.filedDay]. Its [WeightLogEntity.date] can show a
  /// neighbouring day after a time-zone change, and deleting by that would
  /// miss the row or remove the neighbour's (#1418). An entry not read from
  /// the log falls back to its date.
  ///
  /// fix26.46 (row26): deleting the latest log on/before today
  /// reverts the profile weight to the next locked log, so BMI /
  /// kcal goal / per-kg denominators stop using a deleted reading.
  /// Deleting a historical entry while a later log stands, or a
  /// future entry, leaves the profile untouched.
  Future<void> deleteEntry(WeightLogEntity entry) async {
    await _weightLogRepository.deleteEntry(entry.filedDay ?? entry.date);
    final users = userRepository;
    if (users == null) return;
    try {
      var offset = 0;
      try {
        offset = await boundaryMinutes?.call() ?? 0;
      } catch (_) {}
      final today = clock().subtract(Duration(minutes: offset))._day();
      final deletedDay = (entry.filedDay ?? entry.date)._day();
      if (deletedDay.isAfter(today)) return;
      final remaining = await _weightLogRepository.getAllEntries();
      final laterStands = remaining.any((e) {
        final d = (e.filedDay ?? e.date)._day();
        return d.isAfter(deletedDay) && !d.isAfter(today);
      });
      if (laterStands) return;
      WeightLogEntity? latest;
      for (final e in remaining) {
        final d = (e.filedDay ?? e.date)._day();
        if (d.isAfter(today) || !e.weightKg.isFinite || e.weightKg <= 0) {
          continue;
        }
        if (latest == null ||
            d.isAfter((latest.filedDay ?? latest.date)._day())) {
          latest = e;
        }
      }
      if (latest == null) return;
      final user = await users.getUserData();
      if (user.weightKG != latest.weightKg) {
        user.weightKG = latest.weightKg;
        await users.updateUserData(user);
      }
    } catch (_) {}
  }
}

extension on DateTime {
  DateTime _day() => DateTime(year, month, day);
}
