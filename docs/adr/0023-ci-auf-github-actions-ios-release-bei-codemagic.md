# ADR-0023: Prüfungen in GitHub Actions, iOS-Release bei Codemagic

- **Status:** angenommen
- **Datum:** 2026-12-06

## Kontext
Alle Workflows liefen bei Codemagic auf `mac_mini_m2`, auch `checks` (Analyse, Tests, Functions) und der Integrationstest. Diese Schritte brauchen keinen Mac, belegen aber das knappe Kontingent an macOS-Minuten. Der iOS-Integrationstest ([ADR-0019](0019-integrationstests-gegen-emulator.md)) lief außerdem noch nie grün. Das Projekt ist ein Hobby-Projekt: die CI soll nichts kosten und schnell sein.

## Entscheidung
- Die Prüfungen laufen in **GitHub Actions** auf `ubuntu-latest`:
  - `ci.yml` (PR mit Ziel `main`, Push auf `main`): Job `flutter` (Codegen-Aktualität, `flutter analyze`, `flutter test`) und Job `functions` (Lint, Build, Tests, `test:rules`), parallel.
  - `integration.yml` (PR mit Ziel `main`, manuell): `integration_test` auf einem Android-Emulator (API 34, x86_64, KVM) gegen Auth- und Firestore-Emulator. Reine Doku-Änderungen lösen ihn nicht aus.
- **Codemagic** behält nur `ios-testflight` (Mac, Signing, App-Store-Connect-Anbindung). Dessen Prüfschritte bleiben als Sicherheitsnetz vor dem Release erhalten. Die Codemagic-Workflows `checks` und `integration` entfallen.
- Der Integrationstest läuft damit auf Android statt auf dem iOS-Simulator. Das ändert nur den Ausführungsort aus ADR-0019, nicht den Testaufbau.

## Betrachtete Alternativen
- **Alles bei Codemagic lassen** – verbraucht macOS-Minuten für Schritte ohne Mac-Bedarf.
- **iOS-Build auch in GitHub Actions** – macOS-Minuten zählen dort zehnfach, und Signing und TestFlight sind bei Codemagic bereits eingerichtet.
- **Integrationstest zusätzlich auf dem iOS-Simulator** – doppelter Aufwand für denselben Flow. Bei Bedarf als nächtlicher Lauf nachrüstbar.

## Konsequenzen
- Positiv: Schnellere und kostenlose Prüfungen für PRs, Codemagic-Minuten bleiben für Releases.
- Negativ / Risiken: Zwei CI-Systeme. Der Test deckt iOS-spezifisches Verhalten nicht mehr ab. Der Emulator-Lauf ist erst nach dem ersten grünen Lauf auf GitHub belegt.
- Folgearbeiten: Repository auf GitHub verfügbar machen, `ci.yml` und `integration.yml` erstmals grün laufen lassen und als erforderliche Status-Checks für `main` einrichten. Codemagic-Webhook für `checks` ist nicht mehr nötig. Android-Verteilung (Firebase App Distribution) und manueller Deploy-Workflow sind nicht Teil dieser Entscheidung.
