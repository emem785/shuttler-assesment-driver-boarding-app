import 'package:drift/drift.dart';

import 'app_database.dart';
import 'current_stop_key.dart';

extension TripStops on AppDatabase {
  Selectable<RouteStop> stopsInOrder(String tripId) {
    return select(routeStops)
      ..where((s) => s.tripId.equals(tripId))
      ..orderBy([(s) => OrderingTerm.asc(s.sequenceOrder)]);
  }

  Future<String?> currentStopId(String tripId) async {
    final row = await (select(
      keyValues,
    )..where((k) => k.key.equals(currentStopKey(tripId)))).getSingleOrNull();
    return row?.value;
  }

  Future<void> saveCurrentStop(String tripId, String stopId) async {
    await into(keyValues).insertOnConflictUpdate(
      KeyValuesCompanion.insert(key: currentStopKey(tripId), value: stopId),
    );
  }
}
