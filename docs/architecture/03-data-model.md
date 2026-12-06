# 03 – Datenmodell

> **Status:** umgesetzt – `MediaRef` und TMDB-Titelmodelle (Phase 1); Firestore-Schema, Rules, Indizes und Migrationsscript (Phase 2a); Firestore-Mapping und Repositories der App inklusive Prefs-Übernahme (Phase 2b); `TmdbGenre`-Zuordnung und `LibraryFilter` (Phase 3.2); `DiscoverResult`, `PersonDetails`, `PersonFilmographyEntry` und `PersonFilmographyItem` (Phase 3). Standardsortierung aus Firestore in die Geräte-Einstellungen verschoben ([ADR-0020](../adr/0020-standardsortierung-pro-geraet.md)); die geänderten Rules sind seit 2026-12-06 in Prod. Der Abschnitt zur RTDB-Migration bleibt bis zur geplanten Abschaltung der RTDB gültig.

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
- Genres werden als **TMDB-Genre-IDs** gespeichert; die bekannten IDs definiert `TmdbGenre` in `core/domain/tmdb_genres.dart`, die lokalisierten Anzeigenamen liefert die Presentation über ARB.
- `SortOption` (`core/domain/sort_option.dart`) ist ein Enum (`added`, `title`, `runtime`, `voteAverage`, `privateRating`, `year`), keine deutschen Strings.
- Die Standardsortierung gehört nicht zum Konto, sondern zum Gerät: `DeviceSettings.defaultSort` und `sortAscending` in `SharedPreferencesWithCache` (`device.default_sort`, `device.sort_ascending`). [ADR-0020](../adr/0020-standardsortierung-pro-geraet.md)
- Auch das Design ist gerätebezogen (`device.design`). [ADR-0022](../adr/0022-waehlbare-designs.md)
- `device.ai_search_intro_seen` merkt sich, dass der Einführungshinweis zur KI-Suche auf diesem Gerät erschien ([11 – KI-Suche](11-ai-search.md#einführungshinweis)).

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
- `settings` ist optional. Die App liest und schreibt darin nur `currentWatchlistId`; es darf fehlen oder `null` sein, dann ist keine Watchlist ausgewählt. Ältere Dokumente enthalten zusätzlich `defaultSort` (Enum-Name) und `ascending` (Bool). Die App ignoriert beide und lässt sie stehen; die Rules erlauben sie weiter. [ADR-0020](../adr/0020-standardsortierung-pro-geraet.md)
- Bei Titeln dürfen die als nullable modellierten Felder fehlen oder `null` sein.
- `firestore.indexes.json` definiert für `alerts.tokens` den Array-Index auf Collection- und Collection-Group-Ebene. Die geplante Abfrage der Cloud Function kann damit nach einem Token suchen.

## Was nicht gespeichert wird
Cast, Regie, Beschreibung, Trailer, Provider, Empfehlungen, Suchergebnisse (`DiscoverResult`) sowie Personen-Details und Filmografien (`PersonDetails`, `PersonFilmographyEntry`) werden **nicht** in Firestore abgelegt. Sie kommen über den [TMDB-Client](05-external-services.md#tmdb) und dessen HTTP-Cache.

## Migration aus der Realtime Database
Das wiederholbare Admin-Script `functions/scripts/migrate-rtdb-to-firestore.ts` liest die RTDB und gleicht ihre Daten mit Firestore ab. Der Abgleich nach Aktivierung des RTDB-Schreibschutzes am 2026-12-05 bestätigte 929 übereinstimmende Zieldokumente samt Migrationsmarkern. Ein weiterer Schreibdurchlauf kommt bei festgestellten Abweichungen infrage. Den Ablauf für Backup, Emulator, Dry-Run und Schreibdurchlauf beschreibt das [Migrations-Runbook](08-environments-config-ci.md#rtdb-migration). Die RTDB bleibt bis Phase 4 als Rückfallebene erhalten.

| RTDB (alt) | Firestore (neu) | Regel |
|---|---|---|
| `users/{uid}/movies/{pushId}` | `users/{uid}/library/{type}_{id}` | Höchstes `privateRating`, ältestes `addedAt`, neuestes `addedAt` als `updatedAt` und für die Auswahl des Auszugs. Bei Zeitgleichheit entscheidet der lexikografisch letzte RTDB-Schlüssel. |
| `MediaType`, `id` (String oder Zahl) | `type`, `tmdbId` (int) | `movie` oder `tv`, positive ganzzahlige ID |
| `image` (volle URL) | `summary.posterPath` | Pfad aus URL extrahieren |
| `genre` (Namen) | `summary.genreIds` | über Genre-Map; unbekannte Namen verwerfen; höchstens 10 IDs (Grenze der Rules) |
| `rating`, `duration` | `summary.voteAverage`, `summary.runtimeMinutes` | Prozentwert durch 10 teilen. Bei Serien ist `duration` eine Staffelzahl und die Laufzeit bleibt leer. |
| `actors`, `director`, `description`, `popularity` | – | verwerfen |
| – | `summary.tmdbFetchedAt` | leer lassen → [Refresher](05-external-services.md#tmdb-nutzungsbedingungen) frischt nach |
| `users/{uid}/watchlists/{id}` + `entries` | `watchlists/{id}` + `items/{type}_{id}` | RTDB-Pfadschlüssel der Liste behalten. Bei doppelten Items gewinnt der früheste Eintrag. |
| `users/{uid}/notifications/{token}/{id_type}` | `alerts/{type}_{id}` mit `tokens[]` | Sortierte, eindeutige Tokens je Titel und frühestes `createdAt`. |
| `users/{uid}/junk` | – | Knoten im Bericht zählen und in der RTDB belassen. |
| Top-Level `junk`, `movies`, `watchlists` | – | Direkte Kinder je Knoten im Bericht zählen und Daten mit der RTDB in Phase 4 entfernen. |

Zeitangaben ohne Zeitzone (die Alt-App schrieb `DateTime.now().toIso8601String()`, also deutsche Ortszeit) werden als `Europe/Berlin` gelesen, inklusive Sommer- und Winterzeit; Angaben mit `Z` oder Offset bleiben unverändert. Fehlt ein gültiges Datum, nutzt das Script die Zeit aus dem RTDB-Push-Key oder als letzten Rückfall den Unix-Epoch-Start. Es zählt solche Ersatzwerte im Bericht. Pflichtdaten wie eine gültige MediaRef und ein Titel werden geprüft. Ungültige Datensätze erscheinen als Anzahl im Bericht, zusammen mit zusammengeführten Duplikaten und verworfenen Genre-Namen.

Der Abgleich verfolgt importierte Zielpfade in `users/{uid}/_rtdbMigration`. Änderungen der Quelle aktualisieren das Ziel, entfernte Zielpfade werden bei gültigen Quelldaten gelöscht. Das Script schreibt keine Nutzereinstellungen. Die Entscheidung zur Herkunftsverfolgung und zum Umgang mit den alten Knoten steht in [ADR-0013](../adr/0013-wiederholbare-rtdb-migration.md).

Die App übernimmt Werte aus den `flutter.*`-Schlüsseln der Legacy-API:
- `current_watchlist` geht an das erste angemeldete Konto (`users/{uid}.settings`). Eine leere ID führt zu keinem Import. [ADR-0015](../adr/0015-alt-prefs-einmal-pro-geraet-uebernehmen.md)
- `default_sort_by` und `default_accending` gehen in die Geräte-Einstellungen, solange dort keine Sortierung steht. Unbekannte Angaben werden ignoriert. Die Richtung wird für die bekannte Sortieroption so abgebildet, dass die sichtbare Reihenfolge erhalten bleibt. [ADR-0020](../adr/0020-standardsortierung-pro-geraet.md)
- `font_size` wird nach `device.font_size` kopiert.
