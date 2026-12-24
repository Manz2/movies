import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/media_ref.dart';
import '../../../core/domain/title.dart';
import '../../../core/error/app_logger.dart';
import '../../../core/error/failure.dart';
import '../../../core/firebase/messaging_token_service.dart';
import '../../../core/time/clock_provider.dart';
import '../../alerts/application/alert_providers.dart';
import '../../alerts/domain/alert.dart';
import '../../auth/application/auth_providers.dart';
import '../../library/application/library_providers.dart';
import '../../library/domain/library_entry.dart';
import '../../watchlists/application/watchlist_providers.dart';
import '../../watchlists/domain/watchlist.dart';
import '../domain/summary_reconciliation.dart';
import 'title_providers.dart';

part 'title_actions.freezed.dart';
part 'title_actions.g.dart';

/// Asynchroner Schreibfehler auf der Detailseite.
@freezed
abstract class TitleCommandError with _$TitleCommandError {
  const factory TitleCommandError({required Failure failure, required int id}) =
      _TitleCommandError;
}

/// Fachliche Rückmeldungen der Detailseiten-Aktionen für die Presentation.
enum TitleActionFeedbackKind {
  addedToLibrary,
  addedToWatchlist,
  alertEnabled,
  alertDisabled,
  alertPermissionDenied,
}

/// Schritt beim Aktivieren eines Alerts, für die Fortschrittsanzeige.
enum AlertEnableStep {
  /// Die iOS-Berechtigung und das Geräte-Token werden angefragt.
  permission,

  /// Der Titel wird für dieses Gerät gespeichert.
  storing,
}

@freezed
abstract class TitleActionFeedback with _$TitleActionFeedback {
  const factory TitleActionFeedback({
    required TitleActionFeedbackKind kind,
    required int id,
  }) = _TitleActionFeedback;
}

@freezed
abstract class TitleActionsState with _$TitleActionsState {
  const factory TitleActionsState({
    TitleCommandError? lastError,
    TitleActionFeedback? lastFeedback,
    @Default(false) bool isTogglingAlert,
    AlertEnableStep? alertStep,
    @Default(<MediaRef, double>{}) Map<MediaRef, double> pendingRatings,
  }) = _TitleActionsState;
}

/// Schreibaktionen der Detailseite ohne `BuildContext`.
///
/// Alle Schreibvorgänge sind strikt UID-gebunden (`currentUidProvider`) und
/// blockieren nicht auf ausstehende Server-Bestätigungen (ADR-0016).
/// So lange bleibt die Fortschrittsanzeige beim Aktivieren eines Alerts
/// mindestens sichtbar, damit man sie lesen kann. In Tests überschreibbar.
@Riverpod(keepAlive: true)
Duration alertStepMinimumDuration(Ref ref) =>
    const Duration(milliseconds: 1800);

@riverpod
class TitleActions extends _$TitleActions {
  var _nextEventId = 0;
  final Map<MediaRef, TitleSummary> _reconciledSummaries = {};

  @override
  TitleActionsState build() {
    ref.watch(currentUidProvider);
    _reconciledSummaries.clear();
    return const TitleActionsState();
  }

  /// Lädt die TMDB-Detaildaten für [media] erneut.
  void retryDetails(MediaRef media) {
    ref.invalidate(titleDetailsProvider(media));
  }

  /// Fügt [media] mit [summary] der Bibliothek hinzu (offline-fähig).
  void addToLibrary(
    MediaRef media,
    TitleSummary summary, {
    double privateRating = 0,
  }) {
    final uid = ref.read(currentUidProvider);
    final repository = ref.read(libraryRepositoryProvider);
    if (uid == null || repository == null) return;

    final now = ref.read(clockProvider).now();
    final entry = LibraryEntry(
      ref: media,
      privateRating: privateRating.clamp(0.0, 5.0),
      addedAt: now,
      updatedAt: now,
      summary: summary,
    );
    _emitFeedback(TitleActionFeedbackKind.addedToLibrary);
    unawaited(_trackWrite(uid, () => repository.put(entry)));
  }

  /// Nimmt [addToLibrary] zurück, solange das Rückgängig-Angebot gilt.
  void undoAddToLibrary(MediaRef media) {
    final uid = ref.read(currentUidProvider);
    final repository = ref.read(libraryRepositoryProvider);
    if (uid == null || repository == null) return;
    unawaited(_trackWrite(uid, () => repository.delete(media)));
  }

  /// Speichert das private Rating (`0.0..5.0`) für [media] (offline-fähig).
  void setPrivateRating(MediaRef media, double rating) {
    final uid = ref.read(currentUidProvider);
    final repository = ref.read(libraryRepositoryProvider);
    if (uid == null || repository == null) return;

    final clamped = rating.clamp(0.0, 5.0);
    state = state.copyWith(
      pendingRatings: {...state.pendingRatings, media: clamped},
    );
    unawaited(
      _trackWrite(
        uid,
        () => repository.rate(media, clamped),
        rollbackRatingRef: media,
      ),
    );
  }

  /// Gleicht den gespeicherten [TitleSummary] mit [freshSummary] ab und
  /// schreibt bei inhaltlicher Abweichung oder fehlendem/veraltetem
  /// `tmdbFetchedAt` den aktualisierten [LibraryEntry] unter Beibehaltung von
  /// `privateRating` und `addedAt` über `LibraryRepository.put` zurück.
  bool reconcileSummaryIfNeeded({
    required LibraryEntry stored,
    required TitleSummary freshSummary,
  }) {
    final uid = ref.read(currentUidProvider);
    final repository = ref.read(libraryRepositoryProvider);
    if (uid == null || repository == null) return false;

    final previousFresh = _reconciledSummaries[stored.ref];
    if (previousFresh == freshSummary) return false;

    final now = ref.read(clockProvider).now();
    final updated = reconcileLibraryEntrySummary(
      stored: stored,
      freshSummary: freshSummary,
      now: now,
    );
    if (updated == null) return false;

    _reconciledSummaries[stored.ref] = freshSummary;
    unawaited(_trackWrite(uid, () => repository.put(updated)));
    return true;
  }

  /// Fügt [media] einer bestehenden Watchlist hinzu (offline-fähig).
  void addToWatchlist(
    String watchlistId, {
    required MediaRef media,
    required String title,
    String? posterPath,
  }) {
    final uid = ref.read(currentUidProvider);
    final repository = ref.read(watchlistRepositoryProvider);
    if (uid == null || repository == null) return;

    final now = ref.read(clockProvider).now();
    final item = WatchlistItem(
      ref: media,
      title: title,
      posterPath: posterPath,
      addedAt: now,
    );
    _emitFeedback(TitleActionFeedbackKind.addedToWatchlist);
    unawaited(_trackWrite(uid, () => repository.putItem(watchlistId, item)));
  }

  /// Nimmt [addToWatchlist] zurück, solange das Rückgängig-Angebot gilt.
  void removeFromWatchlist(String watchlistId, MediaRef media) {
    final uid = ref.read(currentUidProvider);
    final repository = ref.read(watchlistRepositoryProvider);
    if (uid == null || repository == null) return;
    unawaited(
      _trackWrite(uid, () => repository.removeItem(watchlistId, media)),
    );
  }

  /// Legt eine Watchlist mit [media] an, auch bei ausstehender Serverantwort.
  void createWatchlistAndAddTitle(
    String rawName, {
    required MediaRef media,
    required String title,
    String? posterPath,
  }) {
    final name = rawName.trim();
    final uid = ref.read(currentUidProvider);
    final repository = ref.read(watchlistRepositoryProvider);
    if (name.isEmpty || uid == null || repository == null) return;

    final item = WatchlistItem(
      ref: media,
      title: title,
      posterPath: posterPath,
      addedAt: ref.read(clockProvider).now(),
    );
    _emitFeedback(TitleActionFeedbackKind.addedToWatchlist);
    unawaited(_trackWrite(uid, () => repository.createWithItem(name, item)));
  }

  /// Aktiviert oder deaktiviert den Verfügbarkeits-Alert für [media] auf diesem
  /// Gerät.
  ///
  /// Beim Aktivieren wird die Benachrichtigungsberechtigung angefragt und das
  /// Geräte-Token per `put` (neuer Alert) bzw. `addToken` (bestehender Alert)
  /// gespeichert. Beim Deaktivieren wird das Token per `removeToken` entfernt
  /// oder der Alert per `delete` gelöscht, wenn keine Tokens mehr übrig sind.
  Future<void> toggleAlert({
    required MediaRef media,
    required String title,
  }) async {
    if (state.isTogglingAlert) return;

    final uid = ref.read(currentUidProvider);
    final alertRepository = ref.read(alertRepositoryProvider);
    if (uid == null || alertRepository == null) return;

    final tokenService = ref.read(messagingTokenServiceProvider);
    final logger = ref.read(appLoggerProvider);
    state = state.copyWith(isTogglingAlert: true);
    final startedAt = ref.read(clockProvider).now();

    try {
      final currentToken = await _readTokenSilently(tokenService, logger);
      if (!ref.mounted || ref.read(currentUidProvider) != uid) return;

      final existingAlert = _findAlert(media);
      final isActive =
          existingAlert != null &&
          currentToken != null &&
          existingAlert.tokens.contains(currentToken);

      if (isActive) {
        final remaining = existingAlert.tokens
            .where((token) => token != currentToken)
            .toList();
        if (remaining.isEmpty) {
          unawaited(_trackWrite(uid, () => alertRepository.delete(media)));
        } else {
          unawaited(
            _trackWrite(
              uid,
              () => alertRepository.removeToken(media, currentToken),
            ),
          );
        }
        _emitFeedback(TitleActionFeedbackKind.alertDisabled);
        return;
      }

      state = state.copyWith(alertStep: AlertEnableStep.permission);
      final token = await tokenService.getToken(requestPermission: true);
      if (!ref.mounted || ref.read(currentUidProvider) != uid) return;

      if (token == null) {
        _emitFeedback(TitleActionFeedbackKind.alertPermissionDenied);
        return;
      }

      state = state.copyWith(alertStep: AlertEnableStep.storing);
      ref.read(currentMessagingTokenProvider.notifier).recordToken(token);
      final latestAlert = _findAlert(media);
      if (latestAlert == null) {
        final now = ref.read(clockProvider).now();
        final alert = Alert(
          ref: media,
          title: title,
          tokens: [token],
          createdAt: now,
        );
        unawaited(_trackWrite(uid, () => alertRepository.put(alert)));
      } else if (!latestAlert.tokens.contains(token)) {
        unawaited(
          _trackWrite(uid, () => alertRepository.addToken(media, token)),
        );
      }
      _emitFeedback(TitleActionFeedbackKind.alertEnabled);
    } on Failure catch (failure) {
      _reportFailure(uid, failure, logger);
    } on Object catch (error, stackTrace) {
      _reportFailure(uid, Failure.unexpected(error, stackTrace), logger);
    } finally {
      // Ging es zu schnell, bleibt die Anzeige trotzdem eine Weile stehen.
      if (ref.mounted && state.alertStep != null) {
        final shown = ref.read(clockProvider).now().difference(startedAt);
        final rest = ref.read(alertStepMinimumDurationProvider) - shown;
        if (rest > Duration.zero) await Future<void>.delayed(rest);
      }
      if (ref.mounted && ref.read(currentUidProvider) == uid) {
        state = state.copyWith(isTogglingAlert: false, alertStep: null);
      }
    }
  }

  Alert? _findAlert(MediaRef media) {
    final alerts = ref.read(alertsProvider).value;
    if (alerts == null) return null;
    for (final alert in alerts) {
      if (alert.ref == media) return alert;
    }
    return null;
  }

  Future<String?> _readTokenSilently(
    MessagingTokenService tokenService,
    AppLogger logger,
  ) async {
    final cached = ref.read(currentMessagingTokenProvider).value;
    if (cached != null) return cached;
    try {
      return await tokenService.getToken();
    } on Object catch (error, stackTrace) {
      logger.warning(
        'Aktuelles Geräte-Token konnte nicht ohne Dialog gelesen werden',
        error,
        stackTrace,
      );
      return null;
    }
  }

  void _emitFeedback(TitleActionFeedbackKind kind) {
    state = state.copyWith(
      lastFeedback: TitleActionFeedback(kind: kind, id: ++_nextEventId),
    );
  }

  Future<void> _trackWrite(
    String uid,
    Future<void> Function() operation, {
    MediaRef? rollbackRatingRef,
  }) async {
    final logger = ref.read(appLoggerProvider);
    try {
      await operation();
    } on Failure catch (failure) {
      _reportFailure(
        uid,
        failure,
        logger,
        rollbackRatingRef: rollbackRatingRef,
      );
    } on Object catch (error, stackTrace) {
      _reportFailure(
        uid,
        Failure.unexpected(error, stackTrace),
        logger,
        rollbackRatingRef: rollbackRatingRef,
      );
    }
  }

  void _reportFailure(
    String uid,
    Failure failure,
    AppLogger logger, {
    MediaRef? rollbackRatingRef,
  }) {
    switch (failure) {
      case UnexpectedFailure(:final error, :final stackTrace):
        logger.error('Titel-Schreibvorgang fehlgeschlagen', error, stackTrace);
      case _:
        logger.warning('Titel-Schreibvorgang fehlgeschlagen: $failure');
    }
    if (!ref.mounted || ref.read(currentUidProvider) != uid) return;

    var nextRatings = state.pendingRatings;
    if (rollbackRatingRef != null &&
        nextRatings.containsKey(rollbackRatingRef)) {
      nextRatings = {...nextRatings}..remove(rollbackRatingRef);
    }
    state = state.copyWith(
      pendingRatings: nextRatings,
      lastError: TitleCommandError(failure: failure, id: ++_nextEventId),
    );
  }
}
