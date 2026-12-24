import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/title.dart';
import 'package:movies/core/network/tmdb_client.dart';
import 'package:movies/features/library/application/library_providers.dart';
import 'package:movies/features/library/domain/library_entry.dart';
import 'package:movies/features/title/application/title_providers.dart';

class _MockTmdbClient extends Mock implements TmdbClient {}

void main() {
  const media = MediaRef(type: MediaType.movie, tmdbId: 268);
  late _MockTmdbClient client;

  setUp(() => client = _MockTmdbClient());

  ProviderContainer container({LibraryEntry? entry}) {
    final container = ProviderContainer(
      overrides: [
        tmdbClientProvider.overrideWith((_) async => client),
        libraryEntryProvider(media).overrideWithValue(AsyncData(entry)),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('nimmt die Bewertung aus der Bibliothek ohne TMDB-Request', () {
    final rating = container(
      entry: LibraryEntry(
        ref: media,
        privateRating: 4,
        addedAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
        summary: const TitleSummary(title: 'Batman', voteAverage: 7.2),
      ),
    ).read(tmdbRatingProvider(media));

    expect(rating, 7.2);
    verifyZeroInteractions(client);
  });

  test('lädt sie sonst über die Titeldetails', () async {
    when(() => client.fetchTitleDetails(media)).thenAnswer(
      (_) async => const TitleDetails(
        ref: media,
        summary: TitleSummary(title: 'Batman', voteAverage: 7.2),
      ),
    );
    final c = container();
    final sub = c.listen(tmdbRatingProvider(media), (_, _) {});
    addTearDown(sub.close);

    expect(sub.read(), isNull);
    await c.read(titleDetailsProvider(media).future);

    expect(c.read(tmdbRatingProvider(media)), 7.2);
  });

  test('bleibt leer, wenn der Abruf scheitert', () async {
    when(() => client.fetchTitleDetails(media)).thenThrow(Exception('offline'));
    final c = container();
    final sub = c.listen(tmdbRatingProvider(media), (_, _) {});
    addTearDown(sub.close);
    await Future<void>.delayed(Duration.zero);

    expect(sub.read(), isNull);
  });
}
