import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/person.dart';
import '../../../core/network/tmdb_client.dart';
import '../../library/application/library_providers.dart';
import '../../library/domain/library_entry.dart';
import '../domain/person_filmography.dart';

part 'person_providers.g.dart';

Duration? _noRetry(int retryCount, Object error) => null;

/// Lädt Personen-Details inkl. Filmografie in einem TMDB-Request.
/// Retries übernimmt bereits der `RetryInterceptor` in `TmdbClient`.
@Riverpod(retry: _noRetry)
Future<PersonDetails> personDetails(Ref ref, int personId) async {
  final client = await ref.watch(tmdbClientProvider.future);
  return client.fetchPersonDetails(personId);
}

/// Reaktiv mit [libraryProvider] abgeglichene Filmografie.
///
/// Titel aus der Bibliothek des aktuellen Nutzers (via `currentUidProvider` in
/// [libraryProvider]) werden hervorgehoben und zuerst einsortiert, ohne die
/// zugrunde liegende Liste zu mutieren.
@riverpod
AsyncValue<List<PersonFilmographyItem>> personFilmography(
  Ref ref,
  int personId,
) {
  final details = ref.watch(personDetailsProvider(personId));
  final libraryEntries =
      ref.watch(libraryProvider).asData?.value ?? const <LibraryEntry>[];
  final libraryRefs = {for (final entry in libraryEntries) entry.ref};
  return details.whenData(
    (person) => buildPersonFilmography(person.filmography, libraryRefs),
  );
}
