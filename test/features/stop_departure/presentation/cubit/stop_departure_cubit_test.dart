import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:driver_boarding_app/core/error/failures.dart';
import 'package:driver_boarding_app/features/stop_departure/domain/entities/stop_departure_entity.dart';
import 'package:driver_boarding_app/features/stop_departure/domain/repositories/stop_departure_repository.dart';
import 'package:driver_boarding_app/features/stop_departure/presentation/cubit/stop_departure_cubit.dart';
import 'package:driver_boarding_app/features/stop_departure/presentation/cubit/stop_departure_state.dart';
import 'package:flutter_test/flutter_test.dart';

const _departure = StopDepartureEntity(
  stopId: 'stop_1',
  stopName: 'Ikota Gate',
  boardedCount: 4,
  totalCount: 6,
  unboarded: [
    DepartureRiderEntity(bookingId: 'b1', firstName: 'Adaeze', seat: '7A'),
    DepartureRiderEntity(bookingId: 'b2', firstName: 'Kola', seat: '7B'),
  ],
);

class _LeaveCall {
  const _LeaveCall(this.tripId, this.stopId, this.bookingIds);

  final String tripId;
  final String stopId;
  final Set<String> bookingIds;
}

class _FakeRepository implements StopDepartureRepository {
  StopDepartureEntity? departure = _departure;
  Object? loadError;
  Object? leaveError;
  Completer<void>? leaveGate;
  final leaveCalls = <_LeaveCall>[];

  @override
  Future<StopDepartureEntity?> loadDeparture(String tripId) async {
    final error = loadError;
    if (error != null) {
      throw error;
    }
    return departure;
  }

  @override
  Future<int> leaveStop({
    required String tripId,
    required String stopId,
    required Set<String> noShowBookingIds,
  }) async {
    leaveCalls.add(_LeaveCall(tripId, stopId, noShowBookingIds));
    await leaveGate?.future;
    final error = leaveError;
    if (error != null) {
      throw error;
    }
    return noShowBookingIds.length;
  }
}

StopDepartureReady _ready({
  Set<String> selected = const {'b1', 'b2'},
  bool isSubmitting = false,
  String? errorMessage,
}) {
  return StopDepartureReady(
    departure: _departure,
    selectedIds: selected,
    isSubmitting: isSubmitting,
    errorMessage: errorMessage,
  );
}

void main() {
  late _FakeRepository repository;

  setUp(() {
    repository = _FakeRepository();
  });

  StopDepartureCubit build() {
    return StopDepartureCubit(repository: repository);
  }

  group('start', () {
    blocTest<StopDepartureCubit, StopDepartureState>(
      'selects every unboarded rider',
      build: build,
      act: (cubit) => cubit.start('trip_1'),
      expect: () => [_ready()],
    );

    blocTest<StopDepartureCubit, StopDepartureState>(
      'fails when there is no stop to leave',
      build: () {
        repository.departure = null;
        return build();
      },
      act: (cubit) => cubit.start('trip_1'),
      expect: () => [const StopDepartureLoadFailure('No stop to leave')],
    );

    blocTest<StopDepartureCubit, StopDepartureState>(
      'surfaces a load failure message',
      build: () {
        repository.loadError = const UnknownFailure('db broke');
        return build();
      },
      act: (cubit) => cubit.start('trip_1'),
      expect: () => [const StopDepartureLoadFailure('db broke')],
    );
  });

  group('toggleRider', () {
    blocTest<StopDepartureCubit, StopDepartureState>(
      'unticks and reticks a rider',
      build: build,
      seed: _ready,
      act: (cubit) {
        cubit.toggleRider('b1');
        cubit.toggleRider('b1');
      },
      expect: () => [
        _ready(selected: const {'b2'}),
        _ready(selected: const {'b1', 'b2'}),
      ],
    );

    blocTest<StopDepartureCubit, StopDepartureState>(
      'is ignored while submitting',
      build: build,
      seed: () => _ready(isSubmitting: true),
      act: (cubit) => cubit.toggleRider('b1'),
      expect: () => <StopDepartureState>[],
    );
  });

  group('confirm', () {
    blocTest<StopDepartureCubit, StopDepartureState>(
      'sends the ticked riders and requests completion',
      build: build,
      act: (cubit) async {
        await cubit.start('trip_1');
        cubit.toggleRider('b2');
        await cubit.confirm();
      },
      verify: (_) {
        expect(repository.leaveCalls, hasLength(1));
        expect(repository.leaveCalls.single.tripId, 'trip_1');
        expect(repository.leaveCalls.single.stopId, 'stop_1');
        expect(repository.leaveCalls.single.bookingIds, {'b1'});
      },
      expect: () => [
        _ready(),
        _ready(selected: const {'b1'}),
        _ready(selected: const {'b1'}, isSubmitting: true),
        const StopDepartureCompleted(),
        _ready(selected: const {'b1'}, isSubmitting: true),
      ],
    );

    blocTest<StopDepartureCubit, StopDepartureState>(
      'shows the failure and allows another try',
      build: () {
        repository.leaveError = const UnknownFailure('disk full');
        return build();
      },
      seed: _ready,
      act: (cubit) => cubit.confirm(),
      expect: () => [
        _ready(isSubmitting: true),
        _ready(errorMessage: 'disk full'),
      ],
    );

    blocTest<StopDepartureCubit, StopDepartureState>(
      'ignores a second tap while the first is running',
      build: () {
        repository.leaveGate = Completer<void>();
        return build();
      },
      seed: _ready,
      act: (cubit) async {
        final first = cubit.confirm();
        await cubit.confirm();
        repository.leaveGate!.complete();
        await first;
      },
      verify: (_) {
        expect(repository.leaveCalls, hasLength(1));
      },
    );
  });

  group('cancel', () {
    blocTest<StopDepartureCubit, StopDepartureState>(
      'requests dismissal and restores the screen state',
      build: build,
      seed: _ready,
      act: (cubit) => cubit.cancel(),
      expect: () => [const StopDepartureDismissed(), _ready()],
      verify: (_) {
        expect(repository.leaveCalls, isEmpty);
      },
    );

    blocTest<StopDepartureCubit, StopDepartureState>(
      'is ignored while submitting',
      build: build,
      seed: () => _ready(isSubmitting: true),
      act: (cubit) => cubit.cancel(),
      expect: () => <StopDepartureState>[],
    );
  });
}
