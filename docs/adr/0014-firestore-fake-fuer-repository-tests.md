# ADR-0014: Fake Firestore für Repository-Tests

- **Status:** angenommen
- **Datum:** 2026-12-05

## Kontext

Phase 2b braucht Tests für die Firestore-Repositories, Converter, Mandantentrennung im Client und Prefs-Übernahme. Das Firebase-Projekt ist Prod. [ADR-0009](0009-nur-prod-umgebung.md)

## Entscheidung

`fake_cloud_firestore` wird als `dev_dependency` aufgenommen. Repository- und Provider-Tests nutzen `FakeFirebaseFirestore` im Speicher. Die Abdeckung der Security Rules und des Admin-SDK bleibt im Emulator. [Teststrategie](../architecture/09-testing.md)

## Betrachtete Alternativen

- Emulator für jeden Repository-Test. Erfordert einen zusätzlichen Dienst für jeden lokalen Flutter-Testlauf.
- Firestore-Interfaces einzeln mocken. Converter, Snapshot-Listener und Schreiboperationen müssten im Test nachgebildet werden.

## Konsequenzen

- `flutter test` deckt die App-Zugriffe ohne Netzwerk und Firebase-Projekt ab.
- Persistenz des nativen SDK, Rules und Transaktionskonflikte auf dem Server erfordern separate Emulator-Tests.
