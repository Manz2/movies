# ADR-0031: Suche ohne Hinweise, Filter pausieren bei leerer Suche

- **Status:** angenommen
- **Datum:** 2026-12-24

## Kontext
Nach [ADR-0027](0027-suche-in-der-bibliothek-statt-entdecken.md) zeigte die Suche Kasten „Nicht in deiner Bibliothek“, KI-Hinweis, KI-Kopfzeile und Einführungsblase. Im TestFlight-Build war das zu viel; Suchleistenfarbe und -symbol (Lupe, Weltkugel, KI-Zeichen) zeigen den Zustand schon.

## Entscheidung
- Alle Hinweistexte der Suche entfallen bis auf eine schlichte Zeile unter der Leiste (ohne Kasten und Buttons, in der Farbe der Leiste): „Nicht in deiner Bibliothek, Treffer aus TMDB“ bzw. „Vorschläge der KI zu deiner Beschreibung“. Farbe und Symbol allein verstand im ersten Test nicht jeder. Entfallen sind: Katalog-Kasten samt „Zurück“, KI-Hinweisstreifen, „Vorschläge der KI“, „Nur nach Titel suchen“ und die Einführungsblase. Leeren der Suche führt zurück zur Bibliothek.
- Findet die Suche mit aktiven Filtern nichts, aber ohne Filter etwas, gelten die Filter vorübergehend nicht (abgeleitet in `filteredLibraryProvider`, Filter-Icon ohne Zahl). Der gespeicherte Filter wird nicht verändert und gilt nach dem Leeren der Suche wieder. Erst wenn auch ohne Filter nichts trifft, folgen TMDB und KI.
- Die Kopfzeile nennt die Zahl der angezeigten Titel („115 Titel“), nicht „n von m“.
- Das Popup der drei Punkte in der Watchlist-Ansicht wird ein Bottom-Sheet im Stil des Eintragsmenüs; der Watchlist-Kopf ist eine Zeile.
- Beim Aktivieren eines Alerts dreht eine Ladeanimation anstelle des Symbols der Kachel (mindestens 1 Sekunde), ohne Fortschrittskasten. Nur beim allerersten Aktivieren erklärt einmalig pro Gerät ein kurzer Satz, was passiert (`device.alert_explanation_seen`).

## Betrachtete Alternativen
- **Filter dauerhaft zurücksetzen** – der Nutzer müsste sie neu setzen.
- **Hinweise behalten, nur kleiner** – vom Nutzer verworfen.

## Konsequenzen
- Positiv: ruhigere Oberfläche, weniger Code.
- Negativ: Wer die KI nicht möchte, kann sie nicht mehr per Link abschalten; eine neue Einführung der KI-Suche gibt es nicht.
