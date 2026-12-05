import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/firebase_auth_repository.dart';
import '../domain/auth_user.dart';

export '../data/firebase_auth_repository.dart' show authRepositoryProvider;

part 'auth_providers.g.dart';

/// `null` steht für eine abgemeldete Sitzung.
@Riverpod(keepAlive: true)
Stream<AuthUser?> authState(Ref ref) =>
    ref.watch(authRepositoryProvider).userChanges();

/// Nutzerbezogene Provider hängen für die Mandantentrennung von der UID ab.
@Riverpod(keepAlive: true)
String? currentUid(Ref ref) {
  final auth = ref.watch(authStateProvider);
  return auth.isLoading ? null : auth.asData?.value?.uid;
}
