import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:driver_boarding_app/core/error/failures.dart';
import 'package:driver_boarding_app/features/manifest/domain/entities/manifest_entity.dart';
import 'package:driver_boarding_app/features/manifest/domain/repositories/manifest_repository.dart';
import 'package:driver_boarding_app/features/manifest/presentation/cubit/manifest_cubit.dart';
import 'package:driver_boarding_app/features/manifest/presentation/cubit/manifest_state.dart';
import 'package:flowx/flowx.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepository implements ManifestRepository {
  final controller = StreamController<ManifestEntity>.broadcast();
  ManifestUpdateSummary summary = ManifestUpdateSummary.none;
  Object? error;
  Completer<void>? gate;
  int calls = 0;

  @override
  Stream<ManifestEntity> watchManifest(String tripId) {
    return controller.stream;
  }

  @override
  Flow<ManifestUpdateSummary> refreshManifest(String tripId) {
    return flow<ManifestUpdateSummary>((collector) async {
      calls++;
      await gate?.future;
      final failure = error;
      if (failure != null) {
        throw failure;
      }
      collector.emit(summary);
    });
  }
}

const _manifest = ManifestEntity(
  tripId: 'trp_1',
  routeName: 'A to B',
  version: 7,
  stops: [],
  riders: [],
  tripBoarded: 0,
  tripTotal: 0,
  pendingEvents: 0,
  cancelledAlertCount: 0,
  serverVersion: 0,
);

ManifestEntity _behind(int serverVersion, {int pendingEvents = 0}) {
  return ManifestEntity(
    tripId: 'trp_1',
    routeName: 'A to B',
    version: 7,
    stops: const [],
    riders: const [],
    tripBoarded: 0,
    tripTotal: 0,
    pendingEvents: pendingEvents,
    cancelledAlertCount: 0,
    serverVersion: serverVersion,
  );
}

ManifestCubit _cubit(_FakeRepository repository) {
  return ManifestCubit(repository: repository);
}

void main() {
  late _FakeRepository repository;

  setUp(() {
    repository = _FakeRepository();
  });

  tearDown(() async {
    await repository.controller.close();
  });

  blocTest<ManifestCubit, ManifestState>(
    'emits loaded state when the manifest stream produces data',
    build: () {
      return _cubit(repository);
    },
    act: (cubit) async {
      await cubit.start('trp_1');
      repository.controller.add(_manifest);
    },
    expect: () {
      return [
        const ManifestInitial('trp_1'),
        const ManifestLoaded('trp_1', manifest: _manifest),
      ];
    },
  );

  blocTest<ManifestCubit, ManifestState>(
    'shows the update summary and clears it on dismiss',
    build: () {
      repository.summary = const ManifestUpdateSummary(
        addedBookingIds: {'b5'},
        cancelledCount: 1,
      );
      return _cubit(repository);
    },
    act: (cubit) async {
      repository.controller.onListen = () {};
      await cubit.start('trp_1');
      repository.controller.add(_manifest);
      await Future<void>.delayed(Duration.zero);
      cubit.dismissUpdate();
    },
    expect: () {
      return [
        const ManifestInitial('trp_1'),
        const ManifestInitial(
          'trp_1',
          update: ManifestUpdateSummary(
            addedBookingIds: {'b5'},
            cancelledCount: 1,
          ),
        ),
        const ManifestLoaded(
          'trp_1',
          manifest: _manifest,
          update: ManifestUpdateSummary(
            addedBookingIds: {'b5'},
            cancelledCount: 1,
          ),
        ),
        const ManifestLoaded('trp_1', manifest: _manifest),
      ];
    },
  );

  blocTest<ManifestCubit, ManifestState>(
    'emits a failure when the first refresh fails with nothing stored',
    build: () {
      repository.error = DioException(
        requestOptions: RequestOptions(path: '/manifest'),
        error: const NetworkFailure('offline'),
      );
      return _cubit(repository);
    },
    act: (cubit) {
      return cubit.start('trp_1');
    },
    expect: () {
      return [
        const ManifestInitial('trp_1'),
        const ManifestLoadFailure('offline', 'trp_1'),
      ];
    },
  );

  blocTest<ManifestCubit, ManifestState>(
    'shows the fallback message when the error is not a request error',
    build: () {
      repository.error = StateError('bad payload');
      return _cubit(repository);
    },
    act: (cubit) {
      return cubit.start('trp_1');
    },
    expect: () {
      return [
        const ManifestInitial('trp_1'),
        const ManifestLoadFailure('Could not load manifest', 'trp_1'),
      ];
    },
  );

  blocTest<ManifestCubit, ManifestState>(
    'keeps the loaded manifest when a later refresh fails',
    build: () {
      return _cubit(repository);
    },
    act: (cubit) async {
      await cubit.start('trp_1');
      repository.controller.add(_manifest);
      await Future<void>.delayed(Duration.zero);
      repository.error = const NetworkFailure('offline');
      await cubit.refresh();
    },
    expect: () {
      return [
        const ManifestInitial('trp_1'),
        const ManifestLoaded('trp_1', manifest: _manifest),
      ];
    },
  );

  blocTest<ManifestCubit, ManifestState>(
    'navigation requests are emitted and then the previous state restored',
    build: () {
      return _cubit(repository);
    },
    act: (cubit) {
      cubit.openStopDeparture('trp_1');
    },
    expect: () {
      return [
        const ManifestStopDepartureRequested(
          'trp_1',
          previous: ManifestInitial(''),
        ),
        const ManifestInitial(''),
      ];
    },
  );

  blocTest<ManifestCubit, ManifestState>(
    'repeated navigation requests each restore the loaded manifest',
    build: () {
      return _cubit(repository);
    },
    act: (cubit) async {
      await cubit.start('trp_1');
      repository.controller.add(_manifest);
      await Future<void>.delayed(Duration.zero);
      cubit.openSyncQueue();
      cubit.openSyncQueue();
    },
    expect: () {
      const loaded = ManifestLoaded('trp_1', manifest: _manifest);
      const request = ManifestSyncQueueRequested('trp_1', previous: loaded);
      return [
        const ManifestInitial('trp_1'),
        loaded,
        request,
        loaded,
        request,
        loaded,
      ];
    },
  );

  Future<void> settle() {
    return Future<void>.delayed(Duration.zero);
  }

  test('a newer server version triggers exactly one fetch', () async {
    final cubit = _cubit(repository);
    await cubit.start('trp_1');

    repository.controller.add(_behind(8));
    await settle();
    repository.controller.add(_behind(8, pendingEvents: 1));
    await settle();

    expect(repository.calls, 2);
    await cubit.close();
  });

  test('a refresh request triggers a fetch', () async {
    final requests = StreamController<void>();
    final cubit = ManifestCubit(
      repository: repository,
      refreshRequests: requests.stream,
    );
    await cubit.start('trp_1');

    requests.add(null);
    await settle();

    expect(repository.calls, 2);
    await cubit.close();
    await requests.close();
  });

  test('requests during a fetch queue one more fetch', () async {
    final cubit = _cubit(repository);
    repository.gate = Completer<void>();
    final first = cubit.start('trp_1');
    await settle();

    await cubit.refresh();
    await cubit.refresh();
    expect(repository.calls, 1);

    repository.gate!.complete();
    await first;
    expect(repository.calls, 2);
    await cubit.close();
  });

  test('a second update is merged into the undismissed one', () async {
    repository.summary = const ManifestUpdateSummary(addedBookingIds: {'b5'});
    final cubit = _cubit(repository);
    await cubit.start('trp_1');
    repository.summary = const ManifestUpdateSummary(
      addedBookingIds: {'b6'},
      cancelledCount: 1,
    );

    await cubit.refresh();

    final state = cubit.state as ManifestInitial;
    expect(state.update.addedBookingIds, {'b5', 'b6'});
    expect(state.update.cancelledCount, 1);
    await cubit.close();
  });
}
