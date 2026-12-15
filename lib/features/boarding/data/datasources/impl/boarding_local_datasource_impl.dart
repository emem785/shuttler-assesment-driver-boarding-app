import 'package:drift/drift.dart';

import '../../../../../core/database/app_database.dart';
import '../../../../../core/database/outbox_writer.dart';
import '../../../domain/entities/passenger_status_rules.dart';
import '../boarding_local_datasource.dart';

class BoardingLocalDataSourceImpl implements BoardingLocalDataSource {
  BoardingLocalDataSourceImpl(
    this._db, {
    this._onEventsQueued,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final void Function()? _onEventsQueued;
  final DateTime Function() _clock;

  @override
  Future<void> recordStatus({
    required String bookingId,
    required PassengerStatus status,
  }) async {
    final now = _clock();
    final event = PassengerStatusRules.eventFor(status);

    await _db.transaction(() async {
      final passenger = await (_db.select(
        _db.passengers,
      )..where((p) => p.bookingId.equals(bookingId))).getSingleOrNull();
      if (passenger == null) {
        throw InvalidStatusChange('Unknown booking $bookingId');
      }
      if (!PassengerStatusRules.canChange(passenger.status, status)) {
        throw InvalidStatusChange(
          '${passenger.status.name} → ${status.name} is not allowed',
        );
      }

      await (_db.update(
        _db.passengers,
      )..where((p) => p.bookingId.equals(bookingId))).write(
        PassengersCompanion(
          status: Value(status),
          updatedAt: Value(now.toUtc()),

          syncStatus: event == null
              ? const Value.absent()
              : const Value(PassengerSyncStatus.pending),
          rejectionReason: event == null
              ? const Value.absent()
              : const Value(null),
        ),
      );

      if (event != null) {
        await _db.enqueueEvents([
          OutboxDraft(
            tripId: passenger.tripId,
            bookingId: bookingId,
            type: event,
            occurredAt: now,
          ),
        ], now: now);
      }
    });

    if (event != null) _onEventsQueued?.call();
  }
}
