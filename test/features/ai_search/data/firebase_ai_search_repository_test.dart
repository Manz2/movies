import 'dart:convert';
import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/features/ai_search/data/firebase_ai_search_repository.dart';
import 'package:movies/features/ai_search/domain/ai_search_result.dart';

class _MockFunctions extends Mock implements FirebaseFunctions {}

class _MockCallable extends Mock implements HttpsCallable {}

class _MockResult extends Mock implements HttpsCallableResult<Object?> {}

void main() {
  late _MockFunctions functions;
  late _MockCallable callable;
  late FirebaseAiSearchRepository repository;

  setUp(() {
    functions = _MockFunctions();
    callable = _MockCallable();
    when(() => functions.httpsCallable('aiSearch')).thenReturn(callable);
    repository = FirebaseAiSearchRepository(functions);
  });

  void failWith(String code, [String message = 'x']) {
    when(() => callable.call<Object?>(any<dynamic>()))
        .thenThrow(FirebaseFunctionsException(message: message, code: code));
  }

  test('liest Verständnis und Vorschläge, verwirft Ungültiges', () async {
    final result = _MockResult();
    when(() => result.data).thenReturn({
      'interpretation': [
        {'kind': 'occasion', 'label': 'Weihnachten'},
        {'kind': 'unbekannt', 'label': 'Sonstiges'},
        {'kind': 'genre'},
      ],
      'suggestions': [
        {
          'title': 'Der Polarexpress',
          'year': 2004,
          'type': 'movie',
          'reason': 'Hanks spielt mehrere Rollen.',
        },
        {'title': 'Ohne Typ', 'type': 'book'},
        {'title': 'Serie', 'type': 'tv'},
      ],
    });
    when(() => callable.call<Object?>(any<dynamic>()))
        .thenAnswer((_) async => result);

    final value = await repository.search('weihnachtsfilm');

    verify(() => callable.call<Object?>({'query': 'weihnachtsfilm'})).called(1);
    expect(value.interpretation.map((e) => e.label), [
      'Weihnachten',
      'Sonstiges',
    ]);
    expect(value.suggestions.map((e) => e.title), [
      'Der Polarexpress',
      'Serie',
    ]);
    expect(value.suggestions.first.year, 2004);
    expect(value.suggestions.last.type, MediaType.tv);
  });

  test('Callable-Name und Region passen zur Function', () {
    expect(aiSearchCallable, 'aiSearch');
    expect(aiSearchRegion, 'europe-west3');
  });

  test('liest die Antwort der Function unverändert (Vertrags-Fixture)', () async {
    // Dieselbe Datei prüft functions/test/ai/contract.test.ts gegen das Schema.
    final data = jsonDecode(
      File('test/fixtures/ai_search_response.json').readAsStringSync(),
    );
    final result = _MockResult();
    when(() => result.data).thenReturn(data);
    when(() => callable.call<Object?>(any<dynamic>()))
        .thenAnswer((_) async => result);

    final value = await repository.search('weihnachtsfilm mit tom hanks');

    expect(value.interpretation.map((e) => e.kind), [
      AiInterpretationKind.occasion,
      AiInterpretationKind.person,
    ]);
    expect(value.suggestions, hasLength(2));
    expect(value.suggestions.first.title, 'Der Polarexpress');
    expect(value.suggestions.first.year, 2004);
    expect(value.suggestions.first.type, MediaType.movie);
    expect(value.suggestions.first.reason, isNotEmpty);
    expect(value.people.map((p) => p.name), ['Tom Hanks']);
  });

  test('Antwort ohne Personenliste ergibt keine Personen', () async {
    final result = _MockResult();
    when(
      () => result.data,
    ).thenReturn({'interpretation': <Object?>[], 'suggestions': <Object?>[]});
    when(() => callable.call<Object?>(any<dynamic>()))
        .thenAnswer((_) async => result);

    final value = await repository.search('x');

    expect(value.people, isEmpty);
  });

  test('resource-exhausted wird quotaExceeded', () async {
    failWith('resource-exhausted');
    await expectLater(
      repository.search('x'),
      throwsA(const Failure.ai(AiFailureReason.quotaExceeded)),
    );
  });

  for (final code in ['unavailable', 'deadline-exceeded', 'internal']) {
    test('$code wird unavailable', () async {
      failWith(code);
      await expectLater(
        repository.search('x'),
        throwsA(const Failure.ai(AiFailureReason.unavailable)),
      );
    });
  }

  test('fehlende Verbindung wird NetworkFailure', () async {
    failWith('unavailable', 'A network error occurred');
    await expectLater(repository.search('x'), throwsA(isA<NetworkFailure>()));

    when(() => callable.call<Object?>(any<dynamic>()))
        .thenThrow(const SocketException('offline'));
    await expectLater(repository.search('x'), throwsA(isA<NetworkFailure>()));
  });

  test('unauthenticated wird PermissionFailure', () async {
    failWith('unauthenticated');
    await expectLater(
      repository.search('x'),
      throwsA(isA<PermissionFailure>()),
    );
  });

  test('unlesbare Antwort wird UnexpectedFailure', () async {
    final result = _MockResult();
    when(() => result.data).thenReturn('kaputt');
    when(() => callable.call<Object?>(any<dynamic>()))
        .thenAnswer((_) async => result);
    await expectLater(
      repository.search('x'),
      throwsA(isA<UnexpectedFailure>()),
    );
  });
}
