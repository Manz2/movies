import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/discover_result.dart';
import '../../../core/domain/media_ref.dart';
import '../../../core/error/failure.dart';
import '../../../core/network/tmdb_client.dart';
import '../../auth/application/auth_providers.dart';
import '../../discover/application/discover_providers.dart';
import '../data/firebase_ai_search_repository.dart';
import '../domain/ai_search_outcome.dart';
import '../domain/ai_search_result.dart';

part 'ai_search_providers.g.dart';

/// Kürzester Suchbegriff, für den die KI einspringt.
const aiSearchMinQueryLength = 3;

Duration? _noRetry(int retryCount, Object error) => null;

/// „Nur nach Titel suchen“: schaltet die KI für die aktuelle Suche ab.
///
/// Wird zurückgesetzt, sobald die Suche geleert wird.
@riverpod
class AiTitleOnly extends _$AiTitleOnly {
  @override
  bool build() {
    ref.listen(discoverQueryProvider, (_, query) {
      if (query.isEmpty && state) state = false;
    });
    return false;
  }

  void enable() => state = true;
}

/// KI-Suche für [query]; `null`, wenn sie nicht anspringt.
///
/// Sie läuft nur, wenn der Begriff mindestens [aiSearchMinQueryLength]
/// Zeichen hat, „Nur nach Titel suchen“ nicht gewählt ist und die Titelsuche
/// weder Titel noch Personen liefert. Das Ergebnis bleibt je Begriff erhalten;
/// ein Wechsel des Nutzers baut es neu auf.
@Riverpod(retry: _noRetry)
Future<AiSearchOutcome?> aiSearch(Ref ref, String query) async {
  final uid = ref.watch(currentUidProvider);
  final titleOnly = ref.watch(aiTitleOnlyProvider);
  final term = query.trim();
  if (uid == null || titleOnly || term.length < aiSearchMinQueryLength) {
    return null;
  }
  // Je Begriff halten (kein zweiter KI-Aufruf); Nutzerwechsel und Schalter
  // bauen das Ergebnis über die Watches oben neu auf.
  ref.keepAlive();

  final client = await ref.watch(tmdbClientProvider.future);
  final titleResults = ref.read(discoverQueryProvider) == term
      ? await ref.read(discoverResultsProvider.future)
      : await client.searchMulti(term);
  if (titleResults.isNotEmpty) return null;

  final result = await ref.watch(aiSearchRepositoryProvider).search(term);
  final hits = await _resolve(client, result.suggestions);
  return AiSearchOutcome(interpretation: result.interpretation, hits: hits);
}

/// Löst die Vorschläge parallel über TMDB auf. Reihenfolge der KI, Duplikate
/// und unbekannte Titel entfallen. Scheitern alle Anfragen, wird der erste
/// Fehler weitergereicht.
Future<List<AiSearchHit>> _resolve(
  TmdbClient client,
  List<AiSuggestion> suggestions,
) async {
  final attempts = await Future.wait([
    for (final suggestion in suggestions) _tryLookup(client, suggestion),
  ]);
  final matches = [for (final attempt in attempts) attempt.title];
  final failure = attempts.map((a) => a.failure).nonNulls.firstOrNull;
  if (failure != null && matches.every((match) => match == null)) {
    throw failure;
  }

  final seen = <MediaRef>{};
  return [
    for (var i = 0; i < matches.length; i++)
      if (matches[i] case final title? when seen.add(title.ref))
        AiSearchHit(title: title, reason: suggestions[i].reason),
  ];
}

Future<DiscoverTitle?> _lookup(
  TmdbClient client,
  AiSuggestion suggestion,
) async {
  final results = await client.searchMulti(suggestion.title);
  final candidates = results
      .whereType<DiscoverTitle>()
      .where((title) => title.ref.type == suggestion.type)
      .toList();
  if (candidates.isEmpty) return null;
  final year = suggestion.year;
  if (year != null) {
    for (final candidate in candidates) {
      if (candidate.summary.year == year) return candidate;
    }
  }
  return candidates.first;
}

typedef _Attempt = ({DiscoverTitle? title, Failure? failure});

Future<_Attempt> _tryLookup(TmdbClient client, AiSuggestion suggestion) async {
  try {
    return (title: await _lookup(client, suggestion), failure: null);
  } on Failure catch (failure) {
    return (title: null, failure: failure);
  }
}

/// Ob die KI für die aktuelle Suche zuständig ist.
///
/// Das gilt, wenn der Begriff mindestens [aiSearchMinQueryLength] Zeichen
/// hat, „Nur nach Titel suchen“ nicht gewählt ist und die Titelsuche weder
/// Titel noch Personen fand. Bis die Titelsuche geantwortet hat oder wenn sie
/// scheitert, bleibt die KI aus.
@riverpod
bool aiSearchActive(Ref ref) {
  final query = ref.watch(discoverQueryProvider).trim();
  if (query.length < aiSearchMinQueryLength || ref.watch(aiTitleOnlyProvider)) {
    return false;
  }
  final results = ref.watch(discoverResultsProvider);
  return results is AsyncData<List<DiscoverResult>> && results.value.isEmpty;
}
