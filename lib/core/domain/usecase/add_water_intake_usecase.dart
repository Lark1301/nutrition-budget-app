import 'package:opennutritracker/core/data/repository/water_intake_repository.dart';
import 'package:opennutritracker/core/domain/entity/water_intake_entity.dart';

class AddWaterIntakeUsecase {
  final WaterIntakeRepository _waterIntakeRepository;

  final Future<void> Function()? onRealRecord;
  AddWaterIntakeUsecase(this._waterIntakeRepository, {this.onRealRecord});

  Future<void> addEntry(WaterIntakeEntity entry) async {
    await onRealRecord?.call();
    await _waterIntakeRepository.addEntry(entry);
  }
}
