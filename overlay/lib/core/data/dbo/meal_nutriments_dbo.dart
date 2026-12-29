import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';

part 'meal_nutriments_dbo.g.dart';

@HiveType(typeId: 3)
@JsonSerializable()
class MealNutrimentsDBO extends HiveObject {
  @HiveField(0)
  final double? energyKcal100;
  @HiveField(1)
  final double? carbohydrates100;
  @HiveField(2)
  final double? fat100;
  @HiveField(3)
  final double? proteins100;
  @HiveField(4)
  final double? sugars100;
  @HiveField(5)
  final double? saturatedFat100;
  @HiveField(6)
  final double? fiber100;
  // #237: Extended lipid profile
  @HiveField(7)
  final double? monounsaturatedFat100;
  @HiveField(8)
  final double? polyunsaturatedFat100;
  @HiveField(9)
  final double? transFat100;
  @HiveField(10)
  final double? cholesterol100;
  // #237: Minerals (mg per 100g)
  @HiveField(11)
  final double? sodium100;
  @HiveField(12)
  final double? potassium100;
  @HiveField(13)
  final double? magnesium100;
  @HiveField(14)
  final double? calcium100;
  @HiveField(15)
  final double? iron100;
  @HiveField(16)
  final double? zinc100;
  @HiveField(17)
  final double? phosphorus100;
  // #237: Vitamins
  @HiveField(18)
  final double? vitaminA100; // µg RAE
  @HiveField(19)
  final double? vitaminC100; // mg
  @HiveField(20)
  final double? vitaminD100; // µg
  @HiveField(21)
  final double? vitaminB6100; // mg
  @HiveField(22)
  final double? vitaminB12100; // µg
  @HiveField(23)
  final double? niacin100; // mg (B3)
  @HiveField(24)
  final double? salt100; // g per 100g (EU label salt)
  // Mineral-water label fields, mg per 100g/ml. Append-only nullable
  // fields: rows written by older builds read back as null (unknown).
  @HiveField(25)
  final double? dryResidue100;
  @HiveField(26)
  final double? bicarbonate100;
  @HiveField(27)
  final double? chloride100;
  // Append-only (2026-12-20): budget nutrientId -> per-100g/ml
  // canonical-unit amount (vitaminK2/vitaminD2/vitaminD3/
  // vitaminB2/...). Next free HiveField number; older rows read
  // back null. typeId/box/earlier field numbers unchanged.
  @HiveField(28)
  final Map<String, double>? extraNutrients100;
  // Append-only (2026-12-20): budget nutrientIds whose stored
  // value is a declared estimate, not a measurement. Next free
  // HiveField number; older rows read back null = all measured.
  @HiveField(29)
  final List<String>? estimatedNutrientIds;
  // Append-only (P1-01): 'salt' / 'sodium' — which printed value
  // counts when a label gave both and they disagree. Next free
  // HiveField number; older rows read back null = no choice.
  @HiveField(30)
  final String? saltSodiumBasis;

  MealNutrimentsDBO({
    required this.energyKcal100,
    required this.carbohydrates100,
    required this.fat100,
    required this.proteins100,
    required this.sugars100,
    required this.saturatedFat100,
    required this.fiber100,
    this.monounsaturatedFat100,
    this.polyunsaturatedFat100,
    this.transFat100,
    this.cholesterol100,
    this.sodium100,
    this.potassium100,
    this.magnesium100,
    this.calcium100,
    this.iron100,
    this.zinc100,
    this.phosphorus100,
    this.vitaminA100,
    this.vitaminC100,
    this.vitaminD100,
    this.vitaminB6100,
    this.vitaminB12100,
    this.niacin100,
    this.salt100,
    this.dryResidue100,
    this.bicarbonate100,
    this.chloride100,
    this.extraNutrients100,
    this.estimatedNutrientIds,
    this.saltSodiumBasis,
  });

  factory MealNutrimentsDBO.fromProductNutrimentsEntity(
    MealNutrimentsEntity nutriments,
  ) {
    return MealNutrimentsDBO(
      energyKcal100: nutriments.energyKcal100,
      carbohydrates100: nutriments.carbohydrates100,
      fat100: nutriments.fat100,
      proteins100: nutriments.proteins100,
      sugars100: nutriments.sugars100,
      saturatedFat100: nutriments.saturatedFat100,
      fiber100: nutriments.fiber100,
      monounsaturatedFat100: nutriments.monounsaturatedFat100,
      polyunsaturatedFat100: nutriments.polyunsaturatedFat100,
      transFat100: nutriments.transFat100,
      cholesterol100: nutriments.cholesterol100,
      sodium100: nutriments.sodium100,
      potassium100: nutriments.potassium100,
      magnesium100: nutriments.magnesium100,
      calcium100: nutriments.calcium100,
      iron100: nutriments.iron100,
      zinc100: nutriments.zinc100,
      phosphorus100: nutriments.phosphorus100,
      vitaminA100: nutriments.vitaminA100,
      vitaminC100: nutriments.vitaminC100,
      vitaminD100: nutriments.vitaminD100,
      vitaminB6100: nutriments.vitaminB6100,
      vitaminB12100: nutriments.vitaminB12100,
      niacin100: nutriments.niacin100,
      salt100: nutriments.salt100,
      dryResidue100: nutriments.dryResidue100,
      bicarbonate100: nutriments.bicarbonate100,
      chloride100: nutriments.chloride100,
      extraNutrients100: nutriments.extraNutrients100,
      estimatedNutrientIds: nutriments.estimatedNutrientIds,
      saltSodiumBasis: nutriments.saltSodiumBasis,
    );
  }

  factory MealNutrimentsDBO.fromJson(Map<String, dynamic> json) {
    // fix26.1: JSON ints (drainedBasis:1, lodOpen:1) must not
    // reach the generated Map<String,double> cast as num/int.
    // fix26.34 (row17): the rebuilt map must be typed
    // Map<String, dynamic> — an untyped literal here inferred
    // Map<dynamic, double> (keys come from a dynamic map), so the
    // generated `as Map<String, dynamic>?` cast threw on EVERY
    // backup row carrying extraNutrients100, even {} (Pages
    // fix26.33 file import). Non-map extra is malformed input:
    // readable FormatException, never a raw TypeError.
    final raw = json['extraNutrients100'];
    if (raw != null && raw is! Map) {
      throw const FormatException('备份中 extraNutrients100 格式无效，文件可能已损坏');
    }
    if (raw is Map) {
      json = {
        ...json,
        'extraNutrients100': <String, dynamic>{
          for (final e in raw.entries)
            if (e.key is String && e.value is num)
              e.key as String: (e.value as num).toDouble(),
        },
      };
    }
    final estimated = json['estimatedNutrientIds'];
    if (estimated != null && estimated is! List) {
      throw const FormatException('备份中 estimatedNutrientIds 格式无效，文件可能已损坏');
    }
    return _$MealNutrimentsDBOFromJson(json);
  }

  Map<String, dynamic> toJson() => _$MealNutrimentsDBOToJson(this);
}
