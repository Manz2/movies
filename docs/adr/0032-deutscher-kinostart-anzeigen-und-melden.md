# ADR-0032: Deutscher Kinostart anzeigen und melden

- **Status:** angenommen
- **Datum:** 2026-12-24

## Kontext
`release_date` der Filmdetails ist ein allgemeines Datum, oft nicht das deutsche. Die Detailanfrage holt über `append_to_response` bereits `release_dates` (für die FSK). Alerts meldeten bisher nur die Verfügbarkeit bei einem Streaming-Anbieter.

## Entscheidung
- Das Mapping liest aus `release_dates` den frühesten deutschen Termin vom Typ 2 (limitiert) oder 3 (Kino) in `TitleDetails.germanTheatricalRelease`. Das Feld wird nicht gespeichert (keine Schema-Änderung, Firestore-Rules unverändert) und verursacht keinen zusätzlichen Request.
- Die Detailseite zeigt bei einem Termin ab heute den Chip „Ab 14. Januar im Kino“. Danach verschwindet er.
- `checkAvailability` meldet den Kinostart: Für Filme ohne Flatrate-Verfügbarkeit fragt die Function `/movie/{id}/release_dates` ab. Fällt der deutsche Starttag auf heute (Europe/Berlin), bekommen Alerts, die vor diesem Tag angelegt wurden, „startet heute im Kino!“. Der Alert bleibt für die Streaming-Meldung bestehen. Weil der Lauf täglich ist und nur am Starttag gesendet wird, braucht es kein Merkfeld im Alert (die Rules erlauben keine weiteren Felder).

## Betrachtete Alternativen
- **Merkfeld `theatricalNotified` im Alert:** bräuchte eine Rules-Änderung und einen Rules-Deploy.
- **Termin beim Anlegen des Alerts speichern:** gleiche Rules-Änderung; zudem verschieben sich Starttermine.

## Konsequenzen
- Positiv: keine Datenmodelländerung, genau eine zusätzliche TMDB-Abfrage je noch nicht streambarem Filmtitel und Lauf.
- Negativ: Fällt der tägliche Lauf am Starttag aus, entfällt die Kinomeldung. Verschiebt TMDB den Termin am Starttag selbst, kommt sie entsprechend später oder nicht.
