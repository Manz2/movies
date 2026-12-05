import 'dart:async';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/config/app_config.dart';
import 'core/settings/device_settings.dart';
import 'firebase_options.dart';

/// Startet die App: Konfiguration prüfen, Firebase, App Check, Crashlytics,
/// Geräte-Einstellungen laden, `ProviderScope`.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Vor Android 15 nötig, damit der Inhalt hinter die Navigationsleiste reicht.
  unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
  assert(
    AppConfig.tmdbApiKey.isNotEmpty,
    'TMDB_API_KEY fehlt: mit --dart-define-from-file=env/app.json starten.',
  );

  await _initFirebase();
  await _initCrashlytics();
  await _activateAppCheck();
  final prefs = await createSharedPreferences();

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const App(),
    ),
  );
}

Future<void> _initFirebase() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on FirebaseException catch (error) {
    // Nach einem Hot Restart existiert die native Default-App bereits.
    if (error.code != 'duplicate-app') rethrow;
  }
}

/// In Debug-Builds aus, damit Entwicklungsfehler die Prod-Auswertung nicht
/// verfälschen (docs/architecture/07-error-handling-and-observability.md).
Future<void> _initCrashlytics() async {
  final crashlytics = FirebaseCrashlytics.instance;
  await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
  if (kDebugMode) return;

  FlutterError.onError = crashlytics.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(crashlytics.recordError(error, stack, fatal: true));
    return true;
  };
}

/// Debug-Builds nutzen den Debug-Provider; dessen Token muss in der
/// Firebase-Konsole registriert sein (docs/architecture/08-environments-config-ci.md).
/// Release: Play Integrity bzw. App Attest – so in der Konsole registriert.
/// App Attest braucht das Entitlement in `ios/Runner/Runner.entitlements`.
Future<void> _activateAppCheck() {
  const debugToken = AppConfig.appCheckDebugToken;
  final token = debugToken.isEmpty ? null : debugToken;
  return FirebaseAppCheck.instance.activate(
    providerAndroid: kDebugMode
        ? AndroidDebugProvider(debugToken: token)
        : const AndroidPlayIntegrityProvider(),
    providerApple: kDebugMode
        ? AppleDebugProvider(debugToken: token)
        : const AppleAppAttestProvider(),
  );
}
