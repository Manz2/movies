import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/media_ref.dart';
import '../../../core/domain/title.dart';
import '../../../core/error/app_logger.dart';
import '../../../core/firebase/messaging_token_service.dart';
import '../../../core/network/tmdb_client.dart';
import '../../alerts/application/alert_providers.dart';
import '../../alerts/domain/alert.dart';
import '../../watchlists/application/watchlist_providers.dart';

part 'title_providers.g.dart';

Duration? _noRetry(int retryCount, Object error) => null;

/// Lädt alle Detaildaten eines Titels über [TmdbClient.fetchTitleDetails] mit
/// genau einem TMDB-Request.
///
/// Retries übernimmt bereits der `RetryInterceptor` von [TmdbClient]; ein
/// zusätzliches Riverpod-Retry würde Fehlerzustände verzögern und Anfragen
/// vervielfachen.
@Riverpod(retry: _noRetry)
Future<TitleDetails> titleDetails(Ref ref, MediaRef media) async {
  final client = await ref.watch(tmdbClientProvider.future);
  return client.fetchTitleDetails(media);
}

/// Liest das aktuelle Geräte-FCM-Token ohne Berechtigungsdialog.
///
/// Fehler werden geloggt und als `null` zurückgegeben, damit die Detailseite
/// auch ohne verfügbares Messaging-Token nutzbar bleibt.
@riverpod
class CurrentMessagingToken extends _$CurrentMessagingToken {
  @override
  Future<String?> build() async {
    final service = ref.watch(messagingTokenServiceProvider);
    final logger = ref.watch(appLoggerProvider);
    try {
      return await service.getToken();
    } on Object catch (error, stackTrace) {
      logger.warning(
        'Geräte-FCM-Token konnte nicht gelesen werden',
        error,
        stackTrace,
      );
      return null;
    }
  }

  /// Übernimmt ein nach Berechtigungsanfrage erhaltenes Token direkt im State.
  void recordToken(String token) {
    state = AsyncData(token);
  }
}

/// Liefert den gespeicherten [Alert] für [media] aus dem UID-gebundenen
/// [alertsProvider] oder `null`.
@riverpod
Alert? titleAlert(Ref ref, MediaRef media) {
  final alerts = ref.watch(alertsProvider).value;
  if (alerts == null) return null;
  for (final alert in alerts) {
    if (alert.ref == media) return alert;
  }
  return null;
}

/// Ob für [media] auf diesem Gerät aktuell ein Verfügbarkeits-Alert aktiv ist.
@riverpod
bool isTitleAlertActive(Ref ref, MediaRef media) {
  final alert = ref.watch(titleAlertProvider(media));
  if (alert == null) return false;
  final token = ref.watch(currentMessagingTokenProvider).value;
  if (token == null) return false;
  return alert.tokens.contains(token);
}

/// Ob [media] auf mindestens einer Watchlist des Kontos steht.
@riverpod
bool isTitleOnWatchlist(Ref ref, MediaRef media) {
  final lists = ref.watch(watchlistsProvider).value;
  if (lists == null) return false;
  for (final list in lists) {
    final items = ref.watch(watchlistItemsProvider(list.id)).value;
    if (items != null && items.any((item) => item.ref == media)) return true;
  }
  return false;
}
