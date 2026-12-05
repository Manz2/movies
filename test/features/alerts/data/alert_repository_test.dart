import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/features/alerts/data/alert_repository.dart';
import 'package:movies/features/alerts/domain/alert.dart';

void main() {
  test(
    'maps alert schema and updates tokens without replacing other fields',
    () async {
      final firestore = FakeFirebaseFirestore();
      final repository = AlertRepository(firestore, 'a');
      final alert = Alert(
        ref: const MediaRef(type: MediaType.movie, tmdbId: 268),
        title: 'Batman',
        tokens: const ['one', 'one'],
        createdAt: DateTime.utc(2026).toLocal(),
      );
      await repository.put(alert);
      await repository.addToken(alert.ref, 'two');
      await repository.addToken(alert.ref, 'two');
      await repository.removeToken(alert.ref, 'one');
      expect((await firestore.doc('users/a/alerts/movie_268').get()).data(), {
        'type': 'movie',
        'tmdbId': 268,
        'title': 'Batman',
        'tokens': ['two'],
        'createdAt': Timestamp.fromDate(alert.createdAt),
      });
      expect(await repository.watchAll().first, [
        alert.copyWith(tokens: ['two']),
      ]);
      await repository.delete(alert.ref);
      expect(await repository.watchAll().first, isEmpty);
    },
  );
}
