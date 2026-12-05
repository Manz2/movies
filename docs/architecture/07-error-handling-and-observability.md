# 07 – Fehlerbehandlung & Observability

> **Status:** geplant

## Fehlertypen
`Failure` ist eine `sealed class` in `core/error/`:

| Variante | Bedeutung | Typische UI-Reaktion |
|---|---|---|
| `NetworkFailure` | keine Verbindung, Timeout | Hinweis „offline“, Retry-Button |
| `TmdbFailure(statusCode)` | TMDB-Fehler (inkl. 404, 429 nach Retries) | Abschnitt mit Fehlerzustand |
| `NotFoundFailure` | Titel/Watchlist existiert nicht | leerer Zustand |
| `PermissionFailure` | Firestore `permission-denied` | Logout erzwingen / Hinweis |
| `AuthFailure(code)` | `FirebaseAuthException` | lokalisierte Meldung je Code |
| `UnexpectedFailure(error, stack)` | alles andere | generische Meldung, wird an Crashlytics gemeldet |

Regeln:
- Repositories übersetzen technische Exceptions (Dio, Firebase) in `Failure`. Höhere Schichten fangen keine Paket-Exceptions.
- Provider liefern `AsyncValue`; Widgets behandeln `loading`, `error`, `data` explizit (`switch` auf `AsyncValue`).
- **Kein `catch (_) {}`.** Ein Fehler wird entweder als `Failure` an die UI gereicht oder bewusst über den `AppLogger` geloggt – nie stillschweigend verworfen.
- Nutzersichtbare Texte kommen aus den ARB-Dateien, nicht aus Exception-Messages.

## Logging
`AppLogger` (Provider) in `core/error/`:
- **Debug:** Ausgabe in die Konsole (`logger`-Paket).
- **Release:** `info`/`warning` als Crashlytics-Breadcrumbs (`log`), `error` als nicht-fataler Fehler (`recordError`).
- Keine personenbezogenen Daten (E-Mail, Tokens) in Logs.

## Crashlytics
- In `bootstrap.dart`: `FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError` und `PlatformDispatcher.instance.onError` → `recordError(fatal: true)`.
- iOS: dSYM-Upload im Build (Codemagic), damit Stacktraces symbolisiert sind.
- `uid` als Crashlytics-User-ID beim Login setzen, beim Logout zurücksetzen.
- In Debug-Builds ist die Sammlung deaktiviert (`setCrashlyticsCollectionEnabled(!kDebugMode)`), damit Entwicklungsfehler die Prod-Auswertung nicht verfälschen. Zum gezielten Testen einen Release-Build verwenden.

## Cloud Functions
Strukturierte Logs über `firebase-functions/logger` (keine Tokens im Klartext, nur gekürzt; keine URLs mit API-Key). Fehler pro Titel brechen den Lauf nicht ab. Eine Zusammenfassung am Ende (geprüfte Titel, gesendete Pushes, entfernte Tokens, Fehler) folgt mit dem Umbau in Phase 3.
