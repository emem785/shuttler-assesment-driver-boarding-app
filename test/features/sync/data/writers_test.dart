import 'package:driver_boarding_app/core/database/app_database.dart';
import 'package:driver_boarding_app/features/boarding/data/datasources/impl/boarding_local_datasource_impl.dart';
import 'package:driver_boarding_app/features/boarding/domain/entities/passenger_status_rules.dart';
import 'package:driver_boarding_app/features/manifest/data/datasources/impl/manifest_local_datasource_impl.dart';
import 'package:driver_boarding_app/features/stop_departure/data/datasources/impl/stop_departure_local_datasource_impl.dart';
import 'package:driver_boarding_app/features/sync/data/datasources/impl/sync_local_datasource_impl.dart';
import 'package:driver_boarding_app/features/sync/data/models/trip_events_models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/test_db.dart';

void main() {
  late AppDatabase db;
  final currentTime = DateTime.utc(2026, 1, 1, 8);

  setUp(() async {
    db = openTestDb();
  });
  tearDown(() => db.close());

  group('BoardingLocalDataSource.recordStatus', () {
    late BoardingLocalDataSourceImpl boarding;
    setUp(() async {
      boarding = BoardingLocalDataSourceImpl(db);
      await seedPassenger(db, bookingId: 'b1');
    });

    test('updates the passenger and queues an event together', () async {
      await boarding.recordStatus(
        bookingId: 'b1',
        status: PassengerStatus.boarded,
        currentTime: currentTime,
      );

      final p = await passenger(db, 'b1');
      expect(p.status, PassengerStatus.boarded);
      final row = (await outboxRows(db)).single;
      expect(row.type, TripEventType.boarded);
      expect(row.tripId, 'trip_1');
    });

    test('refuses a change that is not allowed and queues nothing', () async {
      await expectLater(
        boarding.recordStatus(
          bookingId: 'b1',
          status: PassengerStatus.droppedOff,
          currentTime: currentTime,
        ),
        throwsA(isA<InvalidStatusChange>()),
      );
      expect(await outboxRows(db), isEmpty);
    });

    test('refuses an unknown booking', () async {
      await expectLater(
        boarding.recordStatus(
          bookingId: 'nope',
          status: PassengerStatus.boarded,
          currentTime: currentTime,
        ),
        throwsA(isA<InvalidStatusChange>()),
      );
    });

    test('dropped off stays local', () async {
      await boarding.recordStatus(
        bookingId: 'b1',
        status: PassengerStatus.boarded,
        currentTime: currentTime,
      );
      await boarding.recordStatus(
        bookingId: 'b1',
        status: PassengerStatus.droppedOff,
        currentTime: currentTime,
      );
      expect(await outboxRows(db), hasLength(1));
      final p = await passenger(db, 'b1');
      expect(p.status, PassengerStatus.droppedOff);
    });
  });

  test('departStop marks selected booked passengers at the stop no-show', () async {
    await seedPassenger(db, bookingId: 'b1');
    await seedPassenger(db, bookingId: 'b2');
    await seedPassenger(db, bookingId: 'b3', status: PassengerStatus.boarded);
    await seedPassenger(db, bookingId: 'b4', stopId: 'stop_2');

    final stops = StopDepartureLocalDataSourceImpl(db);
    final count = await stops.departStop(
      tripId: 'trip_1',
      stopId: 'stop_1',
      noShowBookingIds: {'b1', 'b2', 'b3', 'b4'},
    );

    expect(count, 2);
    final rows = await outboxRows(db);
    expect(rows.map((r) => r.entityId), unorderedEquals(['b1', 'b2']));
    expect(rows.every((r) => r.type == TripEventType.noShow), isTrue);
    expect((await passenger(db, 'b4')).status, PassengerStatus.booked);
  });

  test('replaceManifest keeps passengers with unsent changes', () async {
    await seedPassenger(db, bookingId: 'b1');
    await seedPassenger(db, bookingId: 'b2');
    await BoardingLocalDataSourceImpl(db)
        .recordStatus(
          bookingId: 'b1',
          status: PassengerStatus.boarded,
          currentTime: currentTime,
        );

    Passenger server(String id) {
      return Passenger(
        bookingId: id,
        tripId: 'trip_1',
        pickupStopId: 'stop_1',
        fullName: 'Server $id',
        seat: '1A',
        boardingCode: 'CODE$id',
        status: PassengerStatus.booked,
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
    expect((await passenger(db, 'b2')).fullName, 'Server b2');
    expect((await passenger(db, 'b5')).fullName, 'Server b5');
    expect(await manifest.manifestVersion('trip_1'), 9);
  });

  test('replaceManifest keeps an unsent passenger the server dropped', () async {
    await seedPassenger(db, bookingId: 'b1');
    await seedPassenger(db, bookingId: 'b2');
    await BoardingLocalDataSourceImpl(db)
        .recordStatus(
          bookingId: 'b1',
          status: PassengerStatus.boarded,
          currentTime: currentTime,
        );

    await ManifestLocalDataSourceImpl(db).replaceManifest(
      tripId: 'trip_1',
      version: 9,
      routeName: 'Route',
      stops: const [],
      passengers: const [],
    );

    final remaining = await db.select(db.passengers).get();
    expect(remaining.map((p) => p.bookingId), ['b1']);
    expect(remaining.single.status, PassengerStatus.boarded);
  });

  Future<SyncOutboxData> rejectLatest({String reason = 'wrong_trip'}) async {
    final sync = SyncLocalDataSourceImpl(db);
    final events = (await sync.pendingRequests()).single;
    await sync.saveResults(events, [
      for (final event in events)
        EventResultDto(
          eventId: event.eventId,
          outcome: EventOutcomeDto.rejected,
          reason: reason,
        ),
    ]);
    return events.last;
  }

  Future<void> replaceWithEmptyManifest() {
    return ManifestLocalDataSourceImpl(db).replaceManifest(
      tripId: 'trip_1',
      version: 10,
      routeName: 'Route',
      stops: const [],
      passengers: const [],
    );
  }

  Future<void> board(String bookingId, PassengerStatus status) {
    return BoardingLocalDataSourceImpl(db).recordStatus(
      bookingId: bookingId,
      status: status,
      currentTime: currentTime,
    );
  }

  test('replaceManifest keeps a rejected passenger until discarded', () async {
    await seedPassenger(db, bookingId: 'b1');
    await board('b1', PassengerStatus.boarded);
    final rejected = await rejectLatest();

    await replaceWithEmptyManifest();
    expect((await passenger(db, 'b1')).status, PassengerStatus.boarded);

    await SyncLocalDataSourceImpl(db).discardFailed(rejected.id);
    await replaceWithEmptyManifest();
    expect(await db.select(db.passengers).get(), isEmpty);
  });

  test(
    'replaceManifest keeps a passenger while another rejected event remains',
    () async {
      await seedPassenger(db, bookingId: 'b1');
      await board('b1', PassengerStatus.noShow);
      await rejectLatest();
      await board('b1', PassengerStatus.boarded);
      final second = await rejectLatest();

      final sync = SyncLocalDataSourceImpl(db);
      await sync.retryFailed(second.id);
      final retried = (await sync.pendingRequests()).single;
      await sync.saveResults(retried, [
        EventResultDto(
          eventId: retried.single.eventId,
          outcome: EventOutcomeDto.accepted,
        ),
      ]);
      await replaceWithEmptyManifest();

      expect(await outboxRows(db), hasLength(1));
      expect(await db.select(db.passengers).get(), hasLength(1));
    },
  );
}
