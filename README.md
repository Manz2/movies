# movies

Flutter-App (iOS, perspektivisch Android) zum Verwalten gesehener Filme und Serien mit privaten Bewertungen, Watchlists und Benachrichtigungen, sobald ein Titel im Streaming verfügbar ist. Backend ist Firebase.

## Voraussetzungen
- Flutter (stable, Dart ≥ 3.14)
- Für Functions und Tests mit Emulatoren: Node 22, Firebase CLI 14, Java 21
- Ein TMDB-API-Key

## Setup
`env/example.json` nach `env/app.json` kopieren und den TMDB-Key eintragen. Die Datei ist gitignored.

```powershell
Copy-Item env/example.json env/app.json
```
```powershell
flutter pub get
```
```powershell
flutter run --dart-define-from-file=env/app.json
```

**Achtung:** Es gibt nur eine Umgebung. Auch Debug-Builds arbeiten gegen Prod (`movies-1430c`); manuell nur mit einem Test-Account testen.

Weitere Variablen und App Check: [Umgebung, Konfiguration & CI](docs/architecture/08-environments-config-ci.md).

## Entwickeln und Prüfen
```powershell
dart run build_runner build
```
```powershell
flutter analyze
```
```powershell
flutter test
```
```powershell
npm --prefix functions ci
```
```powershell
npm --prefix functions run lint; npm --prefix functions run build; npm --prefix functions test
```
```powershell
npm --prefix functions run test:rules
```

Integrationstest (braucht einen laufenden Android-Emulator oder iOS-Simulator; dessen ID aus `flutter devices` statt `emulator-5554` einsetzen). Der Test deinstalliert die App danach vom Gerät:

```powershell
firebase emulators:exec --only auth,firestore --project demo-movies "flutter test integration_test -d emulator-5554"
```

## Release
Prüfungen und Integrationstest laufen in GitHub Actions, iOS geht über Codemagic nach TestFlight: [Release-Anleitung](docs/release.md). Android wird noch nicht veröffentlicht.

## Dokumentation
- [Architektur](docs/architecture/README.md)
- [Entscheidungen (ADRs)](docs/adr/README.md)
- [Refactoring-Plan](docs/refactoring-plan.md)
- [Arbeitsregeln](CLAUDE.md)

## Datenquellen und Lizenz
- Film- und Seriendaten sowie Bilder stammen von [TMDB](https://www.themoviedb.org/). This product uses the TMDB API but is not endorsed or certified by TMDB.
- Streaming-Verfügbarkeit: [JustWatch](https://www.justwatch.com/) über TMDB. Die Quelle wird überall genannt, wo diese Daten erscheinen.
- Oscar-Daten: siehe [Lizenzhinweis](assets/data/LICENSE_OSCAR_DATA).
- Die App wird nicht monetarisiert. Dafür wäre eine kommerzielle TMDB-Lizenz nötig. Weitere Regeln: [TMDB-Nutzungsbedingungen](docs/architecture/05-external-services.md#tmdb-nutzungsbedingungen).
