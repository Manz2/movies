# ADR-0016: Watchlist-Items und Settings offline schreiben

- **Status:** angenommen
- **Datum:** 2026-12-05

## Kontext

Die Transaktionen aus Phase 2b zum Schreiben von Watchlist-Items und Settings brauchen eine Serververbindung. Firestore soll Nutzeränderungen auch offline annehmen. [ADR-0003](0003-keine-eigene-lokale-datenbank.md)

## Entscheidung

Watchlist-Items werden direkt per `set` geschrieben. Bei Create und Update prüfen die Firestore Rules die Existenz der Eltern-Watchlist. Settings-Commands schreiben die vollständige Map aus dem aktuellen lokalen Stand und der gewünschten Änderung per `set` mit Merge. Der einmalige Alt-Prefs-Import ergänzt weiterhin fehlende Felder in einer Transaktion. [ADR-0015](0015-alt-prefs-einmal-pro-geraet-uebernehmen.md)

## Betrachtete Alternativen

- Transaktionen für reguläre Änderungen beibehalten. Dadurch wären diese Aktionen nur online möglich.
- Einzelne Settings-Felder schreiben. Beim ersten Schreiben kann eine unvollständige Map die Pflichtfelder aus den Rules verfehlen.

## Konsequenzen

- Die Oberfläche zeigt lokale Änderungen aus dem Firestore-Stream an. Sie verarbeitet die spätere Serverantwort asynchron.
- Gleichzeitige Geräteänderungen an Settings werden auf Ebene der vollständigen Map aufgelöst. Der zuletzt synchronisierte Schreibvorgang bestimmt die drei Felder.
- Die Eigentümer-Rules erlauben weiterhin das Löschen verwaister Items, damit eine unterbrochene Bereinigung wiederholt werden kann.
