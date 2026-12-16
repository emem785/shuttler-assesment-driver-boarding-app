import 'package:drift/native.dart';
import 'package:driver_boarding_app/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_db.dart';

const _versionTwoStatements = [
  'CREATE TABLE passengers ('
      'booking_id TEXT NOT NULL PRIMARY KEY, '
      'trip_id TEXT NOT NULL, '
      'pickup_stop_id TEXT NOT NULL, '
      'full_name TEXT NOT NULL, '
      "seat TEXT NOT NULL DEFAULT '', "
      "boarding_code TEXT NOT NULL DEFAULT '', "
      'status TEXT NOT NULL, '
      "sync_status TEXT NOT NULL DEFAULT 'synced', "
      'rejection_reason TEXT NULL, '
      'updated_at TEXT NOT NULL)',
  'INSERT INTO passengers (booking_id, trip_id, pickup_stop_id, full_name, '
      'status, sync_status, rejection_reason, updated_at) VALUES '
      "('b1', 'trip_1', 'stop_1', 'Passenger b1', 'boarded', 'failed', "
      "'wrong_trip', '2026-12-08T06:00:00.000Z')",
  'CREATE TABLE sync_outbox ('
      'id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
      'event_id TEXT NOT NULL UNIQUE, '
      'trip_id TEXT NOT NULL, '
      'entity_id TEXT NOT NULL, '
      'type TEXT NOT NULL, '
      'payload_json TEXT NOT NULL, '
      'occurred_at TEXT NOT NULL, '
      "status TEXT NOT NULL DEFAULT 'pending', "
      'attempts INTEGER NOT NULL DEFAULT 0, '
      'next_retry_at TEXT NULL, '
      'last_error TEXT NULL, '
      'created_at TEXT NOT NULL)',
  'CREATE INDEX idx_outbox_status_retry ON sync_outbox (status, next_retry_at)',
  'CREATE INDEX idx_outbox_entity ON sync_outbox (entity_id)',
];

void main() {
  test('version 3 keeps every queued event and maps old statuses', () async {
    const oldStatuses = ['pending', 'inFlight', 'rejected', 'dead'];
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          _versionTwoStatements.forEach(raw.execute);
          for (final status in oldStatuses) {
            raw.execute(
              'INSERT INTO sync_outbox (event_id, trip_id, entity_id, type, '
              'payload_json, occurred_at, status, attempts, next_retry_at, '
              "last_error, created_at) VALUES ('event_$status', 'trip_1', "
              "'booking_$status', 'boarded', '{}', '2026-12-08T06:00:00.000Z', "
              "'$status', 4, '2026-12-08T06:01:00.000Z', 'error_$status', "
              "'2026-12-08T06:00:00.000Z')",
            );
          }
          raw.execute('PRAGMA user_version = 2');
        },
      ),
    );
    addTearDown(db.close);

    final rows = await outboxRows(db);

    expect(rows.map((r) => r.eventId), [
      'event_pending',
      'event_inFlight',
      'event_rejected',
      'event_dead',
    ]);
    expect(rows.map((r) => r.status), [
      OutboxStatus.pending,
      OutboxStatus.pending,
      OutboxStatus.rejected,
      OutboxStatus.rejected,
    ]);
    expect(rows.last.lastError, 'error_dead');

    final columns = await db
        .customSelect("SELECT name FROM pragma_table_info('sync_outbox')")
        .map((row) => row.read<String>('name'))
        .get();
    expect(columns, isNot(contains('attempts')));
    expect(columns, isNot(contains('next_retry_at')));

    final indexes = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'index' "
          "AND tbl_name = 'sync_outbox' AND name LIKE 'idx_%'",
        )
        .map((row) => row.read<String>('name'))
        .get();
    expect(indexes, ['idx_outbox_entity']);
  });

  test('version 4 drops passenger sync columns and keeps passengers', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          _versionTwoStatements.forEach(raw.execute);
          raw.execute('PRAGMA user_version = 2');
        },
      ),
    );
    addTearDown(db.close);

    final kept = await passenger(db, 'b1');
    expect(kept.status, PassengerStatus.boarded);
    expect(kept.fullName, 'Passenger b1');

    final columns = await db
        .customSelect("SELECT name FROM pragma_table_info('passengers')")
        .map((row) => row.read<String>('name'))
        .get();
    expect(columns, isNot(contains('sync_status')));
    expect(columns, isNot(contains('rejection_reason')));
  });
}
