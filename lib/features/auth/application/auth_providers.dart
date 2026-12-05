import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/firebase_auth_repository.dart';
import '../domain/auth_user.dart';

export '../data/firebase_auth_repository.dart' show authRepositoryProvider;

part 'auth_providers.g.dart';

/// `null` steht für eine abgemeldete Sitzung.
@Riverpod(keepAlive: true)
Stream<AuthUser?> authState(Ref ref) =>
    ref.watch(authRepositoryProvider).userChanges();

/// `true`, während Abmelden oder Account-Löschung den lokalen Cache leeren.
@Riverpod(keepAlive: true)
class SessionClosing extends _$SessionClosing {
  @override
  bool build() => false;

  void set({required bool closing}) => state = closing;
}

/// Nutzerbezogene Provider hängen für die Mandantentrennung von der UID ab.
/// Beim Schließen der Sitzung ist sie `null`, damit alle Listener enden.
@Riverpod(keepAlive: true)
String? currentUid(Ref ref) {
  if (ref.watch(sessionClosingProvider)) return null;
  final auth = ref.watch(authStateProvider);
  return auth.isLoading ? null : auth.asData?.value?.uid;
}
