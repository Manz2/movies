# Performance-Baseline (Alt-App)

> **Status:** Messung offen. Vorgehen steht fest, Werte fehlen noch (kein Testgerät in der Session verfügbar, in der Phase 0 umgesetzt wurde). Seit Phase 1 startet `main` die Alt-App nicht mehr: Messung mit einem Profile-Build vom Tag `legacy-1.2.0` (`git switch --detach legacy-1.2.0`).
> Zweck: Vergleichswerte für die [Performance-Budgets](architecture/10-performance.md) der neuen Architektur.

## Rahmenbedingungen festhalten
| Feld | Wert |
|---|---|
| Datum | |
| Git-Commit der gemessenen App | |
| Gerät / OS-Version | |
| Build-Modus | Profile (`flutter run --profile`) |
| Anzahl Filme in der Bibliothek des Test-Accounts | |
| Netz | WLAN / Mobil / Flugmodus |

## Messungen
Jede Messung **5×** wiederholen und den **Median** eintragen. Vor „Kaltstart“ die App vollständig beenden (aus dem App-Switcher wischen).

| # | Szenario | Messmethode | Median | Bemerkung |
|---|---|---|---|---|
| 1 | Kaltstart → erster Frame | `start_up_info.json` (siehe unten), Feld `timeToFirstFrameMicros` | | |
| 2 | Kaltstart → Bibliotheksliste mit Einträgen sichtbar | Bildschirmaufnahme: Tap auf App-Icon bis Liste gefüllt (Frames ÷ FPS) | | |
| 3 | Kaltstart im Flugmodus → Liste sichtbar | wie 2, Flugmodus an | | |
| 4 | Tap auf Titel → Detailseite sichtbar | Bildschirmaufnahme: Tap bis Detailseite (Lade-Dialog weg) | | |
| 5 | HTTP-Requests pro Detailseite | DevTools → Network: Requests zählen beim Öffnen eines Films (nicht in der Bibliothek) | | |
| 6 | Filter anwenden (Genre + Sortierung) | DevTools → Performance: längster Frame nach „Übernehmen“ | | |
| 7 | Scrollen der Liste | DevTools → Performance: Anzahl Jank-Frames bei 5 s schnellem Scrollen | | |

## Vorgehen

Profile-Build mit Startup-Trace (Android-Gerät per USB oder Android-Emulator; iOS benötigt einen Mac):

```powershell
flutter run --profile --trace-startup
```

Die Datei `build/start_up_info.json` enthält danach `timeToFirstFrameMicros` (Messung 1). Für die weiteren Messungen die App normal im Profile-Modus starten und DevTools über den in der Konsole angezeigten Link öffnen:

```powershell
flutter run --profile
```

- **Bildschirmaufnahmen** (Messungen 2–4) mit der Aufnahmefunktion des Geräts; Zeit aus der Anzahl Frames zwischen Tap und Ergebnis bestimmen.
- **Network-Tab** in DevTools zeigt die HTTP-Aufrufe an TMDB (Messung 5). Erwartung laut Code-Analyse: bis zu 9 serielle Requests plus Oscar-Abfrage.
- **Performance-Tab** in DevTools für Frame-Zeiten (Messungen 6–7).

## Ergebnis
_Noch nicht gemessen._
