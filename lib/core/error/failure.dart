import 'package:freezed_annotation/freezed_annotation.dart';

part 'failure.freezed.dart';

/// Grund eines [AiFailure].
enum AiFailureReason { quotaExceeded, unavailable }

/// Fachlicher Fehler, den Repositories statt Paket-Exceptions werfen.
///
/// Höhere Schichten fangen nur [Failure], nie Dio- oder Firebase-Exceptions.
/// Siehe docs/architecture/07-error-handling-and-observability.md.
@freezed
sealed class Failure with _$Failure implements Exception {
  /// Keine Verbindung, Timeout.
  const factory Failure.network() = NetworkFailure;

  /// TMDB-Fehler (inkl. 404 und 429 nach allen Versuchen).
  const factory Failure.tmdb(int? statusCode) = TmdbFailure;

  /// Titel/Watchlist existiert nicht.
  const factory Failure.notFound() = NotFoundFailure;

  /// Firestore `permission-denied`.
  const factory Failure.permission() = PermissionFailure;

  /// `FirebaseAuthException` mit ihrem Code.
  const factory Failure.auth(String code) = AuthFailure;

  /// KI-Suche: Tageslimit erreicht oder Dienst nicht erreichbar.
  const factory Failure.ai(AiFailureReason reason) = AiFailure;

  /// Alles andere; wird an Crashlytics gemeldet.
  const factory Failure.unexpected(Object error, StackTrace stackTrace) =
      UnexpectedFailure;
}
