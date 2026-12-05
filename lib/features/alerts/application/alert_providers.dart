import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../auth/application/auth_providers.dart';
import '../data/alert_repository.dart';
import '../domain/alert.dart';

part 'alert_providers.g.dart';

@riverpod
AlertRepository? alertRepository(Ref ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return null;
  return AlertRepository(ref.watch(firestoreProvider), uid);
}

@riverpod
AsyncValue<List<Alert>> alerts(Ref ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const AsyncData([]);
  return ref.watch(_alertsForUidProvider(uid));
}

@riverpod
Stream<List<Alert>> _alertsForUid(Ref ref, String uid) {
  if (uid != ref.watch(currentUidProvider)) return const Stream.empty();
  return ref.watch(alertRepositoryProvider)!.watchAll();
}
