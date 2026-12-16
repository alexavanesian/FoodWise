{{flutter_js}}
{{flutter_build_config}}
_flutter.loader.load({
  config: {canvasKitBaseUrl: 'canvaskit/'},
  onEntrypointLoaded: async function(engine) {
    const runner = await engine.initializeEngine();
    document.getElementById('loading')?.remove();
    await runner.runApp();
  }
});
