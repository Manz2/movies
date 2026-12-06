# ADR-0024: Rückmeldungen dort anzeigen, wo gehandelt wurde, statt als Snackbar

- **Status:** angenommen
- **Datum:** 2026-12-06

## Kontext
Bisher meldeten Bibliothek, Watchlists, Detailseite, Sortier-Sheet und Einstellungen Erfolge, Fehler und „Rückgängig“ über Snackbars am unteren Rand. Der Nutzer empfand sie als altbacken, und sie passen nicht zur Kachel-Optik der App. Sie sind außerdem vom Auslöser getrennt: Wer ein Cover löscht, sucht „Rückgängig“ am Bildschirmrand statt dort, wo das Cover war. Snackbars verschwinden zudem beim Seitenwechsel und sind für Screenreader schwer zu finden.

## Entscheidung
Die App nutzt **keine `SnackBar`** mehr. Jede Rückmeldung erscheint an der Stelle, an der gehandelt wurde:

| Anlass | Darstellung |
|---|---|
| Titel in Bibliothek oder Watchlist entfernen | Das Cover wird an derselben Stelle im Raster zur `UndoPosterTile` mit „Rückgängig“ und ablaufender Linie (6 s). |
| Watchlist löschen | `InlineNotice` mit „Rückgängig“ und Countdown (6 s) oben im Inhalt. |
| Zur Bibliothek hinzufügen | Der Hauptknopf wird 4 s zur Quittung „In der Bibliothek“ mit „Rückgängig“ und klappt dann weg. |
| Zur Watchlist hinzufügen | Die angetippte Kachel im Dialog zeigt „Hinzugefügt“ mit „Rückgängig“ (2,5 s), danach schließt der Dialog. Die Watchlist-Kachel auf der Detailseite zeigt dauerhaft „Auf Watchlist“ (abgeleitet aus den Daten, `isTitleOnWatchlistProvider`). |
| Alert ein- oder ausschalten | Die Kachel zeigt den Zustand. Eine Ablehnung der Berechtigung färbt die Kachel und zeigt eine `InlineNotice`. |
| „Als Standard speichern“ | Der Knopf wird 4 s zu „Gespeichert“ mit „Rückgängig“. Eine Zeile zeigt dauerhaft den gespeicherten Standard. |
| Schreibfehler, Link nicht zu öffnen | `InlineNotice` mit Schließen-Knopf im Inhalt der jeweiligen Seite. |
| Fehler bei Abmelden oder Konto löschen | Dialog mit „OK“, weil die Aktion folgenreich ist. |

Die Bausteine liegen in `lib/shared/widgets/`: `CountdownLine`, `UndoPosterTile`, `InlineNotice`. Die Dauer des Rückgängig-Angebots steuert die Presentation. Application-Schicht und Undo-Tokens (`PendingLibraryUndo`, `PendingWatchlistItemUndo`, `PendingWatchlistDeleteUndo`) bleiben unverändert; der Platz im Raster wird im Widget gemerkt. Neu sind `TitleActions.undoAddToLibrary`, `TitleActions.removeFromWatchlist` und `isTitleOnWatchlistProvider`.

## Betrachtete Alternativen
- **Snackbar neu gestalten** – bleibt vom Auslöser getrennt und löst das Platzproblem nicht.
- **Overlay-Toast oder `MaterialBanner`** – dieselbe Trennung vom Auslöser, plus eigene Verwaltung.
- **Poster fliegt in den Tab** – der Watchlist-Dialog liegt darüber, die Tab-Leiste ist nicht sichtbar.
- **Halten statt Rückfrage** – das Löschen läuft bereits per langem Drücken mit Rückfrage; dieser Ablauf bleibt.
- **Fehler mit Zitter- und Flimmereffekt** – für seltene Fälle zu viel Aufmerksamkeit; die Meldung steht schlicht am Auslöser.

## Konsequenzen
- Positiv: Rückmeldung und Aktion liegen beieinander, Undo ist ohne Suchen erreichbar, Zustände (Watchlist, Standardsortierung, Alert) bleiben nach der Quittung sichtbar. Hinweise sind als `liveRegion` für Screenreader ausgezeichnet.
- Negativ / Risiken: Die ablaufenden Elemente laufen mit Animationscontrollern. Widget-Tests dürfen nach der Aktion nicht mit `pumpAndSettle` bis zum Ende warten, sonst läuft das Angebot ab.
- `CountdownLine` nutzt `AnimationBehavior.preserve`: Mit abgeschalteten Animationen (Bedienungshilfe, CI-Emulator) würde sonst die Frist auf einen Bruchteil schrumpfen und das Rückgängig-Angebot fast sofort verschwinden. Ein Test sichert das ab.
- Folgearbeiten: Bei verweigerter Benachrichtigungs-Berechtigung fehlt ein Knopf „Einstellungen“, weil kein Paket für das Öffnen der System-Einstellungen eingebunden ist. Ein solches Paket wäre eine eigene Entscheidung. Die Prüfung der Animationen auf einem Gerät steht aus.
