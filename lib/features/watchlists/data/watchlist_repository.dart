import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/domain/media_ref.dart';
import '../../../core/error/failure.dart';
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

  Future<void> rename(String watchlistId, String name) => firestoreCommand(
    () => _watchlists.doc(watchlistId).update({'name': name}),
  );

  /// Deletes the parent first so concurrent item writes cannot outlive cleanup.
  /// The ID can be used to retry cleanup after an interrupted delete.
  Future<void> delete(String watchlistId) => firestoreCommand(() async {
    await _watchlists.doc(watchlistId).delete();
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
  });

  Future<void> putItem(String watchlistId, WatchlistItem item) =>
      firestoreCommand(
        () => _firestore.runTransaction((transaction) async {
          final parent = await transaction.get(_watchlists.doc(watchlistId));
          if (!parent.exists) throw const Failure.notFound();
          transaction.set(_items(watchlistId).doc(item.ref.key), item);
        }),
      );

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
