import 'package:opennutritracker/core/data/repository/user_repository.dart';
import 'package:opennutritracker/core/data/repository/weight_log_repository.dart';
import 'package:opennutritracker/core/domain/entity/weight_log_entity.dart';

/// Records a weight reading for a particular day in the historical log.
///
/// When the entry is for today, the user's current weight on [UserDBO]
/// is updated in the same operation so the rest of the app (BMI on the
/// profile, the kcal goal calculator) stays in sync. Backdated entries
/// are stored without touching the current weight — adding "what I
/// weighed last Tuesday" should not rewrite today's value.
///
/// fix26.46 (row26): "today" is the logical day. A reading logged at
/// 02:00 with a 04:00 day boundary belongs to the previous logical
/// day — the diary day the user is still on — so it locks that day's
/// per-kg denominators instead of filing under tomorrow relative to
/// the selected day and leaving the panel pending.
class AddWeightLogUsecase {
  final WeightLogRepository _weightLogRepository;
  final UserRepository _userRepository;

  final Future<void> Function()? onRealRecord;

  /// Configured day-boundary offset in minutes (0 = midnight).
  final Future<int> Function()? boundaryMinutes;
  final DateTime Function() clock;
  AddWeightLogUsecase(
    this._weightLogRepository,
    this._userRepository, {
    this.onRealRecord,
    this.boundaryMinutes,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now;

  Future<void> addEntry(WeightLogEntity entry) async {
    await onRealRecord?.call();
    final now = clock();
    final calendarToday = now._day();
    var offset = 0;
    try {
      offset = await boundaryMinutes?.call() ?? 0;
    } catch (_) {}
    final logicalToday = now.subtract(Duration(minutes: offset))._day();
    final entryDay = entry.date._day();
    // Callers pass the calendar day for a "now" reading (quick
    // weight, profile, onboarding), or the logical today itself
    // (fix26.63: weight dialogs open on the logical day); both
    // count as now and file under the logical day, syncing the
    // profile. Explicit past/future dates stand.
    final isNowEntry =
        entryDay == logicalToday || entryDay == calendarToday;
    final filedDay = isNowEntry ? logicalToday : entryDay;
    final filed = WeightLogEntity(
      date: filedDay,
      weightKg: entry.weightKg,
      note: entry.note,
    );
    if (isNowEntry) {
      // fix26: preserve the previous profile weight as a log for
      // the day before when no earlier log exists, so historical
      // days keep locking to the old value instead of being
      // rewritten by the new profile weight (70 -> 71 retest).
      final user = await _userRepository.getUserData();
      final old = user.weightKG;
      if (old > 0 && old != entry.weightKg) {
        final existing = await _weightLogRepository.getAllEntries();
        final hasEarlier = existing.any(
          (e) => (e.filedDay ?? e.date)._day().compareTo(filedDay) < 0,
        );
        if (!hasEarlier) {
          await _weightLogRepository.addEntry(
            WeightLogEntity(
              date: filedDay.subtract(const Duration(days: 1)),
              weightKg: old,
              note: 'fix26: preserved profile weight before update',
            ),
          );
        }
      }
      await _weightLogRepository.addEntry(filed);
      user.weightKG = entry.weightKg;
      await _userRepository.updateUserData(user);
      return;
    }
    await _weightLogRepository.addEntry(filed);
  }
}

extension on DateTime {
  DateTime _day() => DateTime(year, month, day);
}
