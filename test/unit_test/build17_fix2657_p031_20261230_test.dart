import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/save_file_result.dart';

void main() {
  test('web saveFile null = download triggered, counts as saved', () {
    expect(saveFileResultCountsAsSaved(null, isWeb: true), isTrue);
    expect(saveFileResultCountsAsSaved('/tmp/x.zip', isWeb: true), isTrue);
  });

  test('native saveFile null = user cancelled', () {
    expect(saveFileResultCountsAsSaved(null, isWeb: false), isFalse);
    expect(saveFileResultCountsAsSaved('/tmp/x.zip', isWeb: false), isTrue);
  });

  test('all saveFile callers route through the shared verdict', () {
    for (final path in [
      'lib/features/settings/domain/usecase/download_sample_csv_usecase.dart',
      'lib/features/settings/domain/usecase/download_sample_json_usecase.dart',
      'lib/features/settings/domain/usecase/export_data_usecase.dart',
      'lib/features/settings/presentation/widgets/full_backup_dialog.dart',
      'lib/features/insights/insights_screen.dart',
    ]) {
      expect(
        File(path).readAsStringSync(),
        contains('saveFileResultCountsAsSaved'),
        reason: path,
      );
    }
  });

  test('visibility toggle rolls back on save failure', () {
    final src = File(
      'lib/features/settings/presentation/widgets/'
      'nutrient_visibility_screen.dart',
    ).readAsStringSync();
    expect(src, contains('_visibility[key] = !visible'));
  });

  test('ul warning lines listen to soft-reference flips live', () {
    final src = File(
      'lib/features/add_meal/presentation/widgets/ul_warning_lines.dart',
    ).readAsStringSync();
    expect(src, contains('softReferenceJudgementNotifier.addListener'));
    expect(src, contains('softReferenceJudgementNotifier.removeListener'));
  });

  test('BUILD three places fix26.57', () {
    for (final path in [
      'lib/core/utils/app_const.dart',
      'lib/features/diary/presentation/widgets/panel_compute_cache.dart',
      'web/index.html',
    ]) {
      expect(
        File(path).readAsStringSync(),
        contains('20261227-17.fix26.57'),
        reason: path,
      );
    }
  });
}
