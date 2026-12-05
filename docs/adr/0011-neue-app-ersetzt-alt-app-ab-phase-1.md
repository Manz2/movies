# ADR-0011: Neue App ersetzt die Alt-App ab Phase 1

- **Status:** angenommen
- **Datum:** 2026-12-05

## Kontext
Der Plan sah vor, dass die Alt-App unter `lib/src/` bis Phase 3 lauffähig bleibt und Screens Route für Route auf `go_router` umgehängt werden. Die Alt-App navigiert aber an 63 Stellen in 12 Dateien mit `Navigator.pushNamed` und Objekt-Argumenten über `onGenerateRoute` und nutzt einen globalen `BuildContext` (`globalAppContext`). `go_router` unterstützt `pushNamed` über `onGenerateRoute` nicht. Beide Welten parallel zu betreiben hieße entweder, `lib/src` umfangreich umzubauen (kein Hotfix mehr), oder zwei verschachtelte Navigator-Stacks zu pflegen.

## Entscheidung
- Ab Phase 1 startet `main` nur noch die **neue App**: `bootstrap()` → `MaterialApp.router` mit `go_router` und Platzhalter-Screens. Die Alt-App wird nicht mehr gestartet.
- `lib/src/` bleibt bis Phase 3 **nur als Nachschlagewerk** liegen. Es wird nicht mehr analysiert (`analysis_options.yaml` schließt es aus), nicht mehr gebaut und nicht mehr getestet; die Alt-Tests sind entfernt. Gelöscht wird es wie geplant in Phase 4.
- **Bis zum Ende von Phase 3 gibt es keine Releases von `main`.** Der Codemagic-Workflow `ios-testflight` bricht auf `main` ab (Schalter `ALLOW_MAIN_RELEASE=true` nur für das erste Release der neuen App).
- Der letzte Stand der Alt-App ist als Tag **`legacy-1.2.0`** markiert. Notfall-Hotfixes der App-Store-Version entstehen auf einem Branch von diesem Tag und werden von dort gebaut.
- Die App-Store-Version schreibt bis zum ersten Release der neuen App weiter in die RTDB. Das Migrationsscript aus Phase 2 muss deshalb **wiederholbar** sein und läuft direkt vor dem ersten Release der neuen App ein letztes Mal.

## Betrachtete Alternativen
- **Alt-Screens als `go_router`-Routen** – alle 63 Navigator-Aufrufe in `lib/src` umbauen, Objekte per `extra` übergeben; hohes Regressionsrisiko in Code, der ohnehin weggeworfen wird.
- **Router erst in Phase 3 aktivieren** – Router gebaut, aber ungenutzt; Alt-App läuft im `ProviderScope` weiter. Risikoarm, verschiebt aber jede echte Erprobung von Router, Theme und l10n auf Phase 3.
- **Hybrid mit Catch-all-Route**, die den alten Navigator verschachtelt rendert – zwei Navigator-Stacks (Back-Button, Push-Deep-Links) sind fehleranfällig.

## Konsequenzen
- Positiv: Kein Umbau von Wegwerf-Code; neue Bausteine (Router, Theme, l10n, Crashlytics, App Check) laufen sofort in der echten App; keine Kompromisse für Übergangsnavigation.
- Negativ / Risiken: `main` ist bis zum Ende von Phase 3 nicht releasefähig; Fehler in der App-Store-Version lassen sich nur über den Tag `legacy-1.2.0` beheben. Nutzer der App-Store-Version schreiben weiter in die RTDB, daher die wiederholbare Migration.
- Folgearbeiten: Phase 2 – Migration idempotent bauen (deterministische Doc-IDs, erneuter Lauf überschreibt/ergänzt). Phase 3 – Features ersetzen die Platzhalter; vor dem ersten Release letzter Migrationslauf und `ALLOW_MAIN_RELEASE` bzw. die Sperre in `codemagic.yaml` entfernen. Die Performance-Baseline (Phase 0) wird mit einem Build vom Tag `legacy-1.2.0` gemessen.
