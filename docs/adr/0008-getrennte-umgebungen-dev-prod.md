# ADR-0008: Getrennte Umgebungen dev/prod mit Emulator

- **Status:** abgelöst durch [ADR-0009](0009-nur-prod-umgebung.md)
- **Datum:** 2026-12-05

## Kontext
Es gibt nur ein Firebase-Projekt (`movies-1430c`). Entwicklung, Tests und die geplante Datenmigration würden direkt auf echten Nutzerdaten laufen. Secrets werden in CI als Dart-Datei aus base64 wiederhergestellt.

## Entscheidung
- Drei Umgebungen: `local` (Firebase Emulator Suite), `dev` (Projekt `movies-dev`), `prod` (`movies-1430c`).
- Konfiguration ausschließlich über `--dart-define-from-file=env/<env>.json` (gitignored, Vorlage eingecheckt).
- Firestore und Functions in `europe-west3`.

Details: [Umgebungen, Konfiguration & CI](../architecture/08-environments-config-ci.md).

## Betrachtete Alternativen
- **Ein Projekt mit Präfixen/Test-Accounts** – Risiko, Prod-Daten zu verändern; Rules- und Function-Tests beeinflussen Prod.
- **Flavors über native Build-Konfigurationen** – mehr Plattformaufwand; `--dart-define-from-file` reicht für die benötigten Unterschiede.

## Konsequenzen
- Positiv: Migration und Rules sind gefahrlos testbar; keine Secrets im Repo.
- Negativ: Zwei Firebase-Projekte müssen gepflegt werden (Rules, Indizes, Functions jeweils deployen).
