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

  @override
  Stream<ManifestEntity> watchManifest(String tripId) {
    return controller.stream;
  }

  @override
  Flow<ManifestUpdateSummary> refreshManifest(String tripId) {
    return flow<ManifestUpdateSummary>((collector) async {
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
);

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
}
