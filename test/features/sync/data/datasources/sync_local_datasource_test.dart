import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:driver_boarding_app/core/database/app_database.dart';
import 'package:driver_boarding_app/core/database/outbox_writer.dart';
import 'package:driver_boarding_app/features/sync/data/datasources/impl/sync_local_datasource_impl.dart';
import 'package:driver_boarding_app/features/sync/data/models/trip_events_models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/test_db.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late SyncLocalDataSourceImpl local;

  setUp(() async {
    db = openTestDb();
    now = DateTime.utc(2026, 12, 8, 6);
    local = SyncLocalDataSourceImpl(db);
    for (final id in ['b1', 'b2', 'b3']) {
      await seedPassenger(db, bookingId: id);
    }
  });

  tearDown(() => db.close());

  Future<void> enqueue(
    String bookingId, {
    TripEventType type = TripEventType.boarded,
    String tripId = 'trip_1',
  }) async {
    await db.enqueueEvents([
      OutboxDraft(
        tripId: tripId,
        bookingId: bookingId,
        type: type,
        occurredAt: now,
      ),
    ], now: now);
  }

  Future<List<SyncOutboxData>> pending() async {
    return (await local.pendingRequests()).single;
  }

  EventResultDto result(
    SyncOutboxData event,
    EventOutcomeDto outcome, {
    String? reason,
  }) {
    return EventResultDto(
      eventId: event.eventId,
      outcome: outcome,
      reason: reason,
    );
  }

  group('enqueue', () {
    test('rolls back with the local write it belongs to', () async {
      await expectLater(
        db.transaction(() async {
          await enqueue('b1');
          throw StateError('local write failed');
        }),
        throwsStateError,
      );
      expect(await outboxRows(db), isEmpty);
    });

    test('a correction replaces an unsent event', () async {
      await enqueue('b1');
      await enqueue('b1', type: TripEventType.noShow);

      final rows = await outboxRows(db);
      expect(rows, hasLength(1));
      expect(rows.single.type, TripEventType.noShow);
      expect(rows.single.payloadJson, contains('"type":"no_show"'));
    });

    test('a correction replaces an event that is being sent', () async {
      await enqueue('b1');
      final sending = await pending();
      await enqueue('b1', type: TripEventType.noShow);
      await local.saveResults(sending, [
        result(sending.single, EventOutcomeDto.rejected, reason: 'wrong_trip'),
      ]);

      final row = (await outboxRows(db)).single;
      expect(row.type, TripEventType.noShow);
      expect(row.status, OutboxStatus.pending);
    });
  });

  group('watchNewEvents', () {
    late int notifications;

    setUp(() {
      notifications = 0;
      final subscription = local.watchNewEvents().listen((_) {
        notifications++;
      });
      addTearDown(subscription.cancel);
    });

    test('reports a queued event once it is committed', () async {
      await db.transaction(() async {
        await enqueue('b1');
        await pumpEventQueue();
        expect(notifications, 0);
      });
      await pumpEventQueue();
      expect(notifications, 1);
    });

    test('ignores saved results', () async {
      await enqueue('b1');
      await enqueue('b2');
      final events = await pending();
      await pumpEventQueue();
      notifications = 0;

      await local.saveResults(events, [
        result(events.first, EventOutcomeDto.accepted),
        result(events.last, EventOutcomeDto.rejected),
      ]);
      await pumpEventQueue();
      expect(notifications, 0);
    });
  });

  group('pendingRequests', () {
    test('is empty when nothing is queued', () async {
      expect(await local.pendingRequests(), isEmpty);
    });

    test('groups events by trip, oldest first', () async {
      await enqueue('b1');
      await enqueue('x1', tripId: 'trip_2');
      await enqueue('b2');

      final requests = await local.pendingRequests();
      expect(requests.map((r) => r.map((e) => e.entityId)), [
        ['b1', 'b2'],
        ['x1'],
      ]);
    });

    test('splits a trip that exceeds the limit', () async {
      await enqueue('b1');
      await enqueue('b2');
      await enqueue('b3');

      final requests = await local.pendingRequests(maxEvents: 2);
      expect(requests.map((r) => r.map((e) => e.entityId)), [
        ['b1', 'b2'],
        ['b3'],
      ]);
    });

    test('skips rejected events', () async {
      await enqueue('b1');
      final events = await pending();
      await local.saveResults(events, [
        result(events.single, EventOutcomeDto.rejected),
      ]);
      expect(await local.pendingRequests(), isEmpty);
    });
  });

  group('saveResults', () {
    for (final outcome in [
      EventOutcomeDto.accepted,
      EventOutcomeDto.duplicate,
    ]) {
      test('${outcome.name} clears the event',
          () async {
        await enqueue('b1');
        final events = await pending();
        await local.saveResults(events, [result(events.single, outcome)]);

        expect(await outboxRows(db), isEmpty);
      });
    }

    test('rejection keeps the event and its reason',
        () async {
      await enqueue('b1');
      final events = await pending();
      await local.saveResults(events, [
        result(
          events.single,
          EventOutcomeDto.rejected,
          reason: 'booking_cancelled',
        ),
      ]);

      final row = (await outboxRows(db)).single;
      expect(row.status, OutboxStatus.rejected);
      expect(row.lastError, 'booking_cancelled');
    });

    test('missing and unknown results leave events pending', () async {
      await enqueue('b1');
      await enqueue('b2');
      final events = await pending();
      await local.saveResults(events, [
        result(events.first, EventOutcomeDto.unknown),
      ]);

      final rows = await outboxRows(db);
      expect(rows, hasLength(2));
      expect(rows.every((r) => r.status == OutboxStatus.pending), isTrue);
    });
  });

  group('failed events', () {
    Future<int> rejectB1() async {
      await enqueue('b1');
      final events = await pending();
      await local.saveResults(events, [
        result(events.single, EventOutcomeDto.rejected, reason: 'wrong_trip'),
      ]);
      return events.single.id;
    }

    test('retry sends the event again from scratch', () async {
      final id = await rejectB1();
      await local.retryFailed(id);

      final row = (await outboxRows(db)).single;
      expect(row.status, OutboxStatus.pending);
      expect(row.lastError, isNull);
    });

    test('discard removes it', () async {
      final id = await rejectB1();
      await local.discardFailed(id);

      expect(await outboxRows(db), isEmpty);
    });

    test('watchSnapshot splits queue and failed', () async {
      await rejectB1();
      await enqueue('b2');

      final snapshot = await local.watchSnapshot().first;
      expect(snapshot.queue.map((e) => e.bookingId), ['b2']);
      expect(snapshot.failed.map((e) => e.bookingId), ['b1']);
      expect(snapshot.pendingCount, 1);
    });
  });

  group('watchSnapshot', () {
    test('carries the passenger name and seat on each event', () async {
      await (db.update(db.passengers)..where((p) => p.bookingId.equals('b1')))
          .write(const PassengersCompanion(seat: Value('4B')));
      await enqueue('b1');

      final snapshot = await local.watchSnapshot().first;

      expect(snapshot.queue.single.passengerName, 'Passenger b1');
      expect(snapshot.queue.single.seat, '4B');
      expect(snapshot.queue.single.who, 'Passenger b1 · 4B');
    });

    test('counts accepted and duplicate results but not rejected', () async {
      await enqueue('b1');
      await enqueue('b2');
      await enqueue('b3');
      final events = await pending();

      await local.saveResults(events, [
        result(events[0], EventOutcomeDto.accepted),
        result(events[1], EventOutcomeDto.duplicate),
        result(events[2], EventOutcomeDto.rejected, reason: 'cancelled'),
      ]);

      final snapshot = await local.watchSnapshot().first;
      expect(snapshot.acceptedCount, 2);
      expect(snapshot.rejectedCount, 1);
      expect(snapshot.pendingCount, 0);
    });

    test('records when the server last answered', () async {
      expect((await local.watchSnapshot().first).lastSyncAt, isNull);
      await enqueue('b1');
      final events = await pending();

      await local.saveResults(events, [
        result(events.single, EventOutcomeDto.accepted),
      ]);

      expect((await local.watchSnapshot().first).lastSyncAt, isNotNull);
    });
  });
}
