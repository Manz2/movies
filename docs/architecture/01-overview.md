# 01 – Überblick

> **Status:** umgesetzt – Stack entspricht `pubspec.yaml` (Stand 2026-12-06); Zusatzpakete in [ADR-0012](../adr/0012-ergaenzende-pakete-phase-1.md), Trailer-Player in [ADR-0021](../adr/0021-youtube-trailer-player.md)

## Zweck
„movies“ ist eine Flutter-App (iOS, perspektivisch Android), mit der Nutzer ihre gesehenen Filme und Serien verwalten, privat bewerten, in Watchlists organisieren und sich benachrichtigen lassen, sobald ein Titel bei einem Streaming-Anbieter verfügbar ist. Film- und Seriendaten stammen von TMDB, Streaming-Verfügbarkeit von JustWatch (über TMDB), Oscar-Daten aus einem mitgelieferten Datensatz.

## Qualitätsziele
| Priorität | Ziel | Messbar durch |
|---|---|---|
| 1 | **Schnell** – Bibliothek sofort sichtbar, Detailseite ohne Wartedialog | [Performance-Budgets](10-performance.md) |
| 2 | **Sicher & mandantenfähig** – Nutzer sehen ausschließlich eigene Daten | Rules-Tests, [Sicherheit](06-security-and-multi-tenancy.md) |
| 3 | **Offline nutzbar** – Bibliothek und Watchlists ohne Netz lesbar und änderbar | Integrationstest im Flugmodus |
| 4 | **Wartbar & testbar** – klare Schichten, keine Duplikate, DI über Provider | `flutter analyze`, Testabdeckung der Domain/Data-Schicht |
| 5 | **Regelkonform** – TMDB- und JustWatch-Nutzungsbedingungen eingehalten | [Externe Dienste](05-external-services.md#tmdb-nutzungsbedingungen) |

## Systemkontext (C4 Level 1)

```mermaid
flowchart LR
  user([Nutzer])
  app[movies App<br/>Flutter]
  fb[(Firebase<br/>Auth · Firestore · FCM · Functions · Crashlytics · App Check)]
  tmdb[TMDB API<br/>Film-/Seriendaten, Bilder]
  jw[JustWatch<br/>Provider-Daten via TMDB]
  yt[YouTube<br/>Trailer]

  user --> app
  app --> fb
  app --> tmdb
  tmdb -. liefert .-> jw
  app --> yt
  fb -- Cloud Function prüft Verfügbarkeit --> tmdb
  fb -- Push --> app
```

## Container (C4 Level 2)

```mermaid
flowchart TB
  subgraph Gerät
    ui[Presentation<br/>Widgets/Screens]
    prov[Riverpod Provider<br/>State & DI]
    repo[Repositories]
    fscache[(Firestore Offline-Cache)]
    httpcache[(HTTP-Cache<br/>dio_cache_interceptor)]
    prefs[(SharedPreferences<br/>Geräte-Settings)]
    oscars[(oscar_wins.json<br/>Asset)]
  end
  subgraph Firebase
    fs[(Cloud Firestore<br/>europe-west3)]
    auth[Auth]
    fn[Cloud Functions<br/>checkAvailability · onUserDeleted]
    fcm[FCM]
  end
  tmdb[TMDB API]

  ui --> prov --> repo
  repo --> fscache <--> fs
  repo --> httpcache --> tmdb
  repo --> prefs
  repo --> oscars
  prov --> auth
  fn --> fs
  fn --> tmdb
  fn --> fcm --> ui
```

## Technologie-Stack
| Bereich | Technologie |
|---|---|
| UI | Flutter, Material 3 über `material_ui` (Flutter ≥ 3.47), `cached_network_image` |
| State & DI | `flutter_riverpod` + `riverpod_generator` ([ADR-0001](../adr/0001-riverpod-als-state-management.md)) |
| Modelle | `freezed` + `json_serializable` |
| Navigation | `go_router` (Auth-Redirect, Deep-Links) |
| Persistenz | Cloud Firestore mit Offline-Cache ([ADR-0002](../adr/0002-firestore-statt-realtime-database.md), [ADR-0003](../adr/0003-keine-eigene-lokale-datenbank.md)); `SharedPreferencesWithCache` für Geräte-Settings |
| HTTP | `dio` + `dio_cache_interceptor` (Datei-Store `http_cache_file_store`) |
| Auth / Push | `firebase_auth`, `firebase_messaging`, `flutter_local_notifications` |
| KI-Suche | `cloud_functions` (Callable `aiSearch`, [ADR-0025](../adr/0025-ki-suche-ueber-cloud-function-und-gemini.md)) |
| Trailer | `youtube_player` ([ADR-0021](../adr/0021-youtube-trailer-player.md)), `url_launcher` als Rückfall |
| Betrieb | `firebase_crashlytics`, `firebase_app_check` |
| i18n | `gen-l10n` (ARB, `de`, später `en`) |
| Backend | Cloud Functions (TypeScript, Node 22, Region `europe-west3`) |
| CI | GitHub Actions (Prüfungen, Integrationstest), Codemagic (iOS-Release) |

## Glossar
| Begriff | Bedeutung |
|---|---|
| Titel | Film oder Serie (TMDB `movie` / `tv`) |
| `MediaRef` | Eindeutige Referenz auf einen Titel: Typ + TMDB-ID, Schlüssel `movie_268` |
| Bibliothek (Library) | Die gesehenen/gespeicherten Titel eines Nutzers |
| TMDB-Auszug | Kleine Kopie von TMDB-Feldern in einem Bibliothekseintrag, nötig für Liste/Filter |
| Alert | Wunsch, benachrichtigt zu werden, sobald ein Titel per Flatrate verfügbar ist |
