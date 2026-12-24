import 'package:freezed_annotation/freezed_annotation.dart';

import 'media_ref.dart';

part 'person.freezed.dart';

/// Personen-Details inkl. zusammengeführter Filmografie aus einem TMDB-Request
/// (`/person/{id}?append_to_response=combined_credits,images`).
@freezed
abstract class PersonDetails with _$PersonDetails {
  const factory PersonDetails({
    required int personId,
    required String name,
    String? profilePath,

    /// IMDb-ID der Person (`nm…`) für die Oscar-Daten.
    String? imdbId,

    /// Porträts in der Reihenfolge von TMDB, höchstens 30.
    @Default(<String>[]) List<String> photoPaths,

    /// Hintergrundbilder der bekanntesten Titel aus der Filmografie, ohne
    /// zusätzlichen Request, nach Beliebtheit sortiert.
    @Default(<String>[]) List<String> backdropPaths,
    @Default('') String biography,
    DateTime? birthday,
    DateTime? deathday,
    String? knownForDepartment,
    @Default(<PersonFilmographyEntry>[])
    List<PersonFilmographyEntry> filmography,
  }) = _PersonDetails;
}

/// Ein zusammengeführter Darsteller- und/oder Regie-Credit einer Person.
@freezed
abstract class PersonFilmographyEntry with _$PersonFilmographyEntry {
  const factory PersonFilmographyEntry({
    required MediaRef ref,
    required String title,
    String? posterPath,
    int? year,
    @Default(0) double voteAverage,
    @Default(<String>[]) List<String> characters,
    @Default(false) bool isDirector,
  }) = _PersonFilmographyEntry;
}
