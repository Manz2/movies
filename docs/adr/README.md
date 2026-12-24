# Architekturentscheidungen (ADRs)

Architecture Decision Records halten fest, **warum** eine Entscheidung getroffen wurde. Format angelehnt an [MADR](https://adr.github.io/madr/), Vorlage: [template.md](template.md).

## Regeln
- Eine Datei pro Entscheidung: `NNNN-kurzer-titel.md`, fortlaufend nummeriert.
- Ein ADR wird nach der Annahme **nicht mehr inhaltlich geändert**. Ändert sich eine Entscheidung, entsteht ein neues ADR; das alte bekommt den Status `abgelöst durch ADR-NNNN`.
- Ein neues ADR ist fällig, wenn eine Entscheidung schwer umkehrbar ist, mehrere Features betrifft oder bewusst von einer naheliegenden Alternative abweicht (neue Abhängigkeit, Datenmodell, Schichtregel, externer Dienst).

## Übersicht
| ADR | Titel | Status |
|---|---|---|
| [0001](0001-riverpod-als-state-management.md) | Riverpod als State-Management und DI | angenommen |
| [0002](0002-firestore-statt-realtime-database.md) | Firestore statt Realtime Database | angenommen |
| [0003](0003-keine-eigene-lokale-datenbank.md) | Keine eigene lokale Datenbank | angenommen |
| [0004](0004-tmdb-auszug-pro-nutzer-denormalisiert.md) | TMDB-Auszug pro Nutzer denormalisiert speichern | angenommen |
| [0005](0005-tmdb-key-im-client.md) | TMDB-API-Key bleibt im Client | angenommen |
| [0006](0006-oscar-daten-als-json-map.md) | Oscar-Daten als JSON-Map statt SQLite | angenommen |
| [0007](0007-feature-first-schichtenarchitektur.md) | Feature-first-Struktur mit Schichten | angenommen |
| [0008](0008-getrennte-umgebungen-dev-prod.md) | Getrennte Umgebungen dev/prod mit Emulator | abgelöst durch 0009 |
| [0009](0009-nur-prod-umgebung.md) | Nur eine Umgebung (Prod), Emulator nur für Tests | angenommen |
| [0010](0010-functions-toolchain.md) | Werkzeuge der Cloud Functions (Vitest, ESLint, TypeScript 6) | angenommen |
| [0011](0011-neue-app-ersetzt-alt-app-ab-phase-1.md) | Neue App ersetzt die Alt-App ab Phase 1 | angenommen |
| [0012](0012-ergaenzende-pakete-phase-1.md) | Ergänzende Pakete für das Fundament (Phase 1) | angenommen |
| [0013](0013-wiederholbare-rtdb-migration.md) | Wiederholbare RTDB-Migration vor dem ersten Release | angenommen |
| [0014](0014-firestore-fake-fuer-repository-tests.md) | Fake Firestore für Repository-Tests | angenommen |
| [0015](0015-alt-prefs-einmal-pro-geraet-uebernehmen.md) | Alt-Prefs einem Konto pro Gerät zuordnen | angenommen, Sortierung abgelöst durch 0020 |
| [0016](0016-offline-schreibpfade.md) | Watchlist-Items und Settings offline schreiben | angenommen |
| [0017](0017-geraetelokale-email-verifizierung.md) | E-Mail-Verifizierung pro Konto und Installation | angenommen |
| [0018](0018-abmelden-nur-nach-serverabgleich.md) | Abmelden erst nach Serverabgleich, sonst nur auf Bestätigung | angenommen |
| [0019](0019-integrationstests-gegen-emulator.md) | Integrationstests gegen den Emulator mit eigener Firebase-App | angenommen, Workflow abgelöst durch 0023 |
| [0020](0020-standardsortierung-pro-geraet.md) | Standardsortierung pro Gerät speichern | angenommen |
| [0021](0021-youtube-trailer-player.md) | YouTube-Trailer im Querformat einbetten | angenommen |
| [0022](0022-waehlbare-designs.md) | Wählbare Designs statt Hell/Dunkel-Schalter | angenommen |
| [0023](0023-ci-auf-github-actions-ios-release-bei-codemagic.md) | Prüfungen in GitHub Actions, iOS-Release bei Codemagic | angenommen |
| [0024](0024-rueckmeldungen-ohne-snackbar.md) | Rückmeldungen dort anzeigen, wo gehandelt wurde, statt als Snackbar | angenommen |
| [0025](0025-ki-suche-ueber-cloud-function-und-gemini.md) | KI-Suche über eine Cloud Function mit Gemini | angenommen |
| [0026](0026-ki-modell-gemini-3-8-flash-in-region-global.md) | KI-Suche nutzt gemini-3.8-flash in der Vertex-Region „global“ | angenommen |
| [0027](0027-suche-in-der-bibliothek-statt-entdecken.md) | Eine Suche in der Bibliothek statt des Entdecken-Screens | angenommen |
| [0028](0028-watchlist-auswahl-pro-geraet-und-nach-oben.md) | Watchlist-Auswahl pro Gerät, „Nach oben schieben“ über `addedAt` | angenommen |
| [0029](0029-oscar-details-fuer-titel-und-personen.md) | Oscar-Details für Titel und Personen | angenommen |
| [0030](0030-verbrauch-von-ki-und-tmdb-beobachten.md) | Verbrauch von KI und TMDB beobachten | angenommen |
| [0031](0031-suche-ohne-hinweise-filter-pausieren.md) | Suche ohne Hinweise, Filter pausieren bei leerer Suche | angenommen |
| [0032](0032-deutscher-kinostart-anzeigen-und-melden.md) | Deutscher Kinostart anzeigen und melden | angenommen |
