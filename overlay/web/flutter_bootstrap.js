{{flutter_js}}
{{flutter_build_config}}
// Serve CanvasKit from this origin instead of the gstatic CDN so the PWA
// is self-contained (works where the CDN is unreachable, caches offline).
_flutter.loader.load({
  config: {
    canvasKitBaseUrl: "canvaskit/",
  },
});
