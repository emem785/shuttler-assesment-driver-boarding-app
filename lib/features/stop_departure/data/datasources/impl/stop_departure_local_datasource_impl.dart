import 'package:drift/drift.dart';

import '../../../../../core/database/app_database.dart';
import '../../../../../core/database/outbox_writer.dart';
import '../../../../../core/database/trip_stops.dart';
import '../../../domain/entities/stop_departure_entity.dart';
import '../stop_departure_local_datasource.dart';

class StopDepartureLocalDataSourceImpl implements StopDepartureLocalDataSource {
  StopDepartureLocalDataSourceImpl(this._db);

  final AppDatabase _db;

  @override
  Future<StopDepartureEntity?> currentDeparture(String tripId) async {
    final stop = await _currentStop(tripId);

    if (stop == null) return null;

    final passengers = await _activePassengers(tripId, stop.id);

    final boardedCount = passengers
        .where((p) => p.status == PassengerStatus.boarded)
        .length;
    
    final unboardedPassengers = passengers
        .where((p) => p.status == PassengerStatus.booked)
        .map((p) {
          return DepartureRiderEntity(
            bookingId: p.bookingId,
            firstName: p.fullName,
            seat: p.seat,
          );
        }).toList();

    return StopDepartureEntity(
      stopId: stop.id,
      stopName: stop.name,
      boardedCount: boardedCount ,
      totalCount: passengers.length,
      unboarded: unboardedPassengers,
    );
  }

  @override
  Future<int> departStop({
    required String tripId,
    required String stopId,
    required Set<String> noShowBookingIds,
  }) {
    final now = DateTime.now();
    return _db.transaction(() async {
      final noShows = await _markNoShows(tripId, stopId, noShowBookingIds, now);
      final outboxNoShowDrafts = noShows.map((p) {
        return OutboxDraft(
          tripId: tripId,
          bookingId: p.bookingId,
          type: TripEventType.noShow,
          occurredAt: now,
        );
      }).toList();

      await _db.enqueueEvents([...outboxNoShowDrafts], now: now);
      await _advanceFrom(tripId, stopId);
      return noShows.length;
    });
  }

  Future<RouteStop?> _currentStop(String tripId) async {
    final stops = await _db.stopsInOrder(tripId).get();
    final storedId = await _db.currentStopId(tripId);
    return stops.where((s) => s.id == storedId).firstOrNull ?? stops.firstOrNull;
  }

  Future<List<Passenger>> _activePassengers(String tripId, String stopId) {
    return (_db.select(_db.passengers)
          ..where(
            (p) =>
                p.tripId.equals(tripId) &
                p.pickupStopId.equals(stopId) &
                p.status.equalsValue(PassengerStatus.cancelled).not(),
          )
          ..orderBy([(p) => OrderingTerm.asc(p.fullName)]))
          .get();
  }

  Future<List<Passenger>> _markNoShows(
    String tripId,
    String stopId,
    Set<String> bookingIds,
    DateTime now,
  ) {
    return (_db.update(_db.passengers)..where(
          (p) =>
              p.tripId.equals(tripId) &
              p.pickupStopId.equals(stopId) &
              p.bookingId.isIn(bookingIds) &
              p.status.equalsValue(PassengerStatus.booked),
        ))
        .writeReturning(
          PassengersCompanion(
            status: const Value(PassengerStatus.noShow),
            updatedAt: Value(now.toUtc()),
          ),
        );
  }

  Future<void> _advanceFrom(String tripId, String stopId) async {
    final stops = await _db.stopsInOrder(tripId).get();
    final next = stops.skipWhile((s) => s.id != stopId).elementAtOrNull(1);
    if (next != null) {
      await _db.saveCurrentStop(tripId, next.id);
    }
  }
}
