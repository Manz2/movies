# 02 – Struktur & Schichten

> **Status:** geplant

## Ordnerstruktur (feature-first)

```
lib/
  main.dart                 # ruft nur bootstrap() auf
  bootstrap.dart            # Umgebung, Firebase, App Check, Crashlytics, ProviderScope
  app/
    app.dart                # MaterialApp.router
    router.dart             # go_router, Auth-Redirect, Deep-Links
    theme.dart
  core/                     # featureübergreifende Infrastruktur, kennt keine Features
    config/                 # AppConfig aus --dart-define (Umgebung, TMDB-Key, Emulator)
    domain/                 # MediaRef, MediaType, ImageSize, Genre-Map
    error/                  # Failure (sealed), AppLogger
    firebase/               # Firestore-/Auth-Provider, currentUidProvider, Converter
    network/                # TmdbClient, Interceptors (API-Key, Retry/429, Cache)
    settings/               # Geräte-Settings (SharedPreferencesWithCache)
  features/
    <feature>/
      domain/               # Entities, Value Objects, reine Funktionen (kein Flutter, kein Firebase)
      data/                 # Repositories, DTOs, Mapper, Datenquellen
      application/          # Riverpod-Provider/Notifier (Use-Case-Logik), optional
      presentation/         # Screens, Widgets, UI-State
  shared/
    widgets/                # wiederverwendbare, featurefreie Widgets
  l10n/                     # ARB-Dateien
```

Features: `auth`, `library`, `title`, `discover`, `person`, `watchlists`, `alerts`, `settings`, `oscars`.

## Schichten und Abhängigkeitsregeln

```mermaid
flowchart TB
  presentation --> application
  application --> domain
  application --> data
  data --> domain
  data --> core
  application --> core
  presentation --> shared
```

| Schicht | Darf verwenden | Darf **nicht** |
|---|---|---|
| `domain` | Dart-Core, `freezed`-Annotationen, andere `domain`-Typen, `core/domain` | Flutter-Widgets, Firebase, Dio, Riverpod |
| `data` | `domain`, `core`, Firebase/Dio | Widgets, `BuildContext`, Navigation, Snackbars |
| `application` | `domain`, `data` (über Provider), `core` | Widgets, `BuildContext` |
| `presentation` | `application`-Provider, `domain`-Typen, `shared` | Repositories/DTOs direkt, Firebase/Dio direkt |
| `core` | externe Pakete | irgendein `features/*` |
| `shared` | Flutter, `core/domain` | irgendein `features/*` |

Weitere Regeln:
- **Kein `BuildContext` unterhalb der Presentation.** Snackbars, Dialoge und Navigation lösen ausschließlich Widgets aus, z. B. als Reaktion auf einen Notifier-Zustand oder ein Ergebnis.
- **Features importieren einander nicht direkt** – mit einer Ausnahme: Ein Feature darf die öffentlichen `domain`-Typen und Provider eines anderen Features nutzen (z. B. `title` liest `libraryEntryProvider`). Keine Importe in fremde `data/`- oder `presentation/`-Ordner.
- **DTOs verlassen `data/` nie.** Repositories geben Domain-Modelle oder `Failure` zurück.
- **Keine Singletons/Statics** für Dienste – alles wird über Provider bereitgestellt und ist in Tests überschreibbar.

## Namenskonventionen
| Element | Konvention | Beispiel |
|---|---|---|
| Dateien | `snake_case.dart` | `library_repository.dart` |
| Screens | `<Name>Screen` | `LibraryScreen` |
| Repositories | `<Feature>Repository` | `WatchlistRepository` |
| DTOs | `<Name>Dto` | `TmdbTitleDto` |
| Provider (generiert) | `<name>Provider` | `filteredLibraryProvider` |
| Routen | Kleinbuchstaben, Pfadparameter | `/title/:type/:id` |
| Firestore-Collections | `camelCase`, Plural | `library`, `watchlists`, `alerts` |
| Firestore-Doc-IDs für Titel | `MediaRef.key` | `movie_268`, `tv_1399` |

## Code-Generierung
`freezed`, `json_serializable`, `riverpod_generator` und `go_router_builder` erzeugen `*.g.dart`/`*.freezed.dart`. Generierte Dateien werden **eingecheckt**, damit CI und Reviews ohne Generierungsschritt funktionieren. Nach Änderungen: `dart run build_runner build -d`.
