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
