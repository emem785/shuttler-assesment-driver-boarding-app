import '../../domain/entities/sync_event_entity.dart';
import '../../domain/repositories/sync_repository.dart';
import '../datasources/sync_local_datasource.dart';
import '../engine/sync_pipeline.dart';
import '../engine/sync_service.dart';

class SyncRepositoryImpl implements SyncRepository {
  const SyncRepositoryImpl({
    required this.localDataSource,
    required this.syncService,
  });

  final SyncLocalDataSource localDataSource;
  final SyncService syncService;

  @override
  Stream<SyncSnapshot> watchSnapshot() {
    return localDataSource.watchSnapshot();
  }

  @override
  Stream<void> get authRequired {
    return syncService.events.where((e) => e is AuthRequired);
  }

  @override
  void syncNow() {
    syncService.syncNow();
  }

  @override
  Future<void> retryFailed(int id) async {
    await localDataSource.retryFailed(id);
    syncService.syncNow();
  }

  @override
  Future<void> discardFailed(int id) {
    return localDataSource.discardFailed(id);
  }
}
