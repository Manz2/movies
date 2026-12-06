# ADR-0020: Standardsortierung pro Gerät speichern

- **Status:** angenommen
- **Datum:** 2026-12-05

## Kontext

Die neue App hat die Standardsortierung der Bibliothek (`defaultSort`, `ascending`) in `users/{uid}.settings` gespeichert. In der Alt-App galt sie pro Gerät, und der [UI-Abgleich](../ui-abgleich-legacy.md) (F9, E2) stellt das wieder her. Prod-Dokumente enthalten die beiden Felder bereits. Es gibt nur Prod ([ADR-0009](0009-nur-prod-umgebung.md)).

## Entscheidung

- Die Standardsortierung liegt in den Geräte-Einstellungen (`device.default_sort`, `device.sort_ascending`). `currentWatchlistId` bleibt in `users/{uid}.settings`.
- Die Alt-Prefs `default_sort_by` und `default_accending` werden beim Start in die Geräte-Einstellungen übernommen, solange `device.default_sort` fehlt, mit derselben Umkehr der Richtung wie bisher. Das braucht weder Konto noch Verbindung. Der Teil von [ADR-0015](0015-alt-prefs-einmal-pro-geraet-uebernehmen.md), der die Sortierung einem Konto zuordnet, ist damit abgelöst; für `current_watchlist` gilt ADR-0015 weiter.
- Werte, die schon in Firestore stehen, werden nicht auf das Gerät übernommen.
- Die App lässt die Altfelder in Firestore stehen. Sie schreibt `settings` per Merge nur mit `currentWatchlistId`.
- Die Rules verlangen die Altfelder nicht mehr, erlauben sie aber weiter mit gültigem Typ.

## Betrachtete Alternativen

- **Altfelder beim nächsten Schreiben löschen.** Das bräuchte `FieldValue.delete` in jedem Schreibweg und brächte keinen Nutzen: Die Felder sind klein, niemand liest sie, und die Konto-Löschung entfernt sie mit dem Dokument. Die Rules müssten sie bis zum letzten betroffenen Konto trotzdem dulden. Außerdem bliebe kein Weg zurück.
- **Altfelder per Skript in Prod entfernen.** Ein Eingriff in Prod-Daten mit Backup und Dry-Run für reine Kosmetik.
- **Firestore-Werte einmalig auf das Gerät übernehmen.** Die neue App ist noch nicht veröffentlicht ([ADR-0011](0011-neue-app-ersetzt-alt-app-ab-phase-1.md)). Wer von der Alt-App kommt, hat die Sortierung in den lokalen Prefs.

## Konsequenzen

- Positiv: Die Sortierung ist sofort beim Start verfügbar; „Als Standard speichern“ hängt nicht mehr vom geladenen Konto-Snapshot ab.
- Die Sortierung gilt für alle Konten eines Geräts und wird nicht zwischen Geräten abgeglichen.
- Auf Geräten, die bisher nur die neue App aus Entwicklungs-Builds nutzten, steht die Sortierung wieder auf „Hinzugefügt, absteigend“.
- **Erledigt am 2026-12-06:** Die neuen Rules sind in Prod deployt. Ursprünglich galt: Die neuen Rules müssen vor dem nächsten Release nach Prod ([Deploy](../architecture/08-environments-config-ci.md#deploy-der-firestore-rules)). Die bisherigen Prod-Rules verlangen `defaultSort` und `ascending` und lehnen für ein Konto ohne diese Felder das Speichern von `currentWatchlistId` ab.
