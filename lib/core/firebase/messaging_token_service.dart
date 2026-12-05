import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../error/failure.dart';
import 'firebase_failure.dart';

part 'messaging_token_service.g.dart';

/// Schlanke, testbare Schnittstelle für das Geräte-FCM-Token und die
/// Benachrichtigungsberechtigung.
///
/// Wird von Title-Details (Alert-Toggle), Alerts/Push und Settings (Logout)
/// gemeinsam genutzt.
abstract interface class MessagingTokenService {
  /// Liefert das aktuelle Geräte-FCM-Token oder `null`, wenn keine Berechtigung
  /// vorliegt oder kein gültiges Token abgerufen werden kann.
  ///
  /// Mit [requestPermission] = `true` wird zuvor die Systemberechtigung
  /// angefragt (z. B. beim Aktivieren eines Alerts).
  Future<String?> getToken({bool requestPermission = false});
}

/// Firebase-Messaging-Implementierung von [MessagingTokenService].
class FirebaseMessagingTokenService implements MessagingTokenService {
  FirebaseMessagingTokenService(this._messaging);

  final FirebaseMessaging _messaging;

  static final _whitespace = RegExp(r'\s');

  @override
  Future<String?> getToken({bool requestPermission = false}) async {
    try {
      if (requestPermission) {
        final settings = await _messaging.requestPermission();
        final allowed =
            settings.authorizationStatus == AuthorizationStatus.authorized ||
            settings.authorizationStatus == AuthorizationStatus.provisional;
        if (!allowed) return null;
      }
      // `register()` liefert statt des Tokens eine Firebase-Installation-ID.
      // Alerts und `checkAvailability` arbeiten mit FCM-Tokens.
      // ignore: deprecated_member_use
      final raw = await _messaging.getToken();
      final token = raw?.trim();
      if (token == null || token.isEmpty || _whitespace.hasMatch(token)) {
        return null;
      }
      return token;
    } on FirebaseException catch (error) {
      throw failureFromFirebase(error);
    } on Object catch (error, stackTrace) {
      throw Failure.unexpected(error, stackTrace);
    }
  }
}

@Riverpod(keepAlive: true)
MessagingTokenService messagingTokenService(Ref ref) =>
    FirebaseMessagingTokenService(FirebaseMessaging.instance);
