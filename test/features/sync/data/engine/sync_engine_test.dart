import 'dart:async';

import 'package:driver_boarding_app/core/database/app_database.dart';
import 'package:driver_boarding_app/core/database/outbox_writer.dart';
import 'package:driver_boarding_app/features/sync/data/datasources/impl/sync_local_datasource_impl.dart';
import 'package:driver_boarding_app/features/sync/data/engine/sync_engine.dart';
import 'package:driver_boarding_app/features/sync/data/models/trip_events_models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/test_db.dart';
import 'fake_remote.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late FakeRemote remote;
  late SyncEngine engine;

  setUp(() async {
    db = openTestDb();
    now = DateTime.utc(2026, 12, 8, 6);
    remote = FakeRemote();
    engine = SyncEngine(
      local: SyncLocalDataSourceImpl(
        db,
        clock: () => now,
        maxJitter: Duration.zero,
      ),
      remote: remote,
    );
    for (final id in ['b1', 'b2']) {
      await seedPassenger(db, bookingId: id);
      await db.enqueueEvents([
        OutboxDraft(
          tripId: 'trip_1',
          bookingId: id,
          type: TripEventType.boarded,
          occurredAt: now,
        ),
      ], now: now);
    }
  });

  tearDown(() => db.close());

  test('sends the queue as one request and clears it', () async {
    final result = await engine.drainOnce();

    expect(remote.calls, hasLength(1));
    final (tripId, body) = remote.calls.single;
    expect(tripId, 'trip_1');
    expect(body.deviceId, startsWith('dev_'));
    expect(body.events.map((e) => e.bookingId), ['b1', 'b2']);
    expect(body.events.first.type, 'boarded');
    expect(result.settle.succeeded, 2);
    expect(await outboxRows(db), isEmpty);
  });

  test('maps duplicate to success and rejected to its reason', () async {
    remote.responder = (_, body) => TripEventsResponse(
      results: [
        EventResultDto(
          eventId: body.events[0].eventId,
          outcome: EventOutcomeDto.duplicate,
        ),
        EventResultDto(
          eventId: body.events[1].eventId,
          outcome: EventOutcomeDto.rejected,
          reason: 'already_boarded_elsewhere',
        ),
      ],
    );
    final result = await engine.drainOnce();

    expect(result.settle.succeeded, 1);
    expect(result.settle.rejected, 1);
    expect(
      (await passenger(db, 'b2')).rejectionReason,
      'already_boarded_elsewhere',
    );
  });

  test('network errors are retried later', () async {
    remote.responder = (_, _) => throw networkError();
    final result = await engine.drainOnce();

    expect(result.settle.transient, 2);
    expect(result.madeProgress, isFalse);
    final rows = await outboxRows(db);
    expect(rows.every((r) => r.status == OutboxStatus.pending), isTrue);
    expect(rows.first.lastError, 'Network error');
  });

  test('honours Retry-After on 503', () async {
    remote.responder = (_, _) => throw httpError(
      503,
      headers: {
        'retry-after': ['120'],
      },
    );
    await engine.drainOnce();
    expect(
      (await outboxRows(db)).first.nextRetryAt,
      now.add(const Duration(seconds: 120)),
    );
  });

  test('401 pauses sync without spending attempts', () async {
    remote.responder = (_, _) => throw httpError(401);
    final result = await engine.drainOnce();

    expect(result.authRequired, isTrue);
    expect(engine.isAuthBlocked, isTrue);
    final rows = await outboxRows(db);
    expect(rows.every((r) => r.attempts == 0), isTrue);
    expect(rows.every((r) => r.status == OutboxStatus.pending), isTrue);

    await engine.drainOnce();
    expect(remote.calls, hasLength(1), reason: 'paused: no new request');

    remote.responder = FakeRemote.acceptAll;
    engine.resume();
    await engine.drainOnce();
    expect(await outboxRows(db), isEmpty);
  });

  test('concurrent callers share one round', () async {
    final gate = Completer<void>();
    remote.responder = (tripId, body) async {
      await gate.future;
      return FakeRemote.acceptAll(tripId, body);
    };

    final first = engine.drainOnce();
    final second = engine.drainOnce();
    gate.complete();

    expect(identical(await first, await second), isTrue);
    expect(remote.calls, hasLength(1));
  });

  test('flags a newer server manifest', () async {
    await db
        .into(db.tripMeta)
        .insert(TripMetaCompanion.insert(tripId: 'trip_1'));
    remote.responder = (tripId, body) => TripEventsResponse(
      results: FakeRemote.acceptAll(tripId, body).results,
      manifestVersion: 8,
    );

    final result = await engine.drainOnce();
    expect(result.manifestStale, isTrue);
    expect(result.serverManifestVersion, 8);
  });
}
