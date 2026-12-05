# ADR-0022: Wählbare Designs statt Hell/Dunkel-Schalter

- **Status:** angenommen
- **Datum:** 2026-12-05

## Kontext
Die Farben aus der Seed-Farbe Indigo gefielen nicht. Nach Mockups mit mehreren Schemata sollen drei davon wählbar sein: Petrol und Koralle, Samtsaal und Leinwand (Schwarz). Ein helles Theme gibt es nur für Petrol und Koralle.

## Entscheidung
- Eine einzige Auswahl `AppDesign` ersetzt `ThemeMode`: „Automatisch“, „Matinee“ (Petrol hell), „Spätvorstellung“ (Petrol dunkel), „Samtsaal“, „Abspann“ (Schwarz).
- „Automatisch“ ist der Standard und folgt dem System zwischen Matinee und Spätvorstellung.
- Die Paletten setzen die sichtbaren Rollen des `ColorScheme` fest; die übrigen liefert `ColorScheme.fromSeed` aus dem Akzent. Farben ohne passende Rolle (Bibliotheks-Schein) stehen in der `ThemeExtension` `AppColors`.
- Die Wahl bleibt gerätebezogen (`device.design`). Das frühere `device.theme_mode` wird einmal übernommen: `light` → Matinee, `dark` → Spätvorstellung, `system` → Automatisch.

## Betrachtete Alternativen
- **Hell/Dunkel/System behalten und daneben ein Farbschema wählen** – Samtsaal und Abspann haben kein helles Gegenstück; die Kombination „hell + Samtsaal“ wäre sinnlos.
- **Ohne „Automatisch“** – Nutzer, deren App heute dem System folgt, würden diese Funktion verlieren.
- **Nur andere Seed-Farben** – damit lassen sich die abgestimmten Gründe (reines Schwarz, Pflaumenrot) nicht erzeugen.

## Konsequenzen
- Positiv: Jedes Design hat feste, per Test auf Kontrast geprüfte Farben.
- Negativ / Risiken: Neue Oberflächen müssen in vier Paletten funktionieren. Der native Startbildschirm folgt der Wahl nicht. Das Indigo-Design entfällt.
- Folgearbeiten: Sichtprüfung auf einem Gerät.
