{{flutter_js}}
{{flutter_build_config}}
// Serve CanvasKit from this origin instead of the gstatic CDN so the PWA
// is self-contained (works where the CDN is unreachable, caches offline).
// Stage markers + explicit catch: engine init failures on WebKit used to
// surface as silent infinite spinner (unhandled promise rejection).
_flutter.loader.load({
  config: {
    canvasKitBaseUrl: "canvaskit/",
  },
  onEntrypointLoaded: async function (engineInitializer) {
    window.__nbStage = 'engine-init';
    try {
      const appRunner = await engineInitializer.initializeEngine();
      window.__nbStage = 'run-app';
      await appRunner.runApp();
      window.__nbStage = 'running';
    } catch (e) {
      window.__nbStage = 'engine-error';
      if (window.__nbDiag) {
        window.__nbDiag('引擎初始化失败：' + ((e && (e.message || e)) || '未知错误'));
      }
    }
  },
});
