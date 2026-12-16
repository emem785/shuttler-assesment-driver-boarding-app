import 'package:driver_boarding_app/core/database/app_database.dart';
import 'package:driver_boarding_app/core/database/current_stop_key.dart';
import 'package:driver_boarding_app/features/manifest/data/datasources/impl/manifest_local_datasource_impl.dart';
import 'package:driver_boarding_app/features/manifest/data/datasources/manifest_remote_datasource.dart';
import 'package:driver_boarding_app/features/manifest/data/repositories/manifest_repository_impl.dart';
import 'package:driver_boarding_app/features/stop_departure/data/datasources/impl/stop_departure_local_datasource_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/test_db.dart';

class _FakeManifestRemote extends Mock implements ManifestRemoteDataSource {}

Future<void> _seedStop(
  AppDatabase db, {
  required String id,
  required int order,
  String tripId = 'trip_1',
}) {
  return db
      .into(db.routeStops)
      .insert(
        RouteStopsCompanion.insert(
          id: id,
          tripId: tripId,
          name: 'Stop $order',
          sequenceOrder: order,
        ),
      );
}

Future<void> _seedThreeStops(AppDatabase db) async {
  await _seedStop(db, id: 'stop_1', order: 1);
  await _seedStop(db, id: 'stop_2', order: 2);
  await _seedStop(db, id: 'stop_3', order: 3);
}

Future<void> _storeCurrentStop(AppDatabase db, String stopId) {
  return db
      .into(db.keyValues)
      .insertOnConflictUpdate(
        KeyValuesCompanion.insert(
          key: currentStopKey('trip_1'),
          value: stopId,
        ),
      );
}

Future<String?> _storedCurrentStop(AppDatabase db) async {
  final row = await (db.select(
    db.keyValues,
  )..where((k) => k.key.equals(currentStopKey('trip_1')))).getSingleOrNull();
  return row?.value;
}

void main() {
  late AppDatabase db;
  late StopDepartureLocalDataSourceImpl dataSource;

  setUp(() {
    db = openTestDb();
    dataSource = StopDepartureLocalDataSourceImpl(
      db,
      clock: () => DateTime.utc(2026, 12, 16, 9),
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('currentDeparture', () {
    test('is null when the trip has no stops', () async {
      expect(await dataSource.currentDeparture('trip_1'), isNull);
    });

    test('falls back to the first stop when none is stored', () async {
      await _seedThreeStops(db);
      await seedPassenger(db, bookingId: 'b1', stopId: 'stop_1');

      final departure = await dataSource.currentDeparture('trip_1');

      expect(departure?.stopId, 'stop_1');
      expect(departure?.stopName, 'Stop 1');
    });

    test('uses the stored current stop', () async {
      await _seedThreeStops(db);
      await _storeCurrentStop(db, 'stop_2');
      await seedPassenger(db, bookingId: 'b1', stopId: 'stop_1');
      await seedPassenger(db, bookingId: 'b2', stopId: 'stop_2');

      final departure = await dataSource.currentDeparture('trip_1');

      expect(departure?.stopId, 'stop_2');
      expect(departure?.unboarded.map((r) => r.bookingId), ['b2']);
    });

    test('lists only booked riders and counts boarded and total', () async {
      await _seedThreeStops(db);
      await seedPassenger(db, bookingId: 'b1');
      await seedPassenger(db, bookingId: 'b2');
      await seedPassenger(db, bookingId: 'b3', status: PassengerStatus.boarded);
      await seedPassenger(
        db,
        bookingId: 'b4',
        status: PassengerStatus.cancelled,
      );
      await seedPassenger(db, bookingId: 'b5', stopId: 'stop_2');

      final departure = await dataSource.currentDeparture('trip_1');

      expect(departure?.unboarded.map((r) => r.bookingId), ['b1', 'b2']);
      expect(departure?.boardedCount, 1);
      expect(departure?.totalCount, 3);
    });
  });

  group('departStop', () {
    test('marks only the selected booked riders as no-show', () async {
      await _seedThreeStops(db);
      await seedPassenger(db, bookingId: 'b1');
      await seedPassenger(db, bookingId: 'b2');
      await seedPassenger(db, bookingId: 'b3');

      final count = await dataSource.departStop(
        tripId: 'trip_1',
        stopId: 'stop_1',
        noShowBookingIds: {'b1', 'b3'},
      );

      expect(count, 2);
      expect((await passenger(db, 'b1')).status, PassengerStatus.noShow);
      expect((await passenger(db, 'b2')).status, PassengerStatus.booked);
      expect((await passenger(db, 'b3')).status, PassengerStatus.noShow);
      final rows = await outboxRows(db);
      expect(rows.map((r) => r.entityId), unorderedEquals(['b1', 'b3']));
      expect(rows.every((r) => r.type == TripEventType.noShow), isTrue);
    });

    test('ignores boarded, cancelled and other-stop riders', () async {
      await _seedThreeStops(db);
      await seedPassenger(db, bookingId: 'b1', status: PassengerStatus.boarded);
      await seedPassenger(
        db,
        bookingId: 'b2',
        status: PassengerStatus.cancelled,
      );
      await seedPassenger(db, bookingId: 'b3', stopId: 'stop_2');

      final count = await dataSource.departStop(
        tripId: 'trip_1',
        stopId: 'stop_1',
        noShowBookingIds: {'b1', 'b2', 'b3'},
      );

      expect(count, 0);
      expect((await passenger(db, 'b1')).status, PassengerStatus.boarded);
      expect((await passenger(db, 'b2')).status, PassengerStatus.cancelled);
      expect((await passenger(db, 'b3')).status, PassengerStatus.booked);
      expect(await outboxRows(db), isEmpty);
    });

    test('advances to the next stop', () async {
      await _seedThreeStops(db);
      await seedPassenger(db, bookingId: 'b1');

      await dataSource.departStop(
        tripId: 'trip_1',
        stopId: 'stop_1',
        noShowBookingIds: {'b1'},
      );

      expect(await _storedCurrentStop(db), 'stop_2');
    });

    test('advances from a stored stop', () async {
      await _seedThreeStops(db);
      await _storeCurrentStop(db, 'stop_2');

      await dataSource.departStop(
        tripId: 'trip_1',
        stopId: 'stop_2',
        noShowBookingIds: {},
      );

      expect(await _storedCurrentStop(db), 'stop_3');
    });

    test('advances without events when nobody is selected', () async {
      await _seedThreeStops(db);
      await seedPassenger(db, bookingId: 'b1');

      final count = await dataSource.departStop(
        tripId: 'trip_1',
        stopId: 'stop_1',
        noShowBookingIds: {},
      );

      expect(count, 0);
      expect((await passenger(db, 'b1')).status, PassengerStatus.booked);
      expect(await outboxRows(db), isEmpty);
      expect(await _storedCurrentStop(db), 'stop_2');
    });

    test('does not advance past the last stop', () async {
      await _seedThreeStops(db);
      await _storeCurrentStop(db, 'stop_3');
      await seedPassenger(db, bookingId: 'b1', stopId: 'stop_3');

      final count = await dataSource.departStop(
        tripId: 'trip_1',
        stopId: 'stop_3',
        noShowBookingIds: {'b1'},
      );

      expect(count, 1);
      expect(await _storedCurrentStop(db), 'stop_3');
    });
  });

  group('manifest refresh', () {
    test('watchManifest emits the next stop after departing', () async {
      await _seedThreeStops(db);
      await db
          .into(db.tripMeta)
          .insert(TripMetaCompanion.insert(tripId: 'trip_1'));
      await seedPassenger(db, bookingId: 'b1');
      await seedPassenger(db, bookingId: 'b2', stopId: 'stop_2');
      final repository = ManifestRepositoryImpl(
        remoteDataSource: _FakeManifestRemote(),
        localDataSource: ManifestLocalDataSourceImpl(db),
      );

      final emissions = <String?>[];
      final subscription = repository.watchManifest('trip_1').listen((m) {
        emissions.add(m.currentStop?.id);
      });
      addTearDown(subscription.cancel);
      await pumpEventQueue();
      expect(emissions.last, 'stop_1');

      await dataSource.departStop(
        tripId: 'trip_1',
        stopId: 'stop_1',
        noShowBookingIds: {'b1'},
      );
      await pumpEventQueue();

      expect(emissions.last, 'stop_2');
    });
  });
}
