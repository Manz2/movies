import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/error/app_logger.dart';
import '../core/settings/device_settings.dart';
import '../features/settings/application/legacy_user_prefs_migration.dart';
import '../features/title/application/stale_summary_refresher.dart';
import '../l10n/app_localizations.dart';
import 'crashlytics_user.dart';
import 'push_navigation.dart';
import 'router.dart';
import 'theme.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref
      ..watch(crashlyticsUserSyncProvider)
      ..watch(pushNavigationProvider)
      // Nur anstoßen; der Lauf läuft im Hintergrund und loggt selbst.
      ..listen(staleSummaryRefresherProvider, (_, next) {
        if (next.hasError) {
          ref
              .read(appLoggerProvider)
              .warning(
                'Auffrischen der TMDB-Auszüge fehlgeschlagen',
                next.error,
                next.stackTrace,
              );
        }
      });
    ref.listen(legacyUserPrefsMigrationProvider, (_, next) {
      if (next.hasError) {
        ref
            .read(appLoggerProvider)
            .warning(
              'Übernahme der Alt-Prefs fehlgeschlagen',
              next.error,
              next.stackTrace,
            );
      }
    });
    final router = ref.watch(routerProvider);
    final design = ref.watch(
      deviceSettingsProvider.select((settings) => settings.design),
    );

    final fontSize = ref.watch(
      deviceSettingsProvider.select((settings) => settings.fontSize),
    );

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightFor(design),
      darkTheme: AppTheme.darkFor(design),
      themeMode: AppTheme.modeFor(design),
      locale: const Locale('de'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      // Die eigene Schriftgröße skaliert zusätzlich zur Systemeinstellung.
      builder: (context, child) {
        final media = MediaQuery.of(context);
        const base = DeviceSettings.defaultFontSize;
        // Die Symbole der Statusleiste richten sich nach dem Design, nicht
        // nach dem System; Seiten ohne AppBar hätten sonst unlesbare.
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: Theme.of(context).brightness == Brightness.dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: MediaQuery(
            data: fontSize == base
                ? media
                : media.copyWith(
                    textScaler: TextScaler.linear(
                      media.textScaler.scale(base) / base * (fontSize / base),
                    ),
                  ),
            child: child!,
          ),
        );
      },
    );
  }
}
