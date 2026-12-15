import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:driver_boarding_app/core/database/app_database.dart';

AppDatabase openTestDb() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

Future<void> seedPassenger(
  AppDatabase db, {
  required String bookingId,
  String tripId = 'trip_1',
  String stopId = 'stop_1',
  PassengerStatus status = PassengerStatus.booked,
}) {
  return db
      .into(db.passengers)
      .insert(
        PassengersCompanion.insert(
          bookingId: bookingId,
          tripId: tripId,
          pickupStopId: stopId,
          fullName: 'Passenger $bookingId',
          status: status,
          updatedAt: DateTime.utc(2026, 12, 8),
        ),
      );
}

Future<Passenger> passenger(AppDatabase db, String bookingId) {
  return (db.select(
    db.passengers,
  )..where((p) => p.bookingId.equals(bookingId))).getSingle();
}

Future<List<SyncOutboxData>> outboxRows(AppDatabase db) {
  return (db.select(
    db.syncOutbox,
  )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
}
