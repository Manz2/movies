# ADR-0007: Feature-first-Struktur mit Schichten

- **Status:** angenommen
- **Datum:** 2026-12-05

## Kontext
Der alte Code ist nach Seiten organisiert (`home/`, `movie/`, `search/` …), mischt UI, Logik und Datenzugriff in denselben Klassen und dupliziert Funktionen über mehrere Controller. Services liegen lose in `lib/src/`.

## Entscheidung
Der Code wird **feature-first** organisiert (`lib/features/<feature>/`), innerhalb jedes Features in die Schichten `domain`, `data`, `application`, `presentation`. Featureübergreifende Infrastruktur liegt in `core/`, wiederverwendbare Widgets in `shared/`. Die Abhängigkeitsregeln sind in [Struktur & Schichten](../architecture/02-structure-and-layers.md) festgelegt.

## Betrachtete Alternativen
- **Layer-first** (`lib/data`, `lib/domain`, `lib/ui`) – zusammengehöriger Code liegt weit auseinander; Features lassen sich schlecht einzeln bearbeiten.
- **Volle Clean Architecture mit Use-Case-Klassen pro Aktion** – für die App-Größe zu viel Boilerplate; Use-Case-Logik lebt stattdessen in Notifiern der `application`-Schicht.

## Konsequenzen
- Positiv: Features sind in sich geschlossen und einzeln portier- und testbar; klare Regeln verhindern erneute Vermischung.
- Negativ: Etwas mehr Ordner und Dateien; die Schichtregeln müssen in Reviews (und per Lint, wo möglich) durchgesetzt werden.
