# ADR-0001: Riverpod als State-Management und DI

- **Status:** angenommen
- **Datum:** 2026-12-05

## Kontext
Die bisherige App nutzt lose Controller-Klassen mit `setState`. Jede Seite erzeugt eigene Instanzen von `DbCombinator` und `TmdbService`; es gibt keine Dependency Injection, Controller halten `BuildContext`, und Logik ist mehrfach dupliziert. Tests sind dadurch kaum möglich.

## Entscheidung
`flutter_riverpod` (Version 3) mit `riverpod_generator` dient als State-Management **und** als DI-Mechanismus. Alle Dienste und Zustände werden als Provider definiert; Firestore-Streams als `StreamProvider`, TMDB-Ladevorgänge als `FutureProvider`-Families, Interaktionen als `Notifier`. `riverpod_lint` erzwingt die Konventionen.

## Betrachtete Alternativen
- **Bloc/Cubit** – sehr strukturiert, aber deutlich mehr Boilerplate; DI müsste separat (z. B. `get_it`) gelöst werden.
- **Provider + ChangeNotifier** – einfacher, aber schwächere Komposition abgeleiteter Zustände und schlechtere Testbarkeit.

## Konsequenzen
- Positiv: Abhängigkeiten in Tests per Override austauschbar; abgeleiteter Zustand (Filter, Zähler) deklarativ; automatischer Neuaufbau bei UID-Wechsel ([ADR-0002](0002-firestore-statt-realtime-database.md), [Multi-Tenancy](../architecture/06-security-and-multi-tenancy.md)).
- Negativ: Code-Generierung (`build_runner`) wird Teil des Workflows; Einarbeitung in Riverpod-3-Konzepte.
