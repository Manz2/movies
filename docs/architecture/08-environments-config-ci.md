# 08 – Umgebung, Konfiguration & CI

> **Status:** umgesetzt – Konfiguration, CI und Emulatortests für Firestore und RTDB sind eingerichtet. Firestore-Rules und -Indizes, `onUserDeleted` und `checkAvailability` sind in Prod deployt. Die erste Prod-Migration, der RTDB-Client-Schreibschutz und der anschließende Firestore-Abgleich sind abgeschlossen. Der Flutter-Integrationstest läuft lokal auf Android; die GitHub-Workflows `ci` und `integration` laufen auf GitHub, Status-Checks für `main` sind aktiv. [Refactoring-Plan](../refactoring-plan.md#phase-2--firestore--migration) Der iOS-Trailer-Player setzt Swift Package Manager voraus.

## iOS-Abhängigkeiten
Der Trailer-Player benötigt Flutter 3.50 und Swift Package Manager. Flutter aktiviert die Integration beim iOS-Build standardmäßig und kann für andere Plugins weiterhin CocoaPods verwenden. Der Codemagic-dSYM-Schritt sucht das Crashlytics-Werkzeug zuerst im SwiftPM-Checkout des Runner-Builds und verwendet bei einer CocoaPods-Installation das Werkzeug unter `ios/Pods`. [ADR-0021](../adr/0021-youtube-trailer-player.md)

## Umgebung
Es gibt **eine** Umgebung: das Firebase-Projekt `movies-1430c` (Prod). Auch Debug-Builds auf dem eigenen Gerät arbeiten gegen Prod. Begründung: Hobby-Projekt, ein zweites Projekt lohnt den Pflegeaufwand nicht ([ADR-0009](../adr/0009-nur-prod-umgebung.md)).

Die **Firebase Emulator Suite** (Auth, Firestore, RTDB, Functions) wird ausschließlich lokal für **automatisierte Tests** genutzt (Rules-Tests, Function-Tests, Integrationstests) – mit einem `demo-*`-Projekt, das keine Verbindung zu Prod hat. Sie ist keine Entwicklungsumgebung.

Die Ports stehen unter `emulators` in `firebase.json` (Auth 9099, Firestore 8080, RTDB 9000, Functions 5001). Lokal und in CI werden Firebase CLI 14, Node 22 (ab 22.13) und Java 21 verwendet. `firebase.json` bindet `firestore.rules` und `firestore.indexes.json` ein.

### Regeln für die Arbeit direkt auf Prod
| Risiko | Absicherung |
|---|---|
| Security Rules sperren Nutzer aus oder öffnen Daten | Rules nur nach grünen Rules-Tests im Emulator deployen; immer einzeln (`firebase deploy --only database` bzw. `--only firestore:rules`) |
| Datenmigration beschädigt Daten | Backup, Emulatorlauf mit dem Backup und Prod-Dry-Run vorab abstimmen. Die Migration liest die RTDB. Sie bleibt bis Phase 4 erhalten. |
| Fehlerhafte Cloud Function | Erst Tests im Emulator, dann einzeln deployen (`--only functions:<name>`); geplante Function nach dem Deploy einmal manuell auslösen und Logs prüfen |
| Testdaten vermischen sich mit echten Daten | Eigener Test-Account in Prod für manuelle Tests; Löschen eines Accounts nur mit einem Wegwerf-Account testen |
| Debug-Builds erzeugen Crash-Meldungen oder werden von App Check blockiert | Crashlytics-Sammlung in Debug-Builds aus; App-Check-Debug-Token für das eigene Gerät in der Konsole registrieren |

Firebase-Befehle laufen ohne Alias gegen das Default-Projekt aus `.firebaserc`. Deploys immer mit `--only …`, nie ein komplettes `firebase deploy`.

### Deploy der Firestore-Rules

Vor dem ersten Deploy nach ausdrücklicher Freigabe den aktiven Regelsatz in der Firebase-Konsole unter *Firestore Database → Regeln* auslesen. Den Unterschied zu `firestore.rules` zur Freigabe vorlegen. Den bestätigten Stand erst nach grünen Emulator-Tests separat deployen.

Stand 2026-12-06: Die Rules für `users/{uid}.settings` ohne Pflichtfelder `defaultSort` und `ascending` ([ADR-0020](../adr/0020-standardsortierung-pro-geraet.md)) sind in Prod deployt. Der vorherige Prod-Stand liegt lokal in `local-backups/firestore.rules.prod` (gitignored).

```powershell
firebase deploy --only firestore:rules --project movies-1430c
```

Firestore-Indizes separat mit `--only firestore:indexes` und ausdrücklich freigegeben deployen.

### RTDB-Migration

Die erste Prod-Migration ist abgeschlossen. Der [Abgleich nach Aktivierung des RTDB-Schreibschutzes](#rtdb-schreibschutz-beim-release) hat den Datenstand für das erste Release bestätigt. Die folgenden Schritte gelten, falls ein neuer Abgleich Abweichungen ergibt. Prod-Zugriffe und jeden Schreibdurchlauf separat freigeben lassen. Migrationsläufe seriell ausführen.

1. Nach Freigabe ein frisches RTDB-Backup lokal in `local-backups/` erstellen. Das Verzeichnis ist gitignored. Backup und Dry-Run-Bericht mit UIDs nur lokal aufbewahren.

   ```powershell
   New-Item -ItemType Directory -Force local-backups | Out-Null
   firebase database:get / --project movies-1430c --output local-backups/rtdb.json
   ```

2. Nach Abstimmung die RTDB- und Firestore-Emulatoren mit einem leeren Demo-Projekt starten und das Backup in die lokale RTDB einspielen. Der Importbefehl schreibt ausschließlich auf Loopback. Die Emulatoren nach dem Test beenden und keine Exporte mit echten Nutzerdaten erzeugen.

   ```powershell
   firebase emulators:start --only database,firestore --project demo-movies
   ```

   In einem zweiten Terminal:

   ```powershell
   $env:FIREBASE_DATABASE_EMULATOR_HOST = '127.0.0.1:9000'
   $env:FIRESTORE_EMULATOR_HOST = '127.0.0.1:8080'
   Invoke-RestMethod -Method Put -Uri 'http://127.0.0.1:9000/.json?ns=demo-movies' `
     -Headers @{ Authorization = 'Bearer owner' } -ContentType 'application/json' `
     -InFile (Resolve-Path 'local-backups/rtdb.json') | Out-Null
   npm --prefix functions run build
   npm --prefix functions run migrate:rtdb -- --project demo-movies --dry-run
   npm --prefix functions run migrate:rtdb -- --project demo-movies --apply
   ```

   Bericht prüfen und Stichproben mit dem Backup vergleichen. Der automatisierte Fixture-Test läuft mit `npm --prefix functions run test:rules`.

3. Nach Freigabe in einem frischen Terminal ohne Emulator-Variablen mit Application Default Credentials für Prod den Dry-Run ausführen. Er liest RTDB und Firestore und meldet pro Nutzer Zielzahlen, Duplikate und ungültige Datensätze sowie geplante Upserts und Löschungen. Bericht und Auffälligkeiten abstimmen.

   ```powershell
   npm --prefix functions run migrate:rtdb -- --project movies-1430c --dry-run
   ```

4. Nach ausdrücklicher Freigabe mit `npm --prefix functions run migrate:rtdb -- --project movies-1430c --apply` migrieren und Stichproben in Firestore prüfen. Mapping und Verhalten bei Wiederholung stehen im [Datenmodell](03-data-model.md#migration-aus-der-realtime-database).

#### RTDB-Schreibschutz beim Release

Der Schreibschutz ist in Prod seit 2026-12-05 um 13:33 Uhr (Europe/Berlin) aktiv. Der geprüfte Regelsatz aus [database.rules.json](../../database.rules.json) lässt angemeldete Nutzer ihre eigenen RTDB-Daten weiterhin lesen und sperrt das Anlegen, Ändern und Löschen durch die Alt-App. Ein erneuter Deploy erfordert eine ausdrückliche Freigabe.

```powershell
firebase deploy --only database --project movies-1430c
```

Der vollständige Prod-Abgleich am 2026-12-05 um 13:35 Uhr (Europe/Berlin) bestätigte 929 übereinstimmende Zieldokumente mit den zugehörigen Migrationsmarkern. Damit ist die Migrationsprüfung für diesen Datenstand abgeschlossen. Ergibt ein neuer Abgleich Abweichungen, ein frisches Backup erstellen und die Schritte unter [RTDB-Migration](#rtdb-migration) durchlaufen. Privilegierte Zugriffe über das Admin SDK, etwa für Account-Löschungen, bleiben möglich.

## Konfiguration
Die App liest ihre Konfiguration aus `--dart-define-from-file`:

```
env/example.json   # eingecheckt, Vorlage ohne echte Werte
env/app.json       # gitignored, echte Werte
```
```json
{
  "TMDB_API_KEY": "<key>",
  "APP_CHECK_DEBUG_TOKEN": ""
}
```

| Variable | Pflicht | Bedeutung |
|---|---|---|
| `TMDB_API_KEY` | ja | TMDB-API-Key ([ADR-0005](../adr/0005-tmdb-key-im-client.md)) |
| `APP_CHECK_DEBUG_TOKEN` | nein | fester App-Check-Debug-Token für Debug-Builds; leer → das SDK erzeugt pro Installation einen Token und gibt ihn im Log aus |
[`core/config/app_config.dart`](../../lib/core/config/app_config.dart) liest die Werte per `String.fromEnvironment`; Debug-Builds brechen ohne `TMDB_API_KEY` mit einem Assert ab. Firebase-Optionen kommen aus `lib/firebase_options.dart` (generiert von `flutterfire configure`). Starten:

```powershell
flutter run --dart-define-from-file=env/app.json
```

In VS Code übergibt `dart.flutterRunAdditionalArgs` in [`.vscode/settings.json`](../../.vscode/settings.json) die Datei bei jedem Start (Run-Button, CodeLens, F5). [`.vscode/launch.json`](../../.vscode/launch.json) bietet zusätzlich Profile- und Release-Start.

### App Check in Debug-Builds
Debug-Builds nutzen den App-Check-Debug-Provider, Release-Builds Play Integrity (Android) bzw. App Attest (iOS); beide sind in der Konsole registriert. App Attest braucht das Entitlement in `ios/Runner/Runner.entitlements` und die Fähigkeit *App Attest* an der App-ID `com.movies2.ios` im Apple-Developer-Portal, sonst enthält das Provisioning-Profil von Codemagic die Berechtigung nicht und das Signieren schlägt fehl. Damit Debug-Builds gültige Tokens bekommen, muss der Debug-Token in der Konsole registriert sein (solange App Check nur überwacht, laufen Anfragen auch ohne):
1. [Firebase-Konsole](https://console.firebase.google.com/project/movies-1430c/appcheck/apps) → *App Check* → Tab *Apps*.
2. Mit der Maus über die Zeile der App (iOS `com.movies2.ios` bzw. Android `com.movies2.android`) fahren; ganz rechts erscheint das Drei-Punkte-Menü → *Debug-Tokens verwalten* → *Debug-Token hinzufügen*.
3. Entweder *Generieren* und den Wert als `APP_CHECK_DEBUG_TOKEN` in `env/app.json` eintragen (gilt für alle Geräte/Simulatoren), oder den Token eintragen, den die App beim ersten Start ins Log schreibt („Firebase App Check debug token: …“).

Der Token ist ein Geheimnis: nur in `env/app.json`, nie im Repo; nach Ende der Entwicklung in der Konsole widerrufen.

Für Integrationstests setzt der Test selbst die Emulator-Anbindung (`useFirestoreEmulator`, `useAuthEmulator`); die App-Konfiguration kennt keinen Emulator-Schalter.

Die Firestore-Datenbank `(default)` liegt in `europe-west3` (Native-Modus, angelegt am 2025-05-13); der Standort ist **nicht mehr änderbar**. Cloud Functions laufen in derselben Region.

### Cloud Functions
Die Function liest `TMDB_API_KEY` aus `functions/.env` (gitignored, wird beim Deploy mit übertragen):
```
TMDB_API_KEY=<key>
AI_MODEL=<Gemini-Modell-ID>
```
`AI_MODEL` ist die Modell-ID der KI-Suche ([11](11-ai-search.md)); sie hat keinen Standardwert, ohne sie antwortet `aiSearch` mit `internal`. Optional `AI_LOCATION` (Vertex-AI-Region, Standard `europe-west3`); das Modell muss dort verfügbar sein. In Prod gesetzt: `AI_MODEL=gemini-3.8-flash`, `AI_LOCATION=global`, `AI_THINKING_LEVEL=LOW` ([ADR-0026](../adr/0026-ki-modell-gemini-3-8-flash-in-region-global.md)). Das Tageslimit (Standard 30 je Nutzer) lässt sich über `AI_DAILY_LIMIT` für alle und über `AI_LIMIT_OVERRIDES` pro Nutzer anheben, zum Beispiel `AI_LIMIT_OVERRIDES=<uid>=500,<uid2>=100`. Ungültige Werte werden übergangen. Die UID gehört nur in die gitignorierte `functions/.env`, nie ins Repo (es ist öffentlich); jede Änderung braucht einen Deploy von `aiSearch`. Optional `AI_THINKING_LEVEL` (`MINIMAL`, `LOW`, `MEDIUM`, `HIGH`): Gemini 3 denkt standardmäßig lange; ohne Begrenzung antwortete `gemini-3.5-flash` am 2026-12-06 teils erst nach über 30 Sekunden. Nicht jedes Modell kennt jede Stufe (`gemini-3.8-flash` lehnt `MINIMAL` ab). Die Function braucht keinen API-Key: Sie ruft Vertex AI mit ihrem Dienstkonto auf. Voraussetzung vor dem ersten Deploy: die Vertex AI API (`aiplatform.googleapis.com`) im Projekt aktivieren und dem Laufzeit-Dienstkonto der Functions die Rolle `roles/aiplatform.user` (Vertex AI User) geben.
Befehle (Node 22):
```powershell
npm --prefix functions ci
```
```powershell
npm --prefix functions run lint; npm --prefix functions run build; npm --prefix functions test
```
`firebase-admin`, `firebase-functions` und die Werkzeuge stehen in [ADR-0010](../adr/0010-functions-toolchain.md). Der Build kompiliert das Migrationsscript nach `functions/lib/migration`.

### Deploy der Functions
Nur auf ausdrückliche Anweisung. `onUserDeleted` wird separat mit `firebase deploy --only functions:onUserDeleted --project movies-1430c` bereitgestellt. Für `checkAvailability` wechselt der erste Deploy nach Phase 1 die Region von `us-central1` nach `europe-west3`. Firebase legt eine neue Function an und die alte läuft zunächst weiter. Solange beide existieren, wird jede Benachrichtigung doppelt verschickt. Daher außerhalb des Scheduler-Zeitpunkts 09:00 Europe/Berlin deployen und die alte nach Prüfung löschen.

1. Auf dem Stand mit den Änderungen prüfen, dass `functions/.env` vorhanden ist (in frischen Checkouts und Worktrees fehlt sie), dann `npm ci`, `lint`, `build`, `test` ausführen.
2. Deployen. Fragt die CLI, ob die nicht mehr im Quellcode vorhandene Function in `us-central1` gelöscht werden soll, mit **Nein** antworten (erst die neue prüfen):
   ```powershell
   firebase deploy --only functions:checkAvailability --project movies-1430c
   ```
3. Prüfen, dass beide Regionen gelistet sind:
   ```powershell
   firebase functions:list --project movies-1430c
   ```
4. Alte Function (samt Scheduler-Job) löschen:
   ```powershell
   firebase functions:delete checkAvailability --region us-central1 --project movies-1430c
   ```
5. In der Google-Cloud-Konsole unter *Cloud Scheduler* den Job der Region `europe-west3` einmal manuell ausführen. **Das verschickt echte Benachrichtigungen** an alle Nutzer mit verfügbaren Titeln.
6. Logs prüfen:
   ```powershell
   firebase functions:log --only checkAvailability --project movies-1430c
   ```

Rückweg: den vorherigen Commit auschecken, dort `npm --prefix functions ci`, deployen und die Function in `europe-west3` löschen.

## Statische Analyse
`flutter analyze` muss ohne Issues durchlaufen (auch Infos lassen den Lauf scheitern). Grundlage ist `flutter_lints`, verschärft durch `strict-casts`, `strict-inference`, `strict-raw-types` und zusätzliche Regeln (u. a. `avoid_dynamic_calls`, `unawaited_futures`, `discarded_futures`, `avoid_catches_without_on_clauses`, `prefer_single_quotes`, `directives_ordering`). Ausgeschlossen ist generierter Code. `riverpod_lint` ist als Analyzer-Plugin unter `plugins:` in `analysis_options.yaml` eingebunden; `custom_lint` wird nicht benötigt.

## Code-Generierung
```powershell
dart run build_runner build
```
(`-d`/`--delete-conflicting-outputs` ist in aktuellen `build_runner`-Versionen entfallen.) Generierte Dateien werden eingecheckt (siehe [Struktur](02-structure-and-layers.md#code-generierung)); `ci.yml` (Job `flutter`) führt `build_runner` aus und bricht ab, wenn sich unter `lib/` danach etwas ändert.

### Zeilenenden
[`.gitattributes`](../../.gitattributes) legt LF für alle Textdateien fest (Ausnahme: `*.bat`/`*.cmd`), unabhängig von `core.autocrlf`. Ohne diese Regel bekommen Windows-Checkouts CRLF, während `build_runner` und Flutter generierte Dateien mit LF schreiben – sie erschienen dann nach jedem Codegen-Lauf als geändert. Ein Checkout von vor dieser Regel einmalig neu auschecken (verwirft nur Zeilenenden, keine Inhalte; vorher eigene Änderungen committen):

```powershell
git rm -r --cached -q .; git reset --hard
```

## CI (GitHub Actions)
Prüfungen und Integrationstest laufen auf Linux-Runnern ([ADR-0023](../adr/0023-ci-auf-github-actions-ios-release-bei-codemagic.md)). Die Workflows liegen in [`.github/workflows/`](../../.github/workflows/).

| Workflow | Auslöser | Jobs und Schritte |
|---|---|---|
| [`ci.yml`](../../.github/workflows/ci.yml) | Push auf `main`, PR mit Ziel `main` | Job `flutter`: `flutter pub get` → `dart run build_runner build` → Abbruch, falls `git status -- lib` Änderungen zeigt → `flutter analyze` → `flutter test`.<br>Job `functions` (parallel): `npm ci` → `lint` → `build` → `test` → `test:rules` |
| [`integration.yml`](../../.github/workflows/integration.yml) | PR mit Ziel `main` (nicht bei reinen Änderungen unter `docs/` oder an `*.md`), manuell | Android-Emulator (API 34, x86_64, KVM) → `firebase emulators:exec --only auth,firestore --project demo-movies "flutter test integration_test"`; kein TMDB-Key nötig ([ADR-0019](../adr/0019-integrationstests-gegen-emulator.md)) |

Gemeinsame Regeln:
- Rechte `contents: read`, keine Secrets. `concurrency` bricht veraltete Läufe desselben Branches ab.
- Gecacht werden Flutter-SDK und pub (`subosito/flutter-action`), npm (`setup-node`), Gradle (`setup-java`), die Firebase-Emulator-Downloads (`~/.cache/firebase/emulators`, Schlüssel aus `firebase.json`) und der AVD-Snapshot des Emulators (Schlüssel `avd-api34-x86_64-v1`; bei geänderter API-Stufe die Version im Schlüssel erhöhen).
- Die Schritte entsprechen den [Befehlen](../../CLAUDE.md#befehle); lokal laufen sie unverändert.
- Der Prüfschritt für generierte Dateien ist derselbe wie bei Codemagic (`ios-testflight`).

Einrichtung auf GitHub (einmalig):
1. Repository nach GitHub pushen; Actions sind standardmäßig aktiv. Private Repositories haben ein monatliches Minutenkontingent, öffentliche nicht.
2. Beide Workflows einmal grün laufen lassen (`integration.yml` auch manuell über *Run workflow* möglich).
3. Unter *Settings → Rules* für `main` die Status-Checks `Flutter (Codegen, Analyse, Tests)` und `Functions (Lint, Build, Tests, Rules)` verlangen. `Android-Emulator` nur dann, wenn `paths-ignore` aus `integration.yml` entfernt wird, sonst bleibt ein reiner Doku-PR auf „ausstehend“.

## CI (Codemagic)
Definiert in [`codemagic.yaml`](../../codemagic.yaml); enthält nur noch den iOS-Release. Schritt-für-Schritt-Anleitung für Releases und Hotfixes: [Release](../release.md).

| Workflow | Auslöser | Schritte |
|---|---|---|
| `ios-testflight` | manuell | dieselben Prüfschritte wie `ci.yml` (Sicherheitsnetz vor dem Release) → `env/app.json` aus `TMDB_API_KEY` schreiben → letzte TestFlight-Build-Nummer abfragen → `flutter build ipa --build-number=<letzte + 1> --dart-define-from-file=env/app.json` → dSYMs mit Firebase Crashlytics `upload-symbols` hochladen → Upload zu TestFlight |

Die früheren Codemagic-Workflows `checks` und `integration` wurden am 2026-12-06 durch `ci.yml` und `integration.yml` ersetzt.

### Release-Sperre für `main` (aufgehoben)
Bis zum Ende von Phase 3 brach `ios-testflight` auf `main` ab ([ADR-0011](../adr/0011-neue-app-ersetzt-alt-app-ab-phase-1.md)). Die Sperre ist am 2026-12-05 auf Wunsch des Nutzers entfernt worden, damit die neue App auf einem iOS-Gerät getestet werden kann. Der Workflow läuft seitdem auch von `main` und lädt nach TestFlight hoch; die App-Store-Freigabe bleibt ein manueller Schritt in App Store Connect.

Notfall-Hotfix der App-Store-Version: Branch vom Tag `legacy-1.2.0` anlegen (`git switch -c hotfix/<name> legacy-1.2.0`), Fix committen, `ios-testflight` für diesen Branch starten. Der Stand dort enthält noch die Codemagic-Konfiguration von Phase 0.5.

### dSYM-Upload
Release-Builds erzeugen dSYMs (`DEBUG_INFORMATION_FORMAT = dwarf-with-dsym`). `ios-testflight` lädt sie nach `flutter build ipa` aus `build/ios/archive/Runner.xcarchive/dSYMs` mit dem Skript `upload-symbols` aus dem CocoaPod `FirebaseCrashlytics` hoch (Konfiguration aus `ios/Runner/GoogleService-Info.plist`, kein zusätzliches Secret). Geprüft wird das beim ersten Release der neuen App mit einem Test-Crash.

### Einstellungen in der Codemagic-Oberfläche
| Was | Wert |
|---|---|
| Env-Gruppe `movies` | `TMDB_API_KEY` (als *secret*). `SECRETS_B64` wird nicht mehr gebraucht |
| Integration | App-Store-Connect-Key `Codemagic_01` |

Secrets (TMDB-Key, Signing) liegen nur in Codemagic-Env-Gruppen bzw. im Functions-Secret-Manager.

## Versionierung & Branches
- Versionsname (`x.y.z`) kommt aus `pubspec.yaml`. Die Build-Nummer setzt Codemagic beim iOS-Build auf „letzte TestFlight-Build-Nummer + 1“; der `+build`-Teil in `pubspec.yaml` wird dabei überschrieben.
- Refactoring-Branches: `refactor/phase-<n>-<kurzname>`, Merge nach `main`.
