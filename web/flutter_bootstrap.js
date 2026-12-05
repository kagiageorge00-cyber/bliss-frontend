{{flutter_js}}
{{flutter_build_config}}

// The Firebase messaging worker is registered separately and doesn't need to
// delay Flutter's first frame. Disable Flutter's legacy worker startup wait.
_flutter.loader.load({
  serviceWorkerSettings: null,
  onEntrypointLoaded: function (engineInitializer) {
    engineInitializer.initializeEngine().then(function (appRunner) {
      return appRunner.runApp();
    });
  },
});
