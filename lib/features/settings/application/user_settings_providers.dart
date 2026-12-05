import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../auth/application/auth_providers.dart';
import '../data/user_settings_repository.dart';
import '../domain/user_settings.dart';

part 'user_settings_providers.g.dart';

@riverpod
UserSettingsRepository? userSettingsRepository(Ref ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return null;
  return UserSettingsRepository(ref.watch(firestoreProvider), uid);
}

@riverpod
AsyncValue<UserSettings> userSettings(Ref ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const AsyncData(UserSettings());
  return ref.watch(_userSettingsForUidProvider(uid));
}

@riverpod
Stream<UserSettings> _userSettingsForUid(Ref ref, String uid) {
  if (uid != ref.watch(currentUidProvider)) return const Stream.empty();
  return ref.watch(userSettingsRepositoryProvider)!.watch();
}
