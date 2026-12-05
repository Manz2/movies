import 'package:cloud_firestore/cloud_firestore.dart';

/// Pfade der Nutzerdaten (docs/architecture/03-data-model.md#firestore-schema).
abstract final class FirestorePaths {
  static String user(String uid) => 'users/$uid';
  static String library(String uid) => 'users/$uid/library';
  static String watchlists(String uid) => 'users/$uid/watchlists';
  static String watchlistItems(String uid, String watchlistId) =>
      'users/$uid/watchlists/$watchlistId/items';
  static String alerts(String uid) => 'users/$uid/alerts';
}

/// Liest ein Dokument (ID + Daten) in ein Domain-Modell.
typedef FromFirestore<T> = T Function(String id, Map<String, dynamic> data);

/// Schreibt ein Domain-Modell als Firestore-Map.
typedef ToFirestore<T> = Map<String, Object?> Function(T value);

/// Typisierte Collection: Maps bleiben in `data/`, nach außen gehen nur
/// Domain-Modelle. Fehlende Dokumentdaten führen zu einer [StateError] –
/// Snapshots mit `exists == false` vorher prüfen.
CollectionReference<T> typedCollection<T>(
  FirebaseFirestore firestore,
  String path, {
  required FromFirestore<T> fromFirestore,
  required ToFirestore<T> toFirestore,
}) {
  return firestore
      .collection(path)
      .withConverter<T>(
        fromFirestore: (snapshot, _) =>
            fromFirestore(snapshot.id, _requireData(snapshot)),
        toFirestore: (value, _) => toFirestore(value),
      );
}

/// Typisiertes Einzeldokument (z. B. `users/{uid}`).
DocumentReference<T> typedDocument<T>(
  FirebaseFirestore firestore,
  String path, {
  required FromFirestore<T> fromFirestore,
  required ToFirestore<T> toFirestore,
}) {
  return firestore
      .doc(path)
      .withConverter<T>(
        fromFirestore: (snapshot, _) =>
            fromFirestore(snapshot.id, _requireData(snapshot)),
        toFirestore: (value, _) => toFirestore(value),
      );
}

Map<String, dynamic> _requireData(
  DocumentSnapshot<Map<String, dynamic>> snapshot,
) {
  final data = snapshot.data();
  if (data == null) {
    throw StateError('Dokument ${snapshot.reference.path} existiert nicht.');
  }
  return data;
}

/// Liest einen Firestore-`Timestamp` als [DateTime] (oder `null`).
DateTime? readTimestamp(Object? value) => switch (value) {
  final Timestamp timestamp => timestamp.toDate(),
  _ => null,
};
