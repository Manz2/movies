import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/domain/media_ref.dart';
import '../../../core/firebase/firestore_converter.dart';
import '../../../core/firebase/firestore_operation.dart';
import '../domain/watchlist.dart';

class WatchlistRepository {
  WatchlistRepository(this._firestore, this._uid)
    : _watchlists = typedCollection(
        _firestore,
        FirestorePaths.watchlists(_uid),
        fromFirestore: _readWatchlist,
        toFirestore: _writeWatchlist,
      );

  final FirebaseFirestore _firestore;
  final String _uid;
  final CollectionReference<Watchlist> _watchlists;
  final _localWrites = <String, Completer<void>>{};
  // Leave one batch slot for the parent. Remaining items stay in Firestore
  // through the undo window, just like items missing from the local cache.
  static const _undoItemLimit = 399;

  CollectionReference<WatchlistItem> _items(String watchlistId) =>
      typedCollection(
        _firestore,
        FirestorePaths.watchlistItems(_uid, watchlistId),
        fromFirestore: _readItem,
        toFirestore: _writeItem,
      );

  Stream<List<Watchlist>> watchAll() => firestoreStream(
    () => _watchlists.snapshots().map(
      (snapshot) => List.unmodifiable(snapshot.docs.map((doc) => doc.data())),
    ),
  );

  Stream<List<WatchlistItem>> watchItems(String watchlistId) => firestoreStream(
    () => _items(watchlistId).snapshots().map(
      (snapshot) => List.unmodifiable(snapshot.docs.map((doc) => doc.data())),
    ),
  );

  Future<Watchlist> create(String name, DateTime createdAt) => firestoreCommand(
    () async {
      final doc = _watchlists.doc();
      final watchlist = Watchlist(id: doc.id, name: name, createdAt: createdAt);
      await doc.set(watchlist);
      return watchlist;
    },
  );

  /// Enqueues the item as soon as the SDK has applied the parent locally.
  /// The item rule checks the committed parent, so the writes use separate
  /// queue entries and reach the server in that order.
  Future<void> createWithItem(String name, WatchlistItem item) =>
      firestoreCommand(() async {
        final doc = _watchlists.doc();
        final watchlist = Watchlist(
          id: doc.id,
          name: name,
          createdAt: item.addedAt,
        );
        final parentVisible = Completer<void>();
        final subscription = doc.snapshots().listen(
          (snapshot) {
            if (snapshot.exists && !parentVisible.isCompleted) {
              parentVisible.complete();
            }
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!parentVisible.isCompleted) {
              parentVisible.completeError(error, stackTrace);
            }
          },
        );
        late final Future<void> parentWrite;
        try {
          parentWrite = doc.set(watchlist);
          await Future.any([parentVisible.future, parentWrite]);
        } finally {
          unawaited(subscription.cancel());
        }
        await Future.wait([
          parentWrite,
          putItem(doc.id, item),
        ], eagerError: true);
      });

  Future<void> rename(String watchlistId, String name) => firestoreCommand(
    () => _watchlists.doc(watchlistId).update({'name': name}),
  );

  /// Deletes the parent first so concurrent item writes cannot outlive cleanup.
  /// The ID can be used to retry cleanup after an interrupted delete.
  Future<void> delete(String watchlistId) => firestoreCommand(() async {
    await _watchlists.doc(watchlistId).delete();
    await _deleteOrphanedItems(watchlistId);
  });

  /// Queues deletion of the parent and up to [_undoItemLimit] visible items.
  /// Remaining items are cleaned up once undo is no longer offered.
  Future<void> deleteWithUndo(
    String watchlistId,
    List<WatchlistItem> items, {
    required Future<bool> cleanUp,
  }) => _sequenceLocalWrite(watchlistId, (locallyApplied) async {
    final parent = _watchlists.doc(watchlistId);
    final children = _items(watchlistId);
    final batch = _firestore.batch()..delete(parent);
    for (final item in items.take(_undoItemLimit)) {
      batch.delete(children.doc(item.ref.key));
    }
    final commit = batch.commit();
    await _waitForLocalSnapshot(
      commit,
      parent.snapshots().where((snapshot) => !snapshot.exists),
    );
    locallyApplied();
    await commit;
    if (await cleanUp) await _deleteOrphanedItems(watchlistId);
  });

  /// Enqueues the parent before the items. The rules check its existence before
  /// each commit, so the parent and items require separate commits.
  Future<void> restore(
    Watchlist watchlist,
    List<WatchlistItem> items, {
    bool Function()? canStart,
  }) => _sequenceLocalWrite(watchlist.id, (locallyApplied) async {
    if (canStart?.call() == false) return;
    final parent = _watchlists.doc(watchlist.id);
    final parentWrite = parent.set(watchlist);
    await _waitForLocalSnapshot(
      parentWrite,
      parent.snapshots().where((snapshot) => snapshot.exists),
    );
    if (items.isEmpty) {
      locallyApplied();
      await parentWrite;
      return;
    }

    final children = _items(watchlist.id);
    final batch = _firestore.batch();
    final keys = <String>{};
    for (final item in items.take(_undoItemLimit)) {
      keys.add(item.ref.key);
      batch.set(children.doc(item.ref.key), item);
    }
    final itemWrite = batch.commit();
    final committed = Future.wait<void>([parentWrite, itemWrite]);
    await _waitForLocalSnapshot(
      committed,
      children.snapshots().where(
        (snapshot) =>
            keys.difference({for (final doc in snapshot.docs) doc.id}).isEmpty,
      ),
    );
    locallyApplied();
    await committed;
  });

  // FlutterFire can dispatch writes on different native threads. Wait for the
  // preceding local effect so rapid delete/undo calls cannot reorder writes.
  Future<void> _sequenceLocalWrite(
    String watchlistId,
    Future<void> Function(void Function() locallyApplied) operation,
  ) {
    final previous = _localWrites[watchlistId];
    final local = Completer<void>();
    _localWrites[watchlistId] = local;

    void locallyApplied() {
      if (local.isCompleted) return;
      if (_localWrites[watchlistId] == local) {
        _localWrites.remove(watchlistId);
      }
      local.complete();
    }

    return firestoreCommand(() async {
      try {
        if (previous != null) await previous.future;
        await operation(locallyApplied);
      } finally {
        locallyApplied();
      }
    });
  }

  Future<void> _waitForLocalSnapshot<T>(
    Future<void> commit,
    Stream<T> matchingSnapshots,
  ) async {
    final local = Completer<void>();
    final subscription = matchingSnapshots
        .take(1)
        .listen(
          (_) => local.complete(),
          onError: local.completeError,
          cancelOnError: true,
        );
    try {
      await Future.any([commit, local.future]);
    } finally {
      await subscription.cancel();
    }
  }

  Future<void> _deleteOrphanedItems(String watchlistId) async {
    final items = _items(watchlistId).limit(400);
    while (true) {
      final page = await items.get(const GetOptions(source: Source.server));
      if (page.docs.isEmpty) return;
      final batch = _firestore.batch();
      for (final item in page.docs) {
        batch.delete(item.reference);
      }
      await batch.commit();
    }
  }

  Future<void> putItem(String watchlistId, WatchlistItem item) =>
      firestoreCommand(() => _items(watchlistId).doc(item.ref.key).set(item));

  Future<void> removeItem(String watchlistId, MediaRef ref) =>
      firestoreCommand(() => _items(watchlistId).doc(ref.key).delete());
}

Watchlist _readWatchlist(String id, Map<String, dynamic> data) => Watchlist(
  id: id,
  name: data['name'] as String,
  createdAt: (data['createdAt'] as Timestamp).toDate(),
);

Map<String, Object?> _writeWatchlist(Watchlist watchlist) => {
  'name': watchlist.name,
  'createdAt': Timestamp.fromDate(watchlist.createdAt),
};

WatchlistItem _readItem(String id, Map<String, dynamic> data) => WatchlistItem(
  ref: MediaRef.parse(id),
  title: data['title'] as String,
  posterPath: data['posterPath'] as String?,
  addedAt: (data['addedAt'] as Timestamp).toDate(),
);

Map<String, Object?> _writeItem(WatchlistItem item) => {
  'type': item.ref.type.name,
  'tmdbId': item.ref.tmdbId,
  'title': item.title,
  'posterPath': ?item.posterPath,
  'addedAt': Timestamp.fromDate(item.addedAt),
};
