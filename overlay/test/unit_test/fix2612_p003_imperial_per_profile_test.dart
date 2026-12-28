import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:opennutritracker/core/data/data_source/config_data_source.dart';
import 'package:opennutritracker/core/data/dbo/config_dbo.dart';
import 'package:opennutritracker/core/utils/hive_db_provider.dart';

import '../helpers/hive_test_setup.dart';

class _Provider extends Fake implements HiveDBProvider {
  _Provider(this.appConfigBox, this.configBox);
  @override
  final Box<ConfigDBO> appConfigBox;
  @override
  Box<ConfigDBO> configBox;
}

void main() {
  late Box<ConfigDBO> appBox;
  late Box<ConfigDBO> profileA;
  late Box<ConfigDBO> profileB;
  late _Provider provider;
  late ConfigDataSource configs;

  setUp(() async {
    Hive.init('.');
    registerHiveAdaptersOnce();
    final tag = DateTime.now().microsecondsSinceEpoch;
    appBox = await Hive.openBox<ConfigDBO>('fix2612_app_$tag');
    profileA = await Hive.openBox<ConfigDBO>('fix2612_a_$tag');
    profileB = await Hive.openBox<ConfigDBO>('fix2612_b_$tag');
    provider = _Provider(appBox, profileA);
    configs = ConfigDataSource(provider);
  });

  tearDown(() async => Hive.deleteFromDisk());

  test('imperial units are per-profile: A imperial, B metric, back to A',
      () async {
    // Legacy global value migrates as the current profile's initial value.
    await appBox.put(
      'ConfigKey',
      ConfigDBO.empty()
        ..usesImperialUnits = true
        ..usesImperialFoodUnits = true
        ..usesImperialHeightUnits = true
        ..bodyWeightUnitIndex = 1,
    );
    await profileA.put('ConfigKey', ConfigDBO.empty());
    await profileB.put('ConfigKey', ConfigDBO.empty());

    var config = await configs.getConfig();
    expect(config.usesImperialFoodUnits, isTrue, reason: 'migration seed');

    // Switch to B and choose metric there.
    provider.configBox = profileB;
    await configs.setConfigUsesImperialFoodUnits(false);
    await configs.setConfigUsesImperialHeightUnits(false);
    await configs.setConfigBodyWeightUnitIndex(0);
    config = await configs.getConfig();
    expect(config.usesImperialFoodUnits, isFalse);
    expect(config.usesImperialHeightUnits, isFalse);
    expect(config.bodyWeightUnitIndex, 0);

    // Back to A: still imperial, B's choice did not leak.
    provider.configBox = profileA;
    config = await configs.getConfig();
    expect(config.usesImperialFoodUnits, isTrue);
    expect(config.usesImperialHeightUnits, isTrue);
    expect(config.bodyWeightUnitIndex, 1);
    expect(config.usesImperialUnits, isTrue);

    // And B is still metric.
    provider.configBox = profileB;
    config = await configs.getConfig();
    expect(config.usesImperialFoodUnits, isFalse);
  });
}
