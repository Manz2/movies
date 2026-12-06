# 02 – Struktur & Schichten

> **Status:** umgesetzt – App-Fundament (Phase 1), Domain, Data und Application für Library, Watchlists, Alerts und Settings (Phase 2b), Auth-Feature (Phase 3.1), Library-Feature als Startseite inkl. `TmdbGenre` und `PosterImage` (Phase 3.2), Oscars-Lookup, `MessagingTokenService` und Title-Details inkl. `/title/:type/:id` (Phase 3.3), Discover- und Person-Feature, Watchlists-Feature, `StaleSummaryRefresher`, Push-Navigation und Settings-Feature (Phase 3). Altbestand entfernt (Phase 4). UI-Abgleich Bibliothek + Filter: nur noch Raster, gemeinsame Widgets `ConfirmDialog`, `FskLogo` und `StarRatingInput`. UI-Abgleich Detailseite: `HomeAppBarButton`, gemeinsamer TMDB-Formatierer und austauschbare Player-Anbindung. UI-Abgleich Person + Entdecken: gemeinsame Bibliotheksmarkierung als `LibraryMembershipBadge`. UI-Abgleich Einstellungen + Login: Anmeldeseite mit Bild und `AlertActions`. Bibliothek nach Vorlage (B10): Seitenkopf statt AppBar. Bildergalerie der Detailseite.

## Ordnerstruktur (feature-first)

```
lib/
  main.dart                 # ruft nur bootstrap() auf
  bootstrap.dart            # Konfiguration, Firebase, App Check, Crashlytics, ProviderScope
  app/
    app.dart                # MaterialApp.router
    router.dart             # go_router, Auth-Redirect, Deep-Links
    theme.dart              # ein ThemeData je wählbarem Design (ADR-0022)
    crashlytics_user.dart     # synchronisiert Crashlytics-User-ID mit der Sitzung
    push_navigation.dart      # öffnet nach einem Push-Tap die Detailseite
    splash_screen.dart        # Splash-Screen für den Auth-Ladezustand
  core/                     # featureübergreifende Infrastruktur, kennt keine Features
    config/                 # AppConfig aus --dart-define (TMDB-Key)
    domain/                 # MediaRef, MediaType, ImageSize, SortOption, TmdbGenre, TMDB-Modelle (title.dart, discover_result.dart, person.dart)
    error/                  # Failure (sealed), AppLogger
    firebase/               # Firestore-/Auth-SDK-Provider, Converter, Failure-Mapping, FCM-Token, Sitzungsende (FirestoreSession)
    network/                # TmdbClient, Interceptors (API-Key, Cache-TTL, Retry/429), tmdb/ (DTOs + Mapper)
    settings/               # Geräte-Settings (SharedPreferencesWithCache)
    time/                   # clockProvider
  features/
    <feature>/
      domain/               # Entities, Value Objects, reine Funktionen (kein Flutter, kein Firebase)
      data/                 # Repositories, DTOs, Mapper, Datenquellen
      application/          # Riverpod-Provider/Notifier (Use-Case-Logik), optional
      presentation/         # Screens, Widgets, UI-State
  shared/
    app_colors.dart         # ThemeExtension für Farben ohne ColorScheme-Rolle
    tmdb_rating_format.dart # TMDB-Wertung für die Anzeige auf 0–100 skalieren
    widgets/                # wiederverwendbare, featurefreie Widgets und Helfer (PosterImage, FskLogo, StarRatingInput, ConfirmDialog, listRowExtent, HeroScaffold/HeroImage, MetaChip, LibraryGlow, PosterTitleTile, SwarmPlaceholder, DiscoverResultSlivers)
  l10n/                     # app_de.arb + generierte AppLocalizations
```

TMDB-Titelmodelle (`TitleSummary`, `TitleDetails` …) liegen in `core/domain`, weil `TmdbClient` sie liefert und mehrere Features (Library, Title, Watchlists) sie nutzen. Die TMDB-DTOs liegen in `core/network/tmdb/` und werden außerhalb von `core/network` nicht importiert.

Material-Widgets kommen aus `package:material_ui/material_ui.dart` (`package:flutter/material.dart` ist seit Flutter 3.47 abgekündigt).

Die Repositories und ihre Firestore-Converter liegen im jeweiligen `data/`-Ordner. `application/` stellt die UID-gebundenen Repository- und Lese-Provider bereit. `core/firebase/` enthält die gemeinsamen Pfade, Converter-Helfer und die Fehlerabbildung für Streams und Commands.

Das Auth-Feature definiert `AuthRepository` und `AuthUser` in `domain/`. `FirebaseAuthRepository` bindet das SDK in `data/` an. `application/` liefert `authStateProvider`, `currentUidProvider`, Formular-Notifier und den Verifizierungsstatus. Der Router bindet `LoginScreen` (Anmelden und Registrieren auf einer Seite), `PasswordResetScreen` und `VerifyEmailScreen` aus `presentation/` ein. Die App verbindet `currentUidProvider` mit Crashlytics.

Das Library-Feature ergänzt `LibraryFilter` und `applyLibraryFilter` in `domain/`, `libraryFilterProvider`, `filteredLibraryProvider`, `libraryTotalCountProvider`, `effectiveLibrarySortProvider` und `LibraryActions` in `application/` sowie `LibraryScreen`, `LibraryCoverGrid` und `LibraryFilterSheet` in `presentation/`. Bei null Treffern in der Bibliothek schwenkt die Suche in den Katalog um (`libraryCatalogQueryProvider`, `libraryCatalogResultsProvider` und `LibraryCatalogDismissal` in `application/library_catalog_providers.dart`; Datenfluss in [04](04-state-and-data-flow.md#bibliothekssuche-schwenkt-in-den-katalog-um)). Der Router bindet `LibraryScreen` als Startseite (`/`) ein; der FAB öffnet `/discover`.

Das Discover-Feature stellt `discoverQueryProvider` (300 ms Debounce), `discoverResultsProvider` (Suche), `discoverPopularProvider(type)`, `discoverFeaturedProvider` und `discoverLibraryRefsProvider` in `application/` sowie `DiscoverScreen` in `presentation/` bereit. Die Poster-Kachel mit Text im Bild liegt als `PosterTitleTile` in `shared/widgets/`, die Treffer der Katalogsuche (Personenreihe und Poster-Raster) als `DiscoverResultSlivers`, damit Entdecken und die Bibliothekssuche dieselbe Darstellung nutzen. Das Person-Feature ergänzt `PersonFilmographyItem`, `buildPersonFilmography` und `calculateAge` in `domain/`, `personDetailsProvider` und `personFilmographyProvider` in `application/` sowie `PersonScreen` und `InvalidPersonScreen` in `presentation/`. Der Router bindet `/discover`, `/person/:id` und `/person/:id/images` ein (`PersonGallerySection`, `PersonGalleryScreen`). Die Vollbildansicht (`ImageGalleryViewer`) und die Mosaik-Kachel (`GalleryTile`) liegen in `shared/widgets/`, weil Titel und Personen sie nutzen. Die Personenseite nutzt `PosterImage` für das große Profilfoto und das horizontale Filmografie-Karussell sowie `HomeAppBarButton` für den Rückweg zur Bibliothek. `LibraryMembershipBadge` stellt den beiden Features eine gemeinsame lokalisierte Beschriftung und Grün-Palette für Hell- und Dunkelmodus bereit.

Das Oscars-Feature stellt `OscarWins` in `domain/` und den lazy geladenen `oscarWinsProvider` (`keepAlive: true`) sowie `oscarWinsForImdbProvider` in `application/` bereit. `core/firebase/messaging_token_service.dart` kapselt Berechtigungsanfrage und Geräte-FCM-Token über `messagingTokenServiceProvider`. Das Title-Feature enthält `reconcileLibraryEntrySummary` in `domain/`, `titleDetailsProvider`, `currentMessagingTokenProvider`, `titleAlertProvider`, `isTitleAlertActiveProvider` und `TitleActions` in `application/` sowie `TitleDetailsScreen`, `TitleWatchlistDialog`, Abschnitts-Widgets, `TitleGallerySection` (Mosaik), `TitleGalleryScreen` (Vollbild) und `InvalidTitleRouteScreen` in `presentation/`. Der Router bindet `/title/:type/:id` über `Routes.title(ref)` und `/title/:type/:id/images` über `Routes.titleImages(ref, start:)` ein. Die Detailseite nutzt `HomeAppBarButton` aus `shared/widgets`. `trailerPlayerProvider` bindet die Plattformwiedergabe in der Presentation ein.

Das Watchlists-Feature ergänzt `visibleWatchlistsProvider`, `activeWatchlistProvider`, `visibleWatchlistItemsProvider` und `WatchlistActions` in `application/` sowie `WatchlistsScreen`, `WatchlistCoverGrid` (Kacheln `PosterTitleTile` aus `shared/widgets`, wie in der Bibliothek) und Dialoge in `presentation/`. Der Router bindet `/watchlists` und `/watchlists/:id` ein; `LibraryScreen` bietet den Einstieg über den Seitenkopf.

`StaleSummaryRefresher` liegt als `staleSummaryRefresherProvider` in `title/application/`. Das Alerts-Feature ergänzt `PushNotifications` und `mediaRefFromPushData` in `domain/`, `FirebasePushNotifications` in `data/` und `pendingPushTargetProvider` in `application/`; die Navigation selbst liegt in `app/`, weil nur dort der Router bekannt ist. `AlertActions` in `alerts/application/` löscht alle Alerts des Kontos; die Einstellungen binden es mit `ConfirmDialog` ein. Das Settings-Feature ergänzt `AccountActions` in `application/` sowie `SettingsScreen` mit „Über“-Bereich in `presentation/`; der Router bindet `/settings` ein.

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
| `data` | `domain`, `core`, Firebase/Dio | Widgets, `BuildContext`, Navigation, Dialoge, Hinweise |
| `application` | `domain`, `data` (über Provider), `core` | Widgets, `BuildContext` |
| `presentation` | `application`-Provider, `domain`-Typen, `shared` | Repositories/DTOs direkt, Firebase/Dio direkt |
| `core` | externe Pakete | irgendein `features/*` |
| `shared` | Flutter, `core/domain` | irgendein `features/*` |

Weitere Regeln:
- **Kein `BuildContext` unterhalb der Presentation.** Dialoge, Hinweise und Navigation lösen ausschließlich Widgets aus, z. B. als Reaktion auf einen Notifier-Zustand oder ein Ergebnis. Die App zeigt keine Snackbars; Rückmeldungen stehen dort, wo gehandelt wurde ([ADR-0024](../adr/0024-rueckmeldungen-ohne-snackbar.md)).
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
`freezed`, `json_serializable` und `riverpod_generator` erzeugen `*.g.dart`/`*.freezed.dart` (Konfiguration in `build.yaml`: nur für `lib/{app,core,features,shared}`, JSON-Felder in `snake_case`). `go_router_builder` wird vorerst nicht genutzt ([ADR-0012](../adr/0012-ergaenzende-pakete-phase-1.md)). `gen-l10n` erzeugt `lib/l10n/app_localizations*.dart` bei `flutter pub get`. Generierte Dateien werden **eingecheckt**, damit Reviews ohne Generierungsschritt funktionieren; CI (`ci.yml`) bricht ab, wenn sie veraltet sind. Nach Änderungen: `dart run build_runner build`.
