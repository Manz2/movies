import '../../../core/domain/media_ref.dart';

/// Antippen von Push-Benachrichtigungen, unabhängig vom Messaging-SDK.
abstract interface class PushNotifications {
  /// Daten-Payloads angetippter Benachrichtigungen.
  ///
  /// Beim Abonnieren wird die Anzeige im Vordergrund eingerichtet; hat eine
  /// Benachrichtigung die App kalt gestartet, kommt deren Payload zuerst.
  Stream<Map<String, Object?>> taps();
}

/// Ziel-Titel aus dem Payload `{ type, id }` von `checkAvailability` oder
/// `null`, wenn der Payload keinen gültigen Titel benennt.
MediaRef? mediaRefFromPushData(Map<String, Object?> data) {
  final type = data['type'];
  final id = data['id'];
  if (type is! String || id is! String) return null;
  return MediaRef.tryFromParts(type, id);
}
