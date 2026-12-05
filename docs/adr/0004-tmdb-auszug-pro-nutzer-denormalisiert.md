# ADR-0004: TMDB-Auszug pro Nutzer denormalisiert speichern

- **Status:** angenommen
- **Datum:** 2026-12-05

## Kontext
Die Bibliotheksliste braucht für Anzeige, Filter und Sortierung TMDB-Daten zu **allen** Titeln gleichzeitig (Titel, Poster, Jahr, Laufzeit, Genres, FSK, Public Rating). Die alte App speicherte komplette TMDB-Datensätze inkl. Schauspieler dauerhaft. Die TMDB-Nutzungsbedingungen erlauben Caching nur bis zu 6 Monate.

## Entscheidung
Jeder Bibliothekseintrag enthält einen **schlanken TMDB-Auszug** (`summary`, ~300 Byte) mit Zeitstempel `tmdbFetchedAt`. Bilder als Pfad, Genres als IDs. Beschreibung, Cast, Trailer, Provider und Empfehlungen werden nicht gespeichert. Der Auszug wird beim Öffnen der Detailseite und durch den `StaleSummaryRefresher` (Grenze 150 Tage) aufgefrischt, sodass kein Auszug älter als 6 Monate wird ([Externe Dienste](../architecture/05-external-services.md#tmdb-nutzungsbedingungen)).

## Betrachtete Alternativen
- **Nur Nutzerdaten speichern, alles live laden** – regelkonform ohne Auffrischung, aber N Requests beim Öffnen der Liste und kein Filtern offline.
- **Gemeinsamer Katalog `titles/{mediaKey}` für alle Nutzer** – keine Duplikate, aber zusätzliche Reads/Joins für die Liste; erst sinnvoll, wenn die Auffrischung zentral per Cloud Function erfolgen soll.
- **Auszug nur lokal pro Gerät cachen** – neue Geräte bräuchten wieder N Requests; erfordert eigene lokale Persistenz.

## Konsequenzen
- Positiv: Liste und Filter sofort und offline verfügbar; ~10× kleinere Dokumente als bisher; regelkonform durch `tmdbFetchedAt`.
- Negativ: Werte wie das Public Rating können bis zur nächsten Auffrischung leicht veralten; derselbe Titel liegt bei mehreren Nutzern mehrfach vor (bewusst akzeptiert).
