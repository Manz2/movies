/// Bekannte TMDB-Genre-IDs für Filme und Serien.
///
/// Gespeichert werden ausschließlich die numerischen TMDB-IDs; die
/// Anzeigenamen stammen aus den ARB-Dateien in der Presentation.
enum TmdbGenre {
  action(28),
  comedy(35),
  drama(18),
  thriller(53),
  adventure(12),
  animation(16),
  crime(80),
  documentary(99),
  family(10751),
  fantasy(14),
  history(36),
  horror(27),
  music(10402),
  mystery(9648),
  romance(10749),
  scienceFiction(878),
  tvMovie(10770),
  war(10752),
  western(37),
  actionAndAdventure(10759),
  kids(10762),
  news(10763),
  reality(10764),
  sciFiAndFantasy(10765),
  soap(10766),
  talk(10767),
  warAndPolitics(10768);

  const TmdbGenre(this.id);

  final int id;

  /// Kompakt angezeigte Start-Genres im Filter-Sheet.
  static const primary = <TmdbGenre>[action, comedy, drama, thriller];

  static final Map<int, TmdbGenre> _byId = {
    for (final genre in values) genre.id: genre,
  };

  /// Liefert das bekannte Genre zu einer TMDB-ID oder `null` bei unbekannten
  /// oder neu eingeführten Genres.
  static TmdbGenre? byId(int id) => _byId[id];
}
