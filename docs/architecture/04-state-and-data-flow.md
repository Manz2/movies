# 04 – State & Datenfluss

> **Status:** in Umsetzung – Basis-Provider (`authStateProvider`, `currentUidProvider`, `firestoreProvider`, `tmdbClientProvider`, `deviceSettingsProvider`, `routerProvider`) stehen (Phase 1); Feature-Provider folgen ab Phase 2

## Riverpod als State und DI
Alle Abhängigkeiten (Firestore, Auth, `TmdbClient`, Repositories) und aller Zustand werden über Riverpod-Provider bereitgestellt ([ADR-0001](../adr/0001-riverpod-als-state-management.md)). Provider werden mit `riverpod_generator` (`@riverpod`) definiert.

Faustregeln:
- **Streams** aus Firestore → `StreamProvider` (generiert: Funktion, die `Stream<T>` liefert).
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
  uid --> userSettings[userSettingsProvider]
  libRepo --> library[libraryProvider<br/>Stream&lt;List&lt;LibraryEntry&gt;&gt;]
  library --> filtered[filteredLibraryProvider<br/>Filter · Sort · Suche]
  filter[libraryFilterProvider<br/>Notifier] --> filtered
  userSettings --> filtered
  tmdb[tmdbClientProvider] --> details[titleDetailsProvider&#40;MediaRef&#41;]
  library --> entry[libraryEntryProvider&#40;MediaRef&#41;]
  details --> refresher[staleSummaryRefresher]
  library --> refresher
```

**Mandantenregel:** Jeder nutzerbezogene Provider hängt (direkt oder indirekt) von `currentUidProvider` ab. Ändert sich die UID (Logout/Login), werden alle abhängigen Provider verworfen und neu aufgebaut – Daten eines vorherigen Nutzers können nicht sichtbar bleiben. Details: [Sicherheit & Multi-Tenancy](06-security-and-multi-tenancy.md).

## Lesepfad Bibliothek (offline-first)
1. `libraryProvider` öffnet einen Snapshot-Listener auf `users/{uid}/library`.
2. Die **erste Emission kommt aus dem Firestore-Offline-Cache** – die Liste ist ohne Netz sofort da.
3. Danach liefert Firestore nur Änderungen (Deltas). Es gibt **keinen eigenen Sync-Code** ([ADR-0003](../adr/0003-keine-eigene-lokale-datenbank.md)).
4. `filteredLibraryProvider` filtert, sortiert und durchsucht die immutable Liste im Speicher (ein Durchlauf, < 5 ms bei ~1000 Einträgen). Der Gesamtzähler kommt aus der ungefilterten Liste.

## Schreibpfad
- Schreiben geht direkt an Firestore. Durch Latency-Compensation erscheint die Änderung sofort im Stream; die Offline-Queue von Firestore übernimmt das erneute Senden.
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
