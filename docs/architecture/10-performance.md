# 10 – Performance

> **Status:** umgesetzt (Stand 2026-12-06) – die Budgets sind nicht gemessen; Baseline der Alt-App und Profile-Messung entfallen (Entscheidung vom 2026-12-06).

## Budgets
Gemessen im Profile-Build auf einem realen Gerät.

| Szenario | Budget |
|---|---|
| Kaltstart → Bibliotheksliste sichtbar (ab erstem Frame) | < 300 ms, auch im Flugmodus |
| Tap auf Titel → Detailseite sichtbar | sofort (gleicher Frame wie Navigation), Inhalte nachgeladen |
| TMDB-Requests pro Detailseite | 1 (0 bei Cache-Hit) |
| Filter/Sortierung anwenden (~1000 Einträge) | < 16 ms (kein Frame-Drop) |
| Scrollen der Bibliothek | keine Jank-Frames im DevTools-Performance-Overlay |

## Maßnahmen
| Maßnahme | Wirkung | Details |
|---|---|---|
| Firestore-Offline-Cache als erste Datenquelle | Kein Netzwerk im Startpfad | [Datenfluss](04-state-and-data-flow.md#lesepfad-bibliothek-offline-first) |
| Schlanke Bibliotheksdokumente (keine Cast-Arrays) | ~10× weniger Daten | [Datenmodell](03-data-model.md) |
| Ein TMDB-Request mit `append_to_response` + HTTP-Cache | statt bis zu 9 seriellen Requests | [Externe Dienste](05-external-services.md#tmdb) |
| Sofortige Navigation, Abschnitte mit Skeletons | kein blockierender Dialog | |
| Oscar-Lookup als JSON-Map | O(1) statt Full-Table-Scan | [ADR-0006](../adr/0006-oscar-daten-als-json-map.md) |
| Filter/Sort als reine Funktion in eigenem Provider | einmal pro Änderung, nicht pro Build | |
| Passende Bildgrößen + `memCacheWidth` | weniger Download und Speicher | |
| `select`, `const`-Widgets, `ListView.builder` mit `itemExtent`, `GridView.builder` und `SliverGrid.builder` | weniger Rebuilds/Layout, lazy Aufbau in Listen und Cover-Grid | |
| Suche mit 300 ms Debounce | weniger Requests | |

## Messung
- Optional: DevTools Timeline (Profile-Build) für Start und Navigation; Ergebnisse mit Datum in `docs/perf-baseline.md` ergänzen. Eine Baseline der Alt-App wird nicht mehr erhoben.
- Optional: Firebase Performance Monitoring für Messwerte aus dem Feld.
