import 'dart:convert';

/// Ein gewonnener Oscar: Kategorie und je nach Seite die Gewinner (beim Titel)
/// oder der Film (bei der Person).
typedef OscarAward = ({String category, String detail});

/// Details zu gewonnenen Oscars je IMDb-ID von Titeln (`tt…`) und Personen
/// (`nm…`), aus `oscar_awards.json`.
class OscarAwards {
  OscarAwards({
    required Map<String, List<OscarAward>> films,
    required Map<String, List<OscarAward>> people,
  }) : _films = Map.unmodifiable(films),
       _people = Map.unmodifiable(people);

  static final empty = OscarAwards(films: {}, people: {});

  final Map<String, List<OscarAward>> _films;
  final Map<String, List<OscarAward>> _people;

  List<OscarAward> forFilm(String? imdbId) => _films[imdbId] ?? const [];

  List<OscarAward> forPerson(String? imdbId) => _people[imdbId] ?? const [];

  /// Parst `{"c": [...], "f": {...}, "p": {...}}`.
  factory OscarAwards.parseJson(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Oscar-Details müssen ein Objekt sein.');
    }
    final categories = [
      for (final category in decoded['c'] as List<Object?>? ?? const [])
        if (category is String) category,
    ];
    Map<String, List<OscarAward>> section(Object? raw) {
      final result = <String, List<OscarAward>>{};
      if (raw is! Map<String, Object?>) return result;
      for (final entry in raw.entries) {
        final list = entry.value;
        if (list is! List<Object?>) continue;
        final awards = <OscarAward>[];
        for (final item in list) {
          if (item is! List<Object?> || item.length < 2) continue;
          final index = item[0];
          final detail = item[1];
          if (index is! int ||
              index < 0 ||
              index >= categories.length ||
              detail is! String) {
            continue;
          }
          awards.add((category: categories[index], detail: detail));
        }
        if (awards.isNotEmpty) result[entry.key] = awards;
      }
      return result;
    }

    return OscarAwards(
      films: section(decoded['f']),
      people: section(decoded['p']),
    );
  }
}
