import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/error/app_logger.dart';
import '../core/firebase/crashlytics_user.dart';
import '../core/settings/device_settings.dart';
import '../features/settings/application/legacy_user_prefs_migration.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';
import 'theme.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(crashlyticsUserSyncProvider);
    ref.listen(legacyUserPrefsMigrationProvider, (_, next) {
      if (next.hasError) {
        ref
            .read(appLoggerProvider)
            .warning('Übernahme der Alt-Prefs fehlgeschlagen');
      }
    });
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(
      deviceSettingsProvider.select((settings) => settings.themeMode),
    );

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: const Locale('de'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    );
  }
}
