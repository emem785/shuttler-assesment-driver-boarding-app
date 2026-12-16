import 'package:drift/drift.dart';

import '../../../../../core/database/app_database.dart';
import '../../../../../core/database/current_stop_key.dart';
import '../../../../../core/database/server_version_key.dart';
import '../manifest_local_datasource.dart';

class ManifestLocalDataSourceImpl implements ManifestLocalDataSource {
  ManifestLocalDataSourceImpl(this._db);

  final AppDatabase _db;

  @override
  Future<void> replaceManifest({
    required String tripId,
    required int version,
    required String routeName,
    required List<RouteStop> stops,
    required List<Passenger> passengers,
  }) {
    return _db.transaction(() async {
      final inOutbox = await _db.bookingsInOutbox();
      final unsent = await _db.bookingsInOutbox(status: OutboxStatus.pending);

      await _deleteInvalidStops(stops, tripId);
      await _deleteInvalidPassengers(passengers, tripId, inOutbox);

      await _db.batch(
        (b) => b.insertAll(
          _db.routeStops,
          stops,
          mode: InsertMode.insertOrReplace,
        ),
      );

      final replaceable = [
        for (final p in passengers)
          if (!unsent.contains(p.bookingId)) p,
      ];

      await _db.batch((b) => b.insertAll(_db.passengers, replaceable, mode: InsertMode.insertOrReplace));

      await _db
          .into(_db.tripMeta)
          .insertOnConflictUpdate(
            TripMetaCompanion.insert(
              tripId: tripId,
              manifestVersion: Value(version),
              routeName: Value(routeName),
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

  @override
  Stream<void> watchChanges() async* {
    yield null;
    yield* _db.tableUpdates(
      TableUpdateQuery.onAllTables([
        _db.routeStops,
        _db.passengers,
        _db.tripMeta,
        _db.keyValues,
        _db.syncOutbox,
      ]),
    );
  }

  @override
  Future<List<RouteStop>> stops(String tripId) {
    return (_db.select(_db.routeStops)
            ..where((s) => s.tripId.equals(tripId))
            ..orderBy([(s) => OrderingTerm.asc(s.sequenceOrder)]))
            .get();
  }

  @override
  Future<List<Passenger>> passengers(String tripId) {
    return (_db.select(_db.passengers)
            ..where((p) => p.tripId.equals(tripId))
            ..orderBy([(p) => OrderingTerm.asc(p.fullName)]))
            .get();
  }

  @override
  Future<TripMetaData?> tripMeta(String tripId) {
    return (_db.select(_db.tripMeta)..where((t) => t.tripId.equals(tripId))).getSingleOrNull();
  }

  @override
  Future<String?> currentStopId(String tripId) async {
    final row = await (_db.select(_db.keyValues)
                      ..where((k) => k.key.equals(currentStopKey(tripId))))
                      .getSingleOrNull();

    return row?.value;
  }

  @override
  Future<int> openEventCount(String tripId) async {
    final count = _db.syncOutbox.id.count();
    final query = _db.selectOnly(_db.syncOutbox)
      ..addColumns([count])
      ..where(
        _db.syncOutbox.tripId.equals(tripId) &
        _db.syncOutbox.status.equalsValue(OutboxStatus.pending),
      );

    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  @override
  Future<int> cancelledAlertCount(String tripId) async {
    final count = _db.syncOutbox.id.count();
    final query = _db.selectOnly(_db.syncOutbox)
      ..addColumns([count])
      ..where(
        _db.syncOutbox.tripId.equals(tripId) &
            _db.syncOutbox.status.equalsValue(OutboxStatus.rejected) &
            _db.syncOutbox.lastError.equals(bookingCancelledReason),
      );

    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  @override
  Future<int> serverVersion(String tripId) async {
    final row = await (_db.select(
      _db.keyValues,
    )..where((k) => k.key.equals(serverVersionKey(tripId)))).getSingleOrNull();

    return int.tryParse(row?.value ?? '') ?? 0;
  }

  Future<void> _deleteInvalidStops(List<RouteStop> stops, String tripId) async {
    final newStopIds = stops.map((s) => s.id).toSet();

    await (_db.delete(_db.routeStops)
      ..where((s) => s.tripId.equals(tripId) & s.id.isNotIn(newStopIds))).go();
  }

  Future<void> _deleteInvalidPassengers(
    List<Passenger> passengers,
    String tripId,
    Set<String> keep,
  ) async {
    final validBookingIds = {...passengers.map((p) => p.bookingId), ...keep};

    await (_db.delete(_db.passengers)
      ..where((s) => s.tripId.equals(tripId) & s.bookingId.isNotIn(validBookingIds))).go();
  }
}
