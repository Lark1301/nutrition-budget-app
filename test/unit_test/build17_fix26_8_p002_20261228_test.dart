import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
void main(){
 test('all food create/edit entries have DrainedBasisSelector',(){
  const entries={
   '手动新建/编辑食物':'lib/features/edit_meal/presentation/edit_meal_screen.dart',
   '粘贴/补剂确认/条码粘贴标签':'lib/features/add_meal/presentation/screens/paste_nutrition_label_screen.dart',
   '快速添加':'lib/features/add_meal/presentation/widgets/quick_add_bottom_sheet.dart',
   '详情':'lib/features/meal_detail/meal_detail_screen.dart',
   '编辑条目弹窗':'lib/core/presentation/widgets/edit_dialog.dart',
  };
  entries.forEach((k,v)=>expect(File(v).readAsStringSync(),contains('DrainedBasisSelector('),reason:k));
 });
 test('manual create selector not gated by advanced mode',(){
  final s=File('lib/features/edit_meal/presentation/edit_meal_screen.dart').readAsStringSync();
  final sel=s.indexOf('DrainedBasisSelector(');
  final adv=s.indexOf('全部营养素（分组）');
  expect(sel,lessThan(adv));
  // selector block precedes the !isSimple advanced block containing nutrient groups
  expect(s.substring(sel,adv),contains('if (!isSimple)'));
 });
}
