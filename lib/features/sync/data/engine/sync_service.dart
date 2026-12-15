import 'dart:async';

import 'package:flowx/flowx.dart';

import 'sync_engine.dart';
import 'sync_pipeline.dart';
import 'sync_triggers.dart';

class SyncService {
  SyncService({
    required this._pipeline,
    required this._triggers,
    required this._engine,
  });

  final SyncPipeline _pipeline;
  final SyncTriggers _triggers;
  final SyncEngine _engine;

  final _events = StreamController<SyncPipelineEvent>.broadcast();
  StreamSubscription<SyncPipelineEvent>? _subscription;

  Stream<SyncPipelineEvent> get events {
    return _events.stream;
  }

  Stream<ManifestStale> get manifestStale {
    return events.where((e) => e is ManifestStale).cast<ManifestStale>();
  }

  bool get isRunning {
    return _subscription != null;
  }

  Future<void> start() async {
    if (_subscription != null) return;
    _subscription = _pipeline.run().asStream().listen(
      _events.add,
      onError: _events.addError,
    );
    await _triggers.start();
  }

  void syncNow() {
    _triggers.fire(SyncTrigger.manual);
  }

  void notifyMutation() {
    _triggers.notifyMutation();
  }

  void resumeAfterSignIn() {
    _engine.resume();
    _triggers.fire(SyncTrigger.manual);
  }

  Future<void> dispose() async {
    await _triggers.dispose();
    await _subscription?.cancel();
    await _events.close();
  }
}
