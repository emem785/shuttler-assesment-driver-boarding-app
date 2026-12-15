import '../entities/sync_event_entity.dart';

abstract interface class SyncRepository {

  Stream<SyncSnapshot> watchSnapshot();

  Stream<void> get authRequired;

  void syncNow();
  Future<void> retryFailed(int id);
  Future<void> discardFailed(int id);
}
