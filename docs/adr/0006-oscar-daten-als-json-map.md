# ADR-0006: Oscar-Daten als JSON-Map statt SQLite

- **Status:** angenommen
- **Datum:** 2026-12-05

## Kontext
Die App liefert eine 3,3-MB-SQLite-Datei (`assets/data/oscars_data.db`) aus, kopiert sie beim ersten Start ins Dateisystem und fragt sie per `FilmId LIKE '%tt…%'` ab – ein Full-Table-Scan pro Detailseite. Benötigt wird nur die Anzahl gewonnener Oscars pro IMDb-ID.

## Entscheidung
Ein Preprocessing-Script unter `oscars/` erzeugt `assets/data/oscar_wins.json` (`{ "<imdbId>": <Anzahl> }`, nur Gewinner). Die App lädt die Map einmal lazy in einen `keepAlive`-Provider. `sqflite` und die SQLite-Datei entfallen.

## Betrachtete Alternativen
- **SQLite behalten mit Index auf normalisierter IMDb-ID** – schnell, aber weiterhin große Datei, Kopierschritt beim Start und zusätzliche Abhängigkeit.
- **Oscar-Daten in Firestore** – unnötige Reads und Kosten für statische Daten.

## Konsequenzen
- Positiv: O(1)-Lookup, deutlich kleineres App-Bundle, eine Abhängigkeit weniger.
- Negativ: Aktualisierung der Oscar-Daten erfordert erneutes Ausführen des Scripts und einen App-Release (wie bisher).
