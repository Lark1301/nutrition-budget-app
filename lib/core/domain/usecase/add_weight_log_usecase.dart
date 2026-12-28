import 'package:opennutritracker/core/data/repository/user_repository.dart';
import 'package:opennutritracker/core/data/repository/weight_log_repository.dart';
import 'package:opennutritracker/core/domain/entity/weight_log_entity.dart';
import 'package:opennutritracker/core/utils/extensions.dart';

/// Records a weight reading for a particular day in the historical log.
///
/// When the entry is for today, the user's current weight on [UserDBO]
/// is updated in the same operation so the rest of the app (BMI on the
/// profile, the kcal goal calculator) stays in sync. Backdated entries
/// are stored without touching the current weight — adding "what I
/// weighed last Tuesday" should not rewrite today's value.
class AddWeightLogUsecase {
  final WeightLogRepository _weightLogRepository;
  final UserRepository _userRepository;

  final Future<void> Function()? onRealRecord;
  AddWeightLogUsecase(this._weightLogRepository, this._userRepository,
      {this.onRealRecord});

  Future<void> addEntry(WeightLogEntity entry) async {
    await onRealRecord?.call();
    final today = DateTime.now().toParsedDay();
    if (entry.date.toParsedDay() == today) {
      // fix26: preserve the previous profile weight as a log for
      // yesterday when no earlier log exists, so historical days
      // keep locking to the old value instead of being rewritten
      // by the new profile weight (70 -> 71 retest failure).
      final user = await _userRepository.getUserData();
      final old = user.weightKG;
      if (old > 0 && old != entry.weightKg) {
        final existing = await _weightLogRepository.getAllEntries();
        final hasEarlier = existing.any(
          (e) => (e.filedDay ?? e.date).toParsedDay().compareTo(today) < 0,
        );
        if (!hasEarlier) {
          await _weightLogRepository.addEntry(
            WeightLogEntity(
              date: DateTime.now().subtract(const Duration(days: 1)),
              weightKg: old,
              note: 'fix26: preserved profile weight before update',
            ),
          );
        }
      }
      await _weightLogRepository.addEntry(entry);
      user.weightKG = entry.weightKg;
      await _userRepository.updateUserData(user);
      return;
    }
    await _weightLogRepository.addEntry(entry);
  }
}
