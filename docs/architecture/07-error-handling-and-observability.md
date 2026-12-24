# 07 – Fehlerbehandlung & Observability

> **Status:** umgesetzt (Stand 2026-12-06). Offen: Die Symbolisierung eines Test-Crashs aus dem Release-Build (dSYM-Upload) ist nicht geprüft.

## Fehlertypen
`Failure` ist eine `sealed class` in `core/error/`:

| Variante | Bedeutung | Typische UI-Reaktion |
|---|---|---|
| `NetworkFailure` | keine Verbindung, Timeout | Hinweis „offline“, Retry-Button |
| `TmdbFailure(statusCode)` | TMDB-Fehler (inkl. 404, 429 nach Retries) | Abschnitt mit Fehlerzustand |
| `NotFoundFailure` | Titel/Watchlist existiert nicht | leerer Zustand |
| `PermissionFailure` | Firestore `permission-denied` | Logout erzwingen / Hinweis |
| `AuthFailure(code)` | `FirebaseAuthException` | lokalisierte Meldung je Code |
| `AiFailure(reason)` (umgesetzt: `quotaExceeded`, `unavailable`) | KI-Suche: Tageslimit erreicht oder Dienst nicht erreichbar, siehe [11 – KI-Suche](11-ai-search.md#fehlerbehandlung) | Hinweis im KI-Bereich, normale Leere-Ansicht |
| `UnexpectedFailure(error, stack)` | alles andere | generische Meldung, wird an Crashlytics gemeldet |

Regeln:
- `Failure` ist eine `freezed`-Union und implementiert `Exception`; Repositories/Clients **werfen** sie, Provider liefern sie als `AsyncError`.
- Mapping: `failureFromDio` (`core/network/dio_failure.dart`) und `failureFromFirebase` (`core/firebase/firebase_failure.dart`). HTTP-Fehler von TMDB → `TmdbFailure(statusCode)`; Timeouts/Verbindungsfehler → `NetworkFailure`; Firestore `permission-denied`/`unauthenticated` → `PermissionFailure`, `not-found` → `NotFoundFailure`, `unavailable`/`deadline-exceeded` → `NetworkFailure`; `FirebaseAuthException` → `AuthFailure(code)` (außer `network-request-failed` → `NetworkFailure`).
- Repositories übersetzen technische Exceptions (Dio, Firebase) in `Failure`. Höhere Schichten fangen keine Paket-Exceptions.
- Das Auth-Repository verwendet die Firebase-Abbildung sowohl für Commands als auch für den Sitzungsstream. Die Auth-Screens bilden Fehlercodes wie `invalid-credential`, `email-already-in-use`, `weak-password`, `too-many-requests` und `user-disabled` auf ARB-Texte ab. Netzwerkfehler haben einen eigenen Text. Für unbekannte Auth-Codes gibt es einen allgemeinen Auth-Text. Die Bestätigungsseite zeigt einen fehlgeschlagenen Erstversand an und bietet einen erneuten Versand an.
- Bei einem fehlgeschlagenen Schreibzugriff auf die Geräte-Settings behält die App den Bestätigungsstatus für die laufende Sitzung im Speicher und loggt eine Warnung ohne UID.
- Firestore-Commands und Snapshot-Streams verwenden `firestoreCommand` und `firestoreStream`. Firebase-Fehler gehen durch `failureFromFirebase`. Fehler beim Dekodieren eines Snapshots werden mit Stacktrace als `UnexpectedFailure` weitergegeben.
- Die App loggt fehlgeschlagene Versuche des Nutzer-Prefs-Imports über `AppLogger` ohne UID, Watchlist-ID oder Einstellungswerte. Der Abschluss wird erst nach erfolgreicher Firestore-Transaktion lokal gespeichert.
- Hintergrundarbeit ohne UI (`StaleSummaryRefresher`, Einrichtung der Push-Anzeige) loggt Fehler als Warnung und läuft nicht in die Oberfläche.
- Abmelden und Account-Löschung liefern ihr Ergebnis an den Settings-Screen; ein nicht geleerter Offline-Cache wird als `error` gemeldet.
- Provider liefern `AsyncValue`; Widgets behandeln `loading`, `error`, `data` explizit (`switch` auf `AsyncValue`).
- **Kein `catch (_) {}`.** Ein Fehler wird entweder als `Failure` an die UI gereicht oder bewusst über den `AppLogger` geloggt – nie stillschweigend verworfen.
- Nutzersichtbare Texte kommen aus den ARB-Dateien, nicht aus Exception-Messages.

## Logging
`AppLogger` (Interface, `appLoggerProvider`) in `core/error/app_logger.dart`:
- **Debug:** Ausgabe in die Konsole (`logger`-Paket).
- **Release:** `info`/`warning` als Crashlytics-Breadcrumbs (`log`), `error` als nicht-fataler Fehler (`recordError`).
- Keine personenbezogenen Daten (E-Mail, Tokens) in Logs.

## Crashlytics
- In `bootstrap.dart`: `FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError` und `PlatformDispatcher.instance.onError` → `recordError(fatal: true)`.
- iOS: dSYM-Upload im Build (Codemagic), damit Stacktraces symbolisiert sind.
- `uid` als Crashlytics-User-ID beim Login setzen, beim Logout zurücksetzen (`crashlyticsUserSyncProvider`, von `App` beobachtet).
- In Debug-Builds ist die Sammlung deaktiviert (`setCrashlyticsCollectionEnabled(!kDebugMode)`), damit Entwicklungsfehler die Prod-Auswertung nicht verfälschen. Zum gezielten Testen einen Release-Build verwenden.

## Cloud Functions
Strukturierte Logs über `firebase-functions/logger` (FCM-Tokens nur maskiert bzw. gekürzt, niemals im Klartext; TMDB-Fehler und Netzwerkfehler ohne URL/API-Key). Fehler pro Titel, FCM-Batch oder Firestore-Schreibvorgang brechen den Lauf nicht ab; bei vorübergehendem FCM-Fehler bleibt der Alert erhalten. Am Ende jedes Laufs loggt `checkAvailability` eine strukturierte Zusammenfassung (`uniqueTitlesChecked`, `alertsChecked`, `sentPushes`, `removedInvalidTokens`, `deletedAlerts`, `cleanedEmptyAlerts`, `errors`).

## Verbrauch beobachten (KI und TMDB)
Nur für den Betreiber, in der App nirgends sichtbar ([ADR-0030](../adr/0030-verbrauch-von-ki-und-tmdb-beobachten.md)):
- **KI-Anfragen:** Die Function `aiSearch` zählt jeden Aufruf in `users/{uid}/aiUsage/{JJJJ-MM-TT}` (Tageslimit) und schreibt je Erfolg `aiSearch: ok` mit Dauer in Cloud Logging. Die Tagessumme über alle Nutzer ergibt eine Collection-Group-Abfrage auf `aiUsage` oder eine logbasierte Metrik auf `aiSearch: ok`.
- **TMDB-Anfragen:** `RequestCountInterceptor` (hinter dem HTTP-Cache, vor dem Retry) zählt echte Netzwerkanfragen je Gerät und Tag in `TmdbRequestStats`. Alle 25 Anfragen und bei jedem 429 schreibt der `AppLogger` eine Zeile („TMDB-Anfragen heute: n, davon mit Limit (429): m“), die als Crashlytics-Breadcrumb an Abstürzen und Fehlern hängt. Suchbegriffe, Pfade und Nutzerdaten werden nicht erfasst.

