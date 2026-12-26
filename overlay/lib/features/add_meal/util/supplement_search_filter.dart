import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';

/// Supplement-page search scope (GY 2026-12-25): the supplement page only
/// surfaces supplements. Meals carry no supplement classification field
/// (adding one is a Hive change, deferred), so this minimal version judges
/// by (a) supplement history — meals previously logged as supplements —
/// and (b) supplement keywords in the name/brand. The local food library
/// (all foods) never enters the supplement page at all; the caller
/// enforces that. Food pages are unchanged this batch.
const supplementKeywords = <String>[
  // Chinese
  '补剂', '维生素', '维他命', '钙片', '鱼油', '叶酸', '益生菌', '蛋白粉',
  '胶囊', '软胶囊', '片剂', '善存', '褪黑素', '肌酸', '铁剂', '锌片',
  '镁片', '氨糖', '辅酶', '益生元', '膳食补充',
  // English / Spanish
  'vitamin', 'supplement', 'multivitamin', 'centrum', 'capsule',
  'cápsula', 'capsula', 'comprimido', 'tableta', 'probiót', 'probiot',
  'melatonina', 'melatonin', 'creatina', 'creatine', 'omega-3', 'omega 3',
  'fish oil', 'aceite de pescado', 'colágeno', 'collagen', 'magnesio',
  'dietary supplement', 'suplemento',
];

/// Identity key for matching a meal against supplement history.
String supplementMealKey(MealEntity meal) {
  final code = meal.code?.trim() ?? '';
  if (code.isNotEmpty) return 'code:$code';
  return 'name:${(meal.name ?? '').trim().toLowerCase()}';
}

bool looksLikeSupplement(MealEntity meal) {
  final text = '${meal.name ?? ''} ${meal.brands ?? ''}'.toLowerCase();
  return supplementKeywords.any(text.contains);
}

/// True when [meal] may appear on the supplement page: it was logged as a
/// supplement before, or its name/brand carries a supplement keyword.
bool isSupplementSearchResult(
  MealEntity meal, {
  Set<String> supplementHistoryKeys = const {},
}) {
  return supplementHistoryKeys.contains(supplementMealKey(meal)) ||
      looksLikeSupplement(meal);
}

List<MealEntity> filterSupplementResults(
  List<MealEntity> meals, {
  Set<String> supplementHistoryKeys = const {},
}) {
  return meals
      .where(
        (m) => isSupplementSearchResult(
          m,
          supplementHistoryKeys: supplementHistoryKeys,
        ),
      )
      .toList();
}
