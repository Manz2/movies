import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/core/settings/device_settings.dart';
import 'package:movies/features/auth/application/auth_actions.dart';
import 'package:movies/features/auth/application/auth_providers.dart';
import 'package:movies/features/auth/domain/auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repository extends Mock implements AuthRepository {}

class _Prefs extends Mock implements SharedPreferencesWithCache {}

void main() {
  test(
    'registration is blocked until a failed login releases the guard',
    () async {
      const email = 'test@example.invalid';
      const password = 'a test password';
      final loginResult = Completer<void>();
      final repository = _Repository();
      when(() => repository.signIn(email: email, password: password))
          .thenAnswer((_) => loginResult.future);
      when(() => repository.register(email: email, password: password))
          .thenThrow(const Failure.auth('weak-password'));
      final container = ProviderContainer.test(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          sharedPreferencesProvider.overrideWithValue(_Prefs()),
        ],
      );
      final login = authFormActionsProvider(AuthFormKind.login);
      final registration = authFormActionsProvider(AuthFormKind.registration);
      container.listen(login, (_, _) {});
      container.listen(registration, (_, _) {});

      final pendingLogin = container
          .read(login.notifier)
          .submit(email: email, password: password);
      await container
          .read(registration.notifier)
          .submit(email: email, password: password);
      verifyNever(() => repository.register(email: email, password: password));

      loginResult.completeError(const Failure.auth('invalid-credential'));
      await pendingLogin;
      await container
          .read(registration.notifier)
          .submit(email: email, password: password);
      verify(() => repository.register(email: email, password: password))
          .called(1);
    },
  );
}
