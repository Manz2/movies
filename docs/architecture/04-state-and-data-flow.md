# 04 – State & Datenfluss

> **Status:** in Umsetzung – Basis-Provider umgesetzt (Phase 1). UID-gebundene Lese- und Repository-Provider, Alt-Prefs-Übernahme und Offline-Schreibpfade für Settings und Watchlist-Items umgesetzt (Phase 2b). Filter, Screen-State und Detailseiten folgen in Phase 3.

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
  authState[authStateProvider<br/>Stream&lt;User?&gt;] --> uid[currentUidProvider]
  uid --> libRepo[libraryRepositoryProvider]
  uid --> wlRepo[watchlistRepositoryProvider]
  uid --> alertRepo[alertRepositoryProvider]
  uid --> settingsRepo[userSettingsRepositoryProvider]
  settingsRepo --> userSettings[userSettingsProvider]
  settingsRepo --> legacy[legacyUserPrefsMigrationProvider]
  wlRepo --> lists[watchlistsProvider und watchlistItemsProvider]
  alertRepo --> alerts[alertsProvider]
  libRepo --> library[libraryProvider<br/>AsyncValue&lt;List&lt;LibraryEntry&gt;&gt;]
  libRepo --> entry[libraryEntryProvider&#40;MediaRef&#41;]
  library --> filtered[filteredLibraryProvider<br/>Filter · Sort · Suche]
  filter[libraryFilterProvider<br/>Notifier] --> filtered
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
4. In Phase 3 filtert, sortiert und durchsucht `filteredLibraryProvider` die immutable Liste im Speicher (ein Durchlauf, Ziel < 5 ms bei ~1000 Einträgen). Der Gesamtzähler kommt aus der ungefilterten Liste.

## Schreibpfad
- Direkte Schreiboperationen nutzen die Latency-Compensation und Offline-Queue des Firestore-SDKs. Watchlist-Items werden per `set` geschrieben. Die [Security Rules](06-security-and-multi-tenancy.md#security-rules-firestore) prüfen die Eltern-Watchlist bei der Synchronisierung.
- Settings-Commands übernehmen den aktuellen lokalen `UserSettings`-Stand des Aufrufers und schreiben die vollständige `settings`-Map per `set` mit Merge. Bei schnellen Folgeaktionen verwendet der Aufrufer den Stand einschließlich lokaler, noch nicht bestätigter Änderungen. Bei Änderungen auf mehreren Geräten gewinnt der zuletzt synchronisierte Schreibvorgang für die drei Settings-Felder.
- Schreib-Futures bleiben offline bis zur Serverantwort offen. Die UI zeigt Änderungen aus dem lokalen Stream an und wartet für Anzeige und Bedienung nicht auf die Bestätigung. Sie behandelt spätere Schreibfehler asynchron. [ADR-0016](../adr/0016-offline-schreibpfade.md)
- Nur `importLegacy` verwendet eine Transaktion. Sie benötigt eine Verbindung und ergänzt ausschließlich fehlende Settings-Felder. [ADR-0015](../adr/0015-alt-prefs-einmal-pro-geraet-uebernehmen.md)
- Beim Löschen einer Watchlist entfernt das Repository das Eltern-Dokument zuerst und leert die Subcollection anschließend in Batches. Nach einem Abbruch kann der Löschbefehl mit derselben ID wiederholt werden.
- Alert-Commands ändern Tokens atomar per `arrayUnion` und `arrayRemove`. Das Alert-Dokument wird mit dem eigenen Löschbefehl entfernt.
- **Löschen mit Undo:** `delete` auf das Dokument; der Screen hält das gelöschte `LibraryEntry` und schreibt es bei „Rückgängig“ per `set` mit derselben Doc-ID zurück.
- `updatedAt` wird immer mit `FieldValue.serverTimestamp()` gesetzt.

## Detailseite
1. Navigation erfolgt **sofort** mit der `MediaRef` (`/title/movie/268`); vorhandene Daten aus der Bibliothek (Titel, Poster) werden als Platzhalter angezeigt.
2. `titleDetailsProvider(ref)` lädt mit **einem** TMDB-Request alle Abschnitte (siehe [Externe Dienste](05-external-services.md#tmdb)). Jeder Abschnitt zeigt bis dahin ein Skeleton; es gibt keinen blockierenden Lade-Dialog.
3. Oscars kommen aus `oscarWinsProvider` (lazy geladene JSON-Map).
4. Ist der Titel in der Bibliothek und weicht der TMDB-Auszug ab, wird er mit neuem `tmdbFetchedAt` zurückgeschrieben.

## Navigation
- `go_router` mit `redirect` auf Basis von `authStateProvider` (`routerProvider`, Brücke über `refreshListenable`): Auth-Zustand unbekannt → `/splash`, nicht eingeloggt → `/login`, eingeloggt auf Splash/Login → `/`. E-Mail unbestätigt → `/verify-email` kommt mit dem Auth-Feature (Phase 3).
- Routen tragen nur IDs/Parameter, keine großen Objekte (`/title/:type/:id`, `/person/:id`, `/watchlists/:id`).
- Push-Benachrichtigungen öffnen Titel per Deep-Link über den Router; es gibt keinen globalen `BuildContext`.

## Einstellungen
| Art | Beispiele | Speicherort | Provider |
|---|---|---|---|
| Nutzerbezogen | Default-Sortierung, Richtung, aktuelle Watchlist | `users/{uid}.settings` | `userSettingsProvider` |
| Gerätebezogen | Theme, Schriftgröße, Listen-/Cover-Ansicht | `SharedPreferencesWithCache` (Schlüssel `device.*`, Allowlist) | `deviceSettingsProvider` |

`SharedPreferencesWithCache` wird in `bootstrap()` geladen und per Override in `sharedPreferencesProvider` gegeben, damit Theme und Schriftgröße ab dem ersten Frame gelten.

Beim Laden wird die Legacy-Schriftgröße übernommen, falls der Geräteschlüssel fehlt. `App` aktiviert `legacyUserPrefsMigrationProvider` beim Start. Der Import wartet auf die erste UID und ergänzt nur fehlende Firestore-Felder. [ADR-0015](../adr/0015-alt-prefs-einmal-pro-geraet-uebernehmen.md)
