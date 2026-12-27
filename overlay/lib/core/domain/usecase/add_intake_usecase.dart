import 'package:opennutritracker/core/data/repository/intake_repository.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';

class AddIntakeUsecase {
  final IntakeRepository _intakeRepository;

  /// Fired BEFORE a real (non-undo-restore) record is stored;
  /// wired in the locator to clear the registered sample rows
  /// and the demo-mode flag (P0-01), so the real record never
  /// mixes with sample data and its tracked-day update starts
  /// from reconciled rows. Demo seeding bypasses this usecase
  /// (repository upsert), so seeding never clears its own flag.
  final Future<void> Function()? onRealRecord;

  AddIntakeUsecase(this._intakeRepository, {this.onRealRecord});

  Future<void> addIntake(
    IntakeEntity intakeEntity, {
    bool countsAsRealRecord = true,
  }) async {
    if (countsAsRealRecord) await onRealRecord?.call();
    await _intakeRepository.addIntake(intakeEntity);
  }
}
