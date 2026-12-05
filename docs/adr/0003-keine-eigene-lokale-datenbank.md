# ADR-0003: Keine eigene lokale Datenbank

- **Status:** angenommen
- **Datum:** 2026-12-05

## Kontext
Die alte App hielt eine Kopie aller Filme in JsonStore und synchronisierte sie bei jedem Start vollständig mit der RTDB. Geplant war zunächst ein Ersatz durch Drift (SQLite). Mit Firestore ([ADR-0002](0002-firestore-statt-realtime-database.md)) steht jedoch bereits ein persistenter Offline-Cache zur Verfügung.

## Entscheidung
Es gibt **keine eigene lokale Datenbank** für Nutzerdaten. Firestore ist Single Source of Truth, sein Offline-Cache die einzige lokale Persistenz. Filter, Sortierung und Suche laufen im Speicher auf der immutablen Liste. TMDB-Antworten werden über `dio_cache_interceptor` gecacht, Geräte-Einstellungen in `SharedPreferencesWithCache`.

## Betrachtete Alternativen
- **Drift als lokale Source of Truth + eigener Sync** – SQL-Indizes und reaktive Queries, aber doppelte Datenhaltung, eigene Sync-/Konfliktlogik und deutlich mehr Code. Bei wenigen tausend Einträgen kein spürbarer Vorteil.
- **Weiter JsonStore** – Ursache der aktuellen Performanceprobleme.

## Konsequenzen
- Positiv: eine Datenquelle, kein Sync-Code, weniger Fehlerquellen; `json_store` und `sqflite` entfallen.
- Negativ: Abfragen sind auf das beschränkt, was im Speicher effizient ist. Bei Bibliotheken deutlich über ~10.000 Einträgen müsste die Entscheidung neu bewertet werden.
