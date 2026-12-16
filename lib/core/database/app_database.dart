import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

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

  Future<int> manifestVersion(String tripId) async {
    final row = await (select(tripMeta)
      ..where((t) => t.tripId.equals(tripId))).getSingleOrNull();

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
