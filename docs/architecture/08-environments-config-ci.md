# 08 – Umgebungen, Konfiguration & CI

> **Status:** geplant

## Umgebungen
| Umgebung | Firebase-Projekt | Zweck |
|---|---|---|
| `local` | Firebase Emulator Suite (Auth, Firestore, RTDB, Functions) | Entwicklung, Tests, Migrations-Dry-Runs |
| `dev` | `movies-dev` | Testgeräte, Vorabversionen, Functions-Tests unter Realbedingungen |
| `prod` | `movies-1430c` | App-Store-Version |

`.firebaserc` definiert die Aliasse `dev` und `prod`. Deploys immer mit explizitem Alias: `firebase deploy --only functions -P dev`. **Entwicklung und Tests laufen nie gegen `prod`.**

## Konfiguration
Die App liest ihre Konfiguration ausschließlich aus `--dart-define-from-file`:

```
env/example.json   # eingecheckt, Vorlage ohne echte Werte
env/dev.json       # gitignored
env/prod.json      # gitignored
```
```json
{
  "APP_ENV": "dev",
  "TMDB_API_KEY": "<key>",
  "USE_FIREBASE_EMULATOR": "true"
}
```
`core/config/app_config.dart` liest die Werte per `String.fromEnvironment` und wählt die passenden `firebase_options_<env>.dart`. Starten:

```powershell
flutter run --dart-define-from-file=env/dev.json
```

Der Firestore-Standort ist `europe-west3` (bzw. `eur3`) und **nach dem Anlegen nicht mehr änderbar**. Cloud Functions laufen in derselben Region.

## Code-Generierung
```powershell
dart run build_runner build -d
```
Generierte Dateien werden eingecheckt (siehe [Struktur](02-structure-and-layers.md#code-generierung)).

## CI (Codemagic)
| Workflow | Auslöser | Schritte |
|---|---|---|
| `checks` | jeder Push / PR | `flutter pub get` → `dart run build_runner build -d` (Prüfung auf Diff) → `flutter analyze` → `flutter test` → Functions: `npm ci`, `npm run lint`, `npm run build`, `npm test` |
| `ios-testflight` | manuell / Tag | `checks` muss grün sein; `env/prod.json` aus der Codemagic-Env-Gruppe schreiben; `flutter build ipa --dart-define-from-file=env/prod.json`; dSYM-Upload zu Crashlytics; Upload zu TestFlight |
| `integration` (Phase 4) | PR auf `main` | Emulator starten, `integration_test` ausführen |

Secrets (TMDB-Key, Signing) liegen nur in Codemagic-Env-Gruppen bzw. im Functions-Secret-Manager.

## Versionierung & Branches
- Version in `pubspec.yaml` (`x.y.z+build`), Build-Nummer setzt Codemagic.
- Refactoring-Branches: `refactor/phase-<n>-<kurzname>`, Merge per PR nach `main`.
