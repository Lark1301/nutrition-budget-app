'use strict';

// NutriTier service worker (fix26.58, row31 residual).
//
// Own script name: Flutter build overwrites
// flutter_service_worker.js with its self-unregistering stub.
// Registering this same-scope script replaces the old registration.
// with web/index.html, lib/core/utils/app_const.dart and
// panel_compute_cache.dart — the versioned cache name is what makes
// activate() drop every previous release's program cache.
const BUILD = '20261227-17.fix26.78';
const CACHE = 'nutritier-' + BUILD;

// Take over immediately; do not wait for old tabs to close.
self.addEventListener('install', () => {
  self.skipWaiting();
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      // Clear every cache that is not this release's versioned one
      // (old Flutter caches included). Program files only — record
      // data lives in IndexedDB/localStorage, never Cache Storage.
      const keys = await caches.keys();
      await Promise.all(
        keys.filter((k) => k !== CACHE).map((k) => caches.delete(k)),
      );
      await self.clients.claim();
    })(),
  );
});

// index.html asks the controlling worker which BUILD it is; a
// mismatch (or silence from a pre-fix26.58 worker) triggers the
// page-side purge-and-reload fallback.
self.addEventListener('message', (event) => {
  if (event.data && event.data.type === 'nb-version') {
    const reply = { type: 'nb-version', build: BUILD };
    if (event.ports && event.ports[0]) {
      event.ports[0].postMessage(reply);
    } else if (event.source) {
      event.source.postMessage(reply);
    }
  }
});

// Network-first for same-origin GETs: a deployed release is picked
// up on the next load, never served stale from cache. The
// versioned cache is only an offline fallback.
self.addEventListener('fetch', (event) => {
  const req = event.request;
  if (req.method !== 'GET') return;
  let url;
  try {
    url = new URL(req.url);
  } catch (e) {
    return;
  }
  if (url.origin !== self.location.origin) return;
  event.respondWith(
    (async () => {
      try {
        const resp = await fetch(req);
        if (resp && resp.ok) {
          const cache = await caches.open(CACHE);
          cache.put(req, resp.clone()).catch(() => {});
        }
        return resp;
      } catch (e) {
        const cached = await caches.match(req, { ignoreSearch: true });
        if (cached) return cached;
        throw e;
      }
    })(),
  );
});
