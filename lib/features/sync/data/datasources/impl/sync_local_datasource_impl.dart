import 'package:collection/collection.dart';
import 'package:drift/drift.dart';

import '../../../../../core/database/app_database.dart';
import '../../../../../core/database/server_version_key.dart';
import '../../../domain/entities/sync_event_entity.dart';
import '../../models/trip_events_models.dart';
import '../sync_local_datasource.dart';

class SyncLocalDataSourceImpl implements SyncLocalDataSource {
  SyncLocalDataSourceImpl(this._db);

  final AppDatabase _db;

  $SyncOutboxTable get _outbox {
    return _db.syncOutbox;
  }

  @override
  Stream<void> watchNewEvents() {
    return _db.tableUpdates(
      TableUpdateQuery.onTable(_outbox, limitUpdateKind: UpdateKind.insert),
    );
  }

  @override
  Future<List<List<SyncOutboxData>>> pendingRequests({
    int maxEvents = 25,
  }) async {
    final rows = await (_db.select(_outbox)
              ..where((t) => t.status.equalsValue(OutboxStatus.pending))
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
              .get();

    final eventsByTrip = rows.groupListsBy((row) => row.tripId).values;

    return eventsByTrip
              .expand((events) => events.slices(maxEvents))
              .toList();
  }

  @override
  Future<void> saveResults(
    List<SyncOutboxData> events,
    List<EventResultDto> results, {
    int? manifestVersion,
  }) {
    final resultByEventId = {for (final r in results) r.eventId: r};

    return _db.transaction(() async {
      var acceptedNow = 0;
      var answered = 0;

      for (final event in events) {
        final result = resultByEventId[event.eventId];
        switch (result?.outcome) {
          case EventOutcomeDto.accepted || EventOutcomeDto.duplicate:
            acceptedNow++;
            answered++;
            await _deleteOutboxEvent(event);
          case EventOutcomeDto.rejected:
            final reason = result?.reason ?? 'rejected';
            answered++;
            await _saveRejectedEvent(event, reason);
            if (reason == bookingCancelledReason) {
              await _cancelBooking(event.entityId);
            }
          case EventOutcomeDto.unknown || null:
            break;
        }
      }

      if (manifestVersion != null && events.isNotEmpty) {
        await _storeServerVersion(events.first.tripId, manifestVersion);
      }
      if (acceptedNow > 0) {
        await _addToCounter(_acceptedCountKey, acceptedNow);
      }
      if (answered > 0) {
        await _writeValue(_lastSyncAtKey, DateTime.now().toUtc().toIso8601String());
      }
    });
  }

  static const _acceptedCountKey = 'sync_accepted_count';
  static const _lastSyncAtKey = 'sync_last_sync_at';

  Future<String?> _readValue(String key) async {
    final row = await (_db.select(
      _db.keyValues,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> _writeValue(String key, String value) {
    return _db
        .into(_db.keyValues)
        .insertOnConflictUpdate(KeyValuesCompanion.insert(key: key, value: value));
  }

  Future<void> _addToCounter(String key, int amount) async {
    final current = int.tryParse(await _readValue(key) ?? '') ?? 0;
    await _writeValue(key, '${current + amount}');
  }

  Future<void> _storeServerVersion(String tripId, int version) async {
    final key = serverVersionKey(tripId);
    final stored = int.tryParse(await _readValue(key) ?? '') ?? 0;
    if (version > stored) {
      await _writeValue(key, '$version');
    }
  }

  Future<void> _cancelBooking(String bookingId) async {
    await (_db.update(
      _db.passengers,
    )..where((p) => p.bookingId.equals(bookingId))).write(
      PassengersCompanion(
        status: const Value(PassengerStatus.cancelled),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  @override
  Future<String> deviceId() {
    return _db.deviceId();
  }

  @override
  Stream<SyncSnapshot> watchSnapshot() {
    return _db
        .customSelect(
          'SELECT 1',
          readsFrom: {_outbox, _db.passengers, _db.keyValues},
        )
        .watch()
        .asyncMap((_) {
          return _readSnapshot();
        });
  }

  Future<SyncSnapshot> _readSnapshot() async {
    final query = _db.select(_outbox).join([
      leftOuterJoin(
        _db.passengers,
        _db.passengers.bookingId.equalsExp(_outbox.entityId),
      ),
    ])..orderBy([OrderingTerm.asc(_outbox.id)]);

    final events = (await query.get()).map((row) {
      return _toEntity(row.readTable(_outbox), row.readTableOrNull(_db.passengers));
    }).toList();

    final lastSync = await _readValue(_lastSyncAtKey);

    return SyncSnapshot(
      queue: [
        for (final event in events)
          if (event.status == OutboxStatus.pending) event,
      ],
      failed: [
        for (final event in events.reversed)
          if (event.status == OutboxStatus.rejected) event,
      ],
      acceptedCount: int.tryParse(await _readValue(_acceptedCountKey) ?? '') ?? 0,
      lastSyncAt: lastSync == null ? null : DateTime.tryParse(lastSync),
    );
  }

  @override
  Future<void> retryFailed(int id) async {
    await (_db.update(_outbox)..where((t) => _isFailed(t, id))).write(
      const SyncOutboxCompanion(
        status: Value(OutboxStatus.pending),
        lastError: Value(null),
      ),
    );
  }

  @override
  Future<void> discardFailed(int id) async {
    await (_db.delete(_outbox)..where((t) => _isFailed(t, id))).go();
  }

  Expression<bool> _isFailed($SyncOutboxTable t, int id) {
    return t.id.equals(id) & t.status.equalsValue(OutboxStatus.rejected);
  }

  SyncEventEntity _toEntity(SyncOutboxData row, Passenger? passenger) {
    return SyncEventEntity(
      id: row.id,
      eventId: row.eventId,
      tripId: row.tripId,
      bookingId: row.entityId,
      type: row.type,
      status: row.status,
      occurredAt: row.occurredAt,
      passengerName: passenger?.fullName,
      seat: passenger?.seat,
      lastError: row.lastError,
    );
  }

  Future<void> _deleteOutboxEvent(SyncOutboxData event) async {
    await (_db.delete(_outbox)..where((t) => t.id.equals(event.id))).go();
  }
  
  Future<void> _saveRejectedEvent(SyncOutboxData event, String reason) async {
    await (_db.update(_outbox)..where((t) => t.id.equals(event.id))).write(
      SyncOutboxCompanion(
        status: const Value(OutboxStatus.rejected),
        lastError: Value(reason),
      ),
    );
  }
  
  
}
