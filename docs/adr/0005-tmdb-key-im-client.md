# ADR-0005: TMDB-API-Key bleibt im Client

- **Status:** angenommen
- **Datum:** 2026-12-05

## Kontext
Die App ruft TMDB direkt auf; der API-Key ist im App-Binary enthalten und damit auslesbar. Eine Alternative wäre ein Proxy über Cloud Functions, der den Key verbirgt.

## Entscheidung
Der Key bleibt im Client und wird per `--dart-define-from-file` eingebunden (nicht im Repo). Es gibt keinen TMDB-Proxy.

## Betrachtete Alternativen
- **Proxy über Cloud Functions** – verbirgt den Key, aber TMDB limitiert pro IP (~40 req/s). Alle Nutzer liefen dann über dieselben Google-Egress-IPs und würden sich das Limit teilen; dazu kämen Latenz und Function-Kosten.

## Konsequenzen
- Positiv: Requests verteilen sich auf die IPs der Geräte; keine zusätzliche Latenz und keine Function-Kosten.
- Negativ: Der Key kann extrahiert und missbraucht werden. Im Missbrauchsfall wird er rotiert (neuer Key, neuer App-Build). Die Nutzungsbedingungen verbieten Keys im Client nicht.
