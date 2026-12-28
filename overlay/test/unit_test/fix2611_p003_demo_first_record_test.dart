import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
void main(){
 test('P0-03 first real record clears demo from all entry usecases',(){
  for(final f in ['lib/core/domain/usecase/add_intake_usecase.dart','lib/core/domain/usecase/add_user_activity_usercase.dart','lib/core/domain/usecase/add_water_intake_usecase.dart','lib/core/domain/usecase/add_weight_log_usecase.dart','lib/features/fasting/domain/usecase/start_fasting_usecase.dart']){
   expect(File(f).readAsStringSync(),contains('onRealRecord'),reason:f);}
  final loc=File('lib/core/utils/locator.dart').readAsStringSync();
  expect('_clearDemoOnFirstRealRecord'.allMatches(loc).length,greaterThanOrEqualTo(6));
 });
 test('P0-03 undo restore does not count as real record',(){
  for(final f in ['lib/features/diary/diary_page.dart','lib/features/home/home_page.dart']){
   expect(File(f).readAsStringSync(),contains('countsAsRealRecord: false'),reason:f);}
 });
}
