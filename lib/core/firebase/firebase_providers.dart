import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'firebase_providers.g.dart';

/// Größe des Firestore-Offline-Caches. Großzügig, damit die Bibliothek
/// vollständig offline verfügbar bleibt.
const firestoreCacheSizeBytes = 200 * 1024 * 1024;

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

/// Angemeldeter Nutzer; `null` = abgemeldet.
@Riverpod(keepAlive: true)
Stream<User?> authState(Ref ref) =>
    ref.watch(firebaseAuthProvider).authStateChanges();

/// UID des angemeldeten Nutzers oder `null`.
///
/// **Mandantenregel:** Jeder nutzerbezogene Provider hängt hiervon ab. Ändert
/// sich die UID, werden alle abhängigen Provider neu aufgebaut
/// (docs/architecture/06-security-and-multi-tenancy.md).
@Riverpod(keepAlive: true)
String? currentUid(Ref ref) {
  final auth = ref.watch(authStateProvider);
  return auth.isLoading ? null : auth.asData?.value?.uid;
}
