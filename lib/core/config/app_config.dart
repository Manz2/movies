/// Konfiguration aus `--dart-define-from-file=env/app.json`.
///
/// Vorlage: `env/example.json`.
abstract final class AppConfig {
  static const String tmdbApiKey = String.fromEnvironment('TMDB_API_KEY');

  /// Optionaler App-Check-Debug-Token für Debug-Builds. Wird in der
  /// Firebase-Konsole erzeugt („Debug-Tokens verwalten“). Leer → das SDK
  /// erzeugt beim ersten Start selbst einen Token und gibt ihn im Log aus.
  static const String appCheckDebugToken = String.fromEnvironment(
    'APP_CHECK_DEBUG_TOKEN',
  );
}
