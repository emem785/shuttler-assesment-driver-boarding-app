import 'package:drift/drift.dart';

import '../../../../../core/database/app_database.dart';
import '../../../../../core/database/current_stop_key.dart';
import '../../../../../core/database/outbox_writer.dart';
import '../../../domain/entities/stop_departure_entity.dart';
import '../stop_departure_local_datasource.dart';

class StopDepartureLocalDataSourceImpl implements StopDepartureLocalDataSource {
  StopDepartureLocalDataSourceImpl(
    this._db, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  @override
  Future<StopDepartureEntity?> currentDeparture(String tripId) async {
    final stops = await _orderedStops(tripId);
    if (stops.isEmpty) {
      return null;
    }
    final current = stops[await _currentIndex(tripId, stops)];

    final passengers = await (_db.select(_db.passengers)
          ..where(
            (p) =>
                p.tripId.equals(tripId) & p.pickupStopId.equals(current.id),
          )
          ..orderBy([(p) => OrderingTerm.asc(p.fullName)]))
        .get();
    final active = passengers
        .where((p) => p.status != PassengerStatus.cancelled)
        .toList();

    return StopDepartureEntity(
      stopId: current.id,
      stopName: current.name,
      boardedCount: active
          .where((p) => p.status == PassengerStatus.boarded)
          .length,
      totalCount: active.length,
      unboarded: [
        for (final p in active)
          if (p.status == PassengerStatus.booked)
            DepartureRiderEntity(
              bookingId: p.bookingId,
              firstName: p.fullName,
              seat: p.seat,
            ),
      ],
    );
  }

  @override
  Future<int> departStop({
    required String tripId,
    required String stopId,
    required Set<String> noShowBookingIds,
  }) async {
    final now = _clock();
    return _db.transaction(() async {
      Expression<bool> selected($PassengersTable p) {
        return p.tripId.equals(tripId) &
            p.pickupStopId.equals(stopId) &
            p.bookingId.isIn(noShowBookingIds) &
            p.status.equalsValue(PassengerStatus.booked);
      }

      final noShows = await (_db.select(_db.passengers)..where(selected)).get();

      if (noShows.isNotEmpty) {
        await (_db.update(_db.passengers)..where(selected)).write(
          PassengersCompanion(
            status: const Value(PassengerStatus.noShow),
            updatedAt: Value(now.toUtc()),
          ),
        );
        await _db.enqueueEvents([
          for (final p in noShows)
            OutboxDraft(
              tripId: tripId,
              bookingId: p.bookingId,
              type: TripEventType.noShow,
              occurredAt: now,
            ),
        ], now: now);
      }

      await _advanceFrom(tripId, stopId);
      return noShows.length;
    });
  }

  Future<void> _advanceFrom(String tripId, String stopId) async {
    final stops = await _orderedStops(tripId);
    final index = stops.indexWhere((s) => s.id == stopId);
    if (index < 0 || index == stops.length - 1) {
      return;
    }
    await _db
        .into(_db.keyValues)
        .insertOnConflictUpdate(
          KeyValuesCompanion.insert(
            key: currentStopKey(tripId),
            value: stops[index + 1].id,
          ),
        );
  }

  Future<List<RouteStop>> _orderedStops(String tripId) {
    return (_db.select(_db.routeStops)
          ..where((s) => s.tripId.equals(tripId))
          ..orderBy([(s) => OrderingTerm.asc(s.sequenceOrder)]))
        .get();
  }

  Future<int> _currentIndex(String tripId, List<RouteStop> stops) async {
    final row = await (_db.select(_db.keyValues)
          ..where((k) => k.key.equals(currentStopKey(tripId))))
        .getSingleOrNull();
    final index = stops.indexWhere((s) => s.id == row?.value);
    if (index < 0) {
      return 0;
    }
    return index;
  }
}
