# 06 – Sicherheit & Multi-Tenancy

> **Status:** geplant

## Mandantentrennung
Jeder Nutzer ist ein Mandant. Alle Daten liegen unter `users/{uid}/…`; es gibt keine geteilten Collections, in die Clients schreiben. Die Trennung wird auf drei Ebenen durchgesetzt:

| Ebene | Mechanismus |
|---|---|
| Server | Firestore Security Rules: Zugriff nur bei `request.auth.uid == uid` |
| Client-State | Alle nutzerbezogenen Provider hängen von `currentUidProvider` ab und werden bei UID-Wechsel neu aufgebaut |
| Gerät | Logout leert den Firestore-Offline-Cache (`clearPersistence()`) |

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

Die Realtime Database wird bis zur Abschaltung ebenfalls auf `auth.uid === $uid` beschränkt (Phase 0 des Plans).

## Login, Logout, Nutzerwechsel
- **Login/Registrierung:** E-Mail + Passwort. Nach der Registrierung muss die E-Mail bestätigt werden; der Router lässt unbestätigte Nutzer nur auf `/verify-email`. Bestandsnutzer werden einmalig zur Bestätigung aufgefordert, aber nicht ausgesperrt.
- **Passwort vergessen:** `sendPasswordResetEmail`.
- **Logout-Ablauf:** (1) FCM-Token dieses Geräts aus allen `alerts` des Nutzers entfernen, (2) Listener schließen, (3) `FirebaseFirestore.clearPersistence()`, (4) `signOut()`, (5) Crashlytics-User-ID zurücksetzen. Geräte-Einstellungen bleiben erhalten.

## Account-Löschung
- Der Client verlangt eine erneute Anmeldung (Re-Auth) und ruft nur `user.delete()` auf.
- Die Cloud Function `onUserDeleted` löscht `users/{uid}` **rekursiv** (Firestore löscht Subcollections nicht automatisch) und während der Übergangszeit die RTDB-Daten. Damit ist die Löschung auch bei Verbindungsabbruch auf dem Gerät vollständig (DSGVO).

## App Check
`firebase_app_check` mit Play Integrity (Android) bzw. App Attest (iOS), Debug-Provider für Entwicklung und Emulator. Schützt Firestore und Functions davor, dass jemand mit einem gültigen Account per Skript an der App vorbei Last und Kosten erzeugt. Einführung zuerst im **Monitoring-Modus**, Erzwingen erst, wenn die Metriken nur noch verifizierte Anfragen zeigen.

## Secrets & Schlüssel
- Firebase-Konfiguration (`firebase_options_*.dart`, `google-services.json`, `GoogleService-Info.plist`) ist kein Geheimnis; Schutz erfolgt über Rules und App Check.
- Der TMDB-API-Key kommt per `--dart-define-from-file` aus `env/<env>.json` (gitignored) und ist im App-Binary auslesbar – bewusst akzeptiert ([ADR-0005](../adr/0005-tmdb-key-im-client.md)).
- Der TMDB-Key der Cloud Functions liegt als Secret im Functions-Environment, nie im Repo.

## Datenschutz
- Datenhaltung in `europe-west3` (Firestore und Functions).
- Gespeicherte personenbezogene Daten: E-Mail (Auth), FCM-Tokens, Bibliothek/Watchlists/Bewertungen. Die Datenschutzerklärung muss diese Punkte abdecken.
