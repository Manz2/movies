# CLAUDE.md – movies

Flutter-App (iOS, perspektivisch Android) zum Verwalten gesehener Filme/Serien mit privaten Bewertungen, Watchlists und Verfügbarkeits-Benachrichtigungen. Daten von TMDB (Streaming-Verfügbarkeit: JustWatch via TMDB), Backend Firebase.

## Einstieg
**Vor jeder Arbeit lesen:** [`docs/architecture/`](docs/architecture/README.md) (verbindlich für neuen Code) und [`docs/adr/`](docs/adr/README.md) (Begründungen der Kernentscheidungen).

Neuer Code entsteht nur nach der Zielstruktur (`lib/app`, `lib/core`, `lib/features`, `lib/shared`). Die Alt-App ist gelöscht; zum Nachschlagen dient der Tag `legacy-1.2.0`. [`docs/refactoring-plan.md`](docs/refactoring-plan.md) ist Archiv des Neuaufbaus. Fortgeschrieben wird nur, was dort noch aussteht (RTDB-Abschaltung, Crashlytics-Symbolisierung). Release-Ablauf und Hotfix: [`docs/release.md`](docs/release.md).

## Arbeitsweise
- Commits und Pushes auf `main` nur nach Aufforderung.
- Neue Entscheidungen und Abweichungen von der Architektur als ADR festhalten (Vorlage `docs/adr/template.md`, Index ergänzen). Bestehende ADRs nicht umschreiben, sondern per neuem ADR ablösen. Auch neue Abhängigkeiten, Abweichungen von Schichtregeln und Datenmodelländerungen brauchen ein ADR.
- **Code und Doku gemeinsam ändern, im selben Commit/PR.** Betrifft die Änderung Struktur, Datenmodell, Datenfluss, externe Dienste, Sicherheit, Fehlerbehandlung, Umgebung/CI oder Tests, das passende Dokument in `docs/architecture/` anpassen. Neue Befehle, Umgebungsvariablen oder Setup-Schritte kommen in `08-environments-config-ci.md` und hierher.
- Der **Status** oben in einem Architekturdokument ist ein kurzer Satz (`geplant` / `in Umsetzung` / `umgesetzt`, Stand, offene Punkte), kein Änderungsprotokoll. Verlauf gehört in Git und ADRs.
- Doku ist Markdown, Deutsch, Code-Bezeichner Englisch, Diagramme als Mermaid, Links relativ.

## Architekturregeln (Kurzfassung)
Details: [`docs/architecture/02-structure-and-layers.md`](docs/architecture/02-structure-and-layers.md).
- Feature-first: `lib/features/<feature>/{domain,data,application,presentation}`; Infrastruktur in `lib/core`, wiederverwendbare Widgets in `lib/shared`.
- `domain` kennt weder Flutter noch Firebase noch Dio. DTOs verlassen `data/` nie; Repositories liefern Domain-Modelle oder `Failure`.
- **Kein `BuildContext` unterhalb der Presentation.** Snackbars, Dialoge, Navigation nur in Widgets.
- State und DI ausschließlich über Riverpod-Provider (`@riverpod`); keine Singletons/Statics für Dienste.
- Alle nutzerbezogenen Provider hängen von `currentUidProvider` ab (Mandantentrennung).
- Modelle immutable (`freezed`); `MediaType`/`SortOption` als Enums, keine String-Vergleiche.
- Kein `catch (_) {}`: Fehler als `Failure` an die UI oder über `AppLogger` loggen.
- Nutzersichtbare Texte aus ARB-Dateien (`gen-l10n`), nicht hart kodiert.

## Daten & externe Dienste
- Firestore ist die einzige Datenquelle für Nutzerdaten (Offline-Cache, keine eigene lokale DB). Schema: [`03-data-model.md`](docs/architecture/03-data-model.md). Titel-Dokumente nutzen `MediaRef.key` (`movie_268`) als Doc-ID.
- **TMDB-Regeln** ([Details](docs/architecture/05-external-services.md#tmdb-nutzungsbedingungen)):
  - Gespeicherte TMDB-Daten tragen `tmdbFetchedAt` und dürfen nie älter als 6 Monate werden.
  - Nur den schlanken Auszug speichern, keine Beschreibungen, Cast, Trailer oder Provider.
  - TMDB-Attribution im „Über“-Bereich, **JustWatch-Attribution** überall, wo Provider-Daten angezeigt oder in Pushes genannt werden.
  - Keine Monetarisierung ohne kommerzielle TMDB-Lizenz.
- Pro Detailseite ein TMDB-Request (`append_to_response`); 429 immer mit Backoff behandeln.

## Umgebung & Sicherheit
Es gibt **nur Prod** (`movies-1430c`), keine Dev-Umgebung ([ADR-0009](docs/adr/0009-nur-prod-umgebung.md)). Der Emulator dient nur automatisierten Tests. Jede Änderung trifft echte Nutzer:
- Deploys sind Änderungen an Prod: nur auf ausdrückliche Anweisung, immer einzeln mit `--only …`, nie ein komplettes `firebase deploy`. Rules erst nach grünen Emulator-Tests; vor dem ersten Rules-Deploy die aktiven Prod-Rules auslesen und den Unterschied vorlegen ([Ablauf](docs/architecture/08-environments-config-ci.md#deploy-der-firestore-rules)).
- Skripte, die Daten ändern (z. B. Migration): Backup, Testlauf im Emulator, `--dry-run` gegen Prod ([Ablauf](docs/architecture/08-environments-config-ci.md#rtdb-migration)).
- Manuelle Tests nur mit dem eigenen Test-Account.
- Secrets (TMDB-Key) nur in `env/*.json` und `functions/.env` (gitignored) bzw. CI-/Functions-Secrets. Nie committen.
- Security Rules ändern nur mit passenden Rules-Tests.

## Befehle
Konfiguration: `env/example.json` nach `env/app.json` kopieren, TMDB-Key eintragen (optional `APP_CHECK_DEBUG_TOKEN`). iOS-Builds brauchen Flutter ab 3.50 mit Swift Package Manager ([Details](docs/architecture/08-environments-config-ci.md#ios-abhängigkeiten)). Generierte Dateien (`*.g.dart`, `*.freezed.dart`, `lib/l10n/app_localizations*.dart`) werden eingecheckt, CI prüft, dass sie aktuell sind.

```powershell
flutter run --dart-define-from-file=env/app.json
```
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
npm --prefix functions run lint; npm --prefix functions run build; npm --prefix functions test
```

Integrationstest gegen Auth- und Firestore-Emulator (laufender Android-Emulator oder iOS-Simulator, ID aus `flutter devices`; deinstalliert die App danach):

```powershell
firebase emulators:exec --only auth,firestore --project demo-movies "flutter test integration_test -d emulator-5554"
```

Security-Rules-Tests (RTDB und Firestore) samt Emulatorlauf für Migration und Account-Löschung (Firebase CLI 14, Java 21):

```powershell
npm --prefix functions run test:rules
```

Oscar-Daten neu erzeugen (Python, `oscars/oscars.csv`):

```powershell
python oscars/build_oscar_wins.py
```

Die Function braucht `TMDB_API_KEY` in `functions/.env`. Weitere Variablen, Deploys und CI: [`08-environments-config-ci.md`](docs/architecture/08-environments-config-ci.md).

## Tests
Strategie: [`09-testing.md`](docs/architecture/09-testing.md). Keine Live-API-Aufrufe in Tests (Fixtures unter `test/fixtures/`). Jeder Bugfix bekommt einen Test, jedes neue Feature Unit-/Widget-Tests. Integrationstests (`integration_test/app_flow_test.dart`) nur für Kernflows; Lücken kurz in `09-testing.md` unter „Nicht abgedeckt“ vermerken. Vor Abschluss: `flutter analyze` ohne Issues, `flutter test` grün, Links der berührten Doku prüfen.
