import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:driver_boarding_app/core/database/app_database.dart';
import 'package:driver_boarding_app/features/boarding/data/datasources/impl/boarding_local_datasource_impl.dart';
import 'package:driver_boarding_app/features/boarding/data/datasources/impl/boarding_remote_datasource_impl.dart';
import 'package:driver_boarding_app/features/boarding/data/repositories/boarding_repository_impl.dart';
import 'package:driver_boarding_app/features/boarding/domain/entities/boarding_entity.dart';
import 'package:driver_boarding_app/features/boarding/presentation/cubit/boarding_cubit.dart';
import 'package:driver_boarding_app/features/boarding/presentation/cubit/boarding_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/test_db.dart';

void main() {
  late AppDatabase db;
  late BoardingRepositoryImpl repository;

  setUp(() async {
    db = openTestDb();
    repository = BoardingRepositoryImpl(
      remoteDataSource: BoardingRemoteDataSourceImpl(Dio()),
      localDataSource: BoardingLocalDataSourceImpl(db),
    );
    await db.into(db.passengers).insert(
      PassengersCompanion.insert(
        bookingId: 'bkg_51QX',
        tripId: 'trp_8F2K',
        pickupStopId: 'stp_01',
        fullName: 'Amaka',
        boardingCode: const Value('K7M2QP'),
        status: PassengerStatus.booked,
        updatedAt: DateTime.utc(2026, 12, 8),
      ),
    );
  });

  tearDown(() {
    return db.close();
  });

  Future<BoardingLookupResult> board(String code) {
    return repository.boardByCode(tripId: 'trp_8F2K', code: code);
  }

  Future<void> expectStored(PassengerStatus status, {required int events}) async {
    final passenger = await db.select(db.passengers).getSingle();
    final outbox = await db.select(db.syncOutbox).get();
    expect(passenger.status, status);
    expect(outbox, hasLength(events));
  }

  test('a rider QR boards the rider and queues one event', () async {
    expect(await board('SHTL:trp_8F2K:K7M2QP'), isA<BoardedResult>());
    await expectStored(PassengerStatus.boarded, events: 1);
  });

  test('a lowercase typed code boards the rider', () async {
    expect(await board('k7m2qp'), isA<BoardedResult>());
    await expectStored(PassengerStatus.boarded, events: 1);
  });

  test('a QR for another trip is refused and stores nothing', () async {
    expect(await board('SHTL:trp_OTHER:K7M2QP'), const WrongTripResult());
    await expectStored(PassengerStatus.booked, events: 0);
  });

  test('a malformed QR is not found and stores nothing', () async {
    expect(await board('SHTL:trp_8F2K'), isA<NotFoundResult>());
    await expectStored(PassengerStatus.booked, events: 0);
  });

  test('scanning the same QR twice queues only one event', () async {
    await board('SHTL:trp_8F2K:K7M2QP');
    expect(await board('SHTL:trp_8F2K:K7M2QP'), isA<AlreadyBoardedResult>());
    await expectStored(PassengerStatus.boarded, events: 1);
  });

  test('the cubit passes a scanned QR through intact', () async {
    final cubit = BoardingCubit(repository: repository)
      ..start(tripId: 'trp_8F2K', stopName: '', boardedCount: 0, totalCount: 1);
    addTearDown(cubit.close);

    await cubit.submitCode('SHTL:trp_8F2K:K7M2QP');

    expect((cubit.state as BoardingOutcome).result, isA<BoardedResult>());
  });
}
