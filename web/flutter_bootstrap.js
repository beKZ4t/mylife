{{flutter_js}}
{{flutter_build_config}}

// MyLife: Flutter по умолчанию не включает WebAssembly-сборку для Safari
// (WebKit). Включаем её — она заметно быстрее JS/CanvasKit. Если загрузка
// WASM-версии сорвётся, запоминаем это и перезапускаемся в JS-версии.
// Принудительно JS: открыть адрес с ?js=1 (вернуть WASM: ?js=0).
(function () {
  var KEY = 'mylife_force_js';
  var params = new URLSearchParams(location.search);
  if (params.get('js') === '1') localStorage.setItem(KEY, '1');
  if (params.get('js') === '0') localStorage.removeItem(KEY);
  var forceJs = localStorage.getItem(KEY) === '1';

  var config = forceJs
    ? { renderer: 'canvaskit' }
    : { wasmAllowList: { webkit: true }, forceSingleThreadedSkwasm: !window.crossOriginIsolated };

  _flutter.loader.load({
    config: config,
    onEntrypointLoaded: async function (engineInitializer) {
      var appRunner = await engineInitializer.initializeEngine();
      await appRunner.runApp();
    },
  }).catch(function (e) {
    console.error('MyLife: WASM load failed, falling back to JS', e);
    if (!forceJs) {
      localStorage.setItem(KEY, '1');
      location.reload();
    }
  });
})();
