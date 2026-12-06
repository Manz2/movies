# Release (CI/CD-Anleitung)

> **Status:** in Umsetzung – Prüfungen laufen in GitHub Actions, der iOS-Release über Codemagic steht; bis zum Ende von Phase 3 **keine Releases von `main`** ([ADR-0011](adr/0011-neue-app-ersetzt-alt-app-ab-phase-1.md)). Android wird noch nicht veröffentlicht.

Schritt-für-Schritt-Anleitung für Releases. Die technische Beschreibung der Workflows steht in [Umgebung, Konfiguration & CI](architecture/08-environments-config-ci.md#ci-github-actions).

## Überblick

```mermaid
flowchart LR
  dev[Branch / PR] --> checks[GitHub Actions: ci + integration<br/>codegen · analyze · test · functions · Emulator]
  checks --> main[main]
  main -. manuell .-> tf[Codemagic: ios-testflight]
  tf --> asc[App Store Connect<br/>TestFlight]
  tf --> crash[Crashlytics<br/>dSYMs]
  asc --> store[App Store<br/>manuell freigeben]
```

| Workflow | Start | Ergebnis |
|---|---|---|
| `ci` (GitHub Actions) | automatisch bei Push auf `main` und PRs mit Ziel `main` | Prüft generierten Code, Analyse, Tests, Functions |
| `integration` (GitHub Actions) | automatisch bei PRs mit Ziel `main`, manuell möglich | Integrationstest auf Android-Emulator gegen Auth und Firestore |
| `ios-testflight` | manuell in Codemagic (Branch wählen) | IPA in TestFlight, dSYMs in Crashlytics |

## Einmalige Voraussetzungen
| Wo | Was | Stand |
|---|---|---|
| Apple-Developer-Portal | App-ID `com.movies2.ios` → *Capabilities*: **App Attest** und **Push Notifications** aktiviert. Ohne App Attest enthält das Provisioning-Profil das Entitlement aus `ios/Runner/Runner.entitlements` nicht, und das Signieren schlägt fehl. | App Attest: offen |
| Codemagic | Env-Gruppe `movies` mit `TMDB_API_KEY` (*secret*); Integration `Codemagic_01` (App Store Connect) | offen: erster Lauf nach dem Push |
| GitHub | Workflows `ci` und `integration` einmal grün laufen lassen; Status-Checks für `main` verlangen ([Einrichtung](architecture/08-environments-config-ci.md#ci-github-actions)) | offen |
| Firebase-Konsole | Crashlytics für iOS aktiviert | offen |
| Firebase-Konsole | App Check: iOS mit **App Attest**, Android mit **Play Integrity** registriert; im Tab *APIs* nichts erzwungen, solange Versionen ohne App Check im Umlauf sind | registriert |

## Regulärer iOS-Release
1. **Voraussetzungen prüfen:** Phase 3 abgeschlossen (gilt bis zum ersten Release der neuen App), `ci` auf `main` grün.
2. **Version anheben:** `version:` in `pubspec.yaml` (`x.y.z`); die Build-Nummer (`+n`) setzt Codemagic selbst auf „letzte TestFlight-Build-Nummer + 1“. Änderung per PR nach `main`.
3. **Build starten:** Codemagic → App `movies` → *Start new build* → Workflow `ios-testflight`, Branch `main`.
   - Der Workflow prüft Codegen, Analyse und Tests erneut, schreibt `env/app.json` aus `TMDB_API_KEY`, baut die IPA, lädt die dSYMs zu Crashlytics hoch und reicht den Build bei TestFlight ein.
4. **TestFlight testen** (eigener Test-Account, [ADR-0009](adr/0009-nur-prod-umgebung.md)): Start, Login, Bibliothek, Suche, Detailseite, Push.
5. **Freigeben:** App Store Connect → Version anlegen → Build auswählen → zur Prüfung einreichen.
6. **Nachkontrolle:** Crashlytics (neue Abstürze, Stacktraces symbolisiert), App-Check-Metriken (Anteil verifizierter Anfragen).

## Erstes Release der neuen App (Ende Phase 3)
Zusätzlich zum regulären Ablauf, in dieser Reihenfolge:
1. **Migrationsstand übernehmen.** Der RTDB-Client-Schreibschutz ist seit 2026-12-05 aktiv. Der anschließende vollständige Abgleich bestätigte 929 Zieldokumente samt Migrationsmarkern. Für diesen Stand ist der Migrationsschritt erledigt. Falls ein neuer Abgleich Abweichungen ergibt, das [Migrations-Runbook](architecture/08-environments-config-ci.md#rtdb-migration) mit separater Freigabe für Prod-Zugriffe anwenden.
2. **Release-Sperre:** ist entfernt (2026-12-05); `ios-testflight` läuft auch von `main`.
3. **Test-Crash:** aus dem TestFlight-Build einen Test-Absturz auslösen und prüfen, dass er symbolisiert in Crashlytics erscheint.
4. Nach der Freigabe die App-Check-Metriken beobachten; Erzwingen erst, wenn nur noch Versionen mit App Check im Umlauf sind (Phase 4).

## Notfall-Hotfix der App-Store-Version (bis Ende Phase 3)
Die App-Store-Version ist der Stand vom Tag `legacy-1.2.0`.
1. Branch vom Tag anlegen:
   ```powershell
   git switch -c hotfix/<name> legacy-1.2.0
   ```
2. Fix committen, Version in `pubspec.yaml` anheben (z. B. `1.2.1`), Branch pushen.
3. Codemagic → `ios-testflight` mit Branch `hotfix/<name>` starten (der Branch enthält die Codemagic-Konfiguration von Phase 0.5, ohne Release-Sperre und ohne dSYM-Upload).
4. Den Fix bei Bedarf nach `main` übertragen, nur falls er auch für die neue App gilt.

## Android
Noch kein Release-Weg: Das Release-Signing nutzt den Debug-Key (`android/app/build.gradle`), siehe offene Fragen im [Refactoring-Plan](refactoring-plan.md#offene-fragen).
