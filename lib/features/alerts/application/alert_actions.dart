import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/error/app_logger.dart';
import '../../../core/error/failure.dart';
import '../../auth/application/auth_providers.dart';
import 'alert_providers.dart';

part 'alert_actions.g.dart';

/// Asynchroner Schreibfehler aus der Offline-Queue.
typedef AlertCommandError = ({Failure failure, int id});

/// Schreibaktionen über alle Alerts des angemeldeten Kontos.
///
/// Der State ist der letzte Schreibfehler. Er wird beim Abmelden oder
/// UID-Wechsel verworfen.
@riverpod
class AlertActions extends _$AlertActions {
  var _nextEventId = 0;

  @override
  AlertCommandError? build() {
    ref.watch(currentUidProvider);
    return null;
  }

  /// Löscht alle Alerts, die der lokale Stand kennt, über die Offline-Queue,
  /// ohne auf den Server zu warten.
  ///
  /// [expectedUid] ist das Konto, für das die Aktion bestätigt wurde. Liefert
  /// `false`, wenn nichts eingereiht wurde.
  bool deleteAll({required String expectedUid}) {
    final uid = ref.read(currentUidProvider);
    final repository = ref.read(alertRepositoryProvider);
    final alerts = ref.read(alertsProvider).value;
    if (uid != expectedUid ||
        repository == null ||
        alerts == null ||
        alerts.isEmpty) {
      return false;
    }
    state = null;
    unawaited(
      _trackWrite(
        expectedUid,
        () => repository.deleteAll([for (final alert in alerts) alert.ref]),
      ),
    );
    return true;
  }

  Future<void> _trackWrite(
    String uid,
    Future<void> Function() operation,
  ) async {
    final logger = ref.read(appLoggerProvider);
    try {
      await operation();
    } on Failure catch (failure, stackTrace) {
      logger.warning('Alerts löschen fehlgeschlagen', failure, stackTrace);
      if (!ref.mounted || ref.read(currentUidProvider) != uid) return;
      state = (failure: failure, id: ++_nextEventId);
    }
  }
}
