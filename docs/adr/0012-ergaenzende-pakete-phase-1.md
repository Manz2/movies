# ADR-0012: Ergänzende Pakete für das Fundament (Phase 1)

- **Status:** angenommen
- **Datum:** 2026-12-05

## Kontext
Der Stack in [01-overview](../architecture/01-overview.md#technologie-stack) nennt die Kernpakete (Riverpod, freezed, go_router, dio, dio_cache_interceptor, Firebase). Für die Umsetzung von Phase 1 werden weitere Pakete gebraucht, die dort nicht stehen. Außerdem hat Flutter 3.47 `package:flutter/material.dart` zugunsten eigenständiger Pakete abgekündigt.

## Entscheidung
Zusätzlich zum Stack werden verwendet:

| Paket | Art | Wofür |
|---|---|---|
| `http_cache_file_store` | App | Datei-Store für `dio_cache_interceptor` (seit v4 ein eigenes Paket) |
| `path_provider` | App | Cache-Verzeichnis für den HTTP-Cache |
| `clock` | App | steuerbare Zeit (`clockProvider`), z. B. für `tmdbFetchedAt` und Tests |
| `intl` | App | von `gen-l10n` benötigt |
| `material_ui`, `cupertino_ui` | App | Ersatz für `package:flutter/material.dart` bzw. die Cupertino-Lokalisierung (Flutter ≥ 3.47); `material_ui` war bereits Abhängigkeit der Alt-App |
| `http_mock_adapter` | Test | gemockter Dio-Adapter für `TmdbClient`-Tests (in [09-testing](../architecture/09-testing.md) vorgesehen) |
| `mocktail` | Test | Mocks (in [09-testing](../architecture/09-testing.md) vorgesehen) |

Bewusst **nicht** aufgenommen:
- `go_router_builder` (typisierte Routen): Die Routen sind wenige und tragen nur IDs; Pfade stehen als Konstanten in `Routes`. Kann in Phase 3 nachgezogen werden, falls die Routen wachsen.
- `very_good_analysis` o. Ä.: Die strengeren Lints sind direkt in `analysis_options.yaml` aufgeführt (`strict-*`-Modi plus ausgewählte Regeln).
- `retry`-/`dio_smart_retry`-Pakete: Der 429-Retry ist ein kleiner eigener Interceptor, damit `Retry-After`, Backoff und Testbarkeit (injizierbares Warten) genau zur Spezifikation passen.

## Betrachtete Alternativen
- **In-Memory-Cache statt Datei-Store** – kein Zusatzpaket, aber der Cache überlebt keinen App-Neustart; das widerspricht dem Performanceziel „0 Requests bei Cache-Hit“.
- **`DateTime.now()` direkt** – keine Abhängigkeit, aber Zeitlogik (Refresher, `tmdbFetchedAt`) wäre in Tests nicht deterministisch.

## Konsequenzen
- Positiv: Alle Pakete sind klein, verbreitet und vom Flutter-/Firebase-Ökosystem gepflegt bzw. Standard; Tests bleiben ohne Live-API.
- Negativ: Mehr Abhängigkeiten, die bei Flutter-Updates mitgezogen werden müssen.
- Folgearbeiten: Phase 4 entfernt die Pakete der Alt-App (`json_store`, `sqflite`, `http`, `firebase_database`, `flutter_rating`).
