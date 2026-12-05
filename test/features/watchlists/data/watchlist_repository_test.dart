import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/features/watchlists/data/watchlist_repository.dart';
import 'package:movies/features/watchlists/domain/watchlist.dart';

import '../../../helpers/offline_firestore.dart';

void main() {
  for (final undo in [true, false]) {
    test(
      'watchlist deletion ${undo ? 'restores the original list and item' : 'finishes when undo expires'}',
      () async {
        final firestore = OfflineFirestore();
        final repository = WatchlistRepository(firestore, 'a');
        final list = await repository.create(
          'Films',
          DateTime.utc(2026).toLocal(),
        );
        final cached = WatchlistItem(
          ref: const MediaRef(type: MediaType.movie, tmdbId: 1),
          title: 'Cached',
          posterPath: '/cached.jpg',
          addedAt: list.createdAt,
        );
        await repository.putItem(list.id, cached);

        final cleanUp = Completer<bool>();
        final parentDeleted = repository.watchAll().firstWhere(
          (lists) => lists.isEmpty,
        );
        final delete = repository.deleteWithUndo(list.id, [
          cached,
        ], cleanUp: cleanUp.future);
        await parentDeleted;
        expect(await repository.watchItems(list.id).first, isEmpty);

        cleanUp.complete(!undo);
        if (undo) await repository.restore(list, [cached]);
        await delete;
        expect(await repository.watchAll().first, undo ? [list] : isEmpty);
        expect(
          await repository.watchItems(list.id).first,
          undo ? [cached] : isEmpty,
        );
      },
    );
  }

  test('watchlists use generated IDs and items use media keys', () async {
    final firestore = OfflineFirestore();
    final repository = WatchlistRepository(firestore, 'a');
    final now = DateTime.utc(2026).toLocal();
    final list = await repository.create('Films and TV', now);
    final second = await repository.create('Other list', now);
    expect(second.id, isNot(list.id));
    await repository.rename(list.id, 'Favorites');
    expect(
      await repository.watchAll().first,
      unorderedEquals([list.copyWith(name: 'Favorites'), second]),
    );

    final item = WatchlistItem(
      ref: const MediaRef(type: MediaType.tv, tmdbId: 1399),
      title: 'Game of Thrones',
      posterPath: '/poster.jpg',
      addedAt: now,
    );
    final path = 'users/a/watchlists/${list.id}';
    await repository.putItem(list.id, item);
    await repository.putItem(list.id, item);
    await repository.putItem(second.id, item);
    expect((await firestore.doc('$path/items/tv_1399').get()).data(), {
      'type': 'tv',
      'tmdbId': 1399,
      'title': 'Game of Thrones',
      'posterPath': '/poster.jpg',
      'addedAt': Timestamp.fromDate(now),
    });
    expect(await repository.watchItems(list.id).first, [item]);

    await repository.removeItem(list.id, item.ref);
    expect(await repository.watchItems(list.id).first, isEmpty);
    await repository.putItem(list.id, item);
    await repository.delete(list.id);
    await repository.delete(list.id);
    expect(await repository.watchItems(list.id).first, isEmpty);
    expect(await repository.watchAll().first, [second]);
    expect(await repository.watchItems(second.id).first, [item]);
    // The fake does not enforce the parent rule. The emulator tests cover
    // rejection when the server receives a write for a missing watchlist.
    await repository.putItem(list.id, item);
    expect(await repository.watchItems(list.id).first, [item]);
  });
}
