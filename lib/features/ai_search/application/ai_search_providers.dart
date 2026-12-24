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

/// Pause nach der letzten Änderung des Suchbegriffs, bevor die KI fragt.
///
/// Sie kommt zur Wartezeit der Titelsuche hinzu. So startet die KI nicht bei
/// jeder kurzen Tippunterbrechung, und der Nutzer muss nichts bestätigen.
const aiSearchPause = Duration(milliseconds: 1500);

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

/// Zuletzt gelieferte KI-Treffer, solange die Suche nicht geleert wird.
///
/// Wer den Suchbegriff ändert, sieht so weiter die alten Treffer (abgedunkelt),
/// bis die neue Antwort da ist, statt dass das Ergebnis komplett neu lädt.
/// Hängt an [currentUidProvider], damit nach einem Kontowechsel nichts bleibt.
@riverpod
class AiLastOutcome extends _$AiLastOutcome {
  @override
  AiSearchOutcome? build() {
    ref
      ..watch(currentUidProvider)
      ..listen(discoverQueryProvider, (_, query) {
        if (query.isEmpty && state != null) state = null;
      });
    return null;
  }

  // ignore: use_setters_to_change_properties
  void remember(AiSearchOutcome outcome) => state = outcome;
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
  // Erst nach einer Tipppause fragen. Ändert sich der Begriff vorher, verliert
  // dieses Provider-Exemplar seinen Zuhörer und die Wartezeit endet ohne Aufruf.
  if (!await _waitForPause(ref)) return null;

  // Je Begriff halten (kein zweiter KI-Aufruf); Nutzerwechsel und Schalter
  // bauen das Ergebnis über die Watches oben neu auf.
  ref.keepAlive();

  final client = await ref.watch(tmdbClientProvider.future);
  final titleResults = ref.read(discoverQueryProvider) == term
      ? await ref.read(discoverResultsProvider.future)
      : await client.searchMulti(term);
  if (titleResults.isNotEmpty) return null;

  final result = await ref.watch(aiSearchRepositoryProvider).search(term);
  final (titles, people) = await (
    _resolve(client, result.suggestions),
    _resolvePeople(client, result.people),
  ).wait;
  // Scheitern alle TMDB-Anfragen, kommt der Fehler an; sonst zählen die Treffer.
  final failure = titles.failure ?? people.failure;
  if (failure != null && titles.hits.isEmpty && people.people.isEmpty) {
    throw failure;
  }
  return AiSearchOutcome(
    interpretation: result.interpretation,
    hits: titles.hits,
    people: people.people,
  );
}

/// Wartet [aiSearchPause]; `false`, wenn der Provider vorher verworfen wird.
Future<bool> _waitForPause(Ref ref) {
  final done = Completer<bool>();
  final timer = ref.read(discoverTimerFactoryProvider)(aiSearchPause, () {
    if (!done.isCompleted) done.complete(true);
  });
  ref.onDispose(() {
    timer.cancel();
    if (!done.isCompleted) done.complete(false);
  });
  return done.future;
}

/// Löst die Vorschläge parallel über TMDB auf. Reihenfolge der KI, Duplikate
/// und unbekannte Titel entfallen. Ein Fehler wird mitgegeben, nicht geworfen.
Future<({List<AiSearchHit> hits, Failure? failure})> _resolve(
  TmdbClient client,
  List<AiSuggestion> suggestions,
) async {
  final attempts = await Future.wait([
    for (final suggestion in suggestions) _tryLookup(client, suggestion),
  ]);
  final matches = [for (final attempt in attempts) attempt.title];
  final failure = attempts.map((a) => a.failure).nonNulls.firstOrNull;

  final seen = <MediaRef>{};
  final hits = [
    for (var i = 0; i < matches.length; i++)
      if (matches[i] case final title? when seen.add(title.ref))
        AiSearchHit(title: title, reason: suggestions[i].reason),
  ];
  return (hits: hits, failure: failure);
}

/// Löst die genannten Personen über TMDB auf: je Name der passendste
/// Personentreffer (gleicher Name vor dem ersten), ohne Duplikate.
Future<({List<DiscoverPerson> people, Failure? failure})> _resolvePeople(
  TmdbClient client,
  List<AiPersonSuggestion> suggestions,
) async {
  final attempts = await Future.wait([
    for (final suggestion in suggestions) _tryPerson(client, suggestion),
  ]);
  final failure = attempts.map((a) => a.failure).nonNulls.firstOrNull;
  final seen = <int>{};
  final people = [
    for (final attempt in attempts)
      if (attempt.person case final person? when seen.add(person.personId))
        person,
  ];
  return (people: people, failure: failure);
}

typedef _PersonAttempt = ({DiscoverPerson? person, Failure? failure});

Future<_PersonAttempt> _tryPerson(
  TmdbClient client,
  AiPersonSuggestion suggestion,
) async {
  try {
    final results = await client.searchMulti(suggestion.name);
    final people = results.whereType<DiscoverPerson>().toList();
    final wanted = suggestion.name.toLowerCase();
    final match =
        people.where((p) => p.name.toLowerCase() == wanted).firstOrNull ??
        people.firstOrNull;
    return (person: match, failure: null);
  } on Failure catch (failure) {
    return (person: null, failure: failure);
  }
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
