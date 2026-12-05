import 'auth_user.dart';

abstract interface class AuthRepository {
  Stream<AuthUser?> userChanges();

  Future<void> signIn({required String email, required String password});

  Future<String> register({required String email, required String password});

  Future<void> resetPassword(String email);

  Future<void> sendVerificationEmail(String uid);

  Future<bool> reloadUser(String uid);

  Future<void> reauthenticate({required String uid, required String password});

  Future<void> signOut();

  /// Löscht das Konto [uid]; verlangt eine frische [reauthenticate].
  Future<void> deleteAccount(String uid);
}
