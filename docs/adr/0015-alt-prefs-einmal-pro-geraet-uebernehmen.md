# ADR-0015: Alt-Prefs einem Konto pro Gerät zuordnen

- **Status:** angenommen; für die Sortierung abgelöst durch [ADR-0020](0020-standardsortierung-pro-geraet.md)
- **Datum:** 2026-12-05

## Kontext

Die Alt-App hat Sortierung, Watchlist-ID und Schriftgröße geräteweit über die Legacy-API von `shared_preferences` gespeichert. Aus den Alt-Schlüsseln lässt sich kein Besitzer ableiten. Die neue App speichert die Schriftgröße geräteweit und die übrigen Einstellungen in Firestore. [Datenmodell](../architecture/03-data-model.md)

## Entscheidung

Das erste angemeldete Konto, für das übertragbare Alt-Prefs vorliegen, wird vor dem Firestore-Zugriff lokal als Besitzer vermerkt. Eine Transaktion ergänzt fehlende Felder in `users/{uid}.settings` und erhält bereits gesetzte Werte. Nach erfolgreicher Transaktion wird die Übernahme lokal als erledigt markiert. Die Legacy-Schlüssel bleiben erhalten. Die Schriftgröße wird beim Start übernommen, wenn `device.font_size` fehlt.

## Betrachtete Alternativen

- Die Alt-Prefs bei jedem neuen Konto importieren. Dadurch würde ein Kontowechsel die geräteweite Watchlist-ID in weitere Konten übertragen.
- Die Alt-Prefs bei jedem Start synchronisieren. Dadurch könnten spätere Änderungen aus Firestore überschrieben werden.

## Konsequenzen

- Wiederholung nach einem Schreibfehler bleibt an dasselbe Konto gebunden. Die Transaktion benötigt Verbindung zu Firestore.
- Auf einem Gerät mit mehreren Konten entscheidet die erste Anmeldung mit Alt-Prefs über die Zuordnung.
