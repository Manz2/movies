import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/person.dart';
import 'package:movies/core/domain/title.dart';
import 'package:movies/core/firebase/firebase_providers.dart';
import 'package:movies/core/network/tmdb_client.dart';
import 'package:movies/features/auth/application/auth_providers.dart';
import 'package:movies/features/auth/domain/auth_user.dart';
import 'package:movies/features/library/data/library_repository.dart';
import 'package:movies/features/library/domain/library_entry.dart';
import 'package:movies/features/person/application/person_providers.dart';
import 'package:movies/features/person/domain/person_filmography.dart';

class _MockTmdbClient extends Mock implements TmdbClient {}

const _refBatman = MediaRef(type: MediaType.movie, tmdbId: 268);
const _refEdward = MediaRef(type: MediaType.movie, tmdbId: 162);
const _refWednesday = MediaRef(type: MediaType.tv, tmdbId: 1399);

const _person = PersonDetails(
  personId: 510,
  name: 'Tim Burton',
  filmography: [
    PersonFilmographyEntry(
      ref: _refWednesday,
      title: 'Wednesday',
      year: 2022,
      characters: ['Gastrolle'],
    ),
    PersonFilmographyEntry(
      ref: _refEdward,
      title: 'Edward mit den Scherenhänden',
      year: 1990,
      isDirector: true,
    ),
    PersonFilmographyEntry(
      ref: _refBatman,
      title: 'Batman',
      year: 1989,
      isDirector: true,
    ),
  ],
);

LibraryEntry _entry(MediaRef ref, String title) => LibraryEntry(
  ref: ref,
  privateRating: 4.5,
  addedAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 1),
  summary: TitleSummary(title: title),
);

Future<List<PersonFilmographyItem>> _waitForFilmography(
  ProviderContainer container,
  int personId,
  bool Function(List<PersonFilmographyItem> items) predicate,
) async {
  final completer = Completer<List<PersonFilmographyItem>>();
  final sub = container.listen(personFilmographyProvider(personId), (_, next) {
    final value = next.asData?.value;
    if (value != null && predicate(value) && !completer.isCompleted) {
      completer.complete(value);
    }
  }, fireImmediately: true);
  try {
    return await completer.future.timeout(const Duration(seconds: 5));
  } finally {
    sub.close();
  }
}

void main() {
  test(
    'sortiert Filmografie reaktiv nach libraryProvider inkl. UID-Wechsel A → B',
    () async {
      final firestore = FakeFirebaseFirestore();
      final client = _MockTmdbClient();
      when(() => client.fetchPersonDetails(510))
          .thenAnswer((_) async => _person);

      await LibraryRepository(
        firestore,
        'uid-a',
      ).put(_entry(_refBatman, 'Batman'));
      await LibraryRepository(
        firestore,
        'uid-b',
      ).put(_entry(_refEdward, 'Edward mit den Scherenhänden'));

      final authController = StreamController<AuthUser?>.broadcast();
      addTearDown(authController.close);

      final container = ProviderContainer(
        overrides: [
          firestoreProvider.overrideWithValue(firestore),
          tmdbClientProvider.overrideWith((_) async => client),
          authStateProvider.overrideWith((_) => authController.stream),
        ],
      );
      addTearDown(container.dispose);

      // Provider-Graph aktivieren, bevor Broadcast-Events gesendet werden.
      final keepAliveSub = container.listen(
        personFilmographyProvider(510),
        (_, _) {},
      );
      addTearDown(keepAliveSub.close);

      // Nutzer A: Batman ist in der Bibliothek und steht zuerst.
      authController.add(const AuthUser(uid: 'uid-a', emailVerified: true));
      final forA = await _waitForFilmography(
        container,
        510,
        (items) => items.isNotEmpty && items.first.inLibrary,
      );
      expect(forA.map((item) => item.credit.ref).toList(), [
        _refBatman,
        _refWednesday,
        _refEdward,
      ]);
      expect(forA.map((item) => item.inLibrary).toList(), [true, false, false]);

      // Wechsel auf Nutzer B: nur Edward ist in Bibliothek, Batman nicht mehr.
      authController.add(const AuthUser(uid: 'uid-b', emailVerified: true));
      final forB = await _waitForFilmography(
        container,
        510,
        (items) =>
            items.first.credit.ref == _refEdward && items.first.inLibrary,
      );
      expect(forB.map((item) => item.credit.ref).toList(), [
        _refEdward,
        _refWednesday,
        _refBatman,
      ]);
      expect(forB.map((item) => item.inLibrary).toList(), [true, false, false]);

      // Abmeldung: keine Titel markiert, ursprüngliche Reihenfolge.
      authController.add(null);
      final signedOut = await _waitForFilmography(
        container,
        510,
        (items) => items.every((item) => !item.inLibrary),
      );
      expect(signedOut.map((item) => item.credit.ref).toList(), [
        _refWednesday,
        _refEdward,
        _refBatman,
      ]);
    },
  );
}
