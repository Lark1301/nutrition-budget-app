import 'package:opennutritracker/core/data/repository/user_activity_repository.dart';
import 'package:opennutritracker/core/domain/entity/user_activity_entity.dart';

class AddUserActivityUsecase {
  final UserActivityRepository _userActivityRepository;

  /// Same pre-store demo-clear hook as AddIntakeUsecase (P0-01).
  final Future<void> Function()? onRealRecord;

  AddUserActivityUsecase(this._userActivityRepository, {this.onRealRecord});

  Future<void> addUserActivity(
    UserActivityEntity userActivityEntity, {
    bool countsAsRealRecord = true,
  }) async {
    if (countsAsRealRecord) await onRealRecord?.call();
    await _userActivityRepository.addUserActivity(userActivityEntity);
  }
}
