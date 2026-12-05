// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'movies';

  @override
  String get loading => 'Lädt …';

  @override
  String get placeholderHomeTitle => 'Neue App im Aufbau';

  @override
  String get placeholderHomeBody =>
      'Bibliothek, Suche und Watchlists werden gerade neu gebaut.';

  @override
  String get placeholderLoginTitle => 'Anmeldung';

  @override
  String get placeholderLoginBody => 'Die Anmeldung wird gerade neu gebaut.';

  @override
  String get errorNetwork => 'Keine Verbindung. Bitte später erneut versuchen.';

  @override
  String get errorTmdb => 'Die Filmdaten konnten nicht geladen werden.';

  @override
  String get errorNotFound => 'Nicht gefunden.';

  @override
  String get errorPermission => 'Keine Berechtigung. Bitte erneut anmelden.';

  @override
  String get errorAuth => 'Anmeldung fehlgeschlagen.';

  @override
  String get errorUnexpected => 'Etwas ist schiefgelaufen.';
}
