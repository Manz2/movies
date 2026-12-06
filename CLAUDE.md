# CLAUDE.md – movies

Flutter-App (iOS, perspektivisch Android) zum Verwalten gesehener Filme/Serien mit privaten Bewertungen, Watchlists und Verfügbarkeits-Benachrichtigungen. Daten von TMDB (Streaming-Verfügbarkeit: JustWatch via TMDB), Backend Firebase.

## Aktueller Stand
Der Neuaufbau der App ist **abgeschlossen** (2026-12-06). **Vor jeder Arbeit lesen:**
1. [`docs/architecture/`](docs/architecture/README.md) – Architektur (verbindlich für neuen Code)
2. [`docs/adr/`](docs/adr/README.md) – Begründungen der Kernentscheidungen

[`docs/refactoring-plan.md`](docs/refactoring-plan.md) ist Archiv: Verlauf, Entscheidungen und Abweichungen des Neuaufbaus. Dort steht auch, was noch aussteht (geplante RTDB-Abschaltung, nicht geprüfte Crashlytics-Symbolisierung). Er wird nicht mehr fortgeschrieben, außer für diese Punkte.

Seit Phase 1 startet `main` nur noch die **neue App** ([ADR-0011](docs/adr/0011-neue-app-ersetzt-alt-app-ab-phase-1.md)). Die Alt-App (`lib/src/`) ist seit Phase 4 gelöscht; zum Nachschlagen dient der Tag `legacy-1.2.0`. Neuer Code entsteht ausschließlich nach der Zielstruktur (`lib/app`, `lib/core`, `lib/features`, `lib/shared`).
- **Release-Sperre für `main` ist aufgehoben** (2026-12-05); `ios-testflight` läuft manuell auch von `main`. Notfall-Hotfixes der App-Store-Version nur auf einem Branch vom Tag `legacy-1.2.0`. Release-Ablauf: [`docs/release.md`](docs/release.md).

## Arbeitsweise
- Neue Entscheidungen und Abweichungen von der Architektur als ADR festhalten, nicht im Refactoring-Plan.
- Geplante, aber nicht umgesetzte Arbeit (z. B. RTDB-Abschaltung) bleibt im Plan unter Phase 4 vermerkt, bis sie erledigt ist.
- Commits und Pushes nur nach Aufforderung.

## Dokumentationspflicht (immer)
**Code und Doku werden gemeinsam geändert – im selben Commit/PR.** Eine Aufgabe ist erst erledigt, wenn die Doku stimmt.
- Ändert sich Struktur, Datenmodell, Datenfluss, ein externer Dienst, Sicherheit, Fehlerbehandlung, Umgebung/CI oder Teststrategie → das passende Dokument in `docs/architecture/` aktualisieren.
- Den **Status** oben im Dokument pflegen (`geplant` → `in Umsetzung` → `umgesetzt`). Beschreibt die Doku etwas, das im Code anders gelöst wurde, gilt der Code nicht als fertig, bis eines von beiden angepasst ist.
- Neue Abhängigkeit, Abweichung von einer Schichtregel, geändertes Datenmodell oder sonst eine schwer umkehrbare Entscheidung → **neues ADR** in `docs/adr/` (Vorlage `template.md`, Index in `docs/adr/README.md` ergänzen). Bestehende ADRs nicht umschreiben, sondern per neuem ADR ablösen.
- Neue Befehle, Umgebungsvariablen oder Setup-Schritte → `docs/architecture/08-environments-config-ci.md` und diese Datei aktualisieren.
- Doku ist Markdown, Sprache Deutsch, Code-Bezeichner Englisch, Diagramme als Mermaid, Links relativ.
- Vor Abschluss einer Aufgabe prüfen: Stimmen die Links? Ist der Plan abgehakt? Ist jedes berührte Architekturdokument noch korrekt?

## Architekturregeln (Kurzfassung)
Details: [`docs/architecture/02-structure-and-layers.md`](docs/architecture/02-structure-and-layers.md).
- Feature-first: `lib/features/<feature>/{domain,data,application,presentation}`; Infrastruktur in `lib/core`, wiederverwendbare Widgets in `lib/shared`.
- `domain` kennt weder Flutter noch Firebase noch Dio. DTOs verlassen `data/` nie; Repositories liefern Domain-Modelle oder `Failure`.
- **Kein `BuildContext` unterhalb der Presentation.** Snackbars, Dialoge, Navigation nur in Widgets.
- State und DI ausschließlich über Riverpod-Provider (`@riverpod`); keine Singletons/Statics für Dienste.
- Alle nutzerbezogenen Provider hängen von `currentUidProvider` ab (Mandantentrennung).
- Modelle immutable (`freezed`); `MediaType`/`SortOption` als Enums, keine String-Vergleiche.
- Kein `catch (_) {}` – Fehler als `Failure` an die UI oder über `AppLogger` loggen.
- Nutzersichtbare Texte aus ARB-Dateien (`gen-l10n`), nicht hart kodiert.

## Daten & externe Dienste
- Firestore ist die einzige Datenquelle für Nutzerdaten (Offline-Cache, keine eigene lokale DB). Schema: [`docs/architecture/03-data-model.md`](docs/architecture/03-data-model.md).
- Titel-Dokumente nutzen `MediaRef.key` (`movie_268`) als Doc-ID.
- **TMDB-Regeln einhalten** ([Details](docs/architecture/05-external-services.md#tmdb-nutzungsbedingungen)):
  - Gespeicherte TMDB-Daten tragen `tmdbFetchedAt` und dürfen nie älter als 6 Monate werden.
  - Nur den schlanken Auszug speichern – keine Beschreibungen, Cast, Trailer oder Provider in Firestore.
  - TMDB-Attribution im „Über“-Bereich, **JustWatch-Attribution** überall, wo Provider-Daten angezeigt oder in Pushes genannt werden.
  - Keine Monetarisierung ohne kommerzielle TMDB-Lizenz.
- Pro Detailseite ein TMDB-Request (`append_to_response`); 429 immer mit Backoff behandeln.

## Umgebung & Sicherheit
- Es gibt **nur Prod** (`movies-1430c`), keine Dev-Umgebung ([ADR-0009](docs/adr/0009-nur-prod-umgebung.md)). Der Emulator dient nur automatisierten Tests.
- Weil jede Änderung echte Nutzer trifft:
  - Rules erst nach grünen Emulator-Tests deployen; Deploys immer einzeln mit `--only …`, nie ein komplettes `firebase deploy`.
  - Deploys sind Änderungen an Prod: nur auf ausdrückliche Anweisung.
  - Vor jedem Skript, das Daten ändert (z. B. Migration): Backup, Testlauf im Emulator, `--dry-run` gegen Prod.
  - Manuelle Tests nur mit dem eigenen Test-Account.
- Secrets (TMDB-Key) nur in `env/*.json` (gitignored) bzw. CI-/Functions-Secrets. Nie committen.
- Security Rules ändern nur mit passenden Rules-Tests.

## Befehle
Für iOS-Builds mit dem Trailer-Player wird Flutter ab 3.50 mit aktiviertem Swift Package Manager benötigt. [iOS-Abhängigkeiten](docs/architecture/08-environments-config-ci.md#ios-abhängigkeiten)

Konfiguration: `env/example.json` nach `env/app.json` kopieren und den TMDB-Key eintragen (optional `APP_CHECK_DEBUG_TOKEN`). Generierte Dateien (`*.g.dart`, `*.freezed.dart`, `lib/l10n/app_localizations*.dart`) werden eingecheckt; CI prüft, dass sie aktuell sind (Details: [`docs/architecture/08-environments-config-ci.md`](docs/architecture/08-environments-config-ci.md)):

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

Die Function braucht `TMDB_API_KEY` in `functions/.env` (gitignored). Oscar-Daten neu erzeugen (benötigt Python und `oscars/oscars.csv`):

```powershell
python oscars/build_oscar_wins.py
```

Security-Rules-Tests für RTDB und Firestore sowie Emulatorlauf für Migration und Account-Löschung (Firebase CLI 14, Java 21):

```powershell
npm --prefix functions run test:rules
```

Das wiederholbare RTDB-Migrationsscript wird mit den Functions gebaut. Lokaler Emulatorlauf, Backup und freigabepflichtige Prod-Schritte stehen unter [RTDB-Migration](docs/architecture/08-environments-config-ci.md#rtdb-migration). Vor dem ersten Firestore-Rules-Deploy die aktiven Prod-Rules auslesen und den Unterschied zur Freigabe vorlegen. [Deploy der Firestore-Rules](docs/architecture/08-environments-config-ci.md#deploy-der-firestore-rules)

## Tests
Strategie: [`docs/architecture/09-testing.md`](docs/architecture/09-testing.md). Keine Live-API-Aufrufe in Tests (Fixtures unter `test/fixtures/`). Jeder Bugfix bekommt einen Test. Neue Features bekommen in der Regel auch einen Integrationstest (`integration_test/`, ein Flow pro Feature, in `app_flow_test.dart`), aber nicht um jeden Preis: Ist er nur mit hohem Aufwand oder langer Laufzeit machbar (z. B. Messaging-Token, Offline-Verhalten), reichen Unit- und Widget-Tests; die Lücke kurz in `09-testing.md` unter „Nicht abgedeckt“ vermerken. Vor Abschluss: `flutter analyze` ohne Issues, `flutter test` grün.
