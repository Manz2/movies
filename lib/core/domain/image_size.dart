/// Bildgrößen der TMDB-Bild-API. Die Presentation wählt die Größe passend
/// zur Anzeige (Liste `w92`/`w185`, Cover `w342`, Hintergrund `w780`,
/// Galerie `w300`/`w780`/`w1280`).
enum ImageSize {
  w92,
  w185,
  w300,
  w342,
  w500,
  w780,
  w1280,
  original;

  static const _baseUrl = 'https://image.tmdb.org/t/p';

  /// URL für einen TMDB-Bildpfad (`/abc.jpg`) oder `null` ohne Pfad.
  String? url(String? path) {
    if (path == null || path.isEmpty) return null;
    return '$_baseUrl/$name$path';
  }
}
