import 'dart:math';

import 'package:drift/drift.dart';

import '../../../../../core/database/app_database.dart';
import '../../../domain/entities/item_outcome.dart';
import '../../../domain/entities/sync_event_entity.dart';
import '../sync_local_datasource.dart';

class SyncLocalDataSourceImpl implements SyncLocalDataSource {
  SyncLocalDataSourceImpl(
    this._db, {
    DateTime Function()? clock,
    Random? random,
    this.maxAttempts = 10,
    this.maxBackoff = const Duration(seconds: 60),
    this.maxJitter = const Duration(seconds: 1),
  }) : _clock = clock ?? DateTime.now,
       _random = random ?? Random();

  final AppDatabase _db;
  final DateTime Function() _clock;
  final Random _random;

  final int maxAttempts;
  final Duration maxBackoff;

  final Duration maxJitter;

  DateTime _now() {
    return _clock().toUtc();
  }

  $SyncOutboxTable get _outbox {
    return _db.syncOutbox;
  }

  @override
  Future<void> resetStaleInFlight() async {
    await (_db.update(_outbox)
          ..where((t) => t.status.equalsValue(OutboxStatus.inFlight)))
        .write(const SyncOutboxCompanion(status: Value(OutboxStatus.pending)));
  }

  Future<List<SyncOutboxData>> _dueHeads(DateTime now) async {
    final open = await (_db.select(_outbox)
          ..where(
            (t) => t.status.isInValues([
              OutboxStatus.pending,
              OutboxStatus.inFlight,
            ]),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();

    final seen = <String>{};
    final heads = <SyncOutboxData>[];
    for (final row in open) {
      if (!seen.add(row.entityId)) continue;
      if (row.status == OutboxStatus.pending) heads.add(row);
    }
    return heads;
  }

  bool _isDue(SyncOutboxData row, DateTime now) {
    final at = row.nextRetryAt;
    return at == null || !at.isAfter(now);
  }

  @override
  Future<List<SyncOutboxData>> claimDueBatch({int limit = 25}) {
    final now = _now();
    return _db.transaction(() async {
      final due = (await _dueHeads(now)).where((r) => _isDue(r, now));
      if (due.isEmpty) return const <SyncOutboxData>[];

      final tripId = due.first.tripId;
      final batch = due.where((r) => r.tripId == tripId).take(limit).toList();

      await (_db.update(_outbox)..where((t) => t.id.isIn(batch.map((r) => r.id))))
          .write(const SyncOutboxCompanion(status: Value(OutboxStatus.inFlight)));
      return batch;
    });
  }

  Duration _backoff(int attempts, Duration? retryAfter) {
    final exp = Duration(seconds: 1 << attempts.clamp(0, 6));
    final base = exp > maxBackoff ? maxBackoff : exp;
    final jitterMs = maxJitter.inMilliseconds;
    final jittered = jitterMs <= 0
        ? base
        : base + Duration(milliseconds: _random.nextInt(jitterMs));
    if (retryAfter != null && retryAfter > jittered) return retryAfter;
    return jittered;
  }

  @override
  Future<SettleResult> settle(
    List<SyncOutboxData> claimed,
    Map<String, ItemOutcome> outcomes,
  ) async {
    if (claimed.isEmpty) return const SettleResult();
    final now = _now();
    var succeeded = 0, rejected = 0, transient = 0, dead = 0, released = 0;

    final failures = <String, String>{};
    final touched = <String>{};

    await _db.transaction(() async {
      for (final row in claimed) {
        touched.add(row.entityId);
        final outcome =
            outcomes[row.eventId] ??
            const ItemTransientFailure('No result for this event');
        final byId = _db.update(_outbox)..where((t) => t.id.equals(row.id));

        switch (outcome) {
          case ItemSucceeded():
            succeeded++;
            await (_db.delete(_outbox)..where((t) => t.id.equals(row.id))).go();
          case ItemRejected(:final reason):
            rejected++;
            failures[row.entityId] = reason;
            await byId.write(
              SyncOutboxCompanion(
                status: const Value(OutboxStatus.rejected),
                lastError: Value(reason),
              ),
            );
          case ItemTransientFailure(:final error, :final retryAfter):
            final attempts = row.attempts + 1;
            if (attempts >= maxAttempts) {
              dead++;
              failures[row.entityId] = error;
              await byId.write(
                SyncOutboxCompanion(
                  status: const Value(OutboxStatus.dead),
                  attempts: Value(attempts),
                  lastError: Value(error),
                  nextRetryAt: const Value(null),
                ),
              );
            } else {
              transient++;
              await byId.write(
                SyncOutboxCompanion(
                  status: const Value(OutboxStatus.pending),
                  attempts: Value(attempts),
                  lastError: Value(error),
                  nextRetryAt: Value(now.add(_backoff(attempts, retryAfter))),
                ),
              );
            }
          case ItemReleased():
            released++;
            await byId.write(
              const SyncOutboxCompanion(status: Value(OutboxStatus.pending)),
            );
        }
      }
      await _refreshPassengers(touched, failures, now);
    });

    return SettleResult(
      succeeded: succeeded,
      rejected: rejected,
      transient: transient,
      dead: dead,
      released: released,
    );
  }

  Future<void> _refreshPassengers(
    Set<String> bookingIds,
    Map<String, String> failures,
    DateTime now,
  ) async {
    if (bookingIds.isEmpty) return;
    final stillOpen = await _db.bookingsWithOpenEvents(bookingIds);

    for (final bookingId in bookingIds) {
      final PassengersCompanion change;
      if (stillOpen.contains(bookingId)) {
        change = const PassengersCompanion(
          syncStatus: Value(PassengerSyncStatus.pending),
        );
      } else if (failures.containsKey(bookingId)) {
        change = PassengersCompanion(
          syncStatus: const Value(PassengerSyncStatus.failed),
          rejectionReason: Value(failures[bookingId]),
        );
      } else {

        change = const PassengersCompanion(
          syncStatus: Value(PassengerSyncStatus.synced),
          rejectionReason: Value(null),
        );
      }
      await (_db.update(
        _db.passengers,
      )..where((p) => p.bookingId.equals(bookingId))).write(change);
    }
  }

  @override
  Future<DateTime?> earliestRetryAt() async {
    final now = _now();
    DateTime? earliest;
    for (final row in await _dueHeads(now)) {
      final at = row.nextRetryAt ?? now;
      if (earliest == null || at.isBefore(earliest)) earliest = at;
    }
    return earliest;
  }

  @override
  Future<String> deviceId() {
    return _db.deviceId();
  }

  @override
  Future<int> manifestVersion(String tripId) {
    return _db.manifestVersion(tripId);
  }

  @override
  Stream<SyncSnapshot> watchSnapshot() {
    final query = _db.select(_outbox)
      ..orderBy([(t) => OrderingTerm.asc(t.id)]);
    return query.watch().map((rows) {
      final entities = rows.map(_toEntity);
      return SyncSnapshot(
        queue: entities.where((e) => e.status.isOpen).toList(),
        failed: entities.where((e) => !e.status.isOpen).toList().reversed
            .toList(),
      );
    });
  }

  @override
  Future<void> retryFailed(int id) {
    return _db.transaction(() async {
      final row = await _failedRow(id);
      if (row == null) return;
      await (_db.update(_outbox)..where((t) => t.id.equals(id))).write(
        const SyncOutboxCompanion(
          status: Value(OutboxStatus.pending),
          attempts: Value(0),
          nextRetryAt: Value(null),
          lastError: Value(null),
        ),
      );
      await (_db.update(_db.passengers)
            ..where((p) => p.bookingId.equals(row.entityId)))
          .write(
            const PassengersCompanion(
              syncStatus: Value(PassengerSyncStatus.pending),
              rejectionReason: Value(null),
            ),
          );
    });
  }

  @override
  Future<void> discardFailed(int id) {
    return _db.transaction(() async {
      final row = await _failedRow(id);
      if (row == null) return;
      await (_db.delete(_outbox)..where((t) => t.id.equals(id))).go();

      final others = await (_db.select(_outbox)
            ..where((t) => t.entityId.equals(row.entityId))
            ..limit(1))
          .get();
      if (others.isEmpty) {
        await (_db.update(_db.passengers)
              ..where((p) => p.bookingId.equals(row.entityId)))
            .write(
              const PassengersCompanion(
                syncStatus: Value(PassengerSyncStatus.synced),
                rejectionReason: Value(null),
              ),
            );
      }
    });
  }

  Future<SyncOutboxData?> _failedRow(int id) {
    return (_db.select(_outbox)..where(
          (t) =>
              t.id.equals(id) &
              t.status.isInValues([OutboxStatus.rejected, OutboxStatus.dead]),
        ))
        .getSingleOrNull();
  }

  SyncEventEntity _toEntity(SyncOutboxData r) {
    return SyncEventEntity(
      id: r.id,
      eventId: r.eventId,
      tripId: r.tripId,
      bookingId: r.entityId,
      type: r.type,
      status: r.status,
      attempts: r.attempts,
      occurredAt: r.occurredAt,
      nextRetryAt: r.nextRetryAt,
      lastError: r.lastError,
    );
  }
}
