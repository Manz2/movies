import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/error/app_logger.dart';
import '../../../core/error/failure.dart';
import '../../../core/settings/device_settings.dart';
import 'auth_providers.dart';

part 'email_verification.g.dart';

typedef VerificationHistoryState = ({
  Set<String> registered,
  Set<String> prompted,
});

@Riverpod(keepAlive: true)
class VerificationHistory extends _$VerificationHistory {
  @override
  VerificationHistoryState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return (
      registered: Set.unmodifiable(
        prefs.getStringList(DeviceSettingsKeys.authRegisteredUids) ?? [],
      ),
      prompted: Set.unmodifiable(
        prefs.getStringList(DeviceSettingsKeys.authPromptedUids) ?? [],
      ),
    );
  }

  Future<void> recordRegistration(String uid) async {
    final registered = {...state.registered, uid};
    state = (
      registered: Set.unmodifiable(registered),
      prompted: state.prompted,
    );
    await _save(DeviceSettingsKeys.authRegisteredUids, registered);
  }

  Future<void> recordPrompt(String uid) async {
    if (state.prompted.contains(uid) || state.registered.contains(uid)) return;
    final prompted = {...state.prompted, uid};
    state = (
      registered: state.registered,
      prompted: Set.unmodifiable(prompted),
    );
    await _save(DeviceSettingsKeys.authPromptedUids, prompted);
  }

  Future<void> _save(String key, Set<String> uids) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final logger = ref.read(appLoggerProvider);
    try {
      await prefs.setStringList(key, uids.toList());
    } on Object {
      logger.warning(
        'Bestätigungsstatus konnte lokal nicht gespeichert werden',
      );
    }
  }
}

typedef RegistrationState = ({bool busy, String? uid, Failure? emailFailure});

@Riverpod(keepAlive: true)
class Registration extends _$Registration {
  @override
  RegistrationState build() => (busy: false, uid: null, emailFailure: null);

  Future<void> register({
    required String email,
    required String password,
  }) async {
    if (state.busy) return;
    final repository = ref.read(authRepositoryProvider);
    final history = ref.read(verificationHistoryProvider.notifier);
    state = (busy: true, uid: null, emailFailure: null);
    String? uid;
    Failure? emailFailure;
    try {
      uid = await repository.register(email: email, password: password);
      if (!ref.mounted) return;
      await history.recordRegistration(uid);
      try {
        await repository.sendVerificationEmail(uid);
      } on Failure catch (failure) {
        emailFailure = failure;
      }
    } finally {
      if (ref.mounted) {
        state = (busy: false, uid: uid, emailFailure: emailFailure);
      }
    }
  }
}

/// Gleicht den gecachten `emailVerified`-Wert einmal pro Sitzung und UID mit
/// dem Server ab. Das SDK aktualisiert ihn nicht von selbst: Wurde die Adresse
/// auf einem anderen Gerät bestätigt, bliebe sonst die Nachfrage bestehen.
/// Schlägt der Abgleich fehl (z. B. offline), gilt der gecachte Stand.
@Riverpod(keepAlive: true)
Future<void> verificationRefresh(Ref ref, String uid) async {
  final repository = ref.read(authRepositoryProvider);
  final logger = ref.read(appLoggerProvider);
  try {
    await repository.reloadUser(uid).timeout(const Duration(seconds: 8));
  } on Object {
    logger.warning('Bestätigungsstatus konnte nicht abgeglichen werden');
  }
}

enum AuthDestination {
  loading,
  signedOut,
  registering,
  verifyRequired,
  verifyOptional,
  verifyPrompted,
  home,
}

@Riverpod(keepAlive: true)
AuthDestination authDestination(Ref ref) {
  final auth = ref.watch(authStateProvider);
  if (auth.isLoading && !auth.hasValue) return AuthDestination.loading;
  final user = auth.asData?.value;
  if (user == null) return AuthDestination.signedOut;
  if (user.emailVerified) return AuthDestination.home;
  if (ref.watch(registrationProvider).busy) {
    return AuthDestination.registering;
  }
  // Erst nach dem Serverabgleich entscheiden, ob die Nachfrage nötig ist.
  if (ref.watch(verificationRefreshProvider(user.uid)).isLoading) {
    return AuthDestination.loading;
  }
  final history = ref.watch(verificationHistoryProvider);
  if (history.registered.contains(user.uid)) {
    return AuthDestination.verifyRequired;
  }
  if (history.prompted.contains(user.uid)) {
    return AuthDestination.verifyPrompted;
  }
  return AuthDestination.verifyOptional;
}
