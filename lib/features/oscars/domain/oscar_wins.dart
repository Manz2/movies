import 'dart:convert';

/// O(1)-Lookup gewonnener Oscars pro IMDb-ID.
class OscarWins {
  OscarWins(Map<String, int> wins) : _wins = Map.unmodifiable(wins);

  static const empty = OscarWins._empty();

  const OscarWins._empty() : _wins = const {};

  final Map<String, int> _wins;

  /// Anzahl der in der Map enthaltenen Titel.
  int get length => _wins.length;

  /// Liefert die Anzahl gewonnener Oscars für [imdbId] oder `0`, wenn die ID
  /// fehlt, leer ist oder nicht in den Daten vorkommt.
  int winsFor(String? imdbId) {
    if (imdbId == null || imdbId.isEmpty) return 0;
    return _wins[imdbId] ?? 0;
  }

  /// Parst das JSON-Objekt `{ "<imdbId>": <count> }` aus `oscar_wins.json`.
  factory OscarWins.parseJson(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Oscar-Daten müssen ein JSON-Objekt sein.');
    }
    final result = <String, int>{};
    for (final entry in decoded.entries) {
      final value = entry.value;
      if (value is int && value >= 0) {
        result[entry.key] = value;
      }
    }
    return OscarWins(result);
  }
}
