import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_logger.g.dart';

/// Zentrales Logging (docs/architecture/07-error-handling-and-observability.md).
///
/// - Debug: Konsole (`logger`).
/// - Release: `info`/`warning` als Crashlytics-Breadcrumbs, `error` als
///   nicht-fataler Fehler.
///
/// Keine personenbezogenen Daten (E-Mail, Tokens) loggen.
abstract interface class AppLogger {
  void info(String message);
  void warning(String message, [Object? error, StackTrace? stackTrace]);
  void error(String message, Object error, [StackTrace? stackTrace]);
}

@Riverpod(keepAlive: true)
AppLogger appLogger(Ref ref) =>
    kDebugMode ? ConsoleAppLogger() : CrashlyticsAppLogger();

/// Ausgabe in die Konsole (Debug-Builds, Tests).
class ConsoleAppLogger implements AppLogger {
  ConsoleAppLogger([Logger? logger]) : _logger = logger ?? Logger();

  final Logger _logger;

  @override
  void info(String message) => _logger.i(message);

  @override
  void warning(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.w(message, error: error, stackTrace: stackTrace);

  @override
  void error(String message, Object error, [StackTrace? stackTrace]) =>
      _logger.e(message, error: error, stackTrace: stackTrace);
}

/// Meldet an Crashlytics (Release-Builds).
class CrashlyticsAppLogger implements AppLogger {
  CrashlyticsAppLogger([FirebaseCrashlytics? crashlytics])
    : _crashlytics = crashlytics ?? FirebaseCrashlytics.instance;

  final FirebaseCrashlytics _crashlytics;

  @override
  void info(String message) => _breadcrumb('I $message');

  @override
  void warning(String message, [Object? error, StackTrace? stackTrace]) =>
      _breadcrumb('W $message${error == null ? '' : ': $error'}');

  @override
  void error(String message, Object error, [StackTrace? stackTrace]) {
    // Fire-and-forget: Logging darf den Aufrufer nicht blockieren oder
    // selbst einen Fehler werfen.
    _crashlytics.recordError(error, stackTrace, reason: message).ignore();
  }

  void _breadcrumb(String message) => _crashlytics.log(message).ignore();
}
