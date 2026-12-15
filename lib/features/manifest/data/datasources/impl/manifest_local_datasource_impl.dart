import 'package:drift/drift.dart';

import '../../../../../core/database/app_database.dart';
import '../manifest_local_datasource.dart';

class ManifestLocalDataSourceImpl implements ManifestLocalDataSource {
  ManifestLocalDataSourceImpl(this._db);

  final AppDatabase _db;

  @override
  Future<void> replaceManifest({
    required String tripId,
    required int version,
    required List<RouteStop> stops,
    required List<Passenger> passengers,
  }) {
    return _db.transaction(() async {
      final keep = await _db.bookingsWithOpenEvents();

      await (_db.delete(
        _db.routeStops,
      )..where((s) => s.tripId.equals(tripId))).go();
      await _db.batch((b) => b.insertAll(_db.routeStops, stops));

      await (_db.delete(_db.passengers)..where(
            (p) => p.tripId.equals(tripId) & p.bookingId.isNotIn(keep),
          ))
          .go();
      await _db.batch(
        (b) => b.insertAll(_db.passengers, [
          for (final p in passengers)
            if (!keep.contains(p.bookingId))
              p.copyWith(
                syncStatus: PassengerSyncStatus.synced,
                rejectionReason: const Value(null),
              ),
        ], mode: InsertMode.insertOrReplace),
      );

      await _db
          .into(_db.tripMeta)
          .insertOnConflictUpdate(
            TripMetaCompanion.insert(
              tripId: tripId,
              manifestVersion: Value(version),
            ),
          );
    });
  }

  @override
  Stream<List<Passenger>> watchPassengers(String tripId) {
    return (_db.select(_db.passengers)
          ..where((p) => p.tripId.equals(tripId))
          ..orderBy([(p) => OrderingTerm.asc(p.fullName)]))
        .watch();
  }

  @override
  Stream<List<RouteStop>> watchStops(String tripId) {
    return (_db.select(_db.routeStops)
          ..where((s) => s.tripId.equals(tripId))
          ..orderBy([(s) => OrderingTerm.asc(s.sequenceOrder)]))
        .watch();
  }

  @override
  Future<int> manifestVersion(String tripId) {
    return _db.manifestVersion(tripId);
  }
}
