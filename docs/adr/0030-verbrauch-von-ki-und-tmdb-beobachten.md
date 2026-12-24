# ADR-0030: Verbrauch von KI und TMDB beobachten

- **Status:** angenommen
- **Datum:** 2026-12-24

## Kontext
KI-Aufrufe kosten Geld, TMDB hat Rate-Limits ([UI-Feedback](../ui-feedback-2026-12.md), Punkt 6). Der Betreiber will beide Zahlen sehen, Nutzer nicht.

## Entscheidung
- KI: Die vorhandenen Tageszähler `users/{uid}/aiUsage/{Tag}` und das Log `aiSearch: ok` genügen; es kommt nichts Neues in die Function und keine Rules-Änderung.
- TMDB: Ein Dio-Interceptor zählt echte Netzwerkanfragen und 429 pro Gerät und Tag und schreibt Zahlen in den `AppLogger` (Crashlytics-Breadcrumbs).
- Kein Analytics-Paket: Es wäre eine neue Abhängigkeit samt Datenschutzfolgen für eine reine Betreiber-Auswertung.

## Betrachtete Alternativen
- **`firebase_analytics` mit Ereignis je Anfrage** – neue Abhängigkeit, Einwilligungs- und Datenschutzfragen, nur sinnvoll, wenn Erik Dashboards will.
- **Globaler Zähler in Firestore** – Function-Änderung samt Deploy, für die vorhandenen Tageszähler nicht nötig.

## Konsequenzen
- Positiv: Keine neue Abhängigkeit, kein Deploy, keine Nutzerdaten im Zähler.
- Negativ: TMDB-Zahlen sind nur über Crashlytics-Breadcrumbs einsehbar, kein Dashboard.
