import 'package:dio/dio.dart';
import 'package:driver_boarding_app/core/database/app_database.dart';
import 'package:driver_boarding_app/core/error/failures.dart';
import 'package:driver_boarding_app/features/boarding/data/datasources/impl/boarding_local_datasource_impl.dart';
import 'package:driver_boarding_app/features/manifest/data/datasources/impl/manifest_local_datasource_impl.dart';
import 'package:driver_boarding_app/features/manifest/data/datasources/manifest_remote_datasource.dart';
import 'package:driver_boarding_app/features/manifest/data/models/manifest_model.dart';
import 'package:driver_boarding_app/features/manifest/data/repositories/manifest_repository_impl.dart';
import 'package:driver_boarding_app/features/manifest/domain/entities/manifest_entity.dart';
import 'package:driver_boarding_app/features/boarding/domain/entities/boarding_entity.dart';
import 'package:driver_boarding_app/features/sync/data/datasources/impl/sync_local_datasource_impl.dart';
import 'package:driver_boarding_app/features/sync/data/models/trip_events_models.dart';
import 'package:flowx/flowx.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/test_db.dart';

class _StubRemote implements ManifestRemoteDataSource {
  _StubRemote(this.manifest);

  ManifestModel manifest;
  Object? error;
  int calls = 0;

  @override
  Future<ManifestModel> fetchManifest(String tripId) async {
    calls++;
    final failure = error;
    if (failure != null) {
      throw failure;
    }
    return manifest;
  }
}

ManifestBookingModel _booking(
  String id,
  String stopId, {
  String status = 'confirmed',
}) {
  return ManifestBookingModel(
    bookingId: id,
    riderFirstName: 'Rider $id',
    seat: '1A',
    pickupStopId: stopId,
    boardingCode: 'CODE$id',
    status: status,
  );
}

ManifestModel _manifest(List<ManifestBookingModel> bookings, {int version = 7}) {
  return ManifestModel(
    tripId: 'trp_1',
    manifestVersion: version,
    routeName: 'A to B',
    stops: const [
      ManifestStopModel(stopId: 's1', name: 'First', order: 1),
      ManifestStopModel(stopId: 's2', name: 'Second', order: 2),
      ManifestStopModel(stopId: 's3', name: 'Third', order: 3),
    ],
    bookings: bookings,
  );
}

void main() {
  late AppDatabase db;
  late _StubRemote remote;
  late ManifestRepositoryImpl repository;
  final currentTime = DateTime.utc(2026, 1, 1, 8);

  Future<ManifestUpdateSummary> refresh() async {
    final summaries = <ManifestUpdateSummary>[];
    await repository.refreshManifest('trp_1').collect(summaries.add);
    return summaries.single;
  }

  setUp(() {
    db = openTestDb();
    remote = _StubRemote(
      _manifest([
        _booking('b1', 's1'),
        _booking('b2', 's1'),
        _booking('b3', 's1', status: 'cancelled'),
        _booking('b4', 's2'),
      ]),
    );
    repository = ManifestRepositoryImpl(
      remoteDataSource: remote,
      localDataSource: ManifestLocalDataSourceImpl(db),
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('first refresh stores the manifest and reports no update', () async {
    final summary = await refresh();

    expect(summary, ManifestUpdateSummary.none);
    final manifest = await repository.watchManifest('trp_1').first;
    expect(manifest.routeName, 'A to B');
    expect(manifest.version, 7);
    expect(manifest.stops.map((s) => s.state), [
      ManifestStopState.current,
      ManifestStopState.upcoming,
      ManifestStopState.upcoming,
    ]);
    expect(manifest.stops.last.isLast, isTrue);
    expect(manifest.riders.map((r) => r.bookingId), ['b1', 'b2', 'b3']);
    expect(manifest.stopTotal, 2);
    expect(manifest.stillExpected, 2);
    expect(manifest.tripTotal, 3);
    expect(manifest.tripBoarded, 0);
  });

  test('boarded riders and pending events are reflected in counts', () async {
    await refresh();
    await BoardingLocalDataSourceImpl(
      db,
    ).recordStatus(
      bookingId: 'b1',
      status: PassengerStatus.boarded,
      currentTime: currentTime,
    );

    final manifest = await repository.watchManifest('trp_1').first;

    expect(manifest.stopBoarded, 1);
    expect(manifest.stillExpected, 1);
    expect(manifest.tripBoarded, 1);
    expect(manifest.pendingEvents, 1);
  });

  test('current stop follows the stored stop id', () async {
    await refresh();
    await db
        .into(db.keyValues)
        .insert(
          KeyValuesCompanion.insert(key: 'current_stop_trp_1', value: 's2'),
        );

    final manifest = await repository.watchManifest('trp_1').first;

    expect(manifest.stops.map((s) => s.state), [
      ManifestStopState.done,
      ManifestStopState.current,
      ManifestStopState.upcoming,
    ]);
    expect(manifest.riders.map((r) => r.bookingId), ['b4']);
  });

  test('refresh keeps local boarding progress', () async {
    await refresh();
    final boarding = BoardingLocalDataSourceImpl(db);
    await boarding.recordStatus(
      bookingId: 'b1',
      status: PassengerStatus.boarded,
      currentTime: currentTime,
    );
    await db.delete(db.syncOutbox).go();

    await refresh();

    final manifest = await repository.watchManifest('trp_1').first;
    expect(manifest.tripBoarded, 1);
  });

  test('second refresh reports added and newly cancelled riders', () async {
    await refresh();
    remote.manifest = _manifest([
      _booking('b1', 's1'),
      _booking('b2', 's1', status: 'cancelled'),
      _booking('b3', 's1', status: 'cancelled'),
      _booking('b4', 's2'),
      _booking('b5', 's1'),
    ], version: 8);

    final summary = await refresh();

    expect(summary.addedBookingIds, {'b5'});
    expect(summary.cancelledCount, 1);
    expect(summary.hasChanges, isTrue);
  });

  test('a request error reaches catchError and stores nothing', () async {
    final error = DioException(
      requestOptions: RequestOptions(path: '/manifest'),
      error: const NetworkFailure('offline'),
    );
    remote.error = error;
    final caught = <Object>[];
    final summaries = <ManifestUpdateSummary>[];

    await repository
        .refreshManifest('trp_1')
        .catchError((e, _) {
          caught.add(e);
        })
        .collect(summaries.add);

    expect(caught.single, same(error));
    expect(summaries, isEmpty);
    expect(await db.select(db.passengers).get(), isEmpty);
  });

  test('an uncaught request error is thrown by collect', () async {
    remote.error = DioException(
      requestOptions: RequestOptions(path: '/manifest'),
    );

    await expectLater(refresh(), throwsA(isA<DioException>()));
  });

  test('nothing is requested until the flow is collected', () async {
    final refreshFlow = repository.refreshManifest('trp_1');
    await Future<void>.delayed(Duration.zero);
    expect(remote.calls, 0);

    await refreshFlow.collect((_) {});
    expect(remote.calls, 1);
  });

  Future<void> boardFirstRider() {
    return BoardingLocalDataSourceImpl(db).recordStatus(
      bookingId: 'b1',
      status: PassengerStatus.boarded,
      currentTime: currentTime,
    );
  }

  Future<void> answerUpload(
    EventOutcomeDto outcome, {
    String? reason,
    int? manifestVersion,
  }) async {
    final sync = SyncLocalDataSourceImpl(db);
    final events = (await sync.pendingRequests()).single;
    await sync.saveResults(events, [
      EventResultDto(
        eventId: events.single.eventId,
        outcome: outcome,
        reason: reason,
      ),
    ], manifestVersion: manifestVersion);
  }

  ManifestModel cancellingFirstRider() {
    return _manifest([
      _booking('b1', 's1', status: 'cancelled'),
      _booking('b2', 's1'),
    ], version: 8);
  }

  Future<PassengerStatus> firstRiderStatus() async {
    final manifest = await repository.watchManifest('trp_1').first;
    return manifest.riders.firstWhere((r) => r.bookingId == 'b1').status;
  }

  test('a rejected cancellation wins over the offline boarding', () async {
    await refresh();
    await boardFirstRider();

    await answerUpload(
      EventOutcomeDto.rejected,
      reason: bookingCancelledReason,
    );

    final manifest = await repository.watchManifest('trp_1').first;
    expect(await firstRiderStatus(), PassengerStatus.cancelled);
    expect(manifest.tripBoarded, 0);
    expect(manifest.cancelledAlertCount, 1);
  });

  test('a rejected event no longer blocks a server cancellation', () async {
    await refresh();
    await boardFirstRider();
    await answerUpload(EventOutcomeDto.rejected, reason: 'wrong_trip');
    remote.manifest = cancellingFirstRider();

    await refresh();

    expect(await firstRiderStatus(), PassengerStatus.cancelled);
  });

  test('an unsent event still blocks a server cancellation', () async {
    await refresh();
    await boardFirstRider();
    remote.manifest = cancellingFirstRider();

    await refresh();

    expect(await firstRiderStatus(), PassengerStatus.boarded);
  });

  test('the highest advertised manifest version is exposed', () async {
    await refresh();
    await boardFirstRider();
    await answerUpload(EventOutcomeDto.accepted, manifestVersion: 9);
    await BoardingLocalDataSourceImpl(db).recordStatus(
      bookingId: 'b2',
      status: PassengerStatus.boarded,
      currentTime: currentTime,
    );
    await answerUpload(EventOutcomeDto.accepted, manifestVersion: 8);

    final manifest = await repository.watchManifest('trp_1').first;

    expect(manifest.version, 7);
    expect(manifest.serverVersion, 9);
  });

  test('a mid-trip booking is added and boardings are kept', () async {
    await refresh();
    await boardFirstRider();
    remote.manifest = _manifest([
      _booking('b1', 's1'),
      _booking('b2', 's1'),
      _booking('b3', 's1', status: 'cancelled'),
      _booking('b4', 's2'),
      _booking('b5', 's1'),
    ], version: 8);

    final summary = await refresh();
    final result = await BoardingLocalDataSourceImpl(
      db,
    ).lookupAndBoard(tripId: 'trp_1', code: 'CODEb5');

    expect(summary.addedBookingIds, {'b5'});
    expect(result, isA<BoardedResult>());
    final manifest = await repository.watchManifest('trp_1').first;
    expect(manifest.version, 8);
    expect(manifest.tripBoarded, 2);
  });
}
