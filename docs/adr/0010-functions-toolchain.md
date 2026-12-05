# ADR-0010: Werkzeuge der Cloud Functions

- **Status:** angenommen
- **Datum:** 2026-12-05

## Kontext
Phase 1 hebt die Functions auf `firebase-admin` 14 und `firebase-functions` 7 und führt Lint und Tests ein. `firebase-admin` lädt über `jwks-rsa` das reine ESM-Paket `jose` per `require`. Node 22 kann das, die Laufzeit von Jest erst ab Node 24.9. `firebase-functions-test` 3.5 deklariert `firebase-admin` nur bis Version 13, und `typescript-eslint` unterstützt TypeScript nur bis 6.0.

## Entscheidung
- Tests mit **Vitest** und `firebase-functions-test`; `node_modules` lädt Node selbst.
- `overrides` in `package.json` setzt für `firebase-functions-test` die eigene `firebase-admin`-Version.
- **ESLint** mit `typescript-eslint` (`strictTypeChecked`).
- TypeScript `~6.0`, `module: nodenext`, Ausgabe weiterhin CommonJS.
- `axios` entfällt zugunsten des nativen `fetch`.

## Betrachtete Alternativen
- **Jest mit Transformation von `jose`** – zusätzliche, fragile Transformationsregeln für Fremdcode.
- **`firebase-admin` 13** – nicht die aktuelle Major-Version.
- **`node:test`** – keine weitere Abhängigkeit, aber Modul-Mocks sind unter Node 22 noch experimentell.

## Konsequenzen
- Positiv: Tests laden dieselben Pakete wie die Laufzeit.
- Negativ: `jest` wird als Peer-Abhängigkeit von `firebase-functions-test` trotzdem installiert; der Override ist nur durch unsere Tests abgesichert.
- Folgearbeiten: Override entfernen, sobald `firebase-functions-test` Admin 14 deklariert; TypeScript 7, sobald `typescript-eslint` es unterstützt.
