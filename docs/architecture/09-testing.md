# 09 – Teststrategie

> **Status:** in Umsetzung – Phase 2a ergänzt Firestore-Rules-Tests, ein getestetes RTDB-Mapping und Emulator-Tests für Migration und Account-Löschung. Die App- und RTDB-Tests aus Phase 1 bestehen weiter.

## Testpyramide
| Ebene | Was | Werkzeuge | Ort |
|---|---|---|---|
| Unit | Domain-Logik, Mapper, Filter/Sort, Oscar-Lookup, Refresher-Auswahl, Retry-Logik | `flutter_test`, `mocktail` | `test/<feature>/domain`, `test/core` |
| Repository | Firestore-Repositories, `TmdbClient` | `fake_cloud_firestore`, `http_mock_adapter` | `test/<feature>/data` |
| Provider | Zusammenspiel der Provider, UID-Wechsel | `ProviderContainer` mit Overrides | `test/<feature>/application` |
| Widget | Screens mit überschriebenen Providern | `flutter_test`, `ProviderScope(overrides: …)` | `test/<feature>/presentation` |
| Integration | End-to-End-Flows gegen Emulator | `integration_test` | `integration_test/` |
| Rules | Firestore und RTDB Security Rules | `@firebase/rules-unit-testing` | `functions/test/rules` |
| Functions | `checkAvailability`, `onUserDeleted`, Migration-Mapping | `firebase-functions-test`, Vitest | `functions/test` |
| Backend-Integration | RTDB → Firestore, Account-Löschung in beiden Datenbanken | Firebase Admin SDK und beide Datenbank-Emulatoren | `functions/test/emulator` |

## Konventionen
- **Keine Live-API-Aufrufe in Tests.** TMDB-Antworten liegen als JSON-Fixtures unter `test/fixtures/tmdb/` (`movie_268_details.json`, `tv_1399_details.json` – echte `append_to_response`-Antworten, gekürzt; `movie_minimal_details.json` für fehlende Felder). Laden über `test/helpers/fixtures.dart`.
- `TmdbClient`-Tests nutzen `createTmdbDio` mit `MemCacheStore`, `DioAdapter` (`UrlRequestMatcher`) und einem injizierten `sleep`, damit Retries ohne echte Wartezeit laufen.
- Teststruktur spiegelt `lib/`: `lib/features/library/domain/library_filter.dart` → `test/features/library/domain/library_filter_test.dart`.
- Jeder Bugfix bekommt einen Test, der den Fehler reproduziert.
- Tests sind deterministisch: Zeit über einen `clockProvider` (Paket `clock`) steuerbar.

`npm test` prüft zuerst die Typen und führt dann Vitest aus. Die Functions-Unit-Tests mocken `firebase-admin` und für `checkAvailability` auch `fetch`. Die Mapping-Tests arbeiten mit lokalen Testdaten.

## Pflicht-Testfälle (Auszug)
- Filter/Sort: alle `SortOption`s, Filter sind nicht kumulativ, Zähler basiert auf ungefilterter Liste.
- Mapper: Movie und TV inkl. FSK-Ermittlung (DE), Regie aus `credits` bzw. `aggregate_credits`, Trailer-Auswahl, fehlende Felder.
- `TmdbClient`: 429 → Retry → Erfolg; 3× 429 → `TmdbFailure`.
- Refresher: wählt Einträge > 150 Tage und ohne `tmdbFetchedAt`, max. 20, Parallelität 4.
- Multi-Tenancy: UID A → B, `libraryProvider` liefert keine Einträge von A.
- Rules: Zugriff als Eigentümer, fremde UID und anonymer Zugriff, einschließlich Subcollections, sowie Feldvalidierung bei Create und Update.
- Migration: Der [anonymisierte Beispiel-Export](../../functions/test/fixtures/rtdb-anonymized.json) wird im Demo-Projekt in die RTDB geladen. Der Test führt das Script im Dry-Run und wiederholt im Schreibmodus aus und prüft Duplikate, neuere Änderungen, Löschungen und den unveränderten RTDB-Stand. Danach ruft er den Löschhandler direkt mit beiden Emulatordatenbanken auf und prüft die rekursive Löschung einschließlich verwaister Subcollections.
- Attribution: Provider-Abschnitt zeigt JustWatch, „Über“ zeigt TMDB-Hinweis.
- Integration: Login → suchen → hinzufügen → in Bibliothek sichtbar → bewerten → löschen → Undo.

## Ausführen
```powershell
flutter test
```
```powershell
firebase emulators:exec --only auth,firestore --project demo-movies "flutter test integration_test"
```
```powershell
npm --prefix functions test
```
```powershell
npm --prefix functions run test:rules
```

`test:rules` startet RTDB und Firestore für `demo-movies` und führt beide Rules-Suites sowie die Backend-Integration aus. Codemagic nutzt denselben Befehl für `checks` und `ios-testflight`.
