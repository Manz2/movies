import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'auth_providers.dart';
import 'email_verification.dart';

part 'auth_actions.g.dart';

enum AuthFormKind { login, registration, passwordReset }

/// Login and registration both change the Firebase session. Keep their guard
/// alive when either form leaves the navigation stack.
@Riverpod(keepAlive: true)
class AuthSessionSubmission extends _$AuthSessionSubmission {
  @override
  bool build() => false;

  Future<void> _run(Future<void> Function() submit) async {
    if (state) return;
    state = true;
    try {
      await submit();
    } finally {
      if (ref.mounted) state = false;
    }
  }
}

@riverpod
class AuthFormActions extends _$AuthFormActions {
  @override
  FutureOr<bool> build(AuthFormKind kind) => false;

  Future<void> submit({required String email, required String password}) async {
    if (state.isLoading) return;
    if (kind == AuthFormKind.passwordReset) {
      await _submit(email: email, password: password);
    } else {
      await ref
          .read(authSessionSubmissionProvider.notifier)
          ._run(() => _submit(email: email, password: password));
    }
  }

  Future<void> _submit({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await (switch (kind) {
        AuthFormKind.login =>
          ref
              .read(authRepositoryProvider)
              .signIn(email: email, password: password),
        AuthFormKind.registration =>
          ref
              .read(registrationProvider.notifier)
              .register(email: email, password: password),
        AuthFormKind.passwordReset =>
          ref.read(authRepositoryProvider).resetPassword(email),
      });
      return true;
    });
    if (ref.mounted) state = result;
  }
}

enum VerificationFeedback { sent, stillUnverified }

@riverpod
class VerificationActions extends _$VerificationActions {
  @override
  FutureOr<VerificationFeedback?> build(String uid) => null;

  Future<void> resend() => _run(() async {
    await ref.read(authRepositoryProvider).sendVerificationEmail(uid);
    return VerificationFeedback.sent;
  });

  Future<void> reload() => _run(() async {
    final verified = await ref.read(authRepositoryProvider).reloadUser(uid);
    return verified ? null : VerificationFeedback.stillUnverified;
  });

  Future<void> signOut() => _run(() async {
    await ref.read(authRepositoryProvider).signOut();
    return null;
  });

  Future<void> _run(Future<VerificationFeedback?> Function() action) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(action);
    if (ref.mounted) state = result;
  }
}
