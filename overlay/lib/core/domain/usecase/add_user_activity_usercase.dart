import 'package:opennutritracker/core/data/repository/user_activity_repository.dart';
import 'package:opennutritracker/core/domain/entity/user_activity_entity.dart';

class AddUserActivityUsecase {
  final UserActivityRepository _userActivityRepository;

  /// Same demo-flag hook as AddIntakeUsecase (BUILD-14 P1-B).
  final Future<void> Function()? onRealRecord;

  AddUserActivityUsecase(this._userActivityRepository, {this.onRealRecord});

  Future<void> addUserActivity(
    UserActivityEntity userActivityEntity, {
    bool countsAsRealRecord = true,
  }) async {
    await _userActivityRepository.addUserActivity(userActivityEntity);
    if (countsAsRealRecord) await onRealRecord?.call();
  }
}
