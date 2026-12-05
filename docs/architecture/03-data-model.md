# 03 – Datenmodell

> **Status:** in Umsetzung – `MediaRef` und TMDB-Titelmodelle umgesetzt (Phase 1). Firestore-Mapping und Repositories für die App umgesetzt (Phase 2b).

## Grundprinzip
**Nutzerdaten und TMDB-Daten werden getrennt.** Firestore enthält die Daten des Nutzers (Bewertung, Zeitpunkte, Listen) plus einen **schlanken TMDB-Auszug**, der für Liste, Filter und Sortierung gebraucht wird. Alles andere (Beschreibung, Cast, Trailer, Provider, Empfehlungen) wird bei Bedarf von TMDB geladen und nur im HTTP-Cache gehalten. Begründung: [ADR-0004](../adr/0004-tmdb-auszug-pro-nutzer-denormalisiert.md).

## Domain-Modelle

```mermaid
classDiagram
  class MediaRef {
    MediaType type
    int tmdbId
    String key  // "movie_268"
  }
  class LibraryEntry {
    MediaRef ref
    double privateRating
    DateTime addedAt
    DateTime updatedAt
    TitleSummary summary
  }
  class TitleSummary {
    String title
    String? posterPath
    int? year
    int? runtimeMinutes
    List~int~ genreIds
    String? fsk
    double voteAverage
    String? imdbId
    DateTime? tmdbFetchedAt
  }
  class TitleDetails {
    MediaRef ref
    TitleSummary summary
    String overview
    String? backdropPath
    List~CastMember~ cast
    PersonCredit? director
    List~String~ youtubeTrailerKeys
    WatchProviders providers
    List~RecommendedTitle~ recommendations
  }
  class RecommendedTitle {
    MediaRef ref
    TitleSummary summary
  }
  class Watchlist {
    String id
    String name
    DateTime createdAt
  }
  class WatchlistItem {
    MediaRef ref
    String title
    String? posterPath
    DateTime addedAt
  }
  class Alert {
    MediaRef ref
    String title
    List~String~ tokens
    DateTime createdAt
  }
  class UserSettings {
    SortOption defaultSort
    bool ascending
    String? currentWatchlistId
  }
  LibraryEntry --> MediaRef
  LibraryEntry --> TitleSummary
  TitleDetails --> TitleSummary
  TitleDetails --> RecommendedTitle
  Watchlist "1" --> "*" WatchlistItem
  WatchlistItem --> MediaRef
  Alert --> MediaRef
```

Regeln:
- Alle Modelle sind **immutable** (`freezed`), Änderungen über `copyWith`.
- `MediaType` ist ein Enum (`movie`, `tv`); keine String-Vergleiche im Code.
- Bilder werden als **Pfad** gespeichert (`/abc.jpg`). Die URL inkl. Größe (`ImageSize.w185` …) baut die Presentation.
- Genres werden als **TMDB-Genre-IDs** gespeichert; die Anzeigenamen kommen aus einer lokalen Map (sprachunabhängig).
- `SortOption` ist ein Enum (`added`, `title`, `runtime`, `voteAverage`, `privateRating`, `year`), keine deutschen Strings.

## Firestore-Schema

```
users/{uid}                              # UserSettings im Feld "settings"
users/{uid}/library/{mediaKey}           # LibraryEntry (Doc-ID = MediaRef.key)
users/{uid}/watchlists/{watchlistId}     # Watchlist (auto-ID)
users/{uid}/watchlists/{watchlistId}/items/{mediaKey}   # WatchlistItem
users/{uid}/alerts/{mediaKey}            # Alert, Feld tokens: [fcmToken, ...]
```

Beispiel `users/{uid}/library/movie_268`:
```json
{
  "type": "movie",
  "tmdbId": 268,
  "privateRating": 4.5,
  "addedAt": "<Timestamp>",
  "updatedAt": "<Timestamp>",
  "summary": {
    "title": "Batman",
    "posterPath": "/cij4dd21v2Rk2YtUQbV5kW69WB2.jpg",
    "year": 1989,
    "runtimeMinutes": 126,
    "genreIds": [14, 28],
    "fsk": "12",
    "voteAverage": 7.2,
    "imdbId": "tt0096895",
    "tmdbFetchedAt": "<Timestamp>"
  }
}
```

Eigenschaften:
- **Deterministische Doc-IDs** (`movie_268`) machen Duplikate strukturell unmöglich und erlauben Undo per erneutem `set`.
- Zeitstempel sind Firestore-`Timestamp`, beim Schreiben `FieldValue.serverTimestamp()` für `updatedAt`.
- Mapping Firestore ↔ Domain über `withConverter` im Repository; keine `Map<String, dynamic>` außerhalb von `data/`.
- Bibliothek, Watchlist-Items und Alerts lesen ihre `MediaRef` aus der Doc-ID und schreiben zusätzlich `type` und `tmdbId`. Die Watchlist-ID stammt aus dem Dokumentnamen. Ein noch ausstehender Server-Zeitstempel für `updatedAt` wird lokal mit `addedAt` dargestellt.
- Das Feld `settings` enthält `defaultSort` als Enum-Namen und `ascending` als Bool. `currentWatchlistId` ist optional und kann durch `null` zurückgesetzt werden. Ohne gespeicherte Einstellungen gelten `added`, `false` und keine ausgewählte Watchlist.
- Indizes: für die Collection-Group-Abfrage `alerts` (Cloud Function) in `firestore.indexes.json`.

## Was nicht gespeichert wird
Cast, Regie, Beschreibung, Trailer, Provider und Empfehlungen werden **nicht** in Firestore abgelegt. Sie kommen über den [TMDB-Client](05-external-services.md#tmdb) und dessen HTTP-Cache.

## Migration aus der Realtime Database
Einmaliges Admin-Script `functions/scripts/migrate-rtdb-to-firestore.ts`. Da es nur Prod gibt ([ADR-0009](../adr/0009-nur-prod-umgebung.md)), läuft es in vier Schritten: (1) RTDB-Backup ziehen, (2) Testlauf mit dem Backup im lokalen Emulator, (3) `--dry-run` gegen Prod (liest nur, gibt einen Bericht pro Nutzer aus), (4) echter Lauf. Die RTDB wird nur gelesen und bleibt bis zur Abschaltung in Phase 4 als Rückfallebene erhalten.

| RTDB (alt) | Firestore (neu) | Regel |
|---|---|---|
| `users/{uid}/movies/{pushId}` | `users/{uid}/library/{type}_{id}` | Duplikate zusammenführen: höchstes `privateRating`, ältestes `addedAt` |
| `MediaType`, `id` (String) | `type`, `tmdbId` (int) | |
| `image` (volle URL) | `summary.posterPath` | Pfad aus URL extrahieren |
| `genre` (Namen) | `summary.genreIds` | über Genre-Map; unbekannte Namen verwerfen |
| `actors`, `director`, `description`, `popularity` | – | verwerfen |
| – | `summary.tmdbFetchedAt` | leer lassen → [Refresher](05-external-services.md#tmdb-nutzungsbedingungen) frischt nach |
| `users/{uid}/watchlists/{id}` + `entries` | `watchlists/{id}` + `items/{type}_{id}` | |
| `users/{uid}/notifications/{token}/{id_type}` | `alerts/{type}_{id}` mit `tokens[]` | Tokens je Titel zusammenführen |
| `users/{uid}/junk` | – | verwerfen |

Die App übernimmt `current_watchlist`, `default_sort_by` und `default_accending` aus den `flutter.*`-Schlüsseln der Legacy-API. Eine leere Watchlist-ID und eine unbekannte Sortierangabe führen zu keinem Import des jeweiligen Feldes. Die Richtung wird für die bekannte Sortieroption so abgebildet, dass die sichtbare Reihenfolge erhalten bleibt. `font_size` wird lokal nach `device.font_size` kopiert. [ADR-0015](../adr/0015-alt-prefs-einmal-pro-geraet-uebernehmen.md)
