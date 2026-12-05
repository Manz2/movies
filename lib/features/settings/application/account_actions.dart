import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/error/app_logger.dart';
import '../../../core/error/failure.dart';
import '../../../core/firebase/firestore_session.dart';
import '../../../core/firebase/messaging_token_service.dart';
import '../../alerts/application/alert_providers.dart';
import '../../auth/application/auth_providers.dart';

part 'account_actions.g.dart';

enum SignOutStatus {
  signedOut,

  /// Der Server hat nicht alles bestätigt; die Sitzung läuft weiter.
  unsynced,
  failed,
}

typedef SignOutResult = ({SignOutStatus status, Failure? failure});

/// Wartezeit auf den Server vor dem Abmelden.
@Riverpod(keepAlive: true)
Duration signOutSyncTimeout(Ref ref) => const Duration(seconds: 10);

/// Abmelden und Account-Löschung. `true`, solange einer der Abläufe läuft.
///
/// Ein laufender Ablauf hält den Provider am Leben, weil der Router den
/// Settings-Screen beim Ende der Sitzung entfernt.
@riverpod
class AccountActions extends _$AccountActions {
  @override
  bool build() => false;

  /// Vollständiger Logout (docs/architecture/06-security-and-multi-tenancy.md):
  /// Geräte-Token aus allen Alerts entfernen, Listener schließen, Offline-Cache
  /// leeren, abmelden. Die Crashlytics-User-ID folgt `currentUidProvider`.
  ///
  /// Bestätigt der Server das nicht rechtzeitig, bleibt die Sitzung bestehen
  /// ([SignOutStatus.unsynced]). Mit [force] wird ohne Abgleich abgemeldet;
  /// ausstehende Änderungen gehen dann verloren.
  Future<SignOutResult> signOut({bool force = false}) async {
    if (state || ref.read(currentUidProvider) == null) {
      return (status: SignOutStatus.failed, failure: null);
    }
    final link = ref.keepAlive();
    state = true;
    final logger = ref.read(appLoggerProvider);
    try {
      if (!force) {
        try {
          await _detachDevice().timeout(ref.read(signOutSyncTimeoutProvider));
        } on Object catch (error, stackTrace) {
          logger.warning(
            'Abgleich vor dem Abmelden fehlgeschlagen',
            error,
            stackTrace,
          );
          return (status: SignOutStatus.unsynced, failure: null);
        }
      }
      final closing = ref.read(sessionClosingProvider.notifier);
      closing.set(closing: true);
      try {
        // Die nutzerbezogenen Provider beenden zuerst ihre Listener.
        await Future<void>.delayed(Duration.zero);
        await _clearLocalCache(logger);
        await ref.read(authRepositoryProvider).signOut();
        await _waitUntilSignedOut(logger);
      } finally {
        closing.set(closing: false);
      }
      return (status: SignOutStatus.signedOut, failure: null);
    } on Failure catch (failure) {
      logger.warning('Abmelden fehlgeschlagen: $failure');
      return (status: SignOutStatus.failed, failure: failure);
    } finally {
      state = false;
      link.close();
    }
  }

  /// Meldet erneut an und löscht das Konto. Die Serverdaten entfernt der
  /// Auth-Trigger `onUserDeleted`. Liefert `null` bei Erfolg.
  Future<Failure?> deleteAccount(String password) async {
    final uid = ref.read(currentUidProvider);
    if (state || uid == null) return null;
    final link = ref.keepAlive();
    state = true;
    final logger = ref.read(appLoggerProvider);
    final auth = ref.read(authRepositoryProvider);
    try {
      await auth.reauthenticate(uid: uid, password: password);
      final closing = ref.read(sessionClosingProvider.notifier);
      closing.set(closing: true);
      try {
        await Future<void>.delayed(Duration.zero);
        await auth.deleteAccount(uid);
        await _clearLocalCache(logger);
        await _waitUntilSignedOut(logger);
      } finally {
        closing.set(closing: false);
      }
      return null;
    } on Failure catch (failure) {
      logger.warning('Account-Löschung fehlgeschlagen: $failure');
      return failure;
    } finally {
      state = false;
      link.close();
    }
  }

  Future<void> _detachDevice() async {
    final alerts = ref.read(alertRepositoryProvider)!;
    final session = ref.read(firestoreSessionProvider);
    final token = await ref.read(messagingTokenServiceProvider).getToken();
    // Zuerst die offenen Änderungen, damit offline angelegte Alerts mitzählen.
    await session.waitForPendingWrites();
    if (token != null) await alerts.removeTokenEverywhere(token);
  }

  /// Ein nicht geleerter Cache blockiert das Abmelden nicht: Die Rules
  /// schützen die Serverdaten, und andere Konten lesen andere Pfade.
  Future<void> _clearLocalCache(AppLogger logger) async {
    try {
      await ref.read(firestoreSessionProvider).clearLocalCache();
    } on Failure catch (failure, stackTrace) {
      logger.error('Offline-Cache nicht geleert', failure, stackTrace);
    }
  }

  /// Gibt `currentUidProvider` erst frei, wenn der Auth-Stream die Abmeldung
  /// gemeldet hat, damit keine Listener der alten UID neu starten.
  Future<void> _waitUntilSignedOut(AppLogger logger) async {
    final signedOut = Completer<void>();
    final subscription = ref.listen(authStateProvider, (_, next) {
      if (next.hasValue && next.value == null && !signedOut.isCompleted) {
        signedOut.complete();
      }
    }, fireImmediately: true);
    try {
      await signedOut.future.timeout(const Duration(seconds: 5));
    } on TimeoutException {
      logger.warning('Auth-Stream meldet die Abmeldung nicht');
    } finally {
      subscription.close();
    }
  }
}
