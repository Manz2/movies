import 'dart:async';
import 'dart:math';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/discover_result.dart';
import '../../../core/domain/media_ref.dart';
import '../../../core/network/tmdb_client.dart';
import '../../library/application/library_providers.dart';
import '../../library/domain/library_entry.dart';

part 'discover_providers.g.dart';

/// Debounce-Dauer für die TMDB-Suche (siehe docs/architecture/10-performance.md).
const discoverDebounceDuration = Duration(milliseconds: 300);

/// Factory zum Erzeugen von Debounce-Timern; in Tests überschreibbar.
typedef DiscoverTimerFactory = Timer Function(
  Duration duration,
  void Function() callback,
);

@riverpod
DiscoverTimerFactory discoverTimerFactory(Ref ref) => Timer.new;

/// Entprellter Suchbegriff für `/search/multi`.
///
/// Leere Eingaben setzen den Zustand sofort zurück, damit ohne Verzögerung
/// wieder die beliebten Titel angezeigt werden.
@riverpod
class DiscoverQuery extends _$DiscoverQuery {
  Timer? _debounce;

  @override
  String build() {
    ref.onDispose(() {
      _debounce?.cancel();
      _debounce = null;
    });
    return '';
  }

  void setQuery(String raw) {
    final trimmed = raw.trim();
    _debounce?.cancel();
    _debounce = null;
    if (trimmed.isEmpty) {
      if (state.isNotEmpty) state = '';
      return;
    }
    if (trimmed == state) return;
    final createTimer = ref.read(discoverTimerFactoryProvider);
    _debounce = createTimer(discoverDebounceDuration, () {
      _debounce = null;
      if (ref.mounted) {
        state = trimmed;
      }
    });
  }

  void clear() {
    _debounce?.cancel();
    _debounce = null;
    if (state.isNotEmpty) state = '';
  }
}

Duration? _noRetry(int retryCount, Object error) => null;

/// Kombinierte Suche (`/search/multi`); ohne Suchbegriff leer.
///
/// Veraltete Antworten werden durch die Provider-Invalidierung bei neuer
/// Eingabe verworfen. Retries übernimmt bereits der `RetryInterceptor` in
/// `TmdbClient`.
@Riverpod(retry: _noRetry)
Future<List<DiscoverResult>> discoverResults(Ref ref) async {
  var cancelled = false;
  ref.onDispose(() => cancelled = true);

  final query = ref.watch(discoverQueryProvider);
  if (query.isEmpty) return const [];

  final client = await ref.watch(tmdbClientProvider.future);
  if (cancelled) return const [];

  final results = await client.searchMulti(query);
  if (cancelled) return const [];
  return results;
}

/// Beliebte Filme oder Serien (`/movie/popular` bzw. `/tv/popular`).
@Riverpod(retry: _noRetry)
Future<List<DiscoverResult>> discoverPopular(Ref ref, MediaType type) async {
  final client = await ref.watch(tmdbClientProvider.future);
  final results = await client.fetchPopular(type);
  return results.whereType<DiscoverTitle>().toList(growable: false);
}

/// Zufallsquelle für den großen Titel; in Tests überschreibbar.
@riverpod
Random discoverRandom(Ref ref) => Random();

/// Merkt sich über das Schließen des Screens hinaus den zuletzt groß
/// gezeigten Titel.
class DiscoverFeaturedHistory {
  MediaRef? last;
}

@Riverpod(keepAlive: true)
DiscoverFeaturedHistory discoverFeaturedHistory(Ref ref) =>
    DiscoverFeaturedHistory();

/// Zufälliger beliebter Film für den Kopf des Screens, `null` ohne Treffer.
///
/// Der Provider lebt so lange wie der Screen: Jeder neue Aufruf würfelt neu
/// und nimmt nicht denselben Film wie beim letzten Mal. Filme mit Poster
/// haben Vorrang, weil das Bild den Kopf füllt.
@Riverpod(retry: _noRetry)
Future<DiscoverResult?> discoverFeatured(Ref ref) async {
  final history = ref.watch(discoverFeaturedHistoryProvider);
  final random = ref.watch(discoverRandomProvider);
  final popular = await ref.watch(
    discoverPopularProvider(MediaType.movie).future,
  );
  final movies = popular.whereType<DiscoverTitle>().toList();
  if (movies.isEmpty) return null;

  final withPoster = [
    for (final movie in movies)
      if (movie.summary.posterPath?.isNotEmpty ?? false) movie,
  ];
  var candidates = withPoster.isEmpty ? movies : withPoster;
  final others = [
    for (final movie in candidates)
      if (movie.ref != history.last) movie,
  ];
  if (others.isNotEmpty) candidates = others;

  final featured = candidates[random.nextInt(candidates.length)];
  history.last = featured.ref;
  return featured;
}

/// Menge aller `MediaRef`s in der Bibliothek des aktuellen Nutzers.
/// Hängt indirekt über [libraryProvider] an `currentUidProvider`.
@riverpod
Set<MediaRef> discoverLibraryRefs(Ref ref) {
  final entries =
      ref.watch(libraryProvider).asData?.value ?? const <LibraryEntry>[];
  return {for (final entry in entries) entry.ref};
}
