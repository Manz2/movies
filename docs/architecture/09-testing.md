# 09 – Teststrategie

> **Status:** umgesetzt (Stand 2026-12-06) – alle Ebenen der Testpyramide sind vorhanden. Der Integrationstest lief bisher nur auf Android.

## Testpyramide
| Ebene | Was | Werkzeuge | Ort |
|---|---|---|---|
| Unit | Domain-Logik, Mapper, Filter/Sort, Oscar-Lookup, Refresher-Auswahl, Retry-Logik | `flutter_test`, `mocktail` | `test/<feature>/domain`, `test/core` |
| Repository | Firestore-Repositories, `FirebaseAuthRepository`, `TmdbClient` | `fake_cloud_firestore`, `mocktail`, `http_mock_adapter` | `test/features/<feature>/data`, `test/core/network` |
| Provider | Zusammenspiel der Provider, UID-Wechsel, Nutzer-Prefs-Import | `ProviderContainer` mit Overrides | `test/features/<feature>/application` |
| Widget | Screens mit überschriebenen Providern | `flutter_test`, `ProviderScope(overrides: …)` | `test/<feature>/presentation` |
| Integration | End-to-End-Flows gegen Emulator | `integration_test` | `integration_test/` |
| Rules | Firestore und RTDB Security Rules | `@firebase/rules-unit-testing` | `functions/test/rules` |
| Functions | `checkAvailability`, `onUserDeleted`, Migration-Mapping | `firebase-functions-test`, Vitest | `functions/test` |
| Backend-Integration | RTDB → Firestore, Account-Löschung in beiden Datenbanken | Firebase Admin SDK und beide Datenbank-Emulatoren | `functions/test/emulator` |

## Konventionen
- **Keine Live-API-Aufrufe in Tests.** TMDB-Antworten liegen als JSON-Fixtures unter `test/fixtures/tmdb/` (`movie_268_details.json`, `tv_1399_details.json`, `movie_minimal_details.json`, `search_multi.json`, `movie_popular.json`, `tv_popular.json`, `person_510_details.json`, `person_minimal_details.json`). Laden über `test/helpers/fixtures.dart`.
- `TmdbClient`-Tests nutzen `createTmdbDio` mit `MemCacheStore`, `DioAdapter` (`UrlRequestMatcher`) und einem injizierten `sleep`, damit Retries ohne echte Wartezeit laufen.
- Teststruktur spiegelt `lib/`: `lib/features/library/domain/library_filter.dart` → `test/features/library/domain/library_filter_test.dart`.
- Jeder Bugfix bekommt einen Test, der den Fehler reproduziert.
- Tests sind deterministisch: Zeit über einen `clockProvider` (Paket `clock`) steuerbar.

`npm test` prüft zuerst die Typen und führt dann Vitest aus. Die Functions-Unit-Tests mocken `firebase-admin` und für `checkAvailability` auch `fetch`. Die Mapping-Tests arbeiten mit lokalen Testdaten.

## Pflicht-Testfälle (Auszug)
- Filter/Sort: alle sechs `SortOption`s in beiden Richtungen inkl. Standardsortierung aus den Geräte-Einstellungen, Suche und Filter greifen nicht-kumulativ auf die vollständige Quellliste zu, Gesamtzähler basiert auf der ungefilterten Liste, fehlende optionale Migrationsfelder (`year`, `runtimeMinutes`, `fsk`, `posterPath`, `tmdbFetchedAt`) werden sauber behandelt und beim Sortieren ans Ende gestellt, Gleichstand bleibt stabil (auch bei > 32 Einträgen).
- Library-Widgets: Raster mit drei Titeln pro Reihe (`w342`), kein Überlauf bei schmalem Bildschirm und großer Schrift, ausblendendes Suchfeld, leere Bibliothek, Suche ohne Treffer, Ladefehler mit Retry, Löschen per langem Drücken mit Rückfrage (auch bei Kontowechsel im offenen Dialog), Undo-Kachel an der Stelle des gelöschten Covers samt Ablauf, Undo mit bewusst offenen Schreib-Futures, verzögertem lokalem Snapshot plus Rebuild, asynchroner `Failure`-Anzeige und UID-Wechsel bzw. Abmeldung bei offenem Undo. Filter-Sheet: FSK-Logos, halbe Sterne, Umschalten auf „Filme“ beim Einschränken der Dauer, Standardsortierung auf dem Gerät speichern, Quittung „Gespeichert“ mit Rückgängig.
- Rückmeldungen ohne Snackbar: `CountdownLine`, `UndoPosterTile` und `InlineNotice` einzeln (`test/shared/widgets/feedback_widgets_test.dart`). Tests warten nach der Aktion nicht mit `pumpAndSettle`, sonst läuft das Rückgängig-Angebot ab; sie pumpen gezielt Zeit.
- Gemeinsame Widgets: `StarRatingInput` (Tippen auf Sternhälften, Zurücksetzen, Ziehen, Screenreader-Schritte).
- Geräte-Einstellungen und Rules: Übernahme der Alt-Sortierung samt Richtung; ein Dokument mit den Altfeldern `defaultSort`/`ascending` bleibt änderbar.
- Oscar-Details: Parser (kaputte Einträge), reales Asset für Titel und Person, Sheet mit Kategorie und Detail (`test/features/oscars/domain`).
- Title-Details & Oscars: O(1)-Lookup über `oscarWinsProvider` (inkl. realer JSON-Asset-Prüfung, unbekannter/`null`-IMDb-ID und einmaligem Laden), Auszug-Abgleich (`reconcileLibraryEntrySummary` unter Erhalt von `privateRating` und `addedAt`), Offline-Schreibverhalten bei offenen Futures, Alert-Toggle (`put`/`addToken`/`removeToken`/`delete` und verweigerte Berechtigung) mit gemocktem `MessagingTokenService` und Mandantentrennung (UID A → B), sowie Widget-Tests für sofortige Bibliotheksanzeige während TMDB lädt, JustWatch-Attribution, Fehlerzustand mit Retry, Hinzufügen/Bewerten, Watchlist-Dialog, Alert-Toggle und ungültige `/title/:type/:id`-Routen.
- Detailseiten-Abgleich: Das Poster nutzt dieselbe Höhe wie das Profilfoto der Personenseite und behält seine Größe beim Laden. Der Titel beginnt 40 logische Pixel vor dem unteren Bildrand. `scrollTo` richtet Ziele mittig aus, weil die transparente AppBar oben über dem Inhalt liegt. Die TMDB-Wertung wird über ihr Semantics-Label geprüft, FSK-Logo hat ein Semantics-Label und öffnet die Erklärung, der gemeinsame Formatierer rundet die TMDB-Anzeige, Staffeln ersetzen bei Serien die Folgenlänge und der Home-Knopf öffnet die Bibliothek. Der Serien-Mapper verwendet `number_of_seasons` aus der JSON-Fixture.
- Detailseiten-Interaktionen: Halbe Sterne per Tippen und Ziehen, Zurücksetzen durch erneutes Tippen, Watchlist-Dialog schließt beim Hinzufügen und nach „Neue Liste“ und markiert vorhandene Einträge. Provider-Tests halten die Schreib-Futures offen und prüfen die sofortige Rückmeldung sowie einen späteren Fehler.
- Bildergalerie: Mapper (Sprachreihenfolge, Duplikate, leere Pfade, Obergrenze), Request-Parameter, Mosaik mit 0 bis 3 und vielen Bildern, Index beim Antippen, Vollbild mit Startindex (auch außerhalb der Liste), Wischen, Vorschauleiste, Querformat, mittige Film- und Serien-Ladefiguren in der Großansicht, fertig animiertes Papierplakat bei leerer Vollbildansicht, Route mit Schließen sowie kein Trailerstart beim Drehen in der Galerie. Bilder laden in Tests nicht, daher `pump` statt `pumpAndSettle`. Die Zoom-Geste ist nicht automatisiert getestet.
- Besetzung: Mapper kürzt nicht, Reihe mit höchstens 20 Einträgen und „Alle anzeigen“ nur bei längerer Besetzung, Liste bis zum letzten Eintrag scrollbar.
- Personenfotos: Mapper (Reihenfolge, Duplikate, leere Pfade, Titelbilder aus der Filmografie, Index der Titelbilder), Request-Parameter, Mosaik mit 2 bis 5 und vielen Fotos, Index beim Antippen, ausgeblendeter Abschnitt bei einem Foto, Öffnen und Schließen der Vollbildansicht, Porträt-Platzhalter beim Laden der Großansicht sowie das Papierplakat mit Initialen auf der Detailseite ohne Porträt und in der leeren Vollbildansicht.
- Trailer: Ein Player-Ersatz über `trailerPlayerProvider` verhindert WebView- und YouTube-Aufrufe. Die Widget-Tests wechseln `tester.view.physicalSize` und prüfen den Vollbildstart mit dem ersten Trailer, die Pause beim Zurückdrehen und die Pause beim Überdecken der Detailroute. Ein ersetzter Android-MethodChannel bestätigt das Aus- und Einblenden der Systemleisten. Die Playerfläche erhält im Querformat die gesamte Ansichtsgröße. Ein weiterer Test simuliert einen ausbleibenden Start, einen geblockten Autostart sowie einen Playerfehler und prüft „Erneut versuchen“ und den externen YouTube-Link.
- Watchlists (Provider & Widgets): Ableitung der aktiven Liste, Anlegen und Umbenennen, Nachrücken und Wiederherstellen von `currentWatchlistId` bei Listen-Löschung und Undo, Erhalt der Alt-Sortierfelder, zweite Löschung ersetzt das erste Undo. Die Einträge stehen als Cover-Raster mit zwei Spalten da, der Plus-Button öffnet die Suche, Umbenennen und Löschen liegen im „⋯“-Menü. Langes Drücken öffnet eine Rückfrage. Abbruch und Kontowechsel lassen den Eintrag stehen. Listen- und Item-Undo funktionieren bei offenen Schreib-Futures; die Undo-Kachel steht am Platz des Covers und läuft ab, der Hinweis zum gelöschten Listen-Undo ebenso. Ein UID-Wechsel verwirft Undo und blockiert fremde Schreibvorgänge und Fehlermeldungen. Tests decken auch Rollback beim Entfernen eines Eintrags, leere Zustände, Ladefehler mit Retry und Navigation ab.
- Watchlists (Repository): Undo stellt Listen-ID, Name, Erstellungszeit und die gelöschten Einträge wieder her. Der Rules-Test deckt zusätzlich den Fall ab, dass der Löschbatch einen Eintrag außerhalb des lokalen Snapshots auslässt.
- Mapper: Movie und TV inkl. FSK-Ermittlung (DE), Regie aus `credits` bzw. `aggregate_credits`, Trailer-Auswahl, fehlende Felder; Multi-Search (inkl. Filterung unbekannter `media_type`), Popular und Person (`combined_credits` mit zusammengeführten Darsteller-/Regie-Duplikaten).
- Bibliothekssuche: Bei null Treffern erscheinen Katalogtreffer ohne Hinweis, mit Treffer wird TMDB nicht gefragt, Filter ruhen, wenn die Suche nur ohne sie trifft, und kommen mit leerer Suche zurück, und ein leerer Katalog zeigt „Keine Treffer“ (`library_screen_test.dart`).
- Discover & Person: 300-ms-Debounce inkl. Abbruch veralteter Suchantworten, reaktive Filmografie-Sortierung mit `libraryProvider` über UID-Wechsel A → B, Personenseite mit Kopfbild, Eckdaten (auch Verstorbene), Leuchten samt Screenreader-Hinweis und Filter nach Filmen/Serien, `PersonScreen`-Widgets (Skeleton, Fehler + Retry, Navigation, ungültige `/person/:id`).
- UI-Abgleich Person + Suche: Das Profilfoto füllt die Seitenbreite, Name und Lebensdaten stehen an seinem unteren Rand. Der Home-Knopf öffnet die Bibliothek. Das Filmografie-Raster zeigt Bibliothekstitel zuerst, mit Leuchten, und führt Regie- und Darstellerrollen weiter auf. Die Suche prüft die gerundete 0–100-Bewertung sowie Leuchten und Screenreader-Hinweis bei gespeicherten Titeln in Hell- und Dunkelmodus.
- `TmdbClient`: 429 → Retry → Erfolg; 3× 429 → `TmdbFailure`.
- Refresher: wählt Einträge ab 150 Tagen und ohne `tmdbFetchedAt`, max. 20, Parallelität 4; Bewertung und `addedAt` bleiben, Abbruch ohne Netz, kein zweiter Lauf bei Änderungen.
- Push: Tap beim Kaltstart (Startseite darunter) und bei laufender App, Verwerfen ohne Sitzung, ungültiger Payload. Die SDK-Anbindung (`FirebasePushNotifications`) ist nur auf einem Gerät prüfbar.
- Settings: Token-Entfernung nur im eigenen Konto, Reihenfolge Listener → Cache → Abmelden, Zeitüberschreitung ohne Seiteneffekt, erzwungenes Abmelden, Account-Löschung mit richtigem und falschem Passwort, Widgets für „Über“, Design und Bestätigungsdialoge.
- Designs: Zuordnung zu Theme und `ThemeMode`, Kontrast (mindestens 4,5:1) je Palette, Übernahme des früheren `device.theme_mode` und Auswahl in den Einstellungen.
- Multi-Tenancy: Ohne UID wird Firestore beim Beobachten der Daten-Provider nicht initialisiert. Nach dem direkten Wechsel A → B liefern alle sechs Lese-Provider ausschließlich Daten von B, auch bei gleichen Dokument-IDs.
- Auth: Repository-Tests mocken `FirebaseAuth` und prüfen Commands, Nutzerwechsel, Re-Auth und Fehler-Mapping. Widget-Tests überschreiben das Repository für Login, Registrierung, Passwort-Reset und Bestätigung. Router-Tests prüfen Splash und Login, den frühen Sitzungswechsel während der Registrierung, den Bestätigungsstatus nach Reload und den einmaligen Hinweis je UID über einen Neustart hinweg. Alle Auth-Tests laufen ohne echten Firebase-Auth-Aufruf.
- Anmeldeseite: Bild, Anmelden, Umschalten auf „Registrieren“ mit erhaltenen Eingaben, Link zum Passwort-Zurücksetzen, Fehlertexte sowie Scrollbarkeit bei kleinem Bildschirm, großer Schrift und offener Tastatur. Der Router-Test prüft, dass eine laufende Registrierung auf der gesperrten Anmeldeseite bleibt.
- Alle Benachrichtigungen löschen: mehr als 500 Alerts in Batches mit offenen Schreib-Futures, inaktiver Alert auf der Detailseite, späterer `Failure`, UID-Wechsel (`PendingWriteFirestore` in `test/helpers/`), Widget-Tests für Rückfrage, Abbruch, Kontowechsel im Dialog und deaktivierte Aktion.
- Firestore-Mapping: Dokumentfelder, fehlende optionale Felder, ausstehende Server-Zeitstempel sowie Fehlerabbildung bei Streams und Commands.
- Offline-Schreibpfade: Der Firestore-Fake lässt Transaktionen mit einem simulierten Netzfehler scheitern. Die Repository-Tests prüfen, dass Watchlist-Items und vollständige Settings trotzdem geschrieben werden. Die native Offline-Queue und die ausstehende Server-Bestätigung bildet der Fake nicht ab.
- Alt-Prefs: Legacy-Schlüssel mit `flutter.`-Präfix, bestehende Zielwerte, kontogebundener Retry nach einem simulierten Netzfehler, Wiederholung nach Abschluss und geräteweite Schriftgröße.
- Rules: Zugriff als Eigentümer, fremde UID und anonymer Zugriff, einschließlich Subcollections, sowie Feldvalidierung bei Create und Update. Watchlist-Items können nur bei vorhandenem Eltern-Dokument angelegt oder geändert werden. Der Emulator weist das Anlegen von Eltern-Dokument und Items im selben Batch ab und bestätigt die getrennten, offline eingereihten Schreibvorgänge nach dem Wiederverbinden. Verwaiste Items lassen sich weiterhin löschen.
- Migration: Der [anonymisierte Beispiel-Export](../../functions/test/fixtures/rtdb-anonymized.json) wird im Demo-Projekt in die RTDB geladen. Der Test führt das Script im Dry-Run und wiederholt im Schreibmodus aus und prüft Duplikate, neuere Änderungen, Löschungen und den unveränderten RTDB-Stand. Danach ruft er den Löschhandler direkt mit beiden Emulatordatenbanken auf und prüft die rekursive Löschung einschließlich verwaister Subcollections.
- Functions (`checkAvailability` & `fetchFlatrateAvailability`): Deduplizierung über mehrere Nutzer (`collectionGroup('alerts')`), Promise-Pool-Parallelitätslimit, 429-Retry mit `Retry-After` (Sekunden) sowie exponentieller Backoff mit Jitter und Abbruch ohne API-Key in Fehlermeldungen/Logs, JustWatch-Text + `{ type, id }`-Payload, Bereinigen leerer `tokens`-Arrays, Entfernen ungültiger Tokens (`registration-token-not-registered`, `invalid-registration-token`), Löschen erledigter Alerts bzw. Erhalt bei vorübergehendem FCM-Fehler sowie Fehlerisolation pro Titel. Kinostart-Push am Starttag (nur Alerts, die vorher angelegt wurden, kein Push an anderen Tagen, Abruffehler isoliert) und `fetchGermanTheatricalRelease` (frühester DE-Termin Typ 2/3).
- Attribution: Provider-Abschnitt zeigt JustWatch, „Über“ zeigt TMDB-Hinweis.
- Integration ([`app_flow_test.dart`](../../integration_test/app_flow_test.dart)), drei Flows in einer Datei, damit die App nur einmal installiert wird (~25 s gesamt). Eigene Firebase-App im Demo-Projekt, TMDB/Push/Crashlytics per Override ([ADR-0019](../adr/0019-integrationstests-gegen-emulator.md)); jeder Test legt ein eigenes Konto an und löscht es am Ende:
  - Login → suchen → hinzufügen → bewerten → in Bibliothek sichtbar → löschen → Undo, am Ende Prüfung des Serverstands.
  - Titel → Watchlist-Dialog → neue Watchlist anlegen und Titel hinzufügen; Prüfung von Liste und Eintrag auf dem Server.
  - Registrieren → Bestätigung der E-Mail-Adresse wird verlangt (kein „Später“) → Abmelden.
  - Nicht abgedeckt: Alerts (brauchen ein Messaging-Token), Filter und Sortierung, Einstellungen, Personenseite, Offline-Verhalten, KI-Suche. Bei der KI-Suche fehlt ein Integrationstest mit echtem Modell: Der Emulator ersetzt Gemini nicht, ein Live-Aufruf wäre langsam, kostenpflichtig und nicht deterministisch. Abgedeckt sind Function (Fake-Modell), Rules, Repository, Provider, Widgets und der Vertrag per gemeinsamer Fixture ([11](11-ai-search.md#tests)).

## Ausführen
```powershell
flutter test
```
```powershell
firebase emulators:exec --only auth,firestore --project demo-movies "flutter test integration_test -d emulator-5554"
```

Der Integrationstest braucht einen laufenden Android-Emulator oder iOS-Simulator (ID aus `flutter devices`). Er installiert die App und deinstalliert sie danach, ein vorhandener Stand auf dem Gerät geht dabei verloren. In der CI läuft er auf einem Android-Emulator ([`integration.yml`](../../.github/workflows/integration.yml), [ADR-0023](../adr/0023-ci-auf-github-actions-ios-release-bei-codemagic.md)).
```powershell
npm --prefix functions test
```
```powershell
npm --prefix functions run test:rules
```

`test:rules` startet RTDB und Firestore für `demo-movies` und führt beide Rules-Suites sowie die Backend-Integration aus. GitHub Actions (`ci.yml`, Job `functions`) und Codemagic (`ios-testflight`) nutzen denselben Befehl.
