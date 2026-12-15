import 'dart:async';

import 'package:flowx/flowx.dart';

import '../datasources/sync_local_datasource.dart';
import 'sync_engine.dart';
import 'sync_triggers.dart';

sealed class SyncPipelineEvent {
  const SyncPipelineEvent();
}

final class BatchSynced extends SyncPipelineEvent {
  const BatchSynced(this.result);

  final BatchSyncResult result;
}

final class ManifestStale extends SyncPipelineEvent {
  const ManifestStale(this.tripId, this.serverVersion);

  final String tripId;
  final int serverVersion;
}

final class AuthRequired extends SyncPipelineEvent {
  const AuthRequired();
}

class SyncPipeline {
  SyncPipeline({
    required this._engine,
    required this._local,
    required this._triggers,
    DateTime Function()? clock,
    this.minRetryDelay = const Duration(milliseconds: 500),
  }) : _clock = clock ?? DateTime.now;

  final SyncEngine _engine;
  final SyncLocalDataSource _local;
  final SyncTriggers _triggers;
  final DateTime Function() _clock;
  final Duration minRetryDelay;

  Timer? _retryTimer;

  Flow<SyncPipelineEvent> run() {
    return channelFlow<SyncPipelineEvent>((scope) async {
      await _engine.recoverStaleInFlight();
      try {
        await _triggers.stream
            .asFlow()
            .conflateMap((trigger) => _cycle(trigger, scope.emit))
            .collect((_) {});
      } finally {
        _retryTimer?.cancel();
      }
    });
  }

  Future<void> _cycle(
    SyncTrigger trigger,
    void Function(SyncPipelineEvent) emit,
  ) async {
    if (_engine.isAuthBlocked || !_triggers.canSyncNow) return;
    _retryTimer?.cancel();
    _retryTimer = null;

    while (_triggers.canSyncNow) {
      final result = await _engine.drainOnce();
      if (result.authRequired) {
        emit(const AuthRequired());
        return;
      }
      if (result.claimedCount == 0) break;

      emit(BatchSynced(result));
      if (result.manifestStale) {
        emit(ManifestStale(result.tripId!, result.serverManifestVersion!));
      }

      if (!result.madeProgress) break;
    }

    await _scheduleRetry();
  }

  Future<void> _scheduleRetry() async {
    final at = await _local.earliestRetryAt();
    if (at == null) return;
    var delay = at.difference(_clock().toUtc());
    if (delay < minRetryDelay) delay = minRetryDelay;
    _retryTimer?.cancel();
    _retryTimer = Timer(delay, () => _triggers.fire(SyncTrigger.retryDue));
  }
}
