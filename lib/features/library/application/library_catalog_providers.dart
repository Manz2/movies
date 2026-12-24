import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/discover_result.dart';
import '../../discover/application/discover_providers.dart';
import '../domain/library_entry.dart';
import 'library_filter_providers.dart';

part 'library_catalog_providers.g.dart';

/// Suchbegriff für die Katalogsuche, solange die Bibliothekssuche ins Leere
/// läuft; sonst `null`.
///
/// Die Suche schwenkt erst um, wenn auch ohne die gewählten Filter nichts in
/// der Bibliothek liegt ([filteredLibraryProvider] setzt sie dafür aus).
/// Eine leere Bibliothek schwenkt sofort um: Über die Suche kommen die ersten
/// Titel hinein.
@riverpod
String? libraryCatalogQuery(Ref ref) {
  final filter = ref.watch(libraryFilterProvider);
  final query = filter.searchQuery.trim();
  if (query.isEmpty) return null;
  final filtered = ref.watch(filteredLibraryProvider);
  if (filtered is! AsyncData<List<LibraryEntry>> || filtered.value.isNotEmpty) {
    return null;
  }
  return query;
}

/// Katalogtreffer zu [libraryCatalogQueryProvider]; `null` ohne Umschwenken.
///
/// Der geteilte [discoverQueryProvider] entprellt die Eingabe. Bis er den
/// Begriff übernommen hat, gilt die Suche als ladend, damit kein leeres
/// Ergebnis aufblitzt.
@riverpod
AsyncValue<List<DiscoverResult>>? libraryCatalogResults(Ref ref) {
  final query = ref.watch(libraryCatalogQueryProvider);
  if (query == null) return null;
  if (ref.watch(discoverQueryProvider) != query) {
    return const AsyncLoading<List<DiscoverResult>>();
  }
  return ref.watch(discoverResultsProvider);
}
