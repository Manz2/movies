import 'package:freezed_annotation/freezed_annotation.dart';

import 'media_ref.dart';

part 'title.freezed.dart';

/// Schlanker TMDB-Auszug eines Titels, wie er in Bibliothek und Listen
/// gebraucht wird (siehe docs/architecture/03-data-model.md).
@freezed
abstract class TitleSummary with _$TitleSummary {
  const factory TitleSummary({
    required String title,
    String? posterPath,
    int? year,
    int? runtimeMinutes,
    @Default(<int>[]) List<int> genreIds,
    String? fsk,
    @Default(0) double voteAverage,
    String? imdbId,

    /// Zeitpunkt des TMDB-Abrufs; Grundlage der 6-Monats-Regel.
    DateTime? tmdbFetchedAt,
  }) = _TitleSummary;
}

/// Alles, was die Detailseite aus einem TMDB-Request braucht.
/// Wird nie in Firestore gespeichert.
@freezed
abstract class TitleDetails with _$TitleDetails {
  const factory TitleDetails({
    required MediaRef ref,
    required TitleSummary summary,
    @Default('') String overview,
    String? backdropPath,

    /// Szenenbilder (Querformat) für die Galerie, in Anzeigereihenfolge.
    @Default(<String>[]) List<String> galleryPaths,
    int? numberOfSeasons,

    /// Frühester deutscher Kinostart (TMDB `release_dates`, Typ 2 oder 3),
    /// auch in der Vergangenheit; die Detailseite zeigt ihn nur, solange er
    /// bevorsteht.
    DateTime? germanTheatricalRelease,
    @Default(<CastMember>[]) List<CastMember> cast,
    PersonCredit? director,
    @Default(<String>[]) List<String> youtubeTrailerKeys,
    @Default(WatchProviders()) WatchProviders providers,
    @Default(<RecommendedTitle>[]) List<RecommendedTitle> recommendations,
  }) = _TitleDetails;
}

@freezed
abstract class CastMember with _$CastMember {
  const factory CastMember({
    required int personId,
    required String name,
    String? character,
    String? profilePath,
  }) = _CastMember;
}

/// Person mit Bezug zu einem Titel (z. B. Regie).
@freezed
abstract class PersonCredit with _$PersonCredit {
  const factory PersonCredit({
    required int personId,
    required String name,
    String? profilePath,
  }) = _PersonCredit;
}

/// Streaming-Verfügbarkeit in Deutschland (Daten: JustWatch via TMDB).
/// Jede Anzeige braucht die JustWatch-Attribution.
@freezed
abstract class WatchProviders with _$WatchProviders {
  const factory WatchProviders({
    /// TMDB-Watch-Seite; Ziel beim Tap auf einen Anbieter.
    String? link,
    @Default(<WatchProvider>[]) List<WatchProvider> flatrate,
    @Default(<WatchProvider>[]) List<WatchProvider> rent,
    @Default(<WatchProvider>[]) List<WatchProvider> buy,
  }) = _WatchProviders;

  const WatchProviders._();

  bool get isEmpty => flatrate.isEmpty && rent.isEmpty && buy.isEmpty;
}

@freezed
abstract class WatchProvider with _$WatchProvider {
  const factory WatchProvider({
    required int id,
    required String name,
    String? logoPath,
  }) = _WatchProvider;
}

/// Empfehlung auf der Detailseite: Referenz für die Navigation plus Auszug.
@freezed
abstract class RecommendedTitle with _$RecommendedTitle {
  const factory RecommendedTitle({
    required MediaRef ref,
    required TitleSummary summary,
  }) = _RecommendedTitle;
}
