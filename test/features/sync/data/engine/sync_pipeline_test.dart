import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:driver_boarding_app/core/database/app_database.dart';
import 'package:driver_boarding_app/core/database/outbox_writer.dart';
import 'package:driver_boarding_app/features/sync/data/datasources/impl/sync_local_datasource_impl.dart';
import 'package:driver_boarding_app/features/sync/data/engine/sync_engine.dart';
import 'package:driver_boarding_app/features/sync/data/engine/sync_pipeline.dart';
import 'package:driver_boarding_app/features/sync/data/engine/sync_service.dart';
import 'package:driver_boarding_app/features/sync/data/engine/sync_triggers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/test_db.dart';
import 'fake_remote.dart';

void main() {
  late AppDatabase db;
  late FakeRemote remote;
  late StreamController<List<ConnectivityResult>> connectivity;
  late SyncTriggers triggers;
  late SyncService service;
  late List<SyncPipelineEvent> events;

  Future<void> start({bool online = true}) async {
    db = openTestDb();
    remote = FakeRemote();
    connectivity = StreamController.broadcast();
    triggers = SyncTriggers(
      connectivityChanges: connectivity.stream,
      checkConnectivity: () async => [
        online ? ConnectivityResult.wifi : ConnectivityResult.none,
      ],
      mutationDebounce: const Duration(milliseconds: 10),
      listenToLifecycle: false,
    );
    final local = SyncLocalDataSourceImpl(
      db,
      maxBackoff: const Duration(milliseconds: 50),
      maxJitter: Duration.zero,
    );
    final engine = SyncEngine(local: local, remote: remote);
    service = SyncService(
      pipeline: SyncPipeline(
        engine: engine,
        local: local,
        triggers: triggers,
        minRetryDelay: const Duration(milliseconds: 10),
      ),
      triggers: triggers,
      engine: engine,
    );
    events = [];
    service.events.listen(events.add);
  }

  Future<void> queue(String bookingId) async {
    await seedPassenger(db, bookingId: bookingId);
    await db.enqueueEvents([
      OutboxDraft(
        tripId: 'trip_1',
        bookingId: bookingId,
        type: TripEventType.boarded,
        occurredAt: DateTime.now(),
      ),
    ]);
  }

  Future<void> until(
    FutureOr<bool> Function() condition, {
    Duration timeout = const Duration(seconds: 5),
  }) async {
    final end = DateTime.now().add(timeout);
    while (!await condition()) {
      if (DateTime.now().isAfter(end)) fail('condition not met in time');
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  tearDown(() async {
    await service.dispose();
    await connectivity.close();
    await db.close();
  });

  test('drains the queue on start', () async {
    await start();
    await queue('b1');
    await service.start();

    await until(() async => (await outboxRows(db)).isEmpty);
    expect(events.whereType<BatchSynced>(), isNotEmpty);
  });

  test('waits while offline and syncs when the network returns', () async {
    await start(online: false);
    await queue('b1');
    await service.start();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(remote.calls, isEmpty);

    connectivity.add([ConnectivityResult.mobile]);
    await until(() async => (await outboxRows(db)).isEmpty);
  });

  test('waits while in the background', () async {
    await start();
    await service.start();
    triggers.onLifecycleChanged(AppLifecycleState.paused);
    await queue('b1');
    service.notifyMutation();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(remote.calls, isEmpty);

    triggers.onLifecycleChanged(AppLifecycleState.resumed);
    await until(() async => (await outboxRows(db)).isEmpty);
  });

  test('retries on its own after a transient failure', () async {
    await start();
    var failures = 1;
    remote.responder = (tripId, body) {
      if (failures-- > 0) throw networkError();
      return FakeRemote.acceptAll(tripId, body);
    };
    await queue('b1');
    await service.start();

    await until(() async => (await outboxRows(db)).isEmpty);
    expect(remote.calls, hasLength(2));
  });

  test('merges triggers that arrive during a round', () async {
    await start();
    final gate = Completer<void>();
    remote.responder = (tripId, body) async {
      await gate.future;
      return FakeRemote.acceptAll(tripId, body);
    };
    await queue('b1');
    await service.start();
    await until(() => remote.calls.isNotEmpty);

    for (var i = 0; i < 20; i++) {
      service.syncNow();
    }
    gate.complete();
    await until(() async => (await outboxRows(db)).isEmpty);
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(remote.calls, hasLength(1));
  });

  test('reports auth problems and stops', () async {
    await start();
    remote.responder = (_, _) => throw httpError(401);
    await queue('b1');
    await service.start();

    await until(() => events.whereType<AuthRequired>().isNotEmpty);
    service.syncNow();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(remote.calls, hasLength(1));

    remote.responder = FakeRemote.acceptAll;
    service.resumeAfterSignIn();
    await until(() async => (await outboxRows(db)).isEmpty);
  });
}
