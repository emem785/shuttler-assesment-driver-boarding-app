import 'package:driver_boarding_app/features/sync/domain/entities/sync_event_entity.dart';
import 'package:driver_boarding_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:driver_boarding_app/features/sync/presentation/cubit/sync_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fake_sync_repository.dart';

void main() {
  late FakeSyncRepository repository;
  late SyncCubit cubit;

  setUp(() {
    repository = FakeSyncRepository();
    cubit = SyncCubit(repository: repository)..start();
  });

  tearDown(() async {
    await cubit.close();
  });

  test('starts with the empty snapshot while online', () async {
    await pumpEventQueue();

    expect(
      cubit.state,
      const SyncLoaded(snapshot: SyncSnapshot.empty, online: true),
    );
  });

  test('combines the latest snapshot with connectivity', () async {
    const snapshot = SyncSnapshot(queue: [], failed: [], acceptedCount: 3);
    await pumpEventQueue();
    repository.snapshots.add(snapshot);
    await pumpEventQueue();
    expect(cubit.state, const SyncLoaded(snapshot: snapshot, online: true));

    repository.online.add(false);
    await pumpEventQueue();
    expect(cubit.state, const SyncLoaded(snapshot: snapshot, online: false));
  });

  test('delegates actions to the repository', () async {
    cubit.syncNow();
    await cubit.retryFailed(4);
    await cubit.discardFailed(5);

    expect(repository.syncNowCalls, 1);
    expect(repository.retried, [4]);
    expect(repository.discarded, [5]);
  });
}
