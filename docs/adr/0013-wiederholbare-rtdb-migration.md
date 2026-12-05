# ADR-0013: Wiederholbare RTDB-Migration vor dem ersten Release

- **Status:** angenommen
- **Datum:** 2026-12-05

## Kontext

Die App-Store-Version schreibt weiterhin in die RTDB. Zwischen zwei Migrationsläufen können Nutzer Daten anlegen, ändern oder löschen. Die alten Top-Level-Knoten `junk`, `movies` und `watchlists` haben keine verlässlich zuordenbare UID und sind seit Phase 0 für Clients gesperrt. [ADR-0011](0011-neue-app-ersetzt-alt-app-ab-phase-1.md) sieht den letzten Lauf direkt vor dem ersten Release vor.

## Entscheidung

- Die Migration übernimmt Daten ausschließlich aus `users/{uid}`. Sie zählt die drei alten Top-Level-Knoten im Bericht und belässt sie bis Phase 4 in der RTDB. In Phase 4 werden sie beim Abschalten der RTDB entfernt.
- Titel erhalten deterministische MediaRef-IDs. Watchlists behalten den RTDB-Pfadschlüssel, damit lokale Einstellungen auf dieselbe Liste zeigen können.
- Jeder importierte Firestore-Datensatz erhält einen Herkunftsnachweis in `users/{uid}/_rtdbMigration`. Datensatz und Nachweis werden gemeinsam geschrieben oder gelöscht. Ein erneuter Lauf übernimmt Änderungen und entfernt fehlende, zuvor importierte Datensätze. Bei ungültigen Quellzeilen werden fehlende Zieldokumente des betroffenen Nutzers vorsorglich behalten. Bei ungültigen Nutzerknoten gilt der Löschstopp für den gesamten Lauf.
- Die RTDB ist bis zum letzten Lauf die Quelle für die importierten Felder. Migrationsläufe erfolgen seriell vor der Freigabe der neuen App. Firestore-Dokumente im selben Zielpfad werden beim Import durch die RTDB-Fassung ersetzt.

## Betrachtete Alternativen

- Reine Upserts lassen entfernte Titel, Listen und Alerts in Firestore zurück.
- Vollständiger Ersatz der Firestore-Nutzerbäume würde auch Einstellungen und ausschließlich in Firestore angelegte Dokumente entfernen.
- Übernahme alter Top-Level-Daten unter einer geratenen UID würde die Mandantentrennung verletzen.

## Konsequenzen

Die Migration liest die RTDB und schreibt ausschließlich nach Firestore. Der Dry-Run zeigt geplante Upserts, Löschungen und vorsorglich beibehaltene Dokumente. Der Herkunftsnachweis ist nur für Admin-Zugriffe sichtbar und wird bei Account-Löschung mit entfernt. In Phase 4 kann er nach Abschluss der Übergangszeit bereinigt werden. Ablauf und Mapping stehen unter [Umgebung und CI](../architecture/08-environments-config-ci.md#rtdb-migration) und [Datenmodell](../architecture/03-data-model.md#migration-aus-der-realtime-database).
