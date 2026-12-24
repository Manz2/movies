import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/oscar_awards.dart';
import '../domain/oscar_wins.dart';

part 'oscar_providers.g.dart';

/// Asset-Pfad der vorberechneten Oscar-Gewinner-Map.
const oscarWinsAssetPath = 'assets/data/oscar_wins.json';

/// Asset-Pfad der Gewinn-Details (Kategorie, Gewinner, Film).
const oscarAwardsAssetPath = 'assets/data/oscar_awards.json';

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

/// Rohdaten der Gewinn-Details. In Tests gezielt überschreibbar.
@Riverpod(keepAlive: true)
Future<String> oscarAwardsJson(Ref ref) =>
    rootBundle.loadString(oscarAwardsAssetPath);

/// Lädt `assets/data/oscar_awards.json` einmalig lazy.
@Riverpod(keepAlive: true)
Future<OscarAwards> oscarAwards(Ref ref) async {
  final raw = await ref.watch(oscarAwardsJsonProvider.future);
  return OscarAwards.parseJson(raw);
}

/// Gewonnene Oscars eines Titels, leer ohne Daten oder IMDb-ID.
@riverpod
AsyncValue<List<OscarAward>> filmOscarAwards(Ref ref, String? imdbId) =>
    ref.watch(oscarAwardsProvider).whenData((data) => data.forFilm(imdbId));

/// Gewonnene Oscars einer Person, leer ohne Daten oder IMDb-ID.
@riverpod
AsyncValue<List<OscarAward>> personOscarAwards(Ref ref, String? imdbId) =>
    ref.watch(oscarAwardsProvider).whenData((data) => data.forPerson(imdbId));
