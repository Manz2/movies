# 06 – Sicherheit & Multi-Tenancy

> **Status:** umgesetzt – RTDB-Rules (Phase 0) und RTDB-Schreibschutz in Prod, App Check und Crashlytics-User-ID (Phase 1), Firestore-Rules und serverseitige Account-Löschung in Prod (Phase 2a), Mandantentrennung und Rules-Prüfung der Eltern-Watchlist (Phase 2b), Auth-Screens, Re-Auth und `signOut()` (Phase 3.1), UID-gebundener Library-Filter- und Undo-Zustand (Phase 3.2) sowie UID-gebundene Title-Aktionen, Auszug-Abgleich und Alert-Toggle (Phase 3.3) sowie vollständiger Logout und Account-Löschung in Settings (Phase 3) umgesetzt. Logout und Account-Löschung sind auf einem Gerät geprüft. Rules für `settings` ohne Pflicht-Sortierfelder ([ADR-0020](../adr/0020-standardsortierung-pro-geraet.md)) sind im Emulator getestet und seit 2026-12-06 in Prod. „Alle Benachrichtigungen löschen“ in den Einstellungen umgesetzt (UI-Abgleich), ohne Rules-Änderung.

## Mandantentrennung
Jeder Nutzer ist ein Mandant. Alle Daten liegen unter `users/{uid}/…`; es gibt keine geteilten Collections, in die Clients schreiben. Die Trennung wird auf drei Ebenen durchgesetzt:

| Ebene | Mechanismus |
|---|---|
| Server | Firestore Security Rules: Zugriff nur bei `request.auth.uid == uid` |
| Client-State | Alle nutzerbezogenen Provider hängen von `currentUidProvider` ab. Ohne UID gibt es keine Firestore-Listener. Streams sind pro UID instanziiert. |
| Gerät | Logout leert den Firestore-Offline-Cache (`clearPersistence()`) |

Der Flutter-Provider-Test wechselt bei laufenden Abonnements von A direkt zu B. Bibliothek, Bibliothekseintrag, Watchlists, Items, Alerts und Settings liefern B ausschließlich B-Daten. Auch Such-, Filter-, Sortier- und offene Undo-Zustände der Bibliothek hängen an `currentUidProvider` und werden bei Abmeldung oder Kontowechsel verworfen, sodass ein offenes Undo nach dem Wechsel keinen Schreibvorgang für das neue Konto auslöst. Die App bindet den Import der Alt-Watchlist lokal an das erste Konto, für das einer vorliegt. Die Standardsortierung ist eine Geräte-Einstellung ohne Nutzerdaten und gilt für alle Konten des Geräts ([ADR-0020](../adr/0020-standardsortierung-pro-geraet.md)). [ADR-0015](../adr/0015-alt-prefs-einmal-pro-geraet-uebernehmen.md)

## Security Rules (Firestore)
[`firestore.rules`](../../firestore.rules) erlaubt Zugriff auf `users/{uid}`, `library`, `watchlists`, `watchlists/{id}/items` und `alerts` nur bei `isOwner(uid)`. Unbekannte Pfade einschließlich `_rtdbMigration` sind für Clients gesperrt. Collection-Abfragen bleiben auf die eigene UID begrenzt.

Beim Anlegen und Ändern prüfen die Rules Pflichtfelder, erlaubte Felder und deren Typen gemäß [Datenmodell](03-data-model.md#firestore-schema). `privateRating` liegt zwischen 0 und 5. Die Titel-Doc-ID muss zu `type` und `tmdbId` passen. `genreIds` ist eine Liste aus höchstens 10 positiven Ganzzahlen. Eine feste Liste bekannter TMDB-Genre-IDs gibt es bewusst nicht, damit ein neues TMDB-Genre keine Schreibzugriffe blockiert. `tokens` akzeptiert nicht-leere Strings ohne Leerraum und erlaubt als Ergebnis eines Token-Entfernens auch eine leere Liste.

In `users/{uid}.settings` ist kein Feld Pflicht. `defaultSort` und `ascending` sind Altfelder: Die Rules erlauben sie weiter mit gültigem Typ, sonst ließe sich ein bestehendes Dokument nicht mehr ändern. [ADR-0020](../adr/0020-standardsortierung-pro-geraet.md)

Bei Create und Update eines Watchlist-Items prüfen die Rules zusätzlich per `exists()`, ob `users/{uid}/watchlists/{watchlistId}` existiert. Eigentümer dürfen verwaiste Items weiterhin lesen und löschen, damit die Bereinigung nach dem Löschen der Watchlist wiederholbar bleibt.

Die [Teststrategie](09-testing.md#ausführen) beschreibt die Emulator-Tests. Der erste Deploy setzt zusätzlich einen Vergleich mit den aktiven Prod-Rules voraus. Siehe [Umgebung und CI](08-environments-config-ci.md#deploy-der-firestore-rules).

## Realtime Database (Übergangszeit)
**Phase 0:** Angemeldete Nutzer durften nur ihren eigenen Teilbaum unter `users/{uid}` lesen und schreiben.

**Seit 2026-12-05 in Prod:** `database.rules.json` erhält den Lesezugriff auf den eigenen Teilbaum und sperrt alle Client-Schreibzugriffe. Der Regelsatz wurde während Phase 3 vor dem ersten Release aktiviert. Das Admin SDK behält den Zugriff für die Migration und die serverseitige Account-Löschung. Der [RTDB-Regeltest](../../functions/test/rules/rtdb.rules.test.mjs) prüft den Lesezugriff sowie abgewiesene Schreibzugriffe im Demo-Emulator. [Runbook](08-environments-config-ci.md#rtdb-schreibschutz-beim-release)

## Login, Logout, Nutzerwechsel
- **Login/Registrierung:** E-Mail und Passwort. Die App versendet nach der Registrierung eine Bestätigungsmail und hält das auf dieser Installation registrierte Konto bis zur Bestätigung auf `/verify-email`. Bei einem unbestätigten Konto ohne lokalen Registrierungseintrag zeigt die App den überspringbaren Hinweis einmal pro UID und Installation. Der Screen speichert die Anzeige im ersten Frame, der ihn zeigt. Die Verifizierung ist eine Router-Regel der App. Firestore autorisiert weiterhin anhand der UID. [ADR-0017](../adr/0017-geraetelokale-email-verifizierung.md)
- **Passwort vergessen:** `sendPasswordResetEmail`.
- **Alle Benachrichtigungen löschen:** Löscht nur Dokumente unter `users/{uid}/alerts` des Kontos, für das die Rückfrage bestätigt wurde (UID-Prüfung vor und nach dem Dialog). Die bestehende `delete`-Regel für den Eigentümer genügt.
- **Abmelden:** „Abmelden“ auf `/verify-email` ruft `AuthRepository.signOut()` auf. Der Auth-Stream aktualisiert Router, UID und die bestehende Crashlytics-Synchronisierung.
- **Vollständiger Logout (Settings, `AccountActions`):** (1) ausstehende Schreibvorgänge abwarten und das FCM-Token dieses Geräts aus allen `alerts` des Nutzers entfernen, (2) Listener schließen (`sessionClosingProvider` setzt `currentUidProvider` auf `null`), (3) Firestore beenden und `clearPersistence()`, (4) `AuthRepository.signOut()`, (5) die Crashlytics-User-ID folgt `currentUidProvider`. Bestätigt der Server Schritt 1 nicht innerhalb von 10 Sekunden, meldet die App nur nach ausdrücklicher Bestätigung ab; das Token bleibt dann in den Alerts. Geräte-Einstellungen bleiben erhalten. [ADR-0018](../adr/0018-abmelden-nur-nach-serverabgleich.md)

## Account-Löschung
- Settings fragt das Passwort ab, meldet mit `reauthenticate(uid: ..., password: ...)` erneut an und löst die Löschung über `deleteAccount(uid)` (`user.delete()`) aus. Beide Aufrufe prüfen das aktive Konto. Danach leert die App den Offline-Cache; ein falsches Passwort ändert nichts.
- Der Firebase-Auth-Trigger `onUserDeleted` (1st gen, `europe-west3`) löscht `users/{uid}` in Firestore rekursiv und während der Übergangszeit denselben Nutzerknoten in der RTDB. Ein fehlgeschlagener Teilschritt löst einen Retry aus. Die Löschung kann beide Schritte wiederholen.
- Administrative Account-Löschungen einzeln ausführen. Die Admin-SDK-Methode `deleteUsers()` für mehrere Accounts löst keine einzelnen Auth-Löschereignisse aus.

## App Check
`firebase_app_check` mit Play Integrity (Android) bzw. App Attest (iOS; Entitlement `com.apple.developer.devicecheck.appattest-environment = production` in `Runner.entitlements`, Fähigkeit *App Attest* an der App-ID `com.movies2.ios`) – beide so in der Konsole registriert, Debug-Provider für Debug-Builds (Debug-Token des eigenen Geräts in der Konsole registrieren, siehe [Umgebung](08-environments-config-ci.md#app-check-in-debug-builds)). Aktiviert in `bootstrap.dart` seit Phase 1. Schützt Firestore und Functions davor, dass jemand mit einem gültigen Account per Skript an der App vorbei Last und Kosten erzeugt. App Check läuft im **Monitoring-Modus** und wird bewusst nicht erzwungen (Entscheidung vom 2026-12-06): Die Metriken dienen nur der Beobachtung, Anfragen ohne Token werden nicht abgewiesen.

## Secrets & Schlüssel
- Firebase-Konfiguration (`firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`) ist kein Geheimnis; Schutz erfolgt über Rules und App Check.
- Der TMDB-API-Key kommt per `--dart-define-from-file` aus `env/app.json` (gitignored) und ist im App-Binary auslesbar – bewusst akzeptiert ([ADR-0005](../adr/0005-tmdb-key-im-client.md)).
- Der TMDB-Key der Cloud Functions liegt in `functions/.env` (gitignored, wird beim Deploy übertragen), nie im Repo; ohne Key bricht `checkAvailability` den Lauf ab ([Details](08-environments-config-ci.md)). Der Umstieg auf den Secret Manager ist offen.

## Datenschutz
- **KI-Suche (umgesetzt, noch nicht deployt):** Der Suchtext geht an Google (Vertex AI), die UID nicht; es werden keine Suchtexte gespeichert. Details und Tageslimit: [11 – KI-Suche](11-ai-search.md#datenschutz).
- Datenhaltung in `europe-west3` (Firestore und Functions).
- Gespeicherte personenbezogene Daten: E-Mail (Auth), FCM-Tokens, Bibliothek/Watchlists/Bewertungen. Die Datenschutzerklärung muss diese Punkte abdecken.
