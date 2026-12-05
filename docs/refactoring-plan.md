# Refactoring-Plan „movies“

> **Status:** Phase 3 läuft, Phase 4 ist so weit umgesetzt, wie es vor dem Release geht. App-Fundament, Firestore-Backend und erste Prod-Migration sind umgesetzt. Die RTDB ist für Client-Schreibzugriffe gesperrt, und der vollständige Abgleich mit Firestore war erfolgreich. `main` startet nur die neue App ([ADR-0011](adr/0011-neue-app-ersetzt-alt-app-ab-phase-1.md)). **Die Release-Sperre für `main` in `codemagic.yaml` ist entfernt.** Offen sind der Prod-Deploy der Push-Function, die Gerätetests, das erste Release, die Konsolen-Schritte, Codemagic-Prüfungen und die Performance-Baseline aus Phase 0. Der UI-Abgleich mit der Alt-App ist umgesetzt, die Prüfung auf einem Gerät steht aus.
> Dieses Dokument ist die verbindliche Quelle für den Fortschritt des Refactorings.
> Jede Session hakt hier ab, was erledigt ist, und trägt Abweichungen unter [Entscheidungen & Abweichungen](#entscheidungen--abweichungen) ein.
> Die **Zielarchitektur** ist nicht hier, sondern unter [`docs/architecture/`](architecture/README.md) beschrieben; Begründungen stehen in den [ADRs](adr/README.md).

## Kontext

Die Flutter-App (~6.500 Zeilen in `lib/src/`) ist über die Zeit gewachsen:
- Controller kennen `BuildContext`.
- Jede Seite baut sich eigene `DbCombinator`/`TmdbService`-Instanzen.
- Es gibt keine DI und keine aussagekräftigen Tests.
- Code ist 4–5× dupliziert (`getProviders`/`getTrailers`/`getRecommendations`/`getNumberOfOscars` in Home-, Movie-, Search-, Watchlist-Controller und `PushNotificationService`).

Trotz lokalem Speicher ist die App langsam. Ziel ist ein kompletter Neuaufbau mit sauberer, testbarer Architektur und spürbar besserer Performance. Nichts Bestehendes muss bleiben.

Grundentscheidungen: **Riverpod 3** ([ADR-0001](adr/0001-riverpod-als-state-management.md)), **Firestore statt Realtime Database** ([ADR-0002](adr/0002-firestore-statt-realtime-database.md)), **Neuaufbau in Phasen** (die App bleibt zwischen den Phasen lauffähig, alter Code wird am Ende gelöscht).

## Befund (Ausgangslage)

### Warum die App langsam ist
1. **Voller Firebase-Download bei jedem Start.** `HomeView.initState` ruft `_loadMovies()` und `_syncMovies()` parallel auf. `DbCombinator.syncMovies` lädt `users/{uid}/movies` komplett (inkl. aller Schauspieler-Arrays), macht `jsonDecode(jsonEncode(...))` pro Eintrag und schreibt danach alles neu in JsonStore (`deleteLike` + nicht-awaitete `setItem`-Schleife → Race Conditions).
2. **JsonStore als „Datenbank“.** Jeder Film ist ein JSON-Blob; `getMovie(id)` lädt alle Filme und sucht linear (`lib/src/db_service_local.dart:49`). Wird bei jedem Tap in Suche, Watchlist und Notification aufgerufen.
3. **Detailseite blockiert mit Lade-Dialog.** Vor der Navigation laufen bis zu 9 serielle HTTP-Calls (Details, Credits, FSK, nochmals Credits für Regie, Provider, Videos, ggf. Videos en-US, Empfehlungen) plus Oscar-Query. Kein Caching, kein wiederverwendeter HTTP-Client.
4. **Oscar-Abfrage** `FilmId LIKE '%tt…%'` → Full-Table-Scan auf 3,3-MB-SQLite ohne Index (`lib/src/oscar_service.dart:53`).
5. **Filter-Logik** liest bei jedem Filtern `SharedPreferences` und überschreibt `model.movies` mit der gefilterten Liste (Filter wirken kumulativ, Zähler in der AppBar falsch). Suche verliert die Sortierung.
6. **Bilder** immer in `w500`, auch für 60-px-Thumbnails.
7. **Rebuilds:** ganze Seiten per `setState`; Schriftgröße wird in jeder View erneut aus Prefs geladen.

### Weitere kritische Befunde
- **Sicherheit:** `database.rules.json` erlaubt `.read`/`.write` für alle → jeder kann alle Nutzerdaten lesen, ändern und löschen.
- **Bugs:** `Movie.fromJson` setzt `id: json['id'] ?? 0` (int in String); Dummy-Film mit `"title"`/`"description"` als Fallback; `setWatchlist` erzeugt neue IDs; `logout` nicht awaited; `globalAppContext` als globaler Navigator-Hack; zwei fast identische Detail-Views; Interface mit 12× `UnimplementedError`; Duplikate in der DB möglich.
- **Cloud Function** `checkAvailability` liest täglich den gesamten `users`-Baum und ruft TMDB pro Token × Film seriell auf.
- **TMDB-Compliance:** Daten werden unbegrenzt gespeichert (ToS: max. 6 Monate); JustWatch-Attribution für Provider-Daten fehlt.
- **Betrieb:** nur ein Firebase-Projekt (bewusst beibehalten, siehe [ADR-0009](adr/0009-nur-prod-umgebung.md)), Crashlytics-Gradle-Plugin ohne Dart-Paket, kein Passwort-Reset, keine E-Mail-Verifizierung, CI ohne Analyse/Tests.

## Phasen

Jede Phase läuft in einer eigenen Session und auf einem eigenen Branch (`refactor/phase-<n>-<kurzname>`). Eine Phase gilt erst als erledigt, wenn ihre Checkliste abgehakt, die Doku aktualisiert und die zugehörige Verifikation durchgeführt ist.

### Phase 0 – Sicherheits-Hotfix & Baseline
- [x] `database.rules.json` auf `auth.uid === $uid` beschränken und deployen (Cloud Function nutzt Admin-SDK und ist nicht betroffen). Separater Commit. Rules-Tests: `npm --prefix functions run test:rules` (12 Fälle). Live geprüft: anonymer Lesezugriff auf Prod liefert „Permission denied“.
- [ ] Performance-Baseline messen (Profile-Build, DevTools): Kaltstart → erste Liste, Tap → Detailseite sichtbar, Filter anwenden. Messvorgehen und Tabelle stehen in [`perf-baseline.md`](perf-baseline.md); **Werte fehlen noch** (benötigt Testgerät). Seit Phase 1 startet `main` die Alt-App nicht mehr → mit einem Build vom Tag `legacy-1.2.0` messen.

### Phase 0.5 – Konfiguration, Repo & CI
Siehe [Umgebung, Konfiguration & CI](architecture/08-environments-config-ci.md). Es gibt **nur Prod** (`movies-1430c`), keine Dev-Umgebung ([ADR-0009](adr/0009-nur-prod-umgebung.md)).
- [x] Firebase Emulator Suite (Auth, Firestore, RTDB, Functions) in `firebase.json` – nur für automatisierte Tests, nicht als Entwicklungsumgebung. `test:rules` nutzt den RTDB- und den Firestore-Emulator für Regel- und Backend-Integrationstests.
- [x] Konfiguration über `--dart-define-from-file=env/app.json` (gitignored, Vorlage `env/example.json`); `lib/src/secrets.dart` und base64-Restore in Codemagic entfernen.
- [x] Firestore-Datenbank in `movies-1430c` in `europe-west3` (bzw. `eur3`) anlegen – **nicht mehr änderbar**. Existierte bereits in `europe-west3`.
- [x] Repo-Hygiene: `Placeholder.docx`, `oscars/build/`, `.idx/` entfernen und ignorieren; `flutter_launcher_icons` nach `dev_dependencies`; `custom_lint` + `riverpod_lint`.
- [x] Codemagic-Workflow `checks` (bei jedem Push/PR): `flutter analyze`, `flutter test`, Functions `npm ci && npm run lint && npm run build && npm test`. iOS-Release-Workflow nutzt `--dart-define-from-file`.
- [ ] In Codemagic `TMDB_API_KEY` setzen, Webhook prüfen und `checks` einmal grün laufen lassen (nach dem Push).

### Phase 1 – Fundament
Siehe [Struktur & Schichten](architecture/02-structure-and-layers.md), [State & Datenfluss](architecture/04-state-and-data-flow.md), [Fehlerbehandlung](architecture/07-error-handling-and-observability.md).
- [x] Neue Dependencies, `build_runner` (+ `build.yaml`), strengere Lints, `l10n.yaml` + `app_de.arb`. Zusatzpakete: [ADR-0012](adr/0012-ergaenzende-pakete-phase-1.md).
- [x] `bootstrap.dart`: Konfiguration laden, App Check (Debug-Provider in Debug-Builds, optional fester Debug-Token aus `env/app.json`), Crashlytics-Handler (in Debug-Builds aus), `ProviderScope`.
- [x] `app/router.dart` (go_router, Auth-Redirect Splash/Login/Home), `app/theme.dart` (Material 3), `app/app.dart`; Platzhalter-Screens bis Phase 3.
- [x] Fehler-Reporting: `firebase_crashlytics`, iOS-dSYM-Upload in `ios-testflight`, `AppLogger`, `uid` als Crashlytics-User-ID (`crashlyticsUserSyncProvider`).
- [x] `core/`: `MediaRef`, `Failure`, `TmdbClient` (Dio, API-Key-Interceptor, 429-Backoff, Cache-Interceptor), DTOs + Mapper für die Detailseite, Firestore-Provider (Persistenz, `withConverter`), `currentUidProvider`, Geräte-Settings (`SharedPreferencesWithCache`).
- [x] Tests: Mapper mit Fixtures (Movie, TV, fehlende Felder), `TmdbClient` mit `http_mock_adapter` (429 → Retry → Erfolg, 3× 429, 404, Netzwerkfehler, Cache-Treffer), `MediaRef`, Failure-Mapping, Router-Redirect. 48 Tests, `flutter analyze` ohne Issues.
- [x] `main` startet nur noch die neue App; `lib/src/` bleibt als Nachschlagewerk liegen (nicht analysiert, nicht gebaut). Tag `legacy-1.2.0` auf dem letzten Alt-App-Stand ([ADR-0011](adr/0011-neue-app-ersetzt-alt-app-ab-phase-1.md)).
- [x] Codemagic: `build_runner`-Diff-Prüfung in `checks`, dSYM-Upload und Release-Sperre für `main` in `ios-testflight`; Release-Anleitung in [`release.md`](release.md).
- [ ] Apple-Developer-Portal (manuell, durch den Nutzer): Fähigkeit *App Attest* an der App-ID `com.movies2.ios` aktivieren – Voraussetzung für den nächsten iOS-Build (neues Entitlement).
- [ ] Firebase-Konsole (manuell, durch den Nutzer): Crashlytics aktivieren, App-Check-Debug-Token registrieren (siehe [Umgebung › App Check](architecture/08-environments-config-ci.md#app-check-in-debug-builds)).
- [ ] Codemagic `checks` mit `build_runner`-Prüfung einmal grün laufen lassen (nach dem Push). dSYM-Upload wird beim ersten Release der neuen App geprüft (Test-Crash symbolisiert in Crashlytics).
- [x] Oscar-Preprocessing-Script (`oscars/build_oscar_wins.py`) → `assets/data/oscar_wins.json`. Für alle 5264 IMDb-IDs gegen die alte SQLite-Abfrage verglichen: keine Abweichung.
- [x] Cloud Functions modernisieren: aktuelle `firebase-admin`/`firebase-functions`, `fetch` statt `axios`, `strict` TS, ESLint, Struktur `functions/src/{alerts,users,lib}/`, Region `europe-west3`, Tests ([ADR-0010](adr/0010-functions-toolchain.md)).
- [x] `checkAvailability` am 2026-12-05 in `europe-west3` deployt und die alte Instanz samt Scheduler-Job in `us-central1` gelöscht. Der Scheduler in `europe-west3` läuft täglich um 09:00 Uhr (Europe/Berlin). Der einmalig freigegebene manuelle Lauf endete mit HTTP 200. Bei fünf von acht Push-Versuchen meldete FCM nicht mehr registrierte Geräte-Tokens. [Deploy der Functions](architecture/08-environments-config-ci.md#deploy-der-functions)

### Phase 2 – Firestore & Migration
Siehe [Datenmodell](architecture/03-data-model.md), [Sicherheit & Multi-Tenancy](architecture/06-security-and-multi-tenancy.md).
- [x] Phase 2a: `firestore.rules`, `firestore.indexes.json` und `firebase.json`; Firestore- und RTDB-Rules-Tests über `test:rules` in CI.
- [x] Phase 2a: Wiederholbares Migrationsscript `functions/scripts/migrate-rtdb-to-firestore.ts` mit Dry-Run, Mapping-Tests und Emulatorlauf mit anonymisierter Fixture. [Datenmodell und Mapping](architecture/03-data-model.md#migration-aus-der-realtime-database)
- [x] Phase 2b: Repositories für Library, Watchlists und Items, Alerts und UserSettings mit Streams und Commands. UID-Wechsel A → B im Provider-Test mit Fake Firestore geprüft.
- [x] Phase 2a: Cloud Function `onUserDeleted` in `europe-west3`; rekursive Firestore- und RTDB-Löschung mit Unit- und Emulator-Tests.
- [x] Offline-Fix aus dem Review von Phase 2b (eigener Branch `refactor/phase-2-offline-writes`):
  - `WatchlistRepository.putItem` ohne Transaktion (einfaches `set`); dass die Watchlist existiert, prüfen die Rules per `exists()` auf das Eltern-Dokument, mit Rules-Test.
  - `UserSettingsRepository.setSort`/`setCurrentWatchlist` ohne Transaktion: vollständige `settings`-Map per `set(..., merge)` schreiben. Nur `importLegacy` bleibt eine Transaktion.
  - [State & Datenfluss](architecture/04-state-and-data-flow.md#schreibpfad) beschreibt die ausstehende Server-Bestätigung und die lokale Anzeige der Änderungen.
- [x] Prod-Firestore-Rules am 2026-12-05 ausgelesen, Diff geprüft und deployt. Aktiven Regelsatz mit der Repository-Datei abgeglichen. Die separat deployten Array-Indizes für `alerts.tokens` sind für Collection- und Collection-Group-Abfragen bereit. [Deploy der Firestore-Rules](architecture/08-environments-config-ci.md#deploy-der-firestore-rules)
- [x] `onUserDeleted` in Prod in `europe-west3` deployt. Aktiven Firebase-Auth-Löschtrigger und Wiederholungen bei Fehlern verifiziert. [Deploy der Functions](architecture/08-environments-config-ci.md#deploy-der-functions)
- [x] Erste Prod-Migration am 2026-12-05 nach lokalem RTDB-Backup, Emulatorlauf mit dem Backup und Prod-Dry-Run ausgeführt. Der Lauf schrieb für 5 Konten 929 Dokumente samt Migrationsmarkern. Es gab 0 Löschungen, 0 ungültige Datensätze, 0 zurückgehaltene Löschungen und 9 Ersatzzeitstempel. Markerzahl und 20 Firestore-Stichproben verifiziert. Backup und Laufberichte liegen lokal in `local-backups/`. [RTDB-Migration](architecture/08-environments-config-ci.md#rtdb-migration)
- [ ] App Check in der Firebase-Konsole registrieren (Monitoring-Modus). Apps sind bereits registriert (Android: Play Integrity, iOS: App Attest, Stand 2026-12-05); offen: im Tab *APIs* bestätigen, dass kein Dienst erzwungen wird – die App-Store-Version sendet keine App-Check-Tokens.
- [x] Phase 2b: Alt-Prefs beim ersten Start übernehmen. `current_watchlist` und Default-Sort gehen an das erste angemeldete Konto, `font_size` nach `device.font_size`. [ADR-0015](adr/0015-alt-prefs-einmal-pro-geraet-uebernehmen.md)

### Phase 3 – Features portieren
Je Feature: Domain → Data → Provider → Screen → Tests → Doku. Die Features ersetzen die Platzhalter-Screens aus Phase 1.

**Release-Sperre für `main` ist aufgehoben** (2026-12-05, Wunsch des Nutzers für Gerätetests auf iOS); die App-Store-Freigabe erfolgt weiterhin manuell. Notfall-Hotfixes der App-Store-Version auf einem Branch vom Tag `legacy-1.2.0` ([ADR-0011](adr/0011-neue-app-ersetzt-alt-app-ab-phase-1.md)).
- [x] **Auth (Phase 3.1):** Login, Registrierung, Passwort-Reset, E-Mail-Bestätigung mit einmaligem überspringbarem Hinweis für Bestandsnutzer, lokalisierte Auth-Fehler, Re-Auth-Schnittstelle für die Account-Löschung und `signOut()` für Settings. Repository-, Router- und Widget-Tests mit Mocks. [ADR-0017](adr/0017-geraetelokale-email-verifizierung.md)
- [x] **Library (Phase 3.2):** Startseite statt Home-Platzhalter; lazy Liste (`w185`) + Cover-Grid (`w342`) über `LibraryViewMode`, lokale Suche, Filter-Sheet, alle sechs `SortOption`s inkl. Default-Sortierung aus `userSettingsProvider`, Umgang mit fehlenden Migrationsfeldern und Wischlöschen mit UID-gebundenem Undo.
- [x] **Title-Details (Phase 3.3):** eine View (`TitleDetailsScreen` mit `autoplayTrailer`-Parameter), sofortige Anzeige aus Bibliotheksdaten + Skeletons, Auszug-Abgleich (`tmdbFetchedAt`) wiederverwendbar für `StaleSummaryRefresher`, Rating (0..5), Hinzufügen/Entfernen, Watchlist-Dialog (inkl. Neuanlage), Alert-Toggle über injizierbaren `MessagingTokenService`, Oscars (`oscarWinsProvider`), JustWatch-Attribution und Route `/title/:type/:id`.
- [x] **StaleSummaryRefresher** (siehe [Externe Dienste › TMDB-Compliance](architecture/05-external-services.md#tmdb-nutzungsbedingungen)): einmal pro App-Start und Konto, höchstens 20 Einträge, Parallelität 4, schreibt nur den Auszug.
- [x] **Discover** (Suche mit Debounce, Popular) + **Person**: `TmdbClient` um `/search/multi`, `/movie/popular`, `/tv/popular` und `/person/{id}?append_to_response=combined_credits` erweitert; `DiscoverScreen` mit 300-ms-Debounce, Popular-Umschaltung (Filme/Serien), `PosterImage` (`w185`), Bibliotheksmarkierung und Fehler/Retry; `PersonScreen` mit nicht-blockierendem Skeleton, Lebensdaten, aufklappbarer Biografie und reaktiv über `libraryProvider` sortierter Filmografie; Routen `/discover`, `/person/:id` (inkl. Fallback für ungültige IDs) und Library-FAB.
- [x] **Watchlists:** UID-gebundene Actions/Notifier (`WatchlistActions`, `visibleWatchlistsProvider`, `activeWatchlistProvider`, `visibleWatchlistItemsProvider`), Wechsel zwischen Listen inkl. Deep-Link `/watchlists/:id`, Anlegen/Umbenennen/Löschen mit Nachrücken von `currentWatchlistId`, Wischlöschen mit UID-gebundenem Undo (offline-first nach ADR-0016), Einstieg aus der Library-AppBar sowie Provider- und Widget-Tests.
- [ ] **Alerts/Push:** Cloud Function `checkAvailability` auf Firestore umgeschrieben (Deduplizierung, Promise-Pool, 429-Backoff, JustWatch-Text, `{ type, id }`-Payload, Token-/Alert-Hygiene, Unit-Tests) und App-FCM-Handling umgesetzt (Tap kalt und warm → `/title/:type/:id`, Anzeige im Vordergrund); **noch offen:** Prod-Deploy der neuen `checkAvailability` (nur auf Anweisung) und Prüfung auf einem Gerät ([Verifikation](#verifikation-abnahme), Punkt 7).
- [x] **Settings:** `/settings` mit Geräte-Einstellungen (Design, Schriftgröße, Ansicht), Standardsortierung, vollständigem Logout ([ADR-0018](adr/0018-abmelden-nur-nach-serverabgleich.md)), Account-Löschung mit Re-Auth und „Über“-Bereich mit TMDB-, JustWatch- und Oscar-Attribution. Offen: Logout und Account-Löschung auf einem Gerät prüfen.
- [x] [RTDB für Client-Schreibzugriffe sperren](architecture/08-environments-config-ci.md#rtdb-schreibschutz-beim-release) (in Prod seit 2026-12-05, 13:33 Uhr Europe/Berlin).
- [x] Firestore nach Aktivierung des RTDB-Schreibschutzes vollständig abgeglichen (2026-12-05, 13:35 Uhr Europe/Berlin). Alle 929 Zieldokumente und Migrationsmarker stimmen überein. Für diesen Stand ist kein weiterer Migrations-Schreibdurchlauf erforderlich.
- [x] Release-Sperre in `codemagic.yaml` entfernt (2026-12-05).
- [ ] **Erstes Release der neuen App:** Test-Crash aus dem Release-Build symbolisiert in Crashlytics prüfen.

### Phase 4 – Aufräumen
Auf Wunsch vor den Gerätetests und dem ersten Release begonnen (Branch `refactor/phase-4-cleanup`). Die offenen Punkte hängen am Release.
- [x] `lib/src/` löschen; `json_store`, `sqflite`, `http`, `firebase_database`, `flutter_rating` entfernen, außerdem `youtube_player_flutter`, `path`, `oscars/convert.py` und die nur von der Alt-App genutzten Bilder.
- [x] `oscars_data.db` aus den Assets entfernen.
- [ ] RTDB nach Übergangsfrist abschalten, `database.rules.json` entfernen. **Erst nach dem Release:** Die App-Store-Version liest noch aus der RTDB. Dazu gehören auch die RTDB-Teile in `onUserDeleted`, Migrationsscript und Rules-Tests.
- [x] CI: `integration_test` gegen Emulator als eigener Workflow `integration` ([ADR-0019](adr/0019-integrationstests-gegen-emulator.md)). Lokal auf einem Android-Emulator grün.
- [ ] Codemagic `integration` erstmals grün laufen lassen (iOS-Simulator, noch nie ausgeführt).
- [ ] App Check von Monitoring auf Erzwingen umstellen. **Erst nach dem Release:** Die App-Store-Version sendet keine Tokens.
- [x] README neu (Setup, Konfiguration, Release, TMDB-Lizenzhinweis).
- [ ] Architektur-Doku auf Status „umgesetzt“ prüfen. [02](architecture/02-structure-and-layers.md) ist umgesetzt; die übrigen nach Deploy, Gerätetests und Release prüfen.

### UI-Abgleich mit der Alt-App
Viele UI-Entscheidungen der Phase 3 waren nicht abgestimmt. Die Gegenüberstellung mit `legacy-1.2.0` und die Entscheidungen je Punkt stehen in [`ui-abgleich-legacy.md`](ui-abgleich-legacy.md). Umsetzung je Screen in einer eigenen Session (Branch `refactor/ui-<screen>`), sauber nach der Zielarchitektur statt kopiert aus der Alt-App, Doku im selben PR.
- [x] Bibliothek + Filter (B4, B5, B7, F3, F4, F5, F9 mit E2) – zuerst, weil F9 das Datenmodell ändert. Rules-Deploy ([ADR-0020](adr/0020-standardsortierung-pro-geraet.md)) und Prüfung auf einem Gerät stehen aus
- [x] Detailseite (A3, D1, D2, D3, D4, D8, D9, D11)
- [x] Person + Entdecken (P1, P3, A3, S3, S4)
- [x] Watchlists (W3, W4)
- [x] Einstellungen + Login (E4, L1). Prüfung auf einem Gerät steht aus

## Tests
Details: [Teststrategie](architecture/09-testing.md).
- Unit: Mapper (Fixtures statt Live-API), Filter/Sort, Oscar-Lookup, Stale-Auswahl des Refreshers, Migration-Mapping (TS).
- Repository: `fake_cloud_firestore`; `TmdbClient` mit gemocktem Dio-Adapter inkl. 429 → Retry → Erfolg.
- Widget: Library, Title (inkl. JustWatch-Attribution), Über-Seite, Login-Flows.
- Multi-Tenant: UID-Wechsel A → B zeigt keine Daten von A; `onUserDeleted` im Emulator.
- Functions: Alert-Deduplizierung, 429-Backoff, `onUserDeleted`.
- `integration_test`: Login → suchen → hinzufügen → in Bibliothek → bewerten → löschen/Undo.

## Verifikation (Abnahme)
1. `dart run build_runner build`, `flutter analyze` (0 Issues), `flutter test` grün; Codemagic `checks` grün.
2. App startet mit `env/app.json` (kein `secrets.dart` mehr); Test-Crash aus einem Release-Build erscheint symbolisiert in Crashlytics; Firestore-Standort = `europe-west3`/`eur3`.
3. Migration abgeschlossen. Backup, Emulatorlauf, Prod-Dry-Run, Schreibdurchlauf und Stichproben sind in Phase 2 dokumentiert. Der vollständige Abgleich nach RTDB-Schreibschutz ist in Phase 3 abgehakt. [Migrations-Runbook](architecture/08-environments-config-ci.md#rtdb-migration)
4. Rules-Tests: fremde UID und unauthentifiziert → denied (inkl. Subcollections).
5. Provider-Test mit Fake Firestore: UID A → B zeigt keine Daten von A. Account-Löschung separat im Emulator prüfen.
6. Performance gegen Baseline: Liste < 300 ms nach erstem Frame aus dem Cache (auch im Flugmodus), Detailseite sofort sichtbar, Inhalte mit 1 Request (0 bei Cache-Hit).
7. Push: Test-Alert, Function triggern, Tap öffnet die richtige Detailseite (kalt + warm).

## Offene Fragen
- iOS-Mindestversion ist 18.0 – gewollt oder auf 16/17 senken?
- Soll die App auch im Play Store erscheinen? (Release-Signing nutzt aktuell den Debug-Key, `android/app/build.gradle:42`.)

## Optional (nicht beauftragt)
Firebase Performance Monitoring, System-Textskalierung statt eigener Schriftgröße, Material-3-Theme, Trailer-Player prüfen (`youtube_player_iframe` oder extern öffnen), Offline-Banner, iOS Privacy Manifest prüfen.

## Entscheidungen & Abweichungen
Neue Einträge oben anfügen. Größere Entscheidungen zusätzlich als ADR festhalten.

| Datum | Phase | Entscheidung / Abweichung | ADR |
|---|---|---|---|
| 2026-12-05 | UI (Entdecken) | Neuer Aufbau nach Mockup „Schaufenster“: zufälliger beliebter Film groß im Kopf (bei jedem Aufruf ein anderer), Reihen für beliebte Filme und Serien, Suchpille unten, Treffer als Poster-Raster mit Personenreihe. Ersetzt den Umschalter Filme/Serien und die Trefferliste (S2). Der Einstieg braucht damit zwei Popular-Requests. | – |
| 2026-12-05 | UI-Abgleich (Filter) | Filter-Sheet im Stil der Startseite neu gestaltet (Karten und Auswahlpillen, Trefferzahl vor dem Anwenden). Feste Laufzeitbereiche statt Regler, feste Bewertungsstufen statt Sternen (löst F4-Regler und F5 ab), Jahrzehnte statt „Von/Bis“. `LibraryFilter.releasePeriods` ersetzt `minYear`/`maxYear`; nur lokaler Zustand, Firestore unverändert. | – |
| 2026-12-05 | Neugestaltung Personenseite | Auf Wunsch des Nutzers nach Mockup wie die Detailseite aufgebaut: Kopfbild, Chips und dreispaltiges Poster-Raster statt Karussell, mit neuem Filter „Filme“/„Serien“ (der zunächst gebaute Bibliotheksfilter war überflüssig). Das Foto ist höher (bis 2:3), der Name steht an seinem unteren Rand. Bibliothekstitel leuchten weich, ohne Rahmen und Haken (löst P3 und die 300-px-Fotofläche ab). Farbe allein markiert sie damit nur sichtbar; Sortierung und Screenreader-Text ergänzen das. Direkt auf `main`. | – |
| 2026-12-05 | Neue Funktion Detailseite | Bildergalerie auf Wunsch des Nutzers: Szenenbilder (`images` im vorhandenen Detail-Request, höchstens 30) als Mosaik und eigene Vollbild-Route `/title/:type/:id/images`. Nur Anzeige, Datenmodell, Rules und Abhängigkeiten unverändert, daher kein ADR. Direkt auf `main`. Die Prüfung auf einem Gerät steht aus. | – |
| 2026-12-05 | UI-Abgleich (Bibliothek, Optik) | Auf Wunsch des Nutzers zwei statt drei Titel pro Reihe (löst die Festlegung aus B4 ab), Poster in `w500`, größere Schrift. Hinter Titel und Jahr liegt eine weichgezeichnete, abgedunkelte Posterkopie, die erst kurz über dem Text beginnt und mit seiner Höhe wächst (Verlauf, Etikett und Text unter dem Poster wurden ausprobiert und verworfen). Beim Hochscrollen erscheint der ganze Seitenkopf mit der Suche wieder, nicht nur die Suche. | – |
| 2026-12-05 | UI-Abgleich (Bibliothek, Optik) | Startseite nach Vorlage umgebaut (B10): Seitenkopf statt AppBar, Suchpille im einblendenden Kopf, Titel auf dem Poster. Bewusst nicht übernommen: 2 Spalten, Schnellfilter-Chips, Favoriten/Herz, ⋮-Menü, Bottom-Navigation, neue Akzentfarbe. Keine neue Abhängigkeit, Datenmodell unverändert. | – |
| 2026-12-05 | Neugestaltung Detailseite | Direkt auf `main` statt auf einem `refactor/ui-*`-Branch (Wunsch des Nutzers). Poster als randloser Kopf unter transparenter AppBar, die nach dem Poster deckend wird und den Titel zeigt. „Zur Bibliothek hinzufügen“ als Hauptknopf (Entfernen nur noch per langem Drücken in der Bibliothek, `TitleActions.removeFromLibrary` entfällt), Trailer nur per Drehen, Watchlist/Benachrichtigen als beschriftete Kacheln, Genres als Chips unter der Beschreibung, Laufzeit als „2h 20min“ (`formatTitleRuntime`), Regie als Kachel, Anbieter einmal je Anbieter mit Angebotsart, runde Besetzungsfotos, Empfehlungen mit Titel im Poster. Abweichungen von D6, D7, D10–D15 in [`ui-abgleich-legacy.md`](ui-abgleich-legacy.md). Keine Änderung an Daten, Providern oder Requests. | – |
| 2026-12-05 | UI-Abgleich (Einstellungen + Login) | „Alle Benachrichtigungen löschen“ entfernt alle Alert-Dokumente des Kontos und damit auch die Tokens anderer Geräte; die Alt-App löschte nur die des eigenen Geräts. Gelöscht wird, was der lokale Stand kennt: Auf diesem Gerät nie geladene Alerts bleiben offline erhalten. Login und Registrierung teilen sich `/login`, die Route `/register` entfällt. Der Link schaltet den Modus um, statt wie die Alt-App sofort zu registrieren. Während einer laufenden Registrierung bleibt der Router auf `/login`. Die Rules sind unverändert. | [0016](adr/0016-offline-schreibpfade.md) |
| 2026-12-05 | UI-Abgleich (Person + Entdecken) | Das Profilfoto nutzt eine 300 px hohe Fläche über die gesamte Breite. Die Filmografie lädt Posterkarten beim horizontalen Scrollen und führt Bibliothekstitel zuerst. Etikett, Haken und Posterrahmen teilen sich die helligkeitsabhängige Palette von `LibraryMembershipBadge`. Entdecken nutzt denselben TMDB-Formatierer wie die Detailseite. | – |
| 2026-12-05 | UI-Abgleich (Detailseite) | Watchlist-Auswahl fügt nur fehlende Einträge hinzu. Der erste Trailer startet beim Drehen ins Querformat eingebettet, beim Verlassen pausiert er. Die Orientierung ersetzt den Query-Parameter `autoplay`. | [0021](adr/0021-youtube-trailer-player.md) |
| 2026-12-05 | UI-Abgleich (Watchlists) | Wischen öffnet eine Rückfrage. Beide Löschaktionen bieten UID-gebundenes Undo. Beim Listen-Undo wird das Eltern-Dokument vor den gespeicherten Einträgen in die Offline-Queue gestellt. Die endgültige Bereinigung wartet auf das Ende der Rückgängig-Frist. | [0016](adr/0016-offline-schreibpfade.md) |
| 2026-12-05 | Watchlist-Design | Die Watchlist-Seite ist wie die Startseite aufgebaut: großer einblendender Kopf, Listen als Chips, Cover-Raster mit zwei Spalten. Löst das Wischen durch langes Drücken mit Rückfrage und Undo ab. Umbenennen und Löschen liegen im „⋯“-Menü; der Plus-Button öffnet die Suche und fügt nicht selbst zur Liste hinzu. | – |
| 2026-12-05 | UI-Abgleich (Bibliothek) | Gelöscht wird im Raster per langem Drücken mit Rückfrage. Die Standardsortierung liegt auf dem Gerät; die Altfelder `defaultSort`/`ascending` bleiben in Firestore und in den Rules erlaubt. Die neuen Rules sind noch nicht deployt. `SettingsActions` entfällt, `SortOption` liegt in `core/domain`. F4 schaltet beim Einschränken der Dauer auf „Filme“; anders als in der Alt-App setzt die Wahl von „Serien“ die Dauer nicht zurück. | [0020](adr/0020-standardsortierung-pro-geraet.md) |
| 2026-12-05 | UI-Abgleich | UI der neuen App mit der Alt-App abgeglichen ([Liste](ui-abgleich-legacy.md)). Einige Punkte gehen zurück auf das alte Verhalten (u. a. halbe Sterne, FSK-Logos, Trailer per Drehen, grüne Bibliotheks-Markierung, Rückfragen beim Löschen). Die Bibliothek zeigt nur noch ein Raster mit 3 Titeln pro Reihe. Die Standardsortierung gilt wieder pro Gerät. Umsetzung je Screen, nach Zielarchitektur. | – |
| 2026-12-05 | 3 | Release-Sperre für `main` auf Wunsch des Nutzers vorzeitig entfernt (iOS-Gerätetests über TestFlight). Löst die Sperre aus ADR-0011 für `ios-testflight` ab. | [0011](adr/0011-neue-app-ersetzt-alt-app-ab-phase-1.md) |
| 2026-12-05 | 4 | Phase 4 vor Abschluss von Phase 3 begonnen (Wunsch des Nutzers; Gerätetests folgen gesammelt). RTDB-Abschaltung und App-Check-Erzwingung bleiben bis nach dem Release offen. Der Integrationstest läuft in einem eigenen Workflow statt in `checks`. Die lokale, ignorierte `lib/src/secrets.dart` liegt jetzt unter `local-backups/legacy-secrets.dart.txt`. | [0019](adr/0019-integrationstests-gegen-emulator.md) |
| 2026-12-05 | 3 (Welle 2) | `StaleSummaryRefresher`, App-Seite von Alerts/Push und Settings auf Wunsch gemeinsam auf einem Branch `refactor/phase-3-wave-2` (statt je Feature ein Branch). Der Refresher schreibt per `updateSummary` statt `put`, damit Bewertung und gelöschte Einträge unberührt bleiben, und bricht beim ersten Netzfehler ab. Titel, die TMDB nicht mehr kennt (404), bleiben veraltet und werden bei jedem Start erneut gewählt. `getToken()` bleibt trotz Abkündigung: `register()` liefert eine Installation-ID, Alerts und Function arbeiten mit FCM-Tokens. Die bisher wirkungslose Einstellung `fontSize` skaliert jetzt den Text; feste Listenzeilenhöhen wachsen mit. Ein Token-Wechsel (`onTokenRefresh`) aktualisiert bestehende Alerts nicht. | – |
| 2026-12-05 | 3 (Settings) | Abmelden erst nach Serverabgleich, sonst nur auf Bestätigung; `sessionClosingProvider` schließt die Listener. `AuthRepository` hat zusätzlich `deleteAccount`. | [0018](adr/0018-abmelden-nur-nach-serverabgleich.md) |
| 2026-12-05 | 3 (Discover + Person) | `DiscoverResult` (sealed Union aus `DiscoverTitle`/`DiscoverPerson`) sowie `PersonDetails` und `PersonFilmographyEntry` liegen in `core/domain/`, da `TmdbClient` sie liefert. `DiscoverScreen` bietet im Popular-Einstiegszustand eine Umschaltung zwischen Filmen (`/movie/popular`) und Serien (`/tv/popular`). `PersonFilmographyEntry` speichert `isDirector` und deduplizierte `characters` separat, sodass Duplikate aus `cast` und `crew` (`Director`) sauber zusammengeführt und Rollen in der Presentation lokalisiert werden können. `discoverResultsProvider` und `personDetailsProvider` deaktivieren den Riverpod-Auto-Retry (`retry: _noRetry`), weil `TmdbClient` Retries bereits zentral über `RetryInterceptor` steuert. Ungültige `/person/:id`-Parameter zeigen `InvalidPersonScreen`. | – |
| 2026-12-05 | 3.3 | `MessagingTokenService` (`core/firebase/messaging_token_service.dart`) kapselt Berechtigungsanfrage und Geräte-FCM-Token für Alert-Toggle, spätere Alerts/Push und Settings; Tests laufen ohne echtes `FirebaseMessaging`. Trailer öffnen extern über `url_launcher` (bei `autoplayTrailer: true` einmalig automatisch nach dem Laden) statt eingebettetem WebView. `titleDetailsProvider` deaktiviert Riverpod-Auto-Retries (`retry: _noRetry`), da `TmdbClient` Retries/429-Backoff bereits über `RetryInterceptor` behandelt. `reconcileLibraryEntrySummary` (`features/title/domain/summary_reconciliation.dart`) ist wiederverwendbar für den `StaleSummaryRefresher`. | – |
| 2026-12-05 | 3 | Watchlists sortieren Listen nach `createdAt` aufsteigend (Gleichstand: ID) und Items nach `addedAt` absteigend (Gleichstand: `MediaRef.key`). Die aktive Liste folgt der Priorität lokale Auswahl → Deep-Link `/watchlists/:id` → `userSettings.currentWatchlistId` → erste vorhandene Liste. Anlegen, Umbenennen, Löschen und Item-Entfernen schließen Dialoge sofort ohne Server-Ack (ADR-0016); gelöschte Listen/Items werden lokal ausgeblendet und bei Schreibfehler auf derselben UID zurückgerollt. Offene Undo-Tokens und Auswahlen hängen an `currentUidProvider` und werden bei Abmeldung oder Kontowechsel verworfen. | [0016](adr/0016-offline-schreibpfade.md) |
| 2026-12-05 | 3 | `checkAvailability` auf Firestore (`collectionGroup('alerts')`) umgestellt: Deduplizierung nach `MediaRef`, Promise-Pool (Parallelität 8), 429-Backoff (`Retry-After` bzw. exponentiell ab 500 ms mit Jitter, max. 10 s, max. 3 Versuche), Batch-Versand über `Messaging.sendEach` (statt des in `firebase-admin` 14 für Tokens abgekündigten `sendEachForMulticast`), JustWatch-Text + `{ type, id }`-Payload, Entfernen ungültiger Tokens per `FieldValue.arrayRemove`, Löschen erledigter und leerer Alerts sowie strukturierte Lauf-Zusammenfassung. Prod-Deploy und App-FCM stehen noch aus. | – |
| 2026-12-05 | 3.2 | Fehlende optionale Migrationsfelder (`year`, `runtimeMinutes`, `fsk`) bleiben bei inaktivem Filter erhalten, werden bei aktivem Filter ausgeschlossen und beim Sortieren nach Jahr/Laufzeit unabhängig von der Richtung ans Ende gestellt; Gleichstand bleibt stabil in Quellreihenfolge. Die Cover-Ansicht nutzt ein lazy `GridView.builder` (`w342`) statt des alten horizontalen Carousels. Filterzustand und offene Undo-Tokens hängen an `currentUidProvider` und werden bei Abmeldung oder UID-Wechsel verworfen. | – |
| 2026-12-05 | 3 | RTDB-Client-Schreibschutz bereits während Phase 3 aktiviert. Der vollständige anschließende Prod-Abgleich ergab 929 übereinstimmende Zieldokumente und Migrationsmarker. Für diesen Stand entfällt ein weiterer Migrations-Schreibdurchlauf. | – |
| 2026-12-05 | 3.1 | Die App unterscheidet lokal registrierte Konten und Bestandskonten pro UID und Installation. Sie speichert Registrierungs- und Hinweismarker in den Geräte-Settings. Auth stellt `signOut()` und Re-Auth für Settings bereit. | [0017](adr/0017-geraetelokale-email-verifizierung.md) |
| 2026-12-05 | 2 | `.gitattributes` erzwingt LF in allen Arbeitskopien. Windows-Checkouts mit `core.autocrlf=true` zeigten generierte Dateien sonst nach jedem Codegen-Lauf als geändert. | – |
| 2026-12-05 | 2b | Review-Fix: Watchlist-Items und vollständige Settings-Maps gehen per `set` in die Firestore-Offline-Queue. Settings-Commands erhalten den aktuellen lokalen Stand vom Aufrufer. Die Rules prüfen die Eltern-Watchlist, der Alt-Prefs-Import bleibt transaktional. | [0016](adr/0016-offline-schreibpfade.md) |
| 2026-12-05 | 2b | Settings-Änderungen und Watchlist-Item-Schreibvorgänge mit Elternprüfung nutzen Transaktionen. Watchlist-Löschen entfernt das Eltern-Dokument und räumt Items in wiederholbaren Batches auf. Review: Transaktionen brauchen eine Serververbindung und widersprechen Offline-first; Umbau im Offline-Fix umgesetzt. | – |
| 2026-12-05 | 2b | Firestore-Repositories und Mandantenwechsel werden im Flutter-Testlauf mit `fake_cloud_firestore` geprüft. | [0014](adr/0014-firestore-fake-fuer-repository-tests.md) |
| 2026-12-05 | 2b | Alt-Prefs werden einem Konto pro Gerät zugeordnet; der Import ergänzt fehlende Felder. Die Abbildung der Sortierrichtung erhält die Reihenfolge der Alt-App. | [0015](adr/0015-alt-prefs-einmal-pro-geraet-uebernehmen.md) |
| 2026-12-05 | 2a | Review: Zeitangaben der Alt-App ohne Offset werden als `Europe/Berlin` gelesen (nicht UTC). Die Rules prüfen `genreIds` nur noch auf höchstens 10 positive Ganzzahlen statt auf eine feste Liste bekannter TMDB-Genres, damit neue Genres keine Schreibzugriffe blockieren; die Migration kappt auf 10. | – |
| 2026-12-05 | 2a | Wiederholbare RTDB-Migration mit Herkunftsnachweis für Löschungen und Bericht für alte Top-Level-Knoten. `junk`, `movies` und `watchlists` auf oberster Ebene verbleiben bis Phase 4 in der RTDB. Phase 2a belegt ADR-0013; Phase 2b zählt ab ADR-0014. | [0013](adr/0013-wiederholbare-rtdb-migration.md) |
| 2026-12-05 | 2a | `onUserDeleted` nutzt den Auth-Trigger der 1. Generation mit Wiederholung bei Fehlern. Der Emulator-Test ruft den Handler mit Firestore und RTDB auf. | – |
| 2026-12-05 | 1 | **Alt-App wird nicht mehr gestartet** (Entscheidung des Nutzers statt „Alter Code bleibt lauffähig“): `main` startet nur die neue App mit Platzhalter-Screens; keine Releases von `main` bis Ende Phase 3; Tag `legacy-1.2.0` für Notfall-Hotfixes; Migration in Phase 2 wiederholbar, letzter Lauf vor dem ersten Release. `lib/src/` ist aus der Analyse ausgeschlossen und kompiliert nicht mehr (`globalAppContext` aus `main.dart` entfernt). Alt-Tests (`tmdb_service_test`, `widget_test`) und ihre Fixtures entfernt. `ios-testflight` bricht auf `main` ab (`ALLOW_MAIN_RELEASE=true` hebt das auf). | 0011 |
| 2026-12-05 | 1 | App- und Functions-Teil von Phase 1 liefen parallel auf zwei Branches; ADR-0010 kam aus dem Functions-Branch, die ADRs des App-Teils beginnen bei 0011. | – |
| 2026-12-05 | 1 | TMDB-Titelmodelle (`TitleSummary`, `TitleDetails`, `CastMember`, `PersonCredit`, `WatchProviders`, `RecommendedTitle`) liegen in `core/domain/title.dart`, DTOs und Mapper in `core/network/tmdb/`, weil `TmdbClient` (core) sie liefert und mehrere Features sie nutzen; `core` darf keine Features importieren. `TitleDetails` hat zusätzlich `ref` und `backdropPath`; Empfehlungen sind `RecommendedTitle` (Ref + Auszug) statt reiner `TitleSummary`, damit sie navigierbar sind. | – |
| 2026-12-05 | 1 | HTTP-Cache: Die Detailseite (ein Request inkl. Watch-Providern) hat **1 Tag** TTL statt 7 Tagen, weil Provider-Daten darin stecken. Die TTL setzt ein eigener `CacheTtlInterceptor` per `Cache-Control` vor dem Speichern. Statt echtem Stale-While-Revalidate gilt: abgelaufene Einträge werden bei Netzwerkfehlern bis 7 Tage als Rückfall genutzt (`hitCacheOnNetworkFailure`). | – |
| 2026-12-05 | 1 | `go_router_builder` wird (noch) nicht genutzt; Routen als Konstanten in `Routes`. Der Redirect auf `/verify-email` kommt mit dem Auth-Feature in Phase 3. | 0012 |
| 2026-12-05 | 1 | App Check in Release-Builds: iOS App Attest, Android Play Integrity – passend zur bestehenden Registrierung in der Konsole (beide Apps sind dort bereits registriert; der Phase-2-Punkt „App Check registrieren“ ist damit vorgezogen erledigt, sofern nichts erzwungen ist). `Runner.entitlements` enthält `com.apple.developer.devicecheck.appattest-environment = production`; die Fähigkeit *App Attest* muss an der App-ID im Apple-Developer-Portal aktiviert sein (manuell, vor dem nächsten iOS-Build). | – |
| 2026-12-05 | 1 | Flutter 3.50 kündigt `package:flutter/material.dart` ab → neuer Code nutzt `material_ui`/`cupertino_ui`. `build_runner` ignoriert `-d` inzwischen; Befehl in der Doku ist jetzt `dart run build_runner build`. | 0012 |
| 2026-12-05 | 1 | Functions-Tests mit Vitest statt Jest: Jest kann unter Node 22 das ESM-Paket `jose` nicht laden, das `firebase-admin` nachlädt. `firebase-functions-test` wird per `overrides` auf `firebase-admin` 14 gehoben; TypeScript bleibt auf 6.0.x (`typescript-eslint` unterstützt 7 noch nicht). | 0010 |
| 2026-12-05 | 1 | `checkAvailability` fachlich unverändert (RTDB, seriell, ohne Deduplizierung/Backoff). Abweichungen nur beim Logging: strukturierter Logger, FCM-Token gekürzt, TMDB-Fehler ohne URL (die alten `axios`-Fehler enthielten den API-Key). | – |
| 2026-12-05 | 1 | Der Push-Text nennt weiterhin **nicht** „(Daten: JustWatch)“, obwohl die TMDB-Regeln das verlangen; kommt mit dem Umbau in Phase 3. | – |
| 2026-12-05 | 1 | `TMDB_API_KEY` der Function kommt weiterhin aus `functions/.env`; Umstieg auf den Secret Manager ist offen. | – |
| 2026-12-05 | 1 | `functions/src/users/` ist bis `onUserDeleted` (Phase 2) ein leerer Platzhalter. | – |
| 2026-12-05 | 1 | Oscar-Script liest die nicht eingecheckte `oscars/oscars.csv` und zählt wie die alte Abfrage (jede Gewinner-Zeile für jeden genannten Film). `convert.py` und `oscars_data.db` bleiben bis Phase 4. | 0006 |
| 2026-12-05 | 0.5 | Review-Nachbesserung: `ios-testflight` setzt die Build-Nummer jetzt auf „letzte TestFlight-Build-Nummer + 1“ (vorher wurde sie berechnet, aber nicht genutzt – Uploads mit doppelter Nummer wären abgelehnt worden). `checks` startet nur noch bei Push auf `main` und PRs mit Ziel `main`, statt bei jedem Push zusätzlich zum PR-Build. | – |
| 2026-12-05 | 0.5 | Firestore-Datenbank musste nicht angelegt werden: `(default)` existiert seit 2025-05-13 in `europe-west3`. Anonymer Lesezugriff liefert „Permission denied“; die deployten Rules sind nicht im Repo und werden in Phase 2 ersetzt. | – |
| 2026-12-05 | 0.5 | `custom_lint` entfällt: `riverpod_lint` ≥ 3.1 ist ein Analyzer-Plugin (`plugins:` in `analysis_options.yaml`). `missing_provider_scope` ist in `lib/main.dart` bis Phase 1 per `ignore` ausgenommen. | 0001 |
| 2026-12-05 | 0.5 | Functions haben noch keine `lint`-/`test`-Skripte (kommen in Phase 1); `checks` ruft sie mit `--if-present` auf und führt zusätzlich `test:rules` aus. `build_runner`-Prüfung folgt mit Phase 1. | – |
| 2026-12-05 | 0.5 | `ios-testflight` hat keine Abhängigkeit auf einen anderen Workflow, sondern führt dieselben Prüfschritte selbst aus (YAML-Anker). | – |
| 2026-12-05 | 0.5 | Damit `checks` grün sein kann: TMDB-Tests von Live-API auf Fixtures umgestellt, 5 Analyzer-Hinweise im Altbestand behoben (`getToken` nur per `ignore`, Umstieg in Phase 3). | – |
| 2026-12-05 | 0.5 | `lib/core/config/app_config.dart` bereits jetzt angelegt (vorgezogen aus Phase 1), weil auch die Alt-App den Key daraus liest. | – |
| 2026-12-05 | Planung | Keine Dev-Umgebung: Hobby-Projekt, alles läuft gegen Prod (`movies-1430c`). Absicherung über Emulator für automatisierte Tests, Backups und Dry-Runs vor Datenänderungen, eigenen Test-Account. Ersetzt ADR-0008. | 0009 |
| 2026-12-05 | 0 | RTDB enthält neben `users` noch Alt-Knoten auf oberster Ebene (`junk`, `movies`, `watchlists`) aus einer früheren App-Version. Sie sind nach dem Hotfix für Clients nicht mehr erreichbar (nur Admin-SDK). In Phase 2 entscheiden: mitmigrieren oder löschen. | – |
| 2026-12-05 | 0 | Rules-Test für die RTDB liegt in `functions/test/rules/` (vorgezogen aus Phase 2, da CLAUDE.md Tests für jede Rules-Änderung verlangt); `@firebase/rules-unit-testing` und `firebase` als devDependencies der Functions. | – |
| 2026-12-05 | 0 | Performance-Baseline nur vorbereitet, nicht gemessen (kein Gerät verfügbar). Muss vor Phase 3 nachgeholt werden, solange die Alt-App noch existiert. | – |
| 2026-12-05 | Planung | Plan erstellt; Riverpod, Firestore, keine eigene lokale DB, TMDB-Auszug pro Nutzer mit 6-Monats-Auffrischung. | 0001–0008 |
