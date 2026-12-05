# 08 – Umgebung, Konfiguration & CI

> **Status:** in Umsetzung – Konfiguration, Emulator und CI-Workflows stehen (Phase 0.5), Functions-Werkzeuge ebenfalls (Phase 1; Deploy in `europe-west3` steht aus); `build_runner`-Prüfung, dSYM-Upload und Integrationstests folgen.

## Umgebung
Es gibt **eine** Umgebung: das Firebase-Projekt `movies-1430c` (Prod). Auch Debug-Builds auf dem eigenen Gerät arbeiten gegen Prod. Begründung: Hobby-Projekt, ein zweites Projekt lohnt den Pflegeaufwand nicht ([ADR-0009](../adr/0009-nur-prod-umgebung.md)).

Die **Firebase Emulator Suite** (Auth, Firestore, RTDB, Functions) wird ausschließlich lokal für **automatisierte Tests** genutzt (Rules-Tests, Function-Tests, Integrationstests) – mit einem `demo-*`-Projekt, das keine Verbindung zu Prod hat. Sie ist keine Entwicklungsumgebung.

Die Ports stehen unter `emulators` in `firebase.json` (Auth 9099, Firestore 8080, RTDB 9000, Functions 5001). Voraussetzungen: Firebase CLI 14 und Java (lokal und in CI Java 21). Firestore-Rules und -Indizes kommen erst mit Phase 2 in `firebase.json`.

### Regeln für die Arbeit direkt auf Prod
| Risiko | Absicherung |
|---|---|
| Security Rules sperren Nutzer aus oder öffnen Daten | Rules nur nach grünen Rules-Tests im Emulator deployen; immer einzeln (`firebase deploy --only database` bzw. `--only firestore:rules`) |
| Datenmigration beschädigt Daten | Vorher Backup (`firebase database:get / > backup.json`), Testlauf mit dem Backup im Emulator, `--dry-run` gegen Prod; die RTDB wird von der Migration nur gelesen und bleibt bis Phase 4 erhalten |
| Fehlerhafte Cloud Function | Erst Tests im Emulator, dann einzeln deployen (`--only functions:<name>`); geplante Function nach dem Deploy einmal manuell auslösen und Logs prüfen |
| Testdaten vermischen sich mit echten Daten | Eigener Test-Account in Prod für manuelle Tests; Löschen eines Accounts nur mit einem Wegwerf-Account testen |
| Debug-Builds erzeugen Crash-Meldungen oder werden von App Check blockiert | Crashlytics-Sammlung in Debug-Builds aus; App-Check-Debug-Token für das eigene Gerät in der Konsole registrieren |

Firebase-Befehle laufen ohne Alias gegen das Default-Projekt aus `.firebaserc`. Deploys immer mit `--only …`, nie ein komplettes `firebase deploy`.

## Konfiguration
Die App liest ihre Konfiguration aus `--dart-define-from-file`:

```
env/example.json   # eingecheckt, Vorlage ohne echte Werte
env/app.json       # gitignored, echte Werte
```
```json
{
  "TMDB_API_KEY": "<key>"
}
```
[`core/config/app_config.dart`](../../lib/core/config/app_config.dart) liest die Werte per `String.fromEnvironment`; Debug-Builds brechen ohne `TMDB_API_KEY` mit einem Assert ab. Firebase-Optionen kommen aus `lib/firebase_options.dart` (generiert von `flutterfire configure`). Starten:

```powershell
flutter run --dart-define-from-file=env/app.json
```

Für Integrationstests setzt der Test selbst die Emulator-Anbindung (`useFirestoreEmulator`, `useAuthEmulator`); die App-Konfiguration kennt keinen Emulator-Schalter.

Die Firestore-Datenbank `(default)` liegt in `europe-west3` (Native-Modus, angelegt am 2025-05-13); der Standort ist **nicht mehr änderbar**. Cloud Functions laufen in derselben Region.

### Cloud Functions
Die Function liest `TMDB_API_KEY` aus `functions/.env` (gitignored, wird beim Deploy mit übertragen):
```
TMDB_API_KEY=<key>
```
Befehle (Node 22):
```powershell
npm --prefix functions ci
```
```powershell
npm --prefix functions run lint; npm --prefix functions run build; npm --prefix functions test
```
`firebase-admin`, `firebase-functions` und die Werkzeuge: siehe [ADR-0010](../adr/0010-functions-toolchain.md).

### Deploy der Functions
Nur auf ausdrückliche Anweisung. Der erste Deploy nach Phase 1 wechselt die Region von `us-central1` nach `europe-west3`: Firebase legt dabei eine **neue** Function an, die alte läuft weiter. Solange beide existieren, wird jede Benachrichtigung doppelt verschickt – deshalb nicht kurz vor 09:00 Europe/Berlin deployen und die alte direkt danach löschen.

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
`flutter analyze` muss ohne Issues durchlaufen (auch Infos lassen den Lauf scheitern). `riverpod_lint` ist als Analyzer-Plugin unter `plugins:` in `analysis_options.yaml` eingebunden; `custom_lint` wird nicht benötigt.

## Code-Generierung
```powershell
dart run build_runner build -d
```
Generierte Dateien werden eingecheckt (siehe [Struktur](02-structure-and-layers.md#code-generierung)).

## CI (Codemagic)
Definiert in [`codemagic.yaml`](../../codemagic.yaml).

| Workflow | Auslöser | Schritte |
|---|---|---|
| `checks` | Push auf `main`, PR mit Ziel `main` | `flutter pub get` → `flutter analyze` → `flutter test` → Functions: `npm ci`, `lint`, `build`, `test`, `test:rules` |
| `ios-testflight` | manuell | dieselben Prüfschritte → `env/app.json` aus `TMDB_API_KEY` schreiben → letzte TestFlight-Build-Nummer abfragen → `flutter build ipa --build-number=<letzte + 1> --dart-define-from-file=env/app.json` → Upload zu TestFlight |
| `integration` (Phase 4) | PR auf `main` | Emulator starten, `integration_test` ausführen |

Noch offen: Prüfung auf `build_runner`-Diff in `checks` (Phase 1) und dSYM-Upload zu Crashlytics (Phase 1).

### Einstellungen in der Codemagic-Oberfläche
| Was | Wert |
|---|---|
| Env-Gruppe `movies` | `TMDB_API_KEY` (als *secret*). `SECRETS_B64` wird nicht mehr gebraucht |
| Integration | App-Store-Connect-Key `Codemagic API Key BuyNow` (unverändert) |
| Repository-Webhook | nötig, damit `checks` bei Push auf `main` und bei PRs startet |

Secrets (TMDB-Key, Signing) liegen nur in Codemagic-Env-Gruppen bzw. im Functions-Secret-Manager.

## Versionierung & Branches
- Versionsname (`x.y.z`) kommt aus `pubspec.yaml`. Die Build-Nummer setzt Codemagic beim iOS-Build auf „letzte TestFlight-Build-Nummer + 1“; der `+build`-Teil in `pubspec.yaml` wird dabei überschrieben.
- Refactoring-Branches: `refactor/phase-<n>-<kurzname>`, Merge nach `main`.
