import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/domain/media_ref.dart';
import '../../../core/firebase/firestore_converter.dart';
import '../../../core/firebase/firestore_operation.dart';
import '../domain/alert.dart';

class AlertRepository {
  AlertRepository(FirebaseFirestore firestore, String uid)
    : _alerts = typedCollection(
        firestore,
        FirestorePaths.alerts(uid),
        fromFirestore: _readAlert,
        toFirestore: _writeAlert,
      ),
      _raw = firestore.collection(FirestorePaths.alerts(uid));

  final CollectionReference<Alert> _alerts;
  final CollectionReference<Map<String, dynamic>> _raw;

  Stream<List<Alert>> watchAll() => firestoreStream(
    () => _alerts.snapshots().map(
      (snapshot) => List.unmodifiable(snapshot.docs.map((doc) => doc.data())),
    ),
  );

  Future<void> put(Alert alert) =>
      firestoreCommand(() => _alerts.doc(alert.ref.key).set(alert));

  Future<void> addToken(MediaRef ref, String token) => firestoreCommand(
    () => _raw.doc(ref.key).update({
      'tokens': FieldValue.arrayUnion([token]),
    }),
  );

  Future<void> removeToken(MediaRef ref, String token) => firestoreCommand(
    () => _raw.doc(ref.key).update({
      'tokens': FieldValue.arrayRemove([token]),
    }),
  );

  Future<void> delete(MediaRef ref) =>
      firestoreCommand(() => _alerts.doc(ref.key).delete());

  /// Löscht die Alerts [refs] in Batches. Alle Batches liegen schon in der
  /// Offline-Queue, wenn der Aufruf zurückkehrt; das Future endet erst mit der
  /// Server-Bestätigung (ADR-0016).
  Future<void> deleteAll(Iterable<MediaRef> refs) => firestoreCommand(() async {
    final pending = refs.toList();
    final commits = <Future<void>>[];
    for (var start = 0; start < pending.length; start += _batchSize) {
      final batch = _raw.firestore.batch();
      for (final ref in pending.skip(start).take(_batchSize)) {
        batch.delete(_raw.doc(ref.key));
      }
      commits.add(batch.commit());
    }
    await Future.wait(commits, eagerError: true);
  });

  /// Entfernt [token] aus allen Alerts des Nutzers (Logout dieses Geräts).
  /// Das Future endet erst mit der Server-Bestätigung. Die Abfrage geht an den
  /// Server und scheitert offline, bevor etwas in die Offline-Queue gelangt.
  Future<void> removeTokenEverywhere(String token) =>
      firestoreCommand(() async {
        final snapshot = await _raw
            .where('tokens', arrayContains: token)
            .get(const GetOptions(source: Source.server));
        for (var start = 0; start < snapshot.docs.length; start += _batchSize) {
          final batch = _raw.firestore.batch();
          for (final doc in snapshot.docs.skip(start).take(_batchSize)) {
            batch.update(doc.reference, {
              'tokens': FieldValue.arrayRemove([token]),
            });
          }
          await batch.commit();
        }
      });

  static const _batchSize = 450;
}

Alert _readAlert(String id, Map<String, dynamic> data) => Alert(
  ref: MediaRef.parse(id),
  title: data['title'] as String,
  tokens: List<String>.from(data['tokens'] as List<Object?>),
  createdAt: (data['createdAt'] as Timestamp).toDate(),
);

Map<String, Object?> _writeAlert(Alert alert) => {
  'type': alert.ref.type.name,
  'tmdbId': alert.ref.tmdbId,
  'title': alert.title,
  'tokens': alert.tokens.toSet().toList(),
  'createdAt': Timestamp.fromDate(alert.createdAt),
};
