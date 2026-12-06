import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/discover_result.dart';
import '../../auth/application/auth_providers.dart';
import '../../discover/application/discover_providers.dart';
import '../domain/library_entry.dart';
import 'library_filter_providers.dart';

part 'library_catalog_providers.g.dart';

/// Suchbegriff, für den der Nutzer „Zurück zur Bibliothek“ gewählt hat.
///
/// Hängt von [currentUidProvider] ab, damit nach einem Kontowechsel nichts
/// übrig bleibt. Ein anderer Suchbegriff hebt die Entscheidung auf.
@riverpod
class LibraryCatalogDismissal extends _$LibraryCatalogDismissal {
  @override
  String? build() {
    ref.watch(currentUidProvider);
    return null;
  }

  void dismiss(String query) => state = query;
}

/// Suchbegriff für die Katalogsuche, solange die Bibliothekssuche ins Leere
/// läuft; sonst `null`.
///
/// Die Suche schwenkt nur um, wenn die Bibliothek nicht leer ist, kein Filter
/// aktiv ist (sonst läge der leere Treffer an den Filtern) und der Nutzer
/// nicht bereits zurückgeschaltet hat.
@riverpod
String? libraryCatalogQuery(Ref ref) {
  final filter = ref.watch(libraryFilterProvider);
  final query = filter.searchQuery.trim();
  if (query.isEmpty || filter.activeFilterCount > 0) return null;
  if (ref.watch(libraryTotalCountProvider) == 0) return null;
  final filtered = ref.watch(filteredLibraryProvider);
  if (filtered is! AsyncData<List<LibraryEntry>> || filtered.value.isNotEmpty) {
    return null;
  }
  if (ref.watch(libraryCatalogDismissalProvider) == query) return null;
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
