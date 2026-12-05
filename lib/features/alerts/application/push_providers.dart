import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/media_ref.dart';
import '../../../core/error/app_logger.dart';
import '../../auth/application/email_verification.dart';
import '../data/firebase_push_notifications.dart';
import '../domain/push_notifications.dart';

export '../data/firebase_push_notifications.dart'
    show pushNotificationsProvider;

part 'push_providers.g.dart';

/// Titel einer angetippten Benachrichtigung, bis die App dorthin navigieren
/// kann. Ohne Anmeldung wird er verworfen.
@Riverpod(keepAlive: true)
class PendingPushTarget extends _$PendingPushTarget {
  @override
  MediaRef? build() {
    final logger = ref.watch(appLoggerProvider);
    final subscription = ref
        .watch(pushNotificationsProvider)
        .taps()
        .listen(
          _open,
          onError: (Object error, StackTrace stackTrace) => logger.warning(
            'Push-Benachrichtigung konnte nicht verarbeitet werden',
            error,
            stackTrace,
          ),
        );
    ref
      ..onDispose(() => unawaited(subscription.cancel()))
      ..listen(authDestinationProvider, (_, next) {
        if (next == AuthDestination.signedOut) state = null;
      });
    return null;
  }

  void _open(Map<String, Object?> data) {
    final target = mediaRefFromPushData(data);
    if (target == null) return;
    if (ref.read(authDestinationProvider) == AuthDestination.signedOut) return;
    state = target;
  }

  /// Liefert das offene Ziel und verwirft es.
  MediaRef? consume() {
    final target = state;
    state = null;
    return target;
  }
}
