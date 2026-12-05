import 'package:freezed_annotation/freezed_annotation.dart';

part 'media_ref.freezed.dart';

/// Art eines Titels bei TMDB.
enum MediaType {
  movie,
  tv;

  /// Liefert den Typ zu einem TMDB-/Schlüssel-Namen (`movie`, `tv`) oder
  /// `null`, wenn der Name unbekannt ist.
  static MediaType? tryParse(String name) {
    for (final type in values) {
      if (type.name == name) return type;
    }
    return null;
  }
}

/// Eindeutige Referenz auf einen Titel: Typ + TMDB-ID.
///
/// [key] (`movie_268`) ist zugleich die Firestore-Doc-ID von Titel-Dokumenten.
@freezed
abstract class MediaRef with _$MediaRef {
  const factory MediaRef({required MediaType type, required int tmdbId}) =
      _MediaRef;

  const MediaRef._();

  /// Parst einen Schlüssel wie `movie_268`. Wirft [FormatException], wenn
  /// der Schlüssel ungültig ist.
  factory MediaRef.parse(String key) {
    final ref = tryParse(key);
    if (ref == null) {
      throw FormatException('Ungültiger MediaRef-Schlüssel', key);
    }
    return ref;
  }

  /// Wie [MediaRef.parse], liefert aber `null` statt einer Exception.
  static MediaRef? tryParse(String key) {
    final separator = key.indexOf('_');
    if (separator <= 0) return null;
    final type = MediaType.tryParse(key.substring(0, separator));
    final id = int.tryParse(key.substring(separator + 1));
    if (type == null || id == null || id <= 0) return null;
    return MediaRef(type: type, tmdbId: id);
  }

  /// Baut eine Referenz aus Routen-Parametern (`/title/:type/:id`).
  static MediaRef? tryFromParts(String type, String id) =>
      tryParse('${type}_$id');

  /// Schlüssel `<type>_<tmdbId>`, z. B. `movie_268`.
  String get key => '${type.name}_$tmdbId';
}
