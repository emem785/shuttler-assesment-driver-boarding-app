import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';

import 'enums.dart';
import 'tables.dart';

export 'enums.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [RouteStops, Passengers, TripMeta, KeyValues, SyncOutbox],
)
class AppDatabase extends _$AppDatabase {

  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'driver_boarding_db'));

  @override
  int get schemaVersion {
    return 4;
  }

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) {
        return m.createAll();
      },
      onUpgrade: (m, from, to) async {
        if (from < 2) {
          await m.addColumn(passengers, passengers.seat as GeneratedColumn);
          await m.addColumn(passengers, passengers.boardingCode as GeneratedColumn);
          await m.addColumn(tripMeta, tripMeta.routeName as GeneratedColumn);
        }
        if (from < 3) {
          await _simplifyOutbox(m);
        }
        if (from < 4) {
          await m.alterTable(TableMigration(passengers));
        }
      },
    );
  }

  Future<void> _simplifyOutbox(Migrator m) async {
    await customStatement(
      "UPDATE sync_outbox SET status = 'pending' WHERE status = 'inFlight'",
    );
    await customStatement(
      "UPDATE sync_outbox SET status = 'rejected' WHERE status = 'dead'",
    );
    await customStatement('DROP INDEX IF EXISTS idx_outbox_status_retry');
    await m.alterTable(TableMigration(syncOutbox));
  }

  static const _deviceIdKey = 'device_id';

  Future<String> deviceId() {
    return transaction(() async {
      final existing = await (select(
        keyValues,
      )..where((t) => t.key.equals(_deviceIdKey))).getSingleOrNull();
      if (existing != null) return existing.value;

      final id = 'dev_${const Uuid().v4()}';
      await into(
        keyValues,
      ).insert(KeyValuesCompanion.insert(key: _deviceIdKey, value: id));
      return id;
    });
  }

  Future<int> manifestVersion(String tripId) async {
    final row = await (select(
      tripMeta,
    )..where((t) => t.tripId.equals(tripId))).getSingleOrNull();
    return row?.manifestVersion ?? 0;
  }

  Future<Set<String>> bookingsInOutbox({OutboxStatus? status}) async {
    final query = selectOnly(syncOutbox, distinct: true)
      ..addColumns([syncOutbox.entityId]);
    if (status != null) {
      query.where(syncOutbox.status.equalsValue(status));
    }
    final rows = await query.get();
    return {for (final row in rows) row.read(syncOutbox.entityId)!};
  }
}
