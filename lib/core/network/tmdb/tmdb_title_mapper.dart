// Übersetzt TMDB-DTOs in Domain-Modelle. Reine Funktionen, ohne I/O.
import '../../domain/media_ref.dart';
import '../../domain/title.dart';
import 'tmdb_dtos.dart';

/// Land für FSK und Streaming-Anbieter.
const _country = 'DE';

/// Maximale Anzahl Szenenbilder in der Galerie.
const maxGalleryImages = 30;

/// Sprachen der Szenenbilder in Reihenfolge der Bevorzugung (`null` =
/// ohne Schrift); danach alle übrigen.
const _imageLanguages = <String?>[null, 'de', 'en'];

/// Sprachen der Trailer in Reihenfolge der Bevorzugung; danach alle übrigen.
const _trailerLanguages = ['de', 'en'];

TitleDetails mapMovieDetails(
  TmdbMovieDetailsDto dto, {
  required DateTime fetchedAt,
}) {
  final summary = TitleSummary(
    title: dto.title ?? '',
    posterPath: _blankToNull(dto.posterPath),
    year: _yearOf(dto.releaseDate),
    runtimeMinutes: _positiveOrNull(dto.runtime),
    genreIds: [for (final genre in dto.genres) genre.id],
    fsk: _movieFsk(dto.releaseDates),
    voteAverage: dto.voteAverage ?? 0,
    imdbId: _blankToNull(dto.externalIds?.imdbId ?? dto.imdbId),
    tmdbFetchedAt: fetchedAt,
  );

  final castDtos = [...?dto.credits?.cast]
    ..sort((a, b) => (a.order ?? 1 << 30).compareTo(b.order ?? 1 << 30));
  final directorDto = dto.credits?.crew
      .where((member) => member.job == 'Director')
      .firstOrNull;

  return TitleDetails(
    ref: MediaRef(type: MediaType.movie, tmdbId: dto.id),
    summary: summary,
    germanTheatricalRelease: _germanTheatricalRelease(dto.releaseDates),
    overview: dto.overview ?? '',
    backdropPath: _blankToNull(dto.backdropPath),
    galleryPaths: _galleryPaths(dto.images),
    cast: [
      for (final member in castDtos)
        CastMember(
          personId: member.id,
          name: member.name,
          character: _blankToNull(member.character),
          profilePath: _blankToNull(member.profilePath),
        ),
    ],
    director: directorDto == null
        ? null
        : PersonCredit(
            personId: directorDto.id,
            name: directorDto.name,
            profilePath: _blankToNull(directorDto.profilePath),
          ),
    youtubeTrailerKeys: _trailerKeys(dto.videos),
    providers: _providers(dto.watchProviders),
    recommendations: _recommendations(dto.recommendations, MediaType.movie),
  );
}

TitleDetails mapTvDetails(TmdbTvDetailsDto dto, {required DateTime fetchedAt}) {
  final summary = TitleSummary(
    title: dto.name ?? '',
    posterPath: _blankToNull(dto.posterPath),
    year: _yearOf(dto.firstAirDate),
    runtimeMinutes: _positiveOrNull(dto.episodeRunTime.firstOrNull),
    genreIds: [for (final genre in dto.genres) genre.id],
    fsk: _tvFsk(dto.contentRatings),
    voteAverage: dto.voteAverage ?? 0,
    imdbId: _blankToNull(dto.externalIds?.imdbId),
    tmdbFetchedAt: fetchedAt,
  );

  final castDtos = [...?dto.aggregateCredits?.cast]
    ..sort((a, b) => (a.order ?? 1 << 30).compareTo(b.order ?? 1 << 30));

  return TitleDetails(
    ref: MediaRef(type: MediaType.tv, tmdbId: dto.id),
    summary: summary,
    numberOfSeasons: dto.numberOfSeasons,
    overview: dto.overview ?? '',
    backdropPath: _blankToNull(dto.backdropPath),
    galleryPaths: _galleryPaths(dto.images),
    cast: [
      for (final member in castDtos)
        CastMember(
          personId: member.id,
          name: member.name,
          character: _mainCharacter(member.roles),
          profilePath: _blankToNull(member.profilePath),
        ),
    ],
    director: _tvDirector(dto.aggregateCredits),
    youtubeTrailerKeys: _trailerKeys(dto.videos),
    providers: _providers(dto.watchProviders),
    recommendations: _recommendations(dto.recommendations, MediaType.tv),
  );
}

/// Szenenbilder ohne Schrift zuerst, dann deutsch, englisch, Rest; innerhalb
/// einer Sprache bleibt die Reihenfolge von TMDB.
List<String> _galleryPaths(TmdbImagesDto? images) {
  int rank(TmdbImageDto image) {
    final index = _imageLanguages.indexOf(image.language);
    return index < 0 ? _imageLanguages.length : index;
  }

  final indexed = (images?.backdrops ?? const <TmdbImageDto>[]).indexed.toList()
    ..sort((a, b) {
      final byLanguage = rank(a.$2).compareTo(rank(b.$2));
      return byLanguage != 0 ? byLanguage : a.$1.compareTo(b.$1);
    });
  return {for (final (_, image) in indexed) ?_blankToNull(image.filePath)}
      .take(maxGalleryImages)
      .toList();
}

/// FSK aus den deutschen Release-Daten; Kinostart (Typ 3) hat Vorrang.
String? _movieFsk(TmdbReleaseDatesDto? releaseDates) {
  final german = releaseDates?.results
      .where((entry) => entry.country == _country)
      .firstOrNull;
  if (german == null) return null;
  final certified = german.releaseDates
      .where((release) => _blankToNull(release.certification) != null)
      .toList();
  final theatrical = certified.where((release) => release.type == 3);
  return (theatrical.firstOrNull ?? certified.firstOrNull)?.certification
      ?.trim();
}

/// Frühester deutscher Kinostart (Typ 2 limitiert oder 3 Kino) als
/// Kalendertag; `null`, wenn TMDB keinen führt.
DateTime? _germanTheatricalRelease(TmdbReleaseDatesDto? releaseDates) {
  final german = releaseDates?.results
      .where((entry) => entry.country == _country)
      .firstOrNull;
  if (german == null) return null;
  DateTime? earliest;
  for (final release in german.releaseDates) {
    if (release.type != 2 && release.type != 3) continue;
    final parsed = DateTime.tryParse(release.releaseDate ?? '');
    if (parsed == null) continue;
    final day = DateTime(parsed.year, parsed.month, parsed.day);
    if (earliest == null || day.isBefore(earliest)) earliest = day;
  }
  return earliest;
}

String? _tvFsk(TmdbContentRatingsDto? ratings) => _blankToNull(
  ratings?.results
      .where((entry) => entry.country == _country)
      .firstOrNull
      ?.rating,
);

/// Regie bei Serien: Person mit den meisten Folgen als „Director“.
PersonCredit? _tvDirector(TmdbAggregateCreditsDto? credits) {
  TmdbAggregateCrewDto? best;
  var bestEpisodes = 0;
  for (final member in credits?.crew ?? const <TmdbAggregateCrewDto>[]) {
    final episodes = member.jobs
        .where((job) => job.job == 'Director')
        .fold<int>(0, (sum, job) => sum + job.episodeCount);
    if (episodes > bestEpisodes) {
      best = member;
      bestEpisodes = episodes;
    }
  }
  if (best == null) return null;
  return PersonCredit(
    personId: best.id,
    name: best.name,
    profilePath: _blankToNull(best.profilePath),
  );
}

/// Rolle mit den meisten Folgen.
String? _mainCharacter(List<TmdbRoleDto> roles) {
  if (roles.isEmpty) return null;
  final sorted = [...roles]
    ..sort((a, b) => b.episodeCount.compareTo(a.episodeCount));
  return _blankToNull(sorted.first.character);
}

/// YouTube-Trailer, deutsch vor englisch vor Rest; ohne Trailer die Teaser.
List<String> _trailerKeys(TmdbVideosDto? videos) {
  final youtube = (videos?.results ?? const <TmdbVideoDto>[])
      .where((video) => video.site == 'YouTube')
      .toList();
  var candidates = youtube.where((video) => video.type == 'Trailer').toList();
  if (candidates.isEmpty) {
    candidates = youtube.where((video) => video.type == 'Teaser').toList();
  }

  int rank(TmdbVideoDto video) {
    final index = _trailerLanguages.indexOf(video.language ?? '');
    return index < 0 ? _trailerLanguages.length : index;
  }

  // Stabil sortieren: Reihenfolge von TMDB innerhalb einer Sprache bleibt.
  final indexed = candidates.indexed.toList()
    ..sort((a, b) {
      final byLanguage = rank(a.$2).compareTo(rank(b.$2));
      return byLanguage != 0 ? byLanguage : a.$1.compareTo(b.$1);
    });
  final keys = <String>[];
  for (final (_, video) in indexed) {
    if (!keys.contains(video.key)) keys.add(video.key);
  }
  return keys;
}

WatchProviders _providers(TmdbWatchProvidersDto? dto) {
  final german = dto?.results[_country];
  if (german == null) return const WatchProviders();

  List<WatchProvider> map(List<TmdbProviderDto> providers) {
    final sorted = [...providers]
      ..sort(
        (a, b) => (a.displayPriority ?? 1 << 30).compareTo(
          b.displayPriority ?? 1 << 30,
        ),
      );
    return [
      for (final provider in sorted)
        WatchProvider(
          id: provider.providerId,
          name: provider.providerName,
          logoPath: _blankToNull(provider.logoPath),
        ),
    ];
  }

  return WatchProviders(
    link: _blankToNull(german.link),
    flatrate: map(german.flatrate),
    rent: map(german.rent),
    buy: map(german.buy),
  );
}

List<RecommendedTitle> _recommendations(
  TmdbRecommendationsDto? dto,
  MediaType fallbackType,
) {
  final result = <RecommendedTitle>[];
  for (final item in dto?.results ?? const <TmdbListItemDto>[]) {
    final type = item.mediaType == null
        ? fallbackType
        : MediaType.tryParse(item.mediaType!);
    // Personen o. Ä. in gemischten Listen und Pornografie überspringen.
    if (type == null || item.adult) continue;
    result.add(
      RecommendedTitle(
        ref: MediaRef(type: type, tmdbId: item.id),
        summary: TitleSummary(
          title: item.title ?? item.name ?? '',
          posterPath: _blankToNull(item.posterPath),
          year: _yearOf(item.releaseDate ?? item.firstAirDate),
          genreIds: item.genreIds,
          voteAverage: item.voteAverage ?? 0,
        ),
      ),
    );
  }
  return result;
}

int? _yearOf(String? date) {
  if (date == null || date.length < 4) return null;
  return int.tryParse(date.substring(0, 4));
}

int? _positiveOrNull(int? value) => value == null || value <= 0 ? null : value;

String? _blankToNull(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
