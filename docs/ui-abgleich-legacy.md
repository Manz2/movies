# UI-Abgleich: Alt-App (1.2.0) ↔ neue App

> **Status:** entschieden (2026-12-05) – Umsetzung in Arbeit, Screen für Screen; Bibliothek + Filter sowie Detailseite (A3, D1, D2, D3, D4, D8, D9, D11) Person + Entdecken (P1, P3, A3, S3, S4) sowie Einstellungen + Login (E4, L1) umgesetzt, Bibliothek nach neuer Vorlage (B10) umgesetzt – Stand 2026-12-05 gegen Tag `legacy-1.2.0`. Entscheidungen: **behalten** (neu bleibt), **zurück** (Verhalten/Optik wie vorher), **anpassen** (Mischform, siehe Notiz).

Legende in „Art“: **fehlt** = Funktion der Alt-App gibt es nicht mehr · **anders** = gleiche Funktion, andere Bedienung/Optik · **neu** = gab es vorher nicht · **Pflicht** = durch TMDB/JustWatch-Regeln oder eine Architekturentscheidung vorgegeben.

## Allgemein

| # | Art | Vorher | Jetzt | Entscheidung |
|---|---|---|---|---|
| A1 | anders | Standard-Material-Theme (Flutter-Blau), Dark-Theme `ThemeData.dark()` | Eigenes Material-3-Theme mit Indigo als Grundfarbe | behalten |
| A2 | anders | Antippen eines Titels öffnet erst einen Lade-Spinner, dann die Detailseite | Detailseite öffnet sofort, Inhalte laden mit Platzhaltern nach | behalten |
| A3 | fehlt | „Home“-Knopf in der AppBar von Detail- und Personenseite (zurück zur Startseite) | Nur Zurück-Pfeil | **zurück** – **umgesetzt** auf der Detail- und Personenseite |
| A4 | anders | Schriftgröße (15–25) setzt die Textgröße einzelner Texte | Gleicher Bereich, skaliert aber alle Texte der App | behalten |
| A5 | anders | Texte gemischt Deutsch/Englisch („Settings“, „Director“, „Cast“, „undo“, „Light Theme“) | Alles Deutsch | behalten |

## Bibliothek (Startseite)

| # | Art | Vorher | Jetzt | Entscheidung |
|---|---|---|---|---|
| B1 | anders | Titel „Movies“, Anzahl als Zahl rechts in der AppBar | „N Titel“ in großer Schrift links im kompakten Seitenkopf | umgesetzt |
| B2 | anders | Listeneintrag: **rundes** Cover + Titel | Rechteckiges Poster, Titel, Zeile „Film · 2023 · 125 Min. · FSK 12“, eigene Bewertung als ★-Zahl rechts | entfällt (Listenansicht fällt weg, B4) |
| B3 | anders | Cover-Ansicht: horizontales Karussell mit bildschirmhohen Covern, ohne Suche | Raster (mehrere Spalten) mit Poster, Titel, Jahr, Bewertung; Suche bleibt sichtbar | behalten, als einzige Ansicht (B4) |
| B4 | neu | Ansicht beginnt immer als Liste | Gewählte Ansicht wird auf dem Gerät gespeichert | **anpassen:** nur noch die Raster-Ansicht mit festen 3 Titeln pro Reihe (seit 2026-12-05: 2), keine Listenansicht und kein Umschalter – **umgesetzt** |
| B5 | anders | Suchfeld blendet sich beim Runterscrollen aus | Suchfeld steht fest oben, mit „×“ zum Leeren | **zurück** – **umgesetzt** |
| B6 | anders | AppBar: Ansicht · Anzahl · **Auge** (öffnet direkt die aktuelle Watchlist) · Einstellungen · Filter | AppBar: **Watchlists** (Lesezeichen-Symbol) · Ansicht · Filter mit Zähler aktiver Filter · Einstellungen | behalten |
| B7 | anders | Wischen (beide Richtungen) → **Bestätigungsdialog** → gelöscht, Snackbar mit „undo“ | Wischen nur nach links, **kein Dialog**, Snackbar mit „Rückgängig“ | **zurück** – **umgesetzt** |
| B8 | fehlt | Runterziehen zum Synchronisieren | Entfällt – Firestore aktualisiert live | behalten (kein Pull-to-Refresh) |
| B9 | neu | – | Eigene Hinweise bei leerer Bibliothek und „keine Treffer“ (mit „Filter zurücksetzen“) | behalten |
| B10 | neu | – | Neue Optik nach Vorlage: großer Titel „Bibliothek“ mit „N Titel“ statt AppBar (Symbole aus B6 rechts daneben), Suchfeld als Pille, Titel und Jahr auf dem Poster über einem dunklen Verlauf | **anpassen:** aus der Vorlage übernommen, aber mit den Entscheidungen B1, B4, B5, B6, B7 und A1 gemischt: 3 Spalten statt 2, kein Herz und keine Favoriten, keine Bewertung auf der Kachel, kein ⋮-Menü (Löschen bleibt langes Drücken), keine Bottom-Navigation, Indigo-Theme statt Violett. Keine Schnellfilter-Chips unter der Suche: Filter und Sortierung bleiben im Sheet (F1). – **umgesetzt** |

## Filter & Sortierung

| # | Art | Vorher | Jetzt | Entscheidung |
|---|---|---|---|---|
| F1 | anders | Eigene Seite mit „Anwenden“-Knopf; Zurück-Pfeil übernimmt die Änderungen ebenfalls | Bottom-Sheet; „Anwenden“ übernimmt, „×“ verwirft | behalten |
| F2 | anders | Typ: zwei Umschalter „Filme“/„Serien“ (beide an = alle) | Segmente „Alle / Filme / Serien“ | behalten |
| F3 | anders | **FSK als Logos** (farbig = aktiv, grau = aus) | FSK als Text-Chips „FSK 0“ … „FSK 18“ | **zurück** – **umgesetzt** |
| F4 | anders | Dauer-Regler 30–180 Min.; Verschieben schaltet automatisch auf „nur Filme“ | Gleicher Regler, ohne automatisches Umschalten | **zurück** – **umgesetzt** |
| F5 | anders | Mindestbewertung über **5 große Sterne** (halbe möglich) | Schieberegler 0–5 in 0,5-Schritten („ab 3,5“) | **zurück** – **umgesetzt** |
| F6 | anders | Feste deutsche Genre-Liste (15), anfangs 4 sichtbar | TMDB-Genre-Liste, Hauptgenres sichtbar, Rest über „Mehr anzeigen“ | behalten |
| F7 | anders | Sortieroption „Standard“; „Dauer“ setzt „nur Filme“ und lässt sich nicht als Standard speichern | Sechs Optionen ohne „Standard“; jede kann Standard werden | behalten |
| F8 | anders | Pfeil nach **unten** = aufsteigend | Pfeil nach **oben** = aufsteigend | behalten |
| F9 | anders | „Als Standard speichern“ gilt fürs Gerät | Gilt fürs Konto (Firestore), zusätzlich in den Einstellungen änderbar | **anpassen:** Standardsortierung gilt pro Gerät (nicht pro Konto) – **umgesetzt** |

**Neugestaltung des Filter-Sheets (2026-12-05):** Auf Wunsch des Nutzers im Stil der Startseite neu aufgebaut, in der kompakten Variante: Reiter „Filter (n)“ und „Sortierung“, je Filter eine Zeile mit aktuellem Wert, die sich einzeln aufklappt; unten „Zurücksetzen“ und „Anwenden“. Das Sheet bleibt (F1), statt „×“ verwerfen Herunterziehen oder Tippen neben das Sheet. FSK-Logos (F3), das automatische Umschalten auf „nur Filme“ (F4), F6, F7 und F9 gelten weiter. Abgelöst sind: der Dauer-Regler aus F4 (jetzt „bis 90 Min.“, „90–120 Min.“, „2–2,5 Std.“, „über 2,5 Std.“), die halben Sterne aus F5 (jetzt „ab ★ 3 / 3,5 / 4 / 4,5“ und „★ 5“), die Jahresfelder „Von/Bis“ (jetzt Jahrzehnte mit Mehrfachauswahl) und der Richtungsknopf aus F8 (erneutes Antippen der Sortierung dreht um; Pfeil nach oben = aufsteigend).

## Suche (jetzt „Entdecken“)

| # | Art | Vorher | Jetzt | Entscheidung |
|---|---|---|---|---|
| S1 | anders | Suchleiste in der AppBar, Suche erst bei „Enter“ mit Lade-Dialog | **Live-Suche beim Tippen** (300 ms Verzögerung), kein Dialog | ✅ gewünscht |
| S2 | anders | Startliste: beliebte Titel (gemischt) | „Beliebt“ mit Umschalter Filme/Serien | abgelöst: zufälliger großer Film und zwei Reihen (siehe Plan, 2026-12-05) |
| S3 | anders | Treffer: **rundes** Bild + Name | Poster/Foto, darunter „Film · 2023 · ★ 7,5“ bzw. „Person“ | **anpassen:** Darstellung bleibt, aber TMDB-Bewertung als 0–100 (z. B. „★ 79“) – **umgesetzt** |
| S4 | neu | – | Markierung „In Bibliothek“ bei Treffern, die schon gespeichert sind | **anpassen:** Etikett bleibt, aber grün hinterlegt – einheitlich mit der grünen Markierung im Personen-Karussell (P3) – **umgesetzt** – seit 2026-12-05 in Reihen und Treffern als grünes Leuchten, das Etikett nur noch beim großen Titel |

## Detailseite Film/Serie

| # | Art | Vorher | Jetzt | Entscheidung |
|---|---|---|---|---|
| D1 | anders | Oben großes Poster (volle Breite, 300 px) | Breites Szenenbild (16:9), darunter kleines Poster neben Titel und Metadaten | **zurück** – **umgesetzt** Neugestaltung: Poster randlos über die volle Breite, läuft unten in die Seite aus; Titel liegt auf dem Verlauf. |
| D2 | anders | **FSK als Logo** neben dem Titel (Tippen → Erklärung) | FSK als Text-Chip (Tippen → gleiche Erklärung) | **zurück** – **umgesetzt**; die Erklärung ist inzwischen ein Easter Egg (witziger Text je Altersstufe) |
| D3 | anders | Zeilen „Öffentliches Rating: 7.5“, „Jahr: …“, „Genre: Action, Drama“, „Dauer: 2 Std. 5 Min.“ | Chips „Film · 2023 · 125 Min.“, „★ TMDB 7,5“, Genres als Chips | **anpassen:** Chips bleiben, aber TMDB-Bewertung wieder als 0–100 (z. B. „79“ statt „7,9“) – **umgesetzt** Neugestaltung: Typ, Jahr, Dauer/Staffeln und Oscars bleiben Chips am Titel, die Genre-Chips stehen unter der Beschreibung; die Laufzeit steht wieder in Stunden und Minuten („30min“, „2h 20min“); die TMDB-Wertung (0–100) steht groß rechts neben dem Titel. |
| D4 | anders | Serien: **„Dauer: N Staffeln“** | Serien: Folgenlänge in Minuten, keine Staffelzahl | **zurück** – **umgesetzt** |
| D5 | anders | Oscars: **eine Oscar-Statue pro Gewinn** als Bild | Pokal-Symbol + „N Oscars“ | behalten |
| D6 | anders | Hinzufügen per **„+“-Button unten rechts** (verschwindet danach); Entfernen nur per Wischen in der Bibliothek | Knopfleiste: „Zur Bibliothek hinzufügen“/„Entfernen“, „Watchlist“, „Benachrichtigen“ | behalten Neugestaltung: „Zur Bibliothek hinzufügen“ als breiter Hauptknopf, nur solange der Titel nicht in der Bibliothek ist. Den Knopf „Aus Bibliothek entfernen“ gibt es nicht mehr; entfernt wird nur per langem Drücken in der Bibliothek (wie in der Alt-App nur dort). |
| D7 | anders | Glocke und Auge (Watchlist) als Symbole in der AppBar | Als beschriftete Knöpfe in der Knopfleiste | behalten Neugestaltung: Watchlist und Benachrichtigen als beschriftete Kacheln. |
| D8 | anders | Watchlist-Dialog: Liste antippen → hinzugefügt, Dialog schließt | Checkboxen je Liste (hinzufügen **und** entfernen), mehrere Listen möglich, „Neue Liste“ im Dialog | **zurück** – **umgesetzt**. Vorhandene Einträge sind mit einem Haken markiert. „Neue Liste“ legt die Liste an und fügt den Titel direkt hinzu. |
| D9 | anders | **Bewertung: 5 Sterne mit halben Sternen** (Tippen/Ziehen) | Nur ganze Sterne per Tippen; erneutes Tippen auf denselben Stern setzt 0. Halbe Werte werden nur angezeigt (z. B. aus migrierten Daten) | **zurück** – **umgesetzt** |
| D10 | anders | Beschreibung ohne Überschrift, ab ~300 Zeichen auf 5 Zeilen gekürzt, Tippen auf den Text klappt auf | Überschrift „Beschreibung“, ab 220 Zeichen auf 4 Zeilen, Knopf „Mehr anzeigen“ | behalten Neugestaltung: ohne Überschrift, sonst unverändert. |
| D11 | fehlt | **Trailer: Gerät drehen → eingebetteter Player startet im Vollbild**; Hinweis „Gerät rotieren“ + Knopf „YouTube“ | Nur Knopf „Trailer auf YouTube öffnen“ (öffnet YouTube-App/Browser). Der eingebettete Player (`youtube_player_flutter`) wurde in Phase 4 entfernt | **zurück** – **umgesetzt** Neugestaltung: kein Trailer-Knopf mehr, nur Drehen; der Drehhinweis bleibt. YouTube öffnet nur noch der Player bei einem Fehler. |
| D12 | anders | „Director: Name“ als Link über der Beschreibung | „Regie: Name“ als Link über der Besetzung | behalten Neugestaltung: Regie als antippbare Kachel unter Beschreibung und Genres. |
| D13 | anders | Besetzung mit **runden** Fotos, Name, Rolle | Rechteckige Fotos, Name, Rolle | behalten Neugestaltung: wieder **runde** Fotos (100 px). |
| D14 | anders | Anbieter: alle Logos (50 px) in einer Zeile, Tippen öffnet JustWatch-Seite | Gruppiert nach „Flatrate“, „Leihen“, „Kaufen“ (44 px), Hinweis „Streaming-Daten: JustWatch“, Link-Knopf | Pflicht (Attribution) Neugestaltung: „Verfügbar bei“ zeigt jeden Anbieter einmal als Kachel mit Angebotsart („Abo“, „Leihen“, „Kaufen“); Attribution darunter, „Alle Angebote“ öffnet die TMDB-Watch-Seite. |
| D15 | anders | „Das könnte dir gefallen:“ | „Ähnliche Titel“ | behalten Neugestaltung: wieder „Das könnte dir gefallen“, Titel im Poster. |
| D16 | neu | – | Fehlerkarte mit „Erneut versuchen“, wenn TMDB nicht lädt | behalten |

**Neugestaltung (2026-12-05):** Die Detailseite folgt einem dunklen, bildbetonten Entwurf, ohne die Entscheidungen mit „zurück“ oder „anpassen“ aufzugeben. Wo beide kollidieren, gelten diese Entscheidungen; Punkte mit „behalten“ durften dem Entwurf folgen. Änderungen stehen als „Neugestaltung“ in den Zeilen oben. Später ergänzt, ohne Vorbild in der Alt-App: Bildergalerie als Mosaik zwischen Besetzung und Empfehlungen mit Vollbildansicht. Nicht übernommen: Drehbuch (liefert der Detail-Request nicht), Stimmenzahl (nicht im Auszug), Abspielen-Knopf (es gibt nur Trailer).

## Person (Schauspieler/Regie)

| # | Art | Vorher | Jetzt | Entscheidung |
|---|---|---|---|---|
| P1 | anders | Großes Foto über die volle Breite | Kleines Foto links, Name und Lebensdaten rechts daneben | **zurück** – **umgesetzt** |
| P2 | anders | „Alter: 54“ bzw. „Verstorben am: …“ | „Geboren am … (54 Jahre)“ / „Gestorben am … (… Jahre)“ | behalten |
| P3 | anders | **Filmografie als horizontales Poster-Karussell; Titel aus der Bibliothek mit grünem Leuchtrahmen und grünem Haken**, zuerst einsortiert | Vertikale Liste (Poster, Titel, Typ · Jahr, Rolle); Titel aus der Bibliothek mit Etikett „In Bibliothek“ in Theme-Farbe (nicht grün), ebenfalls zuerst | **zurück** – **umgesetzt** |
| P4 | anders | Über „Director“ geöffnet: Überschrift „Directed:“, nur Regiearbeiten | Immer alle Arbeiten; Rolle „Regie“ steht am Eintrag | behalten |

## Watchlists

| # | Art | Vorher | Jetzt | Entscheidung |
|---|---|---|---|---|
| W1 | anders | Auge-Symbol öffnet **direkt die aktuelle Watchlist**; Wechsel über Dialog „Watchlist auswählen“ | Eigene Seite „Watchlists“ mit Chips zum Wechseln oben; Deep-Link je Liste | behalten |
| W2 | neu | – | Watchlist umbenennen | behalten |
| W3 | anders | Watchlist löschen: Dialog, danach Snackbar mit „undo“ | Dialog, **kein** Rückgängig | **zurück** – **umgesetzt** |
| W4 | anders | Eintrag entfernen: Wischen → **Bestätigungsdialog**, kein Rückgängig | Wischen, **kein Dialog**, Snackbar mit „Rückgängig“ | **zurück**, Rückgängig bleibt – **umgesetzt** Seit dem Cover-Raster (2026-12-05) per langem Drücken statt Wischen. |
| W5 | anders | Eintrag: **rundes** Cover + Titel | Poster, Titel, Typ, Pfeil | behalten |
| W6 | fehlt | Runterziehen zum Aktualisieren | Entfällt (live) | behalten (kein Pull-to-Refresh) |

## Einstellungen

| # | Art | Vorher | Jetzt | Entscheidung |
|---|---|---|---|---|
| E1 | anders | Theme per Dropdown („System/Light/Dark Theme“) | Segmente „System / Hell / Dunkel“ | behalten |
| E2 | neu | – | Standardansicht der Bibliothek, Standardsortierung + „aufsteigend“ | **anpassen:** Ansichts-Auswahl entfällt (B4); Standardsortierung bleibt, gilt pro Gerät (F9) – **umgesetzt** |
| E3 | fehlt | „Sync Movies“ (Passwort „1234“), „Lokale DB löschen“, „Duplikate löschen“ | Entfallen – keine lokale DB mehr, Auszüge frischt die App selbst auf | behalten |
| E4 | fehlt | „Notifications löschen“ (alle Alerts auf einmal) | Nur einzeln über die Detailseite | **zurück** – **umgesetzt**. Mit Rückfrage. Gelöscht werden alle Alerts des Kontos, also auch für andere Geräte; die Alt-App entfernte nur die des eigenen Geräts. |
| E5 | anders | Abmelden ohne Rückfrage | Rückfrage, falls Änderungen noch nicht beim Server sind | behalten |
| E6 | anders | Account löschen: nur Bestätigung | Passwort-Abfrage (Re-Auth) | behalten |
| E7 | anders | Credits: TMDB-Logo + Hinweis, Oscar-Daten | „Über“: TMDB, **JustWatch**, Oscar-Daten | Pflicht (Attribution) |

## Anmeldung

| # | Art | Vorher | Jetzt | Entscheidung |
|---|---|---|---|---|
| L1 | anders | Eine Seite mit **Bild** oben, E-Mail, Passwort, „Einloggen“, „Noch kein Konto? Registrieren“ | Getrennte Seiten Anmelden / Registrieren / Passwort vergessen, ohne Bild | **zurück** – **umgesetzt**. Der Link schaltet dieselbe Seite auf „Registrieren“ um (die Alt-App registrierte beim Antippen sofort). Passwort vergessen bleibt eine eigene Seite. |
| L2 | neu | – | Passwort-Zurücksetzen, E-Mail-Bestätigung nach Registrierung | behalten |

## Hinweise zur Umsetzung der „zurück“-Punkte

- **Bilder (D2, F3, L1):** FSK-Logos (farbig und `-bw`) und `login.png` wurden in Phase 4 gelöscht. Sie liegen noch im Tag `legacy-1.2.0` unter `assets/images/` und lassen sich von dort zurückholen.
- **Trailer per Drehen (D11):** Braucht wieder einen eingebetteten YouTube-Player (früher `youtube_player_flutter`, in Phase 4 entfernt). Die Detailseite verwendet `youtube_player`. [ADR-0021](adr/0021-youtube-trailer-player.md)
- **Staffelzahl (D4):** TMDB liefert `number_of_seasons` mit dem Detail-Request. Soll die Zahl auch in Liste, Filter und Sortierung erscheinen, braucht der gespeicherte Auszug ein neues Feld. Dann ändern sich Datenmodell, Rules mit Rules-Tests und ein ADR.
- **TMDB-Bewertung 0–100 (D3, S3):** Nur die Anzeige ändert sich (Wert × 10, gerundet, wie in der Alt-App). Gespeichert, sortiert und gefiltert wird weiter mit 0–10. Ein gemeinsamer Formatierer für beide Screens.
- **Halbe Sterne (D9, F5):** Datenmodell und Rules erlauben Werte von 0 bis 5 bereits. Nur die Eingabe fehlt.
- **Grünes Karussell (P3):** Die Reihenfolge „Bibliothek zuerst“ gibt es schon. Neu sind nur die Darstellung und die grüne Markierung.
- **Rückfragen (B7, W4):** Bestätigungsdialog vor dem Wischlöschen. Rückgängig bleibt zusätzlich.

- **Nur Raster (B4):** Listenansicht, Umschalter und `LibraryViewMode` (Gerät, Einstellungen) entfallen. Wischlöschen gab es bisher nur in der Liste – im Raster braucht Löschen mit Rückfrage (B7) eine eigene Geste (z. B. langes Drücken) oder bleibt auf der Detailseite. In der Bibliotheks-Session klären. **Geklärt:** Langes Drücken auf ein Cover öffnet die Rückfrage.
- **Sortierung pro Gerät (F9):** `settings.defaultSort`/`ascending` liegen heute in Firestore (`users/{uid}`, Rules, Alt-Prefs-Übernahme nach ADR-0015). Der Umzug in die Geräte-Einstellungen ändert Datenmodell und Rules → ADR, Rules-Tests, Doku 03/04/06. `currentWatchlistId` bleibt im Konto.
- **Grün einheitlich (S4, P3):** `LibraryMembershipBadge` in `lib/shared/widgets` stellt Etikett und Haken mit derselben kontrastreichen Grün-Palette bereit. Die Helligkeit des Themes bestimmt Vorder- und Hintergrund. Der Posterrahmen übernimmt die Akzentfarbe des Hakens. **Abgelöst (P3):** Die Personenseite zeigt statt Rahmen und Haken ein weiches Leuchten (`LibraryGlow`) in einem Raster; Entdecken nutzt dasselbe Leuchten, das Etikett steht nur noch beim großen Titel.

## Vorgaben für die Umsetzung

- **Nicht kopieren, sauber neu bauen:** Die Alt-App ist nur Vorbild für Verhalten und Optik. Umgesetzt wird nach der Zielarchitektur ([02](architecture/02-structure-and-layers.md)): Riverpod-Provider, kein `BuildContext` unter der Presentation, Texte aus ARB, Widgets in `lib/shared` wiederverwenden, Tests für jedes geänderte Verhalten.
- **Doku pflegen:** Betroffene Architektur-Dokumente, ADRs (neue Abhängigkeit, Datenmodell), Refactoring-Plan und diese Liste (Entscheidung → „umgesetzt“) im selben PR aktualisieren.
- **Schritt für Schritt, je Screen eine Session** auf eigenem Branch `refactor/ui-<screen>`:

| Session | Punkte |
|---|---|
| Bibliothek + Filter | B4, B5, B7, F3, F4, F5, F9 (mit E2) |
| Detailseite | A3, D1, D2, D3, D4, D8, D9, D11 |
| Person + Entdecken | P1, P3, A3, S3, S4 (gemeinsame Grün-Markierung) |
| Watchlists | W3, W4 |
| Einstellungen + Login | E4, L1 (E2 nach der Bibliotheks-Session) |

Reihenfolge: Bibliothek zuerst (F9/E2 ändern Datenmodell), Person + Entdecken vor oder nach der Detailseite. Gemeinsame Dateien (ARB, Router, `lib/shared`) bei parallelen Sessions abstimmen.

> **Hinweis (2026-12-06):** Die Snackbars mit „Rückgängig“ (B7, W3, W4) sind durch Undo-Kachel und Hinweiskarte ersetzt, siehe [ADR-0024](adr/0024-rueckmeldungen-ohne-snackbar.md).
