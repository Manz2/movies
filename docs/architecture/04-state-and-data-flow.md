# 04 – State & Datenfluss

> **Status:** umgesetzt (Stand 2026-12-06) – Rückmeldungen ohne Snackbar: [ADR-0024](../adr/0024-rueckmeldungen-ohne-snackbar.md).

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
  uid --> libActions[libraryActionsProvider<br/>Delete · Undo]
  uid --> wlRepo[watchlistRepositoryProvider]
  uid --> alertRepo[alertRepositoryProvider]
  uid --> settingsRepo[userSettingsRepositoryProvider]
  settingsRepo --> userSettings[userSettingsProvider]
  settingsRepo --> legacy[legacyUserPrefsMigrationProvider]
  wlRepo --> lists[watchlistsProvider und watchlistItemsProvider]
  wlRepo --> wlActions[watchlistActionsProvider<br/>CRUD · Auswahl · Listen- und Item-Undo]
  settingsRepo --> wlActions
  lists --> activeWl[visibleWatchlistsProvider · activeWatchlistProvider · visibleWatchlistItemsProvider]
  userSettings --> activeWl
  wlActions --> activeWl
  alertRepo --> alerts[alertsProvider]
  alertRepo --> alertActions[alertActionsProvider<br/>alle löschen]
  alerts --> alertActions
  libRepo --> library[libraryProvider<br/>AsyncValue&lt;List&lt;LibraryEntry&gt;&gt;]
  libRepo --> entry["libraryEntryProvider(MediaRef)"]
  libRepo --> libActions
  library --> totalCount[libraryTotalCountProvider]
  library --> filtered[filteredLibraryProvider<br/>Filter · Sort · Suche]
  filter --> filtered
  device[deviceSettingsProvider] --> filtered
  tmdb[tmdbClientProvider] --> details["titleDetailsProvider(MediaRef)"]
  details --> refresher[staleSummaryRefresher]
  library --> refresher
```

**Mandantenregel:** Jeder nutzerbezogene Provider hängt von `currentUidProvider` ab. Ohne UID liefern die Lese-Provider sofort leere Listen, `null` für einen Bibliothekseintrag oder die Standard-Settings. Geräte-Einstellungen (`deviceSettingsProvider`), auch die Standardsortierung, gelten unabhängig vom Konto. Bei einem Wechsel verwendet der öffentliche Provider die Stream-Instanz der neuen UID. Der Ladezustand dieser Instanz enthält keine vorherigen Daten der alten UID. [Sicherheit & Multi-Tenancy](06-security-and-multi-tenancy.md)

## Lesepfad Bibliothek (offline-first)
1. `libraryProvider` öffnet einen Snapshot-Listener auf `users/{uid}/library`.
2. Firestore liefert zwischengespeicherte Daten, sobald sie lokal verfügbar sind, und aktualisiert sie bei Verbindung zum Server.
3. Danach liefert Firestore nur Änderungen (Deltas). Es gibt **keinen eigenen Sync-Code** ([ADR-0003](../adr/0003-keine-eigene-lokale-datenbank.md)).
4. Die Bibliothek ist ein Raster mit zwei Titeln pro Reihe. Titel und Jahr liegen auf dem Poster, das nur dahinter weich gezeichnet und abgedunkelt ist. Seitenkopf und Suchfeld bilden zusammen einen `SliverFloatingHeader`: Er blendet beim Scrollen nach unten aus und beim Scrollen nach oben wieder ein.
5. `filteredLibraryProvider` filtert, sortiert und durchsucht die unveränderte Quellliste aus `libraryProvider` über `applyLibraryFilter` im Speicher (ein Durchlauf, stabile Reihenfolge bei Gleichstand, fehlende optionale Felder beim Sortieren am Ende). `libraryTotalCountProvider` liefert den Gesamtzähler stets aus der ungefilterten Quellliste. `libraryFilterProvider` und `libraryActionsProvider` beobachten `currentUidProvider` und setzen Filter, Suche und offene Undo-Tokens bei Abmeldung oder Kontowechsel zurück.

## Schreibpfad
- Direkte Schreiboperationen nutzen die Latency-Compensation und Offline-Queue des Firestore-SDKs. Watchlist-Items werden per `set` geschrieben. Die [Security Rules](06-security-and-multi-tenancy.md#security-rules-firestore) prüfen die Eltern-Watchlist bei der Synchronisierung.
- Die gewählte Watchlist liegt in den Geräte-Einstellungen ([ADR-0028](../adr/0028-watchlist-auswahl-pro-geraet-und-nach-oben.md)). Die folgenden Zeilen zu `currentWatchlistId` beschreiben nur noch den Altbestand.
- Settings-Commands übernehmen den aktuellen lokalen `UserSettings`-Stand des Aufrufers und schreiben `settings.currentWatchlistId` per `set` mit Merge; andere Felder im Dokument bleiben stehen. Bei Änderungen auf mehreren Geräten gewinnt der zuletzt synchronisierte Schreibvorgang.
- Schreib-Futures bleiben offline bis zur Serverantwort offen. Die UI zeigt Änderungen aus dem lokalen Stream an und wartet für Anzeige und Bedienung nicht auf die Bestätigung. Sie behandelt spätere Schreibfehler asynchron. [ADR-0016](../adr/0016-offline-schreibpfade.md)
- Nur `importLegacy` verwendet eine Transaktion. Sie benötigt eine Verbindung und ergänzt `currentWatchlistId` nur, wenn es fehlt. [ADR-0015](../adr/0015-alt-prefs-einmal-pro-geraet-uebernehmen.md)
- Beim Listenlöschen mit Undo stellt das Repository einen Batch mit dem Eltern-Dokument und bis zu 399 lokal sichtbaren Einträgen in die Firestore-Queue. Scheidet Undo aus, räumt es nach der Serverbestätigung verbleibende Einträge in Batches auf. Nach einem Abbruch kann die Bereinigung mit derselben ID wiederholt werden. Einträge außerhalb des ersten Batches bleiben bei Undo erhalten.
- Alert-Commands ändern Tokens atomar per `arrayUnion` und `arrayRemove`. Das Alert-Dokument wird mit dem eigenen Löschbefehl entfernt.
- **Alle Benachrichtigungen löschen (Einstellungen):** Nach der Rückfrage prüft die UI, ob noch dasselbe Konto angemeldet ist; ein Kontowechsel schließt den Dialog. `AlertActions.deleteAll(expectedUid:)` prüft die UID erneut und reiht alle Alerts aus `alertsProvider` über `AlertRepository.deleteAll` in Batches (450 Writes) in die Offline-Queue ein, ohne zwischen den Batches zu warten. Die Einstellungen melden den Erfolg sofort; ein späterer Schreibfehler erscheint als `Failure`, solange die Seite offen und dieselbe UID aktiv ist. Liste und Detailseite (`isTitleAlertActiveProvider`) folgen dem lokalen Snapshot. Alerts, die dieses Gerät noch nie geladen hat, bleiben ohne Verbindung erhalten.
- **Löschen mit Undo:** Langes Drücken auf ein Cover (für Screenreader die Aktion „Löschen“) öffnet im Widget eine Rückfrage. Nach einem Kontowechsel schließt sie sich und löscht nichts. Erst die Bestätigung ruft `LibraryActions.deleteEntry` auf. Diese Methode ruft `LibraryRepository.delete` direkt über die Offline-Queue auf, merkt sich die gelöschte `MediaRef` (`pendingDeletionRefs`) bis zum nächsten abgleichenden Firestore-Snapshot und veröffentlicht sofort ein UID-gebundenes `PendingLibraryUndo` – auch solange das Schreib-Future noch offen ist. Dadurch bleibt die Liste bei Rebuilds vor dem nächsten lokalen Snapshot konsistent. „Rückgängig“ prüft aktive UID und Token-ID, hebt die lokale Ausblendung auf und schreibt den ursprünglichen `LibraryEntry` über `LibraryRepository.put` unter derselben `MediaRef.key` zurück. Spätere Schreibfehler heben die lokale Ausblendung ebenfalls auf, werden asynchron als `Failure` gemeldet und nur angezeigt, solange dieselbe UID aktiv ist. Die Presentation zeigt das Undo nicht als Snackbar, sondern als `UndoPosterTile` an dem Platz im Raster, an dem das Cover stand (der Index wird beim Löschen im Widget gemerkt). Die Kachel läuft 6 Sekunden ab und ruft danach `clearUndo`; Fehler erscheinen als `InlineNotice` über dem Raster.
- **Standardsortierung speichern:** Filter-Sheet und Einstellungen rufen `DeviceSettingsNotifier.setDefaultSort` auf. Der Wert bleibt auf dem Gerät und braucht weder Konto noch Verbindung. [ADR-0020](../adr/0020-standardsortierung-pro-geraet.md)
- **Watchlists (offline-first):** Langes Drücken auf ein Cover öffnet eine Rückfrage. Ein Kontowechsel schließt die Rückfrage und verwirft offenes Undo. `WatchlistActions` bietet nach bestätigtem Listen- oder Item-Löschen sofort ein UID-gebundenes Undo an. Nur die jeweils jüngste Löschaktion bleibt rückgängig zu machen. Ein Item wird per `putItem` wiederhergestellt. Das Item-Undo ist wie in der Bibliothek eine `UndoPosterTile` im Raster, das Listen-Undo eine `InlineNotice` mit Countdown über dem Inhalt.
- **Listen-Undo:** `WatchlistActions` prüft aktive UID und Token-ID. Das Repository stellt das ursprüngliche Listen-Dokument mit derselben ID, demselben Namen und `createdAt` in die Offline-Queue. Sobald Firestore das Eltern-Dokument lokal meldet, reiht das Repository die Wiederherstellung der gelöschten Einträge in einem eigenen Batch ein. Die Rules prüfen `exists()` vor dem jeweiligen Commit. War die Liste aktuell, stellt die Aktion auch `currentWatchlistId` wieder her. Die UI wartet auf keine Serverbestätigung. Sie blendet gelöschte Listen und Einträge lokal aus und verarbeitet Schreibfehler für die aktive UID.
- `activeWatchlistProvider` priorisiert lokale Auswahl → Deep-Link-ID (`/watchlists/:id`) → `userSettingsProvider.currentWatchlistId` → erste vorhandene Watchlist.
- `updatedAt` wird immer mit `FieldValue.serverTimestamp()` gesetzt.

## Bibliothekssuche schwenkt in den Katalog um

Findet die Suche der Startseite nichts, zeigt sie die Treffer der Katalogsuche, statt nur „Keine Treffer“ zu melden.

1. `libraryCatalogQueryProvider` liefert den getrimmten Suchbegriff, solange die gefilterte Bibliothek leer ist (bei leerer Bibliothek sofort). `filteredLibraryProvider` setzt dafür aktive Filter aus, wenn die Suche nur ohne sie trifft; der gespeicherte Filter bleibt dabei unverändert und gilt wieder, sobald die Suche leer ist (`libraryFiltersSuspendedProvider`, das Filter-Icon zeigt dann keine Zahl). Sonst ist der Begriff `null`. Der Katalogmodus hat keinen Hinweis und kein „Zurück“; Leeren der Suche führt in die Bibliothek ([ADR-0031](../adr/0031-suche-ohne-hinweise-filter-pausieren.md)).
2. `LibraryScreen` übergibt den Begriff per `ref.listen` an `discoverQueryProvider` (`setQuery`, bei `null` `clear`). Der Debounce von 300 ms und das Verwerfen veralteter Antworten bleiben damit an einer Stelle.
3. `libraryCatalogResultsProvider` ist `null` ohne Umschwenken, gilt als ladend, bis `discoverQueryProvider` den Begriff übernommen hat (kein aufblitzendes „Keine Treffer“), und liefert danach `discoverResultsProvider`.
4. Den Zustand zeigen Farbe und Symbol der Suchleiste (Lupe, Weltkugel für den Katalog, KI-Zeichen mit Rand) und eine schlichte Zeile darunter in derselben Farbe („Nicht in deiner Bibliothek, Treffer aus TMDB“ bzw. „Vorschläge der KI zu deiner Beschreibung“). Weitere Hinweise gibt es nicht.
5. Die Darstellung kommt aus `DiscoverResultSlivers` (`shared/widgets`). Bleibt auch der Katalog leer und `aiSearchActiveProvider` ist wahr, übernimmt `AiSearchSection` ([11](11-ai-search.md)); `aiLastOutcomeProvider` hält die letzten KI-Treffer, damit sie bei einer geänderten Anfrage abgedunkelt stehen bleiben, statt neu zu laden.
6. „Suchen“ auf der Tastatur nimmt den Fokus vom Suchfeld, ein Tastatur-Knopf im Feld holt ihn zurück. Die Kopfzeile nennt bei aktiver Suche oder aktiven Filtern die Zahl der angezeigten Titel („n Titel“).

## Detailseite, Discover & Person
1. Navigation erfolgt **sofort** mit der `MediaRef` (`/title/movie/268`) bzw. Personen-ID (`/person/510`); vorhandene Daten aus `libraryEntryProvider(ref)` (Titel, Poster, Meta, Rating) werden sofort angezeigt.
2. `titleDetailsProvider(ref)` und `personDetailsProvider(personId)` laden mit **einem** TMDB-Request alle Abschnitte (siehe [Externe Dienste](05-external-services.md#tmdb)) und deaktivieren automatische Riverpod-Retries (`retry: _noRetry`), weil `TmdbClient` Retries bereits behandelt. Die Posterfläche hat ab dem ersten Frame ihre endgültige Höhe. Solange Auszug oder Poster laden, zeigt sie mittig den `TitlePlaceholder` (derselbe Punkteschwarm: Filmklappe bei Filmen, Röhrenfernseher bei Serien); ohne Poster oder bei Fehlern steht die Figur still. Nachladende Abschnitte zeigen Skeletons, bei Fehlern erscheint ein lokalisierter Fehlerzustand mit Retry; es gibt keinen blockierenden Lade-Dialog.
3. `discoverQueryProvider` entprellt Suchanfragen um 300 ms (Leeren wirkt sofort); `discoverResultsProvider` lädt `/search/multi` (ohne Suchtext leer) und verwirft veraltete Antworten bei schneller Eingabe. `discoverLibraryRefsProvider` und `personFilmographyProvider(personId)` leiten den Bibliotheksabgleich rein aus `libraryProvider` (UID-gebunden über `currentUidProvider`) ab, ohne die Quelllisten zu mutieren. Die Personenseite ist wie die Titel-Detailseite aufgebaut (`HeroScaffold`, `HeroImage`). Ihr Filmografie-Raster nutzt wie die Startseite `PosterTitleTile` (Text auf weichgezeichnetem Posterausschnitt), zeigt Bibliothekstitel zuerst, umgibt sie mit `LibraryGlow` und lässt sich auf Filme oder Serien einschränken; der Filter ist lokaler Widget-Zustand und erscheint nur, wenn beide Arten vorkommen. Das Profilfoto behält möglichst sein 2:3-Format, damit der Name unter dem Gesicht steht. Solange die Personendaten oder das Kopfbild laden, steht an dessen Stelle derselbe `PortraitPlaceholder` (ein `SwarmPlaceholder`: Punkte, die sich zu Kopf und Schultern sammeln). Das Seiten-Skeleton ist wie die geladene Seite aufgebaut, und die Bewegung folgt der Frame-Zeit, damit beim Wechsel nichts springt. Fehlt das Profilbild oder schlägt der Bildabruf fehl, setzt sich ein `PaperPoster` mit den Initialen aus Papierflächen zusammen. Die Titel-Detailseite verwendet das gleiche Widget mit Titelkürzel und, falls vorhanden, Erscheinungsjahr. Die Bewegung läuft einmal und endet auf dem fertigen Motiv. Mit reduzierter Bewegung erscheint das Motiv sofort. Papierflächen und Schrift übernehmen die Farben des gewählten App-Designs, auch in der dunklen Vollbildgalerie. Die Ladefigur malt die Seitenfarbe (`surface`) als Hintergrund, weil die Verläufe des Kopfbilds auf einer abweichenden dunklen Fläche Farbstreifen erzeugen. Aus demselben Grund liegt die Abdunklung am oberen Rand in dunklen Designs nur über dem geladenen Bild (`PosterImage.imageForeground`), im hellen Design auch über den Platzhaltern. `PosterImage` und `HeroImage` nehmen dafür optional `loadingPlaceholder` und `fallback` entgegen; ohne Angabe bleibt der Symbol-Platzhalter. Die KI-Suche ([11](11-ai-search.md)) hängt sich in dieselbe Trefferansicht: `aiSearchActiveProvider` (Begriff mindestens 3 Zeichen, `discoverResultsProvider` leer, `aiTitleOnlyProvider` aus) schaltet `AiSearchSection` und den KI-Zustand der Suchleiste, `aiSearchProvider(query)` liefert Lesart und Titel je Begriff. `aiTitleOnlyProvider` fällt beim Leeren der Suche zurück. Entdecken umgibt gespeicherte Titel in Reihen und Treffern mit `LibraryGlow`, zeigt beim großen Titel das grüne Etikett und formatiert TMDB-Bewertungen bei der Anzeige auf einer Skala von 0 bis 100.
4. Oscars kommen aus `oscarWinsProvider` (`keepAlive: true`, lazy geladene JSON-Map) bzw. `oscarWinsForImdbProvider(imdbId)`.
5. Ist der Titel in der Bibliothek und weicht der TMDB-Auszug inhaltlich ab oder fehlt/altert `tmdbFetchedAt` (≥ 150 Tage), schreibt `TitleActions.reconcileSummaryIfNeeded` über `reconcileLibraryEntrySummary` den aktualisierten `LibraryEntry` (unter Beibehaltung von `privateRating` und `addedAt`) UID-gebunden per `LibraryRepository.put` zurück.
6. Bibliotheks-, Bewertungs-, Watchlist- und Alert-Aktionen laufen ohne `BuildContext` über `TitleActions`, blockieren nicht auf offene Server-Bestätigungen ([ADR-0016](../adr/0016-offline-schreibpfade.md)) und melden asynchrone `Failure`s nur solange dieselbe UID aktiv ist. Der Alert-Toggle bezieht Berechtigung und Geräte-Token über `messagingTokenServiceProvider`. Ab dem Tippen dreht die Ladeanimation anstelle des Symbols in der Kachel (`isTogglingAlert`, mindestens `alertStepMinimumDurationProvider`, 1 s). Beim allerersten Aktivieren erscheint einmalig pro Gerät eine kurze Erklärung (`device.alert_explanation_seen`), die mit „Verstanden“ schließt.
7. Beim Antippen einer verfügbaren Watchlist startet `TitleActions` den Schreibvorgang. Der Dialog bleibt 2,5 Sekunden offen: Die Kachel zeigt „Hinzugefügt“ mit „Rückgängig“ (`TitleActions.removeFromWatchlist`), danach schließt er. Vorhandene Einträge sind mit einem Haken markiert. Die Watchlist-Kachel der Detailseite ist ausgewählt, solange `isTitleOnWatchlistProvider` den Titel auf einer Liste findet. Der Hauptknopf „Zur Bibliothek hinzufügen“ wird 4 Sekunden zur Quittung mit „Rückgängig“ (`TitleActions.undoAddToLibrary`). Eine abgelehnte Benachrichtigungs-Berechtigung färbt die Alert-Kachel und zeigt eine `InlineNotice`. Beim Neuanlegen wartet das Repository auf den lokalen Snapshot der Elternliste und reiht danach den Titel als zweiten Schreibvorgang ein. So bleibt die Reihenfolge auch ohne Serverbestätigung erhalten.
8. `StarRatingInput` übergibt halbe und ganze Werte an `TitleActions.setPrivateRating`. Bis zum Abgleich zeigt die Detailseite den ausstehenden Wert aus `pendingRatings`.
9. Zwischen Besetzung und Empfehlungen zeigt `TitleGallerySection` die Szenenbilder als Mosaik (ein großes, zwei kleine, „+N“ für die übrigen); ohne Bilder entfällt der Abschnitt. Antippen öffnet `/title/:type/:id/images?start=<Index>`. `TitleGalleryScreen` liest dasselbe `titleDetailsProvider(ref)` (kein zweiter Request, solange die Detailseite darunter liegt) und zeigt die Bilder immer dunkel mit Wischen, Zoom und Vorschauleiste (nur Hochformat). Während ein Bild in der Großansicht lädt, zeigt der `TitlePlaceholder` mittig auf Schwarz die Filmklappe oder den Röhrenfernseher. Leere Bilderlisten und fehlgeschlagene Bildabrufe in der Großansicht zeigen bei Titeln und Personen das Papierplakat mit passendem Hinweis. Ein fehlender oder ungültiger `start`-Wert wird auf die Liste begrenzt. Weil die Galerie eine eigene Route ist, startet Drehen dort keinen Trailer; wird sie im Querformat geschlossen, gilt wieder die Regel der Detailseite.
10. Die Personenseite zeigt zwischen Biografie und Filmografie die Porträts als Mosaik (`PersonGallerySection`: ein großes, vier kleine, „+N“; bei zwei bis vier Fotos alle gleich groß). Darunter steht eine waagerechte Reihe mit Titelbildern (`PersonDetails.backdropPaths`, bis zu 12 Hintergrundbilder der bekanntesten Titel der Filmografie), deren Indizes in der Vollbildansicht auf die Porträts folgen. Bei höchstens einem Foto und ohne Titelbilder entfällt der Abschnitt, weil das Foto schon das Kopfbild ist. Antippen öffnet `/person/:id/images?start=<Index>`; `PersonGalleryScreen` liest dasselbe `personDetailsProvider(personId)` und nutzt dieselbe Vollbildansicht wie die Titel, mit hochformatigen Vorschaubildern. Solange dort ein Bild lädt, steht an seiner Stelle der `PortraitPlaceholder` auf Schwarz (`ImageGalleryViewer.loadingPlaceholder`).
11. Die Besetzungsreihe (`TitleCastSection`) zeigt die ersten 20 Darsteller (`castPreviewCount`). Bei längerer Besetzung öffnet „Alle anzeigen“ `/title/:type/:id/cast`. `TitleCastScreen` zeigt alle als Raster großer Porträts (`PosterTitleTile`, auf dem Handy zwei Spalten) aus demselben `titleDetailsProvider(ref)` (kein zweiter Request); Antippen öffnet die Personenseite.

## KI-Suche
Details: [11 – KI-Suche](11-ai-search.md). Alle Provider in `lib/features/ai_search/application`.
1. `aiSearchRepositoryProvider` (keepAlive) liefert `FirebaseAiSearchRepository` (Callable `aiSearch`, `europe-west3`).
2. `aiTitleOnlyProvider` (`bool`): „Nur nach Titel suchen“; wird `false`, sobald `discoverQueryProvider` leer ist.
3. `aiSearchProvider(query)` hängt von `currentUidProvider` und `aiTitleOnlyProvider` ab und ist ohne Nutzer, bei kurzem Begriff oder gewähltem Schalter `null`. Er ruft die KI nur bei leerer Titelsuche auf, löst die Vorschläge über `TmdbClient` zu `DiscoverTitle` auf und hält das Ergebnis je Begriff (`ref.keepAlive()`). Fehler erscheinen als `AsyncError(Failure)`, ohne automatische Wiederholung.

## Navigation
- `go_router` wertet `authDestinationProvider` über `refreshListenable` neu aus. Auth-Zustand unbekannt → `/splash`. Abgemeldet → `/login` oder `/forgot-password`. `/login` meldet an und registriert; der Link unter dem Knopf schaltet um und behält die Eingaben. Angemeldet mit bestätigter Adresse → `/`. Eine abgeschlossene Registrierung mit unbestätigter Adresse führt zu `/verify-email`. Bei Bestandskonten bleibt der erste Hinweis überspringbar. [ADR-0017](../adr/0017-geraetelokale-email-verifizierung.md)
- Die Registrierung speichert zuerst die neue UID in den Geräte-Settings und versucht dann den ersten Mail-Versand. Der Router berücksichtigt den laufenden Vorgang, weil das SDK die neue Sitzung bereits während der Registrierung melden kann. Versandfehler erscheinen im Bestätigungsscreen. Nach „Ich habe bestätigt“ veröffentlicht `userChanges()` den aktualisierten Zustand und der Router öffnet bei bestätigter Adresse die Startseite.
- Ist `emailVerified` im gecachten Firebase-User `false`, gleicht `verificationRefreshProvider(uid)` den Stand einmal pro Sitzung und UID per `reloadUser` mit dem Server ab (Timeout 8 s). Bis dahin bleibt das Ziel `loading` (Splash). So erscheint die Bestätigungsnachfrage nicht auf einem Gerät, wenn die Adresse bereits anderswo bestätigt wurde. Schlägt der Abgleich fehl (z. B. offline), gilt der gecachte Stand.
- Während der Registrierung bleibt der Router auf `/login`. Login und Registrierung teilen sich eine Sperre für Sitzungswechsel, die Formular und Links bis zum Ende deaktiviert.
- Routen tragen nur IDs/Parameter, keine großen Objekte (`/title/:type/:id`, `/title/:type/:id/images`, `/title/:type/:id/cast`, `/person/:id`, `/person/:id/images`, `/watchlists/:id`).
- Push-Benachrichtigungen öffnen Titel per Deep-Link über den Router; es gibt keinen globalen `BuildContext`. `pendingPushTargetProvider` hält das Ziel eines Taps, bis die Anmeldung feststeht, und verwirft es ohne Sitzung. `pushNavigationProvider` (`app/push_navigation.dart`) öffnet danach `/title/:type/:id`; beim Kaltstart liegt die Startseite darunter.
- Die Einstellungen (`/settings`) sind über den Seitenkopf der Bibliothek erreichbar.

## Hintergrund-Auffrischung
`App` beobachtet `staleSummaryRefresherProvider`. Er läuft einmal pro App-Start und Konto, wartet auf die erste nicht leere Bibliothek, lädt veraltete Einträge über `titleDetailsProvider` und schreibt nur den Auszug (`LibraryRepository.updateSummary`). [Regeln](05-external-services.md#tmdb-nutzungsbedingungen)

## Einstellungen
| Art | Beispiele | Speicherort | Provider |
|---|---|---|---|
| Nutzerbezogen | aktuelle Watchlist | `users/{uid}.settings` | `userSettingsProvider` |
| Gerätebezogen | Design (`AppDesign`), Schriftgröße, Standardsortierung und Richtung, Einführungshinweis zur KI-Suche gesehen (nicht mehr genutzt) | `SharedPreferencesWithCache` (Schlüssel `device.*`, Allowlist) | `deviceSettingsProvider` |
| Gerätebezogen pro UID | Registrierte Konten und bereits angezeigte Bestätigungshinweise | `SharedPreferencesWithCache` (Auth-Schlüssel in der Geräte-Allowlist) | `verificationHistoryProvider` |

Die Schriftgröße skaliert den Text app-weit zusätzlich zur Systemeinstellung (`MaterialApp.builder`, Basis 16).

`SharedPreferencesWithCache` wird in `bootstrap()` geladen und per Override in `sharedPreferencesProvider` gegeben, damit Design und Schriftgröße ab dem ersten Frame gelten.

`App` leitet aus `AppDesign` Theme, Dark-Theme und `ThemeMode` ab (`AppTheme.lightFor`/`darkFor`/`modeFor`) und richtet die Systemleisten nach der Helligkeit des Designs (`AppTheme.overlayStyleFor`: Symbole der Statusleiste, transparente Android-Navigationsleiste; `bootstrap()` aktiviert dafür `edgeToEdge`). [ADR-0022](../adr/0022-waehlbare-designs.md)

Beim Laden werden Legacy-Schriftgröße und -Sortierung übernommen, falls der jeweilige Geräteschlüssel fehlt ([ADR-0020](../adr/0020-standardsortierung-pro-geraet.md)). Ebenso wird aus dem früheren `device.theme_mode` das Design `device.design` ([ADR-0022](../adr/0022-waehlbare-designs.md)). `App` aktiviert `legacyUserPrefsMigrationProvider` beim Start. Der Import wartet auf die erste UID und ergänzt nur die fehlende `currentWatchlistId`. [ADR-0015](../adr/0015-alt-prefs-einmal-pro-geraet-uebernehmen.md)
