import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'firebase_providers.dart';
import 'firestore_operation.dart';

part 'firestore_session.g.dart';

/// Lokaler Firestore-Zustand beim Ende einer Sitzung.
abstract interface class FirestoreSession {
  /// Wartet, bis der Server alle ausstehenden Schreibvorgänge bestätigt hat.
  Future<void> waitForPendingWrites();

  /// Beendet die Instanz (inklusive aller Listener) und leert den
  /// Offline-Cache. Der nächste Zugriff nutzt eine frische Instanz.
  Future<void> clearLocalCache();
}

@Riverpod(keepAlive: true)
FirestoreSession firestoreSession(Ref ref) => _FirestoreSession(ref);

final class _FirestoreSession implements FirestoreSession {
  _FirestoreSession(this._ref);

  final Ref _ref;

  FirebaseFirestore get _firestore => _ref.read(firestoreProvider);

  @override
  Future<void> waitForPendingWrites() =>
      firestoreCommand(() => _firestore.waitForPendingWrites());

  @override
  Future<void> clearLocalCache() => firestoreCommand(() async {
    final firestore = _firestore;
    await firestore.terminate();
    try {
      await firestore.clearPersistence();
    } finally {
      // Settings (Persistenz, Cache-Größe) für die neue Instanz erneut setzen.
      _ref.invalidate(firestoreProvider);
    }
  });
}
