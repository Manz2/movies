# 04 – State & Datenfluss

> **Status:** in Umsetzung – Basis-Provider (Phase 1), UID-gebundene Lese- und Repository-Provider, Alt-Prefs-Übernahme und Offline-Schreibpfade (Phase 2b), Auth-State und Auth-Formulare (Phase 3.1), Library-Suche, Filter, Sortierung und Wischlöschen mit Undo (Phase 3.2), Oscars-Lookup, Title-Details, Auszug-Abgleich und Alert-Toggle (Phase 3.3), Discover-Suche mit Debounce und Person-Filmografie mit Bibliotheksabgleich Watchlists-Verwaltung und Item-Undo, `StaleSummaryRefresher`, Push-Navigation und Settings (Phase 3) umgesetzt.

## Riverpod als State und DI
Alle Abhängigkeiten (Firestore, Auth, `TmdbClient`, Repositories) und aller Zustand werden über Riverpod-Provider bereitgestellt ([ADR-0001](../adr/0001-riverpod-als-state-management.md)). Provider werden mit `riverpod_generator` (`@riverpod`) definiert.

Faustregeln:
- **Streams** aus Firestore → private, generierte `StreamProvider`-Families mit der UID als Teil des Schlüssels. Öffentliche Lese-Provider liefern `AsyncValue<T>`.
- **Einmalige Ladevorgänge** (TMDB) → `FutureProvider` mit Parametern (Family), `keepAlive` nur wo begründet.
- **Aktionen mit Zustand** (z. B. Formular, Filter) → `Notifier`/`AsyncNotifier`.
- **Abgeleiteter Zustand** (Filter, Sortierung, Zähler) → eigener Provider, der andere `watch`t; nie im Widget berechnen.
- Widgets lesen mit `ref.watch(provider.select(...))`, um Rebuilds klein zu halten.

## Providergraph (Kern)

```mermaid
flowchart TB
  authRepo[authRepositoryProvider] --> authState[authStateProvider<br/>Stream&lt;AuthUser?&gt;]
  closing[sessionClosingProvider] --> uid
  push[pushNotificationsProvider] --> pending[pendingPushTargetProvider]
  destination --> pending
  pending --> pushNav[pushNavigationProvider]
  pushNav --> router
  authState --> uid[currentUidProvider]
  authState --> destination[authDestinationProvider]
  history[verificationHistoryProvider] --> destination
  registration[registrationProvider] --> destination
  destination --> router[routerProvider]
  uid --> libRepo[libraryRepositoryProvider]
  uid --> filter[libraryFilterProvider<br/>Notifier]
  uid --> libActions[libraryActionsProvider<br/>Delete · Undo · Default-Sort]
  uid --> wlRepo[watchlistRepositoryProvider]
  uid --> alertRepo[alertRepositoryProvider]
  uid --> settingsRepo[userSettingsRepositoryProvider]
  settingsRepo --> userSettings[userSettingsProvider]
  settingsRepo --> legacy[legacyUserPrefsMigrationProvider]
  wlRepo --> lists[watchlistsProvider und watchlistItemsProvider]
  wlRepo --> wlActions[watchlistActionsProvider<br/>CRUD · Auswahl · Item-Undo]
  settingsRepo --> wlActions
  lists --> activeWl[visibleWatchlistsProvider · activeWatchlistProvider · visibleWatchlistItemsProvider]
  userSettings --> activeWl
  wlActions --> activeWl
  alertRepo --> alerts[alertsProvider]
  libRepo --> library[libraryProvider<br/>AsyncValue&lt;List&lt;LibraryEntry&gt;&gt;]
  libRepo --> entry[libraryEntryProvider&#40;MediaRef&#41;]
  libRepo --> libActions
  settingsRepo --> libActions
  library --> totalCount[libraryTotalCountProvider]
  library --> filtered[filteredLibraryProvider<br/>Filter · Sort · Suche]
  filter --> filtered
  userSettings --> filtered
  tmdb[tmdbClientProvider] --> details[titleDetailsProvider&#40;MediaRef&#41;]
  details --> refresher[staleSummaryRefresher]
  library --> refresher
```

**Mandantenregel:** Jeder nutzerbezogene Provider hängt von `currentUidProvider` ab. Ohne UID liefern die Lese-Provider sofort leere Listen, `null` für einen Bibliothekseintrag oder die Standard-Settings. Bei einem Wechsel verwendet der öffentliche Provider die Stream-Instanz der neuen UID. Der Ladezustand dieser Instanz enthält keine vorherigen Daten der alten UID. [Sicherheit & Multi-Tenancy](06-security-and-multi-tenancy.md)

## Lesepfad Bibliothek (offline-first)
1. `libraryProvider` öffnet einen Snapshot-Listener auf `users/{uid}/library`.
2. Firestore liefert zwischengespeicherte Daten, sobald sie lokal verfügbar sind, und aktualisiert sie bei Verbindung zum Server.
3. Danach liefert Firestore nur Änderungen (Deltas). Es gibt **keinen eigenen Sync-Code** ([ADR-0003](../adr/0003-keine-eigene-lokale-datenbank.md)).
4. `filteredLibraryProvider` filtert, sortiert und durchsucht die unveränderte Quellliste aus `libraryProvider` über `applyLibraryFilter` im Speicher (ein Durchlauf, stabile Reihenfolge bei Gleichstand, fehlende optionale Felder beim Sortieren am Ende). `libraryTotalCountProvider` liefert den Gesamtzähler stets aus der ungefilterten Quellliste. `libraryFilterProvider` und `libraryActionsProvider` beobachten `currentUidProvider` und setzen Filter, Suche und offene Undo-Tokens bei Abmeldung oder Kontowechsel zurück.

## Schreibpfad
- Direkte Schreiboperationen nutzen die Latency-Compensation und Offline-Queue des Firestore-SDKs. Watchlist-Items werden per `set` geschrieben. Die [Security Rules](06-security-and-multi-tenancy.md#security-rules-firestore) prüfen die Eltern-Watchlist bei der Synchronisierung.
- Settings-Commands übernehmen den aktuellen lokalen `UserSettings`-Stand des Aufrufers und schreiben die vollständige `settings`-Map per `set` mit Merge. Bei schnellen Folgeaktionen verwendet der Aufrufer den Stand einschließlich lokaler, noch nicht bestätigter Änderungen. Bei Änderungen auf mehreren Geräten gewinnt der zuletzt synchronisierte Schreibvorgang für die drei Settings-Felder.
- Schreib-Futures bleiben offline bis zur Serverantwort offen. Die UI zeigt Änderungen aus dem lokalen Stream an und wartet für Anzeige und Bedienung nicht auf die Bestätigung. Sie behandelt spätere Schreibfehler asynchron. [ADR-0016](../adr/0016-offline-schreibpfade.md)
- Nur `importLegacy` verwendet eine Transaktion. Sie benötigt eine Verbindung und ergänzt ausschließlich fehlende Settings-Felder. [ADR-0015](../adr/0015-alt-prefs-einmal-pro-geraet-uebernehmen.md)
- Beim Löschen einer Watchlist entfernt das Repository das Eltern-Dokument zuerst und leert die Subcollection anschließend in Batches. Nach einem Abbruch kann der Löschbefehl mit derselben ID wiederholt werden.
- Alert-Commands ändern Tokens atomar per `arrayUnion` und `arrayRemove`. Das Alert-Dokument wird mit dem eigenen Löschbefehl entfernt.
- **Löschen mit Undo:** `LibraryActions.deleteEntry` ruft `LibraryRepository.delete` direkt über die Offline-Queue auf, merkt sich die weggewischte `MediaRef` (`pendingDeletionRefs`) bis zum nächsten abgleichenden Firestore-Snapshot und veröffentlicht sofort ein UID-gebundenes `PendingLibraryUndo` – auch solange das Schreib-Future noch offen ist. Dadurch bleibt die Liste bei Rebuilds vor dem nächsten lokalen Snapshot konsistent. „Rückgängig“ prüft aktive UID und Token-ID, hebt die lokale Ausblendung auf und schreibt den ursprünglichen `LibraryEntry` über `LibraryRepository.put` unter derselben `MediaRef.key` zurück. Spätere Schreibfehler heben die lokale Ausblendung ebenfalls auf, werden asynchron als `Failure` gemeldet und nur angezeigt, solange dieselbe UID aktiv ist.
- **Standardsortierung speichern:** `LibraryActions.saveDefaultSort` schreibt nur, wenn ein gültiger `UserSettings`-Snapshot (`AsyncData`) vorliegt, damit `UserSettingsRepository.setSort` bestehende Felder wie `currentWatchlistId` erhält.
- **Watchlists (offline-first):** `WatchlistActions` kapselt Auswahl (`setCurrentWatchlist`), Anlegen (mit `clockProvider` und automatischer Aktivierung), Umbenennen, Löschen (mit Nachrücken bzw. Zurücksetzen von `currentWatchlistId`) sowie Item-Wischlöschen mit UID-gebundenem `PendingWatchlistItemUndo` und Rückgängig per `putItem`. Alle Schreibvorgänge laufen ohne Blockieren der UI oder Dialoge; lokal gelöschte Listen/Items werden bis zum nächsten Firestore-Snapshot ausgeblendet und bei asynchronen Schreibfehlern auf derselben UID zurückgerollt. `activeWatchlistProvider` priorisiert lokale Auswahl → Deep-Link-ID (`/watchlists/:id`) → `userSettingsProvider.currentWatchlistId` → erste vorhandene Watchlist.
- `updatedAt` wird immer mit `FieldValue.serverTimestamp()` gesetzt.

## Detailseite, Discover & Person
1. Navigation erfolgt **sofort** mit der `MediaRef` (`/title/movie/268`, optional `?autoplay=true`) bzw. Personen-ID (`/person/510`); vorhandene Daten aus `libraryEntryProvider(ref)` (Titel, Poster, Meta, Rating) werden sofort angezeigt.
2. `titleDetailsProvider(ref)` und `personDetailsProvider(personId)` laden mit **einem** TMDB-Request alle Abschnitte (siehe [Externe Dienste](05-external-services.md#tmdb)) und deaktivieren automatische Riverpod-Retries (`retry: _noRetry`), weil `TmdbClient` Retries bereits behandelt. Bis dahin zeigen nachladende Abschnitte Skeletons, bei Fehlern erscheint ein lokalisierter Fehlerzustand mit Retry; es gibt keinen blockierenden Lade-Dialog.
3. `discoverQueryProvider` entprellt Suchanfragen um 300 ms (Leeren wirkt sofort); `discoverResultsProvider` lädt ohne Suchtext beliebte Filme oder Serien (`discoverPopularTypeProvider`), sonst `/search/multi`, und verwirft veraltete Antworten bei schneller Eingabe. `discoverLibraryRefsProvider` und `personFilmographyProvider(personId)` leiten den Bibliotheksabgleich rein aus `libraryProvider` (UID-gebunden über `currentUidProvider`) ab, ohne die Quelllisten zu mutieren.
4. Oscars kommen aus `oscarWinsProvider` (`keepAlive: true`, lazy geladene JSON-Map) bzw. `oscarWinsForImdbProvider(imdbId)`.
5. Ist der Titel in der Bibliothek und weicht der TMDB-Auszug inhaltlich ab oder fehlt/altert `tmdbFetchedAt` (≥ 150 Tage), schreibt `TitleActions.reconcileSummaryIfNeeded` über `reconcileLibraryEntrySummary` den aktualisierten `LibraryEntry` (unter Beibehaltung von `privateRating` und `addedAt`) UID-gebunden per `LibraryRepository.put` zurück.
6. Bibliotheks-, Bewertungs-, Watchlist- und Alert-Aktionen laufen ohne `BuildContext` über `TitleActions`, blockieren nicht auf offene Server-Bestätigungen ([ADR-0016](../adr/0016-offline-schreibpfade.md)) und melden asynchrone `Failure`s nur solange dieselbe UID aktiv ist. Der Alert-Toggle bezieht Berechtigung und Geräte-Token über `messagingTokenServiceProvider`.

## Navigation
- `go_router` wertet `authDestinationProvider` über `refreshListenable` neu aus. Auth-Zustand unbekannt → `/splash`. Abgemeldet → `/login`, `/register` oder `/forgot-password`. Angemeldet mit bestätigter Adresse → `/`. Eine abgeschlossene Registrierung mit unbestätigter Adresse führt zu `/verify-email`. Bei Bestandskonten bleibt der erste Hinweis überspringbar. [ADR-0017](../adr/0017-geraetelokale-email-verifizierung.md)
- Die Registrierung speichert zuerst die neue UID in den Geräte-Settings und versucht dann den ersten Mail-Versand. Der Router berücksichtigt den laufenden Vorgang, weil das SDK die neue Sitzung bereits während der Registrierung melden kann. Versandfehler erscheinen im Bestätigungsscreen. Nach „Ich habe bestätigt“ veröffentlicht `userChanges()` den aktualisierten Zustand und der Router öffnet bei bestätigter Adresse die Startseite.
- Login und Registrierung teilen sich eine Sperre für Sitzungswechsel. Sie bleibt beim Zurücknavigieren bestehen und deaktiviert das Login-Formular bis zum Ende der Registrierung.
- Routen tragen nur IDs/Parameter, keine großen Objekte (`/title/:type/:id`, `/person/:id`, `/watchlists/:id`).
- Push-Benachrichtigungen öffnen Titel per Deep-Link über den Router; es gibt keinen globalen `BuildContext`. `pendingPushTargetProvider` hält das Ziel eines Taps, bis die Anmeldung feststeht, und verwirft es ohne Sitzung. `pushNavigationProvider` (`app/push_navigation.dart`) öffnet danach `/title/:type/:id`; beim Kaltstart liegt die Startseite darunter.
- Die Einstellungen (`/settings`) sind über die AppBar der Bibliothek erreichbar.

## Hintergrund-Auffrischung
`App` beobachtet `staleSummaryRefresherProvider`. Er läuft einmal pro App-Start und Konto, wartet auf die erste nicht leere Bibliothek, lädt veraltete Einträge über `titleDetailsProvider` und schreibt nur den Auszug (`LibraryRepository.updateSummary`). [Regeln](05-external-services.md#tmdb-nutzungsbedingungen)

## Einstellungen
| Art | Beispiele | Speicherort | Provider |
|---|---|---|---|
| Nutzerbezogen | Default-Sortierung, Richtung, aktuelle Watchlist | `users/{uid}.settings` | `userSettingsProvider` |
| Gerätebezogen | Theme, Schriftgröße, Listen-/Cover-Ansicht | `SharedPreferencesWithCache` (Schlüssel `device.*`, Allowlist) | `deviceSettingsProvider` |
| Gerätebezogen pro UID | Registrierte Konten und bereits angezeigte Bestätigungshinweise | `SharedPreferencesWithCache` (Auth-Schlüssel in der Geräte-Allowlist) | `verificationHistoryProvider` |

Die Schriftgröße skaliert den Text app-weit zusätzlich zur Systemeinstellung (`MaterialApp.builder`, Basis 16).

`SharedPreferencesWithCache` wird in `bootstrap()` geladen und per Override in `sharedPreferencesProvider` gegeben, damit Theme und Schriftgröße ab dem ersten Frame gelten.

Beim Laden wird die Legacy-Schriftgröße übernommen, falls der Geräteschlüssel fehlt. `App` aktiviert `legacyUserPrefsMigrationProvider` beim Start. Der Import wartet auf die erste UID und ergänzt nur fehlende Firestore-Felder. [ADR-0015](../adr/0015-alt-prefs-einmal-pro-geraet-uebernehmen.md)
