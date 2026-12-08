# Dokumentation

Einstiegspunkt für die Projektdokumentation von „movies“.

| Bereich | Inhalt |
|---|---|
| [Architektur](architecture/README.md) | Wie die App aufgebaut ist: Schichten, Datenmodell, Datenfluss, externe Dienste, Sicherheit, Betrieb, Tests |
| [Architekturentscheidungen (ADRs)](adr/README.md) | Warum etwas so gebaut ist – eine Datei pro Entscheidung |
| [Release](release.md) | CI/CD-Anleitung: iOS-Release über Codemagic, Notfall-Hotfix der App-Store-Version |
| [Refactoring-Plan](refactoring-plan.md) | Archiv des abgeschlossenen Neuaufbaus; führt nur noch offene Punkte (RTDB-Abschaltung, Crashlytics-Symbolisierung) fort |
| [UI-Feedback Dezember 2026](ui-feedback-2026-12.md) | Offene Rückmeldungen aus eigenen Tests der App, je Punkt ein Satz |
| [UI-Abgleich Alt-App](ui-abgleich-legacy.md) | Archiv: Entscheidungen zum Vergleich der Alt-App (1.2.0) mit der neuen App |
| [Performance-Baseline](perf-baseline.md) | Archiv: Messvorgehen und Vergleichswerte der Alt-App (Messung entfällt) |

## Konventionen
- Alle Dokumente sind Markdown, Sprache Deutsch; Code-Bezeichner bleiben Englisch.
- Diagramme als [Mermaid](https://mermaid.js.org/) direkt im Markdown.
- Jedes Architekturdokument trägt oben einen kurzen **Status** (`geplant`, `in Umsetzung`, `umgesetzt` mit Stand und offenen Punkten, kein Verlauf) und wird im selben Commit wie die zugehörige Code-Änderung aktualisiert.
- Entscheidungen werden nicht nachträglich umgeschrieben: Eine geänderte Entscheidung bekommt ein neues ADR, das alte wird auf `abgelöst durch ADR-xxxx` gesetzt.
- Links relativ setzen, damit sie im Repo und in der IDE funktionieren.
