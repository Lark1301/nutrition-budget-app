import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final sw = File('web/nb_service_worker.js').readAsStringSync();
  final index = File('web/index.html').readAsStringSync();

  test('SW activates immediately and claims clients', () {
    expect(sw, contains('self.skipWaiting()'));
    expect(sw, contains('self.clients.claim()'));
  });

  test('SW cache name is versioned by BUILD, old caches cleared', () {
    expect(sw, contains("const CACHE = 'nutritier-' + BUILD"));
    expect(sw, contains('k !== CACHE'));
    expect(sw, contains('caches.delete(k)'));
  });

  test('SW fetch is network-first same-origin GET only', () {
    expect(sw, contains("req.method !== 'GET'"));
    expect(sw, contains('url.origin !== self.location.origin'));
    expect(sw, contains('await fetch(req)'));
    // Offline fallback only after network failure.
    expect(sw.indexOf('await fetch(req)'),
        lessThan(sw.indexOf('caches.match')));
  });

  test('SW answers nb-version with its BUILD', () {
    expect(sw, contains("'nb-version'"));
    expect(sw, contains('build: BUILD'));
  });

  test('index registers SW bypassing HTTP cache and forces update', () {
    expect(index, contains("register('nb_service_worker.js'"));
    expect(index, contains("updateViaCache: 'none'"));
    expect(index, contains('reg.update()'));
  });

  test('index asks controller BUILD before boot, purge is fallback', () {
    expect(index, contains("{ type: 'nb-version' }"));
    expect(index, contains('build === BUILD'));
    expect(index, contains('controllerchange'));
  });

  test('purge attempts counted after purge, budget allows retry', () {
    // Old gate wrote nb-purged-<BUILD> before purging, once per
    // session; a failed purge never retried.
    expect(index, isNot(contains('nb-purged-')));
    expect(index, contains('nb-purge-attempts-'));
    expect(index, contains('purgeAttempts() < 3'));
    final purgeBody = index.substring(index.indexOf('function purgeAndReload'));
    expect(purgeBody.indexOf('Promise.all(jobs)'),
        lessThan(purgeBody.indexOf('nb-purge-attempts-')));
  });

  test('BUILD four places fix26.58', () {
    for (final path in [
      'web/index.html',
      'web/nb_service_worker.js',
      'lib/core/utils/app_const.dart',
      'lib/features/diary/presentation/widgets/panel_compute_cache.dart',
    ]) {
      expect(
        File(path).readAsStringSync(),
        contains('20261227-17.fix26.58'),
        reason: path,
      );
    }
  });
}
