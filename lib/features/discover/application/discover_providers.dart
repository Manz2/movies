import 'dart:async';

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

/// Ausgewählter Medientyp für die beliebten Titel ohne Suchbegriff.
@riverpod
class DiscoverPopularType extends _$DiscoverPopularType {
  @override
  MediaType build() => MediaType.movie;

  void setType(MediaType type) {
    if (state != type) state = type;
  }
}

Duration? _noRetry(int retryCount, Object error) => null;

/// Lädt bei leerem Suchbegriff beliebte Titel (`/movie/popular` oder
/// `/tv/popular`), sonst die kombinierte Suche (`/search/multi`).
///
/// Veraltete Antworten werden durch die Provider-Invalidierung bei neuer
/// Eingabe verworfen. Retries übernimmt bereits der `RetryInterceptor` in
/// `TmdbClient`.
@Riverpod(retry: _noRetry)
Future<List<DiscoverResult>> discoverResults(Ref ref) async {
  var cancelled = false;
  ref.onDispose(() => cancelled = true);

  final query = ref.watch(discoverQueryProvider);
  final popularType = query.isEmpty
      ? ref.watch(discoverPopularTypeProvider)
      : null;

  final client = await ref.watch(tmdbClientProvider.future);
  if (cancelled) return const [];

  final results = popularType != null
      ? await client.fetchPopular(popularType)
      : await client.searchMulti(query);
  if (cancelled) return const [];
  return results;
}

/// Menge aller `MediaRef`s in der Bibliothek des aktuellen Nutzers.
/// Hängt indirekt über [libraryProvider] an `currentUidProvider`.
@riverpod
Set<MediaRef> discoverLibraryRefs(Ref ref) {
  final entries =
      ref.watch(libraryProvider).asData?.value ?? const <LibraryEntry>[];
  return {for (final entry in entries) entry.ref};
}
