import 'package:drift/drift.dart';

import '../../../../../core/database/app_database.dart';
import '../../../../../core/database/outbox_writer.dart';
import '../stop_departure_local_datasource.dart';

class StopDepartureLocalDataSourceImpl implements StopDepartureLocalDataSource {
  StopDepartureLocalDataSourceImpl(
    this._db, {
    this._onEventsQueued,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final void Function()? _onEventsQueued;
  final DateTime Function() _clock;

  @override
  Future<int> departStop({
    required String tripId,
    required String stopId,
  }) async {
    final now = _clock();
    final count = await _db.transaction(() async {
      Expression<bool> booked($PassengersTable p) =>
          p.tripId.equals(tripId) &
          p.pickupStopId.equals(stopId) &
          p.status.equalsValue(PassengerStatus.booked);

      final noShows = await (_db.select(
        _db.passengers,
      )..where(booked)).get();
      if (noShows.isEmpty) return 0;

      await (_db.update(_db.passengers)..where(booked)).write(
        PassengersCompanion(
          status: const Value(PassengerStatus.noShow),
          syncStatus: const Value(PassengerSyncStatus.pending),
          rejectionReason: const Value(null),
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
      return noShows.length;
    });

    if (count > 0) _onEventsQueued?.call();
    return count;
  }
}
