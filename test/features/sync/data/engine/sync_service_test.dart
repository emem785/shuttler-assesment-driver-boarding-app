import 'dart:async';

import 'package:driver_boarding_app/core/database/app_database.dart';
import 'package:driver_boarding_app/core/database/outbox_writer.dart';
import 'package:driver_boarding_app/core/network/simulated_connectivity.dart';
import 'package:driver_boarding_app/features/sync/data/datasources/impl/sync_local_datasource_impl.dart';
import 'package:driver_boarding_app/features/sync/data/engine/sync_service.dart';
import 'package:driver_boarding_app/features/sync/data/models/trip_events_models.dart';
import 'package:flowx/flowx.dart' show RetryPolicy;
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_connectivity.dart';
import '../../../../helpers/test_db.dart';
import 'fake_remote.dart';

const _settleTime = Duration(milliseconds: 150);

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FakeRemote remote;
  late FakeConnectivity connectivity;
  late SyncService service;

  void build({
    bool online = true,
    int maxAttempts = 3,
    Duration retryDelay = const Duration(milliseconds: 5),
    Duration requestTimeout = const Duration(seconds: 5),
  }) {
    db = openTestDb();
    remote = FakeRemote();
    connectivity = FakeConnectivity(online: online);
    service = SyncService(
      local: SyncLocalDataSourceImpl(db),
      remote: remote,
      connectivity: connectivity,
      retryPolicy: () {
        return RetryPolicy.fixedInterval(
          delay: retryDelay,
          maxAttempts: maxAttempts,
        );
      },
      debounce: const Duration(milliseconds: 10),
      requestTimeout: requestTimeout,
    );
  }

  Future<void> queue(
    String bookingId, {
    String tripId = 'trip_1',
    TripEventType type = TripEventType.boarded,
  }) {
    return db.enqueueEvents([
      OutboxDraft(
        tripId: tripId,
        bookingId: bookingId,
        type: type,
        occurredAt: DateTime.now(),
      ),
    ]);
  }

  Future<void> until(FutureOr<bool> Function() condition) async {
    final end = DateTime.now().add(const Duration(seconds: 5));
    while (!await condition()) {
      if (DateTime.now().isAfter(end)) fail('condition not met in time');
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  Future<bool> queueIsEmpty() async {
    return (await outboxRows(db)).isEmpty;
  }

  Future<void> settle() {
    return Future<void>.delayed(_settleTime);
  }

  tearDown(() async {
    await service.dispose();
    await connectivity.close();
    await db.close();
  });

  test('holds events while switched off and sends them when back on', () async {
    build();
    final simulated = SimulatedConnectivity(delegate: connectivity);
    addTearDown(simulated.dispose);
    service = SyncService(
      local: SyncLocalDataSourceImpl(db),
      remote: remote,
      connectivity: simulated,
      debounce: const Duration(milliseconds: 10),
    );
    await simulated.setOnline(false);
    await queue('b1');
    await service.start();
    await settle();
    expect(remote.calls, isEmpty);

    await simulated.setOnline(true);

    await until(queueIsEmpty);
    expect(remote.calls, hasLength(1));
  });

  test('sends queued events on start as one request', () async {
    build();
    await seedPassenger(db, bookingId: 'b1');
    await queue('b1');
    await queue('b2');
    await service.start();

    await until(queueIsEmpty);
    final (tripId, body) = remote.calls.single;
    expect(tripId, 'trip_1');
    expect(body.deviceId, startsWith('dev_'));
    expect(body.events.map((e) => e.bookingId), ['b1', 'b2']);
  });

  test('sends an event queued while running without being asked', () async {
    build();
    await service.start();
    await settle();

    await queue('b1');
    await until(queueIsEmpty);
    await settle();
    expect(remote.calls, hasLength(1));
  });

  test('an event without a result is not resent in a loop', () async {
    build();
    remote.responder = (_, body) {
      return TripEventsResponse(
        results: [
          EventResultDto(
            eventId: body.events.first.eventId,
            outcome: EventOutcomeDto.accepted,
          ),
        ],
      );
    };
    await queue('b1');
    await queue('b2');
    await queue('b3');
    await service.start();
    await settle();
    expect(remote.calls, hasLength(1));
  });

  test('a burst of requests is debounced into one round', () async {
    build();
    await queue('b1');
    remote.responder = (_, _) => const TripEventsResponse(results: []);
    await service.start();
    for (var i = 0; i < 20; i++) {
      service.requestSync();
    }
    await settle();

    expect(remote.calls, hasLength(1));
  });

  test('a correction made during a request is sent afterwards', () async {
    build();
    await seedPassenger(db, bookingId: 'b1');
    final gate = Completer<void>();
    remote.responder = (tripId, body) async {
      await gate.future;
      return FakeRemote.acceptAll(tripId, body);
    };
    await queue('b1');
    await service.start();
    await until(() => remote.calls.isNotEmpty);

    await queue('b1', type: TripEventType.noShow);
    service.requestSync();
    await settle();
    expect(remote.calls, hasLength(1));

    gate.complete();
    await until(queueIsEmpty);
    expect(remote.calls.map((c) => c.$2.events.single.type), [
      'boarded',
      'no_show',
    ]);
  });

  test('retries a network error until it succeeds', () async {
    build();
    var failures = 2;
    remote.responder = (tripId, body) {
      if (failures-- > 0) throw networkError();
      return FakeRemote.acceptAll(tripId, body);
    };
    await queue('b1');
    await service.start();

    await until(queueIsEmpty);
    expect(remote.calls, hasLength(3));
  });

  for (final status in [500, 503, 408, 429]) {
    test('retries a $status', () async {
      build();
      var failed = false;
      remote.responder = (tripId, body) {
        if (!failed) {
          failed = true;
          throw httpError(status);
        }
        return FakeRemote.acceptAll(tripId, body);
      };
      await queue('b1');
      await service.start();

      await until(queueIsEmpty);
      expect(remote.calls, hasLength(2));
    });
  }

  test('exhausted retries keep events queued for the next trigger', () async {
    build(maxAttempts: 2);
    remote.responder = (_, _) => throw networkError();
    await queue('b1');
    await service.start();
    await settle();

    expect(remote.calls, hasLength(3));
    expect((await outboxRows(db)).single.status, OutboxStatus.pending);

    remote.responder = FakeRemote.acceptAll;
    service.requestSync();
    await until(queueIsEmpty);
  });

  test('a 401 is not retried and keeps events queued', () async {
    build();
    remote.responder = (_, _) => throw httpError(401);
    await queue('b1');
    await service.start();
    await settle();

    expect(remote.calls, hasLength(1));
    expect((await outboxRows(db)).single.status, OutboxStatus.pending);
  });

  test('a refused request fails its events and the next trip still sends',
      () async {
    build();
    await seedPassenger(db, bookingId: 'b1');
    remote.responder = (tripId, body) {
      if (tripId == 'trip_1') throw httpError(422);
      return FakeRemote.acceptAll(tripId, body);
    };
    await queue('b1');
    await queue('x1', tripId: 'trip_2');
    await service.start();
    await until(() async => (await outboxRows(db)).length == 1);

    final row = (await outboxRows(db)).single;
    expect(row.entityId, 'b1');
    expect(row.status, OutboxStatus.rejected);
    expect(row.lastError, 'Request refused (422)');
    expect(remote.calls.map((c) => c.$1), ['trip_1', 'trip_2']);
  });

  test('an unexpected error does not stop later rounds', () async {
    build();
    remote.responder = (_, _) => throw StateError('bad payload');
    await queue('b1');
    await service.start();
    await settle();
    expect(remote.calls, hasLength(1));

    remote.responder = FakeRemote.acceptAll;
    service.requestSync();
    await until(queueIsEmpty);
  });

  test('a hung request times out and is retried', () async {
    build(requestTimeout: const Duration(milliseconds: 30));
    remote.responder = (tripId, body) {
      if (remote.calls.length == 1) {
        return Completer<TripEventsResponse>().future;
      }
      return FakeRemote.acceptAll(tripId, body);
    };
    await queue('b1');
    await service.start();

    await until(queueIsEmpty);
    expect(remote.calls, hasLength(2));
  });

  test('waits while offline and sends when the network returns', () async {
    build(online: false);
    await queue('b1');
    await service.start();
    await settle();
    expect(remote.calls, isEmpty);

    connectivity.setOnline(true);
    await until(queueIsEmpty);
  });

  test('sends when the app resumes', () async {
    build(online: false);
    await queue('b1');
    await service.start();
    await settle();
    connectivity.setOnline(true, notify: false);
    await settle();
    expect(remote.calls, isEmpty);

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      binding.handleAppLifecycleStateChanged(state);
    }
    await until(queueIsEmpty);
  });

  test('dispose stops a waiting retry', () async {
    build(retryDelay: const Duration(milliseconds: 60));
    remote.responder = (_, _) => throw networkError();
    await queue('b1');
    await service.start();
    await until(() => remote.calls.isNotEmpty);

    await service.dispose();
    await settle();
    expect(remote.calls, hasLength(1));
  });
}
