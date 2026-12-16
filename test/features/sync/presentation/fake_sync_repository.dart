import 'dart:async';

import 'package:driver_boarding_app/features/sync/domain/entities/sync_event_entity.dart';
import 'package:driver_boarding_app/features/sync/domain/repositories/sync_repository.dart';

class FakeSyncRepository implements SyncRepository {
  final snapshots = StreamController<SyncSnapshot>.broadcast();
  final online = StreamController<bool>.broadcast();
  int syncNowCalls = 0;
  final retried = <int>[];
  final discarded = <int>[];

  @override
  Stream<SyncSnapshot> watchSnapshot() async* {
    yield SyncSnapshot.empty;
    yield* snapshots.stream;
  }

  @override
  Stream<bool> watchOnline() async* {
    yield true;
    yield* online.stream;
  }

  @override
  void syncNow() {
    syncNowCalls++;
  }

  @override
  Future<void> retryFailed(int id) async {
    retried.add(id);
  }

  @override
  Future<void> discardFailed(int id) async {
    discarded.add(id);
  }
}
