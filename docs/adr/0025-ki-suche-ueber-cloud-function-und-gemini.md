# ADR-0025: KI-Suche über eine Cloud Function mit Gemini

- **Status:** vorgeschlagen
- **Datum:** 2026-12-06

## Kontext
Die Titelsuche in „Entdecken“ verlangt exakte Schreibweisen und kennt keine Beschreibungen („Weihnachtsfilm mit Tom Hanks“). Eine KI soll einspringen, wenn die Titelsuche nichts findet, und Filmkacheln statt Text liefern. Es gibt nur eine Prod-Umgebung ([ADR-0009](0009-nur-prod-umgebung.md)), also müssen Kosten und Missbrauch begrenzt sein. Konzept: [11 – KI-Suche](../architecture/11-ai-search.md).

## Entscheidung
- Die App ruft eine **Callable Cloud Function** (`aiSearch`, `europe-west3`) auf. Diese fragt ein **Gemini-Modell der Flash-Klasse über Vertex AI** mit festem JSON-Schema und liefert nur Titel, Jahr, Typ und einen kurzen Grund.
- Die **App löst die Titel über den bestehenden `TmdbClient`** auf. Die Function spricht nicht mit TMDB.
- Ein **Tageslimit je Nutzer** (Start: 30) wird in `users/{uid}/aiUsage/{Tag}` von der Function gezählt.
- Neue Abhängigkeit: `cloud_functions` (^7.1.0, mit `firebase_core`/`firebase_auth` abgestimmt) in der App, `@google/genai` (3.x, Vertex-Modus mit Dienstkonto) in den Functions, umgesetzt in `functions/src/ai/`.
- Die Modell-ID ist eine Umgebungsvariable und kann ohne Code-Änderung gewechselt werden.

## Betrachtete Alternativen
- **Firebase AI Logic (`firebase_ai`), Gemini direkt aus der App** – wenig Code, aber Prompt und Schema liegen in der App (jede Änderung braucht ein Release), und ein Tageslimit je Nutzer lässt sich nur grob erzwingen. Bei nur einer Prod-Umgebung zu riskant für die Kosten.
- **Gemini Developer API mit API-Key** – zusätzlicher Secret, und im kostenlosen Kontingent dürfen Eingaben laut Google zur Produktverbesserung genutzt werden. Vertex AI braucht keinen Key (Dienstkonto) und passt besser zum Datenschutz.
- **Claude Haiku oder OpenAI** – gleichwertig geeignet, aber ein weiterer Anbieter mit eigenem Key, eigener Abrechnung und eigener Datenschutz-Prüfung. Kein Gewinn für diese Aufgabe.
- **Function löst Titel bei TMDB auf** – eine Anfrage weniger für die App, widerspricht aber [ADR-0005](0005-tmdb-key-im-client.md): Alle Nutzer liefen über dieselben Google-IPs und teilten sich das TMDB-Limit.
- **Eigenes oder On-Device-Modell** – für die Aufgabe unnötig, auf iOS gibt es kein passendes Modell auf dem Gerät.

## Konsequenzen
- Positiv: Kein Key in der App, Prompt und Modell ohne Release änderbar, Limit und Kosten serverseitig kontrolliert, die KI kann keine Filme „erfinden“, weil TMDB jeden Vorschlag bestätigen muss.
- Negativ / Risiken: Zusätzliche Latenz (Function, Modell, danach ~8 TMDB-Anfragen). Der Suchtext verlässt die EU-Funktion Richtung Google, wenn das Modell nicht in einer EU-Region läuft. Kosten entstehen pro Anfrage, begrenzt durch das Tageslimit und einen Budget-Alarm.
- Folgearbeiten: Modell-ID und Region prüfen; Datenschutzerklärung ergänzen; Function inklusive Tests, Rules-Test und `AiFailure` umsetzen; `docs/architecture/08-environments-config-ci.md` (neue Umgebungsvariable, Vertex-AI-Berechtigung des Dienstkontos) und `CLAUDE.md` beim Umsetzen anpassen; Deploy der Function nur auf ausdrückliche Anweisung.
