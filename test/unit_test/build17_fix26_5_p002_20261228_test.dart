import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/calc/fix23_rules.dart';
import 'package:opennutritracker/core/utils/hive_db_provider.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/drained_basis_selector.dart';

void main() {
  test('save failure classification idb/profile/other', () {
    expect(HiveDBProvider.saveFailureKind(Exception('The database connection is closing')), 'idb');
    expect(HiveDBProvider.saveFailureKind(Exception('InvalidStateError: transaction aborted')), 'idb');
    expect(HiveDBProvider.saveFailureKind(StateError('read while a profile switch was in progress')), 'profile');
    expect(HiveDBProvider.saveFailureKind(Exception('disk full')), 'other');
  });
  test('interval wording single function', () {
    expect(knownAtLeastText('5mg'), '已知至少 5mg');
    expect(knownAtLeastPrefix(), '已知至少');
    expect(lodIntervalNoteText(), contains('含检出限区间'));
    expect(lodRangeText(2, 2, 'µg', upperOpen: true), contains('[0, 2)µg'));
  });
  test('BUILD fix26.5', () => expect(AppConst.buildTag, '20261227-17.fix26.5'));
  testWidgets('selector no overflow at 320 width', (t) async {
    t.view.physicalSize = const Size(320, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(home: Scaffold(body: DrainedBasisSelector(name: '盐水金枪鱼罐头', pick: null, onChanged: (_) {}, drainedRatio: 70, onRatioChanged: (_) {}))));
    expect(t.takeException(), isNull);
    expect(find.text('沥干重'), findsOneWidget);
  });
}
