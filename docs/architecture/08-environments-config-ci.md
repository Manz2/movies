# 08 – Umgebung, Konfiguration & CI

> **Status:** geplant

## Umgebung
Es gibt **eine** Umgebung: das Firebase-Projekt `movies-1430c` (Prod). Auch Debug-Builds auf dem eigenen Gerät arbeiten gegen Prod. Begründung: Hobby-Projekt, ein zweites Projekt lohnt den Pflegeaufwand nicht ([ADR-0009](../adr/0009-nur-prod-umgebung.md)).

Die **Firebase Emulator Suite** (Auth, Firestore, RTDB, Functions) wird ausschließlich lokal für **automatisierte Tests** genutzt (Rules-Tests, Function-Tests, Integrationstests) – mit einem `demo-*`-Projekt, das keine Verbindung zu Prod hat. Sie ist keine Entwicklungsumgebung.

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
`core/config/app_config.dart` liest die Werte per `String.fromEnvironment`. Firebase-Optionen kommen aus `lib/firebase_options.dart` (generiert von `flutterfire configure`). Starten:

```powershell
flutter run --dart-define-from-file=env/app.json
```

Für Integrationstests setzt der Test selbst die Emulator-Anbindung (`useFirestoreEmulator`, `useAuthEmulator`); die App-Konfiguration kennt keinen Emulator-Schalter.

Der Firestore-Standort ist `europe-west3` (bzw. `eur3`) und **nach dem Anlegen nicht mehr änderbar**. Cloud Functions laufen in derselben Region.

## Code-Generierung
```powershell
dart run build_runner build -d
```
Generierte Dateien werden eingecheckt (siehe [Struktur](02-structure-and-layers.md#code-generierung)).

## CI (Codemagic)
| Workflow | Auslöser | Schritte |
|---|---|---|
| `checks` | jeder Push / PR | `flutter pub get` → `dart run build_runner build -d` (Prüfung auf Diff) → `flutter analyze` → `flutter test` → Functions: `npm ci`, `npm run lint`, `npm run build`, `npm test`, `npm run test:rules` |
| `ios-testflight` | manuell / Tag | `checks` muss grün sein; `env/app.json` aus der Codemagic-Env-Gruppe schreiben; `flutter build ipa --dart-define-from-file=env/app.json`; dSYM-Upload zu Crashlytics; Upload zu TestFlight |
| `integration` (Phase 4) | PR auf `main` | Emulator starten, `integration_test` ausführen |

Secrets (TMDB-Key, Signing) liegen nur in Codemagic-Env-Gruppen bzw. im Functions-Secret-Manager.

## Versionierung & Branches
- Version in `pubspec.yaml` (`x.y.z+build`), Build-Nummer setzt Codemagic.
- Refactoring-Branches: `refactor/phase-<n>-<kurzname>`, Merge nach `main`.
