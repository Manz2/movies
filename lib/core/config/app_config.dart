/// Konfiguration aus `--dart-define-from-file=env/app.json`.
///
/// Vorlage: `env/example.json`.
abstract final class AppConfig {
  static const String tmdbApiKey = String.fromEnvironment('TMDB_API_KEY');
}
