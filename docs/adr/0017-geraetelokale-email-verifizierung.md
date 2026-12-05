# ADR-0017: E-Mail-Verifizierung pro Konto und Installation

- **Status:** angenommen
- **Datum:** 2026-12-05

## Kontext
Die neue App verlangt nach einer Registrierung die Bestätigung der E-Mail-Adresse. Unbestätigte Bestandskonten sollen nach einem einmaligen Hinweis weiterarbeiten können. Die Alt-App kann während der Übergangszeit weitere Konten in derselben [Prod-Umgebung](0009-nur-prod-umgebung.md) anlegen. Unter `users/{uid}` erlauben die Firestore-Rules als einziges Feld `settings`.

## Entscheidung
- Nach einer erfolgreichen Registrierung merkt sich die neue App die UID in `device.auth_registered_uids`. Sie versendet eine Bestätigungsmail und hält das unbestätigte Konto auf dieser Installation auf `/verify-email`. Der Router wartet auf den Registrierungsvorgang, weil das Auth-SDK die Sitzung schon vor Abschluss des Commands melden kann.
- Jedes unbestätigte Konto ohne diesen Eintrag gilt auf der jeweiligen Installation als Bestandskonto. Der Screen merkt sich beim Anzeigen die UID in `device.auth_prompted_uids`. Der Nutzer kann zu Home wechseln. Bei späteren Anmeldungen mit derselben UID entfällt die automatische Aufforderung.
- Beide Listen liegen in der Geräte-Allowlist von `SharedPreferencesWithCache` und bleiben bei der Abmeldung erhalten. Der tatsächliche Bestätigungsstatus kommt von Firebase Auth.

## Betrachtete Alternativen
- **Stichtag anhand der Firebase-Erstellungszeit.** In der Übergangszeit fallen darunter auch Registrierungen aus der Alt-App. Ein Release-Stichtag würde zudem Konten aus früheren Builds anders einordnen.
- **Serverseitiger Registrierungsmarker.** Eine Lösung in Firestore braucht ein angepasstes Schema mit Rules und Tests. Ein Auth-Custom-Claim braucht eine vertrauenswürdige Backend-Komponente und berührt den Prod-Registrierungspfad.

## Konsequenzen
- Ein auf Gerät A registriertes Konto gilt auf Gerät B und nach Verlust der lokalen Einstellungen als Bestandskonto. Dort ist der Hinweis einmalig und überspringbar. Der verpflichtende Pfad ist eine Router-Regel für die ursprüngliche Installation. Firebase-Authentifizierung und die UID-basierte Zugriffskontrolle gelten geräteübergreifend.
- Der lokale Hinweisstatus kann bei fehlgeschlagenem Speichern nach einem Neustart verloren gehen. Die App behält ihn bis dahin im Speicher und loggt eine Warnung ohne UID.
- Der vollständige Logout und die Account-Löschung bleiben Aufgaben des Features Settings. Die nötigen Auth-Operationen und die vorhandene Crashlytics-Synchronisierung stehen dafür bereit. [Sicherheit & Multi-Tenancy](../architecture/06-security-and-multi-tenancy.md#login-logout-nutzerwechsel)
