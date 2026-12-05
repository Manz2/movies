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

  test('removes a device token from all own alerts only', () async {
    final firestore = FakeFirebaseFirestore();
    Alert alert(int id, List<String> tokens) => Alert(
      ref: MediaRef(type: MediaType.movie, tmdbId: id),
      title: 'Titel $id',
      tokens: tokens,
      createdAt: DateTime.utc(2026),
    );
    final own = AlertRepository(firestore, 'a');
    await own.put(alert(1, ['mine', 'other']));
    await own.put(alert(2, ['other']));
    await own.put(alert(3, ['mine']));
    await AlertRepository(firestore, 'b').put(alert(1, ['mine']));

    await own.removeTokenEverywhere('mine');

    Future<Object?> tokens(String path) async =>
        (await firestore.doc(path).get()).data()?['tokens'];
    expect(await tokens('users/a/alerts/movie_1'), ['other']);
    expect(await tokens('users/a/alerts/movie_2'), ['other']);
    expect(await tokens('users/a/alerts/movie_3'), isEmpty);
    expect(await tokens('users/b/alerts/movie_1'), ['mine']);
  });
}
