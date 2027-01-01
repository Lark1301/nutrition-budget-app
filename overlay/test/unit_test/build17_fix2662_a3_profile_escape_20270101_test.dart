// fix26.62 A3 residual returned by supervision: an empty profile
// (or exiting demo into one) strands the user on onboarding with
// no way to switch back to an existing onboarded profile — the
// route argument that enables cancel-back is lost on reload, and
// demo exit routes to onboarding with no argument at all. Paste
// search already passed; only the escape is missing.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/features/onboarding/onboarding_screen.dart';

void main() {
  test('BUILD four places fix26.62', () {
    expect(AppConst.buildTag, '20261227-17.fix26.62');
    for (final path in [
      'lib/features/diary/presentation/widgets/panel_compute_cache.dart',
      'web/index.html',
      'web/nb_service_worker.js',
    ]) {
      expect(
        File(path).readAsStringSync(),
        contains('20261227-17.fix26.62'),
        reason: path,
      );
    }
  });

  test('escape shows only when another profile exists', () {
    expect(onboardingShowsProfileEscape(0), isFalse);
    expect(onboardingShowsProfileEscape(1), isFalse);
    expect(onboardingShowsProfileEscape(2), isTrue);
    expect(onboardingShowsProfileEscape(5), isTrue);
  });

  test('onboarding wires escape to the profile switcher sheet', () {
    final src = File(
      'lib/features/onboarding/onboarding_screen.dart',
    ).readAsStringSync();
    expect(src, contains('onboarding-switch-profile'));
    expect(src, contains('showProfileSwitcherSheet'));
    expect(src, contains('switchProfileLabel'));
    // Escape must preserve the empty profile: switching away, not
    // the cancel-add path that deletes the draft.
    final escapeStart = src.indexOf('onboarding-switch-profile');
    final escapeBlock = src.substring(
      escapeStart,
      (escapeStart + 600).clamp(0, src.length),
    );
    expect(escapeBlock, isNot(contains('deleteProfile')));
  });
}
