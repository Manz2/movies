import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/error/app_logger.dart';
import '../features/auth/application/auth_providers.dart';

part 'crashlytics_user.g.dart';

/// Hält die Crashlytics-User-ID synchron zur UID (Login setzt, Logout leert).
/// Wird von der App einmal beobachtet.
@Riverpod(keepAlive: true)
void crashlyticsUserSync(Ref ref) {
  final crashlytics = FirebaseCrashlytics.instance;
  ref.listen<String?>(currentUidProvider, (_, uid) {
    unawaited(
      crashlytics.setUserIdentifier(uid ?? '').catchError((Object error) {
        ref
            .read(appLoggerProvider)
            .warning('Crashlytics-User-ID nicht gesetzt', error);
      }),
    );
  }, fireImmediately: true);
}
