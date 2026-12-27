import 'package:opennutritracker/core/data/repository/intake_repository.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';

class AddIntakeUsecase {
  final IntakeRepository _intakeRepository;

  /// Fired after a real (non-undo-restore) record lands; wired
  /// in the locator to clear the demo-mode flag (BUILD-14 P1-B).
  /// Demo seeding bypasses this usecase (repository upsert), so
  /// seeding never clears its own flag.
  final Future<void> Function()? onRealRecord;

  AddIntakeUsecase(this._intakeRepository, {this.onRealRecord});

  Future<void> addIntake(
    IntakeEntity intakeEntity, {
    bool countsAsRealRecord = true,
  }) async {
    await _intakeRepository.addIntake(intakeEntity);
    if (countsAsRealRecord) await onRealRecord?.call();
  }
}
