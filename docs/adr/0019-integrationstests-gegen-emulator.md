# ADR-0019: Integrationstests gegen den Emulator mit eigener Firebase-App

- **Status:** angenommen; der Codemagic-Workflow `integration` ist durch [ADR-0023](0023-ci-auf-github-actions-ios-release-bei-codemagic.md) abgelöst
- **Datum:** 2026-12-05

## Kontext
Phase 4 verlangt einen End-to-End-Test in der CI. Es gibt nur Prod ([ADR-0009](0009-nur-prod-umgebung.md)), und die nativen Konfigurationsdateien der App zeigen auf `movies-1430c`. Der Test darf weder Prod noch TMDB erreichen.

## Entscheidung
- Neue Entwicklungsabhängigkeit `integration_test` (Teil des Flutter-SDK).
- Der Test legt eine eigene Firebase-App `integration` im Demo-Projekt `demo-movies` an, verbindet sie mit dem Auth- und Firestore-Emulator und ersetzt `firebaseAuthProvider` und `firestoreProvider`. Die Standard-App initialisiert er nicht.
- TMDB, Push, Messaging-Token und Crashlytics-User-ID werden per Provider-Override ersetzt. Der Test startet `App`, nicht `bootstrap()`.
- Eigener Codemagic-Workflow `integration` (PR mit Ziel `main`) auf einem iOS-Simulator, getrennt von `checks`.
- Das Android-Debug-Manifest erlaubt Klartext-HTTP, damit die SDKs die Emulatoren erreichen.

## Betrachtete Alternativen
- **Standard-App auf die Emulatoren umbiegen** – ein vergessener Emulator-Aufruf träfe Prod.
- **Emulator-Schalter in `bootstrap()`** – Testcode in der ausgelieferten App.
- **Schritt in `checks`** – der Simulator-Build verlängert jeden Prüflauf, auch bei Push auf `main`.

## Konsequenzen
- Positiv: Der Test kann Prod nicht erreichen und läuft ohne TMDB-Key.
- Negativ / Risiken: `bootstrap()`, App Check, Crashlytics und Messaging deckt der Test nicht ab. Release-Builds bleiben von der Manifest-Änderung unberührt; Debug-Builds erlauben Klartext-HTTP.
- Folgearbeiten: Der Workflow muss in Codemagic erstmals grün laufen.
