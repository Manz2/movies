# Dokumentation

Einstiegspunkt für die Projektdokumentation von „movies“.

| Bereich | Inhalt |
|---|---|
| [Architektur](architecture/README.md) | Wie die App aufgebaut ist: Schichten, Datenmodell, Datenfluss, externe Dienste, Sicherheit, Betrieb, Tests |
| [Architekturentscheidungen (ADRs)](adr/README.md) | Warum etwas so gebaut ist – eine Datei pro Entscheidung |
| [Refactoring-Plan](refactoring-plan.md) | Fortschritt des laufenden Neuaufbaus mit Checklisten |
| [Release](release.md) | CI/CD-Anleitung: Überblick über CI (GitHub Actions) und iOS-Release über Codemagic, erstes Release der neuen App, Notfall-Hotfix der App-Store-Version |
| [Performance-Baseline](perf-baseline.md) | Messvorgehen und Vergleichswerte der Alt-App |

## Konventionen
- Alle Dokumente sind Markdown, Sprache Deutsch; Code-Bezeichner bleiben Englisch.
- Diagramme als [Mermaid](https://mermaid.js.org/) direkt im Markdown (rendert auf GitHub und in den meisten IDEs).
- Jedes Architekturdokument trägt oben einen **Status** (`geplant`, `in Umsetzung`, `umgesetzt`) und wird im selben Commit wie die zugehörige Code-Änderung aktualisiert.
- Entscheidungen werden nicht nachträglich umgeschrieben: Eine geänderte Entscheidung bekommt ein neues ADR, das alte wird auf `abgelöst durch ADR-xxxx` gesetzt.
- Links relativ setzen, damit sie im Repo und in der IDE funktionieren.
