import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/features/add_meal/util/ul_warning.dart';

UlWarning w({double today=1800,double cand=200,bool est=false,bool isToday=true})=>UlWarning(
 nutrientId:'sodium',state:UlWarningState.crosses,candidateEstimated:est,
 estimateInvolved:est,targetIsToday:isToday,todayTotal:today,upperDaily:2000,
 candidateAmount:cand,strictBound:true,
 measuredTotal: est? today : today+cand, estimateTotal: est? cand:0);

void main(){
 test('BUILD fix26.16',()=>expect(AppConst.buildTag,'20261227-17.fix26.16'));
 test('exactly 2000 strict wording, suggestion 0 whole',(){
   final t=w().text(const Locale('zh'),isSupplement:false);
   expect(t,contains('恰达')); expect(t,contains('不满足严格上限'));
   expect(t,contains('最多还可吃 0 整份'));
 });
 test('1999.6 suggestion keeps strict below',(){
   // today 1599.6 + cand 200 -> room 400.4, 2 servings =1999.6 <2000
   final t=w(today:1599.6).text(const Locale('zh'),isSupplement:false);
   expect(t,contains('最多还可吃 2 整份'));
 });
 test('historical day suggestion says 该日 not 今日 (zh/es/en)',(){
   expect(w(isToday:false).text(const Locale('zh'),isSupplement:false),contains('该日最多'));
   expect(w(isToday:false).text(const Locale('zh'),isSupplement:false),isNot(contains('今日最多')));
   expect(w(isToday:false).text(const Locale('es'),isSupplement:false),isNot(contains('hoy caben')));
   expect(w(isToday:false).text(const Locale('en'),isSupplement:false),isNot(contains('fit today')));
 });
 test('estimate candidate suggestion labelled 含估算',(){
   final t=w(est:true).text(const Locale('zh'),isSupplement:false);
   expect(t,contains('含估算'));
   // serving note itself must carry the label, not only head split note
   expect(t,contains('整份并保持低于 2000 mg（含估算）'));
 });
}
