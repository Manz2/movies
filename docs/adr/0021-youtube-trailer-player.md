# ADR-0021: YouTube-Trailer im Querformat einbetten

- **Status:** angenommen
- **Datum:** 2026-12-05

## Kontext

D11 im [UI-Abgleich](../ui-abgleich-legacy.md#detailseite-filmserie) verlangt eingebettete Wiedergabe beim Drehen ins Querformat. TMDB liefert die YouTube-IDs im bestehenden Detail-Request. Die App soll den Start und die Pause selbst steuern.

## Entscheidung

- `youtube_player` ab 4.0.3 verwendet die offizielle YouTube-IFrame-API in einer nativen WebView auf iOS und Android. Der Adapter und der in Widget-Tests überschreibbare Provider liegen in der Presentation. [Paketdokumentation](https://pub.dev/packages/youtube_player/versions/4.0.3)
- Das Querformat der sichtbaren Detailroute startet den ersten Trailer stumm im Vollbild der App. Der Hochformatwechsel und das Verlassen der Route pausieren den Player. Im Hochformat bleibt der explizite YouTube-Link verfügbar.
- `?autoplay=true` entfällt aus der API des Routers. Die Orientierung bestimmt den Start für jeden Einstieg in die Detailseite. Alte URLs mit dem Parameter öffnen weiterhin dieselbe Detailroute.

## Betrachtete Alternativen

- `youtube_player_flutter` ab 11 verwendet denselben Player als Unterbau. Die Detailseite braucht dessen zusätzliche Flutter-Bedienelemente für das gesteuerte Vollbild nicht. [Changelog](https://pub.dev/packages/youtube_player_flutter/changelog)
- `youtube_player_iframe` ist weiterhin mit CocoaPods nutzbar. Dessen Autor hat die Wartung eingestellt und verweist auf den Nachfolger. [Paketdokumentation](https://pub.dev/packages/youtube_player_iframe)

## Konsequenzen

- Flutter 3.50 und Swift Package Manager sind Voraussetzungen für den iOS-Build. Die native Wiedergabe benötigt ein einbettbares Video und eine Verbindung zu YouTube. Die Widget-Tests verwenden einen Ersatzplayer ohne Netzwerk. [iOS-Abhängigkeiten](../architecture/08-environments-config-ci.md#ios-abhängigkeiten)

## Nachtrag zur Darstellung

Die Beschreibung oben hält die ursprüngliche Entscheidung fest. Die aktuelle Detailseite versucht den Start mit Ton und verwendet den gesamten Viewport für den Player. Die YouTube-Bedienelemente sind über `controls=0` ausgeblendet. [Aktuelles Verhalten](../architecture/05-external-services.md#youtube)
