import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:driver_boarding_app/core/database/app_database.dart';
import 'package:driver_boarding_app/core/database/outbox_writer.dart';
import 'package:driver_boarding_app/features/sync/data/datasources/impl/sync_local_datasource_impl.dart';
import 'package:driver_boarding_app/features/sync/domain/entities/item_outcome.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/test_db.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late SyncLocalDataSourceImpl local;

  setUp(() async {
    db = openTestDb();
    now = DateTime.utc(2026, 12, 8, 6);
    local = SyncLocalDataSourceImpl(
      db,
      clock: () => now,
      maxAttempts: 3,
      maxJitter: Duration.zero,
    );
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
    await (db.update(db.passengers)
          ..where((p) => p.bookingId.equals(bookingId)))
        .write(
          const PassengersCompanion(
            syncStatus: Value(PassengerSyncStatus.pending),
          ),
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

    test('a correction queues behind an event already in flight', () async {
      await enqueue('b1');
      await local.claimDueBatch();
      await enqueue('b1', type: TripEventType.noShow);

      final rows = await outboxRows(db);
      expect(rows.map((r) => r.status), [
        OutboxStatus.inFlight,
        OutboxStatus.pending,
      ]);
    });
  });

  group('claimDueBatch', () {
    test('claims one event per booking, oldest first', () async {
      await enqueue('b1');
      await local.claimDueBatch();
      await enqueue('b1', type: TripEventType.noShow);
      await enqueue('b2');

      final batch = await local.claimDueBatch();
      expect(batch.map((r) => r.entityId), ['b2']);
    });

    test('claims a single trip per batch and respects the limit', () async {
      await seedPassenger(db, bookingId: 'x1', tripId: 'trip_2');
      await enqueue('b1');
      await enqueue('x1', tripId: 'trip_2');
      await enqueue('b2');
      await enqueue('b3');

      final batch = await local.claimDueBatch(limit: 2);
      expect(batch.map((r) => r.entityId), ['b1', 'b2']);
      expect(batch.every((r) => r.tripId == 'trip_1'), isTrue);
    });

    test('skips events waiting on back-off', () async {
      await enqueue('b1');
      final claimed = await local.claimDueBatch();
      await local.settle(claimed, {
        claimed.single.eventId: const ItemTransientFailure('offline'),
      });

      expect(await local.claimDueBatch(), isEmpty);
      now = now.add(const Duration(seconds: 3));
      expect(await local.claimDueBatch(), hasLength(1));
    });
  });

  group('settle', () {
    test('success deletes the event and marks the passenger synced', () async {
      await enqueue('b1');
      final claimed = await local.claimDueBatch();
      final result = await local.settle(claimed, {
        claimed.single.eventId: const ItemSucceeded(),
      });

      expect(result.succeeded, 1);
      expect(await outboxRows(db), isEmpty);
      expect((await passenger(db, 'b1')).syncStatus, PassengerSyncStatus.synced);
    });

    test('success keeps the passenger pending while newer events wait',
        () async {
      await enqueue('b1');
      final claimed = await local.claimDueBatch();
      await enqueue('b1', type: TripEventType.noShow);
      await local.settle(claimed, {
        claimed.single.eventId: const ItemSucceeded(),
      });

      expect(
        (await passenger(db, 'b1')).syncStatus,
        PassengerSyncStatus.pending,
      );
    });

    test('rejection keeps the reason and marks the passenger failed',
        () async {
      await enqueue('b1');
      final claimed = await local.claimDueBatch();
      await local.settle(claimed, {
        claimed.single.eventId: const ItemRejected('booking_cancelled'),
      });

      final row = (await outboxRows(db)).single;
      expect(row.status, OutboxStatus.rejected);
      expect(row.lastError, 'booking_cancelled');
      final p = await passenger(db, 'b1');
      expect(p.syncStatus, PassengerSyncStatus.failed);
      expect(p.rejectionReason, 'booking_cancelled');
    });

    test('rejection of an older event does not hide a newer one', () async {
      await enqueue('b1');
      final claimed = await local.claimDueBatch();
      await enqueue('b1', type: TripEventType.noShow);
      await local.settle(claimed, {
        claimed.single.eventId: const ItemRejected('wrong_trip'),
      });

      expect(
        (await passenger(db, 'b1')).syncStatus,
        PassengerSyncStatus.pending,
      );
    });

    test('a missing outcome counts as transient with back-off', () async {
      await enqueue('b1');
      final claimed = await local.claimDueBatch();
      final result = await local.settle(claimed, const {});

      expect(result.transient, 1);
      final row = (await outboxRows(db)).single;
      expect(row.status, OutboxStatus.pending);
      expect(row.attempts, 1);
      expect(row.nextRetryAt, now.add(const Duration(seconds: 2)));
    });

    test('Retry-After wins over a shorter back-off', () async {
      await enqueue('b1');
      final claimed = await local.claimDueBatch();
      await local.settle(claimed, {
        claimed.single.eventId: const ItemTransientFailure(
          'busy',
          retryAfter: Duration(seconds: 30),
        ),
      });
      expect(
        (await outboxRows(db)).single.nextRetryAt,
        now.add(const Duration(seconds: 30)),
      );
    });

    test('an event becomes dead after maxAttempts', () async {
      await enqueue('b1');
      for (var i = 0; i < 3; i++) {
        now = now.add(const Duration(minutes: 5));
        final claimed = await local.claimDueBatch();
        await local.settle(claimed, const {});
      }
      final row = (await outboxRows(db)).single;
      expect(row.status, OutboxStatus.dead);
      expect(row.attempts, 3);
      expect((await passenger(db, 'b1')).syncStatus, PassengerSyncStatus.failed);
    });

    test('released events go back without counting an attempt', () async {
      await enqueue('b1');
      final claimed = await local.claimDueBatch();
      await local.settle(claimed, {
        claimed.single.eventId: const ItemReleased(),
      });
      final row = (await outboxRows(db)).single;
      expect(row.status, OutboxStatus.pending);
      expect(row.attempts, 0);
    });
  });

  test('resetStaleInFlight puts claimed events back', () async {
    await enqueue('b1');
    await local.claimDueBatch();
    await local.resetStaleInFlight();
    expect((await outboxRows(db)).single.status, OutboxStatus.pending);
  });

  test('earliestRetryAt ignores events blocked behind another', () async {
    await enqueue('b1');
    final claimed = await local.claimDueBatch();
    await local.settle(claimed, const {});

    await enqueue('b1', type: TripEventType.noShow);

    expect(await local.earliestRetryAt(), now.add(const Duration(seconds: 2)));
  });

  group('failed events', () {
    Future<int> rejectB1() async {
      await enqueue('b1');
      final claimed = await local.claimDueBatch();
      await local.settle(claimed, {
        claimed.single.eventId: const ItemRejected('wrong_trip'),
      });
      return claimed.single.id;
    }

    test('retry sends the event again from scratch', () async {
      final id = await rejectB1();
      await local.retryFailed(id);

      final row = (await outboxRows(db)).single;
      expect(row.status, OutboxStatus.pending);
      expect(row.attempts, 0);
      expect(
        (await passenger(db, 'b1')).syncStatus,
        PassengerSyncStatus.pending,
      );
    });

    test('discard removes it and clears the passenger', () async {
      final id = await rejectB1();
      await local.discardFailed(id);

      expect(await outboxRows(db), isEmpty);
      final p = await passenger(db, 'b1');
      expect(p.syncStatus, PassengerSyncStatus.synced);
      expect(p.rejectionReason, isNull);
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
}
