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
    return 1;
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

  Future<Set<String>> bookingsWithOpenEvents([Iterable<String>? bookingIds]) {
    final query = selectOnly(syncOutbox, distinct: true)
      ..addColumns([syncOutbox.entityId])
      ..where(
        syncOutbox.status.isInValues([
          OutboxStatus.pending,
          OutboxStatus.inFlight,
        ]),
      );
    if (bookingIds != null) {
      query.where(syncOutbox.entityId.isIn(bookingIds));
    }
    return query.map((r) => r.read(syncOutbox.entityId)!).get().then(
      (ids) => ids.toSet(),
    );
  }
}
