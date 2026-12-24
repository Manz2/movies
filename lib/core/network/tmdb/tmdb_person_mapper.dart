// Übersetzt TMDB-Personen-DTOs (`/person/{id}?append_to_response=combined_credits,images`)
// in Domain-Modelle. Reine Funktionen, ohne I/O.
import 'dart:math' as math;

import '../../domain/media_ref.dart';
import '../../domain/person.dart';
import 'tmdb_dtos.dart';
import 'tmdb_title_mapper.dart' show maxGalleryImages;

PersonDetails mapPersonDetails(TmdbPersonDetailsDto dto) {
  final merged = <MediaRef, _CreditAccumulator>{};

  for (final credit
      in dto.combinedCredits?.cast ?? const <TmdbPersonCastCreditDto>[]) {
    if (credit.adult) continue;
    final ref = _parseCreditRef(credit.mediaType, credit.id);
    if (ref == null) continue;
    final acc = merged.putIfAbsent(ref, () => _CreditAccumulator(ref: ref));
    acc.mergeMetadata(
      title: _blankToNull(credit.title) ?? _blankToNull(credit.name),
      posterPath: _blankToNull(credit.posterPath),
      backdropPath: _blankToNull(credit.backdropPath),
      year: _yearOf(credit.releaseDate ?? credit.firstAirDate),
      voteAverage: credit.voteAverage,
      voteCount: credit.voteCount,
    );
    acc.addCharacter(_blankToNull(credit.character));
  }

  for (final credit
      in dto.combinedCredits?.crew ?? const <TmdbPersonCrewCreditDto>[]) {
    if (credit.job != 'Director' || credit.adult) continue;
    final ref = _parseCreditRef(credit.mediaType, credit.id);
    if (ref == null) continue;
    final acc = merged.putIfAbsent(ref, () => _CreditAccumulator(ref: ref));
    acc.mergeMetadata(
      title: _blankToNull(credit.title) ?? _blankToNull(credit.name),
      posterPath: _blankToNull(credit.posterPath),
      backdropPath: _blankToNull(credit.backdropPath),
      year: _yearOf(credit.releaseDate ?? credit.firstAirDate),
      voteAverage: credit.voteAverage,
      voteCount: credit.voteCount,
    );
    acc.isDirector = true;
  }

  final sortedCredits = merged.values.toList()..sort(_compareCredits);

  return PersonDetails(
    personId: dto.id,
    name: _blankToNull(dto.name) ?? '',
    profilePath: _blankToNull(dto.profilePath),
    imdbId: _blankToNull(dto.externalIds?.imdbId),
    photoPaths: _photoPaths(dto.images),
    backdropPaths: _backdropPaths(sortedCredits),
    biography: _blankToNull(dto.biography) ?? '',
    birthday: _parseDate(dto.birthday),
    deathday: _parseDate(dto.deathday),
    knownForDepartment: _blankToNull(dto.knownForDepartment),
    filmography: [for (final credit in sortedCredits) credit.toEntry()],
  );
}

/// Porträts ohne Duplikate in der Reihenfolge von TMDB.
List<String> _photoPaths(TmdbPersonImagesDto? images) => {
  for (final image in images?.profiles ?? const <TmdbImageDto>[])
    ?_blankToNull(image.filePath),
}.take(maxGalleryImages).toList();

/// Anzahl der Titelbilder aus der Filmografie in der Galerie.
const maxPersonBackdrops = 12;

/// Hintergrundbilder der bekanntesten Titel, ohne Duplikate.
List<String> _backdropPaths(List<_CreditAccumulator> credits) =>
    {for (final credit in credits) ?credit.backdropPath}
        .take(maxPersonBackdrops)
        .toList();

class _CreditAccumulator {
  _CreditAccumulator({required this.ref});

  final MediaRef ref;
  String title = '';
  String? posterPath;
  String? backdropPath;
  int? year;
  double voteAverage = 0;
  int voteCount = 0;
  final List<String> characters = [];
  bool isDirector = false;

  void mergeMetadata({
    required String? title,
    required String? posterPath,
    String? backdropPath,
    required int? year,
    required double? voteAverage,
    required int? voteCount,
  }) {
    if (this.title.isEmpty && title != null) {
      this.title = title;
    }
    this.posterPath ??= posterPath;
    this.backdropPath ??= backdropPath;
    this.year ??= year;
    this.voteCount = math.max(this.voteCount, voteCount ?? 0);
    if (this.voteAverage <= 0 && voteAverage != null && voteAverage > 0) {
      this.voteAverage = voteAverage;
    }
  }

  void addCharacter(String? character) {
    if (character == null) return;
    if (!characters.contains(character)) {
      characters.add(character);
    }
  }

  PersonFilmographyEntry toEntry() => PersonFilmographyEntry(
    ref: ref,
    title: title,
    posterPath: posterPath,
    year: year,
    voteAverage: voteAverage,
    characters: List.unmodifiable(characters),
    isDirector: isDirector,
  );
}

int _compareCredits(_CreditAccumulator a, _CreditAccumulator b) {
  final voteCountCompare = b.voteCount.compareTo(a.voteCount);
  if (voteCountCompare != 0) return voteCountCompare;

  final yearA = a.year;
  final yearB = b.year;
  if (yearA != yearB) {
    if (yearA == null) return 1;
    if (yearB == null) return -1;
    return yearB.compareTo(yearA);
  }
  final voteCompare = b.voteAverage.compareTo(a.voteAverage);
  if (voteCompare != 0) return voteCompare;
  return a.title.toLowerCase().compareTo(b.title.toLowerCase());
}

MediaRef? _parseCreditRef(String? mediaType, int id) {
  if (id <= 0 || mediaType == null) return null;
  final type = MediaType.tryParse(mediaType);
  if (type == null) return null;
  return MediaRef(type: type, tmdbId: id);
}

DateTime? _parseDate(String? raw) {
  final trimmed = _blankToNull(raw);
  if (trimmed == null) return null;
  final parts = trimmed.split('-');
  if (parts.length != 3) return null;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null) return null;
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  final date = DateTime.utc(year, month, day);
  if (date.year != year || date.month != month || date.day != day) return null;
  return date;
}

int? _yearOf(String? date) {
  if (date == null || date.length < 4) return null;
  return int.tryParse(date.substring(0, 4));
}

String? _blankToNull(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
