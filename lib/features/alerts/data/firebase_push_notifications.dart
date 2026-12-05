import 'dart:async';
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/error/app_logger.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/push_notifications.dart';

part 'firebase_push_notifications.g.dart';

/// Muss zu `default_notification_channel_id` im Android-Manifest passen.
const _androidChannelId = 'default_channel';
const _androidIcon = '@mipmap/launcher_icon';

@Riverpod(keepAlive: true)
PushNotifications pushNotifications(Ref ref) => FirebasePushNotifications(
  FirebaseMessaging.instance,
  FlutterLocalNotificationsPlugin(),
  channelName: lookupAppLocalizations(const Locale('de')).pushChannelName,
  logger: ref.watch(appLoggerProvider),
);

/// FCM-Anbindung. iOS zeigt Nachrichten im Vordergrund selbst an; Android
/// braucht dafür `flutter_local_notifications`.
final class FirebasePushNotifications implements PushNotifications {
  FirebasePushNotifications(
    this._messaging,
    this._local, {
    required this.channelName,
    required this._logger,
  });

  final FirebaseMessaging _messaging;
  final FlutterLocalNotificationsPlugin _local;
  final String channelName;
  final AppLogger _logger;

  bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;

  @override
  Stream<Map<String, Object?>> taps() {
    final controller = StreamController<Map<String, Object?>>();
    final subscriptions = <StreamSubscription<RemoteMessage>>[];

    Future<void> start() async {
      subscriptions.add(
        FirebaseMessaging.onMessageOpenedApp.listen(
          (message) => controller.add(message.data),
        ),
      );
      await _guard(() async {
        final initial = await _messaging.getInitialMessage();
        if (initial != null && !controller.isClosed) {
          controller.add(initial.data);
        }
      });
      if (_isAndroid) {
        await _guard(() => _initAndroid(controller, subscriptions));
      } else {
        await _guard(
          () => _messaging.setForegroundNotificationPresentationOptions(
            alert: true,
            badge: true,
            sound: true,
          ),
        );
      }
    }

    controller
      ..onListen = (() => unawaited(start()))
      ..onCancel = () async {
        for (final subscription in subscriptions) {
          await subscription.cancel();
        }
      };
    return controller.stream;
  }

  Future<void> _initAndroid(
    StreamController<Map<String, Object?>> controller,
    List<StreamSubscription<RemoteMessage>> subscriptions,
  ) async {
    void tap(String? payload) {
      final data = _decodePayload(payload);
      if (data != null && !controller.isClosed) controller.add(data);
    }

    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_androidIcon),
      ),
      onDidReceiveNotificationResponse: (response) => tap(response.payload),
    );
    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          AndroidNotificationChannel(
            _androidChannelId,
            channelName,
            importance: Importance.high,
          ),
        );
    final launch = await _local.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      tap(launch?.notificationResponse?.payload);
    }
    subscriptions.add(
      FirebaseMessaging.onMessage.listen(
        (message) => unawaited(_guard(() => _show(message))),
      ),
    );
  }

  Future<void> _show(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    await _local.show(
      id: message.messageId.hashCode & 0x7fffffff,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannelId,
          channelName,
          icon: _androidIcon,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }

  Map<String, Object?>? _decodePayload(String? payload) {
    if (payload == null) return null;
    try {
      final decoded = jsonDecode(payload);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException catch (error, stackTrace) {
      _logger.warning('Push-Payload ist kein JSON', error, stackTrace);
      return null;
    }
  }

  Future<void> _guard(Future<void> Function() step) async {
    try {
      await step();
    } on Object catch (error, stackTrace) {
      _logger.warning(
        'Push-Einrichtung teilweise fehlgeschlagen',
        error,
        stackTrace,
      );
    }
  }
}
