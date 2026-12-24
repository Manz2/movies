# ADR-0027: Eine Suche in der Bibliothek statt des Entdecken-Screens

- **Status:** angenommen
- **Datum:** 2026-12-24

## Kontext
Titel kamen bisher über den Plus-Button der Bibliothek in den eigenen Screen „Entdecken“ (beliebte Titel, zufälliger großer Film, schwebende Suche mit TMDB, Personen und KI). Daneben gab es die Suche der Bibliothek, die bei null Treffern schon in den Katalog umschwenkt. Zwei Suchen und ein eigener Screen für den Einstieg sind mehr Oberfläche, als die App braucht ([UI-Feedback](../ui-feedback-2026-12.md), Punkt 13).

## Entscheidung
Es gibt nur noch die Suche in der Bibliothek:
- Der Plus-Button und der Screen „Entdecken“ samt Route `/discover`, beliebten Titeln und Zufallstitel entfallen.
- Die Suchleiste der Bibliothek heißt „Suchen und hinzufügen“ und ist auch bei leerer Bibliothek sichtbar.
- Reihenfolge: zuerst Treffer aus der eigenen Bibliothek. Gibt es keine, schwenkt die Suche in den Katalog um (TMDB: Titel und Personen), wie bisher unter „Entdecken“. Liefert auch TMDB nichts, übernimmt die KI-Suche ([ADR-0025](0025-ki-suche-ueber-cloud-function-und-gemini.md)). Bei leerer Bibliothek geht die Suche direkt in den Katalog, ohne „Zurück“.
- Die Einführung der KI-Suche sitzt über der Suchleiste der Bibliothek.
- Die Watchlist-Seite verliert ihren Plus-Button. Titel kommen über die Detailseite in eine Liste.

`discoverQueryProvider`, `discoverResultsProvider`, `discoverLibraryRefsProvider` und `DiscoverResultSlivers` bleiben als gemeinsame Bausteine der Katalogsuche bestehen.

## Betrachtete Alternativen
- **Plus-Button behalten, nur bei leerer Bibliothek** – zwei Wege zum selben Ziel, vom Nutzer verworfen.
- **Entdecken als Tab** – mehr Navigation ohne Bedarf.

## Konsequenzen
- Positiv: ein Einstieg, weniger Code und Tests, keine ungenutzten Popular-Aufrufe an TMDB.
- Negativ: Es gibt keine Stöberansicht mehr; wer nichts Bestimmtes sucht, findet nichts Neues.
- Folgearbeiten: `fetchPopular` im `TmdbClient` ist ungenutzt und kann bei Gelegenheit entfallen.
