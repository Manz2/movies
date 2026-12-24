# UI-Feedback Dezember 2026

> **Status:** umgesetzt (2026-12-24). Punkt 2 als kleiner Durchgang (Semantik und Beschriftung der neuen Bedienelemente), kein großer Umbau. Entscheidungen: [ADR-0027](adr/0027-suche-in-der-bibliothek-statt-entdecken.md), [0028](adr/0028-watchlist-auswahl-pro-geraet-und-nach-oben.md), [0029](adr/0029-oscar-details-fuer-titel-und-personen.md), [0030](adr/0030-verbrauch-von-ki-und-tmdb-beobachten.md).

Jeder Punkt ist ein **Umsetzungswunsch**: Die Spalte „Zielbild“ beschreibt in einem Satz, wie sich die App danach verhalten soll. „Zu prüfen“ heißt: Erst klären, ob es technisch und nach den TMDB-Regeln machbar ist.

| # | Bereich | Zielbild (soll umgesetzt werden) | Stand |
|---|---|---|---|
| 1 | Schauspieler | Im Flugmodus soll die Ladeanimation in der Schauspieler-Ansicht so lange weiterlaufen, bis das Bild tatsächlich geladen ist. | umgesetzt |
| 2 | Allgemein | Die App soll auf UX und Barrierefreiheit geprüft und die Befunde sollen behoben werden (Kontraste, Schriftgrößen, Touch-Ziele, Screenreader). | umgesetzt |
| 3 | Allgemein | Die App soll ein neues Icon bekommen. | umgesetzt |
| 4 | Watchlists | Der Header der Watchlist soll sich beim Scrollen wie auf dem Home Screen verhalten und beim Antippen nicht mehr verschwinden. | umgesetzt |
| 5 | Schauspieler | Die Schauspieler-Ansicht soll die Oscars der Person anzeigen. | umgesetzt |
| 6 | KI-Suche | Bei jedem neuen KI-Request, auch nach kurzen Unterbrechungen, soll ein Hinweis erscheinen, und KI- sowie TMDB-Requests sollen gezählt und im Monitoring erfasst werden. | umgesetzt |
| 7 | KI-Suche | Eine geänderte KI-Suche soll kein komplettes Neuladen der Ergebnisse auslösen. | umgesetzt |
| 8 | Suche | Nach dem Absenden der Suche soll die Tastatur ausgeblendet werden, und ein eigener Button soll sie bei Bedarf wieder einblenden. | umgesetzt |
| 9 | Suche | Das Schauspielerbild in den Suchergebnissen soll rund bleiben, aber einen mittigeren Bildausschnitt zeigen. | umgesetzt |
| 10 | Benachrichtigungen | Beim Aktivieren von Benachrichtigungen soll eine Ladeanimation erscheinen und eine kurze Erklärung, was dabei tatsächlich passiert. | umgesetzt |
| 11 | Detailseite | Die Sterne-Bewertung soll sich intuitiv setzen lassen. | umgesetzt |
| 12 | Schauspieler | Schauspieler sollen statt reiner Porträtfotos möglichst auch Bilder aus ihren Filmen bekommen. | umgesetzt |
| 13 | Bibliothek | Der Plus-Button auf dem Home Screen soll durch eine bessere Lösung ersetzt werden, zum Beispiel eine in den bestehenden Home Screen integrierte Suche. | umgesetzt |
| 14 | Watchlists | Titel sollen sich genauso einfach aus einer Watchlist entfernen lassen, wie man sie hinzufügt. | umgesetzt |
| 15 | Watchlists | Watchlists sollen sich sortieren lassen, oder einzelne Einträge sollen sich nach oben schieben lassen. | umgesetzt |
| 16 | Watchlists | Die ausgewählte Watchlist soll pro Gerät gespeichert werden, nicht pro Account. | umgesetzt |
| 17 | Oscars | Ein Tipp auf die Oscars eines Titels oder einer Person soll anzeigen, um welche Oscars es sich handelt (Kategorie und Film). | umgesetzt |
| 18 | Bibliothek | Die angezeigte Titelzahl soll sich an den aktiven Filtern ausrichten. | umgesetzt |
| 19 | Cover | Die TMDB-Bewertung soll auf den Covern überall angezeigt werden, außer auf dem Home Screen. | umgesetzt |
