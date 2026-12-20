import 'package:flutter/cupertino.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/generated/l10n.dart';

enum AddMealType {
  breakfastType,
  lunchType,
  dinnerType,
  snackType,
  supplementType,
}

extension AddMealExtension on AddMealType {
  static AddMealType fromIntakeTypeEntity(IntakeTypeEntity intakeType) {
    switch (intakeType) {
      case IntakeTypeEntity.breakfast:
        return AddMealType.breakfastType;
      case IntakeTypeEntity.lunch:
        return AddMealType.lunchType;
      case IntakeTypeEntity.dinner:
        return AddMealType.dinnerType;
      case IntakeTypeEntity.snack:
        return AddMealType.snackType;
      case IntakeTypeEntity.supplement:
        return AddMealType.supplementType;
    }
  }

  String getTypeName(BuildContext context) {
    switch (this) {
      case AddMealType.breakfastType:
        return S.of(context).breakfastLabel;
      case AddMealType.lunchType:
        return S.of(context).lunchLabel;
      case AddMealType.dinnerType:
        return S.of(context).dinnerLabel;
      case AddMealType.snackType:
        return S.of(context).snackLabel;
      case AddMealType.supplementType:
        return S.of(context).supplementLabel;
    }
  }

  IntakeTypeEntity getIntakeType() {
    switch (this) {
      case AddMealType.breakfastType:
        return IntakeTypeEntity.breakfast;
      case AddMealType.lunchType:
        return IntakeTypeEntity.lunch;
      case AddMealType.dinnerType:
        return IntakeTypeEntity.dinner;
      case AddMealType.snackType:
        return IntakeTypeEntity.snack;
      case AddMealType.supplementType:
        return IntakeTypeEntity.supplement;
    }
  }
}
