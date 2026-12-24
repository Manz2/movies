# 05 – Externe Dienste

> **Status:** umgesetzt (Stand 2026-12-06) – `checkAvailability` und `onUserDeleted` laufen in `europe-west3` in Prod, die Push-Zustellung ist auf einem Gerät geprüft.

## TMDB

### Client
- Ein `TmdbClient` (`core/network/tmdb_client.dart`) auf Basis von `dio`, bereitgestellt über `tmdbClientProvider` (eine Instanz, Keep-Alive-Verbindungen). Er liefert Domain-Modelle oder wirft `Failure`.
- Interceptors, in dieser Reihenfolge (`createTmdbDio`):
  1. **API-Key/Sprache:** hängt `api_key` und `language=de-DE` an.
  2. **Cache-TTL:** überschreibt `Cache-Control` erfolgreicher Antworten mit der TTL des Endpunkts: Detailseite (`/movie/{id}`, `/tv/{id}`, enthält die Watch-Provider) **1 Tag**, Suche/Popular/Trending 1 Stunde, alles andere 7 Tage.
  3. **Cache:** `dio_cache_interceptor` mit `FileCacheStore` im App-Cache-Verzeichnis. Bei Netzwerkfehlern werden abgelaufene Einträge bis 7 Tage als Rückfall genutzt (kein echtes Stale-While-Revalidate).
  4. **Retry:** nur GET; bei HTTP 429 `Retry-After` (Sekunden) respektieren, sonst exponentieller Backoff ab 500 ms mit Jitter, max. 10 s; bei Netzwerkfehlern (Timeouts, Verbindungsfehler) ebenfalls; max. 3 Versuche. Danach `TmdbFailure(429)` bzw. `NetworkFailure`.
- Antworten werden in DTOs (`json_serializable`, `core/network/tmdb/tmdb_dtos.dart`) geparst und über Mapper (`tmdb_title_mapper.dart`, `tmdb_discover_mapper.dart`, `tmdb_person_mapper.dart`) in Domain-Modelle übersetzt. DTOs verlassen `core/network` nicht. Unerwartetes JSON wird zu `UnexpectedFailure`.
- Der API-Key liegt im Client und wird per `--dart-define` eingebunden ([ADR-0005](../adr/0005-tmdb-key-im-client.md)).

### Ein Request pro Detailseite
```
GET /3/movie/{id}?append_to_response=credits,release_dates,videos,recommendations,watch/providers,external_ids,images
    &include_video_language=de,en,null&include_image_language=de,en,null
GET /3/tv/{id}?append_to_response=aggregate_credits,content_ratings,videos,recommendations,watch/providers,external_ids,images
    &include_video_language=de,en,null&include_image_language=de,en,null
```
Aus dieser einen Antwort werden Cast, Regie, FSK (DE), Trailer (YouTube), Provider (DE), deutscher Kinostart (`TitleDetails.germanTheatricalRelease`, nicht gespeichert; die Detailseite zeigt „Ab 14. Januar im Kino“, solange der Termin heute oder später liegt) und Empfehlungen gemappt. Bei Serien liefert `number_of_seasons` die Staffelzahl für `TitleDetails`. Die Anzeige der TMDB-Wertung skaliert auf 0–100, der gespeicherte Auszug verwendet weiterhin 0–10. Früher waren dafür bis zu 9 Requests nötig.

Mapping-Regeln: FSK aus dem deutschen Kinostart (Typ 3), sonst der ersten deutschen Freigabe bzw. `content_ratings` DE; Regie bei Filmen aus `credits.crew` (`Director`), bei Serien die Person mit den meisten Folgen als `Director` in `aggregate_credits`; Trailer nur YouTube, Typ `Trailer` (ohne Trailer: `Teaser`), Deutsch vor Englisch vor Rest; alle Darsteller (die Detailseite kürzt nur die Anzeige); Provider nach `display_priority`; `tmdbFetchedAt` = Abrufzeit aus `clockProvider`.

Galerie: aus `images` werden nur die `backdrops` gemappt (`TitleDetails.galleryPaths`), Bilder ohne Schrift (`iso_639_1 = null`) vor deutschen, englischen und übrigen, innerhalb einer Sprache in TMDB-Reihenfolge, ohne Duplikate, höchstens 30. Ohne `include_image_language` lieferte TMDB bei `language=de-DE` keine Bilder ohne Sprache. Die Pfade werden nur angezeigt und nie in Firestore gespeichert. Auch der `StaleSummaryRefresher` erhält sie, weil er denselben Request nutzt; die Antwort ist dadurch größer.

### Suche, Popular & Person
```
GET /3/search/multi?query=...&page=1
GET /3/movie/popular?page=1
GET /3/tv/popular?page=1
GET /3/person/{id}?append_to_response=combined_credits,images,external_ids
```
`/search/multi` bildet `movie`, `tv` und `person` auf `DiscoverResult` ab und filtert unbekannte Medientypen oder ungültige IDs heraus. `/person/{id}?append_to_response=combined_credits,images,external_ids` lädt Personen-Details, Porträts, Filmografie und die IMDb-ID der Person (`PersonDetails.imdbId`, für die Oscar-Daten) in einem Request (7 Tage HTTP-Cache-TTL) und führt doppelte Darsteller- und Regie-Credits (`job == 'Director'`) je `MediaRef` zusammen. Aus `images` werden die `profiles` gemappt (`PersonDetails.photoPaths`): TMDB-Reihenfolge, ohne Duplikate, höchstens 30, nur angezeigt und nie gespeichert. Zusätzlich liefert jeder Credit aus `combined_credits` sein `backdrop_path`; die Pfade der bekanntesten Titel (nach Stimmenzahl, ohne Duplikate, höchstens 12) stehen in `PersonDetails.backdropPaths`, ohne weiteren Request. Ein `include_image_language` ist hier nicht nötig (am 2026-12-05 gegen die API geprüft).

**Keine Pornografie:** Die Suche sendet `include_adult=false`. Zusätzlich verwerfen die Mapper jeden Film und jede Serie mit `adult: true`, in Suche, Popular, Filmografie und Empfehlungen. Maßgeblich ist allein dieses TMDB-Kennzeichen; falsch gepflegte Einträge erkennt die App nicht. Personen werden nicht gefiltert.

### Bilder
URLs werden in der Presentation über `PosterImage` (`shared/widgets/poster_image.dart`) aus `posterPath` + `ImageSize` gebaut: `w92`/`w185` für Listen, `w500` für das Cover-Grid (`LibraryCoverGrid`), `w780` für das große Titelposter und die Mosaik-Kacheln der Galerie, `w1280` für die Galerie im Vollbild, `w300` für ihre Vorschauleiste; das Foto-Mosaik der Personenseite nutzt `w500`. `cached_network_image` nutzt eine passende `memCacheWidth` und zeigt bei fehlendem Pfad oder Ladefehler einen Platzhalter.

### Rate Limits
TMDB nennt kein festes Limit, sondern „im Bereich von ~40 Requests pro Sekunde“ pro IP und antwortet bei Überschreitung mit 429. In der App verteilen sich Requests auf die IPs der Geräte; relevant ist das Limit vor allem für die Cloud Function (alle Requests von Google-IPs) → Deduplizierung und begrenzte Parallelität.

## TMDB-Nutzungsbedingungen
Quellen: [API Terms of Use](https://www.themoviedb.org/api-terms-of-use), [Developer FAQ](https://developer.themoviedb.org/docs/faq). Stand der Prüfung: 2026-12-05.

| Regel | Umsetzung |
|---|---|
| TMDB-Daten dürfen **höchstens 6 Monate** gecacht werden | Jeder TMDB-Auszug trägt `tmdbFetchedAt`. Auffrischung beim Öffnen der Detailseite und durch den `StaleSummaryRefresher`: beim App-Start im Hintergrund max. ~20 Einträge, deren `tmdbFetchedAt` älter als **150 Tage** oder leer ist, Parallelität 4. HTTP-Cache (≤ 7 Tage) und Bild-Cache (30 Tage) liegen ohnehin darunter. Nutzerdaten und IDs sind nicht betroffen. |
| **Attribution** TMDB | Offizielles TMDB-Logo (unverändert, weniger prominent als das eigene Branding) und der Hinweis „This product uses the TMDB API but is not endorsed or certified by TMDB.“ im „Über“-Bereich der Einstellungen. |
| **Attribution JustWatch** für Watch-Provider-Daten (sonst droht Entzug des API-Zugangs) | „Streaming-Daten: JustWatch“ im Provider-Abschnitt der Detailseite und im „Über“-Bereich; Text der Verfügbarkeits-Push endet mit „(Daten: JustWatch)“. Provider-Tap öffnet das `link`-Feld (TMDB-Watch-Seite). |
| Nicht-kommerzielle Nutzung frei; kommerziell (Bezahl-App, Werbung, IAP) nur mit Lizenz | App bleibt kostenlos und werbefrei. Vor jeder Monetarisierung kommerzielle Lizenz bei TMDB anfragen. |
| Keine übermäßige Last | Ein Request pro Detailseite, HTTP-Cache, 429-Backoff, Deduplizierung in der Function. |

Der Refresher (`features/title/application/stale_summary_refresher.dart`) wählt zuerst Einträge ohne `tmdbFetchedAt`, dann die ältesten, und bricht beim ersten Netzfehler ab. Titel, die TMDB nicht mehr liefert (404), bleiben veraltet.

## Oscar-Daten
- Quelle: Datensatz unter `oscars/` (Lizenz: `assets/data/LICENSE_OSCAR_DATA`).
- [`oscars/build_oscar_wins.py`](../../oscars/build_oscar_wins.py) erzeugt aus der nicht eingecheckten `oscars/oscars.csv` die Datei `assets/data/oscar_wins.json` mit `{ "<imdbId>": <Anzahl gewonnener Oscars> }` (nur Gewinner, ~20 KB). Eine Gewinner-Zeile zählt für jeden Film, den sie nennt. Dasselbe Skript schreibt `assets/data/oscar_awards.json` (~220 KB) mit den Gewinnen je Titel (`tt…`: Kategorie, Gewinner) und je Person (`nm…`: Kategorie, Film), ohne wissenschaftlich-technische Preise und mit deutschen Kategorienamen ([ADR-0029](../adr/0029-oscar-details-fuer-titel-und-personen.md)). `filmOscarAwardsProvider` und `personOscarAwardsProvider` lesen daraus; Antippen des Oscar-Chips öffnet `OscarAwardsSheet`.
- `oscarWinsProvider` (`lib/features/oscars/application/oscar_providers.dart`) lädt die Map einmal lazy und hält sie (`keepAlive: true`); Lookup ist O(1). Die frühere SQLite-Datei `oscars_data.db` und `sqflite` sind seit Phase 4 entfernt ([ADR-0006](../adr/0006-oscar-daten-als-json-map.md)).

## Push-Benachrichtigungen & Cloud Functions

### `checkAvailability` (täglich 09:00 Europe/Berlin)
Im Repository umgesetzt (Prod-Deploy erfolgt nach Abnahme gemeinsam mit dem App-FCM-Teil):
1. `collectionGroup('alerts')` in Firestore lesen (statt des gesamten RTDB-`users`-Baums). Alerts mit leerem `tokens`-Array werden für TMDB übersprungen und direkt bereinigt.
2. Nach `MediaRef` (`{type}_{tmdbId}`) deduplizieren – genau ein TMDB-Request pro eindeutigem Titel, egal wie viele Nutzer ihn beobachten.
3. TMDB `watch/providers` (Region `DE`, Flatrate) über einen Promise-Pool (Standard: 8 parallel) und 429-Backoff (`Retry-After` in Sekunden, sonst exponentieller Backoff ab 500 ms mit Jitter, max. 10 s, max. 3 Versuche) abfragen; Fehlermeldungen enthalten niemals den API-Key.
4. Bei Flatrate-Verfügbarkeit in DE: Batch-Versand über `Messaging.sendEach` (max. 500 Nachrichten pro Batch) an alle eindeutigen Tokens des Alerts; Text nennt die Anbieter und endet mit „(Daten: JustWatch)“; Daten-Payload `{ type, id }` (Strings) für den Deep-Link `/title/:type/:id`.
5. Token- & Alert-Hygiene: Ungültige Tokens (`messaging/registration-token-not-registered`, `messaging/invalid-registration-token`) werden per `FieldValue.arrayRemove` aus `tokens` entfernt. Erfolgreich zugestellte Alerts (mindestens ein erfolgreicher Push) werden gelöscht; schlägt der Versand für alle gültigen Tokens vorübergehend fehl, bleibt der Alert für den nächsten Lauf erhalten.
6. Kinostart ([ADR-0032](../adr/0032-deutscher-kinostart-anzeigen-und-melden.md)): Ist ein Film noch nicht bei einem Flatrate-Anbieter, fragt die Function `movie/{id}/release_dates` ab (frühester DE-Termin vom Typ 2 oder 3). Fällt er auf den heutigen Tag (Europe/Berlin), erhalten Alerts, die vor diesem Tag angelegt wurden, „… startet heute im Kino!“. Der Alert bleibt bestehen und wird erst mit der Streaming-Meldung gelöscht; ein Merkfeld gibt es nicht, weil nur am Starttag gesendet wird.

### `aiSearch` (Callable, umgesetzt, noch nicht deployt)
Übersetzt Suchtexte, die die Titelsuche nicht findet, über Gemini in Titelvorschläge. Die App löst sie bei TMDB auf. Konzept: [11 – KI-Suche](11-ai-search.md), Entscheidung: [ADR-0025](../adr/0025-ki-suche-ueber-cloud-function-und-gemini.md).

### `onUserDeleted` (Auth-Trigger)
Löscht `users/{uid}` rekursiv (`firestore.recursiveDelete`), während der Übergangszeit auch die RTDB-Altdaten. Details: [Sicherheit](06-security-and-multi-tenancy.md#account-löschung).

### Technik
TypeScript `strict`, Node 22, `firebase-admin` 14, `firebase-functions` 7, natives `fetch`, ESLint, Region `europe-west3` (`setGlobalOptions` in `src/lib/options.ts`), Struktur `functions/src/{ai,alerts,users,lib}/`, Tests mit `firebase-functions-test`, Vitest und Emulator ([ADR-0010](../adr/0010-functions-toolchain.md)).

### App-Seite
`FirebasePushNotifications` (`features/alerts/data/`) liefert die Payloads angetippter Benachrichtigungen. Im Vordergrund zeigt iOS die Nachricht selbst an (`setForegroundNotificationPresentationOptions`), Android nutzt `flutter_local_notifications` im Kanal `default_channel`. Tap auf eine Benachrichtigung – egal ob App kalt gestartet, im Hintergrund oder im Vordergrund – navigiert über den Router zu `/title/:type/:id`. Payloads ohne gültiges `{ type, id }` werden ignoriert. Die Berechtigung fragt die App erst beim Aktivieren eines Alerts an. Alerts arbeiten mit FCM-Tokens (`getToken()`); ein Token-Wechsel aktualisiert bestehende Alerts nicht.

## YouTube
Im Hochformat zeigt die Detailseite nur den Drehhinweis; einen Trailer-Knopf gibt es nicht. Im Querformat lädt `youtube_player` den ersten YouTube-Key aus der TMDB-Antwort und versucht, ihn mit Ton zu starten. Die App füllt den Bildschirm mit der YouTube-Playerfläche und blendet die Systemleisten bis zum Zurückdrehen aus. Android verwendet dafür die nativen Window Insets, iOS den immersiven Flutter-Systemmodus. Die YouTube-Bedienelemente sind über den dokumentierten Parameter `controls=0` ausgeblendet. Ränder, die der Player für das Videoformat einfügt, bleiben sichtbar. Beim Start zeigt die App einen Ladehinweis unter dem Player. Nach 15 Sekunden ohne Wiedergabestart oder bei einem Playerfehler bietet sie einen erneuten Versuch und den externen YouTube-Link an. Falls YouTube nur den Autostart blockiert, weist die App auf den Wiedergabeknopf des Players hin. Beim Zurückdrehen und beim Navigieren von der Route pausiert die Wiedergabe. Die Player-Anbindung liegt in der Presentation und ist über `trailerPlayerProvider` in Tests austauschbar. [ADR-0021](../adr/0021-youtube-trailer-player.md)
