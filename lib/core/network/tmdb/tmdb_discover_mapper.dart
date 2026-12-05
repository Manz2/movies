// Übersetzt TMDB-Such- und Popular-DTOs in Domain-Modelle. Reine Funktionen.
import '../../domain/discover_result.dart';
import '../../domain/media_ref.dart';
import '../../domain/title.dart';
import 'tmdb_dtos.dart';

/// Bildet eine `/search/multi`-Antwort auf [DiscoverResult]s ab.
/// Unbekannte `media_type`-Werte und ungültige IDs werden verworfen.
List<DiscoverResult> mapMultiSearchResults(TmdbMultiSearchResponseDto dto) {
  final results = <DiscoverResult>[];
  for (final item in dto.results) {
    if (item.id <= 0) continue;
    final mediaType = item.mediaType;
    if (mediaType == 'person') {
      final name = _blankToNull(item.name) ?? _blankToNull(item.title);
      if (name == null) continue;
      results.add(
        DiscoverResult.person(
          personId: item.id,
          name: name,
          profilePath: _blankToNull(item.profilePath),
          knownForDepartment: _blankToNull(item.knownForDepartment),
        ),
      );
      continue;
    }
    if (mediaType == null) continue;
    final parsedType = MediaType.tryParse(mediaType);
    if (parsedType == null || item.adult) continue;
    final title = _blankToNull(item.title) ?? _blankToNull(item.name) ?? '';
    results.add(
      DiscoverResult.title(
        ref: MediaRef(type: parsedType, tmdbId: item.id),
        summary: TitleSummary(
          title: title,
          posterPath: _blankToNull(item.posterPath),
          year: _yearOf(item.releaseDate ?? item.firstAirDate),
          genreIds: item.genreIds,
          voteAverage: item.voteAverage ?? 0,
        ),
      ),
    );
  }
  return results;
}

/// Bildet eine `/movie/popular`- oder `/tv/popular`-Antwort ab.
List<DiscoverResult> mapPopularTitles(
  TmdbPopularResponseDto dto,
  MediaType type,
) {
  final results = <DiscoverResult>[];
  for (final item in dto.results) {
    if (item.id <= 0 || item.adult) continue;
    final title = _blankToNull(item.title) ?? _blankToNull(item.name) ?? '';
    results.add(
      DiscoverResult.title(
        ref: MediaRef(type: type, tmdbId: item.id),
        summary: TitleSummary(
          title: title,
          posterPath: _blankToNull(item.posterPath),
          year: _yearOf(item.releaseDate ?? item.firstAirDate),
          genreIds: item.genreIds,
          voteAverage: item.voteAverage ?? 0,
        ),
      ),
    );
  }
  return results;
}

int? _yearOf(String? date) {
  if (date == null || date.length < 4) return null;
  return int.tryParse(date.substring(0, 4));
}

String? _blankToNull(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
