import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/core/settings/device_settings.dart';
import 'package:movies/features/auth/application/auth_providers.dart';
import 'package:movies/features/auth/domain/auth_repository.dart';
import 'package:movies/features/auth/presentation/auth_error_message.dart';
import 'package:movies/features/auth/presentation/auth_form_screen.dart';
import 'package:movies/features/auth/presentation/verify_email_screen.dart';
import 'package:movies/l10n/app_localizations.dart';
import 'package:movies/l10n/app_localizations_de.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repository extends Mock implements AuthRepository {}

class _Prefs extends Mock implements SharedPreferencesWithCache {}

void _noop() {}

void main() {
  const email = 'test@example.invalid';
  const password = 'a test password';
  final l10n = AppLocalizationsDe();
  late _Repository repository;
  late _Prefs prefs;

  setUp(() {
    repository = _Repository();
    prefs = _Prefs();
  });

  Future<void> start(WidgetTester tester, Widget screen) => tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(repository),
        sharedPreferencesProvider.overrideWithValue(prefs),
        currentUidProvider.overrideWithValue('uid'),
      ],
      child: MaterialApp(
        locale: const Locale('de'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: screen,
      ),
    ),
  );

  testWidgets('login validates and displays a localized credential error', (
    tester,
  ) async {
    final result = Completer<void>();
    when(() => repository.signIn(email: email, password: password))
        .thenAnswer((_) => result.future);
    await start(
      tester,
      const LoginScreen(onRegister: _noop, onResetPassword: _noop),
    );
    await tester.tap(find.text(l10n.authLogin));
    await tester.pump();
    expect(find.text(l10n.authEmailRequired), findsOneWidget);
    expect(find.text(l10n.authPasswordRequired), findsOneWidget);

    await tester.enterText(find.byType(EditableText).at(0), ' $email ');
    await tester.enterText(find.byType(EditableText).at(1), password);
    await tester.tap(find.text(l10n.authLogin));
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    result.completeError(const Failure.auth('invalid-credential'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.authErrorCredentials), findsOneWidget);
    verify(() => repository.signIn(email: email, password: password)).called(1);
  });

  testWidgets('registration displays a localized weak password error', (
    tester,
  ) async {
    when(() => repository.register(email: email, password: password))
        .thenThrow(const Failure.auth('weak-password'));
    await start(tester, const RegistrationScreen());
    await tester.enterText(find.byType(EditableText).at(0), email);
    await tester.enterText(find.byType(EditableText).at(1), password);
    await tester.tap(find.text(l10n.authRegister));
    await tester.pumpAndSettle();
    expect(find.text(l10n.authErrorWeakPassword), findsOneWidget);
    verifyNever(() => repository.sendVerificationEmail(any()));
  });

  testWidgets('password reset only asks for email and confirms submission', (
    tester,
  ) async {
    when(() => repository.resetPassword(email)).thenAnswer((_) async {});
    await start(tester, const PasswordResetScreen());
    expect(find.byType(EditableText), findsOneWidget);
    await tester.enterText(find.byType(EditableText), email);
    await tester.tap(find.text(l10n.authReset));
    await tester.pumpAndSettle();
    expect(find.text(l10n.authResetSent), findsOneWidget);
    verify(() => repository.resetPassword(email)).called(1);
  });

  testWidgets(
    'verification can resend, reload and display localized feedback',
    (tester) async {
      when(() => prefs.getStringList(DeviceSettingsKeys.authRegisteredUids))
          .thenReturn(['uid']);
      when(() => repository.sendVerificationEmail('uid'))
          .thenAnswer((_) async {});
      when(() => repository.reloadUser('uid')).thenAnswer((_) async => false);
      await start(tester, const VerifyEmailScreen(onContinue: _noop));
      expect(find.text(l10n.authVerifyLater), findsNothing);
      await tester.tap(find.text(l10n.authVerifyResend));
      await tester.pumpAndSettle();
      expect(find.text(l10n.authVerificationSent), findsOneWidget);
      await tester.tap(find.text(l10n.authVerifyConfirmed));
      await tester.pumpAndSettle();
      expect(find.text(l10n.authStillUnverified), findsOneWidget);
      verify(() => repository.sendVerificationEmail('uid')).called(1);
      verify(() => repository.reloadUser('uid')).called(1);
    },
  );

  final messages = {
    'invalid-credential': l10n.authErrorCredentials,
    'invalid-login-credentials': l10n.authErrorCredentials,
    'wrong-password': l10n.authErrorCredentials,
    'user-not-found': l10n.authErrorCredentials,
    'invalid-email-credential': l10n.authErrorCredentials,
    'invalid-email': l10n.authErrorInvalidEmail,
    'email-already-in-use': l10n.authErrorEmailInUse,
    'credential-already-in-use': l10n.authErrorEmailInUse,
    'weak-password': l10n.authErrorWeakPassword,
    'password-does-not-meet-requirements': l10n.authErrorWeakPassword,
    'too-many-requests': l10n.authErrorTooManyRequests,
    'quota-exceeded': l10n.authErrorTooManyRequests,
    'network-request-failed': l10n.errorNetwork,
    'user-disabled': l10n.authErrorUserDisabled,
    'requires-recent-login': l10n.authErrorSession,
    'user-token-expired': l10n.authErrorSession,
    'invalid-user-token': l10n.authErrorSession,
    'user-mismatch': l10n.authErrorSession,
    'operation-not-allowed': l10n.authErrorOperationNotAllowed,
    'unknown-code': l10n.errorAuth,
  };

  for (final entry in messages.entries) {
    test('localizes ${entry.key}', () {
      expect(authErrorMessage(l10n, Failure.auth(entry.key)), entry.value);
    });
  }

  test('localizes network failures', () {
    expect(authErrorMessage(l10n, const Failure.network()), l10n.errorNetwork);
  });
}
