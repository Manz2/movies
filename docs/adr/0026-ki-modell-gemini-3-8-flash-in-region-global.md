# ADR-0026: KI-Suche nutzt gemini-3.8-flash in der Vertex-Region „global“

- **Status:** angenommen
- **Datum:** 2026-12-06

## Kontext
[ADR-0025](0025-ki-suche-ueber-cloud-function-und-gemini.md) ließ Modell und Region offen. Messungen am 2026-12-06 mit dem echten Prompt (`functions/src/ai/model.ts`, je 4 Aufrufe, Anfragen wie „weihanchstfilm mit tom hanx“):

| Modell | Region | Antwortzeit | Qualität |
|---|---|---|---|
| `gemini-3.5-flash` | `europe-west3` | 2 bis 32 s, stark schwankend, auch mit minimalem Denken | gut |
| `gemini-3.5-flash-lite` | `global` | ca. 1 bis 2 s | mäßig (teils nur 1 Vorschlag) |
| `gemini-3.8-flash` | `global` | 5 bis 10 s, mit `thinkingLevel=LOW` 3,7 bis 4,3 s | gut |

In `europe-west3` ist in diesem Projekt nur `gemini-3.5-flash` verfügbar; `gemini-2.5-flash` liefert dort 404. Mit dem EU-Modell lief die Function in das Zeitlimit und die Suche scheiterte.

## Entscheidung
- `AI_MODEL=gemini-3.8-flash`, `AI_LOCATION=global`, `AI_THINKING_LEVEL=LOW` (in `functions/.env`).
- Die Function selbst bleibt in `europe-west3`. Nur der Modellaufruf geht an den globalen Vertex-Endpunkt.

## Betrachtete Alternativen
- **`gemini-3.5-flash` in `europe-west3`** – Datenverarbeitung in der EU, aber unzuverlässige Antwortzeiten bis über 30 s und Zeitüberschreitungen.
- **`gemini-3.5-flash-lite` in `global`** – am schnellsten, aber zu schwache Vorschläge bei Tippfehlern und Beschreibungen.

## Konsequenzen
- Positiv: Antwortzeit von rund 4 s bei guter Qualität.
- Negativ / Risiken: Der Suchtext wird nicht zwingend in der EU verarbeitet (Vertex AI „global“ wählt den Standort selbst). Die Datenschutzerklärung muss das benennen. Der Suchtext enthält keine UID und wird nicht gespeichert. Modellnamen älterer Versionen werden irgendwann abgekündigt.
- Folgearbeiten: Datenschutzerklärung anpassen. Wird später ein EU-Modell mit stabiler Latenz verfügbar, per neuem ADR zurückwechseln (nur Umgebungsvariablen, kein Code).
