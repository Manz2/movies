# ADR-0002: Firestore statt Realtime Database

- **Status:** angenommen
- **Datum:** 2026-12-05

## Kontext
Die App speichert Nutzerdaten in der Firebase Realtime Database (RTDB). Beim Start wird der komplette Filmbaum eines Nutzers geladen; Delta-Synchronisation gibt es nicht. Die Security Rules sind vollständig offen. Für Offline-Nutzung wurde zusätzlich ein lokaler JsonStore gepflegt, was Inkonsistenzen und Wartezeiten verursacht.

## Entscheidung
Nutzerdaten wandern nach **Cloud Firestore** (Standort `europe-west3`/`eur3`) mit aktivierter Offline-Persistenz und Schema `users/{uid}/…` ([Datenmodell](../architecture/03-data-model.md)). Die Migration erfolgt einmalig per Admin-Script; die RTDB wird nach einer Übergangsfrist abgeschaltet.

## Betrachtete Alternativen
- **RTDB behalten** – kein Migrationsaufwand, aber Offline-Cache und Delta-Sync müssten selbst gebaut werden; schwächere Abfragen und Rules-Validierung.
- **Eigenes Backend** – volle Kontrolle, aber Betriebsaufwand unverhältnismäßig für die App-Größe.

## Konsequenzen
- Positiv: eingebauter Offline-Cache mit Delta-Updates, Latency-Compensation, feingranulare Rules mit Feldvalidierung, Collection-Group-Abfragen für die Cloud Function.
- Negativ: Migrationsscript und Übergangsphase nötig; Abrechnung pro Dokument-Read (ein Re-Listen nach > 30 min Trennung liest alle Dokumente erneut – bei der erwarteten Nutzerzahl unkritisch).
- Folgearbeiten: Migrationsscript mit Dry-Run, Rules-Tests, Abschaltung der RTDB.
