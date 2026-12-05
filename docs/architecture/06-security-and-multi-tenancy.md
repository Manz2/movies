# 06 – Sicherheit & Multi-Tenancy

> **Status:** in Umsetzung – RTDB-Rules umgesetzt (Phase 0). App Check, `currentUidProvider` und Crashlytics-User-ID umgesetzt (Phase 1). App-seitige Firestore-Mandantentrennung getestet (Phase 2b). Der vollständige Logout-Ablauf folgt in Phase 3.

## Mandantentrennung
Jeder Nutzer ist ein Mandant. Alle Daten liegen unter `users/{uid}/…`; es gibt keine geteilten Collections, in die Clients schreiben. Die Trennung wird auf drei Ebenen durchgesetzt:

| Ebene | Mechanismus |
|---|---|
| Server | Firestore Security Rules: Zugriff nur bei `request.auth.uid == uid` |
| Client-State | Alle nutzerbezogenen Provider hängen von `currentUidProvider` ab. Ohne UID gibt es keine Firestore-Listener. Streams sind pro UID instanziiert. |
| Gerät | Logout leert den Firestore-Offline-Cache (`clearPersistence()`) |

Der Flutter-Provider-Test wechselt bei laufenden Abonnements von A direkt zu B. Bibliothek, Bibliothekseintrag, Watchlists, Items, Alerts und Settings liefern B ausschließlich B-Daten. Die App bindet den Alt-Prefs-Import lokal an das erste Konto mit importierbaren Werten. [ADR-0015](../adr/0015-alt-prefs-einmal-pro-geraet-uebernehmen.md)

## Security Rules (Firestore)
Grundgerüst (`firestore.rules`):
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function isOwner(uid) { return request.auth != null && request.auth.uid == uid; }

    match /users/{uid} {
      allow read, write: if isOwner(uid);
      match /{document=**} {
        allow read, write: if isOwner(uid);
      }
    }
  }
}
```
Ergänzt um Feldvalidierung je Collection (Typen, erlaubte Felder, `privateRating` im Bereich 0–5, Doc-ID passt zu `type`/`tmdbId`). Rules werden mit `@firebase/rules-unit-testing` gegen den Emulator getestet (fremde UID, nicht eingeloggt, ungültige Felder → abgelehnt).

## Realtime Database (Übergangszeit)
**Umgesetzt (Phase 0, 2026-12-05):** `database.rules.json` erlaubt Lesen und Schreiben nur unter `users/{uid}` für den eingeloggten Nutzer selbst; alles andere ist gesperrt. Tests: `functions/test/rules/rtdb.rules.test.mjs`, Ausführung mit `npm --prefix functions run test:rules` (Database-Emulator, Projekt `demo-movies`). Die Cloud Function nutzt das Admin-SDK und ist von den Rules nicht betroffen.

## Login, Logout, Nutzerwechsel
- **Login/Registrierung:** E-Mail + Passwort. Nach der Registrierung muss die E-Mail bestätigt werden; der Router lässt unbestätigte Nutzer nur auf `/verify-email`. Bestandsnutzer werden einmalig zur Bestätigung aufgefordert, aber nicht ausgesperrt.
- **Passwort vergessen:** `sendPasswordResetEmail`.
- **Logout-Ablauf:** (1) FCM-Token dieses Geräts aus allen `alerts` des Nutzers entfernen, (2) Listener schließen, (3) `FirebaseFirestore.clearPersistence()`, (4) `signOut()`, (5) Crashlytics-User-ID zurücksetzen. Geräte-Einstellungen bleiben erhalten.

## Account-Löschung
- Der Client verlangt eine erneute Anmeldung (Re-Auth) und ruft nur `user.delete()` auf.
- Die Cloud Function `onUserDeleted` löscht `users/{uid}` **rekursiv** (Firestore löscht Subcollections nicht automatisch) und während der Übergangszeit die RTDB-Daten. Damit ist die Löschung auch bei Verbindungsabbruch auf dem Gerät vollständig (DSGVO).

## App Check
`firebase_app_check` mit Play Integrity (Android) bzw. App Attest (iOS; Entitlement `com.apple.developer.devicecheck.appattest-environment = production` in `Runner.entitlements`, Fähigkeit *App Attest* an der App-ID `com.movies2.ios`) – beide so in der Konsole registriert, Debug-Provider für Debug-Builds (Debug-Token des eigenen Geräts in der Konsole registrieren, siehe [Umgebung](08-environments-config-ci.md#app-check-in-debug-builds)). Aktiviert in `bootstrap.dart` seit Phase 1. Schützt Firestore und Functions davor, dass jemand mit einem gültigen Account per Skript an der App vorbei Last und Kosten erzeugt. Einführung zuerst im **Monitoring-Modus**, Erzwingen erst, wenn die Metriken nur noch verifizierte Anfragen zeigen.

## Secrets & Schlüssel
- Firebase-Konfiguration (`firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`) ist kein Geheimnis; Schutz erfolgt über Rules und App Check.
- Der TMDB-API-Key kommt per `--dart-define-from-file` aus `env/app.json` (gitignored) und ist im App-Binary auslesbar – bewusst akzeptiert ([ADR-0005](../adr/0005-tmdb-key-im-client.md)).
- Der TMDB-Key der Cloud Functions liegt in `functions/.env` (gitignored, wird beim Deploy übertragen), nie im Repo; ohne Key bricht `checkAvailability` den Lauf ab ([Details](08-environments-config-ci.md)). Der Umstieg auf den Secret Manager ist offen.

## Datenschutz
- Datenhaltung in `europe-west3` (Firestore und Functions).
- Gespeicherte personenbezogene Daten: E-Mail (Auth), FCM-Tokens, Bibliothek/Watchlists/Bewertungen. Die Datenschutzerklärung muss diese Punkte abdecken.
