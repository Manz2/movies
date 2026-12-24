# 11 – KI-Suche

> **Status:** umgesetzt – App (Domain, Repository, Provider, Oberfläche) und Cloud Function `aiSearch` sind gebaut und getestet. Seit 2026-12-06 in Prod deployt mit `gemini-3.8-flash` in der Region `global` ([ADR-0026](../adr/0026-ki-modell-gemini-3-8-flash-in-region-global.md)); ein Qualitätstest mit echten Suchen steht aus (siehe [Offene Punkte](#offene-punkte)). Entscheidung: [ADR-0025](../adr/0025-ki-suche-ueber-cloud-function-und-gemini.md). Gestaltungsentwurf: [`docs/mockups/ki-suche.html`](../mockups/ki-suche.html), Variante B.

## Ziel
Wer in der Bibliothek nach etwas sucht, das weder dort noch bei der TMDB-Titelsuche vorkommt, bekommt trotzdem Treffer: bei Tippfehlern („weihanchstfilm mit tom hanx“) und bei Beschreibungen („Film, in dem einer auf dem Mars Kartoffeln anbaut“). Die KI antwortet **nicht mit Text, sondern mit Filmkacheln**, die wie normale Suchtreffer aussehen und sich genauso öffnen lassen.

## Ablauf
```mermaid
sequenceDiagram
    actor U as Nutzer
    participant D as LibraryScreen
    participant T as TMDB-Suche
    participant F as Function aiSearch
    participant G as Gemini

    U->>D: tippt Suchbegriff (Debounce 300 ms)
    D->>T: search/multi
    alt Treffer vorhanden
        T-->>D: Titel und Personen
        D-->>U: normale Treffer
    else keine Treffer
        D-->>U: Hinweis, Leiste mit KI-Rand, Platzhalter
        D->>F: aiSearch(query)
        F->>F: Anmeldung prüfen, Tageslimit prüfen
        F->>G: Anfrage mit festem Schema
        G-->>F: Verständnis und Titelvorschläge
        F-->>D: höchstens 8 Vorschläge
        D->>T: je Vorschlag search (Titel, Jahr)
        T-->>D: TMDB-Titel
        D-->>U: Kacheln unter „Vorschläge der KI“
    end
```

- **Auslöser:** automatisch, wenn die Titelsuche für einen Begriff mit mindestens 3 Zeichen weder Titel noch Personen liefert. Die KI fragt erst, wenn der Begriff 1,5 Sekunden unverändert blieb (`aiSearchPause`, zusätzlich zu den 300 ms der Titelsuche). Sie startet also nicht bei jeder Tippunterbrechung, und der Nutzer muss nichts bestätigen. Ändert sich der Begriff in der Pause, entfällt der Aufruf. Ein Hinweis nennt, dass jetzt die KI sucht, und bietet „Nur nach Titel suchen“ an. Dieser Schalter gilt für die aktuelle Suche und wird beim Leeren der Leiste zurückgesetzt.
- **Offline** und bei Fehlern ruft die App die KI nicht auf bzw. zeigt die normale Leere-Ansicht mit Fehlertext.
- **Je Begriff ein Aufruf:** Das Ergebnis bleibt, solange der Screen lebt, im Provider. Erneutes Tippen desselben Begriffs kostet nichts.

## Einführungshinweis
Beim ersten Besuch der Bibliothek nach dem Update weist eine kleine Sprechblase über der Suchleiste auf die KI-Suche hin: „Die Suche versteht dich jetzt. Beschreib einfach, was du sehen willst. Tippfehler sind kein Problem.“ Ihre Spitze zeigt auf das KI-Zeichen der Suchleiste, der Rand trägt den KI-Verlauf.
- **Einmal pro Gerät:** `AiSearchIntro` (`features/ai_search/presentation/`) erscheint 0,9 s nach dem Öffnen und setzt sofort `device.ai_search_intro_seen` ([Datenmodell](03-data-model.md)). Sie kommt auch nach einem Neustart nicht wieder, selbst wenn der Nutzer sie nicht bedient hat. Die Einstellung gilt pro Gerät und nicht pro Konto, wie Design und Sortierung.
- **Bedienung:** Das Beispiel „Weihnachtsfilm mit Tom Hanks“ ist antippbar, es landet im Suchfeld und startet die Suche. „Verstanden“ schließt die Blase. Sie verschwindet auch, sobald der Nutzer selbst tippt, und erscheint dann nicht wieder.
- **Bewegung:** Die Blase wächst in 0,4 s aus der Suchleiste heraus (Skalierung und Überblendung, keine Kurve mit Überschwingen). Bei abgeschalteten Animationen erscheint sie sofort.
- **Texte** stehen in den ARB-Dateien (`aiSearchIntro*`).

## Verantwortlichkeiten
Die Function liefert **nur Titel (mit Jahr, Typ und kurzem Grund) und Personennamen**, nie IDs, Poster oder Beschreibungen. Die App löst jeden Vorschlag über den vorhandenen `TmdbClient` auf (`search/multi`, bei Personen der Treffer mit gleichem Namen, sonst der erste Personentreffer). Damit:
- erfindet die KI keine Titel oder Personen: Was TMDB nicht kennt, wird verworfen;
- gelten die [TMDB-Regeln](05-external-services.md#tmdb-nutzungsbedingungen) unverändert, es gibt keinen TMDB-Proxy ([ADR-0005](../adr/0005-tmdb-key-im-client.md));
- bleiben die Requests auf die Geräte-IPs verteilt (rund 8 Suchanfragen je KI-Suche, parallel, mit dem bekannten 429-Backoff).

## Struktur
Neues Feature nach der [Schichtenregel](02-structure-and-layers.md):

| Schicht | Inhalt |
|---|---|
| `domain` | `AiSuggestion` (`title`, `year`, `MediaType`, `reason`), `AiInterpretation` (`kind`, `label`), `AiSearchResult` (Antwort der Function), `AiSearchOutcome`/`AiSearchHit` (nach der TMDB-Auflösung), Interface `AiSearchRepository`. Kein Flutter, kein Firebase. |
| `data` | `FirebaseAiSearchRepository` ruft die Callable über `cloud_functions` auf. Das Antwort-DTO verlässt `data/` nicht. Fehler werden zu `Failure`. |
| `application` | `aiSearchProvider(query)` hängt von `currentUidProvider` und dem leeren Ergebnis von `discoverResultsProvider` ab, ruft das Repository auf und löst die Vorschläge über den `TmdbClient` zu `DiscoverTitle` auf (Reihenfolge der KI, Duplikate raus, Jahr als Entscheidungshilfe). |
| `presentation` | `AiSearchSection` unter der Suchleiste der Bibliothek: Hinweisstreifen, Platzhalter, Kachelraster mit demselben Poster-Widget und `LibraryGlow` wie die Suche. Die Suchleiste bekommt den KI-Zustand. Alle Texte aus den ARB-Dateien. |

## Oberfläche
Umgesetzt in `lib/features/ai_search/presentation/` und im Suchfeld von `LibraryScreen`:
- **Zuständigkeit:** `LibraryScreen` fragt `aiSearchActiveProvider` (`application/ai_search_providers.dart`: Begriff ab 3 Zeichen, Schalter aus, Titelsuche ohne Titel und Personen). Ist die KI zuständig und die Titelsuche leer, ersetzt `AiSearchSection` die Leere-Ansicht „Keine Treffer“; der Trefferzähler im Kopf entfällt dann.
- **Zustände der Section:** Wartend zeigt sie den Hinweis „Das klingt nach einer Beschreibung“ (mit „Nur nach Titel suchen“), die Zeile „KI sucht passende Treffer …“ und ein Gerüst aus vier Kacheln. Mit Ergebnis steht der Streifen „Vorschläge der KI“ mit demselben Schalter, darunter die Lesart als Chips und die Titel über `DiscoverResultSlivers`, also dasselbe Poster-Widget (`PosterTitleTile`) und dasselbe `LibraryGlow` wie die normale Suche. Ein Tipp öffnet wie dort die Detailseite. Löst die KI nichts auf, erscheint eine eigene Leere-Ansicht. Springt die KI doch nicht an (`aiSearchProvider` liefert `null`), bleibt die normale Leere-Ansicht.
- **Fehler:** Eine `InlineNotice` über der normalen Leere-Ansicht ([ADR-0024](../adr/0024-rueckmeldungen-ohne-snackbar.md)), keine Snackbar. „Erneut versuchen“ gibt es außer beim Tageslimit.
- **Suchleiste:** Ist die KI zuständig, steht das KI-Zeichen statt der Lupe, und ein Verlaufsrand (`AiGradientFrame`) ersetzt den Fokusrand. Während der Suche läuft der Verlauf im Kreis. Bei abgeschalteten Animationen stehen Rand und Gerüst still.
- **Farbe:** Lila gehört nur der KI. Es kommt aus `AppColors` (`ai`, `aiAccent`, `onAi`), in jedem der vier Designs gesetzt, nicht hart kodiert.
- **Schnittstelle zur App-Logik:** Die Oberfläche nutzt `aiSearchProvider(query)` (`AiSearchOutcome?` mit `interpretation` und `hits`), `aiSearchActiveProvider`, `aiTitleOnlyProvider` (Schalter, beim Leeren zurückgesetzt) und für Fehler `AiFailure`/`NetworkFailure`. `aiSearchProvider` läuft wie die übrigen Such-Provider ohne automatisches Neuversuchen (`retry` aus), sonst bliebe ein Fehler im Ladezustand.

Kein `BuildContext` unterhalb der Presentation, Zustand und DI nur über `@riverpod`. Die Modelle sind `freezed`.

**App-Logik:**
- `aiSearchProvider(query)` liefert `AiSearchOutcome?` (`interpretation`, `hits` mit `DiscoverTitle` und `reason`); `null` heißt „KI springt nicht an“. Er läuft nur ohne Nutzer-Schalter, ab 3 Zeichen und wenn die Titelsuche weder Titel noch Personen liefert. Für den aktuellen Suchbegriff liest er `discoverResultsProvider`, sonst `TmdbClient.searchMulti` (HTTP-Cache). Das Ergebnis bleibt je Begriff erhalten (`ref.keepAlive()` erst nach den Auslöse-Prüfungen); Nutzerwechsel und Schalter bauen es neu auf.
- `aiTitleOnlyProvider` hält „Nur nach Titel suchen“ und springt zurück, wenn `discoverQueryProvider` leer wird; die UI ruft `enable()`.
- Auflösung: je Vorschlag `searchMulti(title)` parallel, nur Treffer gleichen Typs, bei gleichem Jahr bevorzugt, sonst der erste. Reihenfolge der KI, Duplikate (`MediaRef`) raus, nicht gefundene verworfen. Scheitern alle Anfragen, wird der erste Fehler weitergereicht.
- „Fehlende Verbindung“ erkennt das Repository an `SocketException` und an `unavailable` mit Netzwerkmeldung des Plugins.

## Cloud Function `aiSearch`
- **Art:** Callable (`onCall`), Region `europe-west3`, Node 22 wie die übrigen Functions ([ADR-0010](../adr/0010-functions-toolchain.md)), Ordner `functions/src/ai/`.
- **Aufruf:** nur mit angemeldetem Nutzer (`request.auth`) und mit App-Check-Token im Monitoring-Modus wie der Rest ([Sicherheit](06-security-and-multi-tenancy.md#app-check)). Eingabe: `query`, höchstens 200 Zeichen, sonst `invalid-argument`.
- **Modell:** Gemini der Flash-Klasse über Vertex AI (`@google/genai`). Die Function nutzt ihr Dienstkonto, es gibt keinen API-Key. Die Modell-ID steht in der Umgebungsvariable `AI_MODEL` (kein Standardwert, fehlt sie, antwortet die Function mit `internal`), optional `AI_LOCATION` (Standard `europe-west3`), siehe [08](08-environments-config-ci.md#cloud-functions). Das Modell steckt hinter dem Interface `AiModel`, Tests nutzen einen Fake.
- **Antwortformat:** festes JSON-Schema (Structured Output), niedrige Temperatur, Zeitlimit 25 s:
  ```json
  {
    "interpretation": [{ "kind": "occasion|person|genre|other", "label": "Weihnachten" }],
    "people": [{ "name": "Tom Hanks" }],
    "suggestions": [{ "title": "Der Polarexpress", "year": 2004, "type": "movie", "reason": "Hanks spielt Schaffner und Weihnachtsmann." }]
  }
  ```
  `year` und `reason` sind Pflicht, `year` eine ganze Zahl (1850–2100); Einträge ohne gültige Felder und Duplikate fallen weg. Die Function prüft die Antwort erneut, kürzt `reason` auf 100 Zeichen, begrenzt auf 8 Vorschläge und 4 Personen und verwirft alles, was nicht zum Schema passt. Der Suchtext steht im Prompt klar abgegrenzt als Daten, nicht als Anweisung.
  `people` ist optional (fehlt es, gilt eine leere Liste). Die KI nennt Personen, wenn der Suchtext eine Person nennt oder meint, auch mit Tippfehlern („tom hanx“ → Tom Hanks), und korrigiert den Namen. Nennt der Suchtext nur eine Person, steht sie zuerst in `people`, und `suggestions` enthält ihre bekanntesten Titel. Die Oberfläche zeigt Personen als runde Reihe über den Kacheln, ein Tipp öffnet das Profil.
- **Tageslimit:** Standard 30 Aufrufe je Nutzer und Tag (über `AI_DAILY_LIMIT` und `AI_LIMIT_OVERRIDES` anpassbar, siehe [08](08-environments-config-ci.md#cloud-functions)), gezählt in `users/{uid}/aiUsage/{JJJJ-MM-TT}`. Das Dokument schreibt nur die Function. Die [Rules](06-security-and-multi-tenancy.md#security-rules-firestore) sperren unbekannte Pfade für Clients bereits, ein Rules-Test hält das fest. Bei Überschreitung antwortet die Function mit `resource-exhausted`. Die Löschung des Accounts entfernt die Zähler mit `users/{uid}`.
- **Kosten:** Eine Anfrage hat wenige hundert Token. Das Tageslimit begrenzt das Risiko in der Prod-Umgebung ([ADR-0009](../adr/0009-nur-prod-umgebung.md)). Zusätzlich ein Budget-Alarm im Google-Cloud-Projekt.

## Fehlerbehandlung
Neue Variante `AiFailure(reason)` in `Failure` (`quotaExceeded`, `unavailable`). Abbildung der Callable-Codes: `resource-exhausted` → `quotaExceeded`, `unavailable`/`deadline-exceeded`/`internal` → `unavailable`, fehlende Verbindung → `NetworkFailure`. Die UI zeigt im KI-Bereich eine Meldung mit Text aus den ARB-Dateien und fällt auf die normale Leere-Ansicht zurück, ohne Snackbar ([ADR-0024](../adr/0024-rueckmeldungen-ohne-snackbar.md)). Die Function loggt nur Fehlerart und Dauer, **nie den Suchtext oder die UID**.

Fehlercodes der Function: `unauthenticated` (nicht angemeldet), `invalid-argument` (`query` fehlt, leer oder über 200 Zeichen), `resource-exhausted` (Tageslimit), `unavailable` (Modellfehler), `deadline-exceeded` (Modell antwortet nicht binnen 25 s), `internal` (Antwort verletzt das Schema oder `AI_MODEL` fehlt). Das Limit zählt einen Aufruf, bevor das Modell gefragt wird; fehlgeschlagene Modellaufrufe werden nicht erstattet.

## Datenschutz
- Der Suchtext geht an Google (Vertex AI, Dienstkonto, kein Training mit Kundendaten nach den Vertex-Bedingungen). Die UID erreicht das Modell nicht. Die App speichert keine Suchtexte und keinen KI-Verlauf.
- Die Datenschutzerklärung nennt die KI-Suche und diese Weitergabe.
- Region: Die Function läuft in `europe-west3`, der Modellaufruf geht an den globalen Vertex-Endpunkt ([ADR-0026](../adr/0026-ki-modell-gemini-3-8-flash-in-region-global.md)). Der Suchtext wird daher nicht zwingend in der EU verarbeitet; die Datenschutzerklärung muss das nennen.

## Tests
Keine Live-Aufrufe ([Teststrategie](09-testing.md)).
- **Function (Vitest):** Schema-Prüfung und Kürzung, Eingabegrenzen, Anmeldepflicht, Tageslimit, Fehlerabbildung. Das Modell wird durch einen Fake ersetzt.
- **Rules:** Clients dürfen `users/{uid}/aiUsage` weder lesen noch schreiben.
- **Repository:** Abbildung der Callable-Fehler auf `AiFailure`/`NetworkFailure`.
- **Vertrag Function ↔ App:** Die Fixture `test/fixtures/ai_search_response.json` prüft der Dart-Test des Repositories (DTO) und `functions/test/ai/contract.test.ts` (Schema der Function, Region `europe-west3`). Der Callable-Name `aiSearch` steht in beiden Tests.
- **Provider:** Auslöser nur bei leerer Titelsuche, Tipppause (kein Aufruf bei Änderung des Begriffs vor Ablauf), Auflösung über Fake-TMDB, UID-Wechsel, Schalter „Nur nach Titel suchen“.
- **Widget:** Der Einführungshinweis erscheint nur einmal pro Gerät, verschwindet bei „Verstanden“, Tippen und Beispiel und läuft auch mit Bewegung fehlerfrei. Das Suchfeld behält den Fokus, wenn der KI-Rand erscheint oder verschwindet, Hinweis, Platzhalter, Kacheln, Fehlerzustand, Tipp öffnet die Detailseite.
- **Nicht abgedeckt:** Integrationstest mit echtem Modell. Der Emulator kann Gemini nicht ersetzen und ein Live-Aufruf wäre langsam, kostenpflichtig und nicht deterministisch. Die Lücke steht in [09-testing.md](09-testing.md) unter „Nicht abgedeckt“.

## Offene Punkte
- **Deploy:** Function `aiSearch` ist seit 2026-12-06 in Prod ([Deploy-Regeln](08-environments-config-ci.md#cloud-functions)). Konfiguration: `AI_MODEL=gemini-3.8-flash`, `AI_LOCATION=global`, `AI_THINKING_LEVEL=LOW`. Die Vertex AI API war aktiv, das Standard-Dienstkonto hat `roles/editor`. Firestore-Rules sind bereits ausreichend.
- Der Integrationstest (`integration_test/`) deckt die KI-Suche nicht ab.
- Preise und Kontingente von `gemini-3.8-flash` prüfen, Budget-Alarm im Google-Cloud-Projekt einrichten. Datenschutzerklärung um die Verarbeitung außerhalb der EU ergänzen.
- Qualitätstest mit 30 bis 50 echten Suchen (Tippfehler, Schauspieler, vage Beschreibungen) vor dem Release; danach über Flash oder Flash-Lite entscheiden.
- Greift die Titelsuche mit schlechten Treffern statt gar keinen (z. B. „tom hanx“ liefert irgendeinen Titel), springt die KI nicht an. Falls das stört: am Ende der Trefferliste „Nicht gefunden? Mit KI suchen“.
- Tageslimit (30) nach den ersten Wochen anhand der echten Nutzung anpassen.
