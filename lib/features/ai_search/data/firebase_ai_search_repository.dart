import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/media_ref.dart';
import '../../../core/error/failure.dart';
import '../domain/ai_search_repository.dart';
import '../domain/ai_search_result.dart';

part 'firebase_ai_search_repository.g.dart';

const aiSearchRegion = 'europe-west3';
const aiSearchCallable = 'aiSearch';

@Riverpod(keepAlive: true)
AiSearchRepository aiSearchRepository(Ref ref) => FirebaseAiSearchRepository(
  FirebaseFunctions.instanceFor(region: aiSearchRegion),
);

/// Ruft die Callable `aiSearch` auf. Das Antwort-DTO bleibt in dieser Datei.
final class FirebaseAiSearchRepository implements AiSearchRepository {
  FirebaseAiSearchRepository(this._functions);

  final FirebaseFunctions _functions;

  @override
  Future<AiSearchResult> search(String query) async {
    try {
      final response = await _functions
          .httpsCallable(aiSearchCallable)
          .call<Object?>({'query': query});
      return _parse(response.data);
    } on FirebaseFunctionsException catch (error) {
      throw _failure(error);
    } on SocketException {
      throw const Failure.network();
    }
  }

  Failure _failure(FirebaseFunctionsException error) {
    if (error.code == 'unavailable' && _looksLikeNoConnection(error.message)) {
      return const Failure.network();
    }
    return switch (error.code) {
      'resource-exhausted' => const Failure.ai(AiFailureReason.quotaExceeded),
      'unavailable' ||
      'deadline-exceeded' ||
      'internal' => const Failure.ai(AiFailureReason.unavailable),
      'unauthenticated' || 'permission-denied' => const Failure.permission(),
      _ => Failure.unexpected(error, StackTrace.current),
    };
  }

  /// Das Plugin meldet fehlende Verbindung als `unavailable` mit
  /// Netzwerkmeldung; die Function selbst meldet Modellausfälle ohne diese.
  bool _looksLikeNoConnection(String? message) {
    final text = message?.toLowerCase() ?? '';
    return text.contains('network') ||
        text.contains('internet') ||
        text.contains('offline') ||
        text.contains('connection');
  }

  AiSearchResult _parse(Object? data) {
    try {
      final map = Map<String, Object?>.from(data! as Map);
      final interpretation = <AiInterpretation>[
        for (final raw in (map['interpretation'] as List? ?? const []))
          ?_interpretation(Map<String, Object?>.from(raw as Map)),
      ];
      final suggestions = <AiSuggestion>[
        for (final raw in (map['suggestions'] as List? ?? const []))
          ?_suggestion(Map<String, Object?>.from(raw as Map)),
      ];
      final people = <AiPersonSuggestion>[
        for (final raw in (map['people'] as List? ?? const []))
          ?_person(Map<String, Object?>.from(raw as Map)),
      ];
      return AiSearchResult(
        interpretation: interpretation,
        suggestions: suggestions,
        people: people,
      );
    } on Object catch (error, stack) {
      throw Failure.unexpected(error, stack);
    }
  }

  AiPersonSuggestion? _person(Map<String, Object?> json) {
    final name = json['name'];
    if (name is! String || name.trim().isEmpty) return null;
    return AiPersonSuggestion(name: name.trim());
  }

  AiInterpretation? _interpretation(Map<String, Object?> json) {
    final label = json['label'];
    if (label is! String || label.isEmpty) return null;
    final kind = AiInterpretationKind.values.asNameMap()[json['kind']];
    return AiInterpretation(
      kind: kind ?? AiInterpretationKind.other,
      label: label,
    );
  }

  AiSuggestion? _suggestion(Map<String, Object?> json) {
    final title = json['title'];
    final type = MediaType.values.asNameMap()[json['type']];
    if (title is! String || title.isEmpty || type == null) return null;
    final year = json['year'];
    return AiSuggestion(
      title: title,
      year: year is num ? year.toInt() : null,
      type: type,
      reason: json['reason'] is String ? json['reason']! as String : '',
    );
  }
}
