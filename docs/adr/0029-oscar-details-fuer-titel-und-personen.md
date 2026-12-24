# ADR-0029: Oscar-Details für Titel und Personen

- **Status:** angenommen
- **Datum:** 2026-12-24

## Kontext
Die App zeigt bisher nur die Zahl gewonnener Oscars eines Titels ([ADR-0006](0006-oscar-daten-als-json-map.md)). Erik möchte sehen, wofür ein Titel gewonnen hat, und die Oscars auch auf der Personenseite ([UI-Feedback](../ui-feedback-2026-12.md), Punkte 5 und 17).

## Entscheidung
- `oscars/build_oscar_wins.py` erzeugt zusätzlich `assets/data/oscar_awards.json`: Kategorien (deutsch, Liste), Gewinne je IMDb-ID eines Titels (Kategorie und Gewinner) und je IMDb-ID einer Person (Kategorie und Film). Wissenschaftlich-technische Preise fehlen. Quelle bleibt der Datensatz aus ADR-0006 (DLu/oscar_data, BSD-2-Clause), jetzt im Stand 2025.
- Beide Dateien entstehen aus demselben Lauf, damit Zahl und Liste zusammenpassen. Gegenüber der alten Datei kommen dadurch neuere Preisverleihungen dazu.
- Für Personen lädt die App `external_ids` im bestehenden Personen-Request (`append_to_response`), also ohne zusätzlichen TMDB-Aufruf. Die IMDb-ID wird nur angezeigt und nicht gespeichert.
- Der Oscar-Chip auf Titel- und Personenseite öffnet ein Bottom-Sheet mit Kategorie und Gewinner bzw. Film.

## Betrachtete Alternativen
- **Details in Firestore** – unnötige Schreibvorgänge und Rules für statische Daten.
- **Kategorien englisch lassen** – die App ist deutsch, die Liste ist mit 58 Einträgen überschaubar.

## Konsequenzen
- Positiv: kein Netzwerk für die Details, eine zusätzliche, lazy geladene Datei von ~220 KB.
- Negativ: Neue Preisverleihungen brauchen einen neuen Skriptlauf und ein App-Update. Titel ohne IMDb-ID oder Personen ohne Treffer zeigen keinen Chip.
