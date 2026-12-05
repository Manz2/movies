import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/oscar_wins.dart';

part 'oscar_providers.g.dart';

/// Asset-Pfad der vorberechneten Oscar-Gewinner-Map.
const oscarWinsAssetPath = 'assets/data/oscar_wins.json';

/// Lädt die Rohdaten aus den App-Assets. In Tests gezielt überschreibbar.
@Riverpod(keepAlive: true)
Future<String> oscarWinsJson(Ref ref) =>
    rootBundle.loadString(oscarWinsAssetPath);

/// Lädt `assets/data/oscar_wins.json` einmalig lazy und hält die Map im Speicher
/// (`keepAlive: true`) für O(1)-Lookups pro IMDb-ID.
@Riverpod(keepAlive: true)
Future<OscarWins> oscarWins(Ref ref) async {
  final raw = await ref.watch(oscarWinsJsonProvider.future);
  return OscarWins.parseJson(raw);
}

/// Liefert die Anzahl gewonnener Oscars für [imdbId] (`0` bei fehlender ID oder
/// unbekanntem Titel).
@riverpod
AsyncValue<int> oscarWinsForImdb(Ref ref, String? imdbId) {
  if (imdbId == null || imdbId.isEmpty) return const AsyncData(0);
  return ref.watch(oscarWinsProvider).whenData((wins) => wins.winsFor(imdbId));
}
