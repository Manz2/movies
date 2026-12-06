# Architektur

> **Status:** umgesetzt (Stand 2026-12-06). Beschreibt die Architektur der neuen App (siehe [Refactoring-Plan](../refactoring-plan.md)).
> Die Alt-App (`lib/src/`) ist seit Phase 4 gelöscht; ihr letzter Stand liegt im Tag `legacy-1.2.0`. Geplant, aber noch nicht umgesetzt: Abschaltung der RTDB samt Entfernen der RTDB-Teile in Migration, `onUserDeleted` und Rules-Tests. Ändert sich der Code, wird der Status im jeweiligen Dokument wieder angepasst.

Gliederung angelehnt an [arc42](https://arc42.org/) in schlanker Form, Diagramme nach dem [C4-Modell](https://c4model.com/).

| # | Dokument | Inhalt |
|---|---|---|
| 01 | [Überblick](01-overview.md) | Zweck, Qualitätsziele, Systemkontext, Technologie-Stack |
| 02 | [Struktur & Schichten](02-structure-and-layers.md) | Ordnerstruktur, Schichten, Abhängigkeitsregeln, Namenskonventionen |
| 03 | [Datenmodell](03-data-model.md) | Domain-Modelle, Firestore-Schema, Migration aus der RTDB |
| 04 | [State & Datenfluss](04-state-and-data-flow.md) | Riverpod-Providergraph, Offline-first, Schreib- und Lesepfade, Navigation |
| 05 | [Externe Dienste](05-external-services.md) | TMDB, JustWatch, Oscar-Daten, Push/Cloud Functions, Nutzungsbedingungen |
| 06 | [Sicherheit & Multi-Tenancy](06-security-and-multi-tenancy.md) | Security Rules, Nutzertrennung, App Check, Account-Löschung |
| 07 | [Fehlerbehandlung & Observability](07-error-handling-and-observability.md) | `Failure`, Logging, Crashlytics |
| 08 | [Umgebung, Konfiguration & CI](08-environments-config-ci.md) | Nur Prod und wie man dort sicher arbeitet, Emulator für Tests, Secrets, CI (GitHub Actions, Codemagic) |
| 09 | [Teststrategie](09-testing.md) | Testpyramide, Werkzeuge, Konventionen |
| 10 | [Performance](10-performance.md) | Budgets, Maßnahmen, Messung |
| 11 | [KI-Suche](11-ai-search.md) | Umgesetzt (Deploy offen): KI springt ein, wenn die Titelsuche nichts findet (Gemini über Cloud Function) |

Begründungen für die wichtigsten Entscheidungen: [ADRs](../adr/README.md).
