# ADR-0028: Watchlist-Auswahl pro Gerät, „Nach oben schieben“ über `addedAt`

- **Status:** angenommen
- **Datum:** 2026-12-24

## Kontext
Die zuletzt gewählte Watchlist lag als `settings.currentWatchlistId` im Konto. Wer auf zwei Geräten verschiedene Listen offen hat, überschrieb sich gegenseitig ([UI-Feedback](../ui-feedback-2026-12.md), Punkt 16). Zusätzlich soll ein Titel per Long-Press nach oben geschoben werden können (Punkt 15). Items werden nach `addedAt` absteigend sortiert.

## Entscheidung
- Die Auswahl liegt in den Geräte-Einstellungen (`device.selected_watchlist_id`), analog zu [ADR-0020](0020-standardsortierung-pro-geraet.md). Das Feld `currentWatchlistId` in Firestore wird nicht mehr gelesen oder geschrieben und bleibt in alten Dokumenten stehen. Die Rules bleiben unverändert.
- Priorität der aktiven Liste: lokale Auswahl, Deep-Link `/watchlists/:id`, Geräte-Auswahl, erste vorhandene Liste.
- „Nach oben schieben“ setzt `addedAt` des Items auf die aktuelle Zeit. Das Datenmodell ändert sich nicht; die Reihenfolge ergibt sich weiter aus der bestehenden Sortierung. Der ursprüngliche Hinzufügezeitpunkt geht dabei verloren.

## Betrachtete Alternativen
- **Eigenes Feld `position`** – Schemaänderung, Rules und Migration für wenig Nutzen.
- **Auswahl im Konto lassen** – Geräte stören sich weiter gegenseitig.

## Konsequenzen
- Positiv: keine Rules- oder Schemaänderung, jedes Gerät merkt sich seine Liste.
- Negativ: Eine frische Installation startet mit der ersten Liste statt der zuletzt genutzten.
