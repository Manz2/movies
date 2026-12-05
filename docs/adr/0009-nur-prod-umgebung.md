# ADR-0009: Nur eine Umgebung (Prod), Emulator nur für Tests

- **Status:** angenommen
- **Datum:** 2026-12-05
- **Löst ab:** [ADR-0008](0008-getrennte-umgebungen-dev-prod.md)

## Kontext
ADR-0008 sah drei Umgebungen vor (lokaler Emulator, `movies-dev`, Prod). Die App ist ein Hobby-Projekt mit wenigen Nutzern. Ein zweites Firebase-Projekt bedeutet doppelte Pflege von Rules, Indizes, Functions, App Check und App-Konfiguration – unverhältnismäßig für den Nutzen.

## Entscheidung
- Es gibt nur das Firebase-Projekt `movies-1430c`. Auch Debug-Builds arbeiten gegen Prod.
- Die Firebase Emulator Suite bleibt, aber **nur für automatisierte Tests** (Rules, Functions, Integration) mit einem `demo-*`-Projekt.
- Konfiguration über eine einzige Datei `env/app.json` (`--dart-define-from-file`, gitignored).
- Risiken werden durch Arbeitsregeln abgesichert: Rules nur nach grünen Emulator-Tests deployen, Deploys immer mit `--only`, Backup + Emulator-Testlauf + Dry-Run vor Datenmigrationen, eigener Test-Account für manuelle Tests, Crashlytics in Debug-Builds aus. Details: [Umgebung, Konfiguration & CI](../architecture/08-environments-config-ci.md).

## Betrachtete Alternativen
- **Getrennte Dev-/Prod-Projekte (ADR-0008)** – sicherer, aber doppelter Pflegeaufwand.
- **Emulator als vollwertige Entwicklungsumgebung** – kein Pflegeaufwand für ein zweites Projekt, aber Push-Benachrichtigungen, App Check und echte TMDB-Abläufe lassen sich dort nur eingeschränkt testen; zusätzlicher Schalter in der App-Konfiguration.

## Konsequenzen
- Positiv: eine Konfiguration, ein Deploy-Ziel, keine Abweichungen zwischen Umgebungen.
- Negativ: Fehler bei Rules, Functions oder Migration treffen direkt echte Nutzer. Gemildert durch Tests im Emulator, Backups, Dry-Runs und den Erhalt der RTDB bis Phase 4.
- Debug-Builds schreiben in die echte Datenbank; manuelle Tests nur mit dem eigenen Test-Account.
