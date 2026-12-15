import 'package:drift/drift.dart' show Value;
import 'package:driver_boarding_app/core/database/app_database.dart';
import 'package:driver_boarding_app/features/boarding/data/datasources/impl/boarding_local_datasource_impl.dart';
import 'package:driver_boarding_app/features/boarding/domain/entities/passenger_status_rules.dart';
import 'package:driver_boarding_app/features/manifest/data/datasources/impl/manifest_local_datasource_impl.dart';
import 'package:driver_boarding_app/features/stop_departure/data/datasources/impl/stop_departure_local_datasource_impl.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/test_db.dart';

void main() {
  late AppDatabase db;
  var notified = 0;

  setUp(() async {
    db = openTestDb();
    notified = 0;
  });
  tearDown(() => db.close());

  group('BoardingLocalDataSource.recordStatus', () {
    late BoardingLocalDataSourceImpl boarding;
    setUp(() async {
      boarding = BoardingLocalDataSourceImpl(
        db,
        onEventsQueued: () => notified++,
      );
      await seedPassenger(db, bookingId: 'b1');
    });

    test('updates the passenger and queues an event together', () async {
      await boarding.recordStatus(
        bookingId: 'b1',
        status: PassengerStatus.boarded,
      );

      final p = await passenger(db, 'b1');
      expect(p.status, PassengerStatus.boarded);
      expect(p.syncStatus, PassengerSyncStatus.pending);
      final row = (await outboxRows(db)).single;
      expect(row.type, TripEventType.boarded);
      expect(row.tripId, 'trip_1');
      expect(notified, 1);
    });

    test('refuses a change that is not allowed and queues nothing', () async {
      await expectLater(
        boarding.recordStatus(
          bookingId: 'b1',
          status: PassengerStatus.droppedOff,
        ),
        throwsA(isA<InvalidStatusChange>()),
      );
      expect(await outboxRows(db), isEmpty);
      expect(notified, 0);
    });

    test('refuses an unknown booking', () async {
      await expectLater(
        boarding.recordStatus(
          bookingId: 'nope',
          status: PassengerStatus.boarded,
        ),
        throwsA(isA<InvalidStatusChange>()),
      );
    });

    test('dropped off stays local', () async {
      await boarding.recordStatus(
        bookingId: 'b1',
        status: PassengerStatus.boarded,
      );
      await boarding.recordStatus(
        bookingId: 'b1',
        status: PassengerStatus.droppedOff,
      );
      expect(await outboxRows(db), hasLength(1));
      expect((await passenger(db, 'b1')).status, PassengerStatus.droppedOff);
    });
  });

  test('departStop marks every booked passenger at the stop no-show', () async {
    await seedPassenger(db, bookingId: 'b1');
    await seedPassenger(db, bookingId: 'b2');
    await seedPassenger(db, bookingId: 'b3', status: PassengerStatus.boarded);
    await seedPassenger(db, bookingId: 'b4', stopId: 'stop_2');

    final stops = StopDepartureLocalDataSourceImpl(
      db,
      onEventsQueued: () => notified++,
    );
    final count = await stops.departStop(tripId: 'trip_1', stopId: 'stop_1');

    expect(count, 2);
    final rows = await outboxRows(db);
    expect(rows.map((r) => r.entityId), unorderedEquals(['b1', 'b2']));
    expect(rows.every((r) => r.type == TripEventType.noShow), isTrue);
    expect((await passenger(db, 'b4')).status, PassengerStatus.booked);
    expect(notified, 1);
  });

  test('replaceManifest keeps passengers with unsent changes', () async {
    await seedPassenger(db, bookingId: 'b1');
    await seedPassenger(db, bookingId: 'b2');
    await BoardingLocalDataSourceImpl(db)
        .recordStatus(bookingId: 'b1', status: PassengerStatus.boarded);

    Passenger server(String id) {
      return Passenger(
        bookingId: id,
        tripId: 'trip_1',
        pickupStopId: 'stop_1',
        fullName: 'Server $id',
        seat: '1A',
        boardingCode: 'CODE$id',
        status: PassengerStatus.booked,
        syncStatus: PassengerSyncStatus.synced,
        updatedAt: DateTime.utc(2026, 12, 8, 7),
      );
    }

    final manifest = ManifestLocalDataSourceImpl(db);
    await manifest.replaceManifest(
      tripId: 'trip_1',
      version: 9,
      routeName: 'Route',
      stops: const [],
      passengers: [server('b1'), server('b2'), server('b5')],
    );

    final b1 = await passenger(db, 'b1');
    expect(b1.status, PassengerStatus.boarded, reason: 'offline change kept');
    expect(b1.syncStatus, PassengerSyncStatus.pending);
    expect((await passenger(db, 'b2')).fullName, 'Server b2');
    expect((await passenger(db, 'b5')).fullName, 'Server b5');
    expect(await manifest.manifestVersion('trip_1'), 9);
  });

  test(
    'replaceManifest keeps rejected passengers until acknowledged',
    () async {
      await seedPassenger(db, bookingId: 'b1', status: PassengerStatus.boarded);
      await seedPassenger(db, bookingId: 'b2', status: PassengerStatus.boarded);
      await (db.update(
        db.passengers,
      )..where((p) => p.bookingId.isIn(['b1', 'b2']))).write(
        const PassengersCompanion(
          syncStatus: Value(PassengerSyncStatus.failed),
          rejectionReason: Value('booking cancelled'),
        ),
      );

      final serverB1 = Passenger(
        bookingId: 'b1',
        tripId: 'trip_1',
        pickupStopId: 'stop_1',
        fullName: 'Server b1',
        seat: '1A',
        boardingCode: 'CODEb1',
        status: PassengerStatus.cancelled,
        syncStatus: PassengerSyncStatus.synced,
        updatedAt: DateTime.utc(2026, 12, 8, 7),
      );

      await ManifestLocalDataSourceImpl(db).replaceManifest(
        tripId: 'trip_1',
        version: 10,
        routeName: 'Route',
        stops: const [],
        passengers: [serverB1],
      );

      final b1 = await passenger(db, 'b1');
      expect(b1.syncStatus, PassengerSyncStatus.failed);
      expect(b1.rejectionReason, 'booking cancelled');
      expect(b1.status, PassengerStatus.boarded);
      final b2 = await passenger(db, 'b2');
      expect(b2.syncStatus, PassengerSyncStatus.failed);
      expect(b2.rejectionReason, 'booking cancelled');
    },
  );

  test('replaceManifest drops a rejected passenger once discarded', () async {
    await seedPassenger(db, bookingId: 'b1', status: PassengerStatus.boarded);
    await (db.update(
      db.passengers,
    )..where((p) => p.bookingId.equals('b1'))).write(
      const PassengersCompanion(
        syncStatus: Value(PassengerSyncStatus.synced),
        rejectionReason: Value(null),
      ),
    );

    await ManifestLocalDataSourceImpl(db).replaceManifest(
      tripId: 'trip_1',
      version: 11,
      routeName: 'Route',
      stops: const [],
      passengers: const [],
    );

    expect(await (db.select(db.passengers)).get(), isEmpty);
  });
}
