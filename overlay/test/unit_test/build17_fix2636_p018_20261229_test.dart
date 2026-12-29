import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:opennutritracker/core/data/data_source/tracked_day_data_source.dart';
import 'package:opennutritracker/core/data/dbo/config_dbo.dart';
import 'package:opennutritracker/core/data/dbo/tracked_day_dbo.dart';
import 'package:opennutritracker/core/data/repository/tracked_day_repository.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/domain/entity/tracked_day_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_nutriments_entity.dart';
import 'package:opennutritracker/features/trends/presentation/bloc/trends_live_totals.dart';
import '../helpers/fake_hive_db_provider.dart';
import '../helpers/hive_test_setup.dart';

TrackedDayEntity row(DateTime d,double goal,{double? sodium})=>TrackedDayEntity(day:d,calorieGoal:goal,caloriesTracked:0,carbsGoal:goal/8,fatGoal:goal/30,proteinGoal:goal/20,sodiumGoal:sodium);
IntakeEntity intake(DateTime d)=>IntakeEntity(id:'x${d.day}',unit:'g',amount:100,type:IntakeTypeEntity.breakfast,dateTime:d,meal:MealEntity(code:null,name:'QA',url:null,mealQuantity:'100',mealUnit:'g',servingQuantity:100,servingUnit:'g',servingSize:'',nutriments:MealNutrimentsEntity(energyKcal100:100,carbohydrates100:10,fat100:5,proteins100:8,sugars100:null,saturatedFat100:null,fiber100:null),source:MealSourceEntity.custom));

void main(){
 setUpAll((){TestWidgetsFlutterBinding.ensureInitialized();Hive.init('.');registerHiveAdaptersOnce();});
 tearDown(()async=>Hive.deleteFromDisk());
 test('trends missing historical day uses nearest prior goal, not latest future',(){
  final days=liveTrackedDays(snapshotDays:[row(DateTime(2026,12,20),2000,sodium:1500),row(DateTime(2026,12,28),3000,sodium:2500)],intakes:[intake(DateTime(2026,12,24,8))],dayStartOffsetMinutes:0);
  final d=days.firstWhere((e)=>e.day.day==24);
  expect(d.calorieGoal,2000);expect(d.sodiumGoal,1500);
 });
 test('trends missing day before any snapshot has unknown goal',(){
  final days=liveTrackedDays(snapshotDays:[row(DateTime(2026,12,28),3000)],intakes:[intake(DateTime(2026,12,24,8))],dayStartOffsetMinutes:0);
  expect(days.firstWhere((e)=>e.day.day==24).calorieGoal,0);
 });
 test('creating historical blank day inherits prior goals, not current supplied',()async{
  final stamp=DateTime.now().microsecondsSinceEpoch;
  final tracked=await Hive.openBox<TrackedDayDBO>('p018_tracked_$stamp');
  final config=await Hive.openBox<ConfigDBO>('p018_config_$stamp');
  final repo=TrackedDayRepository(TrackedDayDataSource(FakeHiveDBProvider(configBox:config,trackedDayBox:tracked)));
  await repo.addAllTrackedDays([
   TrackedDayDBO(day:DateTime(2026,12,20),calorieGoal:2000,caloriesTracked:10,carbsGoal:250,fatGoal:67,proteinGoal:100,sodiumGoal:1500,carbsGoalPct:.5,fatGoalPct:.3,proteinGoalPct:.2),
   TrackedDayDBO(day:DateTime(2026,12,28),calorieGoal:3000,caloriesTracked:10,carbsGoal:375,fatGoal:100,proteinGoal:150,sodiumGoal:2500),
  ]);
  await repo.addNewTrackedDayIfAbsent(DateTime(2026,12,24),3000,375,100,150);
  final d=await repo.getTrackedDay(DateTime(2026,12,24));
  expect(d!.calorieGoal,2000);expect(d.carbsGoal,250);expect(d.sodiumGoal,1500);
 });
 test('BUILD fix26.36 three places',(){
  expect(File('lib/core/utils/app_const.dart').readAsStringSync(),contains('20261227-17.fix26.36'));
  expect(File('lib/features/diary/presentation/widgets/panel_compute_cache.dart').readAsStringSync(),contains('20261227-17.fix26.36'));
  expect(File('web/index.html').readAsStringSync(),contains('20261227-17.fix26.36'));
 });
}
