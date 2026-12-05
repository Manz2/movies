import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/error/app_logger.dart';
import '../../../core/error/failure.dart';
import '../../auth/application/auth_providers.dart';
import '../domain/user_settings.dart';
import 'user_settings_providers.dart';

part 'settings_actions.g.dart';

typedef SettingsError = ({Failure failure, int id});

/// Schreibt die nutzerbezogene Standardsortierung (offline-fähig, ADR-0016).
@riverpod
class SettingsActions extends _$SettingsActions {
  var _nextErrorId = 0;

  @override
  SettingsError? build() {
    ref.watch(currentUidProvider);
    return null;
  }

  /// Ohne geladenen Snapshot passiert nichts, damit `currentWatchlistId` nicht
  /// überschrieben wird.
  void setDefaultSort(SortOption sort, {required bool ascending}) {
    final uid = ref.read(currentUidProvider);
    final repository = ref.read(userSettingsRepositoryProvider);
    if (uid == null || repository == null) return;
    if (ref.read(userSettingsProvider) case AsyncData(:final value)) {
      unawaited(
        _track(
          uid,
          () => repository.setSort(sort, ascending: ascending, current: value),
        ),
      );
    }
  }

  Future<void> _track(String uid, Future<void> Function() write) async {
    final logger = ref.read(appLoggerProvider);
    try {
      await write();
    } on Failure catch (failure) {
      logger.warning('Einstellung nicht gespeichert: $failure');
      if (!ref.mounted || ref.read(currentUidProvider) != uid) return;
      state = (failure: failure, id: ++_nextErrorId);
    }
  }
}
