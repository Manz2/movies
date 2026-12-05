# 09 – Teststrategie

> **Status:** in Umsetzung – Tests für Functions, RTDB-Rules, `core` und Router/App umgesetzt (Phase 1). Repository-, Provider- und Prefs-Tests für Firestore hinzugefügt (Phase 2b). [ADR-0014](../adr/0014-firestore-fake-fuer-repository-tests.md)

## Testpyramide
| Ebene | Was | Werkzeuge | Ort |
|---|---|---|---|
| Unit | Domain-Logik, Mapper, Filter/Sort, Oscar-Lookup, Refresher-Auswahl, Retry-Logik | `flutter_test`, `mocktail` | `test/<feature>/domain`, `test/core` |
| Repository | Firestore-Repositories, `TmdbClient` | `fake_cloud_firestore`, `http_mock_adapter` | `test/features/<feature>/data`, `test/core/network` |
| Provider | Zusammenspiel der Provider, UID-Wechsel, Nutzer-Prefs-Import | `ProviderContainer` mit Overrides | `test/features/<feature>/application` |
| Widget | Screens mit überschriebenen Providern | `flutter_test`, `ProviderScope(overrides: …)` | `test/<feature>/presentation` |
| Integration | End-to-End-Flows gegen Emulator | `integration_test` | `integration_test/` |
| Rules | Firestore Security Rules | `@firebase/rules-unit-testing` | `functions/test/rules` |
| Functions | `checkAvailability`, `onUserDeleted`, Migration-Mapping | `firebase-functions-test`, Vitest | `functions/test` |

## Konventionen
- **Keine Live-API-Aufrufe in Tests.** TMDB-Antworten liegen als JSON-Fixtures unter `test/fixtures/tmdb/` (`movie_268_details.json`, `tv_1399_details.json` – echte `append_to_response`-Antworten, gekürzt; `movie_minimal_details.json` für fehlende Felder). Laden über `test/helpers/fixtures.dart`.
- `TmdbClient`-Tests nutzen `createTmdbDio` mit `MemCacheStore`, `DioAdapter` (`UrlRequestMatcher`) und einem injizierten `sleep`, damit Retries ohne echte Wartezeit laufen.
- Teststruktur spiegelt `lib/`: `lib/features/library/domain/library_filter.dart` → `test/features/library/domain/library_filter_test.dart`.
- Jeder Bugfix bekommt einen Test, der den Fehler reproduziert.
- Tests sind deterministisch: Zeit über einen `clockProvider` (Paket `clock`) steuerbar.

Functions-Tests mocken `firebase-admin` und `fetch` (kein Emulator, keine Live-Aufrufe); `npm test` prüft vorher die Typen von Code und Tests.

## Pflicht-Testfälle (Auszug)
- Filter/Sort: alle `SortOption`s, Filter sind nicht kumulativ, Zähler basiert auf ungefilterter Liste.
- Mapper: Movie und TV inkl. FSK-Ermittlung (DE), Regie aus `credits` bzw. `aggregate_credits`, Trailer-Auswahl, fehlende Felder.
- `TmdbClient`: 429 → Retry → Erfolg; 3× 429 → `TmdbFailure`.
- Refresher: wählt Einträge > 150 Tage und ohne `tmdbFetchedAt`, max. 20, Parallelität 4.
- Multi-Tenancy: Ohne UID wird Firestore beim Beobachten der Daten-Provider nicht initialisiert. Nach dem direkten Wechsel A → B liefern alle sechs Lese-Provider ausschließlich Daten von B, auch bei gleichen Dokument-IDs.
- Firestore-Mapping: Dokumentfelder, fehlende optionale Felder, ausstehende Server-Zeitstempel sowie Fehlerabbildung bei Streams und Commands.
- Alt-Prefs: Legacy-Schlüssel mit `flutter.`-Präfix, bestehende Zielwerte, kontogebundener Retry nach einem simulierten Netzfehler, Wiederholung nach Abschluss und geräteweite Schriftgröße.
- Rules: fremde UID und unauthentifiziert → abgelehnt, inkl. Subcollections.
- Attribution: Provider-Abschnitt zeigt JustWatch, „Über“ zeigt TMDB-Hinweis.
- Integration: Login → suchen → hinzufügen → in Bibliothek sichtbar → bewerten → löschen → Undo.

## Ausführen
```powershell
flutter test
```
```powershell
firebase emulators:exec --only auth,firestore "flutter test integration_test"
```
```powershell
npm --prefix functions test
```
