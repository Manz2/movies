import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'firebase_providers.g.dart';

/// Größe des Firestore-Offline-Caches. Großzügig, damit die Bibliothek
/// vollständig offline verfügbar bleibt. `cloud_firestore` erlaubt höchstens
/// 100 MB (oder unbegrenzt); größere Werte scheitern im Debug-Build an einem
/// Assert in `Settings`.
const firestoreCacheSizeBytes = 100 * 1024 * 1024;

@Riverpod(keepAlive: true)
FirebaseAuth firebaseAuth(Ref ref) => FirebaseAuth.instance;

/// Firestore mit Offline-Persistenz. Die Settings müssen vor dem ersten
/// Zugriff gesetzt werden; deshalb nur über diesen Provider zugreifen.
@Riverpod(keepAlive: true)
FirebaseFirestore firestore(Ref ref) {
  final firestore = FirebaseFirestore.instance;
  firestore.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: firestoreCacheSizeBytes,
  );
  return firestore;
}
