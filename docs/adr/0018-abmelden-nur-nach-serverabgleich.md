# ADR-0018: Abmelden erst nach Serverabgleich, sonst nur auf Bestätigung

- **Status:** angenommen
- **Datum:** 2026-12-05

## Kontext
Der [vollständige Logout](../architecture/06-security-and-multi-tenancy.md#login-logout-nutzerwechsel) entfernt das FCM-Token dieses Geräts aus allen Alerts und leert den Firestore-Offline-Cache. Die App schreibt offline-first ([ADR-0016](0016-offline-schreibpfade.md)): Ein Schreib-Future endet erst mit der Server-Bestätigung, und `clearPersistence()` verwirft alles, was noch in der Queue liegt. `clearPersistence()` ist außerdem nur bei beendeter Firestore-Instanz erlaubt, während nutzerbezogene Provider noch Listener halten.

## Entscheidung
- Vor dem Abmelden wartet die App höchstens 10 Sekunden auf `waitForPendingWrites()` und auf die Entfernung des Tokens. Die Alerts dafür werden mit `Source.server` gelesen, damit offline nichts in die Queue gelangt.
- Gelingt das nicht, bleibt die Sitzung bestehen. Erst nach ausdrücklicher Bestätigung („Trotzdem abmelden“) meldet die App ohne Abgleich ab.
- `sessionClosingProvider` setzt `currentUidProvider` auf `null`, solange der Cache geleert wird. Alle nutzerbezogenen Provider beenden dadurch ihre Listener, ohne eigene Logout-Logik zu brauchen. Die UID wird erst wieder freigegeben, wenn der Auth-Stream die Abmeldung gemeldet hat.
- Danach folgen `terminate()`, `clearPersistence()` und `signOut()`. Die Account-Löschung nutzt denselben Ablauf nach Re-Authentifizierung und `user.delete()`, ohne Token-Abgleich, weil `onUserDeleted` die Alerts löscht.
- Scheitert das Leeren des Caches, wird der Fehler gemeldet und trotzdem abgemeldet.

## Betrachtete Alternativen
- **Ohne Abgleich abmelden.** Offline gingen Bewertungen und Listen unbemerkt verloren, und das Gerät bekäme weiter Pushes für das alte Konto.
- **Offline gar nicht abmelden lassen.** Ein Gerät ohne Netz oder ohne abrufbares FCM-Token ließe sich nicht abmelden.
- **Cache behalten.** Die Daten des alten Kontos blieben auf dem Gerät.

## Konsequenzen
- Positiv: Keine stillen Datenverluste; Token und lokale Daten sind nach einem regulären Logout entfernt.
- Negativ: Nach „Trotzdem abmelden“ bleibt das Token in den Alerts. `checkAvailability` entfernt es nur, wenn FCM es als ungültig meldet.
- Das Abmelden auf `/verify-email` ruft weiterhin nur `signOut()` auf.
- `terminate()` und `clearPersistence()` sind in Tests ersetzt (`FirestoreSession`) und auf einem Gerät zu prüfen.
